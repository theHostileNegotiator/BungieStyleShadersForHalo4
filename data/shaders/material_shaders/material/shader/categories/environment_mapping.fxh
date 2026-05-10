#if !defined(_MATERIALS_SHARED_ENVMAP_FXH__)
#define _MATERIALS_SHARED_ENVMAP_FXH__

#include "core/core_types.fxh"
#include "lighting/lighting.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef environment_mapping_option
// DEFAULT
#define environment_mapping_option None
#endif

#define ENVMAP_TYPE(environment_mapping_option) ENVMAP_TYPE_##environment_mapping_option

#define ENVMAP_TYPE_None												701
#define ENVMAP_TYPE_Per_Pixel											702
#define ENVMAP_TYPE_From_Flat_Texture									703
#define ENVMAP_TYPE_From_Flat_Texture_As_Cubemap						704

#define GET_ENVMAP(environment_mapping_option) GetEnvironmentMap_##environment_mapping_option


/*
CATEGORIES
None
PerPixel
--Dynamic--
From_Flat_Texture
*/

#if (ENVMAP_TYPE(environment_mapping_option) != ENVMAP_TYPE_None)

// Reflection
#if (ENVMAP_TYPE(environment_mapping_option) == ENVMAP_TYPE_Per_Pixel)
DECLARE_SAMPLER_CUBE(reflection_map,  "Reflection Map", "", "shaders/default_bitmaps/bitmaps/default_cube.tif")
#elif (ENVMAP_TYPE(environment_mapping_option) == ENVMAP_TYPE_From_Flat_Texture)
DECLARE_SAMPLER(reflection_map, "Reflection Map", "Reflection Map", "shaders/default_bitmaps/bitmaps/default_spec.tif")
#endif
#include "next_texture.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(reflection_color,	"Reflection Color", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(reflection_intensity,		"Reflection Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(reflection_roughness_scale,		"Reflection Roughness Scale", "", 0, 2, float(1));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(reflection_roughness_offset,		"Reflection Roughness Offset", "", 0, 1, float(0.5));
#include "used_float.fxh"

float3 CalcEnvMap_Analytical_Light(in s_common_shader_data common, in float3 Normal)
{
	float raised_analytical_light_maximum = 1;
	float raised_analytical_light_minimum = 0.1;

	float raised_analytical_light_equation_a= (raised_analytical_light_maximum-raised_analytical_light_minimum)/2;
	float raised_analytical_light_equation_b= (raised_analytical_light_maximum+raised_analytical_light_minimum)/2;
	
	float3 raised_analytical_light_equation_ab = float3(raised_analytical_light_equation_a, raised_analytical_light_equation_b, 1);
	float3 envmap_analytical_specular_only = 0;
	
	for (int light_index= 0; light_index < MAX_LIGHTING_COMPONENTS; light_index++)
	{
		float LdotN = saturate(dot(Normal, common.lighting_data.light_direction_specular_scalar[light_index].xyz));
		float raised_analytical_dot_product = saturate(LdotN * raised_analytical_light_equation_a + raised_analytical_light_equation_b);
		envmap_analytical_specular_only += (raised_analytical_dot_product * common.lighting_data.light_intensity_diffuse_scalar[light_index].rgb * common.lighting_data.light_intensity_diffuse_scalar[light_index].a * 0.25);
	}
	
	// VMF
	const float sqrtPi = 1.7724538509055160272981674833411f;
	const float sqrt3 = 1.7320508075688772935274463415059f;
	const float fC0 = 1.0f / (2.0f * sqrtPi);
	const float fC1 = sqrt3 / (3.0f * sqrtPi);
	
	float3 vmf_light_analytical = 0;
	
	float3 direct_light_dir = common.lighting_data.vmf_data.coefficients[0].xyz;
	{
		float LdotN = saturate(dot(Normal * fC1, direct_light_dir));
		float raised_analytical_dot_product = saturate(LdotN * raised_analytical_light_equation_a + raised_analytical_light_equation_b);
		vmf_light_analytical += (raised_analytical_dot_product * common.lighting_data.vmf_data.coefficients[1].rgb * 0.25);
	}

#if defined(xenon) || (DX_VERSION == 11)
	const float directLightingMinimumForShadows = ps_bsp_lightmap_scale_constants.y;
#else
	const float directLightingMinimumForShadows = 0.3f;
#endif
	float shadowterm = saturate(common.lighting_data.shadow_mask.g + directLightingMinimumForShadows);

	vmf_light_analytical *= lerp(shadowterm, 1.0f, common.lighting_data.savedAnalyticScalar);

	float3 indirect_light_dir = common.lighting_data.vmf_data.coefficients[2].xyz;
	{
		float LdotN = saturate(dot(Normal * fC1, indirect_light_dir));
		float raised_analytical_dot_product = saturate(LdotN * raised_analytical_light_equation_a + raised_analytical_light_equation_b);
		vmf_light_analytical += (raised_analytical_dot_product * common.lighting_data.vmf_data.coefficients[3].rgb * 0.25);
	}
	
	envmap_analytical_specular_only += vmf_light_analytical;
	
	return envmap_analytical_specular_only;
}

#if (ENVMAP_TYPE(environment_mapping_option) == ENVMAP_TYPE_Per_Pixel)
//envmap_area_specular_only
float3 GetEnvironmentMap_Per_Pixel(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Normal, float environment_contribution, float3 envmap_area_specular_only, float roughness)
{
	// sample reflection
	float3 view = common.view_dir_distance.xyz;

	float3 rVec = reflect(view, Normal);
	float offset_env_reflection_lod = ((roughness * reflection_roughness_scale)+(reflection_roughness_offset-0.5)*2)*4;
	float lod = max(0, offset_env_reflection_lod);
	float4 reflectionMap = sampleCUBELOD(reflection_map, rVec, lod, true);

	return (reflectionMap.xyz * reflectionMap.a * environment_contribution * envmap_area_specular_only * pow(max(reflection_color, 0.0001), 0.45454545) * reflection_intensity);
}
#endif

#endif // (ENVMAP_TYPE(environment_mapping_option) != ENVMAP_TYPE_None)

#endif  // !defined(_MATERIALS_SHARED_ENVMAP_FXH__)