unit HelloWorld;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHelloWorld: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group23: TGroupNode;
  WorldInfo24: TWorldInfoNode;
  WorldInfo25: TWorldInfoNode;
  WorldInfo26: TWorldInfoNode;
  WorldInfo27: TWorldInfoNode;
  WorldInfo28: TWorldInfoNode;
  MetadataSet29: TMetadataSetNode;
  MetadataInteger30: TMetadataIntegerNode;
  MetadataInteger31: TMetadataIntegerNode;
  Group32: TGroupNode;
  Viewpoint33: TViewpointNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  ImageTexture38: TImageTextureNode;
  Sphere39: TSphereNode;
  Transform40: TTransformNode;
  Shape41: TShapeNode;
  Appearance42: TAppearanceNode;
  Text44: TTextNode;
  FontStyle45: TFontStyleNode;

procedure InitHelloWorldPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'HelloWorld.x3d';
X3D0.Meta['description'] := 'Simple X3D scene example: Hello World!';
X3D0.Meta['created'] := '30 October 2000';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 16:47:03 GMT';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['Image'] := 'HelloWorld.tall.png';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Hello_world';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Hello#.22Hello.2C_World.22_computer_program';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/"Hello,_World!"_program';
X3D0.Meta['reference'] := 'https://en.wikibooks.org/w/index.php?title=Computer_Programming/Hello_world';
X3D0.Meta['reference'] := 'https://www.HelloWorldExample.net';
X3D0.Meta['reference'] := 'https://www.web3D.org';
X3D0.Meta['reference'] := 'https://www.web3d.org/realtime-3d/news/internationalization-x3d';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/HelloWorld.x3d';
X3D0.Meta['reference'] := 'http://X3dGraphics.com/examples/X3dForAdvancedModeling/HelloWorldScenes';
X3D0.Meta['identifier'] := 'http://X3dGraphics.com/examples/X3dForWebAuthors/Chapter01TechnicalOverview/HelloWorld.x3d';
X3D0.Meta['license'] := 'https://www.web3d.org/x3d/content/examples/license.html';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['reference'] := 'HelloWorld.wrl';
X3D0.Meta['reference'] := 'HelloWorld.x3dv';
Group23 := TGroupNode.Create;
WorldInfo24 := TWorldInfoNode.Create;
WorldInfo24.Title := 'Hello World!';
Group23.FdChildren.Add(WorldInfo24);
WorldInfo25 := TWorldInfoNode.Create;
WorldInfo25.Title := 'Hello '' apostrophe 1';
Group23.FdChildren.Add(WorldInfo25);
WorldInfo26 := TWorldInfoNode.Create;
WorldInfo26.Title := 'Hello '' apostrophe 2';
Group23.FdChildren.Add(WorldInfo26);
WorldInfo27 := TWorldInfoNode.Create;
WorldInfo27.Title := 'Hello " quotation mark 3';
Group23.FdChildren.Add(WorldInfo27);
WorldInfo28 := TWorldInfoNode.Create;
WorldInfo28.Title := 'Hello " quotation mark 4';
end;

procedure InitHelloWorldPart1;
begin
Group23.FdChildren.Add(WorldInfo28);
MetadataSet29 := TMetadataSetNode.Create;
MetadataSet29.X3DName := 'items''';
MetadataInteger30 := TMetadataIntegerNode.Create;
MetadataInteger30.X3DName := 'one';
MetadataInteger30.SetValue([1]);
MetadataSet29.FdValue.Add(MetadataInteger30);
MetadataInteger31 := TMetadataIntegerNode.Create;
MetadataInteger31.X3DName := 'two';
MetadataInteger31.SetValue([2]);
MetadataSet29.FdValue.Add(MetadataInteger31);
Group23.FdMetadata.Value := MetadataSet29;
Group32 := TGroupNode.Create;
Viewpoint33 := TViewpointNode.Create;
Viewpoint33.X3DName := 'ViewUpClose';
Viewpoint33.Description := 'Hello world!';
Viewpoint33.Position := Vector3(0, -1, 7);
Viewpoint33.CenterOfRotation := Vector3(0, -1, 0);
Group32.FdChildren.Add(Viewpoint33);
Transform34 := TTransformNode.Create;
Transform34.X3DName := 'TestWhitespaceCommas';
Transform34.Rotation := Vector4(0, 1, 0, 3);
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.X3DName := 'MaterialLightBlue';
Material37.DiffuseColor := Vector3(0.1, 0.5, 1);
Appearance36.Material := Material37;
ImageTexture38 := TImageTextureNode.Create;
ImageTexture38.X3DName := 'ImageCloudlessEarth';
ImageTexture38.SetUrl(['earth-topo.png', 'earth-topo.jpg', 'earth-topo-small.gif', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.png', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.jpg', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo-small.gif']);
Appearance36.Texture := ImageTexture38;
Shape35.Appearance := Appearance36;
Sphere39 := TSphereNode.Create;
Shape35.Geometry := Sphere39;
Transform34.FdChildren.Add(Shape35);
Group32.FdChildren.Add(Transform34);
Transform40 := TTransformNode.Create;
Transform40.Translation := Vector3(0, -2, 0);
Shape41 := TShapeNode.Create;
end;

procedure InitHelloWorldPart2;
begin
Appearance42 := TAppearanceNode.Create;
Appearance42.Material := Material37;
Shape41.Appearance := Appearance42;
Text44 := TTextNode.Create;
Text44.X3DName := 'TextMessage';
Text44.SetText(['Hello', 'world!']);
FontStyle45 := TFontStyleNode.Create;
FontStyle45.Justify := fjMiddle;
FontStyle45.JustifyMinor := fjMiddle;
Text44.FontStyle := FontStyle45;
Shape41.Geometry := Text44;
Transform40.FdChildren.Add(Shape41);
Group32.FdChildren.Add(Transform40);
Group23.FdChildren.Add(Group32);
X3D0.AddChildren([Group23]);
end;

function CreateHelloWorld: TX3DRootNode;
begin
  InitHelloWorldPart0;
  InitHelloWorldPart1;
  InitHelloWorldPart2;
  Result := X3D0;
end;

begin
end.
