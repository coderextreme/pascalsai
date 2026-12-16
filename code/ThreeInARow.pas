unit ThreeInARow;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateThreeInARow: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  NavigationInfo7: TNavigationInfoNode;
  Viewpoint8: TViewpointNode;
  Transform9: TTransformNode;
  Shape10: TShapeNode;
  Appearance11: TAppearanceNode;
  Material12: TMaterialNode;
  Sphere13: TSphereNode;
  Transform14: TTransformNode;
  Transform16: TTransformNode;

procedure InitThreeInARowPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ThreeInARow.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
NavigationInfo7 := TNavigationInfoNode.Create;
NavigationInfo7.SetType(['EXAMINE']);
Group6.FdChildren.Add(NavigationInfo7);
Viewpoint8 := TViewpointNode.Create;
Viewpoint8.Description := 'Cubes';
Viewpoint8.Position := Vector3(0, 0, 12);
Group6.FdChildren.Add(Viewpoint8);
Transform9 := TTransformNode.Create;
Transform9.X3DName := 'first';
Transform9.Translation := Vector3(0, 2, 0);
Shape10 := TShapeNode.Create;
Shape10.X3DName := 'ball';
Appearance11 := TAppearanceNode.Create;
Material12 := TMaterialNode.Create;
Material12.DiffuseColor := Vector3(1, 1, 1);
Appearance11.Material := Material12;
Shape10.Appearance := Appearance11;
Sphere13 := TSphereNode.Create;
Shape10.Geometry := Sphere13;
Transform9.FdChildren.Add(Shape10);
Group6.FdChildren.Add(Transform9);
Transform14 := TTransformNode.Create;
Transform14.FdChildren.Add(Shape10);
Group6.FdChildren.Add(Transform14);
Transform16 := TTransformNode.Create;
Transform16.Translation := Vector3(0, -2, 0);
Transform16.FdChildren.Add(Shape10);
Group6.FdChildren.Add(Transform16);
X3D0.AddChildren([Group6]);
end;

function CreateThreeInARow: TX3DRootNode;
begin
  InitThreeInARowPart0;
  Result := X3D0;
end;

begin
end.
