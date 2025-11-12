#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__

#include "core/core_types.fxh"
#include "lighting/lighting.fxh"
#include "lighting/vmf.fxh"
#include "lighting/sh.fxh"
#include "common_lighting/spherical_harmonics.fxh"

////////////////////////////////////////////////////////////////////////////////

void calc_specular_cook_torrance_initializer(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float3 base_reflect,
	const in float fresnel_power,
	const in float in_roughness)
{
	specular = 0.0f;

#if (defined(xenon) || (DX_VERSION == 11)) && !defined(DISABLE_VMF)

	if (common.lighting_mode != LM_PER_PIXEL_FLOATING_SHADOW_SIMPLE && common.lighting_mode != LM_PER_PIXEL_SIMPLE)
	{
		float4 direction_specular_scalar= common.lighting_data.light_direction_specular_scalar[0];
		float3 intensity= common.lighting_data.light_intensity_diffuse_scalar[0].rgb;

		float3 L[3] = {
			VMFGetVector(common.lighting_data.vmf_data, 0),
			VMFGetVector(common.lighting_data.vmf_data, 1),
			direction_specular_scalar.xyz };
		float3 H[3] = {
			normalize(L[0] - common.view_dir_distance.xyz),
			normalize(L[1] - common.view_dir_distance.xyz),
			normalize(L[2] - common.view_dir_distance.xyz) };
		float3 NdotH = float3(
			dot(H[0], normal),
			dot(H[1], normal),
			dot(H[2], normal));
		float3 LdotN = float3(
			dot(L[0], normal),
			dot(L[1], normal),
			dot(L[2], normal));
		float NdotV = saturate(dot(-common.view_dir_distance.xyz, normal));
		float3 HdotV = float3(
			dot(H[0], -common.view_dir_distance.xyz),
			dot(H[1], -common.view_dir_distance.xyz),
			dot(H[2], -common.view_dir_distance.xyz));
		float VdotN = saturate(dot(-common.view_dir_distance.xyz, normal));


		float3 D= 0;
		float3 G;
		float3 F[3];

		// float fresnel_power = material_parameters.z;
		float roughness = max(in_roughness, 0.05);

		//Beckmann distribution
		{
			float m;//Root mean square slope of microfacets
			float3 sqr_tan_alpha= (1 - NdotH * NdotH) / (NdotH * NdotH);
			m=saturate(roughness);
			D= exp( -sqr_tan_alpha / (m*m) )/( (m*m) * (NdotH * NdotH * NdotH * NdotH) + 0.00001f);
		}

		// fresnel
		{   
			F[0] = base_reflect+(float3(1.0f, 1.0f, 1.0f)-base_reflect)*pow((1.0-HdotV.x),fresnel_power);
			F[1] = base_reflect+(float3(1.0f, 1.0f, 1.0f)-base_reflect)*pow((1.0-HdotV.y),fresnel_power);
			F[2] = base_reflect+(float3(1.0f, 1.0f, 1.0f)-base_reflect)*pow((1.0-HdotV.z),fresnel_power);
		}

		// calc G
		{
			float3 G1=2*NdotH*VdotN/HdotV;
			float3 G2=2*NdotH*LdotN/HdotV;
			G=saturate(min(G1,G2));
		}
		
		float3 analytic_specular_radiance= (VdotN != 0.0f) ? max(0, D * G /(VdotN)/pi) : 0;
		
		float3 vmfSpecular = 
			VMFSpecularCustomEvaluateNoClamp(common.lighting_data.vmf_data, analytic_specular_radiance.x, 0) * F[0] +
			VMFSpecularCustomEvaluateNoClamp(common.lighting_data.vmf_data, analytic_specular_radiance.y, 1) * F[1];

		if (common.lighting_data.light_component_count > 0)
		{
			vmfSpecular += intensity * direction_specular_scalar.w * analytic_specular_radiance.z * F[2];
		}

		specular+= vmfSpecular;
	}

#endif
}

void calc_specular_cook_torrance_inner_loop(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float3 base_reflect,
	const in float fresnel_power,
	const in float in_roughness,
	int index)
{
#if (defined(xenon) || (DX_VERSION == 11)) && !defined(DISABLE_VMF)
	if (index > 1)
#else
	if (index < common.lighting_data.light_component_count)
#endif
	{
		float4 direction_specular_scalar= common.lighting_data.light_direction_specular_scalar[index];
		float3 intensity= common.lighting_data.light_intensity_diffuse_scalar[index].rgb;
		
		float3 H = normalize(direction_specular_scalar - common.view_dir_distance.xyz);
		float NdotH = dot(normal, H);
		float LdotN = dot(direction_specular_scalar, normal);
		float NdotV = dot(normal, -common.view_dir_distance.xyz);
		float HdotV = dot(H, -common.view_dir_distance.xyz);
		float VdotN = dot(-common.view_dir_distance.xyz, normal);

		// float fresnel_power = material_parameters.z;
		
		float D= 0;
		float G;
		float3 F;

		float roughness = max(in_roughness, 0.05);

		//Beckmann distribution
		{
			float m;//Root mean square slope of microfacets
			float sqr_tan_alpha= (1 - NdotH * NdotH) / (NdotH * NdotH);
			m=saturate(roughness);
			D= exp( -sqr_tan_alpha / (m*m) )/( (m*m) * (NdotH * NdotH * NdotH * NdotH) + 0.00001f);
		}

		// fresnel
		{
			F=base_reflect+(float3(1.0f, 1.0f, 1.0f)-base_reflect)*pow((1.0-HdotV),fresnel_power);
		}

		// calc G
		{
			float G1=2*NdotH*VdotN/HdotV;
			float G2=2*NdotH*LdotN/HdotV;
			G=saturate(min(G1,G2));
		}
		
		float analytic_specular_radiance= (VdotN != 0.0f) ? max(0, D * G /(VdotN)/pi) : 0;

		specular+= analytic_specular_radiance * F * intensity * direction_specular_scalar.w;
	}
}

MAKE_ACCUMULATING_LOOP_4(float3, calc_specular_cook_torrance, float3, float3, float3, float, MAX_LIGHTING_COMPONENTS);

////////////////////////////////////////////////////////////////////////////////
// Lambert diffuse model (N·L)

void calc_diffuse_lambert2_initializer(
    inout float3 diffuse,
    const in s_common_shader_data common,
    const in float3 normal)
{
    diffuse = 0.0f;
    #if defined(xenon) || (DX_VERSION == 11)
	diffuse += VMFDiffuse(common.lighting_data.vmf_data, common.normal, common.geometricNormal, common.lighting_data.shadow_mask.g, common.lighting_data.savedAnalyticScalar, common.lighting_mode);
    // diffuse = CompSH(common, diffuse, normal);
#if defined(DEBUG)
	diffuse += ps_debug_ambient_intensity.xyz;
#endif
    #endif

}

void calc_diffuse_lambert2_inner_loop(
    inout float3 diffuse,
    const in s_common_shader_data common,
    const in float3 normal,
    int index)
{
    float3 direction= common.lighting_data.light_direction_specular_scalar[index].xyz;
    float4 intensity_diffuse_scalar= common.lighting_data.light_intensity_diffuse_scalar[index];

    float diffuse_ndotl = saturate(dot(direction, normal));

    diffuse += diffuse_ndotl * intensity_diffuse_scalar.rgb * intensity_diffuse_scalar.a;
}

// build the loop
MAKE_ACCUMULATING_LOOP_1(float3, calc_diffuse_lambert2, float3, MAX_LIGHTING_COMPONENTS);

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
	// glance_spec_color = float3(1.0f, 1.0f, 1.0f);
	
	
	float3 Area_Specular = float3(0, 0, 0);
	float3 Area_Diffuse = float3(0, 0, 0);
	// AREA
	CompSH_Specular(Area_Specular, common, Normal, Specular_Param.roughness);
	CompSH2(Area_Diffuse, common, Normal);
	float NdotV = saturate(dot(-common.view_dir_distance.xyz, Normal));
	float3 Area_Fresnel = lerp(normal_spec_color, float3(1.0f, 1.0f, 1.0f), pow((1-NdotV), Specular_Param.fresnel_steepness));
	Area_Specular *= Area_Fresnel;
	
	float3 Analytical_Specular = float3(0, 0, 0);
	float3 Analytical_Diffuse = float3(0, 0, 0);
	// ANALYTICAL
	calc_specular_cook_torrance(Analytical_Specular, common, Normal, normal_spec_color, Specular_Param.fresnel_steepness, Specular_Param.roughness);
	Specular = (Analytical_Specular * Specular_Param.analytical + Area_Specular * Specular_Param.area);
	
	calc_diffuse_lambert2(Analytical_Diffuse, common, Normal);
	Diffuse = (Area_Diffuse + Analytical_Diffuse) * diffuse_coefficient * Albedo;
	
	Environment_Contribution = Specular_Param.envmap;
	Environment_Roughness = Specular_Param.roughness;
	Envmap_Area_Specular_Only *= Area_Fresnel + Area_Specular;
	

	// float3 prt_ravi = float3(0,0,0);
	// CompSH_Ravi(prt_ravi, common, Normal);
	// Diffuse = prt_ravi.x * diffuse_intensity;
	// Specular = prt_ravi.z * specular_intensity;
	
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__)