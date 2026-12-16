unit HelloWorldCommented;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHelloWorldCommented: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group12: TGroupNode;
  WorldInfo13: TWorldInfoNode;
  Group14: TGroupNode;
  Viewpoint15: TViewpointNode;
  Transform16: TTransformNode;
  Shape17: TShapeNode;
  Appearance18: TAppearanceNode;
  Material19: TMaterialNode;
  ImageTexture20: TImageTextureNode;
  Sphere21: TSphereNode;
  Transform22: TTransformNode;
  Shape23: TShapeNode;
  Appearance24: TAppearanceNode;
  Text26: TTextNode;
  FontStyle27: TFontStyleNode;

procedure InitHelloWorldCommentedPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'HelloWorldCommented.x3d';
X3D0.Meta['description'] := 'Developmental scene with numerous comments added to simple X3D scene example for testing JSON encoding alternatives.';
X3D0.Meta['created'] := '19 December 2015';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:35 GMT';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['info'] := 'HelloWorldCommented.json is most current, HelloWorldCommentedOriginalEncoding.json and HelloWorldCommentedAlternativeEncoding.json were experimental.';
X3D0.Meta['reference'] := 'HelloWorldCommented.json';
X3D0.Meta['reference'] := 'HelloWorldCommentedOriginalEncoding.json';
X3D0.Meta['reference'] := 'HelloWorldCommentedAlternativeEncoding.json';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/HelloWorldScenes/HelloWorldCommented.x3d';
Group12 := TGroupNode.Create;
WorldInfo13 := TWorldInfoNode.Create;
WorldInfo13.Title := 'Hello world!';
Group12.FdChildren.Add(WorldInfo13);
Group14 := TGroupNode.Create;
Viewpoint15 := TViewpointNode.Create;
Viewpoint15.X3DName := 'ViewUpClose';
Viewpoint15.Description := 'Hello world!';
Viewpoint15.Position := Vector3(0, -1, 7);
Viewpoint15.CenterOfRotation := Vector3(0, -1, 0);
Group14.FdChildren.Add(Viewpoint15);
Transform16 := TTransformNode.Create;
Transform16.Rotation := Vector4(0, 1, 0, 3);
Shape17 := TShapeNode.Create;
Appearance18 := TAppearanceNode.Create;
Material19 := TMaterialNode.Create;
Material19.X3DName := 'MaterialOffWhite';
Material19.DiffuseColor := Vector3(0.980392, 0.976471, 0.964706);
Appearance18.Material := Material19;
ImageTexture20 := TImageTextureNode.Create;
ImageTexture20.X3DName := 'ImageCloudlessEarth';
ImageTexture20.SetUrl(['earth-topo.png', 'earth-topo.jpg', 'earth-topo-small.gif', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.png', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo.jpg', 'https://www.web3d.org/x3d/content/examples/Basic/earth-topo-small.gif']);
Appearance18.Texture := ImageTexture20;
Shape17.Appearance := Appearance18;
Sphere21 := TSphereNode.Create;
Shape17.Geometry := Sphere21;
end;

procedure InitHelloWorldCommentedPart1;
begin
Transform16.FdChildren.Add(Shape17);
Group14.FdChildren.Add(Transform16);
Transform22 := TTransformNode.Create;
Transform22.Translation := Vector3(0, -2, 0);
Shape23 := TShapeNode.Create;
Appearance24 := TAppearanceNode.Create;
Appearance24.Material := Material19;
Shape23.Appearance := Appearance24;
Text26 := TTextNode.Create;
Text26.X3DName := 'TextMessage';
Text26.SetText(['Hello', 'world!']);
FontStyle27 := TFontStyleNode.Create;
FontStyle27.Justify := fjMiddle;
FontStyle27.JustifyMinor := fjMiddle;
Text26.FontStyle := FontStyle27;
Shape23.Geometry := Text26;
Transform22.FdChildren.Add(Shape23);
Group14.FdChildren.Add(Transform22);
Group12.FdChildren.Add(Group14);
X3D0.AddChildren([Group12]);
end;

function CreateHelloWorldCommented: TX3DRootNode;
begin
  InitHelloWorldCommentedPart0;
  InitHelloWorldCommentedPart1;
  Result := X3D0;
end;

begin
end.
