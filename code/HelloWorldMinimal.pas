unit HelloWorldMinimal;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHelloWorldMinimal: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  WorldInfo16: TWorldInfoNode;
  Shape17: TShapeNode;
  Text18: TTextNode;

procedure InitHelloWorldMinimalPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'HelloWorldMinimal.x3d';
X3D0.Meta['description'] := 'Hello World minimal example scene.';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['created'] := '19 January 2020';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:35 GMT';
X3D0.Meta['reference'] := 'https://helloworldcollection.de';
X3D0.Meta['reference'] := 'https://en.wiktionary.org/wiki/Hello_World';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/%22Hello,%20World!%22_program';
X3D0.Meta['reference'] := 'https://en.wikibooks.org/w/index.php?title=Computer_Programming/Hello_world';
X3D0.Meta['reference'] := 'https://en.wikibooks.org/w/index.php?title=Computer_Programming/Hello_world#X3D_(Extensible_3D)';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/HelloWorldScenes';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/HelloWorldScenes/HelloWorldMinimalIndex.html';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/HelloWorldScenes/HelloWorldMinimal.x3d';
Group15 := TGroupNode.Create;
WorldInfo16 := TWorldInfoNode.Create;
WorldInfo16.Title := 'HelloWorldMinimal.x3d';
Group15.FdChildren.Add(WorldInfo16);
Shape17 := TShapeNode.Create;
Text18 := TTextNode.Create;
Text18.SetText(['hello, world']);
Shape17.Geometry := Text18;
Group15.FdChildren.Add(Shape17);
X3D0.AddChildren([Group15]);
end;

function CreateHelloWorldMinimal: TX3DRootNode;
begin
  InitHelloWorldMinimalPart0;
  Result := X3D0;
end;

begin
end.
