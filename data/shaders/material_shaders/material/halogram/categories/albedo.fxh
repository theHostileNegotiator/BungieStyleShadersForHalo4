#if !defined(_MATERIALS_SHARED_ALBEDO_FXH__)
#define _MATERIALS_SHARED_ALBEDO_FXH__

// DETAIL CATEGORIES
#ifndef albedo_option
// DEFAULT
#define albedo_option Constant_Color
#endif

#define ALBEDO_TYPE(albedo_option) ALBEDO_TYPE_##albedo_option

#define ALBEDO_TYPE_Constant_Color									101
#define ALBEDO_TYPE_Texture_Color									102
#define ALBEDO_TYPE_Two_Change_Color								103
#define ALBEDO_TYPE_Four_Change_Color								104
#define ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular			105
#define ALBEDO_TYPE_Color_Mask										106

#define GET_ALBEDO(albedo_option) GetAlbedo_##albedo_option


/*
CATEGORIES
Constant_Color
Texture_Color
Two_Change_Color
Four_Change_Color
Four_Change_Color_Applying_To_Specular
Color_Mask
*/

#if (ALBEDO_TYPE(albedo_option) != ALBEDO_TYPE_Constant_Color)
DECLARE_SAMPLER( color_map, "Color Map", "Color Map", "shaders/default_bitmaps/bitmaps/default_diff.tif");
#include "next_texture.fxh"
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Two_Change_Color) || (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Four_Change_Color) || (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular)
DECLARE_SAMPLER(pcc_amount_map,		"Color Change Map", "Color Change Map", "shaders/default_bitmaps/bitmaps/default_monochrome.tif");
#include "next_texture.fxh"
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Color_Mask)
DECLARE_SAMPLER(color_mask_map,		"Color Mask Map", "Color Mask Map", "shaders/default_bitmaps/bitmaps/default_monochrome.tif");
#endif

#if (ALBEDO_TYPE(albedo_option) != ALBEDO_TYPE_Two_Change_Color) || (ALBEDO_TYPE(albedo_option) != ALBEDO_TYPE_Four_Change_Color) || (ALBEDO_TYPE(albedo_option) != ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular)
#include "next_texture.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(albedo_tint,		"Color Tint", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_alpha_scale,		"Alpha Scale", "", 0, 1, float(1.0));
#include "used_float.fxh"
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Color_Mask)
DECLARE_RGB_COLOR_WITH_DEFAULT(albedo_tint_2,		"Color Tint 2", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_alpha_2_scale,		"Alpha Scale 2", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(albedo_3_tint,		"Color Tint 3", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(albedo_3_alpha_scale,		"Alpha Scale 3", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(neutral_gray,		"Neutral Gray", "", float3(1,1,1));
#include "used_float3.fxh"
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Constant_Color)
float4 GetAlbedo_Constant_Color(
	in s_pixel_shader_input pixel_shader_input)
{
	return float4(pow(max(albedo_tint, 0.0001), 0.45454545), albedo_alpha_scale);
}
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Texture_Color)
float4 GetAlbedo_Texture_Color(
	in s_pixel_shader_input pixel_shader_input)
{
	float2 color_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_map_transform);
	float4 albedo_color = sample2DGamma(color_map, color_map_uv);
	
	albedo_color.xyz *= pow(max(albedo_tint, 0.0001), 0.45454545);
	albedo_color.w *= albedo_alpha_scale;
	
	return albedo_color;
}
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Two_Change_Color) || (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular)
float4 GetAlbedo_Two_Change_Color(
	in s_pixel_shader_input pixel_shader_input)
{
	float2 color_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_map_transform);
	float4 albedo_color = sample2DGamma(color_map, color_map_uv);
	
	float2 pcc_amount_map_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, pcc_amount_map_transform);
	float4 pcc_amount = sample2D(pcc_amount_map, pcc_amount_map_uv);

	// apply primary change color
	float4 primary_cc = ps_material_object_parameters[0];
	float4 secondary_cc = ps_material_object_parameters[1];

	float3 albedo_cc = (1.0 - pcc_amount.r + pcc_amount.r*primary_cc) * 
		(1.0 - pcc_amount.g + pcc_amount.g*secondary_cc);

	albedo_color.rgb *= albedo_cc;
	
	return albedo_color;
}
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Four_Change_Color)
float4 GetAlbedo_Four_Change_Color(
	in s_pixel_shader_input pixel_shader_input)
{
	float2 color_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_map_transform);
	float4 albedo_color = sample2DGamma(color_map, color_map_uv);
	
	float2 pcc_amount_map_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, pcc_amount_map_transform);
	float4 pcc_amount = sample2D(pcc_amount_map, pcc_amount_map_uv);

	// apply primary change color
	float4 primary_cc = ps_material_object_parameters[0];
	float4 secondary_cc = ps_material_object_parameters[1];
	float4 tertiary_cc = ps_material_object_parameters[2];
	float4 quaternary_cc = ps_material_object_parameters[3];

	float3 albedo_cc = (1.0 - pcc_amount.r + pcc_amount.r*primary_cc) * 
		(1.0 - pcc_amount.g + pcc_amount.g*secondary_cc) * 
		(1.0 - pcc_amount.b + pcc_amount.b*tertiary_cc) * 
		(1.0 - pcc_amount.a + pcc_amount.a*quaternary_cc);

	albedo_color.rgb *= albedo_cc;
	
	return albedo_color;
}
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Four_Change_Color_Applying_To_Specular)
float4 GetAlbedo_Four_Change_Color_Applying_To_Specular(
	in s_pixel_shader_input pixel_shader_input)
{
	return GetAlbedo_Two_Change_Color(pixel_shader_input);;
}
#endif

#if (ALBEDO_TYPE(albedo_option) == ALBEDO_TYPE_Color_Mask)
float4 GetAlbedo_Color_Mask(
	in s_pixel_shader_input pixel_shader_input)
{
	float2 color_map_uv = transform_texcoord(pixel_shader_input.texcoord.xy, color_map_transform);
	float4 albedo_color = sample2DGamma(color_map, color_map_uv);
	
	float2 color_mask_map_uv   = transform_texcoord(pixel_shader_input.texcoord.xy, color_mask_map_transform);
	float4 color_mask = sample2D(color_mask_map, color_mask_map_uv);

	// apply primary change color
	float4 primary_cc = float4(pow(max(albedo_tint, 0.0001), 0.45454545), albedo_alpha_scale);
	float4 secondary_cc = float4(pow(max(albedo_tint2, 0.0001), 0.45454545), albedo_alpha_scale2);
	float4 tertiary_cc = float4(pow(max(albedo_tint3, 0.0001), 0.45454545), albedo_alpha_scale3);
	float4 neutral = float4(pow(max(neutral_gray, 0.0001), 0.45454545), 1.0);
	

	float4 albedo_cc = 	((1.0 - color_mask.r) + color_mask.r*primary_cc / neutral) * 
						((1.0 - color_mask.g) + color_mask.g*secondary_cc / neutral) * 
						((1.0 - color_mask.b) + color_mask.b*tertiary_cc / neutral);

	albedo_color.rgb *= albedo_cc;
	
	return albedo_color;
}
#endif

#if defined(DO_NOT_USE)
float4 GetAlbedo(
	in s_pixel_shader_input pixel_shader_input)
{
    {// Sample color map.
	    float2 color_map_uv = transform_texcoord(uv, color_map_transform);
		float4 albedo_color = sample2DGamma(color_map, color_map_uv);		

#if defined(TWO_CHANGE_COLOR_MAP) || defined(FOUR_CHANGE_COLOR_MAP) || defined(FOUR_SPEC_CHANGE_COLOR_MAP)
    	float2 pcc_amount_map_uv   = transform_texcoord(uv, pcc_amount_map_transform);
        float4 pcc_amount = sample2D(pcc_amount_map, pcc_amount_map_uv);
		
        // apply primary change color
        float4 primary_cc = ps_material_object_parameters[0];
        float4 secondary_cc = ps_material_object_parameters[1];

		float3 albedo_cc = (1.0 - pcc_amount.r + pcc_amount.r*primary_cc) * 
			(1.0 - pcc_amount.g + pcc_amount.g*secondary_cc);

#if defined(FOUR_CHANGE_COLOR_MAP)
        float4 tertiary_cc = ps_material_object_parameters[2];
        float4 quaternary_cc = ps_material_object_parameters[3];

		albedo_cc *= (1.0 - pcc_amount.b + pcc_amount.b*tertiary_cc) * 
			(1.0 - pcc_amount.a + pcc_amount.a*quaternary_cc);
#endif
		
		albedo_color.rgb *= albedo_cc;
#endif

		albedo_color.rgb *= pow(max(albedo_tint, 0.0001), 0.45454545);
		albedo_color.a *= albedo_alpha_scale;

		return albedo_color;
	}

}
#endif


#endif  // !defined(_MATERIALS_SHARED_ALBEDO_FXH__)