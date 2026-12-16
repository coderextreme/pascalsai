unit StringArrayEncodingExamples;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateStringArrayEncodingExamples: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  Viewpoint16: TViewpointNode;
  Background17: TBackgroundNode;
  Shape18: TShapeNode;
  Appearance19: TAppearanceNode;
  Material20: TMaterialNode;
  Text21: TTextNode;
  FontStyle22: TFontStyleNode;

procedure InitStringArrayEncodingExamplesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'StringArrayEncodingExamples.x3d';
X3D0.Meta['description'] := 'Demonstrate simple X3D MFString (string array) encoding.';
X3D0.Meta['created'] := '27 May 2017';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:09:44 GMT';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['reference'] := 'X3dHeaderPrototypeSyntaxExamples.x3d';
X3D0.Meta['specificationSection'] := 'X3D encodings, ISO/IEC 19775-1, Part 1: Architecture and base components, 5 Field type reference, 5.3.14 SFString and MFString';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/documents/specifications/19775-1/V3.3/Part01/fieldsDef.html#SFStringAndMFString';
X3D0.Meta['specificationSection'] := 'X3D encodings, ISO/IEC 19776-1.3, Part 1: XML encoding, 5.3.14 SFString and MFString';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/documents/specifications/19776-1/V3.3/Part01/EncodingOfFields.html#SFString';
X3D0.Meta['specificationSection'] := 'X3D encodings, ISO/IEC 19776-2 v3.3, Part 2: Classic VRML encoding, 5.15 SFString and MFString';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/documents/specifications/19776-2/V3.3/Part02/EncodingOfFields.html#SFString';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/X3dSpecifications/StringArrayEncodingExamples.x3d';
Group15 := TGroupNode.Create;
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.X3DName := 'EntryView';
Viewpoint16.Description := 'Hello MFString syntax';
Group15.FdChildren.Add(Viewpoint16);
Background17 := TBackgroundNode.Create;
Background17.SetSkyColor([Vector3(0.6, 1, 0.8)]);
Group15.FdChildren.Add(Background17);
Shape18 := TShapeNode.Create;
Appearance19 := TAppearanceNode.Create;
Material20 := TMaterialNode.Create;
Material20.DiffuseColor := Vector3(0.6, 0.4, 0.2);
Appearance19.Material := Material20;
Shape18.Appearance := Appearance19;
Text21 := TTextNode.Create;
Text21.SetText(['One, Two, Three', 'He said, "Immel did it!"']);
FontStyle22 := TFontStyleNode.Create;
FontStyle22.Style := fsBold;
FontStyle22.Justify := fjMiddle;
FontStyle22.JustifyMinor := fjMiddle;
Text21.FontStyle := FontStyle22;
Shape18.Geometry := Text21;
Group15.FdChildren.Add(Shape18);
end;

procedure InitStringArrayEncodingExamplesPart1;
begin
X3D0.AddChildren([Group15]);
end;

function CreateStringArrayEncodingExamples: TX3DRootNode;
begin
  InitStringArrayEncodingExamplesPart0;
  InitStringArrayEncodingExamplesPart1;
  Result := X3D0;
end;

begin
end.
