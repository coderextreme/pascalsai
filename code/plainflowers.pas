unit plainflowers;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createplainflowers: TX3DRootNode;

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
  Group7: TGroupNode;
  NavigationInfo8: TNavigationInfoNode;
  Background9: TBackgroundNode;
  Group10: TGroupNode;
  LinkedRootflowerproto: TX3DRootNode;
  ProtoDeclare11: TX3DPrototype;
  ProtoDeclare12: TX3DPrototype;
  Group14: TGroupNode;
  ProtoInstance15: TX3DPrototypeNode;
  ProtoInstance15Inst: TX3DNode;
  ProtoInstance18: TX3DPrototypeNode;
  ProtoInstance18Inst: TX3DNode;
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
LinkedRootflowerproto := Createflowerproto;
ProtoDeclare11 := CopyLinkedPrototype(LinkedRootflowerproto, 'FlowerProto');
X3D0.AddPrototype(ProtoDeclare11);
ProtoDeclare12 := CreateEmptyPrototype('flower');
ProtoDeclare12.X3DName := 'flower';
Group14 := TGroupNode.Create;
ProtoInstance15 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare11);
if ProtoInstance15.Field('vertex') <> nil then (ProtoInstance15.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance15.Field('fragment') <> nil then (ProtoInstance15.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance15Inst := ProtoInstance15.Instantiate;
Group14.FdChildren.Add(ProtoInstance15Inst);
ProtoDeclare12.Node.FdChildren.Add(Group14);
X3D0.AddPrototype(ProtoDeclare12);
ProtoInstance18 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance18Inst := ProtoInstance18.Instantiate;
Group10.FdChildren.Add(ProtoInstance18Inst);
ProtoInstance19 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance19Inst := ProtoInstance19.Instantiate;
Group10.FdChildren.Add(ProtoInstance19Inst);
end;

procedure InitplainflowersPart1;
begin
ProtoInstance20 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance20Inst := ProtoInstance20.Instantiate;
Group10.FdChildren.Add(ProtoInstance20Inst);
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance21Inst := ProtoInstance21.Instantiate;
Group10.FdChildren.Add(ProtoInstance21Inst);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
Group10.FdChildren.Add(ProtoInstance22Inst);
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance23Inst := ProtoInstance23.Instantiate;
Group10.FdChildren.Add(ProtoInstance23Inst);
Group7.FdChildren.Add(Group10);
X3D0.AddChildren([Group7]);
end;

function Createplainflowers: TX3DRootNode;
begin
  InitplainflowersPart0;
  InitplainflowersPart1;
  FreeAndNil(LinkedRootflowerproto);
  Result := X3D0;
end;

begin
end.
