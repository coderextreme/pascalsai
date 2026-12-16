unit BoxEm;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateBoxEm: TX3DRootNode;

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
  FieldDecl11: TX3DInterfaceDeclaration;
  FieldVal11: TSFVec3f;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TMFNode;
  Shape13: TShapeNode;
  Appearance14: TAppearanceNode;
  Material15: TMaterialNode;
  Sphere16: TSphereNode;
  Transform18: TTransformNode;
  ProtoDeclare19: TX3DPrototype;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFVec3f;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TMFNode;
  Shape23: TShapeNode;
  Appearance24: TAppearanceNode;
  Material25: TMaterialNode;
  Cylinder26: TCylinderNode;
  Transform28: TTransformNode;
  ProtoInstance29: TX3DPrototypeNode;
  ProtoInstance29Inst: TX3DNode;
  ProtoInstance30: TX3DPrototypeNode;
  ProtoInstance30Inst: TX3DNode;
  ProtoInstance32: TX3DPrototypeNode;
  ProtoInstance32Inst: TX3DNode;
  NavigationInfo34: TNavigationInfoNode;
  Viewpoint35: TViewpointNode;
  Transform36: TTransformNode;
  Shape37: TShapeNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Box40: TBoxNode;
  ProtoInstance41: TX3DPrototypeNode;
  ProtoInstance41Inst: TX3DNode;

procedure InitBoxEmPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'BoxEm.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:15:33 GMT';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/BoxEm.x3d';
Group8 := TGroupNode.Create;
ProtoDeclare9 := CreateEmptyPrototype('anyShape');
ProtoDeclare9.X3DName := 'anyShape';
FieldVal11 := TSFVec3f.CreateUndefined(nil, True, 'xtranslation');
FieldDecl11 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl11.FieldOrEvent := FieldVal11;
FieldVal11.ParentInterfaceDeclaration := FieldDecl11;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl11);
FieldVal12 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl12);
Shape13 := TShapeNode.Create;
Shape13.X3DName := '_1';
Appearance14 := TAppearanceNode.Create;
Material15 := TMaterialNode.Create;
Material15.DiffuseColor := Vector3(1, 1, 1);
Appearance14.Material := Material15;
Shape13.Appearance := Appearance14;
Sphere16 := TSphereNode.Create;
Shape13.Geometry := Sphere16;
FieldVal12.Add(Shape13);
Transform18 := TTransformNode.Create;
Transform18.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
Transform18.FieldOrEvent('children', True).IsClauseNamesAdd('myShape');
ProtoDeclare9.Node.FdChildren.Add(Transform18);
X3D0.AddPrototype(ProtoDeclare9);
ProtoDeclare19 := CreateEmptyPrototype('three');
ProtoDeclare19.X3DName := 'three';
end;

procedure InitBoxEmPart1;
begin
FieldVal21 := TSFVec3f.CreateUndefined(nil, True, 'ytranslation');
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare19.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare19.InterfaceDeclarations.Add(FieldDecl22);
Shape23 := TShapeNode.Create;
Shape23.X3DName := '_2';
Appearance24 := TAppearanceNode.Create;
Material25 := TMaterialNode.Create;
Material25.DiffuseColor := Vector3(1, 1, 1);
Appearance24.Material := Material25;
Shape23.Appearance := Appearance24;
Cylinder26 := TCylinderNode.Create;
Shape23.Geometry := Cylinder26;
FieldVal22.Add(Shape23);
Transform28 := TTransformNode.Create;
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance29.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance29Inst := ProtoInstance29.Instantiate;
Transform28.FdChildren.Add(ProtoInstance29Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
if ProtoInstance30.Field('xtranslation') <> nil then (ProtoInstance30.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance30.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance30Inst := ProtoInstance30.Instantiate;
Transform28.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
if ProtoInstance32.Field('xtranslation') <> nil then (ProtoInstance32.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance32.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance32Inst := ProtoInstance32.Instantiate;
Transform28.FdChildren.Add(ProtoInstance32Inst);
Transform28.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoDeclare19.Node.FdChildren.Add(Transform28);
X3D0.AddPrototype(ProtoDeclare19);
NavigationInfo34 := TNavigationInfoNode.Create;
NavigationInfo34.SetType(['EXAMINE']);
end;

procedure InitBoxEmPart2;
begin
Group8.FdChildren.Add(NavigationInfo34);
Viewpoint35 := TViewpointNode.Create;
Viewpoint35.Description := 'Cubes on Ice';
Viewpoint35.Position := Vector3(0, 0, 12);
Group8.FdChildren.Add(Viewpoint35);
Transform36 := TTransformNode.Create;
Transform36.Translation := Vector3(0, 2, 0);
Shape37 := TShapeNode.Create;
Shape37.X3DName := 'mybox';
Appearance38 := TAppearanceNode.Create;
Material39 := TMaterialNode.Create;
Material39.DiffuseColor := Vector3(0, 1, 0);
Appearance38.Material := Material39;
Shape37.Appearance := Appearance38;
Box40 := TBoxNode.Create;
Box40.Size := Vector3(1, 1, 1);
Shape37.Geometry := Box40;
Transform36.FdChildren.Add(Shape37);
Group8.FdChildren.Add(Transform36);
ProtoInstance41 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance41.X3DName := 'threepi';
if ProtoInstance41.Field('myShape') <> nil then (ProtoInstance41.Field('myShape') as TMFNode).Clear;
if ProtoInstance41.Field('myShape') <> nil then (ProtoInstance41.Field('myShape') as TMFNode).Add(Shape37);
ProtoInstance41Inst := ProtoInstance41.Instantiate;
Group8.FdChildren.Add(ProtoInstance41Inst);
X3D0.AddChildren([Group8]);
end;

function CreateBoxEm: TX3DRootNode;
begin
  InitBoxEmPart0;
  InitBoxEmPart1;
  InitBoxEmPart2;
  Result := X3D0;
end;

begin
end.
