unit ScubaTank;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateScubaTank: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  WorldInfo9: TWorldInfoNode;
  Transform10: TTransformNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  Cylinder15: TCylinderNode;
  Transform16: TTransformNode;
  Shape17: TShapeNode;
  Appearance18: TAppearanceNode;
  Sphere20: TSphereNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  Cylinder25: TCylinderNode;
  Group26: TGroupNode;
  Transform27: TTransformNode;
  Transform28: TTransformNode;
  Shape29: TShapeNode;
  Appearance30: TAppearanceNode;
  Material31: TMaterialNode;
  Cylinder32: TCylinderNode;
  Transform33: TTransformNode;
  Shape34: TShapeNode;
  Appearance35: TAppearanceNode;
  Cylinder37: TCylinderNode;
  Transform38: TTransformNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Appearance41: TAppearanceNode;
  Cylinder43: TCylinderNode;
  Transform44: TTransformNode;
  Shape45: TShapeNode;
  Appearance46: TAppearanceNode;
  Cylinder48: TCylinderNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Appearance51: TAppearanceNode;
  Cylinder53: TCylinderNode;
  Background54: TBackgroundNode;

procedure InitScubaTankPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ScubaTank.x3d';
X3D0.Meta['description'] := 'Scuba gear used by Nancy Diving example.';
X3D0.Meta['creator'] := 'Etsuko Lippi';
X3D0.Meta['created'] := '24 January 2001';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:07:43 GMT';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Legacy/ScubaTank.x3d';
Group8 := TGroupNode.Create;
WorldInfo9 := TWorldInfoNode.Create;
WorldInfo9.Title := 'ScubaTank.x3d';
Group8.FdChildren.Add(WorldInfo9);
Transform10 := TTransformNode.Create;
Transform10.X3DName := 'ScubaTank';
Transform11 := TTransformNode.Create;
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.X3DName := 'tank';
Material14.AmbientIntensity := 0.3;
Material14.DiffuseColor := Vector3(0.3, 0.3, 0.5);
Material14.SpecularColor := Vector3(0.7, 0.7, 0.8);
Material14.Shininess := 0.1;
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
Cylinder15 := TCylinderNode.Create;
Cylinder15.Height := 0.7;
Cylinder15.Radius := 0.1;
Shape12.Geometry := Cylinder15;
Transform11.FdChildren.Add(Shape12);
Transform10.FdChildren.Add(Transform11);
Transform16 := TTransformNode.Create;
Transform16.Translation := Vector3(0, 0.35, 0);
Shape17 := TShapeNode.Create;
Appearance18 := TAppearanceNode.Create;
Appearance18.Material := Material14;
Shape17.Appearance := Appearance18;
Sphere20 := TSphereNode.Create;
end;

procedure InitScubaTankPart1;
begin
Sphere20.Radius := 0.098;
Shape17.Geometry := Sphere20;
Transform16.FdChildren.Add(Shape17);
Transform10.FdChildren.Add(Transform16);
Transform21 := TTransformNode.Create;
Transform21.Translation := Vector3(0, -0.35, 0);
Shape22 := TShapeNode.Create;
Shape22.X3DName := 'tankBottom';
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Material24.X3DName := 'black';
Material24.AmbientIntensity := 0.3;
Material24.DiffuseColor := Vector3(0, 0, 0);
Appearance23.Material := Material24;
Shape22.Appearance := Appearance23;
Cylinder25 := TCylinderNode.Create;
Cylinder25.Height := 0.06;
Cylinder25.Radius := 0.115;
Shape22.Geometry := Cylinder25;
Transform21.FdChildren.Add(Shape22);
Transform10.FdChildren.Add(Transform21);
Group26 := TGroupNode.Create;
Group26.X3DName := 'tankNozzle';
Transform27 := TTransformNode.Create;
Transform28 := TTransformNode.Create;
Transform28.Translation := Vector3(0, 0.45, 0);
Shape29 := TShapeNode.Create;
Shape29.X3DName := 'pressure';
Appearance30 := TAppearanceNode.Create;
Material31 := TMaterialNode.Create;
Material31.X3DName := 'pressureColor';
Material31.AmbientIntensity := 0.4;
Material31.DiffuseColor := Vector3(0.91, 0.91, 0.91);
Material31.SpecularColor := Vector3(0.91, 0.9, 0.91);
Material31.Shininess := 0.16;
Appearance30.Material := Material31;
Shape29.Appearance := Appearance30;
Cylinder32 := TCylinderNode.Create;
Cylinder32.Height := 0.1;
Cylinder32.Radius := 0.015;
end;

procedure InitScubaTankPart2;
begin
Shape29.Geometry := Cylinder32;
Transform28.FdChildren.Add(Shape29);
Transform27.FdChildren.Add(Transform28);
Transform33 := TTransformNode.Create;
Transform33.Translation := Vector3(0, 0.5, 0);
Shape34 := TShapeNode.Create;
Shape34.X3DName := 'pressureTop';
Appearance35 := TAppearanceNode.Create;
Appearance35.Material := Material24;
Shape34.Appearance := Appearance35;
Cylinder37 := TCylinderNode.Create;
Cylinder37.Height := 0.02;
Cylinder37.Radius := 0.025;
Shape34.Geometry := Cylinder37;
Transform33.FdChildren.Add(Shape34);
Transform27.FdChildren.Add(Transform33);
Transform38 := TTransformNode.Create;
Transform38.Translation := Vector3(-0.028, 0.462, 0);
Transform38.Rotation := Vector4(0, 0, 1, 1.57);
Transform39 := TTransformNode.Create;
Shape40 := TShapeNode.Create;
Shape40.X3DName := 'connectorToRegulator';
Appearance41 := TAppearanceNode.Create;
Appearance41.Material := Material31;
Shape40.Appearance := Appearance41;
Cylinder43 := TCylinderNode.Create;
Cylinder43.Height := 0.03;
Cylinder43.Radius := 0.01;
Shape40.Geometry := Cylinder43;
Transform39.FdChildren.Add(Shape40);
Transform38.FdChildren.Add(Transform39);
Transform44 := TTransformNode.Create;
Transform44.Translation := Vector3(0, 0.02, 0);
Shape45 := TShapeNode.Create;
Shape45.X3DName := 'connectorToRegulatorTop';
Appearance46 := TAppearanceNode.Create;
Appearance46.Material := Material24;
Shape45.Appearance := Appearance46;
Cylinder48 := TCylinderNode.Create;
Cylinder48.Height := 0.02;
end;

procedure InitScubaTankPart3;
begin
Cylinder48.Radius := 0.02;
Shape45.Geometry := Cylinder48;
Transform44.FdChildren.Add(Shape45);
Transform38.FdChildren.Add(Transform44);
Transform27.FdChildren.Add(Transform38);
Group26.FdChildren.Add(Transform27);
Transform10.FdChildren.Add(Group26);
Transform49 := TTransformNode.Create;
Transform49.Translation := Vector3(0, 0.2, 0);
Shape50 := TShapeNode.Create;
Shape50.X3DName := 'tankHoldBelt';
Appearance51 := TAppearanceNode.Create;
Appearance51.Material := Material24;
Shape50.Appearance := Appearance51;
Cylinder53 := TCylinderNode.Create;
Cylinder53.Height := 0.1;
Cylinder53.Radius := 0.115;
Shape50.Geometry := Cylinder53;
Transform49.FdChildren.Add(Shape50);
Transform10.FdChildren.Add(Transform49);
Group8.FdChildren.Add(Transform10);
Background54 := TBackgroundNode.Create;
Background54.SetSkyColor([Vector3(0.6, 0.6, 0.6)]);
Group8.FdChildren.Add(Background54);
X3D0.AddChildren([Group8]);
end;

function CreateScubaTank: TX3DRootNode;
begin
  InitScubaTankPart0;
  InitScubaTankPart1;
  InitScubaTankPart2;
  InitScubaTankPart3;
  Result := X3D0;
end;

begin
end.
