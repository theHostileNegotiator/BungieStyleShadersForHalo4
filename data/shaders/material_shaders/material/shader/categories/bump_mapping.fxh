#if !defined(_MATERIALS_SHARED_BUMP_FXH__)
#define _MATERIALS_SHARED_BUMP_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef bump_option
// DEFAULT
#define bump_option No_Bump
#endif

#define BUMP_TYPE(bump_option) BUMP_TYPE_##bump_option

#define BUMP_TYPE_No_Bump											301
#define BUMP_TYPE_Standard											302
#define BUMP_TYPE_Detail											303
#define BUMP_TYPE_Detail_Blend										304
#define BUMP_TYPE_Three_Detail_Blend								305
#define BUMP_TYPE_Standard_Wrinkle									306
#define BUMP_TYPE_Detail_Wrinkle									307

#define GET_BUMP(bump_option) GetBumpMap_##bump_option


/*
CATEGORIES
No_Bump
Standard
Detail
Detail_Blend
Three_Detail_Blend
Standard_Wrinkle
Detail_Wrinkle
*/

#if (BUMP_TYPE(bump_option) != BUMP_TYPE_No_Bump)
DECLARE_SAMPLER( normal_map, "Normal Map", "Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif");
#include "next_texture.fxh"

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail) || (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail_Blend) || (BUMP_TYPE(bump_option) == BUMP_TYPE_Three_Detail_Blend)
DECLARE_SAMPLER(normal_detail_map,		"Detail Normal Map", "Detail Normal Map", "shaders/default_bitmaps/bitmaps/default_normal.tif");
#include "next_texture.fxh"
#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail_Blend) || (BUMP_TYPE(bump_option) == BUMP_TYPE_Three_Detail_Blend)
DECLARE_SAMPLER(normal_detail_map2,		"Detail Normal Map 2", "Detail Normal Map 2", "shaders/default_bitmaps/bitmaps/default_normal.tif");
#include "next_texture.fxh"
#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Three_Detail_Blend)
DECLARE_SAMPLER(normal_detail_map3,		"Detail Normal Map 3", "Detail Normal Map 3", "shaders/default_bitmaps/bitmaps/default_normal.tif");
#include "next_texture.fxh"
#endif
#endif
DECLARE_FLOAT_WITH_DEFAULT(normal_detail_dist_max,	"Detail Start Dist.", "Detail Start Dist.", 0, 1, float(5.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(normal_detail_dist_min, 	"Detail End Dist.", "Detail End Dist.", 0, 1, float(1.0));
#include "used_float.fxh"
#endif

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Standard_Wrinkle) || (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail_Wrinkle)
DECLARE_SAMPLER( normal_map_wrinkle, "Normal Map Wrinkle", "Normal Map Wrinkle", "shaders/default_bitmaps/bitmaps/default_normal.tif");
#include "next_texture.fxh"
#endif

float3 GetBumpMap_Standard(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	// Sample normal maps
	float2 normal_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, normal_map_transform);
	float3 base_normal = sample_2d_normal_approx(normal_map, normal_uv);
	
	return normalize(base_normal);
}

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail)
float3 GetBumpMap_Detail(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	// Sample normal maps
	float2 normal_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, normal_map_transform);
	float3 base_normal = sample_2d_normal_approx(normal_map, normal_uv);
	
	float2 detail_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map_transform);
	
	float3 final_normal = CompositeDetailNormalMap(		common,
														 base_normal,
														 normal_detail_map,
														 detail_uv,
														 normal_detail_dist_min,
														 normal_detail_dist_max);

	return normalize(final_normal);
}
#endif

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail_Blend)
float3 GetBumpMap_Detail(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	// Sample normal maps
	float2 normal_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, normal_map_transform);
	float3 base_normal = sample_2d_normal_approx(normal_map, normal_uv);
	
	float2 normal_detail_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map_transform);
	float3 detail_normal1 = sample_2d_normal_approx(normal_detail_map, normal_detail_uv);
	float2 normal_detail2_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map2_transform);
	float3 detail_normal2 = sample_2d_normal_approx(normal_detail_map2, normal_detail2_uv);
	float3 detail_normal= lerp(detail_normal1, detail_normal2, common.albedo.w);
	
	float3 final_normal = (0,0,1);
	
	float lerpAmt = float_remap( common.view_dir_distance.w,
								 normal_detail_dist_min,
								 normal_detail_dist_max,
								 1, 0 );
								 
	final_normal.xy = base_normal.xy + lerpAmt * detail_normal.xy;
	final_normal.z = sqrt(saturate(1.0f + dot(final_normal.xy, -final_normal.xy)));
	/*
	float3 final_normal = CompositeDetailNormalMap(		common,
														 base_normal,
														 normal_detail_map,
														 detail_uv,
														 normal_detail_dist_min,
														 normal_detail_dist_max);
	*/

	return normalize(final_normal);
}
#endif

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Three_Detail_Blend)
float3 GetBumpMap_Detail(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	// Sample normal maps
	float2 normal_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, normal_map_transform);
	float3 base_normal = sample_2d_normal_approx(normal_map, normal_uv);
	
	float2 normal_detail_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map_transform);
	float3 detail_normal1 = sample_2d_normal_approx(normal_detail_map, normal_detail_uv);
	float2 normal_detail2_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map2_transform);
	float3 detail_normal2 = sample_2d_normal_approx(normal_detail_map2, normal_detail2_uv);
	float2 normal_detail3_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map3_transform);
	float3 detail_normal3 = sample_2d_normal_approx(normal_detail_map3, normal_detail2_uv);
	
	float blend1= saturate(2.0f*common.albedo.w);
	float blend2= saturate(2.0f*common.albedo.w - 1.0f);

	float3 first_blend=  lerp(detail_normal1, detail_normal2, blend1);
	float3 detail_normal= lerp(first_blend, detail_normal3, blend2);
	
	float3 final_normal = (0,0,1);
	
	float lerpAmt = float_remap( common.view_dir_distance.w,
								 normal_detail_dist_min,
								 normal_detail_dist_max,
								 1, 0 );
								 
	final_normal.xy = base_normal.xy + lerpAmt * detail_normal.xy;
	final_normal.z = sqrt(saturate(1.0f + dot(final_normal.xy, -final_normal.xy)));
	/*
	float3 final_normal = CompositeDetailNormalMap(		common,
														 base_normal,
														 normal_detail_map,
														 detail_uv,
														 normal_detail_dist_min,
														 normal_detail_dist_max);
	*/

	return normalize(final_normal);
}
#endif

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Standard_Wrinkle) || (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail_Wrinkle)
void add_wrinkle_onto_bump_unnormalized(
	in float2 texcoord,
	in float2 tension,
	inout float3 bump_normal)
{
	float2 normal_map_wrinkle_uv   = transform_texcoord(texcoord.xy, normal_map_wrinkle_transform);
	float3 wrinkle_bump = sample_2d_normal_approx(normal_map_wrinkle, normal_map_wrinkle_uv).xyz;

	wrinkle_bump= lerp(float3(0, 0, 1), wrinkle_bump, tension.r);

	bump_normal= float3(bump_normal.xy+wrinkle_bump.xy, bump_normal.z*wrinkle_bump.z);
	bump_normal= normalize(bump_normal);
}
#endif

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Standard_Wrinkle)
float3 GetBumpMap_Standard_Wrinkle(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	// Sample normal maps
	float2 normal_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, normal_map_transform);
	float3 base_normal = sample_2d_normal_approx(normal_map, normal_uv);
	
	// red  = compression
	// blue = stretch
    float2 tension = common.vertexColor.rg;
#if !defined(cgfx)
	tension.r = 1.0f - tension.r;
#endif
	add_wrinkle_onto_bump_unnormalized(pixel_shader_input.texcoord.xy, tension, base_normal);
	
	return normalize(base_normal);
}
#endif

#if (BUMP_TYPE(bump_option) == BUMP_TYPE_Detail_Wrinkle)
float3 GetBumpMap_Detail_Wrinkle(
	in s_pixel_shader_input pixel_shader_input, in s_common_shader_data common)
{
	// Sample normal maps
	float2 normal_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, normal_map_transform);
	float3 base_normal = sample_2d_normal_approx(normal_map, normal_uv);
	
	float2 detail_uv = transform_texcoord(pixel_shader_input.texcoord.xy, normal_detail_map_transform);
	
	float3 final_normal = CompositeDetailNormalMap(		common,
														 base_normal,
														 normal_detail_map,
														 detail_uv,
														 normal_detail_dist_min,
														 normal_detail_dist_max);

	// red  = compression
	// blue = stretch
    float2 tension = common.vertexColor.rg;
#if !defined(cgfx)
	tension.r = 1.0f - tension.r;
#endif
	add_wrinkle_onto_bump_unnormalized(pixel_shader_input.texcoord.xy, tension, final_normal);

	return normalize(final_normal);
}
#endif

#endif  // (BUMP_TYPE(bump_option) != BUMP_TYPE_No_Bump)

#endif  // !defined(_MATERIALS_SHARED_BUMP_FXH__)