unit freewrlflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createfreewrlflowers: TX3DRootNode;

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
  Viewpoint9: TViewpointNode;
  Background10: TBackgroundNode;
  Group11: TGroupNode;
  X3DExternalPrototype12: TX3DExternalPrototype;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TMFString;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TMFString;
  ProtoDeclare15: TX3DPrototype;
  Group17: TGroupNode;
  ProtoInstance18: TX3DPrototypeNode;
  ProtoInstance18Inst: TX3DNode;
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
  ProtoInstance26: TX3DPrototypeNode;
  ProtoInstance26Inst: TX3DNode;

procedure InitfreewrlflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'freewrlflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := '5 or more prismatic flowers';
X3D0.Meta['generator'] := 'X3D-Edit, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/freewrlflowers.x3d';
Group7 := TGroupNode.Create;
NavigationInfo8 := TNavigationInfoNode.Create;
Group7.FdChildren.Add(NavigationInfo8);
Viewpoint9 := TViewpointNode.Create;
Viewpoint9.Description := 'Tour Views';
Viewpoint9.Position := Vector3(0, 0, 50);
Group7.FdChildren.Add(Viewpoint9);
Background10 := TBackgroundNode.Create;
Background10.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background10.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background10.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background10.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background10.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background10.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Group7.FdChildren.Add(Background10);
Group11 := TGroupNode.Create;
X3DExternalPrototype12 := TX3DExternalPrototype.Create;
X3DExternalPrototype12.X3DName := 'FlowerProto';
X3DExternalPrototype12.UrlList.Send(['../data/flowerprotofreewrl.x3d#FlowerProto', 'https://coderextreme.net/X3DJSONLD/src/main/data/flowerprotofreewrl.x3d#FlowerProto']);
FieldVal13 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
X3DExternalPrototype12.InterfaceDeclarations.Add(FieldDecl13);
FieldVal14 := TMFString.CreateUndefined(nil, True, 'fragment');
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
X3DExternalPrototype12.InterfaceDeclarations.Add(FieldDecl14);
if X3D0.BaseUrl <> '' then X3DExternalPrototype12.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype12.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype12.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
end;

procedure InitfreewrlflowersPart1;
begin
X3D0.AddPrototype(X3DExternalPrototype12);
ProtoDeclare15 := CreateEmptyPrototype('flower');
ProtoDeclare15.X3DName := 'flower';
Group17 := TGroupNode.Create;
ProtoInstance18 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype12);
if (ProtoInstance18 <> nil) and (ProtoInstance18.Field('vertex') <> nil) then (ProtoInstance18.Field('vertex') as TMFString).Send(['../shaders/freewrl_flowers_chromatic.vs']);
if (ProtoInstance18 <> nil) and (ProtoInstance18.Field('fragment') <> nil) then (ProtoInstance18.Field('fragment') as TMFString).Send(['../shaders/freewrl.fs']);
ProtoInstance18Inst := nil;
if ProtoInstance18 <> nil then
  try
    ProtoInstance18Inst := ProtoInstance18.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance18);
      ProtoInstance18Inst := nil;
    end;
  end;
if ProtoInstance18Inst <> nil then Group17.FdChildren.Add(ProtoInstance18Inst);
ProtoDeclare15.Node.FdChildren.Add(Group17);
X3D0.AddPrototype(ProtoDeclare15);
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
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
if ProtoInstance21Inst <> nil then Group11.FdChildren.Add(ProtoInstance21Inst);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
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
if ProtoInstance22Inst <> nil then Group11.FdChildren.Add(ProtoInstance22Inst);
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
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
if ProtoInstance23Inst <> nil then Group11.FdChildren.Add(ProtoInstance23Inst);
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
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
if ProtoInstance24Inst <> nil then Group11.FdChildren.Add(ProtoInstance24Inst);
ProtoInstance25 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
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
if ProtoInstance25Inst <> nil then Group11.FdChildren.Add(ProtoInstance25Inst);
ProtoInstance26 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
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
if ProtoInstance26Inst <> nil then Group11.FdChildren.Add(ProtoInstance26Inst);
Group7.FdChildren.Add(Group11);
X3D0.AddChildren([Group7]);
end;

function Createfreewrlflowers: TX3DRootNode;
begin
  EnableBlockingDownloads := True;
  InitfreewrlflowersPart0;
  InitfreewrlflowersPart1;
  Result := X3D0;
end;

begin
end.
