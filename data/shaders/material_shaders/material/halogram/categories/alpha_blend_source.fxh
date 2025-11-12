#if !defined(_MATERIALS_SHARED_ALPHA_BLEND_SOURCE_FXH__)
#define _MATERIALS_SHARED_ALPHA_BLEND_SOURCE_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef alpha_blend_source_option
// DEFAULT
#define alpha_blend_source_option Albedo_Alpha_Without_Fresnel
#endif

#define BLEND_SOURCE(alpha_blend_source_option) BLEND_SOURCE_##alpha_blend_source_option

#define BLEND_SOURCE_Albedo_Alpha_Without_Fresnel						1101
#define BLEND_SOURCE_Albedo_Alpha										1102
#define BLEND_SOURCE_Opacity_Map_Alpha									1103
#define BLEND_SOURCE_Opacity_Map_RGB									1104
#define BLEND_SOURCE_Opacity_Map_Alpha_And_Albedo_Alpha					1105

#define GET_BLEND_SOURCE(alpha_blend_source_option) GetBlendSource_##alpha_blend_source_option

#define ALPHA_BLEND_SOURCE(source)		BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_##source


/*
CATEGORIES
From_Albedo_Alpha_Without_Fresnel
From_Albedo_Alpha
From_Opacity_Map_Alpha
From_Opacity_Map_RGB
From_Opacity_Map_Alpha_And_Albedo_Alpha
*/

// Self Illum

#if (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Opacity_Map_Alpha) || (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Opacity_Map_RGB) || (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Opacity_Map_Alpha_And_Albedo_Alpha)
DECLARE_SAMPLER( opacity_texture, "Opacity Texture", "Opacity Texture", "shaders\default_bitmaps\bitmaps\color_white.tif");
#include "next_texture.fxh"
#endif
#if (BLEND_SOURCE(alpha_blend_source_option) != BLEND_SOURCE_Albedo_Alpha_Without_Fresnel)
DECLARE_FLOAT_WITH_DEFAULT(opacity_fresnel_coefficient,	"Opacity Fresnel Coefficient", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(opacity_fresnel_curve_steepness,	"Opacity Fresnel Curve Steepness", "", 0, 1, float(3.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(opacity_fresnel_curve_bias,	"Opacity Fresnel Curve Bias", "", 0, 1, float(0.0));
#include "used_float.fxh"
#endif

static float calc_fresnel_opacity(
	in float fresnel_coefficient,
	in float fresnel_curve_steepness,
	in float fresnel_curve_bias,
	in float3 surface_normal,
	in float3 view_dir)
{
	const float n_dot_v= dot(surface_normal, view_dir);
	float fresnel_opacity=
			fresnel_coefficient* pow(saturate(1.0 - n_dot_v), fresnel_curve_steepness) +
			fresnel_curve_bias;
	if (n_dot_v > 0.0)
		return saturate(fresnel_opacity);
	else
		return 0.0f;
}

float GetBlendSource_Albedo_Alpha_Without_Fresnel(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, in float Albedo_W, in float3 Normal, out float Specular_Scalar)
{
	Specular_Scalar = 1.0;
	return Albedo_W;
}

#if (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Albedo_Alpha)
float GetBlendSource_Albedo_Alpha(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, in float Albedo_W, in float3 Normal, out float Specular_Scalar)
{
	float fresnel_opacity = calc_fresnel_opacity(opacity_fresnel_coefficient, opacity_fresnel_curve_steepness, opacity_fresnel_curve_bias, Normal, -common.view_dir_distance.xyz);
	Specular_Scalar = 1.0 + fresnel_opacity;
	return 1.0f - (1 - Albedo_W)*(1 - fresnel_opacity);
}
#endif

#if (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Opacity_Map_Alpha)
float GetBlendSource_Opacity_Map_Alpha(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, in float Albedo_W, in float3 Normal, out float Specular_Scalar)
{
	float2 opacity_texture_uv = transform_texcoord(pixel_shader_input.texcoord.xy, opacity_texture_transform);
	float4 opacity_map = sample2D(opacity_texture, opacity_texture_uv);

	float fresnel_opacity = calc_fresnel_opacity(opacity_fresnel_coefficient, opacity_fresnel_curve_steepness, opacity_fresnel_curve_bias, Normal, -common.view_dir_distance.xyz);

	Specular_Scalar = 1.0 + fresnel_opacity;
	return 1.0f - (1 - opacity_map.a)*(1 - fresnel_opacity);
}
#endif

#if (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Opacity_Map_RGB)
float GetBlendSource_Opacity_Map_RGB(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, in float Albedo_W, in float3 Normal, out float Specular_Scalar)
{
	float2 opacity_texture_uv = transform_texcoord(pixel_shader_input.texcoord.xy, opacity_texture_transform);
	float4 opacity_map = sample2D(opacity_texture, opacity_texture_uv);

	float monochorme= dot(opacity.rgb, float3(0.2126f, 0.7152f, 0.0722f));
	float fresnel_opacity = calc_fresnel_opacity(opacity_fresnel_coefficient, opacity_fresnel_curve_steepness, opacity_fresnel_curve_bias, Normal, -common.view_dir_distance.xyz);

	Specular_Scalar = 1.0 + fresnel_opacity;
	return 1.0f - (1 - monochorme)*(1 - fresnel_opacity);
}
#endif

#if (BLEND_SOURCE(alpha_blend_source_option) == BLEND_SOURCE_Opacity_Map_Alpha_And_Albedo_Alpha)
float GetBlendSource_Opacity_Map_Alpha_And_Albedo_Alpha(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, in float Albedo_W, in float3 Normal, out float Specular_Scalar)
{
	float2 opacity_texture_uv = transform_texcoord(pixel_shader_input.texcoord.xy, opacity_texture_transform);
	float4 opacity_map = sample2D(opacity_texture, opacity_texture_uv);

	float fresnel_opacity = calc_fresnel_opacity(opacity_fresnel_coefficient, opacity_fresnel_curve_steepness, opacity_fresnel_curve_bias, Normal, -common.view_dir_distance.xyz);

	Specular_Scalar = 1.0 + fresnel_opacity;
	return 1.0f - (1 - opacity_map.a)*(1 - fresnel_opacity)*(1 - Albedo_W);
}
#endif

#endif  // !defined(_MATERIALS_SHARED_ALPHA_BLEND_SOURCE_FXH__)