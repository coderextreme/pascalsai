unit HelloWorld;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHelloWorld: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group25: TGroupNode;
  WorldInfo26: TWorldInfoNode;
  WorldInfo27: TWorldInfoNode;
  WorldInfo28: TWorldInfoNode;
  WorldInfo29: TWorldInfoNode;
  WorldInfo30: TWorldInfoNode;
  MetadataSet31: TMetadataSetNode;
  MetadataInteger32: TMetadataIntegerNode;
  MetadataInteger33: TMetadataIntegerNode;
  Group34: TGroupNode;
  Viewpoint35: TViewpointNode;
  Transform36: TTransformNode;
  Shape37: TShapeNode;
  Sphere38: TSphereNode;
  Appearance39: TAppearanceNode;
  Material40: TMaterialNode;
  ImageTexture41: TImageTextureNode;
  Transform42: TTransformNode;
  Shape43: TShapeNode;
  Text44: TTextNode;
  FontStyle45: TFontStyleNode;
  Appearance46: TAppearanceNode;

procedure InitHelloWorldPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
{ Alternate encodings: VRML97, X3D ClassicVRML Encoding, X3D Compressed Binary Encoding (CBE), X3DOM, JSON }
X3D0.Meta['title'] := 'HelloWorld.x3d';
X3D0.Meta['description'] := 'Simple X3D scene example: Hello World!';
X3D0.Meta['created'] := '30 October 2000';
X3D0.Meta['modified'] := '31 October 2019';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['Image'] := 'HelloWorld.tall.png';
X3D0.Meta['reference'] := 'http://en.wikipedia.org/wiki/Hello_world';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Hello#.22Hello.2C_World.22_computer_program';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/"Hello,_World!"_program';
X3D0.Meta['reference'] := 'http://en.wikibooks.org/w/index.php?title=Computer_Programming/Hello_world';
X3D0.Meta['reference'] := 'http://www.HelloWorldExample.net';
X3D0.Meta['reference'] := 'http://www.web3D.org';
X3D0.Meta['reference'] := 'http://www.web3d.org/realtime-3d/news/internationalization-x3d';
X3D0.Meta['reference'] := 'http://www.web3d.org/x3d/content/examples/HelloWorld.x3d';
X3D0.Meta['reference'] := 'http://X3dGraphics.com/examples/X3dForAdvancedModeling/HelloWorldScenes';
X3D0.Meta['identifier'] := 'http://X3dGraphics.com/examples/X3dForWebAuthors/Chapter01TechnicalOverview/HelloWorld.x3d';
X3D0.Meta['license'] := 'http://www.web3d.org/x3d/content/examples/license.html';
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['reference'] := 'HelloWorld.wrl';
X3D0.Meta['reference'] := 'HelloWorld.x3dv';
X3D0.Meta['reference'] := 'HelloWorld.x3db';
X3D0.Meta['reference'] := 'HelloWorld.xhtml';
X3D0.Meta['reference'] := 'HelloWorld.json';
Group25 := TGroupNode.Create;
{ Example scene to illustrate X3D nodes and fields (XML elements and attributes) }
WorldInfo26 := TWorldInfoNode.Create;
WorldInfo26.Title := 'Hello World!';
Group25.FdChildren.Add(WorldInfo26);
WorldInfo27 := TWorldInfoNode.Create;
WorldInfo27.Title := 'Hello '' apostrophe 1';
Group25.FdChildren.Add(WorldInfo27);
WorldInfo28 := TWorldInfoNode.Create;
WorldInfo28.Title := 'Hello '' apostrophe 2';
Group25.FdChildren.Add(WorldInfo28);
WorldInfo29 := TWorldInfoNode.Create;
end;

procedure InitHelloWorldPart1;
begin
WorldInfo29.Title := 'Hello " quotation mark 3';
Group25.FdChildren.Add(WorldInfo29);
WorldInfo30 := TWorldInfoNode.Create;
WorldInfo30.Title := 'Hello " quotation mark 4';
Group25.FdChildren.Add(WorldInfo30);
MetadataSet31 := TMetadataSetNode.Create;
MetadataSet31.X3DName := 'items''';
MetadataInteger32 := TMetadataIntegerNode.Create;
MetadataInteger32.X3DName := 'one';
MetadataInteger32.SetValue([1]);
MetadataSet31.FdValue.Add(MetadataInteger32);
MetadataInteger33 := TMetadataIntegerNode.Create;
MetadataInteger33.X3DName := 'two';
MetadataInteger33.SetValue([2]);
MetadataSet31.FdValue.Add(MetadataInteger33);
Group25.FdMetadata.Value := MetadataSet31;
Group34 := TGroupNode.Create;
Viewpoint35 := TViewpointNode.Create;
Viewpoint35.X3DName := 'ViewUpClose';
Viewpoint35.CenterOfRotation := Vector3(0, -1, 0);
Viewpoint35.Description := 'Hello world!';
Viewpoint35.Position := Vector3(0, -1, 7);
Group34.FdChildren.Add(Viewpoint35);
{ insert commas to test removal when converted to ttl }
Transform36 := TTransformNode.Create;
Transform36.X3DName := 'TestWhitespaceCommas';
Transform36.Rotation := Vector4(0, 1, 0, 3);
Shape37 := TShapeNode.Create;
Sphere38 := TSphereNode.Create;
Shape37.Geometry := Sphere38;
Appearance39 := TAppearanceNode.Create;
Material40 := TMaterialNode.Create;
Material40.X3DName := 'MaterialLightBlue';
Material40.DiffuseColor := Vector3(0.1, 0.5, 1);
Appearance39.Material := Material40;
ImageTexture41 := TImageTextureNode.Create;
ImageTexture41.X3DName := 'ImageCloudlessEarth';
ImageTexture41.SetUrl(['earth-topo.png', 'earth-topo.jpg', 'earth-topo-small.gif', 'http://www.web3d.org/x3d/content/examples/Basic/earth-topo.png', 'http://www.web3d.org/x3d/content/examples/Basic/earth-topo.jpg', 'http://www.web3d.org/x3d/content/examples/Basic/earth-topo-small.gif']);
Appearance39.Texture := ImageTexture41;
Shape37.Appearance := Appearance39;
end;

procedure InitHelloWorldPart2;
begin
Transform36.FdChildren.Add(Shape37);
Group34.FdChildren.Add(Transform36);
Transform42 := TTransformNode.Create;
Transform42.Translation := Vector3(0, -2, 0);
Shape43 := TShapeNode.Create;
Text44 := TTextNode.Create;
Text44.X3DName := 'TextMessage';
Text44.SetText(['Hello', 'world!']);
FontStyle45 := TFontStyleNode.Create;
FontStyle45.Justify := fjMiddle;
FontStyle45.JustifyMinor := fjMiddle;
Text44.FontStyle := FontStyle45;
Shape43.Geometry := Text44;
Appearance46 := TAppearanceNode.Create;
Appearance46.Material := Material40;
Shape43.Appearance := Appearance46;
Transform42.FdChildren.Add(Shape43);
Group34.FdChildren.Add(Transform42);
Group25.FdChildren.Add(Group34);
X3D0.AddChildren([Group25]);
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
