unit CADPartChildNoTransformation;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateCADPartChildNoTransformation: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group13: TGroupNode;
  WorldInfo14: TWorldInfoNode;
  Background15: TBackgroundNode;
  Viewpoint16: TViewpointNode;
  CADAssembly17: TCADAssemblyNode;
  CADPart18: TCADPartNode;
  CADFace19: TCADFaceNode;
  Shape20: TShapeNode;
  Appearance21: TAppearanceNode;
  Material22: TMaterialNode;
  Cylinder23: TCylinderNode;
  CADFace24: TCADFaceNode;
  Shape25: TShapeNode;
  Cylinder27: TCylinderNode;
  CADFace28: TCADFaceNode;
  Shape29: TShapeNode;
  IndexedTriangleSet31: TIndexedTriangleSetNode;
  Coordinate32: TCoordinateNode;
  CADFace33: TCADFaceNode;
  Shape34: TShapeNode;
  IndexedTriangleSet36: TIndexedTriangleSetNode;
  Coordinate37: TCoordinateNode;

procedure InitCADPartChildNoTransformationPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['CADGeometry'] := 2;
X3D0.Components['EnvironmentalEffects'] := 1;
X3D0.Meta['title'] := 'CADPartChildNoTransformation.x3d';
X3D0.Meta['description'] := 'Developer scene to explore Mantis Issue 528, providing a baseline example with no transformation of CADPart children.';
X3D0.Meta['creator'] := 'Vince Marchetti, Don Brutzman, Hyokwang Lee, Dick Puk';
X3D0.Meta['translator'] := 'Vince Marchetti bushing generation using python scripts';
X3D0.Meta['reference'] := 'https://www.web3d.org/member-only/mantis/view.php?id=528';
X3D0.Meta['warning'] := 'This scene is intended for specification development only.';
X3D0.Meta['created'] := '29 June 2012';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:15:36 GMT';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/CAD/CADPartChildNoTransformation.x3d';
Group13 := TGroupNode.Create;
WorldInfo14 := TWorldInfoNode.Create;
WorldInfo14.Title := 'CADPartChildNoTransformation.x3d';
Group13.FdChildren.Add(WorldInfo14);
Background15 := TBackgroundNode.Create;
Background15.SetSkyColor([Vector3(0.9607843, 1, 0.9607843)]);
Group13.FdChildren.Add(Background15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.Description := 'Hello CAD bushing';
Viewpoint16.Position := Vector3(0, 5, 15);
Viewpoint16.Orientation := Vector4(1, 0, 0, -0.321751);
Group13.FdChildren.Add(Viewpoint16);
CADAssembly17 := TCADAssemblyNode.Create;
CADAssembly17.X3DName := 'DesignPatternAssembly';
CADPart18 := TCADPartNode.Create;
CADPart18.X3DName := 'CADPartExample';
CADFace19 := TCADFaceNode.Create;
CADFace19.X3DName := 'outerSurface';
Shape20 := TShapeNode.Create;
Appearance21 := TAppearanceNode.Create;
Appearance21.X3DName := 'AppearanceGrey';
Material22 := TMaterialNode.Create;
Appearance21.Material := Material22;
Shape20.Appearance := Appearance21;
Cylinder23 := TCylinderNode.Create;
end;

procedure InitCADPartChildNoTransformationPart1;
begin
Cylinder23.Top := False;
Cylinder23.Bottom := False;
Cylinder23.Height := 3;
Cylinder23.Radius := 2;
Shape20.Geometry := Cylinder23;
CADFace19.Shape := Shape20;
CADPart18.FdChildren.Add(CADFace19);
CADFace24 := TCADFaceNode.Create;
CADFace24.X3DName := 'innerSurface';
Shape25 := TShapeNode.Create;
Shape25.Appearance := Appearance21;
Cylinder27 := TCylinderNode.Create;
Cylinder27.Top := False;
Cylinder27.Bottom := False;
Cylinder27.Height := 3;
Cylinder27.Solid := False;
Shape25.Geometry := Cylinder27;
CADFace24.Shape := Shape25;
CADPart18.FdChildren.Add(CADFace24);
CADFace28 := TCADFaceNode.Create;
CADFace28.X3DName := 'topCap';
Shape29 := TShapeNode.Create;
Shape29.Appearance := Appearance21;
IndexedTriangleSet31 := TIndexedTriangleSetNode.Create;
IndexedTriangleSet31.SetIndex([0, 1, 2, 2, 1, 3, 2, 3, 4, 4, 3, 5, 4, 5, 6, 6, 5, 7, 6, 7, 8, 8, 7, 9, 8, 9, 10, 10, 9, 11, 10, 11, 12, 12, 11, 13, 12, 13, 14, 14, 13, 15, 14, 15, 16, 16, 15, 17, 16, 17, 18, 18, 17, 19, 18, 19, 20, 20, 19, 21, 20, 21, 22, 22, 21, 23, 22, 23, 24, 24, 23, 25, 24, 25, 26, 26, 25, 27, 26, 27, 28, 28, 27, 29, 28, 29, 30, 30, 29, 31, 30, 31, 32, 32, 31, 33, 32, 33, 34, 34, 33, 35, 34, 35, 36, 36, 35, 37, 36, 37, 38, 38, 37, 39, 38, 39, 40, 40, 39, 41, 40, 41, 42, 42, 41, 43, 42, 43, 44, 44, 43, 45, 44, 45, 46, 46, 45, 47, 46, 47, 48, 48, 47, 49, 48, 49, 50, 50, 49, 51, 50, 51, 52, 52, 51, 53, 52, 53, 54, 54, 53, 55, 54, 55, 56, 56, 55, 57, 56, 57, 58, 58, 57, 59, 58, 59, 60, 60, 59, 61, 60, 61, 62, 62, 61, 63, 62, 63, 64, 64, 63, 65]);
Coordinate32 := TCoordinateNode.Create;
Coordinate32.SetPoint([Vector3(2, 1.5, 0), Vector3(1, 1.5, 0), Vector3(1.9616, 1.5, 0.3902), Vector3(0.9808, 1.5, 0.1951), Vector3(1.8478, 1.5, 0.7654), Vector3(0.9239, 1.5, 0.3827), Vector3(1.6629, 1.5, 1.1111), Vector3(0.8315, 1.5, 0.5556), Vector3(1.4142, 1.5, 1.4142), Vector3(0.7071, 1.5, 0.7071), Vector3(1.1111, 1.5, 1.6629), Vector3(0.5556, 1.5, 0.8315), Vector3(0.7654, 1.5, 1.8478), Vector3(0.3827, 1.5, 0.9239), Vector3(0.3902, 1.5, 1.9616), Vector3(0.1951, 1.5, 0.9808), Vector3(0, 1.5, 2), Vector3(0, 1.5, 1), Vector3(-0.3902, 1.5, 1.9616), Vector3(-0.1951, 1.5, 0.9808), Vector3(-0.7654, 1.5, 1.8478), Vector3(-0.3827, 1.5, 0.9239), Vector3(-1.1111, 1.5, 1.6629), Vector3(-0.5556, 1.5, 0.8315), Vector3(-1.4142, 1.5, 1.4142), Vector3(-0.7071, 1.5, 0.7071), Vector3(-1.6629, 1.5, 1.1111), Vector3(-0.8315, 1.5, 0.5556), Vector3(-1.8478, 1.5, 0.7654), Vector3(-0.9239, 1.5, 0.3827), Vector3(-1.9616, 1.5, 0.3902), Vector3(-0.9808, 1.5, 0.1951), Vector3(-2, 1.5, 0), Vector3(-1, 1.5, 0), Vector3(-1.9616, 1.5, -0.3902), Vector3(-0.9808, 1.5, -0.1951), Vector3(-1.8478, 1.5, -0.7654), Vector3(-0.9239, 1.5, -0.3827), Vector3(-1.6629, 1.5, -1.1111), Vector3(-0.8315, 1.5, -0.5556), Vector3(-1.4142, 1.5, -1.4142), Vector3(-0.7071, 1.5, -0.7071), Vector3(-1.1111, 1.5, -1.6629), Vector3(-0.5556, 1.5, -0.8315), Vector3(-0.7654, 1.5, -1.8478), Vector3(-0.3827, 1.5, -0.9239), Vector3(-0.3902, 1.5, -1.9616), Vector3(-0.1951, 1.5, -0.9808), Vector3(0, 1.5, -2), Vector3(0, 1.5, -1), Vector3(0.3902, 1.5, -1.9616), Vector3(0.1951, 1.5, -0.9808), Vector3(0.7654, 1.5, -1.8478), Vector3(0.3827, 1.5, -0.9239), Vector3(1.1111, 1.5, -1.6629), Vector3(0.5556, 1.5, -0.8315), Vector3(1.4142, 1.5, -1.4142), Vector3(0.7071, 1.5, -0.7071), Vector3(1.6629, 1.5, -1.1111), Vector3(0.8315, 1.5, -0.5556), Vector3(1.8478, 1.5, -0.7654), Vector3(0.9239, 1.5, -0.3827), Vector3(1.9616, 1.5, -0.3902), Vector3(0.9808, 1.5, -0.1951), Vector3(2, 1.5, 0), Vector3(1, 1.5, 0)]);
IndexedTriangleSet31.Coord := Coordinate32;
Shape29.Geometry := IndexedTriangleSet31;
CADFace28.Shape := Shape29;
CADPart18.FdChildren.Add(CADFace28);
CADFace33 := TCADFaceNode.Create;
CADFace33.X3DName := 'bottomCap';
Shape34 := TShapeNode.Create;
Shape34.Appearance := Appearance21;
IndexedTriangleSet36 := TIndexedTriangleSetNode.Create;
IndexedTriangleSet36.SetIndex([0, 1, 2, 2, 1, 3, 2, 3, 4, 4, 3, 5, 4, 5, 6, 6, 5, 7, 6, 7, 8, 8, 7, 9, 8, 9, 10, 10, 9, 11, 10, 11, 12, 12, 11, 13, 12, 13, 14, 14, 13, 15, 14, 15, 16, 16, 15, 17, 16, 17, 18, 18, 17, 19, 18, 19, 20, 20, 19, 21, 20, 21, 22, 22, 21, 23, 22, 23, 24, 24, 23, 25, 24, 25, 26, 26, 25, 27, 26, 27, 28, 28, 27, 29, 28, 29, 30, 30, 29, 31, 30, 31, 32, 32, 31, 33, 32, 33, 34, 34, 33, 35, 34, 35, 36, 36, 35, 37, 36, 37, 38, 38, 37, 39, 38, 39, 40, 40, 39, 41, 40, 41, 42, 42, 41, 43, 42, 43, 44, 44, 43, 45, 44, 45, 46, 46, 45, 47, 46, 47, 48, 48, 47, 49, 48, 49, 50, 50, 49, 51, 50, 51, 52, 52, 51, 53, 52, 53, 54, 54, 53, 55, 54, 55, 56, 56, 55, 57, 56, 57, 58, 58, 57, 59, 58, 59, 60, 60, 59, 61, 60, 61, 62, 62, 61, 63, 62, 63, 64, 64, 63, 65]);
Coordinate37 := TCoordinateNode.Create;
Coordinate37.FdPoint.Items.Clear;
Coordinate37.FdPoint.Items.Capacity := 66;
end;

procedure InitCADPartChildNoTransformationPart2;
begin
Coordinate37.FdPoint.Items.Add(Vector3(2, -1.5, 0));
Coordinate37.FdPoint.Items.Add(Vector3(1, -1.5, 0));
Coordinate37.FdPoint.Items.Add(Vector3(1.9616, -1.5, -0.3902));
Coordinate37.FdPoint.Items.Add(Vector3(0.9808, -1.5, -0.1951));
Coordinate37.FdPoint.Items.Add(Vector3(1.8478, -1.5, -0.7654));
Coordinate37.FdPoint.Items.Add(Vector3(0.9239, -1.5, -0.3827));
Coordinate37.FdPoint.Items.Add(Vector3(1.6629, -1.5, -1.1111));
Coordinate37.FdPoint.Items.Add(Vector3(0.8315, -1.5, -0.5556));
Coordinate37.FdPoint.Items.Add(Vector3(1.4142, -1.5, -1.4142));
Coordinate37.FdPoint.Items.Add(Vector3(0.7071, -1.5, -0.7071));
Coordinate37.FdPoint.Items.Add(Vector3(1.1111, -1.5, -1.6629));
Coordinate37.FdPoint.Items.Add(Vector3(0.5556, -1.5, -0.8315));
Coordinate37.FdPoint.Items.Add(Vector3(0.7654, -1.5, -1.8478));
Coordinate37.FdPoint.Items.Add(Vector3(0.3827, -1.5, -0.9239));
Coordinate37.FdPoint.Items.Add(Vector3(0.3902, -1.5, -1.9616));
Coordinate37.FdPoint.Items.Add(Vector3(0.1951, -1.5, -0.9808));
Coordinate37.FdPoint.Items.Add(Vector3(0, -1.5, -2));
Coordinate37.FdPoint.Items.Add(Vector3(0, -1.5, -1));
Coordinate37.FdPoint.Items.Add(Vector3(-0.3902, -1.5, -1.9616));
Coordinate37.FdPoint.Items.Add(Vector3(-0.1951, -1.5, -0.9808));
Coordinate37.FdPoint.Items.Add(Vector3(-0.7654, -1.5, -1.8478));
Coordinate37.FdPoint.Items.Add(Vector3(-0.3827, -1.5, -0.9239));
Coordinate37.FdPoint.Items.Add(Vector3(-1.1111, -1.5, -1.6629));
Coordinate37.FdPoint.Items.Add(Vector3(-0.5556, -1.5, -0.8315));
Coordinate37.FdPoint.Items.Add(Vector3(-1.4142, -1.5, -1.4142));
Coordinate37.FdPoint.Items.Add(Vector3(-0.7071, -1.5, -0.7071));
Coordinate37.FdPoint.Items.Add(Vector3(-1.6629, -1.5, -1.1111));
Coordinate37.FdPoint.Items.Add(Vector3(-0.8315, -1.5, -0.5556));
Coordinate37.FdPoint.Items.Add(Vector3(-1.8478, -1.5, -0.7654));
Coordinate37.FdPoint.Items.Add(Vector3(-0.9239, -1.5, -0.3827));
Coordinate37.FdPoint.Items.Add(Vector3(-1.9616, -1.5, -0.3902));
Coordinate37.FdPoint.Items.Add(Vector3(-0.9808, -1.5, -0.1951));
Coordinate37.FdPoint.Items.Add(Vector3(-2, -1.5, 0));
Coordinate37.FdPoint.Items.Add(Vector3(-1, -1.5, 0));
Coordinate37.FdPoint.Items.Add(Vector3(-1.9616, -1.5, 0.3902));
Coordinate37.FdPoint.Items.Add(Vector3(-0.9808, -1.5, 0.1951));
Coordinate37.FdPoint.Items.Add(Vector3(-1.8478, -1.5, 0.7654));
Coordinate37.FdPoint.Items.Add(Vector3(-0.9239, -1.5, 0.3827));
Coordinate37.FdPoint.Items.Add(Vector3(-1.6629, -1.5, 1.1111));
Coordinate37.FdPoint.Items.Add(Vector3(-0.8315, -1.5, 0.5556));
end;

procedure InitCADPartChildNoTransformationPart3;
begin
Coordinate37.FdPoint.Items.Add(Vector3(-1.4142, -1.5, 1.4142));
Coordinate37.FdPoint.Items.Add(Vector3(-0.7071, -1.5, 0.7071));
Coordinate37.FdPoint.Items.Add(Vector3(-1.1111, -1.5, 1.6629));
Coordinate37.FdPoint.Items.Add(Vector3(-0.5556, -1.5, 0.8315));
Coordinate37.FdPoint.Items.Add(Vector3(-0.7654, -1.5, 1.8478));
Coordinate37.FdPoint.Items.Add(Vector3(-0.3827, -1.5, 0.9239));
Coordinate37.FdPoint.Items.Add(Vector3(-0.3902, -1.5, 1.9616));
Coordinate37.FdPoint.Items.Add(Vector3(-0.1951, -1.5, 0.9808));
Coordinate37.FdPoint.Items.Add(Vector3(0, -1.5, 2));
Coordinate37.FdPoint.Items.Add(Vector3(0, -1.5, 1));
Coordinate37.FdPoint.Items.Add(Vector3(0.3902, -1.5, 1.9616));
Coordinate37.FdPoint.Items.Add(Vector3(0.1951, -1.5, 0.9808));
Coordinate37.FdPoint.Items.Add(Vector3(0.7654, -1.5, 1.8478));
Coordinate37.FdPoint.Items.Add(Vector3(0.3827, -1.5, 0.9239));
Coordinate37.FdPoint.Items.Add(Vector3(1.1111, -1.5, 1.6629));
Coordinate37.FdPoint.Items.Add(Vector3(0.5556, -1.5, 0.8315));
Coordinate37.FdPoint.Items.Add(Vector3(1.4142, -1.5, 1.4142));
Coordinate37.FdPoint.Items.Add(Vector3(0.7071, -1.5, 0.7071));
Coordinate37.FdPoint.Items.Add(Vector3(1.6629, -1.5, 1.1111));
Coordinate37.FdPoint.Items.Add(Vector3(0.8315, -1.5, 0.5556));
Coordinate37.FdPoint.Items.Add(Vector3(1.8478, -1.5, 0.7654));
Coordinate37.FdPoint.Items.Add(Vector3(0.9239, -1.5, 0.3827));
Coordinate37.FdPoint.Items.Add(Vector3(1.9616, -1.5, 0.3902));
Coordinate37.FdPoint.Items.Add(Vector3(0.9808, -1.5, 0.1951));
Coordinate37.FdPoint.Items.Add(Vector3(2, -1.5, 0));
Coordinate37.FdPoint.Items.Add(Vector3(1, -1.5, 0));
IndexedTriangleSet36.Coord := Coordinate37;
Shape34.Geometry := IndexedTriangleSet36;
CADFace33.Shape := Shape34;
CADPart18.FdChildren.Add(CADFace33);
CADAssembly17.FdChildren.Add(CADPart18);
Group13.FdChildren.Add(CADAssembly17);
X3D0.AddChildren([Group13]);
end;

function CreateCADPartChildNoTransformation: TX3DRootNode;
begin
  InitCADPartChildNoTransformationPart0;
  InitCADPartChildNoTransformationPart1;
  InitCADPartChildNoTransformationPart2;
  InitCADPartChildNoTransformationPart3;
  Result := X3D0;
end;

begin
end.
