unit x3domflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createx3domflowers: TX3DRootNode;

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
  Group15: TGroupNode;
  NavigationInfo16: TNavigationInfoNode;
  Background17: TBackgroundNode;
  Group18: TGroupNode;
  X3DExternalPrototype19: TX3DExternalPrototype;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TMFString;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TMFString;
  ProtoDeclare22: TX3DPrototype;
  Group24: TGroupNode;
  ProtoInstance25: TX3DPrototypeNode;
  ProtoInstance25Inst: TX3DNode;
  ProtoInstance28: TX3DPrototypeNode;
  ProtoInstance28Inst: TX3DNode;
  ProtoInstance29: TX3DPrototypeNode;
  ProtoInstance29Inst: TX3DNode;
  ProtoInstance30: TX3DPrototypeNode;
  ProtoInstance30Inst: TX3DNode;
  ProtoInstance31: TX3DPrototypeNode;
  ProtoInstance31Inst: TX3DNode;
  ProtoInstance32: TX3DPrototypeNode;
  ProtoInstance32Inst: TX3DNode;
  ProtoInstance33: TX3DPrototypeNode;
  ProtoInstance33Inst: TX3DNode;

procedure Initx3domflowersPart0;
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
X3D0.Meta['title'] := 'x3domflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := '5 or more prismatic flowers';
X3D0.Meta['generator'] := 'X3D-Edit, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/x3domflowers.x3d';
Group15 := TGroupNode.Create;
NavigationInfo16 := TNavigationInfoNode.Create;
Group15.FdChildren.Add(NavigationInfo16);
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background17 := TBackgroundNode.Create;
Background17.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background17.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background17.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background17.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background17.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background17.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Group15.FdChildren.Add(Background17);
Group18 := TGroupNode.Create;
X3DExternalPrototype19 := TX3DExternalPrototype.Create;
X3DExternalPrototype19.X3DName := 'FlowerProto';
X3DExternalPrototype19.UrlList.Send(['../data/flowerproto.x3d#FlowerProto', '../data/flowerproto.json#FlowerProto']);
FieldVal20 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
X3DExternalPrototype19.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TMFString.CreateUndefined(nil, True, 'fragment');
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure Initx3domflowersPart1;
begin
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
X3DExternalPrototype19.InterfaceDeclarations.Add(FieldDecl21);
if X3D0.BaseUrl <> '' then X3DExternalPrototype19.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype19.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype19.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype19);
ProtoDeclare22 := CreateEmptyPrototype('flower');
ProtoDeclare22.X3DName := 'flower';
Group24 := TGroupNode.Create;
ProtoInstance25 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype19);
if (ProtoInstance25 <> nil) and (ProtoInstance25.Field('vertex') <> nil) then (ProtoInstance25.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if (ProtoInstance25 <> nil) and (ProtoInstance25.Field('fragment') <> nil) then (ProtoInstance25.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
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
if ProtoInstance25Inst <> nil then Group24.FdChildren.Add(ProtoInstance25Inst);
ProtoDeclare22.Node.FdChildren.Add(Group24);
X3D0.AddPrototype(ProtoDeclare22);
ProtoInstance28 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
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
if ProtoInstance28Inst <> nil then Group18.FdChildren.Add(ProtoInstance28Inst);
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance29Inst := nil;
if ProtoInstance29 <> nil then
  try
    ProtoInstance29Inst := ProtoInstance29.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance29);
      ProtoInstance29Inst := nil;
    end;
  end;
if ProtoInstance29Inst <> nil then Group18.FdChildren.Add(ProtoInstance29Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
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
if ProtoInstance30Inst <> nil then Group18.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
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
if ProtoInstance31Inst <> nil then Group18.FdChildren.Add(ProtoInstance31Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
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
if ProtoInstance32Inst <> nil then Group18.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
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
if ProtoInstance33Inst <> nil then Group18.FdChildren.Add(ProtoInstance33Inst);
Group15.FdChildren.Add(Group18);
X3D0.AddChildren([Group15]);
end;

function Createx3domflowers: TX3DRootNode;
begin
  EnableBlockingDownloads := True;
  Initx3domflowersPart0;
  Initx3domflowersPart1;
  Result := X3D0;
end;

begin
end.
