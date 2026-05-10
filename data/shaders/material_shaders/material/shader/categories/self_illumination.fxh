#if !defined(_MATERIALS_SHARED_SELF_ILLUMINATION_FXH__)
#define _MATERIALS_SHARED_SELF_ILLUMINATION_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef self_illumination_option
// DEFAULT
#define self_illumination_option None
#endif

#define SELF_ILLUM_TYPE(self_illumination_option) SELF_ILLUM_TYPE_##self_illumination_option

#define SELF_ILLUM_TYPE_None											801
#define SELF_ILLUM_TYPE_From_Diffuse									802
#define SELF_ILLUM_TYPE_Simple											803
#define SELF_ILLUM_TYPE_3_Channel_Self_Illum							804
#define SELF_ILLUM_TYPE_Self_Illum_Times_Diffuse						805
#define SELF_ILLUM_TYPE_Illum_Detail									806
#define SELF_ILLUM_TYPE_Simple_With_Alpha_Mask							807
#define SELF_ILLUM_TYPE_Multilayer_Additive								808
#define SELF_ILLUM_TYPE_Change_Color									809
#define SELF_ILLUM_TYPE_Change_Color_Detail								810
#define SELF_ILLUM_TYPE_Meter											811
#define SELF_ILLUM_TYPE_Plasma											812
#define SELF_ILLUM_TYPE_Palettized_Plasma								813
#define SELF_ILLUM_TYPE_Palettized_Plasma_Change_Color					814
#define SELF_ILLUM_TYPE_Scope_Blur										815

#define GET_SELF_ILLUM(self_illumination_option) GetSelfIllum_##self_illumination_option


/*
CATEGORIES
None
From_Diffuse
Simple
3_Channel_Self_Illum
Self_Illum_Times_Diffuse
Illum_Detail
Simple_With_Alpha_Mask
Multilayer_Additive
Change_Color
Change_Color_Detail
Meter
Plasma
Palettized_Plasma
*/

// Self Illum

#if (SELF_ILLUM_TYPE(self_illumination_option) != SELF_ILLUM_TYPE_None)

// PARAMS
#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_None) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_From_Diffuse) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Simple) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_3_Channel_Self_Illum) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Self_Illum_Times_Diffuse) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Illum_Detail) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Simple_With_Alpha_Mask) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Multilayer_Additive) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Change_Color) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Change_Color_Detail) || \
	(SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Scope_Blur)
	
#if (SELF_ILLUM_TYPE(self_illumination_option) != SELF_ILLUM_TYPE_From_Diffuse)
DECLARE_SAMPLER( self_illum_map, "Self Illumination Map", "Self Illumination Map", "shaders/default_bitmaps/bitmaps/gray_50_percent.tif")
#include "next_texture.fxh"
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Illum_Detail) || (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Change_Color_Detail)
DECLARE_SAMPLER( self_illum_detail, "Self Illumination Detail Map", "Self Illumination Detail Map", "shaders/default_bitmaps/bitmaps/gray_50_percent.tif")
#include "next_texture.fxh"
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_3_Channel_Self_Illum)
DECLARE_RGB_COLOR_WITH_DEFAULT(channel_a,	"SelfIllum Color A", "", float3(1.0,1.0,1.0));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(channel_a_alpha,		"SelfIllum Alpha A", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(channel_b,	"SelfIllum Color B", "", float3(1.0,1.0,1.0));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(channel_b_alpha,		"SelfIllum Alpha B", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(channel_c,	"SelfIllum Color C", "", float3(1.0,1.0,1.0));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(channel_c_alpha,		"SelfIllum Alpha C", "", 0, 1, float(1.0));
#include "used_float.fxh"
#else
DECLARE_RGB_COLOR_WITH_DEFAULT(self_illum_color,	"SelfIllum Color", "", float3(1.0,1.0,1.0));
#include "used_float3.fxh"
#endif

DECLARE_FLOAT_WITH_DEFAULT(self_illum_intensity,	"SelfIllum Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Self_Illum_Times_Diffuse)
DECLARE_FLOAT_WITH_DEFAULT(self_illum_primary_change_color_blend,	"Primary Change Color Blend", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(self_illum_primary_change_color,	"Primary Change Color", "", float3(0.0,0.0,0.0));
#include "used_float3.fxh"
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Multilayer_Additive)
DECLARE_FLOAT_WITH_DEFAULT(layer_depth,		"Layer Depth", "", 0, 1, float(0.1));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(layer_contrast,		"Layer Contrast", "", 0, 1, float(4.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(layers_of_4,		"Layers Of 4", "", 0, 10, float(4.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(texcoord_aspect_ratio,		"Texcoord Aspect Ratio", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(depth_darken,		"Depth Darken", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Scope_Blur)
DECLARE_RGB_COLOR_WITH_DEFAULT(self_illum_heat_color,	"Self Illum Heat Color", "", float3(1.0,1.0,1.0));
#include "used_float3.fxh"
#endif

// GET

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_From_Diffuse)
float3 GetSelfIllum_From_Diffuse(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	return Albedo * pow(max(self_illum_color, 0.0001), 0.45454545) * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Simple)
float3 GetSelfIllum_Simple(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	
	return self_illumination.xyz * pow(max(self_illum_color, 0.0001), 0.45454545) * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_3_Channel_Self_Illum)
float3 GetSelfIllum_3_Channel_Self_Illum(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	
	float3 selfIllum = 	self_illumination.r * channel_a_alpha * pow(channel_a, 0.45454545) +
						self_illumination.g * channel_b_alpha * pow(channel_b, 0.45454545) +
						self_illumination.b * channel_c_alpha * pow(channel_c, 0.45454545);
	
	return selfIllum * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Self_Illum_Times_Diffuse)
float3 GetSelfIllum_Self_Illum_Times_Diffuse(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	
	float albedo_blend = max(self_illumination.g * 10.0 - 9.0, 0.0);
	float3 albedo_part = albedo_blend + (1 - albedo_blend) * Albedo.rgb;
	float3 mix_illum_color = (self_illum_primary_change_color_blend * pow(self_illum_primary_change_color.rgb, 0.45454545)) + ((1 - self_illum_primary_change_color_blend) * pow(self_illum_color.rgb, 0.45454545));
	float3 selfIllum = albedo_part * mix_illum_color * self_illumination;
	
	return selfIllum * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Illum_Detail)
float3 GetSelfIllum_Illum_Detail(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	float2 self_illum_detail_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_detail_transform);
	float4 self_illumination_detail = sample2DGamma(self_illum_detail, self_illum_detail_uv);
	
	return self_illumination.xyz * pow(max(self_illum_color, 0.0001), 0.45454545) * self_illum_intensity * self_illumination_detail * DETAIL_MULTIPLIER;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Simple_With_Alpha_Mask)
float3 GetSelfIllum_Simple_With_Alpha_Mask(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	
	return self_illumination.xyz * pow(max(self_illum_color, 0.0001), 0.45454545) * self_illum_intensity * self_illumination.a;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Multilayer_Additive)
float3 GetSelfIllum_Multilayer_Additive(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	
	// float3x3 tange_frame = common.tangent_frame;
	// tange_frame[2] = -tange_frame[2];
	
	float3 view_dir_in_tangent_space = mul(common.tangent_frame, -common.view_dir_distance.xyz);
	
	float2 offset= view_dir_in_tangent_space.xy * self_illum_map_transform.xy * float2(texcoord_aspect_ratio, 1.0f) * layer_depth / (layers_of_4 * 4);

	float4 accum= float4(0.0f, 0.0f, 0.0f, 0.0f);
	
	float depth_intensity= 1.0f;
	for (int x= 0; x < layers_of_4; x++)
	{
		accum += depth_intensity * sample2DGamma(self_illum_map, self_illum_map_uv);
		self_illum_map_uv -= offset;	depth_intensity *= depth_darken;
		accum += depth_intensity * sample2DGamma(self_illum_map, self_illum_map_uv);
		self_illum_map_uv -= offset;	depth_intensity *= depth_darken;
		accum += depth_intensity * sample2DGamma(self_illum_map, self_illum_map_uv);
		self_illum_map_uv -= offset;	depth_intensity *= depth_darken;
		accum += depth_intensity * sample2DGamma(self_illum_map, self_illum_map_uv);
		self_illum_map_uv -= offset;	depth_intensity *= depth_darken;
	}

	accum.rgba /= (layers_of_4 * 4);
	
	float4 result;
	result.rgb= pow(accum.rgb, layer_contrast) * pow(max(self_illum_color, 0.0001), 0.45454545) * self_illum_intensity;
	result.a= accum.a;
	// result.a= accum.a * self_illum_color.a;
	
	return result.rgb;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Change_Color)
float3 GetSelfIllum_Change_Color(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	
	return self_illumination.xyz * ps_material_object_parameters[0] * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Change_Color_Detail)
float3 GetSelfIllum_Change_Color_Detail(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 self_illumination = sample2DGamma(self_illum_map, self_illum_map_uv);
	float2 self_illum_detail_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_detail_transform);
	float4 self_illumination_detail = sample2DGamma(self_illum_detail, self_illum_detail_uv);
	
	return self_illumination.xyz * ps_material_object_parameters[0] * self_illum_intensity * self_illumination_detail * DETAIL_MULTIPLIER;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Scope_Blur)
float3 GetSelfIllum_Scope_Blur(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common, float3 Albedo)
{
	float2 self_illum_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, self_illum_map_transform);
	float4 color_0, color_1, color_2, color_3;
	
#ifdef pc
	float2 texStep= float2(0.001736 / 2.0, 0.003125 / 2.0);
 	color_0= sample2DGamma(self_illum_map, float2(self_illum_map_uv.x + texStep.x, self_illum_map_uv.y + texStep.y));
	color_1= sample2DGamma(self_illum_map, float2(self_illum_map_uv.x - texStep.x, self_illum_map_uv.y + texStep.y));
	color_2= sample2DGamma(self_illum_map, float2(self_illum_map_uv.x - texStep.x, self_illum_map_uv.y - texStep.y));
	color_3= sample2DGamma(self_illum_map, float2(self_illum_map_uv.x + texStep.x, self_illum_map_uv.y - texStep.y));
#else
	asm
	{
		tfetch2D color_0, self_illum_map_uv, self_illum_map, OffsetX=  0.5f, OffsetY=  0.5f
		tfetch2D color_1, self_illum_map_uv, self_illum_map, OffsetX= -0.5f, OffsetY=  0.5f
		tfetch2D color_2, self_illum_map_uv, self_illum_map, OffsetX= -0.5f, OffsetY= -0.5f
		tfetch2D color_3, self_illum_map_uv, self_illum_map, OffsetX=  0.5f, OffsetY= -0.5f
	};
#endif
	float2 average= (color_0 + color_1 + color_2 + color_3).xy * 0.25f;
	float3 self_illumination= average.r * pow(max(self_illum_color, 0.0001), 0.45454545) + (1.0f - average.r) * average.g * self_illum_heat_color;
	return (self_illumination * self_illum_intensity);	
}
#endif


#elif (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Meter)
#include "self_illum/meter.fxh"
#elif (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Plasma) || (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma) || (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma_Change_Color)
#include "self_illum/plasma.fxh"
#endif

#endif  // SELF_ILLUM_TYPE(self_illumination_option) != SELF_ILLUM_TYPE_None

#endif  // !defined(_MATERIALS_SHARED_SELF_ILLUMINATION_FXH__)