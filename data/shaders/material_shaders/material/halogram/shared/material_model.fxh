#if !defined(_MATERIALS_SHARED_SPECULAR_MODEL_FXH__)
#define _MATERIALS_SHARED_SPECULAR_MODEL_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"
#include "specular_model_core.fxh"

// HS Extra
#include "lighting/specular_models_extrahs.fxh"
#include "lighting/diffuse_models_extrahs.fxh"

#if defined(SPECULAR_MAP)
DECLARE_SAMPLER( specular_map, "Specular Map", "Specular Map", "shaders/default_bitmaps/bitmaps/default_spec.tif");
#include "next_texture.fxh"
#endif

DECLARE_FLOAT_WITH_DEFAULT(diffuse_intensity,		"Diffuse Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_intensity, "Specular Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(specular_tint,		"Final Specular Tint", "", float3(1,1,1));
#include "used_float3.fxh"

#if !defined(FOUR_SPEC_CHANGE_COLOR_MAP)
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
DECLARE_BOOL_WITH_DEFAULT(use_material_texture, "Use Material Texture", "", false);
#include "next_bool_parameter.fxh"
DECLARE_SAMPLER( material_map, "Material Texture", "Material Texture", "shaders/default_bitmaps/bitmaps/default_control.tif");
#include "next_texture.fxh"
DECLARE_FLOAT_WITH_DEFAULT(analytical_roughness,	"Analytical Roughness", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_roughness,	"Area Roughness", "", 0, 1, float(0.0));
#include "used_float.fxh"

DECLARE_FLOAT_WITH_DEFAULT(albedo_blend_normal,	"Albedo Blend Normal", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_blend_glancing,	"Albedo Blend Glancing", "", 0, 1, float(0.0));
#include "used_float.fxh"

// diffuse fill lighting control
#if defined(USE_DIFFUSE_FILL)
DECLARE_FLOAT_WITH_DEFAULT(direct_fill_int,  "Direct Fill Intensity", "", 0, 1, float(0.15));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(indirect_fill_int, "Indirect Fill Intensity", "", 0, 1, float(0.15));
#include "used_float.fxh"
#endif


float3 calc_fresnel(float cos_theta, float3 normal_specular_color, float3 glancing_specular_color, float fresnel_power)
{
	return normal_specular_color + (glancing_specular_color - normal_specular_color) * pow(1 - cos_theta, fresnel_power);
}


float3 GetSpecular(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data shader_data_common, inout float3 envmap_area_specular_only)
{
#if defined(FOUR_SPEC_CHANGE_COLOR_MAP)
	float3 spec_tint = pow(max(specular_tint, 0.0001), 0.45454545);
	float3 normal_spec = ps_material_object_parameters[2].rgb;
	float3 glancing_spec = ps_material_object_parameters[3].rgb;
#else
	float3 normal_spec = pow(max(normal_specular_color, 0.0001), 0.45454545);
	float3 glancing_spec = pow(max(glancing_specular_color, 0.0001), 0.45454545);
#endif

	float3 normal_albedo_specular_color = lerp(normal_spec, shader_data_common.albedo.rgb, albedo_blend_normal);
	float3 glancing_albedo_specular_color = lerp(glancing_spec, shader_data_common.albedo.rgb, albedo_blend_glancing);
	
	float3 specular = 0;
	{
		// Calc D and Visibility
		calc_specular_cook_expand(specular, shader_data_common, shader_data_common.normal, 1.0, normal_albedo_specular_color, glancing_albedo_specular_color, material_parameters);
		specular *= shader_data_common.albedo.a;
	}

	{ // Compute Diffuse
	
	float3 diffuse = 0;
#if defined(USE_DIFFUSE_FILL)
		calc_diffuse_lambert_fill(
					diffuse,
					shader_data_common,
					shader_data_common.normal,
					direct_fill_int,
					indirect_fill_int);
#else
            // using standard lambert model
		calc_diffuse_lambert(diffuse, shader_data_common, shader_data_common.normal);
#endif

		// Store the mask for diffuse reflection
        diffuse_reflection_mask = diffuse;

        // modulate by albedo, color, and intensity
    	diffuse *= albedo.rgb * diffuse_intensity * diffuse_coefficient;
    }
	
	return specular * specular_intensity + diffuse * diffuse_intensity;
}


#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_FXH__)