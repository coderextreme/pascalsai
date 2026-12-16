unit app;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createapp: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group5: TGroupNode;
  Group6: TGroupNode;
  Shape7: TShapeNode;
  Appearance8: TAppearanceNode;
  Material9: TMaterialNode;
  Box10: TBoxNode;
  Transform11: TTransformNode;

procedure InitappPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'app.x3d';
X3D0.Meta['creator'] := 'Carlson, I';
X3D0.Meta['creator'] := 'Carlson, II';
Group5 := TGroupNode.Create;
Group6 := TGroupNode.Create;
Shape7 := TShapeNode.Create;
Appearance8 := TAppearanceNode.Create;
Material9 := TMaterialNode.Create;
Material9.DiffuseColor := Vector3(1, 0, 0);
Appearance8.Material := Material9;
Shape7.Appearance := Appearance8;
Box10 := TBoxNode.Create;
Shape7.Geometry := Box10;
Group6.FdChildren.Add(Shape7);
Group5.FdChildren.Add(Group6);
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(1, 2, 3);
Transform11.Rotation := Vector4(7, 8, 9, 3.14);
Transform11.Scale := Vector3(4, 5, 6);
Group5.FdChildren.Add(Transform11);
X3D0.AddChildren([Group5]);
end;

function Createapp: TX3DRootNode;
begin
  InitappPart0;
  Result := X3D0;
end;

begin
end.
