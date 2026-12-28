unit ThreeDTexture;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateThreeDTexture: TX3DRootNode;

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
  Group7: TGroupNode;
  NavigationInfo8: TNavigationInfoNode;
  Viewpoint9: TViewpointNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFVec3f;
  Transform14: TTransformNode;
  Shape15: TShapeNode;
  Sphere16: TSphereNode;
  Appearance17: TAppearanceNode;
  Material18: TMaterialNode;
  ProtoDeclare19: TX3DPrototype;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFVec3f;
  Transform23: TTransformNode;
  ProtoInstance24: TX3DPrototypeNode;
  ProtoInstance24Inst: TX3DNode;
  ProtoInstance26: TX3DPrototypeNode;
  ProtoInstance26Inst: TX3DNode;
  ProtoInstance28: TX3DPrototypeNode;
  ProtoInstance28Inst: TX3DNode;
  ProtoDeclare30: TX3DPrototype;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFVec3f;
  Transform34: TTransformNode;
  ProtoInstance35: TX3DPrototypeNode;
  ProtoInstance35Inst: TX3DNode;
  ProtoInstance37: TX3DPrototypeNode;
  ProtoInstance37Inst: TX3DNode;
  ProtoInstance39: TX3DPrototypeNode;
  ProtoInstance39Inst: TX3DNode;
  ProtoDeclare41: TX3DPrototype;
  FieldDecl43: TX3DInterfaceDeclaration;
  FieldVal43: TSFVec3f;
  Transform45: TTransformNode;
  ProtoInstance46: TX3DPrototypeNode;
  ProtoInstance46Inst: TX3DNode;
  ProtoInstance48: TX3DPrototypeNode;
  ProtoInstance48Inst: TX3DNode;
  ProtoInstance50: TX3DPrototypeNode;
  ProtoInstance50Inst: TX3DNode;
  ProtoInstance52: TX3DPrototypeNode;
  ProtoInstance52Inst: TX3DNode;

procedure InitThreeDTexturePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'ThreeDTexture.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/ThreeDTexture.x3d';
X3D0.Meta['description'] := 'a kind of ThreeDTexture cube with spheres';
Group7 := TGroupNode.Create;
NavigationInfo8 := TNavigationInfoNode.Create;
NavigationInfo8.SetType(['EXAMINE']);
Group7.FdChildren.Add(NavigationInfo8);
Viewpoint9 := TViewpointNode.Create;
Viewpoint9.Description := 'Rubiks Cube';
Viewpoint9.Position := Vector3(0, 0, 12);
Group7.FdChildren.Add(Viewpoint9);
ProtoDeclare10 := CreateEmptyPrototype('sphereproto');
ProtoDeclare10.X3DName := 'sphereproto';
FieldVal12 := TSFVec3f.Create(nil, True, 'xtranslation', Vector3(0, 0, 0));
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
Transform14 := TTransformNode.Create;
Transform14.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
Shape15 := TShapeNode.Create;
Sphere16 := TSphereNode.Create;
Shape15.Geometry := Sphere16;
Appearance17 := TAppearanceNode.Create;
Material18 := TMaterialNode.Create;
Material18.DiffuseColor := Vector3(1, 1, 1);
Appearance17.Material := Material18;
Shape15.Appearance := Appearance17;
Transform14.FdChildren.Add(Shape15);
ProtoDeclare10.Node.FdChildren.Add(Transform14);
X3D0.AddPrototype(ProtoDeclare10);
ProtoDeclare19 := CreateEmptyPrototype('three');
ProtoDeclare19.X3DName := 'three';
FieldVal21 := TSFVec3f.Create(nil, True, 'ytranslation', Vector3(0, 0, 0));
end;

procedure InitThreeDTexturePart1;
begin
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare19.InterfaceDeclarations.Add(FieldDecl21);
Transform23 := TTransformNode.Create;
Transform23.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance24 <> nil) and (ProtoInstance24.Field('xtranslation') <> nil) then (ProtoInstance24.Field('xtranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance24Inst := nil;
if ProtoInstance24 <> nil then
  try
    ProtoInstance24Inst := ProtoInstance24.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance24);
      ProtoInstance24Inst := nil;
    end;
  end;
if ProtoInstance24Inst <> nil then Transform23.FdChildren.Add(ProtoInstance24Inst);
ProtoInstance26 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance26 <> nil) and (ProtoInstance26.Field('xtranslation') <> nil) then (ProtoInstance26.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance26Inst := nil;
if ProtoInstance26 <> nil then
  try
    ProtoInstance26Inst := ProtoInstance26.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance26);
      ProtoInstance26Inst := nil;
    end;
  end;
if ProtoInstance26Inst <> nil then Transform23.FdChildren.Add(ProtoInstance26Inst);
ProtoInstance28 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance28 <> nil) and (ProtoInstance28.Field('xtranslation') <> nil) then (ProtoInstance28.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance28Inst := nil;
if ProtoInstance28 <> nil then
  try
    ProtoInstance28Inst := ProtoInstance28.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance28);
      ProtoInstance28Inst := nil;
    end;
  end;
if ProtoInstance28Inst <> nil then Transform23.FdChildren.Add(ProtoInstance28Inst);
ProtoDeclare19.Node.FdChildren.Add(Transform23);
X3D0.AddPrototype(ProtoDeclare19);
ProtoDeclare30 := CreateEmptyPrototype('nine');
ProtoDeclare30.X3DName := 'nine';
FieldVal32 := TSFVec3f.Create(nil, True, 'ztranslation', Vector3(0, 0, 0));
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare30.InterfaceDeclarations.Add(FieldDecl32);
Transform34 := TTransformNode.Create;
Transform34.FieldOrEvent('translation', True).IsClauseNamesAdd('ztranslation');
ProtoInstance35 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
if (ProtoInstance35 <> nil) and (ProtoInstance35.Field('ytranslation') <> nil) then (ProtoInstance35.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance35Inst := nil;
if ProtoInstance35 <> nil then
  try
    ProtoInstance35Inst := ProtoInstance35.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance35);
      ProtoInstance35Inst := nil;
    end;
  end;
if ProtoInstance35Inst <> nil then Transform34.FdChildren.Add(ProtoInstance35Inst);
ProtoInstance37 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
if (ProtoInstance37 <> nil) and (ProtoInstance37.Field('ytranslation') <> nil) then (ProtoInstance37.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 2, 0);
ProtoInstance37Inst := nil;
if ProtoInstance37 <> nil then
  try
    ProtoInstance37Inst := ProtoInstance37.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance37);
      ProtoInstance37Inst := nil;
    end;
  end;
if ProtoInstance37Inst <> nil then Transform34.FdChildren.Add(ProtoInstance37Inst);
ProtoInstance39 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
if (ProtoInstance39 <> nil) and (ProtoInstance39.Field('ytranslation') <> nil) then (ProtoInstance39.Field('ytranslation') as TSFVec3f).Value := Vector3(0, -2, 0);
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
end;

procedure InitThreeDTexturePart2;
begin
if ProtoInstance39Inst <> nil then Transform34.FdChildren.Add(ProtoInstance39Inst);
ProtoDeclare30.Node.FdChildren.Add(Transform34);
X3D0.AddPrototype(ProtoDeclare30);
ProtoDeclare41 := CreateEmptyPrototype('twentyseven');
ProtoDeclare41.X3DName := 'twentyseven';
FieldVal43 := TSFVec3f.Create(nil, True, 'ttranslation', Vector3(0, 0, 0));
FieldDecl43 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl43.FieldOrEvent := FieldVal43;
FieldVal43.ParentInterfaceDeclaration := FieldDecl43;
ProtoDeclare41.InterfaceDeclarations.Add(FieldDecl43);
Transform45 := TTransformNode.Create;
Transform45.FieldOrEvent('translation', True).IsClauseNamesAdd('ttranslation');
ProtoInstance46 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare30);
if (ProtoInstance46 <> nil) and (ProtoInstance46.Field('ztranslation') <> nil) then (ProtoInstance46.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance46Inst := nil;
if ProtoInstance46 <> nil then
  try
    ProtoInstance46Inst := ProtoInstance46.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance46);
      ProtoInstance46Inst := nil;
    end;
  end;
if ProtoInstance46Inst <> nil then Transform45.FdChildren.Add(ProtoInstance46Inst);
ProtoInstance48 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare30);
if (ProtoInstance48 <> nil) and (ProtoInstance48.Field('ztranslation') <> nil) then (ProtoInstance48.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 2);
ProtoInstance48Inst := nil;
if ProtoInstance48 <> nil then
  try
    ProtoInstance48Inst := ProtoInstance48.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance48);
      ProtoInstance48Inst := nil;
    end;
  end;
if ProtoInstance48Inst <> nil then Transform45.FdChildren.Add(ProtoInstance48Inst);
ProtoInstance50 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare30);
if (ProtoInstance50 <> nil) and (ProtoInstance50.Field('ztranslation') <> nil) then (ProtoInstance50.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, -2);
ProtoInstance50Inst := nil;
if ProtoInstance50 <> nil then
  try
    ProtoInstance50Inst := ProtoInstance50.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance50);
      ProtoInstance50Inst := nil;
    end;
  end;
if ProtoInstance50Inst <> nil then Transform45.FdChildren.Add(ProtoInstance50Inst);
ProtoDeclare41.Node.FdChildren.Add(Transform45);
X3D0.AddPrototype(ProtoDeclare41);
ProtoInstance52 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare41);
if (ProtoInstance52 <> nil) and (ProtoInstance52.Field('ttranslation') <> nil) then (ProtoInstance52.Field('ttranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance52Inst := nil;
if ProtoInstance52 <> nil then
  try
    ProtoInstance52Inst := ProtoInstance52.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance52);
      ProtoInstance52Inst := nil;
    end;
  end;
if ProtoInstance52Inst <> nil then Group7.FdChildren.Add(ProtoInstance52Inst);
X3D0.AddChildren([Group7]);
end;

function CreateThreeDTexture: TX3DRootNode;
begin
  InitThreeDTexturePart0;
  InitThreeDTexturePart1;
  InitThreeDTexturePart2;
  Result := X3D0;
end;

begin
end.
