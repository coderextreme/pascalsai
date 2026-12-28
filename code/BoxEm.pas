unit BoxEm;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateBoxEm: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, CastleLog;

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
  Group10: TGroupNode;
  NavigationInfo11: TNavigationInfoNode;
  Viewpoint12: TViewpointNode;
  Transform13: TTransformNode;
  Shape14: TShapeNode;
  Box15: TBoxNode;
  Appearance16: TAppearanceNode;
  Material17: TMaterialNode;
  ProtoDeclare18: TX3DPrototype;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFVec3f;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TMFNode;
  Shape22: TShapeNode;
  Sphere23: TSphereNode;
  Appearance24: TAppearanceNode;
  Material25: TMaterialNode;
  Transform27: TTransformNode;
  ProtoDeclare28: TX3DPrototype;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFVec3f;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TMFNode;
  Shape32: TShapeNode;
  Cylinder33: TCylinderNode;
  Appearance34: TAppearanceNode;
  Material35: TMaterialNode;
  Transform37: TTransformNode;
  ProtoInstance38: TX3DPrototypeNode;
  ProtoInstance38Inst: TX3DNode;
  ProtoInstance39: TX3DPrototypeNode;
  ProtoInstance39Inst: TX3DNode;
  ProtoInstance41: TX3DPrototypeNode;
  ProtoInstance41Inst: TX3DNode;
  ProtoInstance43: TX3DPrototypeNode;
  ProtoInstance43Inst: TX3DNode;

procedure InitBoxEmPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'BoxEm.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['modified'] := 'Dec 7 2026';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/BoxEm.x3d';
X3D0.Meta['description'] := '4 green boxes in space, one centered over the other 3';
X3D0.Meta['reference'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/rubik.x3d';
X3D0.Meta['license'] := '../license.html';
Group10 := TGroupNode.Create;
NavigationInfo11 := TNavigationInfoNode.Create;
NavigationInfo11.SetType(['EXAMINE']);
Group10.FdChildren.Add(NavigationInfo11);
Viewpoint12 := TViewpointNode.Create;
Viewpoint12.Description := 'Cubes on Ice';
Viewpoint12.Position := Vector3(0, 0, 12);
Group10.FdChildren.Add(Viewpoint12);
Transform13 := TTransformNode.Create;
Transform13.Translation := Vector3(0, 2, 0);
Shape14 := TShapeNode.Create;
Shape14.X3DName := 'mybox';
Box15 := TBoxNode.Create;
Box15.Size := Vector3(1, 1, 1);
Shape14.Geometry := Box15;
Appearance16 := TAppearanceNode.Create;
Material17 := TMaterialNode.Create;
Material17.DiffuseColor := Vector3(0, 1, 0);
Appearance16.Material := Material17;
Shape14.Appearance := Appearance16;
Transform13.FdChildren.Add(Shape14);
Group10.FdChildren.Add(Transform13);
ProtoDeclare18 := CreateEmptyPrototype('anyShape');
ProtoDeclare18.X3DName := 'anyShape';
FieldVal20 := TSFVec3f.Create(nil, True, 'xtranslation', Vector3(0, 0, 0));
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
end;

procedure InitBoxEmPart1;
begin
ProtoDeclare18.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare18.InterfaceDeclarations.Add(FieldDecl21);
Shape22 := TShapeNode.Create;
Sphere23 := TSphereNode.Create;
Shape22.Geometry := Sphere23;
Appearance24 := TAppearanceNode.Create;
Material25 := TMaterialNode.Create;
Material25.DiffuseColor := Vector3(1, 1, 1);
Appearance24.Material := Material25;
Shape22.Appearance := Appearance24;
FieldVal21.Add(Shape22);
Transform27 := TTransformNode.Create;
Transform27.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
Transform27.FieldOrEvent('children', True).IsClauseNamesAdd('myShape');
ProtoDeclare18.Node.FdChildren.Add(Transform27);
X3D0.AddPrototype(ProtoDeclare18);
ProtoDeclare28 := CreateEmptyPrototype('three');
ProtoDeclare28.X3DName := 'three';
FieldVal30 := TSFVec3f.Create(nil, True, 'ytranslation', Vector3(0, 0, 0));
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
ProtoDeclare28.InterfaceDeclarations.Add(FieldDecl30);
FieldVal31 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare28.InterfaceDeclarations.Add(FieldDecl31);
Shape32 := TShapeNode.Create;
Cylinder33 := TCylinderNode.Create;
Shape32.Geometry := Cylinder33;
Appearance34 := TAppearanceNode.Create;
Material35 := TMaterialNode.Create;
Material35.DiffuseColor := Vector3(1, 1, 1);
Appearance34.Material := Material35;
Shape32.Appearance := Appearance34;
end;

procedure InitBoxEmPart2;
begin
FieldVal31.Add(Shape32);
Transform37 := TTransformNode.Create;
Transform37.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoInstance38 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance38.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance38Inst := nil;
if ProtoInstance38 <> nil then
  try
    ProtoInstance38Inst := ProtoInstance38.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance38);
      ProtoInstance38Inst := nil;
    end;
  end;
if ProtoInstance38Inst <> nil then Transform37.FdChildren.Add(ProtoInstance38Inst);
ProtoInstance39 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
if (ProtoInstance39 <> nil) and (ProtoInstance39.Field('xtranslation') <> nil) then (ProtoInstance39.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance39.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance39Inst := nil;
if ProtoInstance39 <> nil then
  try
    ProtoInstance39Inst := ProtoInstance39.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance39);
      ProtoInstance39Inst := nil;
    end;
  end;
if ProtoInstance39Inst <> nil then Transform37.FdChildren.Add(ProtoInstance39Inst);
ProtoInstance41 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
if (ProtoInstance41 <> nil) and (ProtoInstance41.Field('xtranslation') <> nil) then (ProtoInstance41.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance41.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance41Inst := nil;
if ProtoInstance41 <> nil then
  try
    ProtoInstance41Inst := ProtoInstance41.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance41);
      ProtoInstance41Inst := nil;
    end;
  end;
if ProtoInstance41Inst <> nil then Transform37.FdChildren.Add(ProtoInstance41Inst);
ProtoDeclare28.Node.FdChildren.Add(Transform37);
X3D0.AddPrototype(ProtoDeclare28);
ProtoInstance43 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare28);
ProtoInstance43.X3DName := 'threepi';
if (ProtoInstance43 <> nil) and (ProtoInstance43.Field('myShape') <> nil) then (ProtoInstance43.Field('myShape') as TMFNode).Clear;
if (ProtoInstance43 <> nil) and (ProtoInstance43.Field('myShape') <> nil) then (ProtoInstance43.Field('myShape') as TMFNode).Add(Shape14);
ProtoInstance43Inst := nil;
if ProtoInstance43 <> nil then
  try
    ProtoInstance43Inst := ProtoInstance43.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance43);
      ProtoInstance43Inst := nil;
    end;
  end;
if ProtoInstance43Inst <> nil then Group10.FdChildren.Add(ProtoInstance43Inst);
X3D0.AddChildren([Group10]);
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
