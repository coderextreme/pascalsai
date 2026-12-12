unit GridXZ_20x20Fixed;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateGridXZ_20x20Fixed: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group10: TGroupNode;
  WorldInfo11: TWorldInfoNode;
  Viewpoint12: TViewpointNode;
  Transform13: TTransformNode;
  Group14: TGroupNode;
  Shape15: TShapeNode;
  IndexedLineSet16: TIndexedLineSetNode;
  Color17: TColorNode;
  Coordinate18: TCoordinateNode;
  Transform19: TTransformNode;
  Transform21: TTransformNode;
  Billboard22: TBillboardNode;
  Shape23: TShapeNode;
  Appearance24: TAppearanceNode;
  Material25: TMaterialNode;
  Text26: TTextNode;
  FontStyle27: TFontStyleNode;
  Transform28: TTransformNode;
  Billboard29: TBillboardNode;
  Shape30: TShapeNode;
  Text32: TTextNode;
  Transform34: TTransformNode;
  Billboard35: TBillboardNode;
  Shape36: TShapeNode;
  Text38: TTextNode;
  Transform40: TTransformNode;
  Billboard41: TBillboardNode;
  Shape42: TShapeNode;
  Text44: TTextNode;
  Transform46: TTransformNode;
  Billboard47: TBillboardNode;
  Shape48: TShapeNode;
  Text50: TTextNode;

procedure InitGridXZ_20x20FixedPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'GridXZ_20x20Fixed.x3d';
X3D0.Meta['creator'] := 'MV4204 class';
X3D0.Meta['created'] := '3 September 2000';
X3D0.Meta['modified'] := 'Thu, 10 Dec 2026 07:55:23 GMT';
X3D0.Meta['reference'] := 'GridXY_20x20Fixed.x3d';
X3D0.Meta['reference'] := 'GridYZ_20x20Fixed.x3d';
X3D0.Meta['description'] := 'Line grid authoring tool to enable precise visual measurement of objects in 3D space - fixed position. Oriented along XZ plane, size 20m by 20m, default block size 1m by 1m.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/GridXZ_20x20Fixed.x3d';
Group10 := TGroupNode.Create;
WorldInfo11 := TWorldInfoNode.Create;
WorldInfo11.Title := 'GridXZ_20x20Fixed.x3d';
Group10.FdChildren.Add(WorldInfo11);
Viewpoint12 := TViewpointNode.Create;
Viewpoint12.Description := 'XZ horizontal grid, perpendicular to Y axis (seen from 0 10 25)';
Viewpoint12.Position := Vector3(0, 10, 25);
Viewpoint12.Orientation := Vector4(1, 0, 0, -0.4);
Group10.FdChildren.Add(Viewpoint12);
Transform13 := TTransformNode.Create;
Transform13.X3DName := 'GridLocation';
Group14 := TGroupNode.Create;
Shape15 := TShapeNode.Create;
Shape15.X3DName := 'LinesAlignedAlongZ';
IndexedLineSet16 := TIndexedLineSetNode.Create;
IndexedLineSet16.ColorPerVertex := False;
IndexedLineSet16.SetColorIndex([1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1]);
IndexedLineSet16.SetCoordIndex([1, 22, -1, 2, 23, -1, 3, 24, -1, 4, 25, -1, 5, 26, -1, 6, 27, -1, 7, 28, -1, 8, 29, -1, 9, 30, -1, 10, 31, -1, 11, 32, -1, 12, 33, -1, 13, 34, -1, 14, 35, -1, 15, 36, -1, 16, 37, -1, 17, 38, -1, 18, 39, -1, 19, 40, -1, 20, 41, -1, 21, 42, -1]);
Color17 := TColorNode.Create;
Color17.SetColor([Vector3(0.4, 0.4, 0.4), Vector3(0.8, 0.2, 0), Vector3(0.4, 0.1, 0.05)]);
IndexedLineSet16.Color := Color17;
Coordinate18 := TCoordinateNode.Create;
Coordinate18.X3DName := 'EndPoints';
Coordinate18.SetPoint([Vector3(0, 0, 0), Vector3(-10, 0, 10), Vector3(-9, 0, 10), Vector3(-8, 0, 10), Vector3(-7, 0, 10), Vector3(-6, 0, 10), Vector3(-5, 0, 10), Vector3(-4, 0, 10), Vector3(-3, 0, 10), Vector3(-2, 0, 10), Vector3(-1, 0, 10), Vector3(0, 0, 10), Vector3(1, 0, 10), Vector3(2, 0, 10), Vector3(3, 0, 10), Vector3(4, 0, 10), Vector3(5, 0, 10), Vector3(6, 0, 10), Vector3(7, 0, 10), Vector3(8, 0, 10), Vector3(9, 0, 10), Vector3(10, 0, 10), Vector3(-10, 0, -10), Vector3(-9, 0, -10), Vector3(-8, 0, -10), Vector3(-7, 0, -10), Vector3(-6, 0, -10), Vector3(-5, 0, -10), Vector3(-4, 0, -10), Vector3(-3, 0, -10), Vector3(-2, 0, -10), Vector3(-1, 0, -10), Vector3(0, 0, -10), Vector3(1, 0, -10), Vector3(2, 0, -10), Vector3(3, 0, -10), Vector3(4, 0, -10), Vector3(5, 0, -10), Vector3(6, 0, -10), Vector3(7, 0, -10), Vector3(8, 0, -10), Vector3(9, 0, -10), Vector3(10, 0, -10)]);
IndexedLineSet16.Coord := Coordinate18;
Shape15.Geometry := IndexedLineSet16;
Group14.FdChildren.Add(Shape15);
Transform19 := TTransformNode.Create;
end;

procedure InitGridXZ_20x20FixedPart1;
begin
Transform19.X3DName := 'LinesAlignedAlongX';
Transform19.Rotation := Vector4(0, 1, 0, 1.57079);
Transform19.FdChildren.Add(Shape15);
Group14.FdChildren.Add(Transform19);
Transform21 := TTransformNode.Create;
Transform21.Translation := Vector3(0, -0.5, 0);
Billboard22 := TBillboardNode.Create;
Shape23 := TShapeNode.Create;
Appearance24 := TAppearanceNode.Create;
Appearance24.X3DName := 'DefaultAppearance';
Material25 := TMaterialNode.Create;
Appearance24.Material := Material25;
Shape23.Appearance := Appearance24;
Text26 := TTextNode.Create;
Text26.X3DName := 'CenterTextNode';
Text26.SetText(['origin']);
FontStyle27 := TFontStyleNode.Create;
FontStyle27.X3DName := 'FS4';
FontStyle27.Size := 0.4;
FontStyle27.Justify := fjMiddle;
FontStyle27.JustifyMinor := fjMiddle;
Text26.FontStyle := FontStyle27;
Shape23.Geometry := Text26;
Billboard22.FdChildren.Add(Shape23);
Transform21.FdChildren.Add(Billboard22);
Group14.FdChildren.Add(Transform21);
Transform28 := TTransformNode.Create;
Transform28.Translation := Vector3(10, -0.5, 10);
Billboard29 := TBillboardNode.Create;
Shape30 := TShapeNode.Create;
Shape30.Appearance := Appearance24;
Text32 := TTextNode.Create;
Text32.SetText(['10 0 10']);
Text32.FontStyle := FontStyle27;
Shape30.Geometry := Text32;
Billboard29.FdChildren.Add(Shape30);
Transform28.FdChildren.Add(Billboard29);
Group14.FdChildren.Add(Transform28);
Transform34 := TTransformNode.Create;
Transform34.Translation := Vector3(10, -0.5, -10);
end;

procedure InitGridXZ_20x20FixedPart2;
begin
Billboard35 := TBillboardNode.Create;
Shape36 := TShapeNode.Create;
Shape36.Appearance := Appearance24;
Text38 := TTextNode.Create;
Text38.SetText(['10 0 -10']);
Text38.FontStyle := FontStyle27;
Shape36.Geometry := Text38;
Billboard35.FdChildren.Add(Shape36);
Transform34.FdChildren.Add(Billboard35);
Group14.FdChildren.Add(Transform34);
Transform40 := TTransformNode.Create;
Transform40.Translation := Vector3(-10, -0.5, 10);
Billboard41 := TBillboardNode.Create;
Shape42 := TShapeNode.Create;
Shape42.Appearance := Appearance24;
Text44 := TTextNode.Create;
Text44.SetText(['-10 0 10']);
Text44.FontStyle := FontStyle27;
Shape42.Geometry := Text44;
Billboard41.FdChildren.Add(Shape42);
Transform40.FdChildren.Add(Billboard41);
Group14.FdChildren.Add(Transform40);
Transform46 := TTransformNode.Create;
Transform46.Translation := Vector3(-10, -0.5, -10);
Billboard47 := TBillboardNode.Create;
Shape48 := TShapeNode.Create;
Shape48.Appearance := Appearance24;
Text50 := TTextNode.Create;
Text50.SetText(['-10 0 -10']);
Text50.FontStyle := FontStyle27;
Shape48.Geometry := Text50;
Billboard47.FdChildren.Add(Shape48);
Transform46.FdChildren.Add(Billboard47);
Group14.FdChildren.Add(Transform46);
Transform13.FdChildren.Add(Group14);
Group10.FdChildren.Add(Transform13);
X3D0.AddChildren([Group10]);
end;

function CreateGridXZ_20x20Fixed: TX3DRootNode;
begin
  InitGridXZ_20x20FixedPart0;
  InitGridXZ_20x20FixedPart1;
  InitGridXZ_20x20FixedPart2;
  Result := X3D0;
end;

begin
end.
