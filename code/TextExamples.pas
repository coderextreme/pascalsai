unit TextExamples;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateTextExamples: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group10: TGroupNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  Text15: TTextNode;
  FontStyle16: TFontStyleNode;
  Transform17: TTransformNode;
  Shape18: TShapeNode;
  Text20: TTextNode;
  Transform22: TTransformNode;
  Shape23: TShapeNode;
  Text25: TTextNode;

procedure InitTextExamplesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'TextExamples.x3d';
X3D0.Meta['description'] := 'Show different escape-character text examples for embedded quotation marks.';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['created'] := '7 April 2001';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:10:06 GMT';
X3D0.Meta['warning'] := 'Note that X3D Canonicalization (C14N) will scrub alternate XML character representations, be careful to check original encoding into version control.';
X3D0.Meta['warning'] := 'Usually this source document needs to be inspected and edited using a plain-text editor in order to see the differences in these XML-equivalent text representations.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/development/TextExamples.x3d';
Group10 := TGroupNode.Create;
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(0, 2, 0);
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Appearance13.X3DName := 'LightBlueAppearance';
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(0.1, 0.7, 0.7);
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
Text15 := TTextNode.Create;
Text15.SetText(['Compare special character escaping']);
FontStyle16 := TFontStyleNode.Create;
FontStyle16.X3DName := 'testFontStyle';
FontStyle16.Size := 0.8;
FontStyle16.Justify := fjMiddle;
FontStyle16.JustifyMinor := fjMiddle;
Text15.FontStyle := FontStyle16;
Shape12.Geometry := Text15;
Transform11.FdChildren.Add(Shape12);
Group10.FdChildren.Add(Transform11);
Transform17 := TTransformNode.Create;
Transform17.Translation := Vector3(-3, 0, 0);
Shape18 := TShapeNode.Create;
Shape18.Appearance := Appearance13;
Text20 := TTextNode.Create;
Text20.SetText(['I don''t think so', 'he said "Hi"']);
Text20.FontStyle := FontStyle16;
end;

procedure InitTextExamplesPart1;
begin
Shape18.Geometry := Text20;
Transform17.FdChildren.Add(Shape18);
Group10.FdChildren.Add(Transform17);
Transform22 := TTransformNode.Create;
Transform22.Translation := Vector3(3, 0, 0);
Shape23 := TShapeNode.Create;
Shape23.Appearance := Appearance13;
Text25 := TTextNode.Create;
Text25.SetText(['I don''t think so', 'he said "Hi"']);
Text25.FontStyle := FontStyle16;
Shape23.Geometry := Text25;
Transform22.FdChildren.Add(Shape23);
Group10.FdChildren.Add(Transform22);
X3D0.AddChildren([Group10]);
end;

function CreateTextExamples: TX3DRootNode;
begin
  InitTextExamplesPart0;
  InitTextExamplesPart1;
  Result := X3D0;
end;

begin
end.
