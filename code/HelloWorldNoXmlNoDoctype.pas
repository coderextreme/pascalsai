unit HelloWorldNoXmlNoDoctype;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHelloWorldNoXmlNoDoctype: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group9: TGroupNode;
  WorldInfo10: TWorldInfoNode;
  WorldInfo11: TWorldInfoNode;
  NavigationInfo12: TNavigationInfoNode;
  Group13: TGroupNode;
  Viewpoint14: TViewpointNode;
  Transform15: TTransformNode;
  Shape16: TShapeNode;
  Appearance17: TAppearanceNode;
  Material18: TMaterialNode;
  ImageTexture19: TImageTextureNode;
  Sphere20: TSphereNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Text25: TTextNode;
  FontStyle26: TFontStyleNode;

procedure InitHelloWorldNoXmlNoDoctypePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'HelloWorldNoXmlNoDoctype.x3d';
X3D0.Meta['description'] := 'Test X3D loading with no XML declaration or DOCTYPE present.';
X3D0.Meta['created'] := '27 November 2025';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 16:47:03 GMT';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/HelloWorldScenes/HelloWorldX3D4';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/stylesheets/java/examples/HelloWorldNoXmlNoDoctype.x3d';
Group9 := TGroupNode.Create;
WorldInfo10 := TWorldInfoNode.Create;
WorldInfo10.X3DName := 'WorldInfoPrimary';
WorldInfo10.Title := 'Hello World X3D4!';
WorldInfo10.SetInfo(['Example scene to illustrate a simple X3D4 model']);
Group9.FdChildren.Add(WorldInfo10);
WorldInfo11 := TWorldInfoNode.Create;
WorldInfo11.X3DName := 'WorldInfoSecondary';
WorldInfo11.Title := 'test HTML CSS fields';
Group9.FdChildren.Add(WorldInfo11);
NavigationInfo12 := TNavigationInfoNode.Create;
Group9.FdChildren.Add(NavigationInfo12);
Group13 := TGroupNode.Create;
Viewpoint14 := TViewpointNode.Create;
Viewpoint14.X3DName := 'ViewUpClose';
Viewpoint14.Description := 'Hello world!';
Viewpoint14.Position := Vector3(0, -1, 7);
Viewpoint14.CenterOfRotation := Vector3(0, -1, 0);
Group13.FdChildren.Add(Viewpoint14);
Transform15 := TTransformNode.Create;
Transform15.Rotation := Vector4(0, 1, 0, 3);
Shape16 := TShapeNode.Create;
Appearance17 := TAppearanceNode.Create;
Material18 := TMaterialNode.Create;
Material18.X3DName := 'MaterialOffWhite';
Material18.DiffuseColor := Vector3(0.980392, 0.976471, 0.964706);
Appearance17.Material := Material18;
ImageTexture19 := TImageTextureNode.Create;
ImageTexture19.X3DName := 'ImageCloudlessEarth';
end;

procedure InitHelloWorldNoXmlNoDoctypePart1;
begin
ImageTexture19.SetUrl(['earth-topo.png', 'earth-topo.jpg', 'earth-topo-small.gif', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.png', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.jpg', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo-small.gif']);
Appearance17.Texture := ImageTexture19;
Shape16.Appearance := Appearance17;
Sphere20 := TSphereNode.Create;
Shape16.Geometry := Sphere20;
Transform15.FdChildren.Add(Shape16);
Group13.FdChildren.Add(Transform15);
Transform21 := TTransformNode.Create;
Transform21.Translation := Vector3(0, -2, 0);
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Appearance23.Material := Material18;
Shape22.Appearance := Appearance23;
Text25 := TTextNode.Create;
Text25.X3DName := 'TextMessage';
Text25.SetText(['Hello', 'X3D 4!']);
FontStyle26 := TFontStyleNode.Create;
FontStyle26.Justify := fjMiddle;
FontStyle26.JustifyMinor := fjMiddle;
Text25.FontStyle := FontStyle26;
Shape22.Geometry := Text25;
Transform21.FdChildren.Add(Shape22);
Group13.FdChildren.Add(Transform21);
Group9.FdChildren.Add(Group13);
X3D0.AddChildren([Group9]);
end;

function CreateHelloWorldNoXmlNoDoctype: TX3DRootNode;
begin
  InitHelloWorldNoXmlNoDoctypePart0;
  InitHelloWorldNoXmlNoDoctypePart1;
  Result := X3D0;
end;

begin
end.
