unit x3domflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createx3domflowers: TX3DRootNode;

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
  Group14: TGroupNode;
  X3DExternalPrototype15: TX3DExternalPrototype;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TMFString;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TMFString;
  ProtoDeclare18: TX3DPrototype;
  Group21: TGroupNode;
  ProtoInstance22: TX3DPrototypeNode;
  ProtoInstance22Inst: TX3DNode;
  NavigationInfo25: TNavigationInfoNode;
  Background26: TBackgroundNode;
  Group27: TGroupNode;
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
X3D0.ForceVersion.Minor := 1;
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
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group14 := TGroupNode.Create;
X3DExternalPrototype15 := TX3DExternalPrototype.Create;
X3DExternalPrototype15.X3DName := 'FlowerProto';
X3DExternalPrototype15.UrlList.Send(['../data/flowerproto.x3dj#FlowerProto', '../data/flowerproto.json#FlowerProto']);
FieldVal16 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
X3DExternalPrototype15.InterfaceDeclarations.Add(FieldDecl16);
FieldVal17 := TMFString.CreateUndefined(nil, True, 'fragment');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
X3DExternalPrototype15.InterfaceDeclarations.Add(FieldDecl17);
if X3D0.BaseUrl <> '' then X3DExternalPrototype15.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype15.BaseUrl := 'castle-data:/';
X3DExternalPrototype15.LoadReferenced(X3D0.ForceVersion);
X3D0.AddPrototype(X3DExternalPrototype15);
ProtoDeclare18 := CreateEmptyPrototype('flower');
ProtoDeclare18.X3DName := 'flower';
Group21 := TGroupNode.Create;
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype15);
if ProtoInstance22.Field('vertex') <> nil then (ProtoInstance22.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance22.Field('fragment') <> nil then (ProtoInstance22.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
end;

procedure Initx3domflowersPart1;
begin
Group21.FdChildren.Add(ProtoInstance22Inst);
ProtoDeclare18.Node.FdChildren.Add(Group21);
X3D0.AddPrototype(ProtoDeclare18);
NavigationInfo25 := TNavigationInfoNode.Create;
Group14.FdChildren.Add(NavigationInfo25);
Background26 := TBackgroundNode.Create;
Background26.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background26.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background26.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background26.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background26.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background26.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group14.FdChildren.Add(Background26);
Group27 := TGroupNode.Create;
ProtoInstance28 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance28Inst := ProtoInstance28.Instantiate;
Group27.FdChildren.Add(ProtoInstance28Inst);
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance29Inst := ProtoInstance29.Instantiate;
Group27.FdChildren.Add(ProtoInstance29Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance30Inst := ProtoInstance30.Instantiate;
Group27.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Group27.FdChildren.Add(ProtoInstance31Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance32Inst := ProtoInstance32.Instantiate;
Group27.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare18);
ProtoInstance33Inst := ProtoInstance33.Instantiate;
Group27.FdChildren.Add(ProtoInstance33Inst);
Group14.FdChildren.Add(Group27);
X3D0.AddChildren([Group14]);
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
