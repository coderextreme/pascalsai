unit sphereflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createsphereflowers: TX3DRootNode;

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
  Group17: TGroupNode;
  NavigationInfo18: TNavigationInfoNode;
  Background19: TBackgroundNode;
  Group20: TGroupNode;
  X3DExternalPrototype21: TX3DExternalPrototype;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TMFString;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TMFString;
  ProtoDeclare24: TX3DPrototype;
  Group26: TGroupNode;
  ProtoInstance27: TX3DPrototypeNode;
  ProtoInstance27Inst: TX3DNode;
  ProtoInstance30: TX3DPrototypeNode;
  ProtoInstance30Inst: TX3DNode;
  ProtoInstance31: TX3DPrototypeNode;
  ProtoInstance31Inst: TX3DNode;
  ProtoInstance32: TX3DPrototypeNode;
  ProtoInstance32Inst: TX3DNode;
  ProtoInstance33: TX3DPrototypeNode;
  ProtoInstance33Inst: TX3DNode;
  ProtoInstance34: TX3DPrototypeNode;
  ProtoInstance34Inst: TX3DNode;
  ProtoInstance35: TX3DPrototypeNode;
  ProtoInstance35Inst: TX3DNode;

procedure InitsphereflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'sphereflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := 'Jan 17 2022';
X3D0.Meta['modified'] := 'Sep 3 2023';
X3D0.Meta['description'] := '5 or more prismatic flowers';
X3D0.Meta['generator'] := 'X3D-Edit, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/sphereflowers.x3d';
Group17 := TGroupNode.Create;
NavigationInfo18 := TNavigationInfoNode.Create;
Group17.FdChildren.Add(NavigationInfo18);
Background19 := TBackgroundNode.Create;
Background19.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background19.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background19.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background19.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background19.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background19.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Group17.FdChildren.Add(Background19);
Group20 := TGroupNode.Create;
X3DExternalPrototype21 := TX3DExternalPrototype.Create;
X3DExternalPrototype21.X3DName := 'FlowerProto';
X3DExternalPrototype21.UrlList.Send(['../data/flowerproto.x3d#FlowerProto', 'https://coderextreme.net/X3DJSONLD/src/main/data/flowerproto.x3d#FlowerProto']);
FieldVal22 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
X3DExternalPrototype21.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TMFString.CreateUndefined(nil, True, 'fragment');
end;

procedure InitsphereflowersPart1;
begin
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
X3DExternalPrototype21.InterfaceDeclarations.Add(FieldDecl23);
if X3D0.BaseUrl <> '' then X3DExternalPrototype21.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype21.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype21.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype21);
ProtoDeclare24 := CreateEmptyPrototype('flower');
ProtoDeclare24.X3DName := 'flower';
Group26 := TGroupNode.Create;
ProtoInstance27 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype21);
if (ProtoInstance27 <> nil) and (ProtoInstance27.Field('vertex') <> nil) then (ProtoInstance27.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if (ProtoInstance27 <> nil) and (ProtoInstance27.Field('fragment') <> nil) then (ProtoInstance27.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance27Inst := nil;
if ProtoInstance27 <> nil then
  try
    ProtoInstance27Inst := ProtoInstance27.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance27);
      ProtoInstance27Inst := nil;
    end;
  end;
if ProtoInstance27Inst <> nil then Group26.FdChildren.Add(ProtoInstance27Inst);
ProtoDeclare24.Node.FdChildren.Add(Group26);
X3D0.AddPrototype(ProtoDeclare24);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
ProtoInstance30Inst := nil;
if ProtoInstance30 <> nil then
  try
    ProtoInstance30Inst := ProtoInstance30.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance30);
      ProtoInstance30Inst := nil;
    end;
  end;
if ProtoInstance30Inst <> nil then Group20.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
ProtoInstance31Inst := nil;
if ProtoInstance31 <> nil then
  try
    ProtoInstance31Inst := ProtoInstance31.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance31);
      ProtoInstance31Inst := nil;
    end;
  end;
if ProtoInstance31Inst <> nil then Group20.FdChildren.Add(ProtoInstance31Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
ProtoInstance32Inst := nil;
if ProtoInstance32 <> nil then
  try
    ProtoInstance32Inst := ProtoInstance32.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance32);
      ProtoInstance32Inst := nil;
    end;
  end;
if ProtoInstance32Inst <> nil then Group20.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
ProtoInstance33Inst := nil;
if ProtoInstance33 <> nil then
  try
    ProtoInstance33Inst := ProtoInstance33.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance33);
      ProtoInstance33Inst := nil;
    end;
  end;
if ProtoInstance33Inst <> nil then Group20.FdChildren.Add(ProtoInstance33Inst);
ProtoInstance34 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
ProtoInstance34Inst := nil;
if ProtoInstance34 <> nil then
  try
    ProtoInstance34Inst := ProtoInstance34.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance34);
      ProtoInstance34Inst := nil;
    end;
  end;
if ProtoInstance34Inst <> nil then Group20.FdChildren.Add(ProtoInstance34Inst);
ProtoInstance35 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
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
if ProtoInstance35Inst <> nil then Group20.FdChildren.Add(ProtoInstance35Inst);
Group17.FdChildren.Add(Group20);
X3D0.AddChildren([Group17]);
end;

function Createsphereflowers: TX3DRootNode;
begin
  EnableBlockingDownloads := True;
  InitsphereflowersPart0;
  InitsphereflowersPart1;
  Result := X3D0;
end;

begin
end.
