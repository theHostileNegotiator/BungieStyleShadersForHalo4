#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_ORGANISM_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_ORGANISM_FXH__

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

DECLARE_RGB_COLOR_WITH_DEFAULT(rim_tint,		"Rim Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(rim_power,	"Rim Power", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(rim_width,	"Rim Width", "", 0, 1, float(0.0));
#include "used_float.fxh"

DECLARE_RGB_COLOR_WITH_DEFAULT(subsurface_tint,		"SubSurface Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(subsurface_propagation_bias,	"SubSurface Width", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(subsurface_normal_detail,	"Subsurface Normal Sharpness", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_SAMPLER( subsurface_map, "SubSurface Map", "SubSurface Map", "shaders/default_bitmaps/bitmaps/color_white.tif");
#include "next_texture.fxh"

////////////////////////////////////////////////////////////////////////////////

void calc_specular_cook_torrance_initializer(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float3 base_reflect,
	const in float3 angle_reflect,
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
			F[0] = base_reflect+(angle_reflect-base_reflect)*pow((1.0-HdotV.x),fresnel_power);
			F[1] = base_reflect+(angle_reflect-base_reflect)*pow((1.0-HdotV.y),fresnel_power);
			F[2] = base_reflect+(angle_reflect-base_reflect)*pow((1.0-HdotV.z),fresnel_power);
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
	const in float3 angle_reflect,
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
			F=base_reflect+(angle_reflect-base_reflect)*pow((1.0-HdotV),fresnel_power);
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


// safe pow function that always returns 1 when y is 0
#if DX_VERSION == 11
float safe_pow(float x, float y)
{
	if (y == 0)
	{
		return 1;
	} else
	{
		return pow(x, y);
	}
}
#else
float safe_pow(float x, float y)
{
	return pow(x, y);
}
#endif

void calc_diffuse_subsurface_initializer(
    inout float3 diffuse,
    const in s_common_shader_data common,
    const in float3 normal,
    const in float3 subsurface_map_color)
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

void calc_diffuse_subsurface_inner_loop(
    inout float3 diffuse,
    const in s_common_shader_data common,
    const in float3 normal,
    const in float3 subsurface_map_color,
    int index)
{
    float3 direction= common.lighting_data.light_direction_specular_scalar[index].xyz;
    float4 intensity_diffuse_scalar= common.lighting_data.light_intensity_diffuse_scalar[index];

    float diffuse_ndotl = saturate(dot(direction, normal));

    diffuse += diffuse_ndotl * intensity_diffuse_scalar.rgb * intensity_diffuse_scalar.a;

	float rim_ratio= saturate(dot(-common.view_dir_distance.xyz, normal));
	rim_ratio= saturate( (rim_width - rim_ratio) / max(rim_width, 0.001f) );
	rim_ratio= safe_pow(rim_ratio, rim_power);
	float3 rim_color_diffuse= intensity_diffuse_scalar.a * rim_ratio * rim_tint;
	
	float3 surface_normal = common.tangent_frame[2];
	float3 subsurface_normal=
		lerp(lerp(surface_normal, normal, subsurface_normal_detail), direction, subsurface_propagation_bias);
	subsurface_normal= normalize(subsurface_normal);

	float3 area_radiance_subsurface=
		saturate(dot(subsurface_normal, direction)) * intensity_diffuse_scalar.a;

	float3 subsurface_color=
		area_radiance_subsurface *
		subsurface_tint *
		subsurface_map_color.rgb;
	
	diffuse += rim_color_diffuse + subsurface_color;
}

// build the loop
MAKE_ACCUMULATING_LOOP_2(float3, calc_diffuse_subsurface, float3, float3, MAX_LIGHTING_COMPONENTS);

void GetMaterial_Model_Organism(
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
	
	
	float3 Area_Specular = float3(0, 0, 0);
	float3 Area_Diffuse = float3(0, 0, 0);
	// AREA
	CompSH_Specular(Area_Specular, common, Normal, area_roughness);
	CompSH2(Area_Diffuse, common, Normal);
	float NdotV = saturate(dot(-common.view_dir_distance.xyz, Normal));
	float3 Area_Fresnel = lerp(normal_spec_color, glance_spec_color, pow((1-NdotV), fresnel_power));
	Area_Specular *= Area_Fresnel;
	
	float3 Analytical_Specular = float3(0, 0, 0);
	float3 Analytical_Diffuse = float3(0, 0, 0);
	// ANALYTICAL
	calc_specular_cook_torrance(Analytical_Specular, common, Normal, normal_spec_color, glance_spec_color, roughness_direct);
	Specular = (Analytical_Specular * analytical_specular_contribution + Area_Specular * area_specular_contribution) * specular_coefficient * specular_tint;
	
	float2 subsurface_map_uv	= transform_texcoord(pixel_shader_input.texcoord.xy, subsurface_map_transform);
	float4 subsurface_color		= sample2D(subsurface_map, subsurface_map_uv);

	calc_diffuse_subsurface(Analytical_Diffuse, common, Normal, subsurface_color.rgb);
	Diffuse = (Area_Diffuse + Analytical_Diffuse) * diffuse_coefficient * diffuse_intensity * Albedo;
	
	Environment_Contribution = reflection_Mask * specular_coefficient;
	Environment_Roughness = roughness_direct;
	Envmap_Area_Specular_Only *= Area_Fresnel + Area_Specular;
	

	// float3 prt_ravi = float3(0,0,0);
	// CompSH_Ravi(prt_ravi, common, Normal);
	// Diffuse = prt_ravi.x * diffuse_intensity;
	// Specular = prt_ravi.z * specular_intensity;
	
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_ORGANISM_FXH__)