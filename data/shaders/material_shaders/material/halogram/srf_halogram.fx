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

#define DISABLE_LIGHTING_TANGENT_FRAME
#define DISABLE_LIGHTING_VERTEX_COLOR

// Core Includes
#include "core/core.fxh"
#include "engine/engine_parameters.fxh"
#include "lighting/lighting.fxh"

//.. Artistic Parameters

#include "categories/albedo.fxh"
#include "categories/albedo_detail.fxh"
#include "categories/self_illumination.fxh"
#include "categories/warp.fxh"
#include "categories/overlay.fxh"
#include "categories/edge_fade.fxh"

#if (EDGE_FADE(edge_fade_option) == EDGE_FADE_Simple)
DECLARE_RGB_COLOR_WITH_DEFAULT(edge_fade_edge_tint,	"Edge Fade Edge Tint", "", float3(0.0,0.0,0.0));
#include "used_float3.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(edge_fade_center_tint,	"Edge Fade Center Tint", "", float3(1.0,1.0,1.0));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(edge_fade_power,		"Edge Fade Value", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif

#include "categories/alpha_blend_source.fxh"

struct s_shader_data {
	s_common_shader_data common;

    float2 texcoord_transform;
	float alpha;
};



void pixel_pre_lighting(
            in s_pixel_shader_input pixel_shader_input,
            inout s_shader_data shader_data)
{
	// WARP
#if (WARP(warp_option) != WARP_None)
	shader_data.texcoord_transform = GET_WARP(warp_option)(pixel_shader_input, shader_data.common);
	pixel_shader_input.texcoord.xy = shader_data.texcoord_transform;
#endif
	// Calculate the normal map value
    {
		STATIC_BRANCH
		shader_data.common.normal = shader_data.common.tangent_frame[2];
    }

	// Albedo and Detail
    {
		// Albedo Color
		shader_data.common.albedo = GET_ALBEDO(albedo_option)(pixel_shader_input);
		// Detail
#if (DETAIL_TYPE(detail_option) != DETAIL_TYPE_None)
		shader_data.common.albedo = GET_DETAIL(detail_option)(pixel_shader_input, shader_data.common.albedo);
#endif
		
		// THIS NEEDS TO HAPPEN ON SOME UNKNOWN GROUNDS
		shader_data.alpha = shader_data.alpha;
	}
}


float4 pixel_lighting(
	        in s_pixel_shader_input pixel_shader_input,
            inout s_shader_data shader_data)
{
	// WARP
#if (WARP(warp_option) != WARP_None)
	pixel_shader_input.texcoord.xy = shader_data.texcoord_transform;
#endif
	float2 uv = pixel_shader_input.texcoord.xy;

    // input from s_shader_data
    float4 albedo         = shader_data.common.albedo;
	// WHY DO I NEED TO DO THIS?
	albedo.w              = shader_data.alpha;
    float3 normal         = shader_data.common.normal;

	float3 diffuse = 0;

	float3 self_illumination = 0;
#if (SELF_ILLUM_TYPE(self_illumination_option) != SELF_ILLUM_TYPE_None)
	self_illumination = GET_SELF_ILLUM(self_illumination_option)(pixel_shader_input, shader_data.common, albedo.xyz);
#endif

	// OPACITY
	float final_opacity = 1.0;
	float opacity_specular_scale = 1.0;
	final_opacity = GET_BLEND_SOURCE(alpha_blend_source_option)(pixel_shader_input, shader_data.common, albedo.w, normal, opacity_specular_scale);
	
	//.. Finalize Output Color
    float4 out_color;
	out_color.rgb = diffuse + self_illumination;
	
#if (OVERLAY(overlay_option) != OVERLAY_None)
	out_color.rgb = GET_OVERLAY(overlay_option)(pixel_shader_input, out_color.rgb);
#endif

#if (EDGE_FADE(edge_fade_option) == EDGE_FADE_Simple)
	float3 view = -shader_data.common.view_dir_distance.xyz;
	float3 Normal = shader_data.common.normal;
	float3 view_dot_normal = dot(view, Normal);
	
	float fade_alpha= pow(abs(view_dot_normal), edge_fade_power);
	out_color.rgb *= lerp(pow(max(edge_fade_edge_tint, 0.000001), 0.45454545), pow(max(edge_fade_center_tint, 0.000001), 0.45454545), fade_alpha);
#endif

	out_color.a   = final_opacity;

	return out_color;
}


#include "techniques.fxh"