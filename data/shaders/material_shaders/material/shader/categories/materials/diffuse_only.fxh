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
	calc_diffuse_lambert2(Diffuse, common, Normal);
	Diffuse *= diffuse_intensity * Albedo;
	
	Specular = float3(0, 0, 0);
	EnvironmentContribution = 0;
	EnvironmentRoughness = 0;
	Envmap_Area_Specular_Only += float3(0, 0, 0);
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_DIFFUSEONLY_FXH__)