unit InlineSoundSource;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateInlineSoundSource: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group12: TGroupNode;
  WorldInfo13: TWorldInfoNode;
  NavigationInfo14: TNavigationInfoNode;
  Background15: TBackgroundNode;
  Viewpoint16: TViewpointNode;
  Transform17: TTransformNode;
  Shape18: TShapeNode;
  Appearance19: TAppearanceNode;
  Material20: TMaterialNode;
  IndexedFaceSet21: TIndexedFaceSetNode;
  Normal22: TNormalNode;
  Coordinate23: TCoordinateNode;
  Transform24: TTransformNode;
  Inline25: TInlineNode;

procedure InitInlineSoundSourcePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'InlineSoundSource.x3d';
X3D0.Meta['description'] := 'This demo is the same with the Single Audio Demo, with the difference that it uses the Inline grouping node. Namely, the scene is an X3D file and all nodes are loaded by Inline node via the "url" of X3D file.';
X3D0.Meta['info'] := 'This work presents an innovative solution of the spatial sound in X3DOM framework, that based on a combinational methodology. Specifically, we suggested the enrichment of X3DOM with spatial sound features, using both the X3D sound nodes and the structure of Web Audio API.';
X3D0.Meta['creator'] := 'Efi Lakka, Athanasios Malamos, Dick Puk, Don Brutzman';
X3D0.Meta['created'] := '28 October 2020';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 16:47:17 GMT';
X3D0.Meta['reference'] := 'CHANGELOG.txt';
X3D0.Meta['TODO'] := 'credit for audio files';
X3D0.Meta['reference'] := 'https://medialab.hmu.gr/minipages/x3domAudio';
X3D0.Meta['identifier'] := 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/InlineSoundSource.x3d';
Group12 := TGroupNode.Create;
WorldInfo13 := TWorldInfoNode.Create;
WorldInfo13.Title := 'InlineSoundSource.x3d';
Group12.FdChildren.Add(WorldInfo13);
NavigationInfo14 := TNavigationInfoNode.Create;
NavigationInfo14.X3DName := 'NAV';
Group12.FdChildren.Add(NavigationInfo14);
Background15 := TBackgroundNode.Create;
Background15.SetFrontUrl(['images/generic/FR1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/FR1.png']);
Background15.SetBackUrl(['images/generic/BK1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/BK1.png']);
Background15.SetLeftUrl(['images/generic/LF1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/LF1.png']);
Background15.SetRightUrl(['images/generic/RT1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/RT1.png']);
Background15.SetTopUrl(['images/generic/UP1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/UP1.png']);
Background15.SetBottomUrl(['images/generic/DN1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/DN1.png']);
Group12.FdChildren.Add(Background15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.X3DName := 'Camera001';
Viewpoint16.Description := 'Camera001';
Viewpoint16.Position := Vector3(0, 2000, 3500);
Viewpoint16.Orientation := Vector4(1, 0, 0, -0.523599);
Viewpoint16.NearDistance := 1;
Viewpoint16.FarDistance := 0;
Group12.FdChildren.Add(Viewpoint16);
Transform17 := TTransformNode.Create;
Transform17.X3DName := 'Floor';
Transform17.Translation := Vector3(1.241, 0, 0.358);
end;

procedure InitInlineSoundSourcePart1;
begin
Shape18 := TShapeNode.Create;
Appearance19 := TAppearanceNode.Create;
Appearance19.X3DName := 'WireColor';
Material20 := TMaterialNode.Create;
Material20.DiffuseColor := Vector3(0.122, 0.114, 0.125);
Appearance19.Material := Material20;
Shape18.Appearance := Appearance19;
IndexedFaceSet21 := TIndexedFaceSetNode.Create;
IndexedFaceSet21.X3DName := 'Box001-GEOMETRY';
IndexedFaceSet21.Solid := False;
IndexedFaceSet21.SetCoordIndex([0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, -1, 9, 10, 11, -1, 12, 13, 14, -1, 15, 16, 17, -1, 18, 19, 20, -1, 21, 22, 23, -1, 24, 25, 26, -1, 27, 28, 29, -1, 30, 31, 32, -1, 33, 34, 35, -1]);
Normal22 := TNormalNode.Create;
Normal22.SetVector([Vector3(0, -1, 0), Vector3(0, -1, 0), Vector3(0, -1, 0), Vector3(0, -1, 0), Vector3(0, -1, 0), Vector3(0, -1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(-1, 0, 0), Vector3(-1, 0, 0), Vector3(-1, 0, 0), Vector3(-1, 0, 0), Vector3(-1, 0, 0)]);
IndexedFaceSet21.Normal := Normal22;
Coordinate23 := TCoordinateNode.Create;
Coordinate23.SetPoint([Vector3(-1000, 0, 1000), Vector3(-1000, 0, -1000), Vector3(1000, 0, -1000), Vector3(1000, 0, -1000), Vector3(1000, 0, 1000), Vector3(-1000, 0, 1000), Vector3(-1000, 8.031588, 1000), Vector3(1000, 8.031588, 1000), Vector3(1000, 8.031588, -1000), Vector3(1000, 8.031588, -1000), Vector3(-1000, 8.031588, -1000), Vector3(-1000, 8.031588, 1000), Vector3(-1000, 0, 1000), Vector3(1000, 0, 1000), Vector3(1000, 8.031588, 1000), Vector3(1000, 8.031588, 1000), Vector3(-1000, 8.031588, 1000), Vector3(-1000, 0, 1000), Vector3(1000, 0, 1000), Vector3(1000, 0, -1000), Vector3(1000, 8.031588, -1000), Vector3(1000, 8.031588, -1000), Vector3(1000, 8.031588, 1000), Vector3(1000, 0, 1000), Vector3(1000, 0, -1000), Vector3(-1000, 0, -1000), Vector3(-1000, 8.031588, -1000), Vector3(-1000, 8.031588, -1000), Vector3(1000, 8.031588, -1000), Vector3(1000, 0, -1000), Vector3(-1000, 0, -1000), Vector3(-1000, 0, 1000), Vector3(-1000, 8.031588, 1000), Vector3(-1000, 8.031588, 1000), Vector3(-1000, 8.031588, -1000), Vector3(-1000, 0, -1000)]);
IndexedFaceSet21.Coord := Coordinate23;
Shape18.Geometry := IndexedFaceSet21;
Transform17.FdChildren.Add(Shape18);
Group12.FdChildren.Add(Transform17);
Transform24 := TTransformNode.Create;
Transform24.X3DName := 'InlineScene';
Inline25 := TInlineNode.Create;
Inline25.X3DName := 'inline';
Inline25.SetUrl(['x3d/example1.x3d', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/x3d/example1.x3d', 'x3d/example1.wrl', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/x3d/example1.wrl']);
Transform24.FdChildren.Add(Inline25);
Group12.FdChildren.Add(Transform24);
X3D0.AddChildren([Group12]);
end;

function CreateInlineSoundSource: TX3DRootNode;
begin
  InitInlineSoundSourcePart0;
  InitInlineSoundSourcePart1;
  Result := X3D0;
end;

begin
end.
