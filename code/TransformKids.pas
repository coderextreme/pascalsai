unit TransformKids;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateTransformKids: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group9: TGroupNode;
  Transform10: TTransformNode;
  Shape11: TShapeNode;
  Appearance12: TAppearanceNode;
  Material13: TMaterialNode;
  Box14: TBoxNode;
  MetadataSet15: TMetadataSetNode;
  MetadataString16: TMetadataStringNode;
  Transform17: TTransformNode;
  Shape18: TShapeNode;
  Appearance19: TAppearanceNode;
  Material20: TMaterialNode;
  Box21: TBoxNode;

procedure InitTransformKidsPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Grouping'] := 1;
X3D0.Meta['title'] := 'SmokeTestProgramOutput.x3d';
X3D0.Meta['info'] := 'To Show Problems with X3dToJson.xslt';
X3D0.Meta['description'] := 'Example SmokeTestProgram creates an X3D model using the X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['created'] := '28 October 2026';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['refernce'] := 'https://www.web3d.org/specifications/java/examples/SmokeTestProgram.java';
Group9 := TGroupNode.Create;
Transform10 := TTransformNode.Create;
Transform10.Translation := Vector3(0, 1.5, 0);
Shape11 := TShapeNode.Create;
Appearance12 := TAppearanceNode.Create;
Material13 := TMaterialNode.Create;
Material13.X3DName := 'GreenMaterial';
Material13.DiffuseColor := Vector3(0, 1, 0);
Appearance12.Material := Material13;
Shape11.Appearance := Appearance12;
Box14 := TBoxNode.Create;
Shape11.Geometry := Box14;
Transform10.FdChildren.Add(Shape11);
Group9.FdChildren.Add(Transform10);
MetadataSet15 := TMetadataSetNode.Create;
MetadataString16 := TMetadataStringNode.Create;
MetadataString16.SetValue(['Metadata String']);
MetadataSet15.FdValue.Add(MetadataString16);
Group9.FdMetadata.Value := MetadataSet15;
Transform17 := TTransformNode.Create;
Transform17.Translation := Vector3(0, -1.5, 0);
Shape18 := TShapeNode.Create;
Appearance19 := TAppearanceNode.Create;
Material20 := TMaterialNode.Create;
Material20.X3DName := 'RedMaterial';
Material20.DiffuseColor := Vector3(1, 0, 0);
Appearance19.Material := Material20;
Shape18.Appearance := Appearance19;
Box21 := TBoxNode.Create;
end;

procedure InitTransformKidsPart1;
begin
Shape18.Geometry := Box21;
Transform17.FdChildren.Add(Shape18);
Group9.FdChildren.Add(Transform17);
X3D0.AddChildren([Group9]);
end;

function CreateTransformKids: TX3DRootNode;
begin
  InitTransformKidsPart0;
  InitTransformKidsPart1;
  Result := X3D0;
end;

begin
end.
