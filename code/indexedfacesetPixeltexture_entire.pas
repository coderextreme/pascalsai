unit indexedfacesetPixeltexture_entire;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateindexedfacesetPixeltexture_entire: TX3DRootNode;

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
  Group14: TGroupNode;
  Viewpoint15: TViewpointNode;
  Viewpoint16: TViewpointNode;
  Viewpoint17: TViewpointNode;
  Viewpoint18: TViewpointNode;
  Viewpoint19: TViewpointNode;
  Viewpoint20: TViewpointNode;
  NavigationInfo21: TNavigationInfoNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  PixelTexture25: TPixelTextureNode;
  TextureProperties26: TTexturePropertiesNode;
  IndexedFaceSet27: TIndexedFaceSetNode;
  Coordinate28: TCoordinateNode;

procedure InitindexedfacesetPixeltexture_entirePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'indexedfaceset_pixeltexture_entire.x3d';
X3D0.Meta['reference'] := 'http://www.nist.gov/vrml.html';
X3D0.Meta['reference'] := 'http://www.itl.nist.gov/div897/ctg/vrml/vrml.html';
X3D0.Meta['creator'] := 'http://www.itl.nist.gov/div897/ctg/vrml/members.html';
X3D0.Meta['disclaimer'] := 'This file was provided by the National Institute of Standards and Technology, and is part of the X3D Conformance Test Suite, available at http://www.nist.gov/vrml.html The information contained within this file is provided for use in establishing conformance to the ISO VRML97 Specification. Conformance to this test does not imply recommendation or endorsement by the National Institute of Standards and Technology. This software can be redistributed and/or modified freely provided that any derivative works bear some notice that they are derived from it, and any modified versions bear some notice that they have been modified.';
X3D0.Meta['info'] := 'Correct definition and compliance of this conformance scene is maintained by the X3D Working Group, https://www.web3d.org/working-groups/x3d';
X3D0.Meta['translator'] := 'Michael Kass NIST, Don Brutzman NPS';
X3D0.Meta['translated'] := '21 January 2001';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:55 GMT';
X3D0.Meta['description'] := 'Test browser ability to completely map one PixelTexture onto the surface of an IndexedFaceSet geometry. Four colored squares should map onto each face of the IndexedFaceSet. The PixelTexture consists of red quarter (lower left), green quarter (lower right), white quarter (upper left) and yellow quarter (upper right). PixelTexture should map once onto the surface of the IndexedFaceSet, with the S (horizontal) axis of the texture corresponding to the X axis of the geometry.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/ConformanceNist/GeometricProperties/TextureCoordinate/indexedfaceset_pixeltexture_entire.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group14 := TGroupNode.Create;
Viewpoint15 := TViewpointNode.Create;
Viewpoint15.Description := 'Front View';
Group14.FdChildren.Add(Viewpoint15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.Description := 'Rear View';
Viewpoint16.Position := Vector3(0, 0, -10);
Viewpoint16.Orientation := Vector4(0, 1, 0, 3.14);
Group14.FdChildren.Add(Viewpoint16);
Viewpoint17 := TViewpointNode.Create;
Viewpoint17.Description := 'Top View';
Viewpoint17.Position := Vector3(0, 10, 0);
Viewpoint17.Orientation := Vector4(1, 0, 0, -1.57);
Group14.FdChildren.Add(Viewpoint17);
Viewpoint18 := TViewpointNode.Create;
Viewpoint18.Description := 'Bottom View';
Viewpoint18.Position := Vector3(0, -10, 0);
Viewpoint18.Orientation := Vector4(1, 0, 0, 1.57);
Group14.FdChildren.Add(Viewpoint18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.Description := 'Right View';
Viewpoint19.Position := Vector3(10, 0, 0);
Viewpoint19.Orientation := Vector4(0, 1, 0, 1.57);
Group14.FdChildren.Add(Viewpoint19);
end;

procedure InitindexedfacesetPixeltexture_entirePart1;
begin
Viewpoint20 := TViewpointNode.Create;
Viewpoint20.Description := 'Left View';
Viewpoint20.Position := Vector3(-10, 0, 0);
Viewpoint20.Orientation := Vector4(0, 1, 0, -1.57);
Group14.FdChildren.Add(Viewpoint20);
NavigationInfo21 := TNavigationInfoNode.Create;
NavigationInfo21.SetType(['EXAMINE', 'WALK', 'FLY', 'ANY']);
Group14.FdChildren.Add(NavigationInfo21);
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Appearance23.Material := Material24;
PixelTexture25 := TPixelTextureNode.Create;
PixelTexture25.FdImage.Value := MakeRGBAImage(2, 2, [4, -16776961, 16711935, -1, -65281]);
PixelTexture25.RepeatS := False;
PixelTexture25.RepeatT := False;
TextureProperties26 := TTexturePropertiesNode.Create;
TextureProperties26.FdMagnificationFilter.Value := 'NEAREST_PIXEL';
PixelTexture25.TextureProperties := TextureProperties26;
Appearance23.Texture := PixelTexture25;
Shape22.Appearance := Appearance23;
IndexedFaceSet27 := TIndexedFaceSetNode.Create;
IndexedFaceSet27.SetCoordIndex([0, 1, 3, 2, -1, 4, 5, 7, 6, -1, 6, 7, 1, 0, -1, 2, 3, 5, 4, -1, 6, 0, 2, 4, -1, 1, 7, 5, 3, -1]);
Coordinate28 := TCoordinateNode.Create;
Coordinate28.SetPoint([Vector3(-2, 1.5, 1), Vector3(-2, -1.5, 1), Vector3(2, 1.5, 1), Vector3(2, -1.5, 1), Vector3(2, 1.5, -1), Vector3(2, -1.5, -1), Vector3(-2, 1.5, -1), Vector3(-2, -1.5, -1)]);
IndexedFaceSet27.Coord := Coordinate28;
Shape22.Geometry := IndexedFaceSet27;
Group14.FdChildren.Add(Shape22);
X3D0.AddChildren([Group14]);
end;

function CreateindexedfacesetPixeltexture_entire: TX3DRootNode;
begin
  InitindexedfacesetPixeltexture_entirePart0;
  InitindexedfacesetPixeltexture_entirePart1;
  Result := X3D0;
end;

begin
end.
