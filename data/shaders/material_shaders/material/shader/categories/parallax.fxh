#if !defined(_MATERIALS_SHARED_PARALLAX_FXH__)
#define _MATERIALS_SHARED_PARALLAX_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef parallax_option
// DEFAULT
#define parallax_option None
#endif

#define PARALLAX(parallax_option) PARALLAX_##parallax_option

#define PARALLAX_None										901
#define PARALLAX_Simple										902
#define PARALLAX_Interpolated								903
#define PARALLAX_Simple_Detail								904

#define GET_PARALLAX(parallax_option) GetParallax_##parallax_option


/*
CATEGORIES
Off
Simple
Interpolated
Simple_Detail
*/

// Self Illum

#if (PARALLAX(parallax_option) != PARALLAX_None)

DECLARE_SAMPLER( height_map, "Parallax Height Map", "Parallax Height Map", "shaders/default_bitmaps/bitmaps/gray_50_percent_linear.tif");
#include "next_texture.fxh"
DECLARE_FLOAT_WITH_DEFAULT(height_scale,	"Parallax Height Scale", "", 0, 1, float(0.1));
#include "used_float.fxh"
#if (PARALLAX(parallax_option) == PARALLAX_Simple_Detail)
DECLARE_SAMPLER( height_scale_map, "Parallax Height Scale Map", "Parallax Height Scale Map", "shaders/default_bitmaps/bitmaps/gray_50_percent_linear.tif");
#include "next_texture.fxh"
#endif

float2 GetParallax_Simple(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	float2 height_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, height_map_transform);
	float height = sample2D(height_map, height_map_uv).g;
	
	float3 view_dir_in_tangent_space = mul(common.tangent_frame, normalize(-common.view_dir_distance.xyz));
	view_dir_in_tangent_space.z = max(view_dir_in_tangent_space, 0.8f);
	view_dir_in_tangent_space = normalize(view_dir_in_tangent_space);
	
	height = (height - 0.5) * height_scale;
	
	float2 parallax_offset= view_dir_in_tangent_space.xy * height / view_dir_in_tangent_space.z;
	float2 parallax_texcoord= height_map_uv + parallax_offset;

	parallax_texcoord= (parallax_texcoord - height_map_transform.zw) / height_map_transform.xy;
	
	return parallax_texcoord;
}

float2 GetParallax_Interpolated(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	float2 height_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, height_map_transform);
	float height_1 = sample2D(height_map, height_map_uv).g;
	
	float3 view_dir_in_tangent_space = mul(common.tangent_frame, normalize(-common.view_dir_distance.xyz));
	view_dir_in_tangent_space.z = max(view_dir_in_tangent_space, 0.8f);
	view_dir_in_tangent_space = normalize(view_dir_in_tangent_space);
	
	float cur_height = 0;
	height_1 = (height_1 - 0.5) * height_scale;
	float height_difference= height_1 - cur_height;
	float2 step_offset= height_difference * view_dir_in_tangent_space.xy;

	float2 parallax_texcoord= height_map_uv + step_offset;
	cur_height= height_difference * view_dir_in_tangent_space.z;
	
	float height_2 = sample2D(height_map, parallax_texcoord).g;
	height_2 = (height_2 - 0.5) * height_scale;
	
	height_difference= height_2 - cur_height;
	if (sign(height_difference) != sign(height_1 - cur_height))
	{
		float pct= height_1 / (cur_height - height_2 + height_1);
		parallax_texcoord= height_map_uv + pct * step_offset;
	}
	else
	{
		parallax_texcoord= parallax_texcoord + height_difference * view_dir_in_tangent_space.xy;		// view_dir_in_tangent_space.xy
//		float height_2= height_1 + height_difference * view_dir_in_tangent_space.z;
	}
	
	parallax_texcoord= (parallax_texcoord - height_map_transform.zw) / height_map_transform.xy;
	
	return parallax_texcoord;
}

#if (PARALLAX(parallax_option) == PARALLAX_Simple_Detail)
float2 GetParallax_Simple_Detail(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	float2 height_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, height_map_transform);
	float height = sample2D(height_map, height_map_uv).g;
	
	float2 height_scale_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, height_scale_map_transform);
	float height_scale_texture = sample2D(height_scale_map, height_scale_map_uv).g;
	
	float3 view_direction_in_tangent_space = mul(common.tangent_frame, normalize(-common.view_dir_distance.xyz));
	view_direction_in_tangent_space.z = max(view_direction_in_tangent_space, 0.8f);
	view_direction_in_tangent_space = normalize(view_direction_in_tangent_space);
	
	height = (height - 0.5) * height_scale_texture * height_scale;
	
	float2 parallax_offset= view_direction_in_tangent_space.xy * height / view_direction_in_tangent_space.z;
	float2 parallax_texcoord= height_map_uv + parallax_offset;

	parallax_texcoord= (parallax_texcoord - height_map_transform.zw) / height_map_transform.xy;
	
	return parallax_texcoord;
}
#endif

#endif  // (PARALLAX(self_illumination_option) != PARALLAX_None)

#endif  // !defined(_MATERIALS_SHARED_PARALLAX_FXH__)