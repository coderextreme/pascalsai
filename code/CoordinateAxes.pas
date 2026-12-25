unit CoordinateAxes;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateCoordinateAxes: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group7: TGroupNode;
  Collision8: TCollisionNode;
  Group9: TGroupNode;
  Group10: TGroupNode;
  Shape11: TShapeNode;
  Cylinder12: TCylinderNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  Transform15: TTransformNode;
  Shape16: TShapeNode;
  Cone17: TConeNode;
  Transform19: TTransformNode;
  Billboard20: TBillboardNode;
  Shape21: TShapeNode;
  Appearance22: TAppearanceNode;
  Material23: TMaterialNode;
  Text24: TTextNode;
  FontStyle25: TFontStyleNode;
  Transform26: TTransformNode;
  Group27: TGroupNode;
  Group28: TGroupNode;
  Shape29: TShapeNode;
  Appearance31: TAppearanceNode;
  Material32: TMaterialNode;
  Transform33: TTransformNode;
  Shape34: TShapeNode;
  Transform37: TTransformNode;
  Billboard38: TBillboardNode;
  Shape39: TShapeNode;
  Text41: TTextNode;
  Transform43: TTransformNode;
  Group44: TGroupNode;
  Group45: TGroupNode;
  Shape46: TShapeNode;
  Appearance48: TAppearanceNode;
  Material49: TMaterialNode;
  Transform50: TTransformNode;
  Shape51: TShapeNode;
  Transform54: TTransformNode;
  Billboard55: TBillboardNode;
  Shape56: TShapeNode;
  Text58: TTextNode;

procedure InitCoordinateAxesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'CoordinateAxis.x3d';
X3D0.Meta['creator'] := 'Unknown, see X3D Resources Archives';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/CoordinateAxis.x3d';
X3D0.Meta['description'] := 'a box';
Group7 := TGroupNode.Create;
Collision8 := TCollisionNode.Create;
Collision8.X3DName := 'DoNotCollideWithVisualizationWidget';
{ Invoke CoordinateAxes in other scenes as an Inline child inside a scaling Transform node, at the topmost level of the scene graph. }
{ This NavigationInfo allows examine mode and will be overridden by any parent scene. }
{ Each arrow goes from +1m to -1m to allow linear scaling to fit a scene }
{ Note each label rotates about the scene's vertical Y axis for consistency, enabling local orientation by user }
Group9 := TGroupNode.Create;
{ Vertical Y arrow and label }
Group10 := TGroupNode.Create;
Group10.X3DName := 'ArrowGreen';
Shape11 := TShapeNode.Create;
Cylinder12 := TCylinderNode.Create;
Cylinder12.X3DName := 'ArrowCylinder';
Cylinder12.Radius := 0.025;
Cylinder12.Top := False;
Shape11.Geometry := Cylinder12;
Appearance13 := TAppearanceNode.Create;
Appearance13.X3DName := 'Green';
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(0.1, 0.6, 0.1);
Material14.EmissiveColor := Vector3(0.05, 0.2, 0.05);
Appearance13.Material := Material14;
Shape11.Appearance := Appearance13;
Group10.FdChildren.Add(Shape11);
Transform15 := TTransformNode.Create;
Transform15.Translation := Vector3(0, 1, 0);
Shape16 := TShapeNode.Create;
Cone17 := TConeNode.Create;
Cone17.X3DName := 'ArrowCone';
Cone17.BottomRadius := 0.05;
end;

procedure InitCoordinateAxesPart1;
begin
Cone17.Height := 0.1;
Shape16.Geometry := Cone17;
Shape16.Appearance := Appearance13;
Transform15.FdChildren.Add(Shape16);
Group10.FdChildren.Add(Transform15);
Group9.FdChildren.Add(Group10);
Transform19 := TTransformNode.Create;
Transform19.Translation := Vector3(0, 1.08, 0);
Billboard20 := TBillboardNode.Create;
Shape21 := TShapeNode.Create;
Appearance22 := TAppearanceNode.Create;
Appearance22.X3DName := 'LABEL_APPEARANCE';
Material23 := TMaterialNode.Create;
Material23.DiffuseColor := Vector3(1, 1, 0.3);
Material23.EmissiveColor := Vector3(0.33, 0.33, 0.1);
Appearance22.Material := Material23;
Shape21.Appearance := Appearance22;
Text24 := TTextNode.Create;
Text24.SetText(['Y']);
FontStyle25 := TFontStyleNode.Create;
FontStyle25.X3DName := 'LABEL_FONT';
FontStyle25.Family := ffSans;
FontStyle25.Justify := fjMiddle;
FontStyle25.JustifyMinor := fjMiddle;
FontStyle25.Size := 0.2;
Text24.FontStyle := FontStyle25;
Shape21.Geometry := Text24;
Billboard20.FdChildren.Add(Shape21);
Transform19.FdChildren.Add(Billboard20);
Group9.FdChildren.Add(Transform19);
Collision8.Proxy := Group9;
Transform26 := TTransformNode.Create;
Transform26.Rotation := Vector4(0, 0, 1, -1.57079);
{ Horizontal X arrow and label }
Group27 := TGroupNode.Create;
Group28 := TGroupNode.Create;
Group28.X3DName := 'ArrowRed';
Shape29 := TShapeNode.Create;
Shape29.Geometry := Cylinder12;
Appearance31 := TAppearanceNode.Create;
end;

procedure InitCoordinateAxesPart2;
begin
Appearance31.X3DName := 'Red';
Material32 := TMaterialNode.Create;
Material32.DiffuseColor := Vector3(0.7, 0.1, 0.1);
Material32.EmissiveColor := Vector3(0.33, 0, 0);
Appearance31.Material := Material32;
Shape29.Appearance := Appearance31;
Group28.FdChildren.Add(Shape29);
Transform33 := TTransformNode.Create;
Transform33.Translation := Vector3(0, 1, 0);
Shape34 := TShapeNode.Create;
Shape34.Geometry := Cone17;
Shape34.Appearance := Appearance31;
Transform33.FdChildren.Add(Shape34);
Group28.FdChildren.Add(Transform33);
Group27.FdChildren.Add(Group28);
Transform37 := TTransformNode.Create;
Transform37.Rotation := Vector4(0, 0, 1, 1.57079);
Transform37.Translation := Vector3(0.072, 1.1, 0);
{ note label rotated back to original coordinate frame }
Billboard38 := TBillboardNode.Create;
Shape39 := TShapeNode.Create;
Shape39.Appearance := Appearance22;
Text41 := TTextNode.Create;
Text41.SetText(['X']);
Text41.FontStyle := FontStyle25;
Shape39.Geometry := Text41;
Billboard38.FdChildren.Add(Shape39);
Transform37.FdChildren.Add(Billboard38);
Group27.FdChildren.Add(Transform37);
Transform26.FdChildren.Add(Group27);
Collision8.Proxy := Transform26;
Transform43 := TTransformNode.Create;
Transform43.Rotation := Vector4(1, 0, 0, 1.57079);
{ Perpendicular Z arrow and label, note right-hand rule }
Group44 := TGroupNode.Create;
Group45 := TGroupNode.Create;
Group45.X3DName := 'ArrowBlue';
Shape46 := TShapeNode.Create;
Shape46.Geometry := Cylinder12;
Appearance48 := TAppearanceNode.Create;
end;

procedure InitCoordinateAxesPart3;
begin
Appearance48.X3DName := 'Blue';
Material49 := TMaterialNode.Create;
Material49.DiffuseColor := Vector3(0.3, 0.3, 1);
Material49.EmissiveColor := Vector3(0.1, 0.1, 0.33);
Appearance48.Material := Material49;
Shape46.Appearance := Appearance48;
Group45.FdChildren.Add(Shape46);
Transform50 := TTransformNode.Create;
Transform50.Translation := Vector3(0, 1, 0);
Shape51 := TShapeNode.Create;
Shape51.Geometry := Cone17;
Shape51.Appearance := Appearance48;
Transform50.FdChildren.Add(Shape51);
Group45.FdChildren.Add(Transform50);
Group44.FdChildren.Add(Group45);
Transform54 := TTransformNode.Create;
Transform54.Rotation := Vector4(1, 0, 0, -1.57079);
Transform54.Translation := Vector3(0, 1.1, 0.072);
{ note label rotated back to original coordinate frame }
Billboard55 := TBillboardNode.Create;
Shape56 := TShapeNode.Create;
Shape56.Appearance := Appearance22;
Text58 := TTextNode.Create;
Text58.SetText(['Z']);
Text58.FontStyle := FontStyle25;
Shape56.Geometry := Text58;
Billboard55.FdChildren.Add(Shape56);
Transform54.FdChildren.Add(Billboard55);
Group44.FdChildren.Add(Transform54);
Transform43.FdChildren.Add(Group44);
Collision8.Proxy := Transform43;
Group7.FdChildren.Add(Collision8);
X3D0.AddChildren([Group7]);
end;

function CreateCoordinateAxes: TX3DRootNode;
begin
  InitCoordinateAxesPart0;
  InitCoordinateAxesPart1;
  InitCoordinateAxesPart2;
  InitCoordinateAxesPart3;
  Result := X3D0;
end;

begin
end.
