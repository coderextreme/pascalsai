unit geo;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Creategeo: TX3DRootNode;

implementation

uses CastleVectors, CastleRenderOptions;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  NavigationInfo15: TNavigationInfoNode;
  Viewpoint16: TViewpointNode;
  Background17: TBackgroundNode;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  ComposedCubeMapTexture22: TComposedCubeMapTextureNode;
  ImageTexture23: TImageTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ComposedShader29: TComposedShaderNode;
  ShaderPart30: TShaderPartNode;
  ShaderPart31: TShaderPartNode;
  FieldVal32: TSFVec3f;
  FieldVal33: TSFNode;
  FieldVal35: TSFFloat;
  FieldVal36: TSFFloat;
  FieldVal37: TSFFloat;
  ComposedShader38: TComposedShaderNode;
  ShaderPart39: TShaderPartNode;
  ShaderPart40: TShaderPartNode;
  FieldVal41: TSFVec3f;
  FieldVal42: TSFNode;
  FieldVal44: TSFFloat;
  FieldVal45: TSFFloat;
  FieldVal46: TSFFloat;
  Sphere47: TSphereNode;

procedure InitgeoPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'geo.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group14 := TGroupNode.Create;
NavigationInfo15 := TNavigationInfoNode.Create;
NavigationInfo15.SetType(['ANY', 'EXAMINE', 'FLY', 'LOOKAT']);
Group14.FdChildren.Add(NavigationInfo15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.X3DName := 'Tour';
Viewpoint16.Description := 'Tour Views';
Group14.FdChildren.Add(Viewpoint16);
Background17 := TBackgroundNode.Create;
Background17.SetFrontUrl(['../resources/images/bFR.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bFR.png']);
Background17.SetBackUrl(['../resources/images/bBK.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bBK.png']);
Background17.SetLeftUrl(['../resources/images/bLF.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bLF.png']);
Background17.SetRightUrl(['../resources/images/bRT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bRT.png']);
Background17.SetTopUrl(['../resources/images/bTP.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bTP.png']);
Background17.SetBottomUrl(['../resources/images/bBT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bBT.png']);
Group14.FdChildren.Add(Background17);
Transform18 := TTransformNode.Create;
Shape19 := TShapeNode.Create;
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material21.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance20.Material := Material21;
ComposedCubeMapTexture22 := TComposedCubeMapTextureNode.Create;
end;

procedure InitgeoPart1;
begin
ComposedCubeMapTexture22.X3DName := 'texture';
ImageTexture23 := TImageTextureNode.Create;
ImageTexture23.SetUrl(['../resources/images/bFR.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bFR.png']);
ComposedCubeMapTexture22.Front := ImageTexture23;
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/bBK.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bBK.png']);
ComposedCubeMapTexture22.Back := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/bLF.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bLF.png']);
ComposedCubeMapTexture22.Left := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['../resources/images/bRT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bRT.png']);
ComposedCubeMapTexture22.Right := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/bTP.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bTP.png']);
ComposedCubeMapTexture22.Top := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/bBT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/bBT.png']);
ComposedCubeMapTexture22.Bottom := ImageTexture28;
Appearance20.Texture := ComposedCubeMapTexture22;
ComposedShader29 := TComposedShaderNode.Create;
ComposedShader29.Language := slGLSL;
ShaderPart30 := TShaderPartNode.Create;
ShaderPart30.SetUrl(['../shaders/x3dom.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom.vs']);
ComposedShader29.FdParts.Add(ShaderPart30);
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.X3DName := 'common';
ShaderPart31.ShaderType := stFragment;
ShaderPart31.SetUrl(['../shaders/common.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs']);
ComposedShader29.FdParts.Add(ShaderPart31);
FieldVal32 := TSFVec3f.Create(ComposedShader29, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader29.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFNode.CreateUndefined(ComposedShader29, True, 'cube');
ComposedShader29.AddCustomFieldOrEvent(FieldVal33);
FieldVal33.Value := ComposedCubeMapTexture22;
FieldVal35 := TSFFloat.Create(ComposedShader29, True, 'bias', 0.5);
ComposedShader29.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.Create(ComposedShader29, True, 'scale', 0.5);
ComposedShader29.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.Create(ComposedShader29, True, 'power', 2);
end;

procedure InitgeoPart2;
begin
ComposedShader29.AddCustomFieldOrEvent(FieldVal37);
Appearance20.FdShaders.Add(ComposedShader29);
ComposedShader38 := TComposedShaderNode.Create;
ComposedShader38.Language := slGLSL;
ShaderPart39 := TShaderPartNode.Create;
ShaderPart39.SetUrl(['../shaders/x_ite.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs']);
ComposedShader38.FdParts.Add(ShaderPart39);
ShaderPart40 := TShaderPartNode.Create;
ShaderPart40.ShaderType := stFragment;
ShaderPart40.SetUrl(['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ComposedShader38.FdParts.Add(ShaderPart40);
FieldVal41 := TSFVec3f.Create(ComposedShader38, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader38.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFNode.CreateUndefined(ComposedShader38, False, 'cube');
ComposedShader38.AddCustomFieldOrEvent(FieldVal42);
FieldVal42.Value := ComposedCubeMapTexture22;
FieldVal44 := TSFFloat.Create(ComposedShader38, False, 'bias', 0.5);
ComposedShader38.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.Create(ComposedShader38, False, 'scale', 0.5);
ComposedShader38.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFFloat.Create(ComposedShader38, False, 'power', 2);
ComposedShader38.AddCustomFieldOrEvent(FieldVal46);
Appearance20.FdShaders.Add(ComposedShader38);
Shape19.Appearance := Appearance20;
Sphere47 := TSphereNode.Create;
Shape19.Geometry := Sphere47;
Transform18.FdChildren.Add(Shape19);
Group14.FdChildren.Add(Transform18);
X3D0.AddChildren([Group14]);
end;

function Creategeo: TX3DRootNode;
begin
  InitgeoPart0;
  InitgeoPart1;
  InitgeoPart2;
  Result := X3D0;
end;

begin
end.
