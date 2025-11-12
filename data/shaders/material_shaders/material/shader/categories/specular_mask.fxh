#if !defined(_MATERIALS_SHARED_SPECULAR_MASK_FXH__)
#define _MATERIALS_SHARED_SPECULAR_MASK_FXH__

// SPECULAR MASK CATEGORIES
#ifndef specular_mask_option
// DEFAULT
#define specular_mask_option None
#endif

#define SPECULAR_MASK(specular_mask_option) SPECULAR_MASK_##specular_mask_option

#define SPECULAR_MASK_None											501
#define SPECULAR_MASK_Mask_From_Diffuse								502
#define SPECULAR_MASK_Mask_Mult_Diffuse								503
#define SPECULAR_MASK_Mask_From_Texture								504

#define GET_SPECULAR_MASK(specular_mask_option) GetSpecularMask_##specular_mask_option

/*
CATEGORIES
No Specular Mask
Specular_Mask_From_Diffuse
Specular_Mask_Mult_Diffuse
Specular_Mask_From_Texture
*/

#if SPECULAR_MASK(specular_mask_option) != SPECULAR_MASK_None

#if SPECULAR_MASK(specular_mask_option) == SPECULAR_MASK_Mask_From_Texture || SPECULAR_MASK(specular_mask_option) == SPECULAR_MASK_Mask_From_Texture
DECLARE_SAMPLER( specular_map, "Specular Map", "Specular Map", "shaders/default_bitmaps/bitmaps/default_spec.tif" )
#include "next_texture.fxh"
#endif

float GetSpecularMask_Mask_From_Diffuse(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo)
{
	return Albedo.w;
}

#if SPECULAR_MASK(specular_mask_option) == SPECULAR_MASK_Mask_Mult_Diffuse
float GetSpecularMask_Mask_Mult_Diffuse(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo)
{
	float2 specular_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, specular_map_transform);
	float specular_mask = sample2D(specular_map, specular_map_uv).a;
	
	return specular_mask * Albedo.w;
}
#endif

#if SPECULAR_MASK(specular_mask_option) == SPECULAR_MASK_Mask_From_Texture
float GetSpecularMask_Mask_From_Texture(
	in s_pixel_shader_input pixel_shader_input, in float4 Albedo)
{
	float2 specular_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, specular_map_transform);
	float specular_mask = sample2D(specular_map, specular_map_uv).a;
	
	return specular_mask;
}
#endif

#endif  // SPECULAR_MASK(specular_mask_option) != SPECULAR_MASK_None

#endif  // !defined(_MATERIALS_SHARED_SPECULAR_MASK_FXH__)