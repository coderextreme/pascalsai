unit sphereflowers;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createsphereflowers: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, flowerproto;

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

function CopyLinkedPrototype(const SourceRoot: TX3DRootNode; const AName: String): TX3DPrototype;
var
  I: Integer;
  CopyState: TX3DNodeDeepCopyState;
begin
  Result := nil;
  for I := 0 to SourceRoot.PrototypesCount - 1 do
    if (SourceRoot.Prototypes[I] is TX3DPrototype) and (SourceRoot.Prototypes[I].X3DName = AName) then
    begin
      CopyState := TX3DNodeDeepCopyState.Create;
      try
        Result := SourceRoot.Prototypes[I].DeepCopy(CopyState) as TX3DPrototype;
      finally
        FreeAndNil(CopyState);
      end;
      Break;
    end;
  if Result = nil then
    raise Exception.CreateFmt('Linked prototype "%s" not found', [AName]);
end;

var
  X3D0: TX3DRootNode;
  Group17: TGroupNode;
  NavigationInfo18: TNavigationInfoNode;
  Background19: TBackgroundNode;
  Group20: TGroupNode;
  LinkedRootflowerproto: TX3DRootNode;
  ProtoDeclare21: TX3DPrototype;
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
LinkedRootflowerproto := Createflowerproto;
ProtoDeclare21 := CopyLinkedPrototype(LinkedRootflowerproto, 'FlowerProto');
X3D0.AddPrototype(ProtoDeclare21);
ProtoDeclare22 := CreateEmptyPrototype('flower');
ProtoDeclare22.X3DName := 'flower';
Group24 := TGroupNode.Create;
ProtoInstance25 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare21);
if ProtoInstance25.Field('vertex') <> nil then (ProtoInstance25.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance25.Field('fragment') <> nil then (ProtoInstance25.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
end;

procedure InitsphereflowersPart1;
begin
ProtoInstance25Inst := ProtoInstance25.Instantiate;
Group24.FdChildren.Add(ProtoInstance25Inst);
ProtoDeclare22.Node.FdChildren.Add(Group24);
X3D0.AddPrototype(ProtoDeclare22);
ProtoInstance28 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance28Inst := ProtoInstance28.Instantiate;
Group20.FdChildren.Add(ProtoInstance28Inst);
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance29Inst := ProtoInstance29.Instantiate;
Group20.FdChildren.Add(ProtoInstance29Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance30Inst := ProtoInstance30.Instantiate;
Group20.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Group20.FdChildren.Add(ProtoInstance31Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance32Inst := ProtoInstance32.Instantiate;
Group20.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance33Inst := ProtoInstance33.Instantiate;
Group20.FdChildren.Add(ProtoInstance33Inst);
Group17.FdChildren.Add(Group20);
X3D0.AddChildren([Group17]);
end;

function Createsphereflowers: TX3DRootNode;
begin
  InitsphereflowersPart0;
  InitsphereflowersPart1;
  FreeAndNil(LinkedRootflowerproto);
  Result := X3D0;
end;

begin
end.
