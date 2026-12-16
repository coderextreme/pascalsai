unit ExtrusionHeart;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateExtrusionHeart: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  Viewpoint9: TViewpointNode;
  Transform10: TTransformNode;
  Shape11: TShapeNode;
  Appearance12: TAppearanceNode;
  Material13: TMaterialNode;
  Extrusion14: TExtrusionNode;

procedure InitExtrusionHeartPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ExtrusionHeart.x3d';
X3D0.Meta['description'] := 'Simple extrusion of a Valentine heart.';
X3D0.Meta['creator'] := 'Class participants in course Introduction to VRML/X3D.';
X3D0.Meta['created'] := '14 February 2001';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 16:46:33 GMT';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/course/ExtrusionHeart.x3d';
Group8 := TGroupNode.Create;
Viewpoint9 := TViewpointNode.Create;
Viewpoint9.Description := 'Extrusion Heart';
Viewpoint9.Position := Vector3(0, -4, 0);
Viewpoint9.Orientation := Vector4(1, 0, 0, 1.57);
Group8.FdChildren.Add(Viewpoint9);
Transform10 := TTransformNode.Create;
Transform10.Translation := Vector3(0, -0.5, 0);
Shape11 := TShapeNode.Create;
Appearance12 := TAppearanceNode.Create;
Material13 := TMaterialNode.Create;
Material13.DiffuseColor := Vector3(0.8, 0.3, 0.3);
Appearance12.Material := Material13;
Shape11.Appearance := Appearance12;
Extrusion14 := TExtrusionNode.Create;
Extrusion14.Solid := False;
Extrusion14.CreaseAngle := 3.14159;
Extrusion14.SetCrossSection([Vector2(0, 0.8), Vector2(0.2, 1), Vector2(0.7, 0.95), Vector2(1, 0.5), Vector2(0.8, 0), Vector2(0.5, -0.3), Vector2(0, -0.7), Vector2(-0.5, -0.3), Vector2(-0.8, 0), Vector2(-1, 0.5), Vector2(-0.7, 0.95), Vector2(-0.2, 1), Vector2(0, 0.8)]);
Extrusion14.SetScale([Vector2(0.01, 0.01), Vector2(0.8, 0.8), Vector2(1, 1), Vector2(0.8, 0.8), Vector2(0.01, 0.01)]);
Extrusion14.SetSpine([Vector3(0, 0, 0), Vector3(0, 0.1, 0), Vector3(0, 0.5, 0), Vector3(0, 0.9, 0), Vector3(0, 1, 0)]);
Shape11.Geometry := Extrusion14;
Transform10.FdChildren.Add(Shape11);
Group8.FdChildren.Add(Transform10);
X3D0.AddChildren([Group8]);
end;

function CreateExtrusionHeart: TX3DRootNode;
begin
  InitExtrusionHeartPart0;
  Result := X3D0;
end;

begin
end.
