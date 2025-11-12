#if !defined(_MATERIALS_SHARED_ALPHA_TEST_FXH__)
#define _MATERIALS_SHARED_ALPHA_TEST_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef alpha_test_option
// DEFAULT
#define alpha_test_option Off
#endif

#define ALPHA_TEST(alpha_test_option) ALPHA_TEST_##alpha_test_option

#define ALPHA_TEST_Off											401
#define ALPHA_TEST_On											402
#define ALPHA_TEST_Multmap										403

#define GET_ALPHA_TEST(alpha_test_option) GetAlphaTest_##alpha_test_option


/*
CATEGORIES
Off
On
Multimap
*/

#if ALPHA_TEST(alpha_test_option) == ALPHA_TEST_On

#define MATERIAL_SHADER_ANNOTATIONS 	<bool is_alpha_clip = true;>
DECLARE_SAMPLER( alpha_test_map, "Alpha Test Map", "Alpha Test Map", "shaders/default_bitmaps/bitmaps/default_alpha.tif" )
#include "next_texture.fxh"

// #if defined(ALPHA_CLIP) && !defined(ALPHA_CLIP_ALBEDO_ONLY)
// DECLARE_FLOAT_WITH_DEFAULT(clip_threshold,		"Clipping Threshold", "", 0, 1, float(0.3));
// #include "used_float.fxh"
//static const float clip_threshold = 240.0f / 255.0f;

float GetAlphaTest_On(
	in s_pixel_shader_input pixel_shader_input)
{
	float2 alpha_test_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, alpha_test_map_transform);
	float alpha = sample2D(alpha_test_map, alpha_test_map_uv).a;

	clip(alpha-0.5f);			// always on for shadow
	
	return alpha;
}

#endif  // ALPHA_TEST(alpha_test_option) == ALPHA_TEST_On

#endif  // !defined(_MATERIALS_SHARED_ALPHA_TEST_FXH__)