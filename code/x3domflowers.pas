unit x3domflowers;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createx3domflowers: TX3DRootNode;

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
  Group15: TGroupNode;
  NavigationInfo16: TNavigationInfoNode;
  Background17: TBackgroundNode;
  Group18: TGroupNode;
  LinkedRootflowerproto: TX3DRootNode;
  ProtoDeclare19: TX3DPrototype;
  ProtoDeclare20: TX3DPrototype;
  Group22: TGroupNode;
  ProtoInstance23: TX3DPrototypeNode;
  ProtoInstance23Inst: TX3DNode;
  ProtoInstance26: TX3DPrototypeNode;
  ProtoInstance26Inst: TX3DNode;
  ProtoInstance27: TX3DPrototypeNode;
  ProtoInstance27Inst: TX3DNode;
  ProtoInstance28: TX3DPrototypeNode;
  ProtoInstance28Inst: TX3DNode;
  ProtoInstance29: TX3DPrototypeNode;
  ProtoInstance29Inst: TX3DNode;
  ProtoInstance30: TX3DPrototypeNode;
  ProtoInstance30Inst: TX3DNode;
  ProtoInstance31: TX3DPrototypeNode;
  ProtoInstance31Inst: TX3DNode;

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
LinkedRootflowerproto := Createflowerproto;
ProtoDeclare19 := CopyLinkedPrototype(LinkedRootflowerproto, 'FlowerProto');
X3D0.AddPrototype(ProtoDeclare19);
ProtoDeclare20 := CreateEmptyPrototype('flower');
ProtoDeclare20.X3DName := 'flower';
Group22 := TGroupNode.Create;
ProtoInstance23 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare19);
if ProtoInstance23.Field('vertex') <> nil then (ProtoInstance23.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance23.Field('fragment') <> nil then (ProtoInstance23.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance23Inst := ProtoInstance23.Instantiate;
end;

procedure Initx3domflowersPart1;
begin
Group22.FdChildren.Add(ProtoInstance23Inst);
ProtoDeclare20.Node.FdChildren.Add(Group22);
X3D0.AddPrototype(ProtoDeclare20);
ProtoInstance26 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
ProtoInstance26Inst := ProtoInstance26.Instantiate;
Group18.FdChildren.Add(ProtoInstance26Inst);
ProtoInstance27 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
ProtoInstance27Inst := ProtoInstance27.Instantiate;
Group18.FdChildren.Add(ProtoInstance27Inst);
ProtoInstance28 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
ProtoInstance28Inst := ProtoInstance28.Instantiate;
Group18.FdChildren.Add(ProtoInstance28Inst);
ProtoInstance29 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
ProtoInstance29Inst := ProtoInstance29.Instantiate;
Group18.FdChildren.Add(ProtoInstance29Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
ProtoInstance30Inst := ProtoInstance30.Instantiate;
Group18.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Group18.FdChildren.Add(ProtoInstance31Inst);
Group15.FdChildren.Add(Group18);
X3D0.AddChildren([Group15]);
end;

function Createx3domflowers: TX3DRootNode;
begin
  Initx3domflowersPart0;
  Initx3domflowersPart1;
  FreeAndNil(LinkedRootflowerproto);
  Result := X3D0;
end;

begin
end.
