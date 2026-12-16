unit SmokeTestProgramOutput_MeshLabImport;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateSmokeTestProgramOutput_MeshLabImport: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group5: TGroupNode;
  Shape6: TShapeNode;
  IndexedFaceSet7: TIndexedFaceSetNode;
  Coordinate8: TCoordinateNode;

procedure InitSmokeTestProgramOutput_MeshLabImportPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'CleatClamp.MeshLab.x3d';
X3D0.Meta['description'] := 'Generated from Meshlab X3D Exported';
X3D0.Meta['created'] := '9 June 2021';
Group5 := TGroupNode.Create;
Shape6 := TShapeNode.Create;
IndexedFaceSet7 := TIndexedFaceSetNode.Create;
IndexedFaceSet7.Solid := False;
Coordinate8 := TCoordinateNode.Create;
IndexedFaceSet7.Coord := Coordinate8;
Shape6.Geometry := IndexedFaceSet7;
Group5.FdChildren.Add(Shape6);
X3D0.AddChildren([Group5]);
end;

function CreateSmokeTestProgramOutput_MeshLabImport: TX3DRootNode;
begin
  InitSmokeTestProgramOutput_MeshLabImportPart0;
  Result := X3D0;
end;

begin
end.
