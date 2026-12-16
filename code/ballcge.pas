unit ballcge;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createballcge: TX3DRootNode;

implementation

uses CastleVectors, CastleRenderOptions;

var
  X3D0: TX3DRootNode;
  Group13: TGroupNode;
  WorldInfo14: TWorldInfoNode;
  NavigationInfo15: TNavigationInfoNode;
  Viewpoint16: TViewpointNode;
  Background17: TBackgroundNode;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  ComposedShader22: TComposedShaderNode;
  ShaderPart23: TShaderPartNode;
  ShaderPart24: TShaderPartNode;
  FieldVal25: TSFVec3f;
  FieldVal26: TSFNode;
  ComposedCubeMapTexture27: TComposedCubeMapTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ImageTexture30: TImageTextureNode;
  ImageTexture31: TImageTextureNode;
  ImageTexture32: TImageTextureNode;
  ImageTexture33: TImageTextureNode;
  FieldVal34: TSFFloat;
  FieldVal35: TSFFloat;
  FieldVal36: TSFFloat;
  Sphere37: TSphereNode;

procedure InitballcgePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Shaders'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Core'] := 1;
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/ball.x3d';
X3D0.Meta['title'] := 'ball.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group13 := TGroupNode.Create;
WorldInfo14 := TWorldInfoNode.Create;
WorldInfo14.Title := 'ball.x3d';
Group13.FdChildren.Add(WorldInfo14);
NavigationInfo15 := TNavigationInfoNode.Create;
NavigationInfo15.SetType(['ANY', 'EXAMINE', 'FLY', 'LOOKAT']);
Group13.FdChildren.Add(NavigationInfo15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.Description := 'Tour Views';
Viewpoint16.Position := Vector3(0, 0, 12);
Group13.FdChildren.Add(Viewpoint16);
Background17 := TBackgroundNode.Create;
Background17.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background17.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background17.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background17.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background17.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background17.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group13.FdChildren.Add(Background17);
Transform18 := TTransformNode.Create;
Shape19 := TShapeNode.Create;
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material21.SpecularColor := Vector3(0.5, 0.5, 0.5);
end;

procedure InitballcgePart1;
begin
Appearance20.Material := Material21;
ComposedShader22 := TComposedShaderNode.Create;
ComposedShader22.Language := slGLSL;
ShaderPart23 := TShaderPartNode.Create;
ShaderPart23.SetUrl(['../shaders/castle.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.vs']);
ComposedShader22.FdParts.Add(ShaderPart23);
ShaderPart24 := TShaderPartNode.Create;
ShaderPart24.X3DName := 'commonfs';
ShaderPart24.ShaderType := stFragment;
ShaderPart24.SetUrl(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ComposedShader22.FdParts.Add(ShaderPart24);
FieldVal25 := TSFVec3f.Create(ComposedShader22, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader22.AddCustomFieldOrEvent(FieldVal25);
FieldVal26 := TSFNode.CreateUndefined(ComposedShader22, False, 'cube');
ComposedShader22.AddCustomFieldOrEvent(FieldVal26);
ComposedCubeMapTexture27 := TComposedCubeMapTextureNode.Create;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture27.Front := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture27.Back := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture27.Left := ImageTexture30;
ImageTexture31 := TImageTextureNode.Create;
ImageTexture31.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture27.Right := ImageTexture31;
ImageTexture32 := TImageTextureNode.Create;
ImageTexture32.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture27.Top := ImageTexture32;
ImageTexture33 := TImageTextureNode.Create;
ImageTexture33.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture27.Bottom := ImageTexture33;
FieldVal26.Value := ComposedCubeMapTexture27;
FieldVal34 := TSFFloat.Create(ComposedShader22, False, 'bias', 0.5);
ComposedShader22.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.Create(ComposedShader22, False, 'scale', 0.5);
ComposedShader22.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.Create(ComposedShader22, False, 'power', 2);
end;

procedure InitballcgePart2;
begin
ComposedShader22.AddCustomFieldOrEvent(FieldVal36);
Appearance20.FdShaders.Add(ComposedShader22);
Shape19.Appearance := Appearance20;
Sphere37 := TSphereNode.Create;
Shape19.Geometry := Sphere37;
Transform18.FdChildren.Add(Shape19);
Group13.FdChildren.Add(Transform18);
X3D0.AddChildren([Group13]);
end;

function Createballcge: TX3DRootNode;
begin
  InitballcgePart0;
  InitballcgePart1;
  InitballcgePart2;
  Result := X3D0;
end;

begin
end.
