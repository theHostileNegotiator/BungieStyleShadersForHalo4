//
// File:	 srf_blinn.fx
// Author:	 hocoulby
// Date:	 06/16/10
//
// Surface Shader - Standard Blinn
//
// Copyright (c) 343 Industries. All rights reserved.
//
// Notes:
//

#if (bump_option == Standard_Wrinkle) || (bump_option == Detail_Wrinkle)
#define FULL_VERTEX_COLOR
#endif

// Core Includes
#include "core/core.fxh"
#include "engine/engine_parameters.fxh"
#include "lighting/lighting.fxh"

#if (bump_option == Standard_Wrinkle) || (bump_option == Detail_Wrinkle)
#include "operations/color.fxh"
#endif

//.. Artistic Parameters

#include "categories/albedo.fxh"
#include "categories/albedo_detail.fxh"
#include "categories/bump_mapping.fxh"
#include "categories/alpha_test.fxh"
#include "categories/specular_mask.fxh"
#include "categories/material_model.fxh"
#include "categories/environment_mapping.fxh"
#include "categories/self_illumination.fxh"
#include "categories/parallax.fxh"
#include "categories/alpha_blend_source.fxh"

struct s_shader_data {
	s_common_shader_data common;
	
	float2 texcoord_transform;
    float  alpha;
};



void pixel_pre_lighting(
            in s_pixel_shader_input pixel_shader_input,
            inout s_shader_data shader_data)
{
	// PARALLAX
#if (PARALLAX(parallax_option) != PARALLAX_None)
	shader_data.texcoord_transform = GET_PARALLAX(parallax_option)(pixel_shader_input, shader_data.common);
	pixel_shader_input.texcoord.xy = shader_data.texcoord_transform;
#endif
	float2 uv = pixel_shader_input.texcoord.xy;
	float2 color_detail_uv   = pixel_shader_input.texcoord.xy;

	// Albedo and Detail
    {
		// Albedo Color
		shader_data.common.albedo = GET_ALBEDO(albedo_option)(pixel_shader_input);
	}
	
	// We calc bump mapping before detail as we use Albedo Alpha to mask detail blend without the detail alpha
	// Calculate the normal map value
    {
		STATIC_BRANCH
		// Use the base normal map
#if (BUMP_TYPE(bump_option) != BUMP_TYPE_No_Bump)
		shader_data.common.normal = GET_BUMP(bump_option)(pixel_shader_input, shader_data.common);
		// Transform from tangent space to world space
		shader_data.common.normal = normalize(mul(shader_data.common.normal, shader_data.common.tangent_frame));
#else
		shader_data.common.normal = shader_data.common.tangent_frame[2];
#endif
    }
	
	// Detail
	{
#if (DETAIL_TYPE(detail_option) != DETAIL_TYPE_None)
		shader_data.common.albedo = GET_DETAIL(detail_option)(pixel_shader_input, shader_data.common.albedo);
#endif
	}
	// THIS NEEDS TO HAPPEN ON SOME UNKNOWN GROUNDS
	shader_data.alpha = shader_data.common.albedo.w;
	
	// Specular Mask
	{
		float specular_mask = 1.0f;
#if (SPECULAR_MASK(specular_mask_option) != SPECULAR_MASK_None)
		specular_mask = GET_SPECULAR_MASK(specular_mask_option)(pixel_shader_input, shader_data.common.albedo);
#endif
		shader_data.common.shaderValues.x = specular_mask;
	}
	
	// Alpha Test
	{
#if (ALPHA_TEST(alpha_test_option) != ALPHA_TEST_Off)
		float alphatest_map = GET_ALPHA_TEST(alpha_test_option)(pixel_shader_input);
#endif
	}
}


float4 pixel_lighting(
	        in s_pixel_shader_input pixel_shader_input,
            inout s_shader_data shader_data)
{
#if (PARALLAX(parallax_option) != PARALLAX_None)
	pixel_shader_input.texcoord.xy = shader_data.texcoord_transform;
#endif
	float2 uv = pixel_shader_input.texcoord.xy;

    // input from s_shader_data
    float4 albedo         = shader_data.common.albedo;
	// WHY DO I NEED TO DO THIS?
	albedo.w              = shader_data.alpha;
    float3 normal         = shader_data.common.normal;

	float specular_mask = shader_data.common.shaderValues.x;;

	float3 diffuse = 0;
	float3 specular = 0;
	float environment_contribution = 0;
	float environment_roughness = 0;
	float3 envmap_area_specular_only = 0;

#if (ENVMAP_TYPE(environment_mapping_option) != ENVMAP_TYPE_None)
	envmap_area_specular_only = CalcEnvMap_Analytical_Light(shader_data.common, normal);
#endif

#if (MATERIAL_MODEL(material_model_option) != MATERIAL_MODEL_None)
	GET_MATERIAL(material_model_option)(
		pixel_shader_input,
		shader_data.common,
		albedo,
		normal,
		specular_mask,
		diffuse,
		specular,
		environment_contribution,
		environment_roughness,
		envmap_area_specular_only);
#endif

	float3 environment = 0;
#if (ENVMAP_TYPE(environment_mapping_option) != ENVMAP_TYPE_None)
	environment = GET_ENVMAP(environment_mapping_option)(pixel_shader_input, shader_data.common, normal, environment_contribution, envmap_area_specular_only, environment_roughness);
#endif

	specular *= specular_mask;
	environment *= specular_mask;
	
	float3 self_illumination = 0;
#if (SELF_ILLUM_TYPE(self_illumination_option) != SELF_ILLUM_TYPE_None)
	self_illumination = GET_SELF_ILLUM(self_illumination_option)(pixel_shader_input, shader_data.common, albedo.xyz);
#endif

	// OPACITY
	float final_opacity = 1.0;
	float opacity_specular_scale = 1.0;
	final_opacity = GET_BLEND_SOURCE(alpha_blend_source_option)(pixel_shader_input, shader_data.common, albedo.w, normal, opacity_specular_scale);
	
	specular *= opacity_specular_scale;
	environment *= opacity_specular_scale;
	
	//.. Finalize Output Color
    float4 out_color;
	out_color.rgb = diffuse + specular + environment + self_illumination;
	out_color.a   = final_opacity;

	return out_color;
}


#include "techniques.fxh"