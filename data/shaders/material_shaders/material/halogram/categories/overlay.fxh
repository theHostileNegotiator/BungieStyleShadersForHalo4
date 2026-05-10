#if !defined(_MATERIALS_SHARED_OVERLAY_FXH__)
#define _MATERIALS_SHARED_OVERLAY_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef overlay_option
// DEFAULT
#define overlay_option None
#endif

#define OVERLAY(overlay_option) OVERLAY_##overlay_option

#define OVERLAY_None										901
#define OVERLAY_Additive								902
#define OVERLAY_Additive_Detail								903
#define OVERLAY_Multiply								904
#define OVERLAY_Multiply_And_Additive_Detail								905

#define GET_OVERLAY(overlay_option) GetOverlay_##overlay_option


/*
CATEGORIES
None
Additive
Additive_Detail
Multiply
Multiply_And_Additive_Detail
*/

// Self Illum

#if (OVERLAY(overlay_option) != OVERLAY_None)

#if (OVERLAY(overlay_option) == OVERLAY_Multiply_And_Additive_Detail)
DECLARE_SAMPLER( overlay_multiply_map, "Overlay Multiply Map", "Overlay Multiply Map", "shaders\default_bitmaps\bitmaps\reference_grids.tif");
#include "next_texture.fxh"
#endif

DECLARE_SAMPLER( overlay_map, "Overlay Map", "Overlay Map", "shaders\default_bitmaps\bitmaps\dither_pattern.tif");
#include "next_texture.fxh"
#if (OVERLAY(overlay_option) == OVERLAY_Additive_Detail) || (OVERLAY(overlay_option) == OVERLAY_Multiply_And_Additive_Detail)
DECLARE_SAMPLER( overlay_detail_map, "Overlay Detail Map", "Overlay Detail Map", "shaders\default_bitmaps\bitmaps\dither_pattern.tif");
#include "next_texture.fxh"
#endif

DECLARE_RGB_COLOR_WITH_DEFAULT(overlay_tint,	"Overlay Tint", "", float3(1.0,1.0,1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(overlay_intensity,	"Overlay Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"

float3 GetOverlay_Additive(
	in s_pixel_shader_input pixel_shader_input, in float3 color_in)
{
	float2 overlay_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_map_transform);
	float4 overlay_color = sample2DGamma(overlay_map, overlay_map_uv);
	
	float3 color_out = color_in + (overlay_tint * overlay_intensity) * overlay_color.rgb;
	
	return color_out;
}

#if (OVERLAY(overlay_option) == OVERLAY_Additive_Detail)
float3 GetOverlay_Additive_Detail(
	in s_pixel_shader_input pixel_shader_input, in float3 color_in)
{
	float2 overlay_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_map_transform);
	float4 overlay_color = sample2DGamma(overlay_map, overlay_map_uv);
	float2 overlay_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_detail_map_transform);
	float4 overlay_detail_color = sample2DGamma(overlay_detail_map, overlay_detail_map_uv);
	
	float3 color_out = color_in + (overlay_tint * overlay_intensity) * overlay_color.rgb * overlay_detail_color.rgb * DETAIL_MULTIPLIER;
	
	return color_out;
}
#endif

float3 GetOverlay_Multiply(
	in s_pixel_shader_input pixel_shader_input, in float3 color_in)
{
	float2 overlay_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_map_transform);
	float4 overlay_color = sample2DGamma(overlay_map, overlay_map_uv);
	
	float3 color_out = color_in * (overlay_tint * overlay_intensity) * overlay_color.rgb;
	
	return color_out;
}

#if (OVERLAY(overlay_option) == OVERLAY_Multiply_And_Additive_Detail)
float3 GetOverlay_Multiply_And_Additive_Detail(
	in s_pixel_shader_input pixel_shader_input, in float3 color_in)
{
	float2 overlay_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_map_transform);
	float4 overlay_color = sample2DGamma(overlay_map, overlay_map_uv);
	float2 overlay_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_detail_map_transform);
	float4 overlay_detail_color = sample2DGamma(overlay_detail_map, overlay_detail_map_uv);
	float2 overlay_multiply_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, overlay_multiply_map_transform);
	float4 overlay_multiply_color = sample2DGamma(overlay_multiply_map, overlay_multiply_map_uv);
	
	float3 color_out = color_in * overlay_multiply_color + (overlay_tint * overlay_intensity) * overlay_color.rgb * overlay_detail_color.rgb * DETAIL_MULTIPLIER;
	
	return color_out;
}
#endif

#endif  // (OVERLAY(overlay_option) != OVERLAY_None)

#endif  // !defined(_MATERIALS_SHARED_OVERLAY_FXH__)