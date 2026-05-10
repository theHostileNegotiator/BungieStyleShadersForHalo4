#if !defined(_MATERIALS_SHARED_PLASMA_FXH__)
#define _MATERIALS_SHARED_PLASMA_FXH__



DECLARE_SAMPLER(noise_a_map, "Noise Map A", "Noise Map A", "shaders/default_bitmaps/bitmaps/gray_50_percent.tif")
#include "next_texture.fxh"

DECLARE_SAMPLER(noise_b_map, "Noise Map B", "Noise Map B", "shaders/default_bitmaps/bitmaps/gray_50_percent.tif")
#include "next_texture.fxh"

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Plasma)
DECLARE_RGB_COLOR_WITH_DEFAULT(color_medium,		"Color Medium", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(color_medium_alpha,	"Color Medium Alpha", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(color_wide,		"Color Wide", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(color_wide_alpha,		"Color Wide Alpha", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(color_sharp,		"Color Sharp", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(color_sharp_alpha,	"Color Sharp Alpha", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif

DECLARE_SAMPLER(alpha_mask_map, "Alpha Mask Map", "Alpha Mask Map", "shaders/default_bitmaps/bitmaps/alpha_white.tif")
#include "next_texture.fxh"

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma) || (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma_Change_Color)
DECLARE_SAMPLER(palette, "Palette", "Palette", "shaders/default_bitmaps/bitmaps/gray_50_percent.tif")
#include "next_texture.fxh"
#if (SELF_ILLUM_TYPE(self_illumination_option) != SELF_ILLUM_TYPE_Palettized_Plasma_Change_Color)
DECLARE_RGB_COLOR_WITH_DEFAULT(self_illum_color,	"Self Illum Color", "", float3(1,1,1));
#include "used_float3.fxh"
#endif
#endif

DECLARE_FLOAT_WITH_DEFAULT(self_illum_intensity,	"Self Illum Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Plasma)
DECLARE_FLOAT_WITH_DEFAULT(thinness_medium, 	"Thinness Medium", "", 0, 32, float(16.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(thinness_wide, 	"Thinness Wide", "", 0, 16, float(4.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(thinness_sharp, 	"Thinness Sharp", "", 0, 128, float(32.0));
#include "used_float.fxh"
#elif (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma) || (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma_Change_Color)
DECLARE_FLOAT_WITH_DEFAULT(alpha_modulation_factor, 	"Alpha Modulation Factor", "", 0, 1, float(0.1));
#include "used_float.fxh"
// DECLARE_FLOAT_WITH_DEFAULT(depth_fade_range, 	"Depth Fade Range", "", 0, 1, float(0.1));
// #include "used_float.fxh"
#define DEFAULT_DEPTH_FADE_RANGE 0.1f
#include "depth_fade.fxh"

DECLARE_FLOAT_WITH_DEFAULT(v_coordinate, 	"V Coordinate", "", 0, 1, float(0.5));
#include "used_float.fxh"
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Plasma)
float3 GetSelfIllum_Plasma(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float3 Albedo)
{
	float alpha =	sample2D(alpha_mask_map, transform_texcoord(pixel_shader_input.texcoord.xy, alpha_mask_map_transform)).a;
	float noise_a =	sample2D(noise_a_map, transform_texcoord(pixel_shader_input.texcoord.xy, noise_a_map_transform)).r;
	float noise_b =	sample2D(noise_b_map, transform_texcoord(pixel_shader_input.texcoord.xy, noise_b_map_transform)).r;

	// float forceSharp = 1.0 - depthFade; // I want to do nothing if there's no depth fade, and force the sharp color if there is
	float diff = 1.0f - abs(noise_a-noise_b);
	float medium_diff = pow(diff, thinness_medium);
	float sharp_diff = pow(diff, thinness_sharp);
	float wide_diff = pow(diff, thinness_wide);

	wide_diff -= medium_diff;
	medium_diff -= sharp_diff;

	float3 plasmaColor = pow(color_medium, float3(0.45454545,0.45454545,0.45454545)) * color_medium_alpha * medium_diff +
				   		 pow(color_sharp, float3(0.45454545,0.45454545,0.45454545)) * color_sharp_alpha * sharp_diff +
				   		 pow(color_wide, float3(0.45454545,0.45454545,0.45454545)) * color_wide_alpha * wide_diff;

	return plasmaColor * alpha * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma)
float3 GetSelfIllum_Palettized_Plasma(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float3 Albedo)
{
	float alpha =	sample2D(alpha_mask_map, transform_texcoord(pixel_shader_input.texcoord.xy, alpha_mask_map_transform)).a;
	float noise_a =	sample2D(noise_a_map, transform_texcoord(pixel_shader_input.texcoord.xy, noise_a_map_transform)).r;
	float noise_b =	sample2D(noise_b_map, transform_texcoord(pixel_shader_input.texcoord.xy, noise_b_map_transform)).r;
	float index =	abs(noise_a - noise_b);

	// float3 fragment_to_camera_world = -get_view_vector(pixel_shader_input);
	float3 fragment_to_camera_world = -common.view_dir_distance.xyz * common.view_dir_distance.w;
	// float depth_fade_alpha =	ComputeDepthFade(common.platform_input.fragment_position.xy, abs(dot(fragment_to_camera_world, global_camera_forward)) * dot(-common.view_dir_distance.xyz, common.normal.xyz);
	float depth_fade_alpha =	ComputeDepthFade(common.platform_input.fragment_position.xy * psDepthConstants.z, common.view_dir_distance.w) * dot(-common.view_dir_distance.xyz, common.normal.xyz);
	index = saturate(index + (1-alpha*depth_fade_alpha) * alpha_modulation_factor);

	float2 paletteCoords = transform_texcoord(float2(index, v_coordinate), palette_transform);
	float4 paletteValue = sample2D(palette, paletteCoords);

	return paletteValue.rgb * pow(self_illum_color.rgb, float3(0.45454545,0.45454545,0.45454545)) * self_illum_intensity;
}
#endif

#if (SELF_ILLUM_TYPE(self_illumination_option) == SELF_ILLUM_TYPE_Palettized_Plasma_Change_Color)
float3 GetSelfIllum_Palettized_Plasma_Change_Color(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float3 Albedo)
{
	float alpha =	sample2D(alpha_mask_map, transform_texcoord(pixel_shader_input.texcoord.xy, alpha_mask_map_transform)).a;
	float noise_a =	sample2D(noise_a_map, transform_texcoord(pixel_shader_input.texcoord.xy, noise_a_map_transform)).r;
	float noise_b =	sample2D(noise_b_map, transform_texcoord(pixel_shader_input.texcoord.xy, noise_b_map_transform)).r;
	float index =	abs(noise_a - noise_b);

	// float3 fragment_to_camera_world = -get_view_vector(pixel_shader_input);
	float3 fragment_to_camera_world = -common.view_dir_distance.xyz * common.view_dir_distance.w;
	// float depth_fade_alpha =	ComputeDepthFade(common.platform_input.fragment_position.xy, abs(dot(fragment_to_camera_world, global_camera_forward)) * dot(-common.view_dir_distance.xyz, common.normal.xyz);
	float depth_fade_alpha =	ComputeDepthFade(common.platform_input.fragment_position.xy * psDepthConstants.z, common.view_dir_distance.w) * dot(-common.view_dir_distance.xyz, common.normal.xyz);
	index = saturate(index + (1-alpha*depth_fade_alpha) * alpha_modulation_factor);

	float2 paletteCoords = transform_texcoord(float2(index, v_coordinate), palette_transform);
	float4 paletteValue = sample2D(palette, paletteCoords);

	return paletteValue.rgb * ps_material_object_parameters[0] * self_illum_intensity;
}
#endif


#endif  // !defined(_MATERIALS_SHARED_PLASMA_FXH__)