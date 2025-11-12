//
// File:	 srf_layered_three.fx
// Author:	 hocoulby
// Date:	 08/20/10
//
// Surface Shader - A layered shader that mixes three maps.
//
// Copyright (c) 343 Industries. All rights reserved.
//
// Notes:
//

// Core Includes
#include "core/core.fxh"
#include "engine/engine_parameters.fxh"
#include "lighting/lighting.fxh"


//....Settings
#define BLENDED_MATERIAL

//....Categories

#ifndef blend_option
// DEFAULT
#define blend_option morph
#endif
#ifndef environment_mapping_option
// DEFAULT
#define environment_mapping_option off
#endif
#ifndef material_0_type
// DEFAULT
#define material_0_type off
#endif
#ifndef material_1_type
// DEFAULT
#define material_1_type off
#endif
#ifndef material_2_type
// DEFAULT
#define material_2_type off
#endif
#ifndef material_3_type
// DEFAULT
#define material_3_type off
#endif


#define ACTIVE_MATERIAL(material_type) ACTIVE_##material_type
#define ACTIVE_diffuse_only 1
#define ACTIVE_diffuse_plus_specular 1
#define ACTIVE_off 0
#define ACTIVE_MATERIAL_COUNT (ACTIVE_MATERIAL(material_0_type) + ACTIVE_MATERIAL(material_1_type) + ACTIVE_MATERIAL(material_2_type) + ACTIVE_MATERIAL(material_3_type))

#define SPECULAR_MATERIAL(material_type) SPECULAR_##material_type
#define SPECULAR_diffuse_only 0
#define SPECULAR_diffuse_plus_specular 1
#define SPECULAR_off 0
#define SPECULAR_MATERIAL_COUNT (SPECULAR_MATERIAL(material_0_type) + SPECULAR_MATERIAL(material_1_type) + SPECULAR_MATERIAL(material_2_type) + SPECULAR_MATERIAL(material_3_type))

#define DETAIL_BUMP_ENABLED (ACTIVE_MATERIAL_COUNT < 4)

#define MORPH_DYNAMIC(blend_option) MORPH_##blend_option
#define MORPH_morph 0
#define MORPH_dynamic 1
#define MORPH_distance_blend_base 2
#define MORPH_DYNAMIC(blend_option) (MORPH_##blend_option == MORPH_dynamic)
#define DISTANCE_BLEND_BASE(blend_option) (MORPH_##blend_option == MORPH_distance_blend_base)


#define ENVMAP_TYPE(environment_mapping_option) ENVMAP_TYPE_##environment_mapping_option

#define ENVMAP_TYPE_None												701
#define ENVMAP_TYPE_Per_Pixel											702
#define ENVMAP_TYPE_From_Flat_Texture									703
#define ENVMAP_TYPE_From_Flat_Texture_As_Cubemap						704

//.. Artistic Parameters

// Texture Samplers
DECLARE_SAMPLER( blend_map, "Blend Map RGB", "Blend Map RGB", "shaders/default_bitmaps/bitmaps/default_diff.tif")
#include "next_texture.fxh"
DECLARE_FLOAT_WITH_DEFAULT(global_albedo_tint,		"Global Albedo Tint", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_SAMPLER_2D_ARRAY(detail_map_array, "Detail Map Array", "Detail Map Array", "rasterizer/water/wave_test7/wave_test7_displ_water.tif");
#include "next_texture.fxh"
// DECLARE_SAMPLER_2D_ARRAY(detail_bump_array, "Detail Bump Array", "Detail Bump Array", "rasterizer/water/wave_test7/wave_test7_displ_water.tif");
// #include "next_texture.fxh"

#if MORPH_DYNAMIC(blend_type)
DECLARE_RGB_COLOR_WITH_DEFAULT(dynamic_material,	"Dynamic Material", "", float3(0,0,0));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(dynamic_material_alpha,		"Dynamic Material Alpha", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(transition_sharpness,		"Transition Sharpness", "", 0, 1, float(4.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(transition_threshold,		"Transition Sharpness", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif // MORPH_DYNAMIC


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

#endif

// Red Layer
#if ACTIVE_MATERIAL(material_0_type)
	// colormap

DECLARE_SAMPLER( layer0_coMap, "0 - Color Map", "0 - Color Map", "shaders/default_bitmaps/bitmaps/default_diff.tif")
#include "next_texture.fxh"

DECLARE_FLOAT_WITH_DEFAULT(detail_map_index_m_0,		"0 - Detail Map Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_x_m_0,		"0 - Detail Map Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_y_m_0,		"0 - Detail Map Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"

	// normalmap
DECLARE_SAMPLER( bump_map_m_0, "0 - Normal Map", "0 - Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
DECLARE_SAMPLER( detail_bump_m_0, "0 - Detail Normal Map", "0 - Detail Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"

/*
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_index_m_0,		"0 - Detail Bump Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_x_m_0,		"0 - Detail Bump Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_y_m_0,		"0 - Detail Bump Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"
*/

#if SPECULAR_MATERIAL(material_0_type)
DECLARE_FLOAT_WITH_DEFAULT(diffuse_coefficient_m_0,		"0 - Diffuse Coefficient", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_coefficient_m_0,		"0 - Specular Coefficient", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(roughness_m_0,		"0 - Roughness", "", 0, 1, float(0.4));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(specular_tint_m_0,	"0 - Specular Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(fresnel_curve_steepness_m_0,		"0 - Fresnel Curve Steepness", "", 0, 1, float(5.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_specular_contribution_m_0,		"0 - Area Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(analytical_specular_contribution_m_0,		"0 - Analytical Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(environment_specular_contribution_m_0,		"0 - Environment Spec Contribution", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_specular_tint_blend_m_0,		"0 - Albedo Specular Tint Blend", "", 0, 1, float(0.0));
#include "used_float.fxh"
#endif// SPECULAR_MATERIAL(material_0_type)

#endif // ACTIVE_MATERIAL(material_0_type)


// Green Layer
#if ACTIVE_MATERIAL(material_1_type)
	// color map
DECLARE_SAMPLER( layer1_coMap, "1 - Color Map", "1 - Color Map", "shaders/default_bitmaps/bitmaps/default_diff.tif")
#include "next_texture.fxh"

DECLARE_FLOAT_WITH_DEFAULT(detail_map_index_m_1,		"1 - Detail Map Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_x_m_1,		"1 - Detail Map Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_y_m_1,		"1 - Detail Map Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"

	// normalmap
DECLARE_SAMPLER( bump_map_m_1, "1 - Normal Map", "1 - Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
DECLARE_SAMPLER( detail_bump_m_1, "1 - Detail Normal Map", "1 - Detail Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
/*
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_index_m_1,		"1 - Detail Bump Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_x_m_1,		"1 - Detail Bump Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_y_m_1,		"1 - Detail Bump Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"
*/
#if SPECULAR_MATERIAL(material_1_type)
DECLARE_FLOAT_WITH_DEFAULT(diffuse_coefficient_m_1,		"1 - Diffuse Coefficient", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_coefficient_m_1,		"1 - Specular Coefficient", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(roughness_m_1,		"1 - Roughness", "", 0, 1, float(0.4));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(specular_tint_m_1,	"1 - Specular Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(fresnel_curve_steepness_m_1,		"1 - Fresnel Curve Steepness", "", 0, 1, float(5.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_specular_contribution_m_1,		"1 - Area Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(analytical_specular_contribution_m_1,		"1 - Analytical Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(environment_specular_contribution_m_1,		"1 - Environment Spec Contribution", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_specular_tint_blend_m_1,		"1 - Albedo Specular Tint Blend", "", 0, 1, float(0.0));
#include "used_float.fxh"
#endif// SPECULAR_MATERIAL(material_1_type)

#endif // ACTIVE_MATERIAL(material_1_type)


// Blue Layer
#if ACTIVE_MATERIAL(material_2_type)
	// color
DECLARE_SAMPLER( layer2_coMap, "2 - Color Map", "2 - Color Map", "shaders/default_bitmaps/bitmaps/default_diff.tif")
#include "next_texture.fxh"

DECLARE_FLOAT_WITH_DEFAULT(detail_map_index_m_2,		"2 - Detail Map Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_x_m_2,		"2 - Detail Map Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_y_m_2,		"2 - Detail Map Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"

	// normal
DECLARE_SAMPLER( bump_map_m_2, "2 - Normal Map", "2 - Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
DECLARE_SAMPLER( detail_bump_m_2, "2 - Normal Map", "2 - Detail Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
/*
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_index_m_2,		"2 - Detail Bump Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_x_m_2,		"2 - Detail Bump Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_y_m_2,		"2 - Detail Bump Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"
*/
#if SPECULAR_MATERIAL(material_2_type)
DECLARE_FLOAT_WITH_DEFAULT(diffuse_coefficient_m_2,		"2 - Diffuse Coefficient", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_coefficient_m_2,		"2 - Specular Coefficient", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(roughness_m_2,		"2 - Roughness", "", 0, 1, float(0.4));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(specular_tint_m_2,	"2 - Specular Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(fresnel_curve_steepness_m_2,		"2 - Fresnel Curve Steepness", "", 0, 1, float(5.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_specular_contribution_m_2,		"2 - Area Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(analytical_specular_contribution_m_2,		"2 - Analytical Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(environment_specular_contribution_m_2,		"2 - Environment Spec Contribution", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_specular_tint_blend_m_2,		"2 - Albedo Specular Tint Blend", "", 0, 1, float(0.0));
#include "used_float.fxh"
#endif// SPECULAR_MATERIAL(material_2_type)

#endif // ACTIVE_MATERIAL(material_2_type)


// Alpha Layer
#if ACTIVE_MATERIAL(material_3_type)
	// color
DECLARE_SAMPLER( layer3_coMap, "3 - Color Map", "3 - Color Map", "shaders/default_bitmaps/bitmaps/default_diff.tif")
#include "next_texture.fxh"

DECLARE_FLOAT_WITH_DEFAULT(detail_map_index_m_3,		"3 - Detail Map Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_x_m_3,		"3 - Detail Map Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_map_scale_y_m_3,		"3 - Detail Map Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"

	// normal
DECLARE_SAMPLER( bump_map_m_3, "3 - Normal Map", "3 - Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
DECLARE_SAMPLER( detail_bump_m_3, "3 - Detail Normal Map", "3 - Detail Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif")
#include "next_texture.fxh"
/*
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_index_m_3,		"3 - Detail Bump Index", "", 0, 64, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_x_m_3,		"3 - Detail Bump Scale X", "", 0, 64, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(detail_bump_scale_y_m_3,		"3 - Detail Bump Scale Y", "", 0, 64, float(1.0));
#include "used_float.fxh"
*/
#if SPECULAR_MATERIAL(material_2_type)
DECLARE_FLOAT_WITH_DEFAULT(diffuse_coefficient_m_3,		"3 - Diffuse Coefficient", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_coefficient_m_3,		"3 - Specular Coefficient", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(roughness_m_3,		"3 - Roughness", "", 0, 1, float(0.4));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(specular_tint_m_3,	"3 - Specular Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(fresnel_curve_steepness_m_3,		"3 - Fresnel Curve Steepness", "", 0, 1, float(5.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(area_specular_contribution_m_3,		"3 - Area Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(analytical_specular_contribution_m_3,		"3 - Analytical Spec Contribution", "", 0, 1, float(0.5));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(environment_specular_contribution_m_3,		"3 - Environment Spec Contribution", "", 0, 1, float(0.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_specular_tint_blend_m_3,		"3 - Albedo Specular Tint Blend", "", 0, 1, float(0.0));
#include "used_float.fxh"
#endif// SPECULAR_MATERIAL(material_3_type)

#endif // ACTIVE_MATERIAL(material_3_type)


struct s_shader_data {
	s_common_shader_data common;
	float blend;

};

float4 sample2DGamma(texture_sampler_2d map, float2 uv, float4 transform){
	return sample2DGamma(map, transform_texcoord(uv, transform));
}

float3 sample2DNormal(texture_sampler_2d map, float2 uv, float4 transform){
	return sample_2d_normal_approx(map, transform_texcoord(uv, transform));
}

#define DETAIL_MULTIPLIER 4.59479f

float4 sample_blend_normalized(float2 texcoord)
{

	float4 blend= sample2D(blend_map, transform_texcoord(texcoord, blend_map_transform));
//	blend += 0.00000001f;			// this gets rid of pure black pixels in the blend map.  We've decided that this isn't worth the instruction - just change your blend map

	#if MORPH_DYNAMIC(blend_type)
	// alpha blend dynamic material
	float alpha= (blend.w - transition_threshold) * transition_sharpness;
	blend.w= 0.0f;
	float4 dynamic_mat = float4(pow(max(dynamic_material, 0.0001), 0.45454545), dynamic_material_alpha);
	blend= lerp(blend, dynamic_mat, saturate(alpha));
	#endif // MORPH_DYNAMIC
	
	float blend_sum= 0.0f;
	#if ACTIVE_MATERIAL(material_0_type)
		blend_sum += blend.x;
	#endif
	#if ACTIVE_MATERIAL(material_1_type)
		blend_sum += blend.y;
	#endif
	#if ACTIVE_MATERIAL(material_2_type)
		blend_sum += blend.z;
	#endif
	#if ACTIVE_MATERIAL(material_3_type)
		blend_sum += blend.w;
	#endif
	
	blend.xyzw= (blend.xyzw) / blend_sum;		// normalize blend so that the sum of active channels is 1.0

	return blend;
}

float4 sample_blend_normalized_for_lighting(float2 texcoord)
{
#if SPECULAR_MATERIAL_COUNT > 0
	return sample_blend_normalized(texcoord);
#else
	return 1.0f / ACTIVE_MATERIAL_COUNT;
#endif
}



void calc_bumpmap(
	in float2 texcoord,
	in texture_sampler_2d bump_map,
	in float4 bump_map_xform,
	in texture_sampler_2d detail_bump,
	in float4 detail_bump_xform,
	out float3 bump)
{
	bump= sample2D(bump_map, transform_texcoord(texcoord, bump_map_xform)).xyz;
   
#if (DX_VERSION == 9) && defined(pc)
   bump.xy = bump.xy * (255.0f / 127.f) - (128.0f / 127.f);   
#endif

#if DETAIL_BUMP_ENABLED
	float2 detail= sample2D(detail_bump, transform_texcoord(texcoord, detail_bump_xform)).xy;
	// float2 detail= sample3D(detail_bump_array, float3(transform_texcoord(texcoord, detail_bump_xform), detail_bump_index)).xy;
   
#if (DX_VERSION == 9) && defined(pc)
   detail.xy = detail.xy * (255.0f / 127.f) - (128.0f / 127.f);   
#endif
   
	bump.xy += detail.xy;
#endif 

	bump.z= saturate(bump.x*bump.x + bump.y*bump.y);
	bump.z= sqrt(1 - bump.z);
}

#define ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(material, blend_amount, albedo_accumulate, blendweight, bump)						\
if (blend_amount > 0.0)																											\
{																																\
	float4 base=	sample2D(layer##material##_coMap,	transform_texcoord(pixel_shader_input.texcoord.xy, layer##material##_coMap_transform));		\
	float4 detail_tform = (detail_map_scale_x_m_##material, detail_map_scale_y_m_##material, 0, 0);								\
	float4 detail=	sample3D(detail_map_array,	float3(transform_texcoord(pixel_shader_input.texcoord.xy, detail_tform), detail_map_index_m_##material));	\
	albedo_accumulate += base * detail * blendweight;																			\
	{																															\
		float3 material_bump_normal;																							\
		calc_bumpmap(																											\
			pixel_shader_input.texcoord.xy,																						\
			bump_map_m_##material,																								\
			bump_map_m_##material##_transform,																					\
			detail_bump_m_##material,																					\
			detail_bump_m_##material##_transform,																									\
			material_bump_normal);																								\
		bump_normal += material_bump_normal * blend_amount;																		\
	}																															\
}
/*
#define ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(material, blend_amount, albedo_accumulate, blendweight, bump)						\
if (blend_amount > 0.0)																											\
{																																\
	float4 base=	sample2D(base_map_m_##material,	transform_texcoord(pixel_shader_input.texcoord.xy, base_map_m_##material##_transform));		\
	float4 detail_tform = (detail_map_scale_x_m_##material, detail_map_scale_y_m_##material, 0, 0);								\
	float4 detail=	sample3D(detail_map_array,	float3(transform_texcoord(pixel_shader_input.texcoord.xy, detail_tform), detail_map_index_m_##material));	\
	albedo_accumulate += base * detail * blendweight;																			\
	{																															\
		float3 material_bump_normal;																							\
		float4 detail_bump_tform = (detail_bump_scale_x_m_##material, detail_bump_scale_y_m_##material, 0, 0);					\
		calc_bumpmap(																											\
			pixel_shader_input.texcoord.xy,																						\
			bump_map_m_##material,																								\
			bump_map_m_##material##_transform,																					\
			detail_bump_index_m_##material,																					\
			detail_bump_tform,																									\
			material_bump_normal);																								\
		bump_normal += material_bump_normal * blend_amount;																		\
	}																															\
}
*/
// float4 detail_tform = (detail_map_scale_x_m_##material, detail_map_scale_y_m_##material, 0, 0); \
//	float4 detail=	sample3D(detail_map_array,	float3(transform_texcoord(pixel_shader_input.texcoord.xy, detail_tform), detail_map_index_m_##material));	\

/*
#define ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(material, blend_amount, albedo_accumulate, blendweight, bump)						\
COMPILER_IFANY																													\
if (blend_amount > 0.0)																											\
{																																\
	float4 base=	sample2D(base_map_m_##material,	transform_texcoord(original_texcoord.xy, base_map_m_##material##_transform));		\
	float4 detail=	sample2D(detail_map_m_##material,	transform_texcoord(original_texcoord.xy, detail_map_m_##material##_transform));	\
	albedo_accumulate += base * detail * blendweight;																			\
	{																															\
		float3 material_bump_normal;																							\
		calc_bumpmap(																											\
			original_texcoord.xy,																								\
			bump_map_m_##material,																								\
			bump_map_m_##material##_transform,																						\
			detail_bump_m_##material,																							\
			detail_bump_m_##material##_transform,																					\
			material_bump_normal);																								\
		bump_normal += material_bump_normal * blend_amount;																		\
	}																															\
}
*/

void pixel_pre_lighting(
            in s_pixel_shader_input pixel_shader_input,
            inout s_shader_data shader_data)
{

	float2 uv = pixel_shader_input.texcoord.xy;

	// sample blend map
	// float4 blend   = sample2D(blend_map, uv, blend_map_transform);
	float4 blend   = sample_blend_normalized(uv);

    float4 albedo= 0.0f;
    float3 bump_normal= 0.0f;
	#if ACTIVE_MATERIAL(material_0_type)
		ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(0, blend.x, albedo, blend.xxxx, bump_normal);
	#endif
	
	#if ACTIVE_MATERIAL(material_1_type)	
		ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(1, blend.y, albedo, blend.yyyy, bump_normal);

	#endif

	#if ACTIVE_MATERIAL(material_2_type)
		ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(2, blend.z, albedo, blend.zzzz, bump_normal);
	#endif
	
	#if ACTIVE_MATERIAL(material_3_type)
		ACCUMULATE_MATERIAL_ALBEDO_AND_BUMP(3, blend.w, albedo, blend.wwww, bump_normal);
	#endif
	
// Albedo
/*
	float4 color_r = sample2DGamma(color_m_0, uv, color_m_0_transform);
	float4 color_g = sample2DGamma(color_m_1, uv, color_m_1_transform);
	float4 color_b = sample2DGamma(color_m_2, uv, color_m_2_transform);

	shader_data.common.albedo = (color_r * blend.r) +
								(color_g * blend.g) +
								(color_b * blend.b);
*/
	albedo.xyz *= global_albedo_tint * DETAIL_MULTIPLIER;
	shader_data.common.albedo = albedo;

// Normals
	// sample normal maps
/*
    float3 normal_r = sample2DNormal(r_normal, uv, r_normal_transform);
	float3 normal_g = sample2DNormal(g_normal, uv, g_normal_transform);
	float3 normal_b = sample2DNormal(b_normal, uv, b_normal_transform);

	shader_data.common.normal.xy = (normal_r.xy * blend.r) + (normal_g.xy * blend.g) + (normal_b.xy * blend.b);
	shader_data.common.normal.z = sqrt(saturate(1.0f + dot(shader_data.common.normal.xy, -shader_data.common.normal.xy)));
*/

	// add detail map
	shader_data.common.normal = normalize(bump_normal);

	shader_data.common.normal = mul(shader_data.common.normal, shader_data.common.tangent_frame);

}


struct specular_parameters
{
	float4 normal_albedo;			// specular albedo along normal (plus albedo blend in alpha)
	float roughness;				// roughness
	float analytical;				// analytical contribution	(* specular contribution)
	float area;						// area contribution		(* specular contribution)
	float envmap;					// envmap contribution		(* specular contribution)

	float fresnel_steepness;		// averaged across specular only
	float weight;
};

#define BLEND_SPECULAR(material_postfix, blend_amount, specular)						\
	blend_specular_parameters(															\
		blend_amount,																	\
		specular_tint_##material_postfix,												\
		albedo_specular_tint_blend_##material_postfix,									\
		roughness_##material_postfix,													\
		specular_coefficient_##material_postfix,										\
		analytical_specular_contribution_##material_postfix,							\
		area_specular_contribution_##material_postfix,									\
		environment_specular_contribution_##material_postfix,							\
		fresnel_curve_steepness_##material_postfix,										\
		specular)


void blend_specular_parameters(
	in float blend_amount,
	in float3 specular_tint,
	in float albedo_specular_tint_blend,
	in float roughness,
	in float specular_coefficient,
	in float analytical_specular_contribution,
	in float area_specular_contribution,
	in float environment_specular_contribution,
	in float fresnel_steepness,
	inout specular_parameters specular)
{
	specular.normal_albedo.rgb		+= blend_amount * pow(max(specular_tint, 0.0001), 0.45454545) * (1.0 - albedo_specular_tint_blend);
	specular.normal_albedo.w		+= blend_amount * albedo_specular_tint_blend;
	
	specular.roughness				+= blend_amount * roughness;
	specular.analytical				+= blend_amount * specular_coefficient * analytical_specular_contribution;			// ###ctchou $PERF can move specular_coefficient outside this blend
	specular.area					+= blend_amount * specular_coefficient * area_specular_contribution;
	specular.envmap					+= blend_amount * specular_coefficient * environment_specular_contribution;
		
	specular.fresnel_steepness		+= blend_amount * fresnel_steepness;
	specular.weight					+= blend_amount;
}

void blend_surface_parameters(
    in float2 texcoord,
    in float4 blend,
    out float diffuse_coefficient,
    out specular_parameters specular)
{
    // calculate blended normal and diffuse coefficient
    diffuse_coefficient= 0.0f;

    {
       #if ACTIVE_MATERIAL(material_0_type)
	   //if (blend.x)
       {
         #if SPECULAR_MATERIAL(material_0_type)
          diffuse_coefficient += diffuse_coefficient_m_0 * blend.x;
         #else
          diffuse_coefficient += blend.x;
         #endif
       }
       #endif

       #if ACTIVE_MATERIAL(material_1_type)
	   //if (blend.y)
       {
         #if SPECULAR_MATERIAL(material_1_type)
          diffuse_coefficient += diffuse_coefficient_m_1 * blend.y;
         #else
          diffuse_coefficient += blend.y;
         #endif
       }
       #endif

       #if ACTIVE_MATERIAL(material_2_type)
	   //if (blend.z)
       {
         #if SPECULAR_MATERIAL(material_2_type)
          diffuse_coefficient += diffuse_coefficient_m_2 * blend.z;
         #else
          diffuse_coefficient += blend.z;
         #endif
       }
       #endif

       #if ACTIVE_MATERIAL(material_3_type)
	   //if (blend.w)
       {
         #if SPECULAR_MATERIAL(material_3_type)
          diffuse_coefficient += diffuse_coefficient_m_3 * blend.w;
         #else
          diffuse_coefficient += blend.w;
         #endif
       }
       #endif
    }

    // calculate specular parameters
    specular.normal_albedo= 0.0f;
    specular.roughness= 0.001f * 0.4f;          // default roughness is 0.4, default weight is 0.001
    specular.analytical= 0.0f;
    specular.area= 0.0f;
	specular.envmap= 0.0f;

    specular.fresnel_steepness= 0.001f * 5.0f;		// default steepness is 5.0
    specular.weight= 0.001f;						// add a teeny bit of initial weight, just to ensure no divide by zero in the final normalization

    #if SPECULAR_MATERIAL_COUNT > 0
    {
       #if SPECULAR_MATERIAL(material_0_type)
         BLEND_SPECULAR(m_0, blend.x, specular);
       #endif

       #if SPECULAR_MATERIAL(material_1_type)
         BLEND_SPECULAR(m_1,    blend.y, specular);
       #endif

       #if SPECULAR_MATERIAL(material_2_type)
         BLEND_SPECULAR(m_2, blend.z, specular);
       #endif

       #if SPECULAR_MATERIAL(material_3_type)
         BLEND_SPECULAR(m_3, blend.w, specular);
       #endif

       // divide out specular weight for 'specular only weighted-blend'
       float scale= 1.0f / specular.weight;
       specular.fresnel_steepness *= scale;
       specular.roughness *= scale;
    }
    #endif
}

#if SPECULAR_MATERIAL_COUNT > 0
#include "materials/cook_torrance.fxh"
#endif


float4 pixel_lighting(
	        in s_pixel_shader_input pixel_shader_input,
            inout s_shader_data shader_data)
{
	float2 uv = pixel_shader_input.texcoord.xy;
    // input from s_shader_data
    float4 albedo  = shader_data.common.albedo;
    float3 normal  = shader_data.common.normal;
	float4 blend   = sample_blend_normalized_for_lighting(uv);


	// using standard lambert model
    float3 diffuse = 0.0f;

    float3 specular = 0.0f;
	float environment_contribution = 0;
	float environment_roughness = 0;
	float3 envmap_area_specular_only = 0;
#if SPECULAR_MATERIAL_COUNT > 0
    float4 specular_mask  = 0.0f;
	{ // Compute Specular
        specular_mask = albedo.a;

		specular_parameters specular_param;
		float diffuse_coefficient;
		blend_surface_parameters(
			uv,
			blend,		
			diffuse_coefficient,
			specular_param);

	    // using blinn specular model
		GetMaterial_Model_Cook_Torrance(
			pixel_shader_input,
			shader_data.common,
			albedo,
			diffuse_coefficient,
			normal,
			specular_mask,
			specular_param,
			diffuse,
			specular,
			environment_contribution,
			environment_roughness,
			envmap_area_specular_only);
    	// calc_specular_blinn(specular, shader_data.common, normal, albedo.a, power);
        // modulate by mask, color, and intensity
        // specular *= specular_mask.rgb * specular_intensity;
	}
#else
    calc_diffuse_lambert(diffuse, shader_data.common, normal);
    diffuse *= shader_data.common.albedo;
#endif
	
	float3 reflection = 0.0f;
	
#if (ENVMAP_TYPE(environment_mapping_option) == ENVMAP_TYPE_Per_Pixel)
	// sample reflection
	float3 view = shader_data.common.view_dir_distance.xyz;

	float3 rVec = reflect(view, Normal);
	float offset_env_reflection_lod = ((roughness * reflection_roughness_scale)+(reflection_roughness_offset-0.5)*2)*4;
	float lod = max(0, offset_env_reflection_lod);
	float4 reflectionMap = sampleCUBELOD(reflection_map, rVec, lod, true);

	reflection = (reflectionMap.xyz * reflectionMap.a * environment_contribution * envmap_area_specular_only * pow(max(reflection_color, 0.0001), 0.45454545) * reflection_intensity);
#endif

    //.. Finalize Output Color
    float4 out_color;
    out_color.rgb = diffuse + specular + reflection;
    out_color.a   = 1.0f;

	return out_color;
}


#include "techniques.fxh"