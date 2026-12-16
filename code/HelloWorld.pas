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
  Background24: TBackgroundNode;
  WorldInfo25: TWorldInfoNode;
  Group26: TGroupNode;
  Viewpoint27: TViewpointNode;
  Transform28: TTransformNode;
  Shape29: TShapeNode;
  Appearance30: TAppearanceNode;
  Material31: TMaterialNode;
  ImageTexture32: TImageTextureNode;
  Sphere33: TSphereNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Text38: TTextNode;
  FontStyle39: TFontStyleNode;

procedure InitHelloWorldPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'HelloWorld.x3d';
X3D0.Meta['description'] := 'Simple X3D model example: Hello World!';
X3D0.Meta['created'] := '30 October 2000';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:35 GMT';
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
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['reference'] := 'HelloWorld.wrl';
X3D0.Meta['reference'] := 'HelloWorld.x3dv';
Group23 := TGroupNode.Create;
Background24 := TBackgroundNode.Create;
Background24.SetSkyColor([Vector3(1, 0, 1)]);
Group23.FdChildren.Add(Background24);
WorldInfo25 := TWorldInfoNode.Create;
WorldInfo25.Title := 'Hello World!';
WorldInfo25.SetInfo(['Example scene to illustrate a simple X3D model']);
Group23.FdChildren.Add(WorldInfo25);
Group26 := TGroupNode.Create;
Viewpoint27 := TViewpointNode.Create;
Viewpoint27.X3DName := 'ViewUpClose';
Viewpoint27.Description := 'Hello world!';
Viewpoint27.Position := Vector3(0, -1, 7);
Viewpoint27.CenterOfRotation := Vector3(0, -1, 0);
Group26.FdChildren.Add(Viewpoint27);
end;

procedure InitHelloWorldPart1;
begin
Transform28 := TTransformNode.Create;
Transform28.Rotation := Vector4(0, 1, 0, 3);
Shape29 := TShapeNode.Create;
Appearance30 := TAppearanceNode.Create;
Material31 := TMaterialNode.Create;
Material31.X3DName := 'MaterialOffWhite';
Material31.DiffuseColor := Vector3(0.980392, 0.976471, 0.964706);
Appearance30.Material := Material31;
ImageTexture32 := TImageTextureNode.Create;
ImageTexture32.X3DName := 'ImageCloudlessEarth';
ImageTexture32.SetUrl(['earth-topo.png', 'earth-topo.jpg', 'earth-topo-small.gif', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.png', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.jpg', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo-small.gif']);
Appearance30.Texture := ImageTexture32;
Shape29.Appearance := Appearance30;
Sphere33 := TSphereNode.Create;
Shape29.Geometry := Sphere33;
Transform28.FdChildren.Add(Shape29);
Group26.FdChildren.Add(Transform28);
Transform34 := TTransformNode.Create;
Transform34.Translation := Vector3(0, -2, 0);
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Appearance36.Material := Material31;
Shape35.Appearance := Appearance36;
Text38 := TTextNode.Create;
Text38.X3DName := 'TextMessage';
Text38.SetText(['Hello', 'world!']);
FontStyle39 := TFontStyleNode.Create;
FontStyle39.Justify := fjMiddle;
FontStyle39.JustifyMinor := fjMiddle;
Text38.FontStyle := FontStyle39;
Shape35.Geometry := Text38;
Transform34.FdChildren.Add(Shape35);
Group26.FdChildren.Add(Transform34);
Group23.FdChildren.Add(Group26);
X3D0.AddChildren([Group23]);
end;

function CreateHelloWorld: TX3DRootNode;
begin
  InitHelloWorldPart0;
  InitHelloWorldPart1;
  Result := X3D0;
end;

begin
end.
