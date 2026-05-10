#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__

#include "core/core_types.fxh"
#include "lighting/lighting.fxh"
#include "lighting/vmf.fxh"
#include "lighting/sh.fxh"
#include "common_lighting/spherical_harmonics.fxh"

////////////////////////////////////////////////////////////////////////////////
float3 lambert_diffuse(
	in float3 light_dir,
	in float3 light_intensity,
	in float3 normal)
{
	float LdotN = saturate(dot(normal, light_dir));

	float analytic_diffuse_radiance = LdotN / pi;

	return analytic_diffuse_radiance;
}

float3 cook_torrance_specular(
	in float3 light_dir,
	in float3 light_intensity,
	in float3 view_dir,
	in float3 normal,
	in float roughness,
	in float3 normal_specular_tint,
	in float3 glance_specular_tint,
	in float fresnel_curve)
{
	float3 H = normalize(light_dir + view_dir);
	float NdotH = saturate(dot(normal, H));
	float LdotN = saturate(dot(light_dir, normal));
	float HdotV = saturate(dot(H, view_dir));
	float VdotN = dot(view_dir, normal);

	float D= 0;
	float G;
	float3 F;

	roughness = max(roughness, 0.05);

	//Beckmann distribution
	{
		float m;//Root mean square slope of microfacets
		float sqr_tan_alpha= (1 - NdotH * NdotH) / (NdotH * NdotH);
		m=saturate(roughness);
		D= exp( -sqr_tan_alpha / (m*m) )/( (m*m) * (NdotH * NdotH * NdotH * NdotH) + 0.00001f);
	}

	// fresnel
	{
		F=normal_specular_tint+(glance_specular_tint-normal_specular_tint)*pow((1.0-HdotV),fresnel_curve);
	}

	// calc G
	{
		float G1=2*NdotH*VdotN/HdotV;
		float G2=2*NdotH*LdotN/HdotV;
		G=saturate(min(G1,G2));
	}
	
	float analytic_specular_radiance= (VdotN != 0.0f) ? max(0, D * G /(VdotN)/pi) : 0;

	return analytic_specular_radiance * F * light_intensity;
}

void calc_accum_diffuse(
	inout float3 diffuse,
	in s_common_shader_data common,
    in float3 normal,
	out float3 analytical_diffuse,
	out float3 area_diffuse)
{
	analytical_diffuse = 0.0f;
	for (int light_index= 0; light_index < MAX_LIGHTING_COMPONENTS; light_index++)
	{
		float3 direction= common.lighting_data.light_direction_specular_scalar[light_index].xyz;
		float4 intensity_diffuse_scalar= common.lighting_data.light_intensity_diffuse_scalar[light_index];

		float diffuse_ndotl = saturate(dot(direction, normal));

		analytical_diffuse += diffuse_ndotl * intensity_diffuse_scalar.rgb * intensity_diffuse_scalar.a;
	}
	analytical_diffuse /= pi;
	area_diffuse = 0.0f;
	
#if defined(xenon) || (DX_VERSION == 11)

	// HALO 4
	area_diffuse = VMFDiffuse(common.lighting_data.vmf_data, common.normal, common.geometricNormal, common.lighting_data.shadow_mask.g, common.lighting_data.savedAnalyticScalar, common.lighting_mode);
	area_diffuse = CompSH(common, area_diffuse, normal);
	area_diffuse /= pi;
	
	/*
	// HALO REACH
	float3 dom_light_dir = common.lighting_data.vmf_data.coefficients[0].xyz;
	float3 dom_light = saturate(dot(dom_light_dir, normal)) * common.lighting_data.vmf_data.coefficients[1].rgb;
	float3 fill_light = 0.25 * common.lighting_data.vmf_data.coefficients[3].rgb;
	area_diffuse = (dom_light + fill_light)/pi;
	*/
#endif
	
	diffuse = analytical_diffuse + area_diffuse;
}

void calc_accum_specular(
	inout float3 specular,
	in s_common_shader_data common,
    in float3 normal,
    in float in_roughness,
    in float in_fresnel_curve,
	in float3 base_reflect,
	in float3 angle_reflect,
	out float3 analytical_specular,
	out float3 area_specular)
{
	analytical_specular = 0.0f;
	float VdotN = dot(-common.view_dir_distance.xyz, normal);
	float3 Area_Fresnel = lerp(base_reflect, angle_reflect, pow((1-VdotN), in_fresnel_curve));

	for (int light_index= 0; light_index < MAX_LIGHTING_COMPONENTS; light_index++)
	{
		analytical_specular += 	cook_torrance_specular(
									common.lighting_data.light_direction_specular_scalar[light_index].xyz,
									(common.lighting_data.light_intensity_diffuse_scalar[light_index].rgb * common.lighting_data.light_intensity_diffuse_scalar[light_index].a),
									-common.view_dir_distance.xyz,
									normal,
									in_roughness,
									base_reflect,
									angle_reflect,
									in_fresnel_curve);
	}
	area_specular = 0.0f;
	
	// VMF
	const float sqrtPi = 1.7724538509055160272981674833411f;
	const float sqrt3 = 1.7320508075688772935274463415059f;
	const float fC0 = 1.0f / (2.0f * sqrtPi);
	const float fC1 = sqrt3 / (3.0f * sqrtPi);
	
	float3 vmf_light_analytical = 0;
	float3 vmf_light_fill = 0;
	
	float3 direct_light_dir = common.lighting_data.vmf_data.coefficients[0].xyz;
	{
		vmf_light_analytical += 	cook_torrance_specular(
									direct_light_dir,
									common.lighting_data.vmf_data.coefficients[1].rgb,
									-common.view_dir_distance.xyz,
									normal,
									in_roughness,
									base_reflect,
									angle_reflect,
									in_fresnel_curve);
	}
	vmf_light_fill += common.lighting_data.vmf_data.coefficients[0].w * common.lighting_data.vmf_data.coefficients[1].rgb;

#if defined(xenon) || (DX_VERSION == 11)
	const float directLightingMinimumForShadows = ps_bsp_lightmap_scale_constants.y;
#else
	const float directLightingMinimumForShadows = 0.3f;
#endif
	float shadowterm = saturate(common.lighting_data.shadow_mask.g + directLightingMinimumForShadows);

	vmf_light_analytical *= lerp(shadowterm, 1.0f, common.lighting_data.savedAnalyticScalar);
	vmf_light_fill *= lerp(shadowterm, 1.0f, common.lighting_data.savedAnalyticScalar);

	float3 indirect_light_dir = common.lighting_data.vmf_data.coefficients[2].xyz;
	{
		vmf_light_analytical += 	cook_torrance_specular(
									indirect_light_dir,
									common.lighting_data.vmf_data.coefficients[3].rgb,
									-common.view_dir_distance.xyz,
									normal,
									in_roughness,
									base_reflect,
									angle_reflect,
									in_fresnel_curve);
	}
	vmf_light_fill += common.lighting_data.vmf_data.coefficients[2].w * common.lighting_data.vmf_data.coefficients[3].rgb;
	
	vmf_light_analytical *= fC1 * 0.803922;
	vmf_light_fill *= fC0 * 0.803922;
	
	analytical_specular += vmf_light_analytical;
	
	float3 sh_specular = 0.0f;
	CompSH_Specular(sh_specular, common, normal, max(in_roughness, 0.05));
	area_specular = (vmf_light_fill + sh_specular) * Area_Fresnel / pi;
	
	specular = analytical_specular + area_specular;
}

void GetMaterial_Model_Cook_Torrance(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float4 Albedo,
	in float diffuse_coefficient,
	in float3 Normal,
	in float Specular_Mask,
	in specular_parameters Specular_Param,
	out float3 Diffuse,
	out float3 Specular,
	out float Environment_Contribution,
	out float Environment_Roughness,
	inout float3 Envmap_Area_Specular_Only)
{
	// float diffuse_coefficient = 1.0f;

	// float3 normal_tint=  lerp(specular.normal_albedo.rgb, albedo.rgb, specular.normal_albedo.w);
	// float fresnel_blend= pow((1.0f - HdotV.x), specular.fresnel_steepness);
	// specular_tint=       lerp(normal_tint, float3(1.0f, 1.0f, 1.0f), fresnel_blend);
	float3 normal_spec_color = lerp(Specular_Param.normal_albedo.rgb, Albedo.rgb, Specular_Param.normal_albedo.w);
	float3 glance_spec_color = float3(1.0f, 1.0f, 1.0f);
	
	
	float3 Area_Specular = float3(0, 0, 0);
	float3 Analytical_Specular = float3(0, 0, 0);
	calc_accum_specular(Specular, common, Normal, Specular_Param.roughness, Specular_Param.fresnel_steepness, normal_spec_color, glance_spec_color, Analytical_Specular, Area_Specular);
	Specular = (Analytical_Specular * Specular_Param.analytical + Area_Specular * Specular_Param.area);
	
	float3 Analytical_Diffuse = float3(0, 0, 0);
	float3 Area_Diffuse = float3(0, 0, 0);
	calc_accum_diffuse(Diffuse, common, Normal, Analytical_Diffuse, Area_Diffuse);
	Diffuse = (Area_Diffuse + Analytical_Diffuse) * diffuse_coefficient * Albedo;
	
	Environment_Contribution = Specular_Param.envmap;
	Environment_Roughness = Specular_Param.roughness;
	Envmap_Area_Specular_Only += Area_Specular;
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__)