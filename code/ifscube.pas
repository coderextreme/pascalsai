unit ifscube;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createifscube: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  Group7: TGroupNode;
  Shape8: TShapeNode;
  IndexedFaceSet9: TIndexedFaceSetNode;
  Color10: TColorNode;
  Normal11: TNormalNode;
  Coordinate12: TCoordinateNode;

procedure InitifscubePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ifscube.x3d';
X3D0.Meta['identifier'] := 'http://coderextreme.net/X3DJSONLD/src/main/data/ifscube.x3d';
X3D0.Meta['description'] := 'Template for an Indexed Face Set';
X3D0.Meta['creator'] := 'John Carlson';
Group6 := TGroupNode.Create;
Group7 := TGroupNode.Create;
Shape8 := TShapeNode.Create;
IndexedFaceSet9 := TIndexedFaceSetNode.Create;
IndexedFaceSet9.X3DName := 'IndexedFaceSet';
IndexedFaceSet9.CreaseAngle := 1.57;
IndexedFaceSet9.NormalPerVertex := False;
IndexedFaceSet9.SetColorIndex([0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1]);
IndexedFaceSet9.SetNormalIndex([0, -1, 0, -1, 1, -1, 2, -1, 3, -1, 4, -1, 5, -1]);
IndexedFaceSet9.SetCoordIndex([0, 0, 1, -1, 0, 1, 1, -1, 2, 2, 3, 3, -1, 0, 3, 3, 0, -1, 0, 3, 2, 1, -1, 1, 2, 2, 1, -1, 1, 2, 3, 0, -1]);
Color10 := TColorNode.Create;
Color10.SetColor([Vector3(0, 1, 0)]);
IndexedFaceSet9.Color := Color10;
Normal11 := TNormalNode.Create;
Normal11.SetVector([Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(0, -1, 0), Vector3(0, 0, 1)]);
IndexedFaceSet9.Normal := Normal11;
Coordinate12 := TCoordinateNode.Create;
Coordinate12.SetPoint([Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)]);
IndexedFaceSet9.Coord := Coordinate12;
Shape8.Geometry := IndexedFaceSet9;
Group7.FdChildren.Add(Shape8);
Group6.FdChildren.Add(Group7);
X3D0.AddChildren([Group6]);
end;

function Createifscube: TX3DRootNode;
begin
  InitifscubePart0;
  Result := X3D0;
end;

begin
end.
