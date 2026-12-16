unit CoordinateAxes;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateCoordinateAxes: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  Collision7: TCollisionNode;
  Group8: TGroupNode;
  Group9: TGroupNode;
  Shape10: TShapeNode;
  Appearance11: TAppearanceNode;
  Material12: TMaterialNode;
  Cylinder13: TCylinderNode;
  Transform14: TTransformNode;
  Shape15: TShapeNode;
  Cone17: TConeNode;
  Transform18: TTransformNode;
  Billboard19: TBillboardNode;
  Shape20: TShapeNode;
  Appearance21: TAppearanceNode;
  Material22: TMaterialNode;
  Text23: TTextNode;
  FontStyle24: TFontStyleNode;
  Transform25: TTransformNode;
  Group26: TGroupNode;
  Group27: TGroupNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  Material30: TMaterialNode;
  Transform32: TTransformNode;
  Shape33: TShapeNode;
  Transform36: TTransformNode;
  Billboard37: TBillboardNode;
  Shape38: TShapeNode;
  Text40: TTextNode;
  Transform42: TTransformNode;
  Group43: TGroupNode;
  Group44: TGroupNode;
  Shape45: TShapeNode;
  Appearance46: TAppearanceNode;
  Material47: TMaterialNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Transform53: TTransformNode;
  Billboard54: TBillboardNode;
  Shape55: TShapeNode;
  Text57: TTextNode;

procedure InitCoordinateAxesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'CoordinateAxis.x3d';
X3D0.Meta['creator'] := 'Unknown, see X3D Resources Archives';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
Collision7 := TCollisionNode.Create;
Collision7.X3DName := 'DoNotCollideWithVisualizationWidget';
Group8 := TGroupNode.Create;
Group9 := TGroupNode.Create;
Group9.X3DName := 'ArrowGreen';
Shape10 := TShapeNode.Create;
Appearance11 := TAppearanceNode.Create;
Appearance11.X3DName := 'Green';
Material12 := TMaterialNode.Create;
Material12.DiffuseColor := Vector3(0.1, 0.6, 0.1);
Material12.EmissiveColor := Vector3(0.05, 0.2, 0.05);
Appearance11.Material := Material12;
Shape10.Appearance := Appearance11;
Cylinder13 := TCylinderNode.Create;
Cylinder13.X3DName := 'ArrowCylinder';
Cylinder13.Top := False;
Cylinder13.Radius := 0.025;
Shape10.Geometry := Cylinder13;
Group9.FdChildren.Add(Shape10);
Transform14 := TTransformNode.Create;
Transform14.Translation := Vector3(0, 1, 0);
Shape15 := TShapeNode.Create;
Shape15.Appearance := Appearance11;
Cone17 := TConeNode.Create;
Cone17.X3DName := 'ArrowCone';
Cone17.Height := 0.1;
Cone17.BottomRadius := 0.05;
Shape15.Geometry := Cone17;
Transform14.FdChildren.Add(Shape15);
Group9.FdChildren.Add(Transform14);
Group8.FdChildren.Add(Group9);
end;

procedure InitCoordinateAxesPart1;
begin
Transform18 := TTransformNode.Create;
Transform18.Translation := Vector3(0, 1.08, 0);
Billboard19 := TBillboardNode.Create;
Shape20 := TShapeNode.Create;
Appearance21 := TAppearanceNode.Create;
Appearance21.X3DName := 'LABEL_APPEARANCE';
Material22 := TMaterialNode.Create;
Material22.DiffuseColor := Vector3(1, 1, 0.3);
Material22.EmissiveColor := Vector3(0.33, 0.33, 0.1);
Appearance21.Material := Material22;
Shape20.Appearance := Appearance21;
Text23 := TTextNode.Create;
Text23.SetText(['Y']);
FontStyle24 := TFontStyleNode.Create;
FontStyle24.X3DName := 'LABEL_FONT';
FontStyle24.Family := ffSans;
FontStyle24.Size := 0.2;
FontStyle24.Justify := fjMiddle;
FontStyle24.JustifyMinor := fjMiddle;
Text23.FontStyle := FontStyle24;
Shape20.Geometry := Text23;
Billboard19.FdChildren.Add(Shape20);
Transform18.FdChildren.Add(Billboard19);
Group8.FdChildren.Add(Transform18);
Collision7.Proxy := Group8;
Transform25 := TTransformNode.Create;
Transform25.Rotation := Vector4(0, 0, 1, -1.57079);
Group26 := TGroupNode.Create;
Group27 := TGroupNode.Create;
Group27.X3DName := 'ArrowRed';
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
Appearance29.X3DName := 'Red';
Material30 := TMaterialNode.Create;
Material30.DiffuseColor := Vector3(0.7, 0.1, 0.1);
Material30.EmissiveColor := Vector3(0.33, 0, 0);
Appearance29.Material := Material30;
Shape28.Appearance := Appearance29;
Shape28.Geometry := Cylinder13;
Group27.FdChildren.Add(Shape28);
end;

procedure InitCoordinateAxesPart2;
begin
Transform32 := TTransformNode.Create;
Transform32.Translation := Vector3(0, 1, 0);
Shape33 := TShapeNode.Create;
Shape33.Appearance := Appearance29;
Shape33.Geometry := Cone17;
Transform32.FdChildren.Add(Shape33);
Group27.FdChildren.Add(Transform32);
Group26.FdChildren.Add(Group27);
Transform36 := TTransformNode.Create;
Transform36.Translation := Vector3(0.072, 1.1, 0);
Transform36.Rotation := Vector4(0, 0, 1, 1.57079);
Billboard37 := TBillboardNode.Create;
Shape38 := TShapeNode.Create;
Shape38.Appearance := Appearance21;
Text40 := TTextNode.Create;
Text40.SetText(['X']);
Text40.FontStyle := FontStyle24;
Shape38.Geometry := Text40;
Billboard37.FdChildren.Add(Shape38);
Transform36.FdChildren.Add(Billboard37);
Group26.FdChildren.Add(Transform36);
Transform25.FdChildren.Add(Group26);
Collision7.Proxy := Transform25;
Transform42 := TTransformNode.Create;
Transform42.Rotation := Vector4(1, 0, 0, 1.57079);
Group43 := TGroupNode.Create;
Group44 := TGroupNode.Create;
Group44.X3DName := 'ArrowBlue';
Shape45 := TShapeNode.Create;
Appearance46 := TAppearanceNode.Create;
Appearance46.X3DName := 'Blue';
Material47 := TMaterialNode.Create;
Material47.DiffuseColor := Vector3(0.3, 0.3, 1);
Material47.EmissiveColor := Vector3(0.1, 0.1, 0.33);
Appearance46.Material := Material47;
Shape45.Appearance := Appearance46;
Shape45.Geometry := Cylinder13;
Group44.FdChildren.Add(Shape45);
Transform49 := TTransformNode.Create;
Transform49.Translation := Vector3(0, 1, 0);
end;

procedure InitCoordinateAxesPart3;
begin
Shape50 := TShapeNode.Create;
Shape50.Appearance := Appearance46;
Shape50.Geometry := Cone17;
Transform49.FdChildren.Add(Shape50);
Group44.FdChildren.Add(Transform49);
Group43.FdChildren.Add(Group44);
Transform53 := TTransformNode.Create;
Transform53.Translation := Vector3(0, 1.1, 0.072);
Transform53.Rotation := Vector4(1, 0, 0, -1.57079);
Billboard54 := TBillboardNode.Create;
Shape55 := TShapeNode.Create;
Shape55.Appearance := Appearance21;
Text57 := TTextNode.Create;
Text57.SetText(['Z']);
Text57.FontStyle := FontStyle24;
Shape55.Geometry := Text57;
Billboard54.FdChildren.Add(Shape55);
Transform53.FdChildren.Add(Billboard54);
Group43.FdChildren.Add(Transform53);
Transform42.FdChildren.Add(Group43);
Collision7.Proxy := Transform42;
Group6.FdChildren.Add(Collision7);
X3D0.AddChildren([Group6]);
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
