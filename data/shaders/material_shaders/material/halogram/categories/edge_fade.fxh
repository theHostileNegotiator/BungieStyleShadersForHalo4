#if !defined(_MATERIALS_SHARED_EDGE_FADE_FXH__)
#define _MATERIALS_SHARED_EDGE_FADE_FXH__

// DETAIL CATEGORIES
#ifndef edge_fade_option
// DEFAULT
#define edge_fade_option None
#endif

#define EDGE_FADE(edge_fade_option) EDGE_FADE_##edge_fade_option

#define EDGE_FADE_None											1201
#define EDGE_FADE_Simple										1202

#define GET_EDGE_FADE(edge_fade_option) GetEdgeFade_##edge_fade_option


/*
CATEGORIES
None
Simple
*/

#endif  // !defined(_MATERIALS_SHARED_EDGE_FADE_FXH__)