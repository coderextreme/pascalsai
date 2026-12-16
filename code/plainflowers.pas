unit plainflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createplainflowers: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, CastleDownload;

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
  X3DExternalPrototype7: TX3DExternalPrototype;
  FieldDecl8: TX3DInterfaceDeclaration;
  FieldVal8: TMFString;
  FieldDecl9: TX3DInterfaceDeclaration;
  FieldVal9: TMFString;
  ProtoDeclare10: TX3DPrototype;
  Group13: TGroupNode;
  ProtoInstance14: TX3DPrototypeNode;
  ProtoInstance14Inst: TX3DNode;
  NavigationInfo17: TNavigationInfoNode;
  Background18: TBackgroundNode;
  Group19: TGroupNode;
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
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'plainflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := '5 or more prismatic flowers';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group6 := TGroupNode.Create;
X3DExternalPrototype7 := TX3DExternalPrototype.Create;
X3DExternalPrototype7.X3DName := 'FlowerProto';
X3DExternalPrototype7.UrlList.Send(['../data/flowerproto.x3d#FlowerProto']);
FieldVal8 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl8 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl8.FieldOrEvent := FieldVal8;
FieldVal8.ParentInterfaceDeclaration := FieldDecl8;
X3DExternalPrototype7.InterfaceDeclarations.Add(FieldDecl8);
FieldVal9 := TMFString.CreateUndefined(nil, True, 'fragment');
FieldDecl9 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl9.FieldOrEvent := FieldVal9;
FieldVal9.ParentInterfaceDeclaration := FieldDecl9;
X3DExternalPrototype7.InterfaceDeclarations.Add(FieldDecl9);
if X3D0.BaseUrl <> '' then X3DExternalPrototype7.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype7.BaseUrl := 'castle-data:/';
X3DExternalPrototype7.LoadReferenced(X3D0.ForceVersion);
X3D0.AddPrototype(X3DExternalPrototype7);
ProtoDeclare10 := CreateEmptyPrototype('flower');
ProtoDeclare10.X3DName := 'flower';
Group13 := TGroupNode.Create;
ProtoInstance14 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype7);
if ProtoInstance14.Field('vertex') <> nil then (ProtoInstance14.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance14.Field('fragment') <> nil then (ProtoInstance14.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance14Inst := ProtoInstance14.Instantiate;
Group13.FdChildren.Add(ProtoInstance14Inst);
ProtoDeclare10.Node.FdChildren.Add(Group13);
X3D0.AddPrototype(ProtoDeclare10);
NavigationInfo17 := TNavigationInfoNode.Create;
Group6.FdChildren.Add(NavigationInfo17);
Background18 := TBackgroundNode.Create;
Background18.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background18.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
end;

procedure InitplainflowersPart1;
begin
Background18.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background18.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background18.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background18.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group6.FdChildren.Add(Background18);
Group19 := TGroupNode.Create;
ProtoInstance20 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance20Inst := ProtoInstance20.Instantiate;
Group19.FdChildren.Add(ProtoInstance20Inst);
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance21Inst := ProtoInstance21.Instantiate;
Group19.FdChildren.Add(ProtoInstance21Inst);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
Group19.FdChildren.Add(ProtoInstance22Inst);
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance23Inst := ProtoInstance23.Instantiate;
Group19.FdChildren.Add(ProtoInstance23Inst);
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance24Inst := ProtoInstance24.Instantiate;
Group19.FdChildren.Add(ProtoInstance24Inst);
ProtoInstance25 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance25Inst := ProtoInstance25.Instantiate;
Group19.FdChildren.Add(ProtoInstance25Inst);
Group6.FdChildren.Add(Group19);
X3D0.AddChildren([Group6]);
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
