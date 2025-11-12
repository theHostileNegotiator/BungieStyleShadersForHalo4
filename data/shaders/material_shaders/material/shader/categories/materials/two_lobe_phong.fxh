#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_TWOLOBEPHONG_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_TWOLOBEPHONG_FXH__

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
DECLARE_FLOAT_WITH_DEFAULT(normal_roughness,	"Normal Roughness", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(glancing_roughness,	"Glancing Roughness", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_roughness,	"Area Roughness", "", 0, 1, float(0.0));
#include "used_float.fxh"

DECLARE_FLOAT_WITH_DEFAULT(albedo_blend_normal,	"Albedo Blend Normal", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_blend_glancing,	"Albedo Blend Glancing", "", 0, 1, float(0.0));
#include "used_float.fxh"


////////////////////////////////////////////////////////////////////////////////

void calc_specular_two_lobe_phong_initializer(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float in_power)
{
	specular = 0.0f;

#if (defined(xenon) || (DX_VERSION == 11)) && !defined(DISABLE_VMF)

	if (common.lighting_mode != LM_PER_PIXEL_FLOATING_SHADOW_SIMPLE && common.lighting_mode != LM_PER_PIXEL_SIMPLE)
	{
		float4 direction_specular_scalar= common.lighting_data.light_direction_specular_scalar[0];
		float3 intensity= common.lighting_data.light_intensity_diffuse_scalar[0].rgb;

		float3 reflectedView = reflect(common.view_dir_distance.xyz, normal);

		float3 VdotR = float3(
			saturate(dot(reflectedView, VMFGetVector(common.lighting_data.vmf_data, 0))),
			saturate(dot(reflectedView, VMFGetVector(common.lighting_data.vmf_data, 0))),
			saturate(dot(reflectedView, direction_specular_scalar.xyz)));
			
		float NdotV = dot(normal, -common.view_dir_distance.xyz);
		
		float fresnel_power = material_parameters.z;
		
		// Do some work in logarithmic space (specular power along with a divide by pi)
		float3 phongPower = log2(VdotR);
		
		phongPower = phongPower * in_power - log2(pi);
		phongPower = exp2(phongPower) * (in_power + 1) / 2;

		float3 vmfSpecular = 
			VMFSpecularCustomEvaluateNoClamp(common.lighting_data.vmf_data, phongPower.x, 0) +
			VMFSpecularCustomEvaluateNoClamp(common.lighting_data.vmf_data, phongPower.y, 1);

		if (common.lighting_data.light_component_count > 0)
		{
			vmfSpecular += intensity * direction_specular_scalar.w * phongPower.z;
		}

		specular+= vmfSpecular;
	}

#endif
}

void calc_specular_two_lobe_phong_inner_loop(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float in_power,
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

		float3 R = reflect(-direction_specular_scalar.xyz, normal);
		float VdotR = saturate(dot(R, -common.view_dir_distance.xyz));

		float NdotV = dot(normal, -common.view_dir_distance.xyz);
		
		float phongPower = log2(VdotR);

		phongPower = phongPower * in_power - log2(pi);
		phongPower = exp2(phongPower) * (in_power + 1) / 2;

		specular += specular_mask * phongPower * intensity * direction_specular_scalar.w;
	}
}

MAKE_ACCUMULATING_LOOP_2(float3, calc_specular_two_lobe_phong, float3, float, MAX_LIGHTING_COMPONENTS);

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

void GetMaterial_Model_Two_Lobe_Phong(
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
	float NdotV = saturate(dot(-common.view_dir_distance.xyz, Normal));
	
	float diffuse_coefficient;
	float specular_coefficient;
	float metal_blend;
	float reflection_Mask;
	float roughness_direct;
	float power_direct;

	{
		specular_coefficient = specular_intensity;
		reflection_Mask = environment_map_contribution;
		metal_blend = albedo_blend_normal;
		// roughness_direct = analytical_roughness;
		roughness_direct = lerp(normal_roughness, glancing_roughness, pow((1-NdotV), fresnel_power));
		power_direct = 0.27291 * pow(max(roughness_direct, 0.01), -2.1973);
		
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
	
	float3 Analytical_Specular = float3(0, 0, 0);
	float3 Analytical_Diffuse = float3(0, 0, 0);
	// ANALYTICAL
	calc_specular_two_lobe_phong(Analytical_Specular, common, Normal, power_direct);
	
	float3 Fresnel = lerp(normal_spec_color, glance_spec_color, pow((1-NdotV), fresnel_power));
	Specular = (Analytical_Specular * analytical_specular_contribution + Area_Specular * area_specular_contribution) * Fresnel * specular_coefficient * specular_tint;
	
	calc_diffuse_lambert2(Analytical_Diffuse, common, Normal);
	Diffuse = (Area_Diffuse + Analytical_Diffuse) * diffuse_coefficient * diffuse_intensity * Albedo;
	
	Environment_Contribution = reflection_Mask * specular_coefficient;
	Environment_Roughness = roughness_direct;
	Envmap_Area_Specular_Only *= Fresnel + Area_Specular;
	

	// float3 prt_ravi = float3(0,0,0);
	// CompSH_Ravi(prt_ravi, common, Normal);
	// Diffuse = prt_ravi.x * diffuse_intensity;
	// Specular = prt_ravi.z * specular_intensity;
	
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_TWOLOBEPHONG_FXH__)