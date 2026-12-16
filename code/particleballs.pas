unit particleballs;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createparticleballs: TX3DRootNode;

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
  ParticleSystem19: TParticleSystemNode;
  ExplosionEmitter20: TExplosionEmitterNode;
  BoundedPhysicsModel21: TBoundedPhysicsModelNode;
  Sphere22: TSphereNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  ComposedCubeMapTexture25: TComposedCubeMapTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ImageTexture30: TImageTextureNode;
  ImageTexture31: TImageTextureNode;
  ComposedShader32: TComposedShaderNode;
  ShaderPart33: TShaderPartNode;
  ShaderPart34: TShaderPartNode;
  FieldVal35: TSFVec3f;
  FieldVal36: TSFNode;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  Sphere41: TSphereNode;

procedure InitparticleballsPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['ParticleSystems'] := 3;
X3D0.Meta['title'] := 'particleflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := 'A flower proto with configurable shaders';
Group13 := TGroupNode.Create;
WorldInfo14 := TWorldInfoNode.Create;
WorldInfo14.Title := 'particleflowers.x3d';
Group13.FdChildren.Add(WorldInfo14);
NavigationInfo15 := TNavigationInfoNode.Create;
NavigationInfo15.SetType(['ANY', 'EXAMINE', 'FLY', 'LOOKAT']);
Group13.FdChildren.Add(NavigationInfo15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.Description := 'Tour Views';
Viewpoint16.Position := Vector3(0, 0, 12);
Group13.FdChildren.Add(Viewpoint16);
Background17 := TBackgroundNode.Create;
Background17.SetFrontUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background17.SetBackUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background17.SetLeftUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background17.SetRightUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background17.SetTopUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background17.SetBottomUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group13.FdChildren.Add(Background17);
Transform18 := TTransformNode.Create;
ParticleSystem19 := TParticleSystemNode.Create;
ParticleSystem19.FdGeometryType.Value := 'GEOMETRY';
ParticleSystem19.MaxParticles := 20;
ExplosionEmitter20 := TExplosionEmitterNode.Create;
ExplosionEmitter20.Speed := 2;
end;

procedure InitparticleballsPart1;
begin
ExplosionEmitter20.Variation := 0.75;
ParticleSystem19.Emitter := ExplosionEmitter20;
BoundedPhysicsModel21 := TBoundedPhysicsModelNode.Create;
Sphere22 := TSphereNode.Create;
Sphere22.Radius := 100;
BoundedPhysicsModel21.Geometry := Sphere22;
ParticleSystem19.FdPhysics.Add(BoundedPhysicsModel21);
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Material24.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material24.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance23.Material := Material24;
ComposedCubeMapTexture25 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture25.X3DName := 'texture';
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture25.Front := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture25.Back := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture25.Left := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture25.Right := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture25.Top := ImageTexture30;
ImageTexture31 := TImageTextureNode.Create;
ImageTexture31.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture25.Bottom := ImageTexture31;
Appearance23.Texture := ComposedCubeMapTexture25;
ComposedShader32 := TComposedShaderNode.Create;
ComposedShader32.Language := slGLSL;
ShaderPart33 := TShaderPartNode.Create;
ShaderPart33.SetUrl(['../shaders/x_iteparticles.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_iteparticles.vs']);
ComposedShader32.FdParts.Add(ShaderPart33);
ShaderPart34 := TShaderPartNode.Create;
ShaderPart34.X3DName := 'commonfs';
end;

procedure InitparticleballsPart2;
begin
ShaderPart34.ShaderType := stFragment;
ShaderPart34.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/commonnew.fs']);
ComposedShader32.FdParts.Add(ShaderPart34);
FieldVal35 := TSFVec3f.Create(ComposedShader32, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader32.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFNode.CreateUndefined(ComposedShader32, False, 'cube');
ComposedShader32.AddCustomFieldOrEvent(FieldVal36);
FieldVal36.Value := ComposedCubeMapTexture25;
FieldVal38 := TSFFloat.Create(ComposedShader32, False, 'bias', 0.5);
ComposedShader32.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(ComposedShader32, False, 'scale', 0.5);
ComposedShader32.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.Create(ComposedShader32, False, 'power', 2);
ComposedShader32.AddCustomFieldOrEvent(FieldVal40);
Appearance23.FdShaders.Add(ComposedShader32);
ParticleSystem19.Appearance := Appearance23;
Sphere41 := TSphereNode.Create;
ParticleSystem19.Geometry := Sphere41;
Transform18.FdChildren.Add(ParticleSystem19);
Group13.FdChildren.Add(Transform18);
X3D0.AddChildren([Group13]);
end;

function Createparticleballs: TX3DRootNode;
begin
  InitparticleballsPart0;
  InitparticleballsPart1;
  InitparticleballsPart2;
  Result := X3D0;
end;

begin
end.
