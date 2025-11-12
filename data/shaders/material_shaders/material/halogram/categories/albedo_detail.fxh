#if !defined(_MATERIALS_SHARED_ALBEDO_DETAIL_FXH__)
#define _MATERIALS_SHARED_ALBEDO_DETAIL_FXH__

#define DETAIL_MULTIPLIER 4.59479f		// 4.59479f == 2 ^ 2.2  (sRGB gamma)

// DETAIL CATEGORIES
#ifndef detail_option
// DEFAULT
#define detail_option None
#endif

#define DETAIL_TYPE(detail_option) DETAIL_TYPE_##detail_option

#define DETAIL_TYPE_None										201
#define DETAIL_TYPE_Detail										202
#define DETAIL_TYPE_Two_Detail									203
#define DETAIL_TYPE_Two_Detail_Blend							204
#define DETAIL_TYPE_Two_Detail_Overlay							205
#define DETAIL_TYPE_Two_Detail_Black_Point						206
#define DETAIL_TYPE_Three_Detail_Blend							207

#define GET_DETAIL(detail_option) GetAlbedo_##detail_option

/*
CATEGORIES
None
Detail
Two_Detail
Two_Detail_Blend
Two_Detail_Overlay
Two_Detail_Black_Point
Three_Detail_Blend
*/

#if (DETAIL_TYPE(detail_option) != DETAIL_TYPE_None)

DECLARE_SAMPLER(color_detail_map,		"Color Detail Map", "Color Detail Map", "shaders/default_bitmaps/bitmaps/default_detail.tif");
#include "next_texture.fxh"

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail) || (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Blend) || (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Overlay) || (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Black_Point) || (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Three_Detail_Blend)
DECLARE_SAMPLER(color_detail2_map,		"Color Detail Map 2", "Color Detail Map 2", "shaders/default_bitmaps/bitmaps/default_detail.tif");
#include "next_texture.fxh"
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Three_Detail_Blend)
DECLARE_SAMPLER(color_detail3_map,		"Color Detail Map 3", "Color Detail Map 3", "shaders/default_bitmaps/bitmaps/default_detail.tif");
#include "next_texture.fxh"
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Overlay)
DECLARE_SAMPLER(color_detail_overlay,		"Color Detail Overlay", "Color Detail Overlay", "shaders/default_bitmaps/bitmaps/default_detail.tif");
#include "next_texture.fxh"
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Blend) || (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Three_Detail_Blend)
DECLARE_FLOAT_WITH_DEFAULT(blend_alpha,		"Blend Alpha", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Detail)
float4 GetAlbedo_Detail(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo_Color)
{
	float2 color_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_map_transform);
	float4 color_detail = sample2DGamma(color_detail_map, color_detail_map_uv);
	
	color_detail.xyz *= DETAIL_MULTIPLIER;
	
	return Albedo_Color * color_detail;
}
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail)
float4 GetAlbedo_Two_Detail(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo_Color)
{
	float2 color_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_map_transform);
	float4 color_detail = sample2DGamma(color_detail_map, color_detail_map_uv);
	float2 color_detail2_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail2_map_transform);
	float4 color_detail2 = sample2DGamma(color_detail2_map, color_detail2_map_uv);
	
	color_detail.xyz *= color_detail2.xyz * DETAIL_MULTIPLIER * DETAIL_MULTIPLIER;
	
	return Albedo_Color * color_detail;
}
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Blend)
float4 GetAlbedo_Two_Detail_Blend(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo_Color)
{
	float2 color_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_map_transform);
	float4 color_detail = sample2DGamma(color_detail_map, color_detail_map_uv);
	float2 color_detail2_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail2_map_transform);
	float4 color_detail2 = sample2DGamma(color_detail2_map, color_detail2_map_uv);
	
	float detail_blend = saturate(Albedo_Color.w * blend_alpha);
	color_detail = (1 - detail_blend) * color_detail + detail_blend * color_detail2;
	
	color_detail.xyz *= DETAIL_MULTIPLIER;
	
	return Albedo_Color * color_detail;
}
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Overlay)
void GetAlbedo_Two_Detail_Overlay(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo_Color)
{
	float2 color_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_map_transform);
	float4 color_detail = sample2DGamma(color_detail_map, color_detail_map_uv);
	float2 color_detail2_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail2_map_transform);
	float4 color_detail2 = sample2DGamma(color_detail2_map, color_detail2_map_uv);

	float2 color_detail_overlay_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_overlay_transform);
	float4 detail_overlay = sample2DGamma(color_detail_overlay, color_detail_overlay_uv);
	
	float4 detail_blend= (1.0f-base.w)*color_detail + base.w*color_detail2;

	albedo.xyz= base.xyz * (DETAIL_MULTIPLIER * DETAIL_MULTIPLIER) * detail_blend.xyz * detail_overlay.xyz;
	albedo.w= detail_blend.w * detail_overlay.w;

	apply_pc_albedo_modifier(albedo, normal);
}
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Two_Detail_Black_Point)
// float apply_black_point(float black_point, float alpha)
// {
	// float mid_point= (black_point+1.0f)/2.0f;
	// return mid_point*saturate((alpha-black_point)/(mid_point-black_point)) 
		// + saturate(alpha-mid_point);	// faster than a branch
// }

// float4 GetAlbedo_Two_Detail_Black_Point(
	// in s_pixel_shader_input pixel_shader_input, in float4 Albedo_Color)
// {
	// float2 color_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_map_transform);
	// float4 color_detail = sample2DGamma(color_detail_map, color_detail_map_uv);
	// float2 color_detail2_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail2_map_transform);
	// float4 color_detail2 = sample2DGamma(color_detail2_map, color_detail2_map_uv);
	
	// color_detail.xyz *= color_detail2.xyz * DETAIL_MULTIPLIER * DETAIL_MULTIPLIER;
	// albedo.w = apply_black_point(albedo.w, color_detail.w * color_detail2.w)
	
	// return color_detail;
// }
#endif

#if (DETAIL_TYPE(detail_option) == DETAIL_TYPE_Three_Detail_Blend)
float4 GetAlbedo_Three_Detail_Blend(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo_Color)
{
	float2 color_detail_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail_map_transform);
	float4 color_detail = sample2DGamma(color_detail_map, color_detail_map_uv);
	float2 color_detail2_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail2_map_transform);
	float4 color_detail2 = sample2DGamma(color_detail2_map, color_detail2_map_uv);
	float2 color_detail3_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_detail3_map_transform);
	float4 color_detail3 = sample2DGamma(color_detail3_map, color_detail3_map_uv);
	
	float detail_blend = blend_alpha; // saturate(albedo_color.w * blend_alpha);
	float blend1= saturate(2.0f*detail_blend);
	float blend2= saturate(2.0f*detail_blend - 1.0f);

	float4 first_blend=  (1.0f-blend1)*color_detail		+ blend1*color_detail2;
	float4 second_blend= (1.0f-blend2)*first_blend	+ blend2*color_detail3;

	color_detail = DETAIL_MULTIPLIER * second_blend;
	
	return color_detail;
}
#endif

#endif  // (DETAIL_TYPE(detail_option) != DETAIL_TYPE_None)

#endif  // !defined(_MATERIALS_SHARED_ALBEDO_DETAIL_FXH__)