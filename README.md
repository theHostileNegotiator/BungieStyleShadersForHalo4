# Bungie Style Shaders For Halo 4

These are shader codes and parameters ported from the later Bungie games, Halo 3 to Halo Reach to be adapted to Halo 4

To compile run tool through command line, "tool.exe material-shaders bank no_durango material" or with Bonobo (Foundation) Run Tool Command "material shaders" tick "bank" and under "shader build parameters" input "no_durango material"

You can add more fx files and use the below parameters to customise your shader templates  

### Shader Categories  
#### Albedo
*	Constant_Color
*	Texture_Color
*	Two_Change_Color
*	Four_Change_Color
*	Four_Change_Color_Applying_To_Specular
*	Color_Mask
#### Detail
*	None
*	Detail
*	Two_Detail
*	Two_Detail_Blend
*	Two_Detail_Overlay
*	Two_Detail_Black_Point
*	Three_Detail_Blend
#### Bump Map
*	No_Bump
*	Standard
*	Detail
*	Detail_Blend
*	Three_Detail_Blend
*	Standard_Wrinkle
*	Detail_Wrinkle
#### Alpha Test
*	Off
*	On
*	Multmap
#### Specular Mask
*	None
*	Mask_From_Diffuse
*	Mask_Mult_Diffuse
*	Mask_From_Texture
#### Material
*	None
*	Diffuse_Only
*	Cook_Torrance
*	Two_Lobe_Phong
*	Foliage
*	Organism
*	Hair
#### Environment
*	None
*	Per_Pixel
#### Self Illumination
*	None
*	From_Diffuse
*	Simple
*	3_Channel_Self_Illum
*	Self_Illum_Times_Diffuse
*	Illum_Detail
*	Simple_With_Alpha_Mask
*	Multilayer_Additive
*	Change_Color
*	Change_Color_Detail
*	Meter
*	Plasma
*	Palettized_Plasma
#### Parallax
*	None
*	Simple
*	Interpolated
*	Simple_Detail
#### Alpha Blend Source
*	Albedo_Alpha_Without_Fresnel
*	Albedo_Alpha
*	Opacity_Map_Alpha
*	Opacity_Map_RGB
*	Opacity_Map_Alpha_And_Albedo_Alpha

### Halogram Categories
#### Albedo
*	Constant_Color
*	Texture_Color
*	Two_Change_Color
*	Four_Change_Color
*	Four_Change_Color_Applying_To_Specular
*	Color_Mask
#### Detail
*	None
*	Detail
*	Two_Detail
*	Two_Detail_Blend
*	Two_Detail_Overlay
*	Two_Detail_Black_Point
*	Three_Detail_Blend
#### Self Illumination
*	None
*	From_Diffuse
*	Simple
*	3_Channel_Self_Illum
*	Self_Illum_Times_Diffuse
*	Illum_Detail
*	Simple_With_Alpha_Mask
*	Multilayer_Additive
*	Change_Color
*	Change_Color_Detail
*	Meter
*	Plasma
*	Palettized_Plasma
#### Warp
*	None
*	FromTexture
*	SimpleParallax
#### Overlay
*	None
*	Additive
*	Additive_Detail
*	Multiply
*	Multiply_And_Additive_Detail
#### Edge Fade
*	None
*	Simple
#### Alpha Blend Source
*	Albedo_Alpha_Without_Fresnel
*	Albedo_Alpha
*	Opacity_Map_Alpha
*	Opacity_Map_RGB
*	Opacity_Map_Alpha_And_Albedo_Alpha

### Terrain Categories
#### Blend Option
*	Morph
*	Dynamic
*	Distance_Blend_Base
#### Environment Mapping
*	None
*	Per_Pixel
#### Material Type
*	Off
*	Diffuse_Only
*	Diffuse_Plus_Specular
	