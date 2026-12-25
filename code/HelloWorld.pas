unit HelloWorld;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHelloWorld: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group25: TGroupNode;
  Background26: TBackgroundNode;
  WorldInfo27: TWorldInfoNode;
  Group28: TGroupNode;
  Viewpoint29: TViewpointNode;
  Transform30: TTransformNode;
  Shape31: TShapeNode;
  Sphere32: TSphereNode;
  Appearance33: TAppearanceNode;
  Material34: TMaterialNode;
  ImageTexture35: TImageTextureNode;
  Transform36: TTransformNode;
  Shape37: TShapeNode;
  Text38: TTextNode;
  FontStyle39: TFontStyleNode;
  Appearance40: TAppearanceNode;

procedure InitHelloWorldPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
{ Alternate encodings: VRML97, X3D ClassicVRML Encoding, X3D Compressed Binary Encoding (CBE), X3DOM, JSON }
X3D0.Meta['title'] := 'HelloWorld.x3d';
X3D0.Meta['description'] := 'Simple X3D model example: Hello World!';
X3D0.Meta['created'] := '30 October 2000';
X3D0.Meta['modified'] := '9 July 2023';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['Image'] := 'HelloWorld.tall.png';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Hello_world';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Hello#.22Hello.2C_World.22_computer_program';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/"Hello,_World!"_program';
X3D0.Meta['reference'] := 'https://en.wikibooks.org/w/index.php?title=Computer_Programming/Hello_world';
X3D0.Meta['reference'] := 'https://www.HelloWorldExample.net';
X3D0.Meta['reference'] := 'https://www.web3d.org';
X3D0.Meta['reference'] := 'https://www.web3d.org/realtime-3d/news/internationalization-x3d';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/HelloWorld.x3d';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/HelloWorldScenes/HelloWorld.x3d';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter01TechnicalOverview/HelloWorld.x3d';
X3D0.Meta['license'] := 'https://www.web3d.org/x3d/content/examples/license.html';
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['reference'] := 'HelloWorld.wrl';
X3D0.Meta['reference'] := 'HelloWorld.x3dv';
X3D0.Meta['reference'] := 'HelloWorld.x3db';
X3D0.Meta['reference'] := 'HelloWorld.xhtml';
X3D0.Meta['reference'] := 'HelloWorld.json';
Group25 := TGroupNode.Create;
Background26 := TBackgroundNode.Create;
Background26.SetSkyColor([Vector3(1, 0, 1)]);
Group25.FdChildren.Add(Background26);
{ Example scene to illustrate X3D nodes and fields (XML elements and attributes) }
WorldInfo27 := TWorldInfoNode.Create;
WorldInfo27.SetInfo(['Example scene to illustrate a simple X3D model']);
WorldInfo27.Title := 'Hello World!';
Group25.FdChildren.Add(WorldInfo27);
Group28 := TGroupNode.Create;
Viewpoint29 := TViewpointNode.Create;
Viewpoint29.X3DName := 'ViewUpClose';
end;

procedure InitHelloWorldPart1;
begin
Viewpoint29.CenterOfRotation := Vector3(0, -1, 0);
Viewpoint29.Description := 'Hello world!';
Viewpoint29.Position := Vector3(0, -1, 7);
Group28.FdChildren.Add(Viewpoint29);
Transform30 := TTransformNode.Create;
Transform30.Rotation := Vector4(0, 1, 0, 3);
Shape31 := TShapeNode.Create;
Sphere32 := TSphereNode.Create;
Shape31.Geometry := Sphere32;
Appearance33 := TAppearanceNode.Create;
{ https://htmlcolorcodes.com/colors/off-white }
Material34 := TMaterialNode.Create;
Material34.X3DName := 'MaterialOffWhite';
Material34.DiffuseColor := Vector3(0.980392, 0.976471, 0.964706);
Appearance33.Material := Material34;
ImageTexture35 := TImageTextureNode.Create;
ImageTexture35.X3DName := 'ImageCloudlessEarth';
ImageTexture35.SetUrl(['earth-topo.png', 'earth-topo.jpg', 'earth-topo-small.gif', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.png', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.jpg', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo-small.gif']);
Appearance33.Texture := ImageTexture35;
Shape31.Appearance := Appearance33;
Transform30.FdChildren.Add(Shape31);
Group28.FdChildren.Add(Transform30);
Transform36 := TTransformNode.Create;
Transform36.Translation := Vector3(0, -2, 0);
Shape37 := TShapeNode.Create;
Text38 := TTextNode.Create;
Text38.X3DName := 'TextMessage';
Text38.SetText(['Hello', 'world!']);
FontStyle39 := TFontStyleNode.Create;
FontStyle39.Justify := fjMiddle;
FontStyle39.JustifyMinor := fjMiddle;
Text38.FontStyle := FontStyle39;
Shape37.Geometry := Text38;
Appearance40 := TAppearanceNode.Create;
Appearance40.Material := Material34;
Shape37.Appearance := Appearance40;
Transform36.FdChildren.Add(Shape37);
Group28.FdChildren.Add(Transform36);
Group25.FdChildren.Add(Group28);
X3D0.AddChildren([Group25]);
end;

function CreateHelloWorld: TX3DRootNode;
begin
  InitHelloWorldPart0;
  InitHelloWorldPart1;
  Result := X3D0;
end;

begin
end.
