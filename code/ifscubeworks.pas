unit ifscubeworks;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createifscubeworks: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  WorldInfo9: TWorldInfoNode;
  Group10: TGroupNode;
  Shape11: TShapeNode;
  IndexedFaceSet12: TIndexedFaceSetNode;
  Color13: TColorNode;
  Normal14: TNormalNode;
  Coordinate15: TCoordinateNode;

procedure InitifscubeworksPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ifscubeworks.x3d';
X3D0.Meta['identifier'] := 'http://coderextreme.net/X3DJSONLD/src/main/data/ifscubeworks.x3d';
X3D0.Meta['description'] := 'Template for an Indexed Face Set';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := '4 April 2017';
X3D0.Meta['license'] := 'https://www.web3d.org/x3d/content/examples/license.html';
Group8 := TGroupNode.Create;
WorldInfo9 := TWorldInfoNode.Create;
WorldInfo9.Title := 'ifscubeworks.x3d';
Group8.FdChildren.Add(WorldInfo9);
Group10 := TGroupNode.Create;
Shape11 := TShapeNode.Create;
IndexedFaceSet12 := TIndexedFaceSetNode.Create;
IndexedFaceSet12.X3DName := 'IndexedFaceSet';
IndexedFaceSet12.NormalPerVertex := False;
IndexedFaceSet12.SetColorIndex([0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1]);
IndexedFaceSet12.SetNormalIndex([0, 0, 1, 2, 3, 4, 5]);
IndexedFaceSet12.SetCoordIndex([0, 0, 1, -1, 0, 1, 1, -1, 2, 2, 3, 3, -1, 0, 3, 3, 0, -1, 0, 3, 2, 1, -1, 1, 2, 2, 1, -1, 1, 2, 3, 0, -1]);
Color13 := TColorNode.Create;
Color13.SetColor([Vector3(0, 1, 0)]);
IndexedFaceSet12.Color := Color13;
Normal14 := TNormalNode.Create;
Normal14.SetVector([Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(0, -1, 0), Vector3(0, 0, 1)]);
IndexedFaceSet12.Normal := Normal14;
Coordinate15 := TCoordinateNode.Create;
Coordinate15.SetPoint([Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)]);
IndexedFaceSet12.Coord := Coordinate15;
Shape11.Geometry := IndexedFaceSet12;
Group10.FdChildren.Add(Shape11);
Group8.FdChildren.Add(Group10);
X3D0.AddChildren([Group8]);
end;

function Createifscubeworks: TX3DRootNode;
begin
  InitifscubeworksPart0;
  Result := X3D0;
end;

begin
end.
