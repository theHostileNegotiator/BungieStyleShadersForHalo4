#if !defined(__LIGHTING_SPHERICAL_HARMONICS_FXH)
#define __LIGHTING_SPHERICAL_HARMONICS_FXH

#include "core/core.fxh"
#include "operations/color.fxh"


// [mboulton 4/22/2011] Perform quadratic clamped cosine convolution in specified direction

float3 PerformQuadraticSHCosineConvolution2(
    const in float4 shCoefficients[8],
    const in float3 direction)
{
    float4 n = float4(direction, 1.0f);
    float3 x1, x2, x3;

    x1.r = dot(shCoefficients[0], n);
    x1.g = dot(shCoefficients[1], n);
    x1.b = dot(shCoefficients[2], n);

    float4 vB = n.xyzz * n.yzzx;
    x2.r = dot(shCoefficients[3], vB);
    x2.g = dot(shCoefficients[4], vB);
    x2.b = dot(shCoefficients[5], vB);

    float vC = n.x * n.x - n.y * n.y;
    x3 = shCoefficients[6].rgb * vC;

    float3 irradiance = x1 + x2 + x3;

	return irradiance;
}

// [adamgold 2/1/12] Calculate and return the lighting from the quadratic SH, modulated by SSAO and/or visibility, and use confidence (as energy).
// We're okay with double-lighting on the ground, so we took out the clamped cosine factor.
// [adamgold 2/9/12] Took out confidence here, because we can do it on the CPU
void CompSH2(
			inout float3 diffuse,
            const in s_common_shader_data common,
            const in float3 normal)
{
#if !defined(DISABLE_SH)

	// Only add SH if we are rendering probe based assets like characters, crates, weapons, et cetera
	if (common.lighting_mode == LM_PROBE || common.lighting_mode == LM_PROBE_AO || common.lighting_mode == LM_PER_PIXEL_FORGE ||
		(common.lighting_mode == LM_OBJECT && !ps_boolean_using_static_lightmap_only))
	{	
		float darkeningFactor = 1.0f; // common.lighting_data.shadow_mask.b; // SSAO
				
		if (common.lighting_mode == LM_OBJECT || common.lighting_mode == LM_PROBE_AO || common.lighting_mode == LM_PER_PIXEL_FORGE)
		{
			// For objects with static lightmaps, we comp with a visibility term
			darkeningFactor *= common.lighting_data.visibility;
		}
	
		// Compute the SH, modulated by the SSAO value
		float3 sh = PerformQuadraticSHCosineConvolution2(ps_model_sh_lighting, normal) * darkeningFactor;
		
		// Forge "indoor lighting"
		if (common.lighting_mode == LM_PER_PIXEL_FORGE)
		{
#if defined(FORGE_ISLAND)
			sh = max(0.5, sh);
#else
			sh = max(ps_forge_lightmap_compress_constant.z, sh);
#endif
		}
	
		// lerp
		diffuse = sh;
	}

#endif

}

////////////////////////////////////////////////////////////////////////////////
// Cook Torrance MOD

float3 PerformQuadraticSHCosineConvolutionSpec(
    const in float4 shCoefficients[8],
    const in float3 direction,
	const in float roughness)
{

	float specular_power = 0.27291 * pow(max(roughness, 0.000001), -2.1973);

    float4 n = float4(direction, 1.0f);
    float3 x1, x2, x3;

    x1.r = dot(shCoefficients[0], n);
    x1.g = dot(shCoefficients[1], n);
    x1.b = dot(shCoefficients[2], n);

    float4 vB = n.xyzz * n.yzzx;
    x2.r = dot(shCoefficients[3], vB);
    x2.g = dot(shCoefficients[4], vB);
    x2.b = dot(shCoefficients[5], vB);

    float vC = n.x * n.x - n.y * n.y;
    x3 = shCoefficients[6].rgb * vC;

    float3 irradiance = x1 + x2 + x3;

	return irradiance;
}

////////////////////////////////////////////////////////////////////////////////

void CompSH_Specular(
	inout float3 specular,
	const in s_common_shader_data common,
	const in float3 normal,
	const in float roughness)
{

    specular = 0.0f;

#if (defined(xenon) || (DX_VERSION == 11)) && !defined(DISABLE_VMF)
	if (common.lighting_mode != LM_PER_PIXEL_FLOATING_SHADOW_SIMPLE && common.lighting_mode != LM_PER_PIXEL_SIMPLE)
	{
#if !defined(DISABLE_SH)

	// Only add SH if we are rendering probe based assets like characters, crates, weapons, et cetera
		if (common.lighting_mode == LM_PROBE || common.lighting_mode == LM_PROBE_AO || common.lighting_mode == LM_PER_PIXEL_FORGE ||
			(common.lighting_mode == LM_OBJECT && !ps_boolean_using_static_lightmap_only))
		{	
			float3 view_reflect_dir=reflect(common.view_dir_distance.xyz,normal);
			// float NdotV = saturate(dot(-common.view_dir_distance.xyz, normal));

			float darkeningFactor = 1.0f; // common.lighting_data.shadow_mask.b; // SSAO
					
			if (common.lighting_mode == LM_OBJECT || common.lighting_mode == LM_PROBE_AO || common.lighting_mode == LM_PER_PIXEL_FORGE)
			{
				// For objects with static lightmaps, we comp with a visibility term
				darkeningFactor *= common.lighting_data.visibility;
			}

			// float roughness = material_parameters.x;

			// Compute the SH, modulated by the SSAO value
			// Crap, dirty implementation of roughness in SH Spec
			float3 sh = lerp(PerformQuadraticSHCosineConvolutionSpec(ps_model_sh_lighting, view_reflect_dir, roughness), PerformQuadraticSHCosineConvolution2(ps_model_sh_lighting, normal), pow(roughness, 0.5)) * darkeningFactor;
			// roughness approximation
			// sh *= min(0.125 + pow(1-roughness, 2) * 1.375, 1);
			
			// Forge "indoor lighting"
			if (common.lighting_mode == LM_PER_PIXEL_FORGE)
			{
#if defined(FORGE_ISLAND)
				sh = max(0.5, sh);
#else
				sh = max(ps_forge_lightmap_compress_constant.z, sh);
#endif
			}

			// lerp
			specular = sh;
		}
#endif
	}
#endif

}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//calculating area SH specular for order 3.
float3 ravi_order_2(float3 normal, float4 shCoefficients[8])
{
	//3, 1, 2, 0/6
	float3 x1;
	
//	float3 normal4.xyz= normalize(normal4.xyz);
	
	float4 lighting_constants[10];
	lighting_constants[0] = shCoefficients[0];
	lighting_constants[1] = shCoefficients[1];
	lighting_constants[2] = shCoefficients[2];
	lighting_constants[3] = shCoefficients[3];
	lighting_constants[4] = shCoefficients[4];
	lighting_constants[5] = shCoefficients[5];
	lighting_constants[6] = shCoefficients[6];
	lighting_constants[7] = shCoefficients[7];
	lighting_constants[8] = float4(0,0,0,0);
	lighting_constants[9] = float4(0,0,0,0);
	
	x1.r = dot( normal, lighting_constants[1].rgb);		// linear red
	x1.g = dot( normal, lighting_constants[2].rgb);		// linear green
	x1.b = dot( normal, lighting_constants[3].rgb);		// linear blue
	
	float c1 = 0.429043f;
	float c2 = 0.511664f;
	float c4 = 0.886227f;
	
	float3 lightprobe_color = (c4 * lighting_constants[0].rgb + (-2.f*c2) * x1)/3.1415926535f;
	
//	float3 lightprobe_color = (c4 * lighting_constants[0] + (-2.f*c2) * x1)/3.1415926535f;

	return lightprobe_color;
}

//calculating area SH specular for order 3.
float3 ravi_order_3(float3 normal, float4 shCoefficients[8])
{
	//3, 1, 2, 0/6
	float3 x1, x2, x3;
	
//	float3 normal4.xyz= normalize(normal4.xyz);
	
	float4 lighting_constants[10];
	lighting_constants[0] = shCoefficients[0];
	lighting_constants[1] = shCoefficients[1];
	lighting_constants[2] = shCoefficients[2];
	lighting_constants[3] = shCoefficients[3];
	lighting_constants[4] = shCoefficients[4];
	lighting_constants[5] = shCoefficients[5];
	lighting_constants[6] = shCoefficients[6];
	lighting_constants[7] = shCoefficients[7];
	lighting_constants[8] = float4(0,0,0,0);
	lighting_constants[9] = float4(0,0,0,0);
	
	x1.r = dot( normal, lighting_constants[1].rgb);		// linear red
	x1.g = dot( normal, lighting_constants[2].rgb);		// linear green
	x1.b = dot( normal, lighting_constants[3].rgb);		// linear blue
	
	float3 a = normal.xyz*normal.yzx;
	
	x2.r = dot( a.xyz, lighting_constants[4].rgb);		// quadratic red 1
	x2.g = dot( a.xyz, lighting_constants[5].rgb);		// quadratic green 1
	x2.b = dot( a.xyz, lighting_constants[6].rgb);		// quadratic blue 1
	
	float4 b = float4( normal.xyz*normal.xyz, 1.f/3.f );

	x3.r = dot( b.xyzw, lighting_constants[7].rgba);	// quadratic red 2
	x3.g = dot( b.xyzw, lighting_constants[8].rgba);	// quadratic green 2
	x3.b = dot( b.xyzw, lighting_constants[9].rgba);	// quadratic blue 2
	float c1 = 0.429043f;
	float c2 = 0.511664f;
	float c4 = 0.886227f;
	
	float3 lightprobe_color = (c4 * lighting_constants[0].rgb + (-2.f*c2) * x1 + (-2.f*c1)*x2 - c1 * x3)/3.1415926535f;
	
//	float3 lightprobe_color = (c4 * lighting_constants[0] + (-2.f*c2) * x1)/3.1415926535f;

	return lightprobe_color;
}

void CompSH_Ravi(
			inout float3 diffuse,
            const in s_common_shader_data common,
            const in float3 normal)
{
#if !defined(DISABLE_SH)

	// Only add SH if we are rendering probe based assets like characters, crates, weapons, et cetera
	if (common.lighting_mode == LM_PROBE || common.lighting_mode == LM_PROBE_AO || common.lighting_mode == LM_PER_PIXEL_FORGE ||
		(common.lighting_mode == LM_OBJECT && !ps_boolean_using_static_lightmap_only))
	{	
		float darkeningFactor = 1.0f; // common.lighting_data.shadow_mask.b; // SSAO
				
		if (common.lighting_mode == LM_OBJECT || common.lighting_mode == LM_PROBE_AO || common.lighting_mode == LM_PER_PIXEL_FORGE)
		{
			// For objects with static lightmaps, we comp with a visibility term
			darkeningFactor *= common.lighting_data.visibility;
		}
	
		// Compute the SH, modulated by the SSAO value
		float3 sh = ravi_order_3(normal, ps_model_sh_lighting) * darkeningFactor;
		
		// Forge "indoor lighting"
		if (common.lighting_mode == LM_PER_PIXEL_FORGE)
		{
#if defined(FORGE_ISLAND)
			sh = max(0.5, sh);
#else
			sh = max(ps_forge_lightmap_compress_constant.z, sh);
#endif
		}
	
		// lerp
		diffuse = sh;
	}

#endif

}


#endif // __LIGHTING_SPHERICAL_HARMONICS_FXH