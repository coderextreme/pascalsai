unit sphereflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createsphereflowers: TX3DRootNode;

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
  Group15: TGroupNode;
  X3DExternalPrototype16: TX3DExternalPrototype;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TMFString;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TMFString;
  ProtoDeclare19: TX3DPrototype;
  Group22: TGroupNode;
  ProtoInstance23: TX3DPrototypeNode;
  ProtoInstance23Inst: TX3DNode;
  NavigationInfo26: TNavigationInfoNode;
  Background27: TBackgroundNode;
  Group28: TGroupNode;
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
  ProtoInstance34: TX3DPrototypeNode;
  ProtoInstance34Inst: TX3DNode;

procedure InitsphereflowersPart0;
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
X3D0.Meta['title'] := 'sphereflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := 'Jan 17 2022';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:09:13 GMT';
X3D0.Meta['description'] := '5 or more prismatic flowers';
Group15 := TGroupNode.Create;
X3DExternalPrototype16 := TX3DExternalPrototype.Create;
X3DExternalPrototype16.X3DName := 'FlowerProto';
X3DExternalPrototype16.UrlList.Send(['../data/flowerproto.x3d#FlowerProto', 'https://coderextreme.net/X3DJSONLD/src/main/data/flowerproto.x3d#FlowerProto']);
FieldVal17 := TMFString.CreateUndefined(nil, True, 'vertex');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TMFString.CreateUndefined(nil, True, 'fragment');
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl18);
if X3D0.BaseUrl <> '' then X3DExternalPrototype16.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype16.BaseUrl := 'castle-data:/';
X3DExternalPrototype16.LoadReferenced(X3D0.ForceVersion);
X3D0.AddPrototype(X3DExternalPrototype16);
ProtoDeclare19 := CreateEmptyPrototype('flower');
ProtoDeclare19.X3DName := 'flower';
Group22 := TGroupNode.Create;
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype16);
if ProtoInstance23.Field('vertex') <> nil then (ProtoInstance23.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance23.Field('fragment') <> nil then (ProtoInstance23.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
end;

procedure InitsphereflowersPart1;
begin
ProtoInstance23Inst := ProtoInstance23.Instantiate;
Group22.FdChildren.Add(ProtoInstance23Inst);
ProtoDeclare19.Node.FdChildren.Add(Group22);
X3D0.AddPrototype(ProtoDeclare19);
NavigationInfo26 := TNavigationInfoNode.Create;
Group15.FdChildren.Add(NavigationInfo26);
Background27 := TBackgroundNode.Create;
Background27.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background27.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background27.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background27.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background27.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background27.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group15.FdChildren.Add(Background27);
Group28 := TGroupNode.Create;
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance29Inst := ProtoInstance29.Instantiate;
Group28.FdChildren.Add(ProtoInstance29Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance30Inst := ProtoInstance30.Instantiate;
Group28.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Group28.FdChildren.Add(ProtoInstance31Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance32Inst := ProtoInstance32.Instantiate;
Group28.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance33Inst := ProtoInstance33.Instantiate;
Group28.FdChildren.Add(ProtoInstance33Inst);
ProtoInstance34 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
ProtoInstance34Inst := ProtoInstance34.Instantiate;
Group28.FdChildren.Add(ProtoInstance34Inst);
Group15.FdChildren.Add(Group28);
X3D0.AddChildren([Group15]);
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
