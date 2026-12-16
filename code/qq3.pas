unit qq3;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createqq3: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors;

function CreateEmptyPrototype(const AName: String): TX3DPrototype;
var
  Stream: TStringStream;
  TempRoot: TX3DRootNode;
  CopyState: TX3DNodeDeepCopyState;
begin
  Stream := TStringStream.Create('#X3D V4.0 utf8' + LineEnding + 'PROFILE Full' + LineEnding + 'PROTO ' + AName + ' [] {}');
  try
    TempRoot := LoadNode(Stream, '', 'model/x3d+vrml');
    try
      CopyState := TX3DNodeDeepCopyState.Create;
      try
        Result := TempRoot.Prototypes[0].DeepCopy(CopyState) as TX3DPrototype;
      finally
        FreeAndNil(CopyState);
      end;
    finally
      FreeAndNil(TempRoot);
    end;
  finally
    FreeAndNil(Stream);
  end;
end;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  ProtoDeclare9: TX3DPrototype;
  Group12: TGroupNode;
  Transform13: TTransformNode;
  Shape14: TShapeNode;
  Appearance15: TAppearanceNode;
  Material16: TMaterialNode;
  Extrusion17: TExtrusionNode;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  Extrusion22: TExtrusionNode;
  Transform23: TTransformNode;
  Transform25: TTransformNode;
  Viewpoint27: TViewpointNode;
  Transform28: TTransformNode;
  ProtoInstance29: TX3DPrototypeNode;
  ProtoInstance29Inst: TX3DNode;
  Transform30: TTransformNode;
  ProtoInstance31: TX3DPrototypeNode;
  ProtoInstance31Inst: TX3DNode;
  Transform32: TTransformNode;
  ProtoInstance33: TX3DPrototypeNode;
  ProtoInstance33Inst: TX3DNode;

procedure Initqq3Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'qq3.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['translator'] := 'John Carlson';
X3D0.Meta['created'] := '11 Jan 2015';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:06:45 GMT';
X3D0.Meta['description'] := '12 extrusions';
Group8 := TGroupNode.Create;
ProtoDeclare9 := CreateEmptyPrototype('Process');
ProtoDeclare9.X3DName := 'Process';
Group12 := TGroupNode.Create;
Transform13 := TTransformNode.Create;
Transform13.Scale := Vector3(0.5, 0.5, 0.5);
Shape14 := TShapeNode.Create;
Shape14.X3DName := 'ShapeLeftDown';
Appearance15 := TAppearanceNode.Create;
Material16 := TMaterialNode.Create;
Material16.DiffuseColor := Vector3(0.7, 1, 0);
Appearance15.Material := Material16;
Shape14.Appearance := Appearance15;
Extrusion17 := TExtrusionNode.Create;
Extrusion17.CreaseAngle := 0.785;
Extrusion17.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion17.SetSpine([Vector3(-2.5, 0, 0), Vector3(-2, 0, 0), Vector3(-1.5, 0, 0)]);
Shape14.Geometry := Extrusion17;
Transform13.FdChildren.Add(Shape14);
Group12.FdChildren.Add(Transform13);
Transform18 := TTransformNode.Create;
Transform18.Scale := Vector3(0.5, 0.5, 0.5);
Shape19 := TShapeNode.Create;
Shape19.X3DName := 'ShapeUpRight';
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0, 0.7, 1);
Appearance20.Material := Material21;
Shape19.Appearance := Appearance20;
Extrusion22 := TExtrusionNode.Create;
end;

procedure Initqq3Part1;
begin
Extrusion22.CreaseAngle := 0.785;
Extrusion22.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion22.SetSpine([Vector3(1.5, 0, 0), Vector3(2, 0, 0), Vector3(2.5, 0, 0)]);
Shape19.Geometry := Extrusion22;
Transform18.FdChildren.Add(Shape19);
Group12.FdChildren.Add(Transform18);
Transform23 := TTransformNode.Create;
Transform23.Scale := Vector3(0.5, 0.5, 0.5);
Transform23.FdChildren.Add(Shape19);
Group12.FdChildren.Add(Transform23);
Transform25 := TTransformNode.Create;
Transform25.Scale := Vector3(0.5, 0.5, 0.5);
Transform25.FdChildren.Add(Shape14);
Group12.FdChildren.Add(Transform25);
ProtoDeclare9.Node.FdChildren.Add(Group12);
X3D0.AddPrototype(ProtoDeclare9);
Viewpoint27 := TViewpointNode.Create;
Viewpoint27.Description := 'Process pipes';
Viewpoint27.Position := Vector3(0, 5, 12);
Viewpoint27.Orientation := Vector4(1, 0, 0, -0.4);
Group8.FdChildren.Add(Viewpoint27);
Transform28 := TTransformNode.Create;
Transform28.Translation := Vector3(0, -2.5, 0);
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance29Inst := ProtoInstance29.Instantiate;
Transform28.FdChildren.Add(ProtoInstance29Inst);
Group8.FdChildren.Add(Transform28);
Transform30 := TTransformNode.Create;
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Transform30.FdChildren.Add(ProtoInstance31Inst);
Group8.FdChildren.Add(Transform30);
Transform32 := TTransformNode.Create;
Transform32.Translation := Vector3(0, 2.5, 0);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance33Inst := ProtoInstance33.Instantiate;
Transform32.FdChildren.Add(ProtoInstance33Inst);
Group8.FdChildren.Add(Transform32);
X3D0.AddChildren([Group8]);
end;

function Createqq3: TX3DRootNode;
begin
  Initqq3Part0;
  Initqq3Part1;
  Result := X3D0;
end;

begin
end.
