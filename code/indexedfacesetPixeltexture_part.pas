unit indexedfacesetPixeltexture_part;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateindexedfacesetPixeltexture_part: TX3DRootNode;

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
  Group20: TGroupNode;
  Viewpoint21: TViewpointNode;
  Viewpoint22: TViewpointNode;
  Viewpoint23: TViewpointNode;
  Viewpoint24: TViewpointNode;
  Viewpoint25: TViewpointNode;
  Viewpoint26: TViewpointNode;
  NavigationInfo27: TNavigationInfoNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  Material30: TMaterialNode;
  PixelTexture31: TPixelTextureNode;
  TextureProperties32: TTexturePropertiesNode;
  IndexedFaceSet33: TIndexedFaceSetNode;
  Color34: TColorNode;
  TextureCoordinate35: TTextureCoordinateNode;
  Coordinate36: TCoordinateNode;

procedure InitindexedfacesetPixeltexture_partPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'indexedfaceset_pixeltexture_part.x3d';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_part-front.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_part-rear.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_part-top.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_part-bottom.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_part-left.jpg';
X3D0.Meta['Image'] := 'indexedfaceset_pixeltexture_part-right.jpg';
X3D0.Meta['reference'] := 'http://www.nist.gov/vrml.html';
X3D0.Meta['reference'] := 'http://www.itl.nist.gov/div897/ctg/vrml/vrml.html';
X3D0.Meta['creator'] := 'http://www.itl.nist.gov/div897/ctg/vrml/members.html';
X3D0.Meta['disclaimer'] := 'This file was provided by the National Institute of Standards and Technology, and is part of the X3D Conformance Test Suite, available at http://www.nist.gov/vrml.html The information contained within this file is provided for use in establishing conformance to the ISO VRML97 Specification. Conformance to this test does not imply recommendation or endorsement by the National Institute of Standards and Technology. This software can be redistributed and/or modified freely provided that any derivative works bear some notice that they are derived from it, and any modified versions bear some notice that they have been modified.';
X3D0.Meta['info'] := 'Correct definition and compliance of this conformance scene is maintained by the X3D Working Group, https://www.web3d.org/working-groups/x3d';
X3D0.Meta['translator'] := 'Michael Kass NIST, Don Brutzman NPS';
X3D0.Meta['translated'] := '21 January 2001';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 16:47:17 GMT';
X3D0.Meta['description'] := 'Test of browser ability to map a partial portion of an PixelTexture onto an IndexedFaceSet geometry. Only the yellow portion of four equal sized red, green, yellow and white squares in the pixel texture map all the faces of the cube.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/ConformanceNist/GeometricProperties/TextureCoordinate/indexedfaceset_pixeltexture_part.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group20 := TGroupNode.Create;
Viewpoint21 := TViewpointNode.Create;
Viewpoint21.Description := 'Front View';
Group20.FdChildren.Add(Viewpoint21);
Viewpoint22 := TViewpointNode.Create;
Viewpoint22.Description := 'Rear View';
Viewpoint22.Position := Vector3(0, 0, -10);
Viewpoint22.Orientation := Vector4(0, 1, 0, 3.14);
Group20.FdChildren.Add(Viewpoint22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.Description := 'Top View';
Viewpoint23.Position := Vector3(0, 10, 0);
Viewpoint23.Orientation := Vector4(1, 0, 0, -1.57);
Group20.FdChildren.Add(Viewpoint23);
Viewpoint24 := TViewpointNode.Create;
Viewpoint24.Description := 'Bottom View';
Viewpoint24.Position := Vector3(0, -10, 0);
Viewpoint24.Orientation := Vector4(1, 0, 0, 1.57);
end;

procedure InitindexedfacesetPixeltexture_partPart1;
begin
Group20.FdChildren.Add(Viewpoint24);
Viewpoint25 := TViewpointNode.Create;
Viewpoint25.Description := 'Right View';
Viewpoint25.Position := Vector3(10, 0, 0);
Viewpoint25.Orientation := Vector4(0, 1, 0, 1.57);
Group20.FdChildren.Add(Viewpoint25);
Viewpoint26 := TViewpointNode.Create;
Viewpoint26.Description := 'Left View';
Viewpoint26.Position := Vector3(-10, 0, 0);
Viewpoint26.Orientation := Vector4(0, 1, 0, -1.57);
Group20.FdChildren.Add(Viewpoint26);
NavigationInfo27 := TNavigationInfoNode.Create;
NavigationInfo27.SetType(['EXAMINE', 'WALK', 'FLY', 'ANY']);
Group20.FdChildren.Add(NavigationInfo27);
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
Material30 := TMaterialNode.Create;
Appearance29.Material := Material30;
PixelTexture31 := TPixelTextureNode.Create;
PixelTexture31.FdImage.Value := MakeRGBAImage(2, 2, [4, -16776961, 16711935, -1, -65281]);
TextureProperties32 := TTexturePropertiesNode.Create;
TextureProperties32.FdMagnificationFilter.Value := 'NEAREST_PIXEL';
PixelTexture31.TextureProperties := TextureProperties32;
Appearance29.Texture := PixelTexture31;
Shape28.Appearance := Appearance29;
IndexedFaceSet33 := TIndexedFaceSetNode.Create;
IndexedFaceSet33.CreaseAngle := 0.5;
IndexedFaceSet33.ColorPerVertex := False;
IndexedFaceSet33.SetTexCoordIndex([0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1, 0, 1, 3, 2, -1]);
IndexedFaceSet33.SetCoordIndex([0, 1, 3, 2, -1, 4, 5, 7, 6, -1, 6, 7, 1, 0, -1, 2, 3, 5, 4, -1, 6, 0, 2, 4, -1, 1, 7, 5, 3, -1]);
Color34 := TColorNode.Create;
Color34.SetColor([Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 0)]);
IndexedFaceSet33.Color := Color34;
TextureCoordinate35 := TTextureCoordinateNode.Create;
TextureCoordinate35.SetPoint([Vector2(0.5, 1), Vector2(0.5, 0.5), Vector2(1, 1), Vector2(1, 0.5)]);
IndexedFaceSet33.TexCoord := TextureCoordinate35;
Coordinate36 := TCoordinateNode.Create;
Coordinate36.SetPoint([Vector3(-2, 1, 1), Vector3(-2, -1, 1), Vector3(2, 1, 1), Vector3(2, -1, 1), Vector3(2, 1, -1), Vector3(2, -1, -1), Vector3(-2, 1, -1), Vector3(-2, -1, -1)]);
IndexedFaceSet33.Coord := Coordinate36;
Shape28.Geometry := IndexedFaceSet33;
end;

procedure InitindexedfacesetPixeltexture_partPart2;
begin
Group20.FdChildren.Add(Shape28);
X3D0.AddChildren([Group20]);
end;

function CreateindexedfacesetPixeltexture_part: TX3DRootNode;
begin
  InitindexedfacesetPixeltexture_partPart0;
  InitindexedfacesetPixeltexture_partPart1;
  InitindexedfacesetPixeltexture_partPart2;
  Result := X3D0;
end;

begin
end.
