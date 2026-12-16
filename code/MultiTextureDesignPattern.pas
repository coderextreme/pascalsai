unit MultiTextureDesignPattern;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateMultiTextureDesignPattern: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group13: TGroupNode;
  WorldInfo14: TWorldInfoNode;
  Background15: TBackgroundNode;
  Viewpoint16: TViewpointNode;
  Shape17: TShapeNode;
  Appearance18: TAppearanceNode;
  Material19: TMaterialNode;
  Text20: TTextNode;
  FontStyle21: TFontStyleNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  MultiTexture25: TMultiTextureNode;
  ImageTexture26: TImageTextureNode;
  MovieTexture27: TMovieTextureNode;
  PixelTexture28: TPixelTextureNode;
  MultiTextureTransform29: TMultiTextureTransformNode;
  TextureTransform30: TTextureTransformNode;
  TextureTransform31: TTextureTransformNode;
  TextureTransform32: TTextureTransformNode;
  IndexedFaceSet33: TIndexedFaceSetNode;
  MultiTextureCoordinate34: TMultiTextureCoordinateNode;
  TextureCoordinate35: TTextureCoordinateNode;
  TextureCoordinate36: TTextureCoordinateNode;
  TextureCoordinate37: TTextureCoordinateNode;

procedure InitMultiTextureDesignPatternPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'MultiTextureDesignPattern.x3d';
X3D0.Meta['description'] := 'Design pattern for MultiTexture, MultiTextureCoordinate, MultiTextureTransform node correspondences';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['created'] := '5 March 2011';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:04:37 GMT';
X3D0.Meta['TODO'] := 'X3D schematron rules for quality assurance';
X3D0.Meta['Image'] := 'MultiTextureDesignPatternSceneGraph.png';
X3D0.Meta['subject'] := 'MultiTexture, MultiTextureCoordinate, MultiTextureTransform';
X3D0.Meta['reference'] := 'https://www.web3d.org/files/specifications/19775-1/V3.2/Part01/components/texturing.html#MultiTexture';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/TextureMapping/MultiTextureDesignPattern.x3d';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/X3dResources.html';
Group13 := TGroupNode.Create;
WorldInfo14 := TWorldInfoNode.Create;
WorldInfo14.Title := 'MultiTextureDesignPattern.x3d';
Group13.FdChildren.Add(WorldInfo14);
Background15 := TBackgroundNode.Create;
Background15.SetSkyColor([Vector3(0.72549, 1, 0.721569)]);
Group13.FdChildren.Add(Background15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.Description := 'MultiTexture design pattern';
Group13.FdChildren.Add(Viewpoint16);
Shape17 := TShapeNode.Create;
Appearance18 := TAppearanceNode.Create;
Material19 := TMaterialNode.Create;
Material19.DiffuseColor := Vector3(0.2, 0.4, 0.8);
Appearance18.Material := Material19;
Shape17.Appearance := Appearance18;
Text20 := TTextNode.Create;
Text20.SetText(['Source shows design pattern for', 'MultiTexture, MultiTextureCoordinate,', ' and MultiTextureTransform nodes']);
FontStyle21 := TFontStyleNode.Create;
FontStyle21.Size := 0.6;
FontStyle21.Justify := fjMiddle;
FontStyle21.JustifyMinor := fjMiddle;
Text20.FontStyle := FontStyle21;
Shape17.Geometry := Text20;
Group13.FdChildren.Add(Shape17);
end;

procedure InitMultiTextureDesignPatternPart1;
begin
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Appearance23.Material := Material24;
MultiTexture25 := TMultiTextureNode.Create;
MultiTexture25.Color := Vector3(0.9, 1, 0.2);
MultiTexture25.Alpha := 0.8;
MultiTexture25.SetMode(['MODULATE', 'REPLACE', 'BLENDDIFFUSEALPHA']);
MultiTexture25.SetSource(['DIFFUSE', 'SPECULAR', 'FACTOR']);
MultiTexture25.SetFunction(['COMPLEMENT', 'ALPHAREPLICATE']);
ImageTexture26 := TImageTextureNode.Create;
MultiTexture25.FdTexture.Add(ImageTexture26);
MovieTexture27 := TMovieTextureNode.Create;
MultiTexture25.FdTexture.Add(MovieTexture27);
PixelTexture28 := TPixelTextureNode.Create;
MultiTexture25.FdTexture.Add(PixelTexture28);
Appearance23.Texture := MultiTexture25;
MultiTextureTransform29 := TMultiTextureTransformNode.Create;
TextureTransform30 := TTextureTransformNode.Create;
MultiTextureTransform29.FdTextureTransform.Add(TextureTransform30);
TextureTransform31 := TTextureTransformNode.Create;
MultiTextureTransform29.FdTextureTransform.Add(TextureTransform31);
TextureTransform32 := TTextureTransformNode.Create;
MultiTextureTransform29.FdTextureTransform.Add(TextureTransform32);
Appearance23.TextureTransform := MultiTextureTransform29;
Shape22.Appearance := Appearance23;
IndexedFaceSet33 := TIndexedFaceSetNode.Create;
MultiTextureCoordinate34 := TMultiTextureCoordinateNode.Create;
TextureCoordinate35 := TTextureCoordinateNode.Create;
TextureCoordinate35.SetPoint([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]);
MultiTextureCoordinate34.FdTexCoord.Add(TextureCoordinate35);
TextureCoordinate36 := TTextureCoordinateNode.Create;
TextureCoordinate36.SetPoint([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]);
MultiTextureCoordinate34.FdTexCoord.Add(TextureCoordinate36);
TextureCoordinate37 := TTextureCoordinateNode.Create;
TextureCoordinate37.SetPoint([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]);
MultiTextureCoordinate34.FdTexCoord.Add(TextureCoordinate37);
IndexedFaceSet33.TexCoord := MultiTextureCoordinate34;
Shape22.Geometry := IndexedFaceSet33;
Group13.FdChildren.Add(Shape22);
end;

procedure InitMultiTextureDesignPatternPart2;
begin
X3D0.AddChildren([Group13]);
end;

function CreateMultiTextureDesignPattern: TX3DRootNode;
begin
  InitMultiTextureDesignPatternPart0;
  InitMultiTextureDesignPatternPart1;
  InitMultiTextureDesignPatternPart2;
  Result := X3D0;
end;

begin
end.
