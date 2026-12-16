unit ArchHalf;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateArchHalf: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group10: TGroupNode;
  WorldInfo11: TWorldInfoNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  IndexedFaceSet15: TIndexedFaceSetNode;
  Coordinate16: TCoordinateNode;

procedure InitArchHalfPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ArchHalf.x3d';
X3D0.Meta['description'] := 'Create a half arch with parameters clearSpanWidth=4; riseHeight=2; depth=3; topAbutmentHeight=0.5; pierWidth=0.5; pierHeight=1. Parameter clearSpanWidth measure refers to a full arc, consider clearSpanWidth/2 for the archHalf width. Modify them with Transform scale or by editing the IndexedFileSet node. See the reference file ArchModelingDiagrams.pdf and the ArchScript_more_readable.js script to find further information.';
X3D0.Meta['creator'] := 'Michele Foti, Don Brutzman';
X3D0.Meta['created'] := '15 December 2014';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:15:23 GMT';
X3D0.Meta['reference'] := 'ArchModelingDiagrams.pdf';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Arch';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/Buildings/ArchHalf.x3d';
Group10 := TGroupNode.Create;
WorldInfo11 := TWorldInfoNode.Create;
WorldInfo11.Title := 'ArchHalf.x3d';
Group10.FdChildren.Add(WorldInfo11);
Shape12 := TShapeNode.Create;
Shape12.X3DName := 'Arch';
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.X3DName := 'MaterialNode';
Material14.DiffuseColor := Vector3(1, 0.75, 0.25);
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
IndexedFaceSet15 := TIndexedFaceSetNode.Create;
IndexedFaceSet15.X3DName := 'ArchIndex';
IndexedFaceSet15.Solid := False;
IndexedFaceSet15.Convex := False;
IndexedFaceSet15.SetCoordIndex([31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 144, -1, 149, 31, 144, 147, -1, 134, 147, 144, 145, -1, 145, 144, 62, 141, -1, 132, 133, 141, 62, -1, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 143, -1, 148, 94, 143, 146, -1, 142, 128, 146, 143, -1, 140, 125, 143, 142, -1, 125, 126, 127, 140, -1, 31, 94, 95, 32, -1, 32, 95, 96, 33, -1, 33, 96, 97, 34, -1, 34, 97, 98, 35, -1, 35, 98, 99, 36, -1, 36, 99, 100, 37, -1, 37, 100, 101, 38, -1, 38, 101, 102, 39, -1, 39, 102, 103, 40, -1, 40, 103, 104, 41, -1, 41, 104, 105, 42, -1, 42, 105, 106, 43, -1, 43, 106, 107, 44, -1, 44, 107, 108, 45, -1, 45, 108, 109, 46, -1, 46, 109, 110, 47, -1, 47, 110, 111, 48, -1, 48, 111, 112, 49, -1, 49, 112, 113, 50, -1, 50, 113, 114, 51, -1, 51, 114, 115, 52, -1, 52, 115, 116, 53, -1, 53, 116, 117, 54, -1, 54, 117, 118, 55, -1, 55, 118, 119, 56, -1, 56, 119, 120, 57, -1, 57, 120, 121, 58, -1, 58, 121, 122, 59, -1, 59, 122, 123, 60, -1, 60, 123, 124, 61, -1, 61, 124, 125, 62, -1, 148, 149, 147, 146, -1, 146, 147, 134, 128, -1, 128, 134, 145, 142, -1, 140, 141, 145, 142, -1, 127, 133, 141, 140, -1, 127, 126, 132, 133, -1, 126, 132, 62, 125, -1, 31, 94, 143, 144, -1, 142, 143, 144, 145, -1, 140, 125, 62, 141, -1, 31, 94, 148, 149, -1]);
Coordinate16 := TCoordinateNode.Create;
Coordinate16.X3DName := 'ArchChord';
Coordinate16.FdPoint.Items.Clear;
Coordinate16.FdPoint.Items.Capacity := 156;
Coordinate16.FdPoint.Items.Add(Vector3(2, 0, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.997498, 0.1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.989975, 0.2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.977372, 0.3, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.959592, 0.4, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.936492, 0.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.907878, 0.6, 0));
end;

procedure InitArchHalfPart1;
begin
Coordinate16.FdPoint.Items.Add(Vector3(1.873499, 0.7, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.83303, 0.8, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.786057, 0.9, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.732051, 1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.670329, 1.1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.6, 1.2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.519868, 1.3, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.428286, 1.4, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.322876, 1.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.2, 1.6, 0));
Coordinate16.FdPoint.Items.Add(Vector3(1.053565, 1.7, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.9020948, 1.785, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.7599342, 1.85, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.6244998, 1.9, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.5425634, 1.925, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.4444097, 1.95, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.3618163, 1.967, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.2821347, 1.98, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.1997498, 1.99, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.1671855, 1.993, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.1413329, 1.995, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.1095034, 1.997, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.08942036, 1.998, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0.06323764, 1.999, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0, 2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.06323764, 1.999, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.08942036, 1.998, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1095034, 1.997, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1413329, 1.995, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1671855, 1.993, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1997498, 1.99, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.2821347, 1.98, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.3618163, 1.967, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.4444097, 1.95, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.5425634, 1.925, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.6244998, 1.9, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.7599342, 1.85, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-0.9020948, 1.785, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.053565, 1.7, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.2, 1.6, 0));
end;

procedure InitArchHalfPart2;
begin
Coordinate16.FdPoint.Items.Add(Vector3(-1.322876, 1.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.428286, 1.4, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.519868, 1.3, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.6, 1.2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.670329, 1.1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.732051, 1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.786057, 0.9, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.83303, 0.8, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.873499, 0.7, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.907878, 0.6, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.936492, 0.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.959592, 0.4, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.977372, 0.3, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.989975, 0.2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-1.997498, 0.1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2, 0, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2, 0, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.997498, 0.1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.989975, 0.2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.977372, 0.3, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.959592, 0.4, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.936492, 0.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.907878, 0.6, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.873499, 0.7, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.83303, 0.8, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.786057, 0.9, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.732051, 1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.670329, 1.1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.6, 1.2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.519868, 1.3, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.428286, 1.4, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.322876, 1.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.2, 1.6, 3));
Coordinate16.FdPoint.Items.Add(Vector3(1.053565, 1.7, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.9020948, 1.785, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.7599342, 1.85, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.6244998, 1.9, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.5425634, 1.925, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.4444097, 1.95, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.3618163, 1.967, 3));
end;

procedure InitArchHalfPart3;
begin
Coordinate16.FdPoint.Items.Add(Vector3(0.2821347, 1.98, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.1997498, 1.99, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.1671855, 1.993, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.1413329, 1.995, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.1095034, 1.997, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.08942036, 1.998, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0.06323764, 1.999, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0, 2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.06323764, 1.999, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.08942036, 1.998, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1095034, 1.997, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1413329, 1.995, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1671855, 1.993, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.1997498, 1.99, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.2821347, 1.98, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.3618163, 1.967, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.4444097, 1.95, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.5425634, 1.925, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.6244998, 1.9, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.7599342, 1.85, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-0.9020948, 1.785, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.053565, 1.7, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.2, 1.6, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.322876, 1.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.428286, 1.4, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.519868, 1.3, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.6, 1.2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.670329, 1.1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.732051, 1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.786057, 0.9, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.83303, 0.8, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.873499, 0.7, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.907878, 0.6, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.936492, 0.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.959592, 0.4, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.977372, 0.3, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.989975, 0.2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-1.997498, 0.1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2, 0, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2, -1, 3));
end;

procedure InitArchHalfPart4;
begin
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, -1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, 2.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, 2.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, -1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2, -1, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2, -1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, -1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, 2.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, 2.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, -1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2, -1, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, 0, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, 0, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, 0, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, 0, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, 2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2, 2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2, 2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2.5, 2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(-2, 2.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(-2, 2.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(0, 2.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(0, 2.5, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2, 2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, 2, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2.5, 2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2, 2, 0));
Coordinate16.FdPoint.Items.Add(Vector3(2, 2.5, 3));
Coordinate16.FdPoint.Items.Add(Vector3(2, 2.5, 0));
IndexedFaceSet15.Coord := Coordinate16;
Shape12.Geometry := IndexedFaceSet15;
Group10.FdChildren.Add(Shape12);
X3D0.AddChildren([Group10]);
end;

function CreateArchHalf: TX3DRootNode;
begin
  InitArchHalfPart0;
  InitArchHalfPart1;
  InitArchHalfPart2;
  InitArchHalfPart3;
  InitArchHalfPart4;
  Result := X3D0;
end;

begin
end.
