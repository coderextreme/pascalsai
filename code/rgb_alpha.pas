unit rgb_alpha;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Creatergb_alpha: TX3DRootNode;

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
  Group18: TGroupNode;
  NavigationInfo19: TNavigationInfoNode;
  Group20: TGroupNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  PixelTexture25: TPixelTextureNode;
  Box26: TBoxNode;
  Transform27: TTransformNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  Material30: TMaterialNode;
  Sphere32: TSphereNode;
  Transform33: TTransformNode;
  Shape34: TShapeNode;
  Appearance35: TAppearanceNode;
  Material36: TMaterialNode;
  Cone38: TConeNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Appearance41: TAppearanceNode;
  Material42: TMaterialNode;
  Cylinder44: TCylinderNode;

procedure Initrgb_alphaPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'rgb_alpha.x3d';
X3D0.Meta['Image'] := 'rgb_alpha-front.jpg';
X3D0.Meta['Image'] := 'rgb_alpha-rear.jpg';
X3D0.Meta['Image'] := 'rgb_alpha-top.jpg';
X3D0.Meta['Image'] := 'rgb_alpha-bottom.jpg';
X3D0.Meta['reference'] := 'http://www.nist.gov/vrml.html';
X3D0.Meta['reference'] := 'http://www.itl.nist.gov/div897/ctg/vrml/vrml.html';
X3D0.Meta['creator'] := 'http://www.itl.nist.gov/div897/ctg/vrml/members.html';
X3D0.Meta['disclaimer'] := 'This file was provided by the National Institute of Standards and Technology, and is part of the X3D Conformance Test Suite, available at http://www.nist.gov/vrml.html The information contained within this file is provided for use in establishing conformance to the ISO VRML97 Specification. Conformance to this test does not imply recommendation or endorsement by the National Institute of Standards and Technology. This software can be redistributed and/or modified freely provided that any derivative works bear some notice that they are derived from it, and any modified versions bear some notice that they have been modified.';
X3D0.Meta['info'] := 'Correct definition and compliance of this conformance scene is maintained by the X3D Working Group, https://www.web3d.org/working-groups/x3d';
X3D0.Meta['translator'] := 'Michael Kass NIST, Don Brutzman NPS';
X3D0.Meta['translated'] := '21 January 2001';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:06:52 GMT';
X3D0.Meta['description'] := 'Test browser ability to map a RGB plus alpha opacity to geometry. A checkerboard of four colored squares: lower left (red), lower right (transparent), uppser left (transparent) and upper right (red) map onto the faces of all geometry. For the sphere, the texture should cover the entire surface, and wrap counterclockwise from the back of the sphere. For the cone, the texture should wrap counterclockwise (from above) starting at the back of the cone. A circle cutout of the texture is applied right side up to the base of the cone when the cone is tilted toward the -z axis. For the cylinder, the texture should wrap counterclockwise (from above) starting at the back of the cylinder. A circle cutout of the texture is applied right side up to the top and bottom caps of the cylinder. For the box, the texture should be applied right side up in its entirety to each face of the box.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/PixelTexture/rgb_alpha.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group18 := TGroupNode.Create;
NavigationInfo19 := TNavigationInfoNode.Create;
NavigationInfo19.SetType(['EXAMINE', 'WALK', 'FLY', 'ANY']);
Group18.FdChildren.Add(NavigationInfo19);
Group20 := TGroupNode.Create;
Transform21 := TTransformNode.Create;
Transform21.Translation := Vector3(6.14221, 0.0694613, -0.000999451);
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Appearance23.Material := Material24;
PixelTexture25 := TPixelTextureNode.Create;
PixelTexture25.X3DName := 'RgbOpacityCheckerboard';
PixelTexture25.FdImage.Value := MakeRGBAImage(2, 2, [4, -16776961, -65536, -65536, -16776961]);
Appearance23.Texture := PixelTexture25;
Shape22.Appearance := Appearance23;
Box26 := TBoxNode.Create;
Shape22.Geometry := Box26;
Transform21.FdChildren.Add(Shape22);
Group20.FdChildren.Add(Transform21);
end;

procedure Initrgb_alphaPart1;
begin
Transform27 := TTransformNode.Create;
Transform27.Translation := Vector3(-4.85443, 0.0694381, -0.00149918);
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
Material30 := TMaterialNode.Create;
Appearance29.Material := Material30;
Appearance29.Texture := PixelTexture25;
Shape28.Appearance := Appearance29;
Sphere32 := TSphereNode.Create;
Shape28.Geometry := Sphere32;
Transform27.FdChildren.Add(Shape28);
Group20.FdChildren.Add(Transform27);
Transform33 := TTransformNode.Create;
Transform33.Translation := Vector3(-1.47341, 0.036672, -0.00175095);
Shape34 := TShapeNode.Create;
Appearance35 := TAppearanceNode.Create;
Material36 := TMaterialNode.Create;
Appearance35.Material := Material36;
Appearance35.Texture := PixelTexture25;
Shape34.Appearance := Appearance35;
Cone38 := TConeNode.Create;
Shape34.Geometry := Cone38;
Transform33.FdChildren.Add(Shape34);
Group20.FdChildren.Add(Transform33);
Transform39 := TTransformNode.Create;
Transform39.Translation := Vector3(2.31094, 0.0694206, -0.00187683);
Shape40 := TShapeNode.Create;
Appearance41 := TAppearanceNode.Create;
Material42 := TMaterialNode.Create;
Appearance41.Material := Material42;
Appearance41.Texture := PixelTexture25;
Shape40.Appearance := Appearance41;
Cylinder44 := TCylinderNode.Create;
Shape40.Geometry := Cylinder44;
Transform39.FdChildren.Add(Shape40);
Group20.FdChildren.Add(Transform39);
Group18.FdChildren.Add(Group20);
X3D0.AddChildren([Group18]);
end;

function Creatergb_alpha: TX3DRootNode;
begin
  Initrgb_alphaPart0;
  Initrgb_alphaPart1;
  Result := X3D0;
end;

begin
end.
