unit freewrlflowers;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createfreewrlflowers: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, flowerprotofreewrl;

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
  Group7: TGroupNode;
  NavigationInfo8: TNavigationInfoNode;
  Viewpoint9: TViewpointNode;
  Background10: TBackgroundNode;
  Group11: TGroupNode;
  LinkedRootflowerprotofreewrl: TX3DRootNode;
  ProtoDeclare12: TX3DPrototype;
  ProtoDeclare13: TX3DPrototype;
  Group15: TGroupNode;
  ProtoInstance16: TX3DPrototypeNode;
  ProtoInstance16Inst: TX3DNode;
  ProtoInstance19: TX3DPrototypeNode;
  ProtoInstance19Inst: TX3DNode;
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
LinkedRootflowerprotofreewrl := Createflowerprotofreewrl;
ProtoDeclare12 := CopyLinkedPrototype(LinkedRootflowerprotofreewrl, 'FlowerProto');
X3D0.AddPrototype(ProtoDeclare12);
ProtoDeclare13 := CreateEmptyPrototype('flower');
ProtoDeclare13.X3DName := 'flower';
Group15 := TGroupNode.Create;
ProtoInstance16 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
if ProtoInstance16.Field('vertex') <> nil then (ProtoInstance16.Field('vertex') as TMFString).Send(['../shaders/freewrl_flowers_chromatic.vs']);
if ProtoInstance16.Field('fragment') <> nil then (ProtoInstance16.Field('fragment') as TMFString).Send(['../shaders/freewrl.fs']);
ProtoInstance16Inst := ProtoInstance16.Instantiate;
Group15.FdChildren.Add(ProtoInstance16Inst);
ProtoDeclare13.Node.FdChildren.Add(Group15);
X3D0.AddPrototype(ProtoDeclare13);
ProtoInstance19 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
ProtoInstance19Inst := ProtoInstance19.Instantiate;
end;

procedure InitfreewrlflowersPart1;
begin
Group11.FdChildren.Add(ProtoInstance19Inst);
ProtoInstance20 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
ProtoInstance20Inst := ProtoInstance20.Instantiate;
Group11.FdChildren.Add(ProtoInstance20Inst);
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
ProtoInstance21Inst := ProtoInstance21.Instantiate;
Group11.FdChildren.Add(ProtoInstance21Inst);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
Group11.FdChildren.Add(ProtoInstance22Inst);
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
ProtoInstance23Inst := ProtoInstance23.Instantiate;
Group11.FdChildren.Add(ProtoInstance23Inst);
ProtoInstance24 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
ProtoInstance24Inst := ProtoInstance24.Instantiate;
Group11.FdChildren.Add(ProtoInstance24Inst);
Group7.FdChildren.Add(Group11);
X3D0.AddChildren([Group7]);
end;

function Createfreewrlflowers: TX3DRootNode;
begin
  InitfreewrlflowersPart0;
  InitfreewrlflowersPart1;
  FreeAndNil(LinkedRootflowerprotofreewrl);
  Result := X3D0;
end;

begin
end.
