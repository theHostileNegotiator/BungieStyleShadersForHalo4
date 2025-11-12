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


void calc_envmap_analytical_initializer(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float3 raised_analytical_light_equation)
{
	specular = 0.0f;

#if (defined(xenon) || (DX_VERSION == 11)) && !defined(DISABLE_VMF)

	if (common.lighting_mode != LM_PER_PIXEL_FLOATING_SHADOW_SIMPLE && common.lighting_mode != LM_PER_PIXEL_SIMPLE)
	{
		float4 direction_specular_scalar= common.lighting_data.light_direction_specular_scalar[0];
		float3 intensity= common.lighting_data.light_intensity_diffuse_scalar[0].rgb;

		float3 H[3] = {
			normalize(VMFGetVector(common.lighting_data.vmf_data, 0) - common.view_dir_distance.xyz),
			normalize(VMFGetVector(common.lighting_data.vmf_data, 1) - common.view_dir_distance.xyz),
			normalize(direction_specular_scalar.xyz - common.view_dir_distance.xyz) };
		float3 LdotN = float3(
			dot(VMFGetVector(common.lighting_data.vmf_data, 0), normal),
			dot(VMFGetVector(common.lighting_data.vmf_data, 1), normal),
			dot(direction_specular_scalar.xyz, normal));
		float3 HdotV = float3(
			dot(H[0], -common.view_dir_distance.xyz),
			dot(H[1], -common.view_dir_distance.xyz),
			dot(H[2], -common.view_dir_distance.xyz));

		float raised_analytical_light_equation_a = raised_analytical_light_equation.x;
		float raised_analytical_light_equation_b = raised_analytical_light_equation.y;

		float3 raised_analytical_dot_product= saturate(LdotN*raised_analytical_light_equation_a+raised_analytical_light_equation_b);

		float3 analytic_specular_radiance = raised_analytical_dot_product * 0.25f;// * lighting_coefficients[2].w;

		float3 vmfSpecular = 
			VMFSpecularCustomEvaluateNoClamp(common.lighting_data.vmf_data, analytic_specular_radiance.x, 0) +
			VMFSpecularCustomEvaluateNoClamp(common.lighting_data.vmf_data, analytic_specular_radiance.y, 1);

		if (common.lighting_data.light_component_count > 0)
		{
			vmfSpecular += intensity * direction_specular_scalar.w * analytic_specular_radiance.z;
		}

		specular = vmfSpecular;
	}

#endif
}

void calc_envmap_analytical_inner_loop(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float3 raised_analytical_light_equation,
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

		float3 H = normalize(direction_specular_scalar.xyz - common.view_dir_distance.xyz);
		float LdotN = saturate(dot(direction_specular_scalar.xyz, normal));
		float HdotV = saturate(dot(-common.view_dir_distance.xyz, H));

		float raised_analytical_light_equation_a = raised_analytical_light_equation.x;
		float raised_analytical_light_equation_b = raised_analytical_light_equation.y;

		float raised_analytical_dot_product= saturate(LdotN*raised_analytical_light_equation_a+raised_analytical_light_equation_b);

		float analytic_specular_radiance = raised_analytical_dot_product * 0.25f;// * lighting_coefficients[2].w;

		specular += analytic_specular_radiance * intensity * direction_specular_scalar.w;
	}
}

MAKE_ACCUMULATING_LOOP_2(float3, calc_envmap_analytical, float3, float3, MAX_LIGHTING_COMPONENTS);

float3 CalcEnvMap_Analytical_Light(in s_common_shader_data common, in float3 Normal)
{
	float raised_analytical_light_maximum = 1;
	float raised_analytical_light_minimum = 0.1;

	float raised_analytical_light_equation_a= (raised_analytical_light_maximum-raised_analytical_light_minimum)/2;
	float raised_analytical_light_equation_b= (raised_analytical_light_maximum+raised_analytical_light_minimum)/2;
	
	float3 raised_analytical_light_equation_ab = float3(raised_analytical_light_equation_a, raised_analytical_light_equation_b, 1);
	float3 envmap_analytical_specular_only = 0;
	
	calc_envmap_analytical(envmap_analytical_specular_only, common, Normal, raised_analytical_light_equation_ab);
	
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