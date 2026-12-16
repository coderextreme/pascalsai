unit indexedfacesetPixeltexture_whole;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateindexedfacesetPixeltexture_whole: TX3DRootNode;

implementation

uses CastleVectors, CastleImages;

function MakeRGBAImage(const W, H: Cardinal; const Pixels: array of LongInt): TRGBAlphaImage;
var
  I, Limit: Integer;
  P: PByte;
  V: LongWord;
begin
  Result := TRGBAlphaImage.Create(W, H);
  if (W = 0) or (H = 0) then Exit;
  P := PByte(Result.RawPixels);
  Limit := Integer(W * H) - 1;
  if High(Pixels) < Limit then Limit := High(Pixels);
  for I := 0 to Limit do
  begin
    V := LongWord(Pixels[I]);          { X3D packs pixels as 0xRRGGBBAA }
    P[0] := (V shr 24) and $FF;        { R }
    P[1] := (V shr 16) and $FF;        { G }
    P[2] := (V shr 8)  and $FF;        { B }
    P[3] := V and $FF;                 { A }
    Inc(P, 4);
  end;
end;

var
  X3D0: TX3DRootNode;
  Group21: TGroupNode;
  Viewpoint22: TViewpointNode;
  Viewpoint23: TViewpointNode;
  Viewpoint24: TViewpointNode;
  Viewpoint25: TViewpointNode;
  Viewpoint26: TViewpointNode;
  Viewpoint27: TViewpointNode;
  NavigationInfo28: TNavigationInfoNode;
  Shape29: TShapeNode;
  Appearance30: TAppearanceNode;
  Material31: TMaterialNode;
  PixelTexture32: TPixelTextureNode;
  TextureProperties33: TTexturePropertiesNode;
  IndexedFaceSet34: TIndexedFaceSetNode;
  Color35: TColorNode;
  TextureCoordinate36: TTextureCoordinateNode;
  Coordinate37: TCoordinateNode;

procedure InitindexedfacesetPixeltexture_wholePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'indexedfaceset_pixeltexture_whole.x3d';
X3D0.Meta['warning'] := 'file did not transform to vrml97';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_whole-front.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_whole-rear.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_whole-top.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_whole-bottom.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_whole-left.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_whole-right.jpg';
X3D0.Meta['reference'] := 'http://www.nist.gov/vrml.html';
X3D0.Meta['reference'] := 'http://www.itl.nist.gov/div897/ctg/vrml/vrml.html';
X3D0.Meta['creator'] := 'http://www.itl.nist.gov/div897/ctg/vrml/members.html';
X3D0.Meta['disclaimer'] := 'This file was provided by the National Institute of Standards and Technology, and is part of the X3D Conformance Test Suite, available at http://www.nist.gov/vrml.html The information contained within this file is provided for use in establishing conformance to the ISO VRML97 Specification. Conformance to this test does not imply recommendation or endorsement by the National Institute of Standards and Technology. This software can be redistributed and/or modified freely provided that any derivative works bear some notice that they are derived from it, and any modified versions bear some notice that they have been modified.';
X3D0.Meta['info'] := 'Correct definition and compliance of this conformance scene is maintained by the X3D Working Group, https://www.web3d.org/working-groups/x3d';
X3D0.Meta['translator'] := 'Michael Kass NIST, Don Brutzman NPS';
X3D0.Meta['translated'] := '21 January 2001';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:55 GMT';
X3D0.Meta['description'] := 'Test of browser ability to map the entire portion of an PixelTexture onto an IndexedFaceSet geometry. Four equal sized red (bottom left), green (bottom right) yellow (top left) and white (top right) squares in the pixel texture map all the faces of the cube.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/ConformanceNist/GeometricProperties/TextureCoordinate/indexedfaceset_pixeltexture_whole.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group21 := TGroupNode.Create;
Viewpoint22 := TViewpointNode.Create;
Viewpoint22.Description := 'Front View';
Group21.FdChildren.Add(Viewpoint22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.Description := 'Rear View';
Viewpoint23.Position := Vector3(0, 0, -10);
Viewpoint23.Orientation := Vector4(0, 1, 0, 3.14);
Group21.FdChildren.Add(Viewpoint23);
Viewpoint24 := TViewpointNode.Create;
Viewpoint24.Description := 'Top View';
Viewpoint24.Position := Vector3(0, 10, 0);
Viewpoint24.Orientation := Vector4(1, 0, 0, -1.57);
Group21.FdChildren.Add(Viewpoint24);
Viewpoint25 := TViewpointNode.Create;
Viewpoint25.Description := 'Bottom View';
Viewpoint25.Position := Vector3(0, -10, 0);
end;

procedure InitindexedfacesetPixeltexture_wholePart1;
begin
Viewpoint25.Orientation := Vector4(1, 0, 0, 1.57);
Group21.FdChildren.Add(Viewpoint25);
Viewpoint26 := TViewpointNode.Create;
Viewpoint26.Description := 'Right View';
Viewpoint26.Position := Vector3(10, 0, 0);
Viewpoint26.Orientation := Vector4(0, 1, 0, 1.57);
Group21.FdChildren.Add(Viewpoint26);
Viewpoint27 := TViewpointNode.Create;
Viewpoint27.Description := 'Left View';
Viewpoint27.Position := Vector3(-10, 0, 0);
Viewpoint27.Orientation := Vector4(0, 1, 0, -1.57);
Group21.FdChildren.Add(Viewpoint27);
NavigationInfo28 := TNavigationInfoNode.Create;
NavigationInfo28.SetType(['EXAMINE']);
Group21.FdChildren.Add(NavigationInfo28);
Shape29 := TShapeNode.Create;
Appearance30 := TAppearanceNode.Create;
Material31 := TMaterialNode.Create;
Appearance30.Material := Material31;
PixelTexture32 := TPixelTextureNode.Create;
PixelTexture32.FdImage.Value := MakeRGBAImage(2, 2, [4, -16776961, 16711935, -1, -65281]);
TextureProperties33 := TTexturePropertiesNode.Create;
TextureProperties33.FdMagnificationFilter.Value := 'NEAREST_PIXEL';
PixelTexture32.TextureProperties := TextureProperties33;
Appearance30.Texture := PixelTexture32;
Shape29.Appearance := Appearance30;
IndexedFaceSet34 := TIndexedFaceSetNode.Create;
IndexedFaceSet34.CreaseAngle := 0.5;
IndexedFaceSet34.ColorPerVertex := False;
IndexedFaceSet34.SetTexCoordIndex([0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1]);
IndexedFaceSet34.SetCoordIndex([0, 1, 3, 2, -1, 4, 5, 7, 6, -1, 6, 7, 1, 0, -1, 2, 3, 5, 4, -1, 6, 0, 2, 4, -1, 1, 7, 5, 3, -1]);
Color35 := TColorNode.Create;
Color35.SetColor([Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0)]);
IndexedFaceSet34.Color := Color35;
TextureCoordinate36 := TTextureCoordinateNode.Create;
TextureCoordinate36.SetPoint([Vector2(0, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]);
IndexedFaceSet34.TexCoord := TextureCoordinate36;
Coordinate37 := TCoordinateNode.Create;
Coordinate37.SetPoint([Vector3(-2, 1, 1), Vector3(-2, -1, 1), Vector3(2, 1, 1), Vector3(2, -1, 1), Vector3(2, 1, -1), Vector3(2, -1, -1), Vector3(-2, 1, -1), Vector3(-2, -1, -1)]);
IndexedFaceSet34.Coord := Coordinate37;
end;

procedure InitindexedfacesetPixeltexture_wholePart2;
begin
Shape29.Geometry := IndexedFaceSet34;
Group21.FdChildren.Add(Shape29);
X3D0.AddChildren([Group21]);
end;

function CreateindexedfacesetPixeltexture_whole: TX3DRootNode;
begin
  InitindexedfacesetPixeltexture_wholePart0;
  InitindexedfacesetPixeltexture_wholePart1;
  InitindexedfacesetPixeltexture_wholePart2;
  Result := X3D0;
end;

begin
end.
