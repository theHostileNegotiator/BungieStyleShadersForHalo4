#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_DIFFUSEONLY_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_DIFFUSEONLY_FXH__

#include "core/core_types.fxh"
#include "lighting/lighting.fxh"
#include "lighting/vmf.fxh"
#include "lighting/sh.fxh"


DECLARE_FLOAT_WITH_DEFAULT(diffuse_intensity,		"Diffuse Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"

////////////////////////////////////////////////////////////////////////////////
// Lambert diffuse model (N·L)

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

void GetMaterial_Model_Diffuse_Only(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float4 Albedo,
	in float3 Normal,
	in float Specular_Mask,
	out float3 Diffuse,
	out float3 Specular,
	out float EnvironmentContribution,
	out float EnvironmentRoughness,
	inout float3 Envmap_Area_Specular_Only)
{
	Diffuse = float3(0, 0, 0);
	float3 Analytical_Diffuse = float3(0, 0, 0);
	float3 Area_Diffuse = float3(0, 0, 0);
	calc_accum_diffuse(Diffuse, common, Normal, Analytical_Diffuse, Area_Diffuse);
	Diffuse *= diffuse_intensity * Albedo;
	
	Specular = float3(0, 0, 0);
	EnvironmentContribution = 0;
	EnvironmentRoughness = 0;
	Envmap_Area_Specular_Only += float3(0, 0, 0);
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_DIFFUSEONLY_FXH__)