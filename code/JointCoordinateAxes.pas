unit JointCoordinateAxes;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateJointCoordinateAxes: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group3: TGroupNode;
  NavigationInfo4: TNavigationInfoNode;
  Group5: TGroupNode;
  Group6: TGroupNode;
  Shape7: TShapeNode;
  Appearance8: TAppearanceNode;
  Material9: TMaterialNode;
  Cylinder10: TCylinderNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Cone14: TConeNode;
  Transform15: TTransformNode;
  Transform17: TTransformNode;
  Billboard18: TBillboardNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  Text22: TTextNode;
  FontStyle23: TFontStyleNode;
  Transform24: TTransformNode;
  Group25: TGroupNode;
  Transform27: TTransformNode;
  Billboard28: TBillboardNode;
  Shape29: TShapeNode;
  Text31: TTextNode;
  Transform33: TTransformNode;
  Group34: TGroupNode;
  Transform36: TTransformNode;
  Billboard37: TBillboardNode;
  Shape38: TShapeNode;
  Text40: TTextNode;

procedure InitJointCoordinateAxesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['converter'] := 'x3d-tidy V1.0.56, https://www.npmjs.com/package/x3d-tidy';
Group3 := TGroupNode.Create;
NavigationInfo4 := TNavigationInfoNode.Create;
NavigationInfo4.Headlight := False;
Group3.FdChildren.Add(NavigationInfo4);
Group5 := TGroupNode.Create;
Group6 := TGroupNode.Create;
Group6.X3DName := 'ARROW';
Shape7 := TShapeNode.Create;
Appearance8 := TAppearanceNode.Create;
Appearance8.X3DName := 'ARROW_APPEARANCE';
Material9 := TMaterialNode.Create;
Material9.DiffuseColor := Vector3(0.3, 0.3, 1);
Material9.EmissiveColor := Vector3(0.3, 0.3, 0.33);
Appearance8.Material := Material9;
Shape7.Appearance := Appearance8;
Cylinder10 := TCylinderNode.Create;
Cylinder10.Top := False;
Cylinder10.Bottom := False;
Cylinder10.Radius := 0.025;
Shape7.Geometry := Cylinder10;
Group6.FdChildren.Add(Shape7);
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(0, 1, 0);
Shape12 := TShapeNode.Create;
Shape12.X3DName := 'ARROW_POINTER';
Shape12.Appearance := Appearance8;
Cone14 := TConeNode.Create;
Cone14.Height := 0.1;
Cone14.BottomRadius := 0.05;
Shape12.Geometry := Cone14;
Transform11.FdChildren.Add(Shape12);
Group6.FdChildren.Add(Transform11);
Transform15 := TTransformNode.Create;
Transform15.Translation := Vector3(0, -1, 0);
Transform15.Rotation := Vector4(1, 0, 0, 3.1416);
end;

procedure InitJointCoordinateAxesPart1;
begin
Transform15.FdChildren.Add(Shape12);
Group6.FdChildren.Add(Transform15);
Group5.FdChildren.Add(Group6);
Transform17 := TTransformNode.Create;
Transform17.Translation := Vector3(0, 1.08, 0);
Billboard18 := TBillboardNode.Create;
Shape19 := TShapeNode.Create;
Appearance20 := TAppearanceNode.Create;
Appearance20.X3DName := 'LABEL_APPEARANCE';
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(1, 1, 0.3);
Material21.EmissiveColor := Vector3(0.33, 0.33, 0.1);
Appearance20.Material := Material21;
Shape19.Appearance := Appearance20;
Text22 := TTextNode.Create;
Text22.SetText(['Y']);
FontStyle23 := TFontStyleNode.Create;
FontStyle23.X3DName := 'LABEL_FONT';
FontStyle23.Family := ffSans;
FontStyle23.Size := 0.2;
FontStyle23.Justify := fjMiddle;
Text22.FontStyle := FontStyle23;
Shape19.Geometry := Text22;
Billboard18.FdChildren.Add(Shape19);
Transform17.FdChildren.Add(Billboard18);
Group5.FdChildren.Add(Transform17);
Group3.FdChildren.Add(Group5);
Transform24 := TTransformNode.Create;
Transform24.Rotation := Vector4(0, 0, 1, -1.5708);
Group25 := TGroupNode.Create;
Group25.FdChildren.Add(Group6);
Transform27 := TTransformNode.Create;
Transform27.Translation := Vector3(0.072, 1.1, 0);
Transform27.Rotation := Vector4(0, 0, 1, 1.5708);
Billboard28 := TBillboardNode.Create;
Shape29 := TShapeNode.Create;
Shape29.Appearance := Appearance20;
Text31 := TTextNode.Create;
Text31.SetText(['X']);
Text31.FontStyle := FontStyle23;
end;

procedure InitJointCoordinateAxesPart2;
begin
Shape29.Geometry := Text31;
Billboard28.FdChildren.Add(Shape29);
Transform27.FdChildren.Add(Billboard28);
Group25.FdChildren.Add(Transform27);
Transform24.FdChildren.Add(Group25);
Group3.FdChildren.Add(Transform24);
Transform33 := TTransformNode.Create;
Transform33.Rotation := Vector4(1, 0, 0, 1.5708);
Group34 := TGroupNode.Create;
Group34.FdChildren.Add(Group6);
Transform36 := TTransformNode.Create;
Transform36.Translation := Vector3(0, 1.1, 0.072);
Transform36.Rotation := Vector4(1, 0, 0, -1.5708);
Billboard37 := TBillboardNode.Create;
Shape38 := TShapeNode.Create;
Shape38.Appearance := Appearance20;
Text40 := TTextNode.Create;
Text40.SetText(['Z']);
Text40.FontStyle := FontStyle23;
Shape38.Geometry := Text40;
Billboard37.FdChildren.Add(Shape38);
Transform36.FdChildren.Add(Billboard37);
Group34.FdChildren.Add(Transform36);
Transform33.FdChildren.Add(Group34);
Group3.FdChildren.Add(Transform33);
X3D0.AddChildren([Group3]);
end;

function CreateJointCoordinateAxes: TX3DRootNode;
begin
  InitJointCoordinateAxesPart0;
  InitJointCoordinateAxesPart1;
  InitJointCoordinateAxesPart2;
  Result := X3D0;
end;

begin
end.
