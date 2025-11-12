#if !defined(_MATERIALS_SHARED_MATERIAL_MODEL_FXH__)
#define _MATERIALS_SHARED_MATERIAL_MODEL_FXH__

#include "core/core_types.fxh"
#include "lighting/vmf.fxh"

// DETAIL CATEGORIES
#ifndef material_model_option
// DEFAULT
#define material_model_option None
#endif

#define MATERIAL_MODEL(material_model_option) MATERIAL_MODEL_##material_model_option

#define MATERIAL_MODEL_None											601
#define MATERIAL_MODEL_Diffuse_Only									602
#define MATERIAL_MODEL_Cook_Torrance								603
#define MATERIAL_MODEL_Two_Lobe_Phong								604
#define MATERIAL_MODEL_Foliage										605
#define MATERIAL_MODEL_Organism										606
#define MATERIAL_MODEL_Hair											607

#define GET_MATERIAL(material_model_option) GetMaterial_Model_##material_model_option

/*
CATEGORIES
None
Diffuse_Only
Cook_Torrance
Two_Lobe_Phong
Foliage
Organism
Hair
*/

#if (MATERIAL_MODEL(material_model_option) != MATERIAL_MODEL_None)

//*****************************************************************************
// diffuse only
//*****************************************************************************
#if (MATERIAL_MODEL(material_model_option) == MATERIAL_MODEL_Diffuse_Only)
#include "materials/diffuse_only.fxh"
#endif

//*****************************************************************************
// cook torrance
//*****************************************************************************
#if (MATERIAL_MODEL(material_model_option) == MATERIAL_MODEL_Cook_Torrance)
#include "materials/cook_torrance.fxh"
#endif

//*****************************************************************************
// two lobe phong
//*****************************************************************************
#if (MATERIAL_MODEL(material_model_option) == MATERIAL_MODEL_Two_Lobe_Phong)
#include "materials/two_lobe_phong.fxh"
#endif

//*****************************************************************************
// organism
//*****************************************************************************
#if (MATERIAL_MODEL(material_model_option) == MATERIAL_MODEL_Organism)
#include "materials/organism_material.fxh"
#endif

//*****************************************************************************
// hair
//*****************************************************************************
#if (MATERIAL_MODEL(material_model_option) == MATERIAL_MODEL_Hair)
#include "materials/hair_material.fxh"
#endif

#endif  // (MATERIAL_MODEL(material_model_option) != MATERIAL_MODEL_None)

#endif  // !defined(_MATERIALS_SHARED_MATERIAL_MODEL_FXH__)