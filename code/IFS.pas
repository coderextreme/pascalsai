unit IFS;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateIFS: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group9: TGroupNode;
  Group10: TGroupNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  IndexedFaceSet15: TIndexedFaceSetNode;
  ColorRGBA16: TColorRGBANode;
  Coordinate17: TCoordinateNode;
  NavigationInfo18: TNavigationInfoNode;
  Viewpoint19: TViewpointNode;

procedure InitIFSPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['HAnim'] := 1;
X3D0.Meta['title'] := 'IFS.x3d';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/IFS.x3d';
X3D0.Meta['description'] := 'An attempt at a standard LOA-4 skeleton';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'h2.pl';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:55 GMT';
Group9 := TGroupNode.Create;
Group10 := TGroupNode.Create;
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(0, 2.1, 0);
Shape12 := TShapeNode.Create;
Shape12.X3DName := 'HAnimSiteShape';
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(1, 1, 0);
Material14.Transparency := 0.3;
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
IndexedFaceSet15 := TIndexedFaceSetNode.Create;
IndexedFaceSet15.X3DName := 'DiamondIFS';
IndexedFaceSet15.Solid := False;
IndexedFaceSet15.CreaseAngle := 0.5;
IndexedFaceSet15.SetCoordIndex([0, 1, 2, -1, 0, 2, 3, -1, 0, 3, 4, -1, 0, 4, 1, -1, 5, 2, 1, -1, 5, 3, 2, -1, 5, 4, 3, -1, 5, 1, 4, -1]);
ColorRGBA16 := TColorRGBANode.Create;
ColorRGBA16.X3DName := 'HAnimSiteColorRGBA';
ColorRGBA16.SetColor([Vector4(1, 1, 0, 1), Vector4(1, 1, 0, 0.1)]);
IndexedFaceSet15.Color := ColorRGBA16;
Coordinate17 := TCoordinateNode.Create;
Coordinate17.SetPoint([Vector3(0, 0.01, 0), Vector3(-0.01, 0, 0), Vector3(0, 0, 0.01), Vector3(0.01, 0, 0), Vector3(0, 0, -0.01), Vector3(0, -0.01, 0)]);
IndexedFaceSet15.Coord := Coordinate17;
Shape12.Geometry := IndexedFaceSet15;
Transform11.FdChildren.Add(Shape12);
Group10.FdChildren.Add(Transform11);
Group9.FdChildren.Add(Group10);
NavigationInfo18 := TNavigationInfoNode.Create;
end;

procedure InitIFSPart1;
begin
NavigationInfo18.Speed := 1.5;
Group9.FdChildren.Add(NavigationInfo18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.Description := 'default';
Group9.FdChildren.Add(Viewpoint19);
X3D0.AddChildren([Group9]);
end;

function CreateIFS: TX3DRootNode;
begin
  InitIFSPart0;
  InitIFSPart1;
  Result := X3D0;
end;

begin
end.
