#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_HAIR_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_HAIR_FXH__

#include "core/core_types.fxh"
#include "lighting/lighting.fxh"
#include "lighting/vmf.fxh"
#include "lighting/sh.fxh"


DECLARE_FLOAT_WITH_DEFAULT(diffuse_intensity,		"Diffuse Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_SAMPLER( control_map_hair, "Control Map Hair", "Control Map Hair", "shaders/default_bitmaps/bitmaps/default_hair_diff.tif")
#include "next_texture.fxh"

// Specular
DECLARE_RGB_COLOR_WITH_DEFAULT(specular_color,	"Specular Color", "", float3(1,1,1));
#include "used_float3.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_intensity, "Specular Intensity", "", 0, 1, float(1.0));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_power_1,	"Specular Power ", "", 0, 1, float(200));
#include "used_float.fxh"
DECLARE_FLOAT_WITH_DEFAULT(specular_shift,	"Specular Shift", "", -1, 1, float(-0.45));
#include "used_float.fxh"

#if defined(HAIR_SPECULAR_TWO)
	DECLARE_RGB_COLOR_WITH_DEFAULT(specular_color_2,	"Specular Color 2", "", float3(1,1,1));
	#include "used_float3.fxh"
	DECLARE_FLOAT_WITH_DEFAULT(specular_intensity_2, "Specular Intensity 2", "", 0, 1, float(1.0));
	#include "used_float.fxh"
	DECLARE_FLOAT_WITH_DEFAULT(specular_power_2,	"Specular Power 2 ", "", 0, 1, float(10));
	#include "used_float.fxh"
	DECLARE_FLOAT_WITH_DEFAULT(specular_shift_2,	"Specular Shift 2", "", -1, 1, float(-0.45));
	#include "used_float.fxh"
#endif


float3 shiftVector( float3 dirVector, float3 normal, float amount)
{
	float3 shifted = dirVector + amount * normal;
	return normalize(shifted);
}


////////////////////////////////////////////////////////////////////////////////
// hair specular model

float HairSpecular2(const in float3 surface_direction,  const in float3 view, const in float3 light_direction, float power)
{
	float3 H =  normalize(light_direction-view);
	float HdotT = dot(H, surface_direction);
	float sinTH = sqrt(1.0 - HdotT * HdotT);
	float dirAtten = 1;//smoothstep(-1.0, 0.0, HdotT);	
	return dirAtten * pow(sinTH, power);
}

void calc_specular_hair2_initializer(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 direction,
	const in float specular_mask,
	const in float specular_power)
{
	specular = 0.0f;

	#if (defined(xenon) || (DX_VERSION == 11))
		if (common.lighting_mode != LM_PER_PIXEL_FLOATING_SHADOW_SIMPLE && common.lighting_mode != LM_PER_PIXEL_SIMPLE)
		{
			float4 direction_specular_scalar = common.lighting_data.light_direction_specular_scalar[0];
			float3 vmfSpecular = 0.0f;
			
			// removing vmf lighing unless requested by shader			
			#if defined (HAIR_SPECULAR_DIRECT)
				float specular_vmf_direct = HairSpecular2(direction, common.view_dir_distance.xyz, VMFGetVector(common.lighting_data.vmf_data, 0), specular_power);
				vmfSpecular = VMFSpecularCustomEvaluate(common.lighting_data.vmf_data, specular_vmf_direct, 0);
			#endif
			
			#if defined (HAIR_SPECULAR_INDIRECT)
				float specular_vmf_indirect = HairSpecular2(direction, common.view_dir_distance.xyz, VMFGetVector(common.lighting_data.vmf_data, 1), specular_power);
				vmfSpecular += VMFSpecularCustomEvaluate(common.lighting_data.vmf_data, specular_vmf_indirect, 1);
			#endif
			
			specular += vmfSpecular * specular_mask * direction_specular_scalar.w;		
		}
	#endif
}



void calc_specular_hair2_inner_loop(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 direction,	// the vector used to calc the asio look. Currently srf_char_hair passes in the binormal.
	const in float specular_mask,
	const in float specular_power,
	int index)
{
	float4  direction_specular_scalar = common.lighting_data.light_direction_specular_scalar[index];
	float3 intensity = common.lighting_data.light_intensity_diffuse_scalar[index].rgb;	

	float3 specular_result = HairSpecular2(direction, common.view_dir_distance.xyz, direction_specular_scalar.xyz, specular_power);
	
	specular += specular_mask * intensity * direction_specular_scalar.w * specular_result;
}

MAKE_ACCUMULATING_LOOP_3(float3, calc_specular_hair2, float3, float, float, MAX_LIGHTING_COMPONENTS);

////////////////////////////////////////////////////////////////////////////////
// Lambert diffuse model (N·L)

void calc_diffuse_lambert2_initializer(
    inout float3 diffuse,
    const in s_common_shader_data common,
    const in float3 normal)
{
    diffuse = 0.0f;
    #if defined(xenon) || (DX_VERSION == 11)
	diffuse += VMFDiffuse(common.lighting_data.vmf_data, common.normal, common.geometricNormal, common.lighting_data.shadow_mask.g, common.lighting_data.savedAnalyticScalar, common.lighting_mode);
    // diffuse = CompSH(common, diffuse, normal);
#if defined(DEBUG)
	diffuse += ps_debug_ambient_intensity.xyz;
#endif
    #endif

}

void calc_diffuse_lambert2_inner_loop(
    inout float3 diffuse,
    const in s_common_shader_data common,
    const in float3 normal,
    int index)
{
    float3 direction= common.lighting_data.light_direction_specular_scalar[index].xyz;
    float4 intensity_diffuse_scalar= common.lighting_data.light_intensity_diffuse_scalar[index];

    float diffuse_ndotl = saturate(dot(direction, normal));

    diffuse += diffuse_ndotl * intensity_diffuse_scalar.rgb * intensity_diffuse_scalar.a;
}

// build the loop
MAKE_ACCUMULATING_LOOP_1(float3, calc_diffuse_lambert2, float3, MAX_LIGHTING_COMPONENTS);

void GetMaterial_Model_Hair(
	in s_pixel_shader_input pixel_shader_input,
	in s_common_shader_data common,
	in float4 Albedo,
	in float3 Normal,
	in float Specular_Mask,
	out float3 Diffuse,
	out float3 Specular,
	out float EnvironmentContribution,
	out float EnvironmentRoughness,
	inout float3 Envmap_Area_Specular_Only)
{
	Diffuse = float3(0, 0, 0);
	calc_diffuse_lambert2(Diffuse, common, Normal);
	Diffuse *= diffuse_intensity * Albedo;

// Control Map for Specular, Gloss, Reflection , SelfIllum
	float2 control_map_uv	= transform_texcoord(pixel_shader_input.texcoord.xy, control_map_hair_transform);
	float4 control_mask		= sample2DGamma(control_map_hair, control_map_uv);
	
//!-- Specular Lighting				
    float3 specular_1 = 0.0f;
	float3 specular_2 = 0.0f;

	#if defined(NORMALMAP)
		// compute a new binromal incorporating the user defined normal map
		float3 T	= cross(common.tangent_frame[1], common.normal);
		float3 B	= cross(common.normal,T);
		B *= sign(dot(B, common.tangent_frame[1]));
	#else
		// use the binormal straight off the obj
		float3 B = common.tangent_frame[1];
	#endif

	// flipping the binormal in maya to align with engine results
	#if defined(cgfx)
		B = -B;
	#endif
	
	// first layer specular
	// float3 dirVector1 = shiftVector(B, common.normal, specular_shift + control_mask.b);
	float3 dirVector1 = normalize(B + common.normal * (specular_shift + control_mask.b));
	calc_specular_hair2(specular_1, common, dirVector1, common.albedo.a, specular_power_1);	
	specular_1 *= specular_color * specular_intensity * control_mask.r;
	
	float3 Specular1 = float3(0, 0, 0);
	float3 Specular2 = float3(0, 0, 0);
	// calc_specular_hair2(Specular1, common, dirVector1, 1, 50);
	// calc_specular_hair2(Specular2, common, dirVector2, 1, 50);
	Specular = specular_1 + specular_2;
	
	EnvironmentContribution = 0;
	EnvironmentRoughness = 0;
	Envmap_Area_Specular_Only += float3(0, 0, 0);
}

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_HAIR_FXH__)