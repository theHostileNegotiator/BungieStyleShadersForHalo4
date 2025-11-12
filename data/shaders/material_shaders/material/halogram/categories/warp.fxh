#if !defined(_MATERIALS_SHARED_PARALLAX_FXH__)
#define _MATERIALS_SHARED_PARALLAX_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef warp_option
// DEFAULT
#define warp_option None
#endif

#define WARP(warp_option) WARP_##warp_option

#define WARP_None										901
#define WARP_FromTexture								902
#define WARP_SimpleParallax								903

#define GET_WARP(warp_option) GetWarp_##warp_option


/*
CATEGORIES
None
FromTexture
SimpleParallax
*/

// Self Illum

#if (WARP(warp_option) != WARP_None)

#if (WARP(warp_option) == WARP_FromTexture)
DECLARE_SAMPLER( warp_map, "Warp Map", "Warp Map", "shaders\default_bitmaps\bitmaps\color_black_alpha_black.tif");
#include "next_texture.fxh"
DECLARE_FLOAT_WITH_DEFAULT(warp_amount_x,	"Warp Amount X", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(warp_amount_y,	"Warp Amount Y", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif
#if (WARP(warp_option) == WARP_SimpleParallax)
DECLARE_SAMPLER( height_map, "Parallax Height Map", "Parallax Height Map", "shaders\default_bitmaps\bitmaps\gray_50_percent_linear.tif");
#include "next_texture.fxh"
DECLARE_FLOAT_WITH_DEFAULT(height_scale,	"Parallax Height Scale", "", 0, 1, float(0.1));
#include "used_float.fxh"
#endif

#if (WARP(warp_option) == WARP_FromTexture)
float2 GetWarp_FromTexture(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	float2 warp_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, warp_map_transform);
	float2 warp = sample2D(warp_map, warp_map_uv).xy * float2(warp_amount_x, warp_amount_y);
	
	float2 parallax_texcoord= pixel_shader_input.texcoord.xy + warp;
	
	return parallax_texcoord;
}
#endif

#if (WARP(warp_option) == WARP_SimpleParallax)
float2 GetWarp_SimpleParallax(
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
#endif

#endif  // (WARP(warp_option) != WARP_None)

#endif  // !defined(_MATERIALS_SHARED_PARALLAX_FXH__)