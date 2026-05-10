#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__

#include "core/core_types.fxh"
#include "lighting/lighting.fxh"
#include "lighting/vmf.fxh"
#include "lighting/sh.fxh"
#include "common_lighting/spherical_harmonics.fxh"


DECLARE_FLOAT_WITH_DEFAULT(diffuse_intensity,		"Diffuse Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_intensity, "Specular Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"

DECLARE_RGB_COLOR_WITH_DEFAULT(specular_tint,		"Final Specular Tint", "", float3(1,1,1));
#include "used_float3.fxh"
#if (ALBEDO_TYPE(albedo_option) != ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular)
DECLARE_RGB_COLOR_WITH_DEFAULT(normal_specular_color,	"Normal Specular Color", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(glancing_specular_color,	"Glancing Specular Color", "", float3(1,1,1));
#include "used_float3.fxh"
#endif
DECLARE_FLOAT_WITH_DEFAULT(fresnel_power,			"Fresnel Power", "", 0, 10, float(5.0));
#include "used_float.fxh"

DECLARE_FLOAT_WITH_DEFAULT(analytical_specular_contribution,			"Analytical Specular Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_specular_contribution,			"Area Specular Contribution", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(environment_map_contribution,			"Environment Map Specular Contribution", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(analytical_roughness,	"Analytical Roughness", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_roughness,	"Area Roughness", "", 0, 1, float(0.0));
#include "used_float.fxh"

DECLARE_BOOL_WITH_DEFAULT(use_material_texture, "Use Material Texture", "", false);
#include "next_bool_parameter.fxh"
DECLARE_BOOL_WITH_DEFAULT(use_h3_map, "Use H3 Material Texture", "use_material_texture", false);
#include "next_bool_parameter.fxh"
DECLARE_BOOL_WITH_DEFAULT(use_h3_mcc_pbr_map, "Use H3 MCC PBR Channels", "use_h3_map", false);
#include "next_bool_parameter.fxh"
DECLARE_BOOL_WITH_DEFAULT(use_hr_map, "Use HR Material Texture", "use_material_texture", false);
#include "next_bool_parameter.fxh"
DECLARE_FLOAT_WITH_DEFAULT(material_texture_black_specular_multiplier,			"Material Texture Black Specular Mult", "use_hr_map", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(material_texture_black_roughness,			"Material Texture Black Roughness", "use_hr_map", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_BOOL_WITH_DEFAULT(use_h4_control_map, "Use H4 Control Map", "use_material_texture", false);
#include "next_bool_parameter.fxh"
DECLARE_FLOAT_WITH_DEFAULT(glossiness_min,			"Gloss Black", "use_h4_control_map", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(glossiness_max,			"Gloss White", "use_h4_control_map", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_SAMPLER( material_map, "Material Texture", "Material Texture", "shaders/default_bitmaps/bitmaps/default_control.tif");
#include "next_texture.fxh"

DECLARE_FLOAT_WITH_DEFAULT(albedo_blend_normal,	"Albedo Blend Normal", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_blend_glancing,	"Albedo Blend Glancing", "", 0, 1, float(0.0));
#include "used_float.fxh"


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
	// VMF
	/*
	const float sqrtPi = 1.7724538509055160272981674833411f;
	const float sqrt3 = 1.7320508075688772935274463415059f;
	const float fC0 = 1.0f / (2.0f * sqrtPi);
	const float fC1 = sqrt3 / (3.0f * sqrtPi);
	float light_length = length(common.lighting_data.vmf_data.coefficients[0].xyz);
	float3 light_vector = common.lighting_data.vmf_data.coefficients[0].xyz/(max(light_length,0.001));
	area_diffuse = saturate(dot(light_vector, normal)) * common.lighting_data.vmf_data.coefficients[1].rgb * fC1 * light_length;
	area_diffuse += common.lighting_data.vmf_data.coefficients[0].w * common.lighting_data.vmf_data.coefficients[1].rgb * fC0;
	*/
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
	in float3 base_reflect,
	in float3 angle_reflect,
	out float3 analytical_specular,
	out float3 area_specular)
{
	analytical_specular = 0.0f;
	float VdotN = dot(-common.view_dir_distance.xyz, normal);
	float3 Area_Fresnel = lerp(base_reflect, angle_reflect, pow((1-VdotN), fresnel_power));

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
									fresnel_power);
	}
	area_specular = 0.0f;
	
	// VMF
	const float sqrtPi = 1.7724538509055160272981674833411f;
	const float sqrt3 = 1.7320508075688772935274463415059f;
	const float fC0 = 1.0f / (2.0f * sqrtPi);
	const float fC1 = sqrt3 / (3.0f * sqrtPi);
	
	float3 vmf_light_analytical = 0;
	float3 vmf_light_fill = 0;
	
	
	float direct_light_length = length(common.lighting_data.vmf_data.coefficients[0].xyz);
	float3 direct_light_dir = common.lighting_data.vmf_data.coefficients[0].xyz/(max(direct_light_length,0.001));
	// float3 direct_light_dir = common.lighting_data.vmf_data.coefficients[0].xyz;
	{
		vmf_light_analytical += 	cook_torrance_specular(
									direct_light_dir,
									common.lighting_data.vmf_data.coefficients[1].rgb,
									-common.view_dir_distance.xyz,
									normal,
									in_roughness,
									base_reflect,
									angle_reflect,
									fresnel_power) * direct_light_length;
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
									fresnel_power);
	}
	vmf_light_fill += common.lighting_data.vmf_data.coefficients[2].w * common.lighting_data.vmf_data.coefficients[3].rgb;
	
	vmf_light_analytical *= fC1 * 0.803922;
	vmf_light_fill *= fC0 * 0.803922;
	
	analytical_specular += vmf_light_analytical;
	
	float3 sh_specular = 0.0f;
	CompSH_Specular(sh_specular, common, normal, area_roughness);
	area_specular = (vmf_light_fill + sh_specular) * Area_Fresnel / pi;
	
	specular = analytical_specular + area_specular;
}

void GetMaterial_Model_Cook_Torrance(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float4 Albedo,
	in float3 Normal,
	in float Specular_Mask,
	out float3 Diffuse,
	out float3 Specular,
	out float Environment_Contribution,
	out float Environment_Roughness,
	inout float3 Envmap_Area_Specular_Only)
{
	float diffuse_coefficient;
	float specular_coefficient;
	float metal_blend;
	float reflection_Mask;
	float roughness_direct;
	// MATERIAL TEXTURES
	if (use_material_texture)
	{
		// Sample control mask
		float2 material_map_uv	= transform_texcoord(pixel_shader_input.texcoord.xy, material_map_transform);
		float4 material_mask		= sample2D(material_map, material_map_uv);

		if (use_h3_map || (!use_hr_map && !use_h4_control_map))
		{
			specular_coefficient = material_mask.r;
			diffuse_coefficient = 1 - material_mask.r;
			if (use_h3_mcc_pbr_map)
			{
				metal_blend = albedo_blend_normal;
				reflection_Mask = 1.0 * material_mask.r;
				roughness_direct = material_mask.g;
			}
			else
			{
				metal_blend = material_mask.g;
				reflection_Mask = material_mask.b * material_mask.r;
				roughness_direct = material_mask.a;
			}
		}
		else if (use_hr_map)
		{
			float power_modifier = material_mask.a;
			specular_coefficient = lerp(material_texture_black_specular_multiplier, 1.0, power_modifier);
			metal_blend = albedo_blend_normal;
			roughness_direct = lerp(material_texture_black_roughness, analytical_roughness, power_modifier);
			reflection_Mask = 1.0;
			
			diffuse_coefficient = 1.0;
		}
		else if (use_h4_control_map)
		{
			specular_coefficient = material_mask.r * specular_intensity;
			metal_blend = albedo_blend_normal;
			reflection_Mask = material_mask.b;
			// specular_mask.a = 1 - float_remap(material_mask.g, 0, 1, glossiness_min, glossiness_max);
			// outMin + saturate((floatIn - inMin) / (inMax - inMin)) * (outMax - outMin);
			// specular_mask.a = 1 - (glossiness_min + saturate((material_mask.g - 0) / (1 - 0)) * (glossiness_max - glossiness_min));
			roughness_direct = 1 - lerp(glossiness_min, glossiness_max, material_mask.g);
			
			diffuse_coefficient = diffuse_intensity;
		}
	}
	else
	{
		specular_coefficient = specular_intensity;
		reflection_Mask = environment_map_contribution;
		metal_blend = albedo_blend_normal;
		roughness_direct = analytical_roughness;
		
		diffuse_coefficient = 1.0;
	}

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular)
	float3 normal_spec_color = ps_material_object_parameters[2].rgb;
	float3 glance_spec_color = ps_material_object_parameters[3].rgb;
#else
	float3 normal_spec_color = pow(normal_specular_color,0.45454545);
	float3 glance_spec_color = pow(glancing_specular_color,0.45454545);
#endif

	normal_spec_color = lerp(normal_spec_color, Albedo.rgb, metal_blend);
	glance_spec_color = lerp(glance_spec_color, Albedo.rgb, albedo_blend_glancing);
	
	float3 Analytical_Specular = float3(0, 0, 0);
	float3 Area_Specular = float3(0, 0, 0);
	
	calc_accum_specular(Specular, common, Normal, roughness_direct, normal_spec_color, glance_spec_color, Analytical_Specular, Area_Specular);
	Specular = (Analytical_Specular * analytical_specular_contribution + Area_Specular * area_specular_contribution) * specular_coefficient * specular_tint;
	
	float3 Analytical_Diffuse = float3(0, 0, 0);
	float3 Area_Diffuse = float3(0, 0, 0);
	
	calc_accum_diffuse(Diffuse, common, Normal, Analytical_Diffuse, Area_Diffuse);
	Diffuse *= diffuse_coefficient * diffuse_intensity * Albedo;
	
	Environment_Contribution = reflection_Mask * specular_coefficient;
	Environment_Roughness = roughness_direct;
	
	float NdotV = saturate(dot(-common.view_dir_distance.xyz, Normal));
	float3 Area_Fresnel = lerp(normal_spec_color, glance_spec_color, pow((1-NdotV), fresnel_power));
	Area_Specular *= Area_Fresnel;
	Envmap_Area_Specular_Only *= Area_Fresnel + Area_Specular;
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_COOKTORRANCE_FXH__)