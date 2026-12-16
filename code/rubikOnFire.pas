unit rubikOnFire;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreaterubikOnFire: TX3DRootNode;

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
  Group6: TGroupNode;
  ProtoDeclare7: TX3DPrototype;
  FieldDecl9: TX3DInterfaceDeclaration;
  FieldVal9: TSFVec3f;
  FieldDecl10: TX3DInterfaceDeclaration;
  FieldVal10: TSFNode;
  Sphere11: TSphereNode;
  Transform13: TTransformNode;
  Shape14: TShapeNode;
  Appearance15: TAppearanceNode;
  Material16: TMaterialNode;
  ProtoDeclare17: TX3DPrototype;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFVec3f;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFNode;
  Sphere21: TSphereNode;
  Transform23: TTransformNode;
  ProtoInstance24: TX3DPrototypeNode;
  ProtoInstance24Inst: TX3DNode;
  ProtoInstance25: TX3DPrototypeNode;
  ProtoInstance25Inst: TX3DNode;
  ProtoInstance27: TX3DPrototypeNode;
  ProtoInstance27Inst: TX3DNode;
  ProtoDeclare29: TX3DPrototype;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TSFVec3f;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFNode;
  Sphere33: TSphereNode;
  Transform35: TTransformNode;
  ProtoInstance36: TX3DPrototypeNode;
  ProtoInstance36Inst: TX3DNode;
  ProtoInstance37: TX3DPrototypeNode;
  ProtoInstance37Inst: TX3DNode;
  ProtoInstance39: TX3DPrototypeNode;
  ProtoInstance39Inst: TX3DNode;
  ProtoDeclare41: TX3DPrototype;
  FieldDecl43: TX3DInterfaceDeclaration;
  FieldVal43: TSFVec3f;
  FieldDecl44: TX3DInterfaceDeclaration;
  FieldVal44: TSFNode;
  Sphere45: TSphereNode;
  Transform47: TTransformNode;
  ProtoInstance48: TX3DPrototypeNode;
  ProtoInstance48Inst: TX3DNode;
  ProtoInstance49: TX3DPrototypeNode;
  ProtoInstance49Inst: TX3DNode;
  ProtoInstance51: TX3DPrototypeNode;
  ProtoInstance51Inst: TX3DNode;
  NavigationInfo53: TNavigationInfoNode;
  Viewpoint54: TViewpointNode;
  ProtoInstance55: TX3DPrototypeNode;
  Box57: TBoxNode;
  ProtoInstance55Inst: TX3DNode;

procedure InitrubikOnFirePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'rubikOnFire.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
ProtoDeclare7 := CreateEmptyPrototype('anyShape');
ProtoDeclare7.X3DName := 'anyShape';
FieldVal9 := TSFVec3f.CreateUndefined(nil, True, 'xtranslation');
FieldDecl9 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl9.FieldOrEvent := FieldVal9;
FieldVal9.ParentInterfaceDeclaration := FieldDecl9;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl9);
FieldVal10 := TSFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl10 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl10.FieldOrEvent := FieldVal10;
FieldVal10.ParentInterfaceDeclaration := FieldDecl10;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl10);
Sphere11 := TSphereNode.Create;
Sphere11.X3DName := '_1';
FieldVal10.Value := Sphere11;
Transform13 := TTransformNode.Create;
Shape14 := TShapeNode.Create;
Appearance15 := TAppearanceNode.Create;
Material16 := TMaterialNode.Create;
Material16.DiffuseColor := Vector3(1, 1, 1);
Appearance15.Material := Material16;
Shape14.Appearance := Appearance15;
Shape14.FieldOrEvent('geometry', True).IsClauseNamesAdd('myShape');
Transform13.FdChildren.Add(Shape14);
Transform13.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
ProtoDeclare7.Node.FdChildren.Add(Transform13);
X3D0.AddPrototype(ProtoDeclare7);
ProtoDeclare17 := CreateEmptyPrototype('three');
ProtoDeclare17.X3DName := 'three';
FieldVal19 := TSFVec3f.CreateUndefined(nil, True, 'ytranslation');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitrubikOnFirePart1;
begin
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl20);
Sphere21 := TSphereNode.Create;
Sphere21.X3DName := '_2';
FieldVal20.Value := Sphere21;
Transform23 := TTransformNode.Create;
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance24.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance24Inst := ProtoInstance24.Instantiate;
Transform23.FdChildren.Add(ProtoInstance24Inst);
ProtoInstance25 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
if ProtoInstance25.Field('xtranslation') <> nil then (ProtoInstance25.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance25.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance25Inst := ProtoInstance25.Instantiate;
Transform23.FdChildren.Add(ProtoInstance25Inst);
ProtoInstance27 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
if ProtoInstance27.Field('xtranslation') <> nil then (ProtoInstance27.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance27.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance27Inst := ProtoInstance27.Instantiate;
Transform23.FdChildren.Add(ProtoInstance27Inst);
Transform23.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoDeclare17.Node.FdChildren.Add(Transform23);
X3D0.AddPrototype(ProtoDeclare17);
ProtoDeclare29 := CreateEmptyPrototype('nine');
ProtoDeclare29.X3DName := 'nine';
FieldVal31 := TSFVec3f.CreateUndefined(nil, True, 'ztranslation');
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
end;

procedure InitrubikOnFirePart2;
begin
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl32);
Sphere33 := TSphereNode.Create;
Sphere33.X3DName := '_3';
FieldVal32.Value := Sphere33;
Transform35 := TTransformNode.Create;
ProtoInstance36 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance36.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance36Inst := ProtoInstance36.Instantiate;
Transform35.FdChildren.Add(ProtoInstance36Inst);
ProtoInstance37 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
if ProtoInstance37.Field('ytranslation') <> nil then (ProtoInstance37.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 2, 0);
ProtoInstance37.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance37Inst := ProtoInstance37.Instantiate;
Transform35.FdChildren.Add(ProtoInstance37Inst);
ProtoInstance39 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
if ProtoInstance39.Field('ytranslation') <> nil then (ProtoInstance39.Field('ytranslation') as TSFVec3f).Value := Vector3(0, -2, 0);
ProtoInstance39.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance39Inst := ProtoInstance39.Instantiate;
Transform35.FdChildren.Add(ProtoInstance39Inst);
Transform35.FieldOrEvent('translation', True).IsClauseNamesAdd('ztranslation');
ProtoDeclare29.Node.FdChildren.Add(Transform35);
X3D0.AddPrototype(ProtoDeclare29);
ProtoDeclare41 := CreateEmptyPrototype('twentyseven');
ProtoDeclare41.X3DName := 'twentyseven';
FieldVal43 := TSFVec3f.CreateUndefined(nil, True, 'ttranslation');
FieldDecl43 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl43.FieldOrEvent := FieldVal43;
FieldVal43.ParentInterfaceDeclaration := FieldDecl43;
ProtoDeclare41.InterfaceDeclarations.Add(FieldDecl43);
FieldVal44 := TSFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl44 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl44.FieldOrEvent := FieldVal44;
FieldVal44.ParentInterfaceDeclaration := FieldDecl44;
ProtoDeclare41.InterfaceDeclarations.Add(FieldDecl44);
Sphere45 := TSphereNode.Create;
Sphere45.X3DName := '_4';
FieldVal44.Value := Sphere45;
Transform47 := TTransformNode.Create;
ProtoInstance48 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance48.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
end;

procedure InitrubikOnFirePart3;
begin
ProtoInstance48Inst := ProtoInstance48.Instantiate;
Transform47.FdChildren.Add(ProtoInstance48Inst);
ProtoInstance49 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
if ProtoInstance49.Field('ztranslation') <> nil then (ProtoInstance49.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 2);
ProtoInstance49.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance49Inst := ProtoInstance49.Instantiate;
Transform47.FdChildren.Add(ProtoInstance49Inst);
ProtoInstance51 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
if ProtoInstance51.Field('ztranslation') <> nil then (ProtoInstance51.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, -2);
ProtoInstance51.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance51Inst := ProtoInstance51.Instantiate;
Transform47.FdChildren.Add(ProtoInstance51Inst);
Transform47.FieldOrEvent('translation', True).IsClauseNamesAdd('ttranslation');
ProtoDeclare41.Node.FdChildren.Add(Transform47);
X3D0.AddPrototype(ProtoDeclare41);
NavigationInfo53 := TNavigationInfoNode.Create;
NavigationInfo53.SetType(['ANY', 'EXAMINE', 'WALK', 'FLY', 'LOOKAT']);
Group6.FdChildren.Add(NavigationInfo53);
Viewpoint54 := TViewpointNode.Create;
Viewpoint54.Description := 'Rubiks Cube on Fire';
Viewpoint54.Position := Vector3(0, 0, 12);
Group6.FdChildren.Add(Viewpoint54);
ProtoInstance55 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare41);
Box57 := TBoxNode.Create;
Box57.X3DName := '_5';
Box57.Size := Vector3(1, 1, 1);
if ProtoInstance55.Field('myShape') <> nil then (ProtoInstance55.Field('myShape') as TSFNode).Value := Box57;
ProtoInstance55Inst := ProtoInstance55.Instantiate;
Group6.FdChildren.Add(ProtoInstance55Inst);
X3D0.AddChildren([Group6]);
end;

function CreaterubikOnFire: TX3DRootNode;
begin
  InitrubikOnFirePart0;
  InitrubikOnFirePart1;
  InitrubikOnFirePart2;
  InitrubikOnFirePart3;
  Result := X3D0;
end;

begin
end.
