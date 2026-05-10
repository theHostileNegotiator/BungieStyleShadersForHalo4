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

#define albedo_option Constant_Color
#define detail_option None
#define self_illumination_option Palettized_Plasma_Change_Color
#define warp_option FromTexture
#define overlay_option Additive
#define edge_fade_option None
#define alpha_blend_source_option Albedo_Alpha_Without_Fresnel

#include "srf_halogram.fx"