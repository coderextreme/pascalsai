unit ThreeDTexture;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateThreeDTexture: TX3DRootNode;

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
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  Sphere15: TSphereNode;
  ProtoDeclare16: TX3DPrototype;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFVec3f;
  Transform20: TTransformNode;
  ProtoInstance21: TX3DPrototypeNode;
  ProtoInstance21Inst: TX3DNode;
  ProtoInstance22: TX3DPrototypeNode;
  ProtoInstance22Inst: TX3DNode;
  ProtoInstance24: TX3DPrototypeNode;
  ProtoInstance24Inst: TX3DNode;
  ProtoDeclare26: TX3DPrototype;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TSFVec3f;
  Transform30: TTransformNode;
  ProtoInstance31: TX3DPrototypeNode;
  ProtoInstance31Inst: TX3DNode;
  ProtoInstance32: TX3DPrototypeNode;
  ProtoInstance32Inst: TX3DNode;
  ProtoInstance34: TX3DPrototypeNode;
  ProtoInstance34Inst: TX3DNode;
  ProtoDeclare36: TX3DPrototype;
  FieldDecl38: TX3DInterfaceDeclaration;
  FieldVal38: TSFVec3f;
  Transform40: TTransformNode;
  ProtoInstance41: TX3DPrototypeNode;
  ProtoInstance41Inst: TX3DNode;
  ProtoInstance42: TX3DPrototypeNode;
  ProtoInstance42Inst: TX3DNode;
  ProtoInstance44: TX3DPrototypeNode;
  ProtoInstance44Inst: TX3DNode;
  NavigationInfo46: TNavigationInfoNode;
  Viewpoint47: TViewpointNode;
  ProtoInstance48: TX3DPrototypeNode;
  ProtoInstance48Inst: TX3DNode;

procedure InitThreeDTexturePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ThreeDTexture.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
ProtoDeclare7 := CreateEmptyPrototype('sphereproto');
ProtoDeclare7.X3DName := 'sphereproto';
FieldVal9 := TSFVec3f.CreateUndefined(nil, True, 'xtranslation');
FieldDecl9 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl9.FieldOrEvent := FieldVal9;
FieldVal9.ParentInterfaceDeclaration := FieldDecl9;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl9);
Transform11 := TTransformNode.Create;
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(1, 1, 1);
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
Sphere15 := TSphereNode.Create;
Shape12.Geometry := Sphere15;
Transform11.FdChildren.Add(Shape12);
Transform11.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
ProtoDeclare7.Node.FdChildren.Add(Transform11);
X3D0.AddPrototype(ProtoDeclare7);
ProtoDeclare16 := CreateEmptyPrototype('three');
ProtoDeclare16.X3DName := 'three';
FieldVal18 := TSFVec3f.CreateUndefined(nil, True, 'ytranslation');
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl18);
Transform20 := TTransformNode.Create;
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance21Inst := ProtoInstance21.Instantiate;
Transform20.FdChildren.Add(ProtoInstance21Inst);
end;

procedure InitThreeDTexturePart1;
begin
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
if ProtoInstance22.Field('xtranslation') <> nil then (ProtoInstance22.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
Transform20.FdChildren.Add(ProtoInstance22Inst);
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
if ProtoInstance24.Field('xtranslation') <> nil then (ProtoInstance24.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance24Inst := ProtoInstance24.Instantiate;
Transform20.FdChildren.Add(ProtoInstance24Inst);
Transform20.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoDeclare16.Node.FdChildren.Add(Transform20);
X3D0.AddPrototype(ProtoDeclare16);
ProtoDeclare26 := CreateEmptyPrototype('nine');
ProtoDeclare26.X3DName := 'nine';
FieldVal28 := TSFVec3f.CreateUndefined(nil, True, 'ztranslation');
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare26.InterfaceDeclarations.Add(FieldDecl28);
Transform30 := TTransformNode.Create;
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Transform30.FdChildren.Add(ProtoInstance31Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
if ProtoInstance32.Field('ytranslation') <> nil then (ProtoInstance32.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 2, 0);
ProtoInstance32Inst := ProtoInstance32.Instantiate;
Transform30.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance34 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
if ProtoInstance34.Field('ytranslation') <> nil then (ProtoInstance34.Field('ytranslation') as TSFVec3f).Value := Vector3(0, -2, 0);
ProtoInstance34Inst := ProtoInstance34.Instantiate;
Transform30.FdChildren.Add(ProtoInstance34Inst);
Transform30.FieldOrEvent('translation', True).IsClauseNamesAdd('ztranslation');
ProtoDeclare26.Node.FdChildren.Add(Transform30);
X3D0.AddPrototype(ProtoDeclare26);
ProtoDeclare36 := CreateEmptyPrototype('twentyseven');
ProtoDeclare36.X3DName := 'twentyseven';
FieldVal38 := TSFVec3f.CreateUndefined(nil, True, 'ttranslation');
FieldDecl38 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl38.FieldOrEvent := FieldVal38;
FieldVal38.ParentInterfaceDeclaration := FieldDecl38;
ProtoDeclare36.InterfaceDeclarations.Add(FieldDecl38);
end;

procedure InitThreeDTexturePart2;
begin
Transform40 := TTransformNode.Create;
ProtoInstance41 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare26);
ProtoInstance41Inst := ProtoInstance41.Instantiate;
Transform40.FdChildren.Add(ProtoInstance41Inst);
ProtoInstance42 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare26);
if ProtoInstance42.Field('ztranslation') <> nil then (ProtoInstance42.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 2);
ProtoInstance42Inst := ProtoInstance42.Instantiate;
Transform40.FdChildren.Add(ProtoInstance42Inst);
ProtoInstance44 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare26);
if ProtoInstance44.Field('ztranslation') <> nil then (ProtoInstance44.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, -2);
ProtoInstance44Inst := ProtoInstance44.Instantiate;
Transform40.FdChildren.Add(ProtoInstance44Inst);
Transform40.FieldOrEvent('translation', True).IsClauseNamesAdd('ttranslation');
ProtoDeclare36.Node.FdChildren.Add(Transform40);
X3D0.AddPrototype(ProtoDeclare36);
NavigationInfo46 := TNavigationInfoNode.Create;
NavigationInfo46.SetType(['EXAMINE']);
Group6.FdChildren.Add(NavigationInfo46);
Viewpoint47 := TViewpointNode.Create;
Viewpoint47.Description := 'Rubiks Cube';
Viewpoint47.Position := Vector3(0, 0, 12);
Group6.FdChildren.Add(Viewpoint47);
ProtoInstance48 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare36);
ProtoInstance48Inst := ProtoInstance48.Instantiate;
Group6.FdChildren.Add(ProtoInstance48Inst);
X3D0.AddChildren([Group6]);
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
