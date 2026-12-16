unit asphere;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createasphere: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group7: TGroupNode;
  Group8: TGroupNode;
  Shape9: TShapeNode;
  Appearance10: TAppearanceNode;
  Material11: TMaterialNode;
  Sphere12: TSphereNode;

procedure InitaspherePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Scripting'] := 1;
X3D0.Meta['title'] := 'asphere.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group7 := TGroupNode.Create;
Group8 := TGroupNode.Create;
Shape9 := TShapeNode.Create;
Appearance10 := TAppearanceNode.Create;
Material11 := TMaterialNode.Create;
Material11.DiffuseColor := Vector3(1, 1, 1);
Appearance10.Material := Material11;
Shape9.Appearance := Appearance10;
Sphere12 := TSphereNode.Create;
Shape9.Geometry := Sphere12;
Group8.FdChildren.Add(Shape9);
Group7.FdChildren.Add(Group8);
X3D0.AddChildren([Group7]);
end;

function Createasphere: TX3DRootNode;
begin
  InitaspherePart0;
  Result := X3D0;
end;

begin
end.
