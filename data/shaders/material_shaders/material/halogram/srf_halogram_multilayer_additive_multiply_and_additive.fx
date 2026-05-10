//
// File:	 srf_blinn.fx
// Author:	 hocoulby
// Date:	 06/16/10
//
// Surface Shader - Standard Blinn
//
// Copyright (c) 343 Industries. All rights reserved.
//
// Notes:
//

// CATEGORIES
// Albedo
// Detail
// Self Illumination
// Warp
// Overlay
// Edge_Fade
// Alpha_Blend_Source

#define albedo_option Texture_Color
#define detail_option None
#define self_illumination_option Multilayer_Additive
#define warp_option None
#define overlay_option Multiply_And_Additive_Detail
#define edge_fade_option Simple
#define alpha_blend_source_option Albedo_Alpha_Without_Fresnel

#include "srf_halogram.fx"