unit plainflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createplainflowers: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, CastleDownload, CastleLog;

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
  Background9: TBackgroundNode;
  Group10: TGroupNode;
  X3DExternalPrototype11: TX3DExternalPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TMFString;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TMFString;
  ProtoDeclare14: TX3DPrototype;
  Group16: TGroupNode;
  ProtoInstance17: TX3DPrototypeNode;
  ProtoInstance17Inst: TX3DNode;
  ProtoInstance20: TX3DPrototypeNode;
  ProtoInstance20Inst: TX3DNode;
  ProtoInstance21: TX3DPrototypeNode;
  ProtoInstance21Inst: TX3DNode;
  ProtoInstance22: TX3DPrototypeNode;
  ProtoInstance22Inst: TX3DNode;
  ProtoInstance23: TX3DPrototypeNode;
  ProtoInstance23Inst: TX3DNode;
  ProtoInstance24: TX3DPrototypeNode;
  ProtoInstance24Inst: TX3DNode;
  ProtoInstance25: TX3DPrototypeNode;
  ProtoInstance25Inst: TX3DNode;

procedure InitplainflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'plainflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := '5 or more prismatic flowers';
X3D0.Meta['generator'] := 'X3D-Edit, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/plainflowers.x3d';
Group7 := TGroupNode.Create;
NavigationInfo8 := TNavigationInfoNode.Create;
Group7.FdChildren.Add(NavigationInfo8);
Background9 := TBackgroundNode.Create;
Background9.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background9.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background9.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background9.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background9.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background9.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Group7.FdChildren.Add(Background9);
Group10 := TGroupNode.Create;
X3DExternalPrototype11 := TX3DExternalPrototype.Create;
X3DExternalPrototype11.X3DName := 'FlowerProto';
X3DExternalPrototype11.UrlList.Send(['../data/flowerproto.x3d#FlowerProto']);
FieldVal12 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
X3DExternalPrototype11.InterfaceDeclarations.Add(FieldDecl12);
FieldVal13 := TMFString.CreateUndefined(nil, True, 'fragment');
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
X3DExternalPrototype11.InterfaceDeclarations.Add(FieldDecl13);
if X3D0.BaseUrl <> '' then X3DExternalPrototype11.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype11.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype11.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype11);
ProtoDeclare14 := CreateEmptyPrototype('flower');
ProtoDeclare14.X3DName := 'flower';
Group16 := TGroupNode.Create;
end;

procedure InitplainflowersPart1;
begin
ProtoInstance17 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype11);
if (ProtoInstance17 <> nil) and (ProtoInstance17.Field('vertex') <> nil) then (ProtoInstance17.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if (ProtoInstance17 <> nil) and (ProtoInstance17.Field('fragment') <> nil) then (ProtoInstance17.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance17Inst := nil;
if ProtoInstance17 <> nil then
  try
    ProtoInstance17Inst := ProtoInstance17.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance17);
      ProtoInstance17Inst := nil;
    end;
  end;
if ProtoInstance17Inst <> nil then Group16.FdChildren.Add(ProtoInstance17Inst);
ProtoDeclare14.Node.FdChildren.Add(Group16);
X3D0.AddPrototype(ProtoDeclare14);
ProtoInstance20 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance20Inst := nil;
if ProtoInstance20 <> nil then
  try
    ProtoInstance20Inst := ProtoInstance20.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance20);
      ProtoInstance20Inst := nil;
    end;
  end;
if ProtoInstance20Inst <> nil then Group10.FdChildren.Add(ProtoInstance20Inst);
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance21Inst := nil;
if ProtoInstance21 <> nil then
  try
    ProtoInstance21Inst := ProtoInstance21.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance21);
      ProtoInstance21Inst := nil;
    end;
  end;
if ProtoInstance21Inst <> nil then Group10.FdChildren.Add(ProtoInstance21Inst);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance22Inst := nil;
if ProtoInstance22 <> nil then
  try
    ProtoInstance22Inst := ProtoInstance22.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance22);
      ProtoInstance22Inst := nil;
    end;
  end;
if ProtoInstance22Inst <> nil then Group10.FdChildren.Add(ProtoInstance22Inst);
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance23Inst := nil;
if ProtoInstance23 <> nil then
  try
    ProtoInstance23Inst := ProtoInstance23.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance23);
      ProtoInstance23Inst := nil;
    end;
  end;
if ProtoInstance23Inst <> nil then Group10.FdChildren.Add(ProtoInstance23Inst);
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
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
if ProtoInstance24Inst <> nil then Group10.FdChildren.Add(ProtoInstance24Inst);
ProtoInstance25 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance25Inst := nil;
if ProtoInstance25 <> nil then
  try
    ProtoInstance25Inst := ProtoInstance25.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance25);
      ProtoInstance25Inst := nil;
    end;
  end;
if ProtoInstance25Inst <> nil then Group10.FdChildren.Add(ProtoInstance25Inst);
Group7.FdChildren.Add(Group10);
X3D0.AddChildren([Group7]);
end;

function Createplainflowers: TX3DRootNode;
begin
  EnableBlockingDownloads := True;
  InitplainflowersPart0;
  InitplainflowersPart1;
  Result := X3D0;
end;

begin
end.
