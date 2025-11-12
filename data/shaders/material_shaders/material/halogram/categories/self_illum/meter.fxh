#if !defined(_MATERIALS_SHARED_METER_FXH__)
#define _MATERIALS_SHARED_METER_FXH__

DECLARE_SAMPLER( meter_map, "Meter Map", "Meter Map", "shaders/default_bitmaps/bitmaps/monochrome_alpha_grid.tif")
#include "next_texture.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(meter_color_off,	"Meter Color Off", "", float3(1.0,0.0,0.0));
#include "used_float3.fxh"
DECLARE_RGB_COLOR_WITH_DEFAULT(meter_color_on,	"Meter Color On", "", float3(0.0,1.0,0.0));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(meter_value,		"Meter Value", "", 0, 1, float(0.5));
#include "used_float.fxh"

float3 GetSelfIllum_Meter(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float3 Albedo)
{

	float2 meter_map_uv	= transform_texcoord(pixel_shader_input.texcoord.xy, meter_map_transform);
	float4 meter_map_sample 	= sample2DGamma(meter_map, meter_map_uv);
	
	float3 selfIllum = (meter_map_sample.x >= 0.5f)
		? (meter_value >= meter_map_sample.w)
			? meter_color_on.xyz
			: meter_color_off.xyz
		: float3(0,0,0);

	return selfIllum;
}

#endif  // !defined(_MATERIALS_SHARED_METER_FXH__)