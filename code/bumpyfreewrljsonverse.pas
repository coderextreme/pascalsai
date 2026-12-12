unit bumpyfreewrljsonverse;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createbumpyfreewrljsonverse: TX3DRootNode;
procedure RegisterbumpyfreewrljsonverseScripts(const Scene: TCastleSceneCore);
procedure DetachbumpyfreewrljsonverseScripts;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleRenderOptions;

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

type
  TScript51Script_MFStringArray = array of String;
  TScript51Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    Fshader: TX3DNode;
    FField_shader: TSFNode;
    FBack_shader: TSFNode;
    FDirty_shader: Boolean;
    FprotoValue_changed: Single;
    FEvent_protoValue_changed: TX3DEvent;
    FBack_protoValue_changed: TSFFloat;
    FDirty_protoValue_changed: Boolean;
    FprotoText_changed: TScript51Script_MFStringArray;
    FEvent_protoText_changed: TX3DEvent;
    FBack_protoText_changed: TMFString;
    FDirty_protoText_changed: Boolean;
    FScene: TCastleSceneCore;
    FNamedKeys: array of String;
    FNamedNodes: array of TX3DNode;
    procedure FlushOutputs(const Time: TX3DTime);
    function X3DGetNamedNode(const AName: String): TX3DNode;
    function GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat; const AField_protoParameterName: TSFString; const AField_shader: TSFNode; const AEvent_protoValue_changed: TX3DEvent; const AEvent_protoText_changed: TX3DEvent);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript51Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript127Script_MFVec3Array = array of TVector3;
  TScript127Script_MFInt32Array = array of Int32;
  TScript127Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fcoordinates: TScript127Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript127Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fa: Single;
    FField_a: TSFFloat;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    Fb: Single;
    FField_b: TSFFloat;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    Fc: Single;
    FField_c: TSFFloat;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    Fd: Single;
    FField_d: TSFFloat;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AEvent_coordIndexes: TX3DEvent; const AField_a: TSFFloat; const AField_b: TSFFloat; const AField_c: TSFFloat; const AField_d: TSFFloat; const AField_pdelta: TSFFloat; const AField_tdelta: TSFFloat);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript127Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TbumpyfreewrljsonverseScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group28: TGroupNode;
  ProtoDeclare29: TX3DPrototype;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TSFVec3f;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFVec3f;
  FieldDecl33: TX3DInterfaceDeclaration;
  FieldVal33: TSFVec3f;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TMFString;
  FieldDecl35: TX3DInterfaceDeclaration;
  FieldVal35: TSFFloat;
  FieldDecl36: TX3DInterfaceDeclaration;
  FieldVal36: TSFString;
  FieldDecl37: TX3DInterfaceDeclaration;
  FieldVal37: TSFNode;
  Group39: TGroupNode;
  Transform40: TTransformNode;
  Transform41: TTransformNode;
  PlaneSensor42: TPlaneSensorNode;
  Transform43: TTransformNode;
  TouchSensor44: TTouchSensorNode;
  Transform45: TTransformNode;
  Shape46: TShapeNode;
  Appearance47: TAppearanceNode;
  Material48: TMaterialNode;
  Text49: TTextNode;
  FontStyle50: TFontStyleNode;
  Script51: TScriptNode;
  FieldVal52: TSFFloat;
  FieldVal53: TSFString;
  FieldVal54: TSFNode;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  CompiledScript51List: array of TScript51Script;
  NavigationInfo61: TNavigationInfoNode;
  DirectionalLight62: TDirectionalLightNode;
  DirectionalLight63: TDirectionalLightNode;
  Viewpoint64: TViewpointNode;
  LayerSet65: TLayerSetNode;
  Layer66: TLayerNode;
  Group67: TGroupNode;
  Transform68: TTransformNode;
  Shape69: TShapeNode;
  Appearance70: TAppearanceNode;
  Material71: TMaterialNode;
  Cylinder72: TCylinderNode;
  Transform73: TTransformNode;
  Shape74: TShapeNode;
  Appearance75: TAppearanceNode;
  Cone77: TConeNode;
  Transform78: TTransformNode;
  Shape79: TShapeNode;
  Appearance80: TAppearanceNode;
  Material81: TMaterialNode;
  Transform83: TTransformNode;
  Shape84: TShapeNode;
  Appearance85: TAppearanceNode;
  Transform88: TTransformNode;
  Shape89: TShapeNode;
  Appearance90: TAppearanceNode;
  Material91: TMaterialNode;
  Transform93: TTransformNode;
  Shape94: TShapeNode;
  Appearance95: TAppearanceNode;
  Transform98: TTransformNode;
  Background99: TBackgroundNode;
  Transform100: TTransformNode;
  Shape101: TShapeNode;
  Appearance102: TAppearanceNode;
  Material103: TMaterialNode;
  ComposedCubeMapTexture104: TComposedCubeMapTextureNode;
  ImageTexture105: TImageTextureNode;
  ImageTexture106: TImageTextureNode;
  ImageTexture107: TImageTextureNode;
  ImageTexture108: TImageTextureNode;
  ImageTexture109: TImageTextureNode;
  ImageTexture110: TImageTextureNode;
  ComposedShader111: TComposedShaderNode;
  ShaderPart112: TShaderPartNode;
  ShaderPart113: TShaderPartNode;
  FieldVal114: TX3DEvent;
  FieldVal115: TX3DEvent;
  FieldVal116: TX3DEvent;
  FieldVal117: TX3DEvent;
  FieldVal118: TX3DEvent;
  FieldVal119: TSFFloat;
  FieldVal120: TSFFloat;
  FieldVal121: TSFFloat;
  FieldVal122: TSFFloat;
  FieldVal123: TSFFloat;
  FieldVal124: TSFFloat;
  IndexedFaceSet125: TIndexedFaceSetNode;
  Coordinate126: TCoordinateNode;
  Script127: TScriptNode;
  FieldVal128: TMFVec3f;
  FieldVal129: TX3DEvent;
  FieldVal130: TSFFloat;
  FieldVal131: TSFFloat;
  FieldVal132: TSFFloat;
  FieldVal133: TSFFloat;
  FieldVal134: TSFFloat;
  FieldVal135: TSFFloat;
  CompiledScript127List: array of TScript127Script;
  DISEntityManager136: TDISEntityManagerNode;
  DISEntityTypeMapping137: TDISEntityTypeMappingNode;
  DISEntityTypeMapping138: TDISEntityTypeMappingNode;
  DISEntityTypeMapping139: TDISEntityTypeMappingNode;
  DISEntityTypeMapping140: TDISEntityTypeMappingNode;
  Collision141: TCollisionNode;
  Group142: TGroupNode;
  LayoutLayer143: TLayoutLayerNode;
  Layout144: TLayoutNode;
  Viewport145: TViewportNode;
  Transform146: TTransformNode;
  Shape147: TShapeNode;
  Appearance148: TAppearanceNode;
  Material149: TMaterialNode;
  Box150: TBoxNode;
  Transform151: TTransformNode;
  Transform152: TTransformNode;
  Shape153: TShapeNode;
  Appearance154: TAppearanceNode;
  Material155: TMaterialNode;
  Text156: TTextNode;
  FontStyle157: TFontStyleNode;
  ProtoInstance158: TX3DPrototypeNode;
  ProtoInstance158Inst: TX3DNode;
  ProtoInstance161: TX3DPrototypeNode;
  ProtoInstance161Inst: TX3DNode;
  ProtoInstance167: TX3DPrototypeNode;
  ProtoInstance167Inst: TX3DNode;
  ProtoInstance174: TX3DPrototypeNode;
  ProtoInstance174Inst: TX3DNode;
  ProtoInstance181: TX3DPrototypeNode;
  ProtoInstance181Inst: TX3DNode;
  ProtoInstance188: TX3DPrototypeNode;
  ProtoInstance188Inst: TX3DNode;

constructor TScript51Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat; const AField_protoParameterName: TSFString; const AField_shader: TSFNode; const AEvent_protoValue_changed: TX3DEvent; const AEvent_protoText_changed: TX3DEvent);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FprotoScale := 0.0;
  FField_protoScale := nil;
  FBack_protoScale := TSFFloat.Create(nil, False, 'protoScale', 0.0);
  FDirty_protoScale := False;
  FprotoParameterName := '';
  FField_protoParameterName := nil;
  FBack_protoParameterName := TSFString.Create(nil, False, 'protoParameterName', '');
  FDirty_protoParameterName := False;
  Fshader := nil;
  FField_shader := nil;
  FBack_shader := TSFNode.CreateUndefined(nil, False, 'shader');
  FDirty_shader := False;
  FprotoValue_changed := 0.0;
  FEvent_protoValue_changed := nil;
  FBack_protoValue_changed := TSFFloat.Create(nil, False, 'protoValue_changed', 0.0);
  FDirty_protoValue_changed := False;
  FprotoText_changed := nil;
  FEvent_protoText_changed := nil;
  FBack_protoText_changed := TMFString.CreateUndefined(nil, False, 'protoText_changed');
  FDirty_protoText_changed := False;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
  FField_protoParameterName := AField_protoParameterName;
  if AField_protoParameterName <> nil then FprotoParameterName := AField_protoParameterName.Value;
  FField_shader := AField_shader;
  if AField_shader <> nil then Fshader := AField_shader.Value;
  FEvent_protoValue_changed := AEvent_protoValue_changed;
  FEvent_protoText_changed := AEvent_protoText_changed;
end;

class function TScript51Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript51Script;
begin
  Result := TScript51Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.AnyEvent('protoValue_changed'), AScriptNode.AnyEvent('protoText_changed'));
end;

destructor TScript51Script.Destroy;
begin
  FreeAndNil(FBack_protoScale);
  FreeAndNil(FBack_protoParameterName);
  FreeAndNil(FBack_shader);
  FreeAndNil(FBack_protoValue_changed);
  FreeAndNil(FBack_protoText_changed);
  inherited Destroy;
end;

procedure TScript51Script.Detach;
begin
end;

procedure TScript51Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_protoScale then
  begin
    FDirty_protoScale := False;
    if FField_protoScale <> nil then
    begin
      FField_protoScale.Value := FprotoScale;
      FBack_protoScale.Value := FprotoScale;
      if (FField_protoScale.ParentNode is TX3DNode) and (TX3DNode(FField_protoScale.ParentNode).Scene <> nil) then
        FField_protoScale.EventOut.Send(FBack_protoScale, TX3DNode(FField_protoScale.ParentNode).Scene.NextEventTime)
      else
        FField_protoScale.EventOut.Send(FBack_protoScale, Time);
    end;
  end;
  if FDirty_protoParameterName then
  begin
    FDirty_protoParameterName := False;
    if FField_protoParameterName <> nil then
    begin
      FField_protoParameterName.Value := FprotoParameterName;
      FBack_protoParameterName.Value := FprotoParameterName;
      if (FField_protoParameterName.ParentNode is TX3DNode) and (TX3DNode(FField_protoParameterName.ParentNode).Scene <> nil) then
        FField_protoParameterName.EventOut.Send(FBack_protoParameterName, TX3DNode(FField_protoParameterName.ParentNode).Scene.NextEventTime)
      else
        FField_protoParameterName.EventOut.Send(FBack_protoParameterName, Time);
    end;
  end;
  if FDirty_shader then
  begin
    FDirty_shader := False;
    if FField_shader <> nil then
    begin
      FField_shader.Value := Fshader;
      FBack_shader.Value := Fshader;
      if (FField_shader.ParentNode is TX3DNode) and (TX3DNode(FField_shader.ParentNode).Scene <> nil) then
        FField_shader.EventOut.Send(FBack_shader, TX3DNode(FField_shader.ParentNode).Scene.NextEventTime)
      else
        FField_shader.EventOut.Send(FBack_shader, Time);
    end;
  end;
  if FDirty_protoValue_changed then
  begin
    FDirty_protoValue_changed := False;
    if FEvent_protoValue_changed <> nil then
    begin
      FBack_protoValue_changed.Value := FprotoValue_changed;
      FEvent_protoValue_changed.Send(FBack_protoValue_changed, Time);
    end;
  end;
  if FDirty_protoText_changed then
  begin
    FDirty_protoText_changed := False;
    if FEvent_protoText_changed <> nil then
    begin
      FBack_protoText_changed.Items.Clear;
      for _i := 0 to High(FprotoText_changed) do
        FBack_protoText_changed.Items.Add(FprotoText_changed[_i]);
      FEvent_protoText_changed.Send(FBack_protoText_changed, Time);
    end;
  end;
end;

function TScript51Script.X3DGetNamedNode(const AName: String): TX3DNode;
var
  _i: Integer;
begin
  Result := nil;
  for _i := 0 to High(FNamedKeys) do
    if FNamedKeys[_i] = AName then Exit(FNamedNodes[_i]);
  if (FScene <> nil) and (FScene.RootNode <> nil) then
    Result := FScene.RootNode.FindNode(AName);
  { JS getNamedNode throws when the name is unknown; scripts rely on try/catch around it }
  if Result = nil then
    raise Exception.Create('getNamedNode: no node named ' + AName);
end;

function TScript51Script.GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := 0.0;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFFloat) and (Idx >= 0) and (Idx < TMFFloat(FOE).Items.Count) then
    Result := TMFFloat(FOE).Items[Idx];
end;

procedure TScript51Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
begin
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(EventName);
  if (FOE is TX3DField) and TX3DField(FOE).Exposed then
    E := TX3DField(FOE).EventIn
  else if FOE is TX3DEvent then
    E := TX3DEvent(FOE)
  else
    Exit;
  if E is TSFVec3fEvent then
    TSFVec3fEvent(E).Send(Val, Time)
  else if E is TSFColorEvent then
    TSFColorEvent(E).Send(Val, Time);
end;

procedure TScript51Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  FScene := Scene;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript51Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  orientation: Single;
  ps: TX3DNode;
  t: TX3DNode;
  txt: TX3DNode;
  stringField: Single;
  L_label: String;
begin
  'use strict';
  FprotoValue_changed := (Value as TSFVec3f).Value.X * FprotoScale;
  FDirty_protoValue_changed := True;
  FprotoText_changed := [FprotoParameterName + '=' + FloatToStr(FprotoValue_changed)];
  FDirty_protoText_changed := True;
  orientation := (Value as TSFVec3f).Value.X;
  ps := X3DGetNamedNode('protoSensor');
  t := X3DGetNamedNode('protoTransform');
  txt := X3DGetNamedNode('protoText');
  if ((Fshader) <> nil) then
  begin
    Fshader.getField(FprotoParameterName).setValue(orientation * FprotoScale);
  end;
  if ((txt) <> nil) then
  begin
    stringField := txt.getField('string');
    L_label := FprotoParameterName;
    stringField.setValue([L_label + '=' + FloatToStr(orientation * FprotoScale)]);
  end;
  if ((ps) <> nil) then
  begin
    SendNodeVec3(ps, 'offset', Vector3(orientation, GetNodeMFFloatItem(ps, 'offset', 1), GetNodeMFFloatItem(ps, 'offset', 2)), Time);
  end;
  if ((t) <> nil) then
  begin
    SendNodeVec3(t, 'translation', Vector3(orientation, GetNodeMFFloatItem(t, 'translation', 1), GetNodeMFFloatItem(t, 'translation', 2)), Time);
  end;
  FlushOutputs(Time);
end;

constructor TScript127Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AEvent_coordIndexes: TX3DEvent; const AField_a: TSFFloat; const AField_b: TSFFloat; const AField_c: TSFFloat; const AField_d: TSFFloat; const AField_pdelta: TSFFloat; const AField_tdelta: TSFFloat);
var
  _i: Integer;
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fcoordinates := nil;
  FField_coordinates := nil;
  FBack_coordinates := TMFVec3f.CreateUndefined(nil, False, 'coordinates');
  FDirty_coordinates := False;
  FcoordIndexes := nil;
  FEvent_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fa := 0.0;
  FField_a := nil;
  FBack_a := TSFFloat.Create(nil, False, 'a', 0.0);
  FDirty_a := False;
  Fb := 0.0;
  FField_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  Fc := 0.0;
  FField_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  Fd := 0.0;
  FField_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
  FEvent_coordIndexes := AEvent_coordIndexes;
  FField_a := AField_a;
  if AField_a <> nil then Fa := AField_a.Value;
  FField_b := AField_b;
  if AField_b <> nil then Fb := AField_b.Value;
  FField_c := AField_c;
  if AField_c <> nil then Fc := AField_c.Value;
  FField_d := AField_d;
  if AField_d <> nil then Fd := AField_d.Value;
  FField_pdelta := AField_pdelta;
  if AField_pdelta <> nil then Fpdelta := AField_pdelta.Value;
  FField_tdelta := AField_tdelta;
  if AField_tdelta <> nil then Ftdelta := AField_tdelta.Value;
end;

class function TScript127Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript127Script;
begin
  Result := TScript127Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat);
end;

destructor TScript127Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_a);
  FreeAndNil(FBack_b);
  FreeAndNil(FBack_c);
  FreeAndNil(FBack_d);
  FreeAndNil(FBack_pdelta);
  FreeAndNil(FBack_tdelta);
  inherited Destroy;
end;

procedure TScript127Script.Detach;
begin
end;

procedure TScript127Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_coordinates then
  begin
    FDirty_coordinates := False;
    if FField_coordinates <> nil then
    begin
      FField_coordinates.Items.Clear;
      FBack_coordinates.Items.Clear;
      for _i := 0 to High(Fcoordinates) do
      begin
        FField_coordinates.Items.Add(Fcoordinates[_i]);
        FBack_coordinates.Items.Add(Fcoordinates[_i]);
      end;
      if (FField_coordinates.ParentNode is TX3DNode) and (TX3DNode(FField_coordinates.ParentNode).Scene <> nil) then
        FField_coordinates.EventOut.Send(FBack_coordinates, TX3DNode(FField_coordinates.ParentNode).Scene.NextEventTime)
      else
        FField_coordinates.EventOut.Send(FBack_coordinates, Time);
    end;
  end;
  if FDirty_coordIndexes then
  begin
    FDirty_coordIndexes := False;
    if FEvent_coordIndexes <> nil then
    begin
      FBack_coordIndexes.Items.Clear;
      for _i := 0 to High(FcoordIndexes) do
        FBack_coordIndexes.Items.Add(FcoordIndexes[_i]);
      FEvent_coordIndexes.Send(FBack_coordIndexes, Time);
    end;
  end;
  if FDirty_a then
  begin
    FDirty_a := False;
    if FField_a <> nil then
    begin
      FField_a.Value := Fa;
      FBack_a.Value := Fa;
      if (FField_a.ParentNode is TX3DNode) and (TX3DNode(FField_a.ParentNode).Scene <> nil) then
        FField_a.EventOut.Send(FBack_a, TX3DNode(FField_a.ParentNode).Scene.NextEventTime)
      else
        FField_a.EventOut.Send(FBack_a, Time);
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FField_b <> nil then
    begin
      FField_b.Value := Fb;
      FBack_b.Value := Fb;
      if (FField_b.ParentNode is TX3DNode) and (TX3DNode(FField_b.ParentNode).Scene <> nil) then
        FField_b.EventOut.Send(FBack_b, TX3DNode(FField_b.ParentNode).Scene.NextEventTime)
      else
        FField_b.EventOut.Send(FBack_b, Time);
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FField_c <> nil then
    begin
      FField_c.Value := Fc;
      FBack_c.Value := Fc;
      if (FField_c.ParentNode is TX3DNode) and (TX3DNode(FField_c.ParentNode).Scene <> nil) then
        FField_c.EventOut.Send(FBack_c, TX3DNode(FField_c.ParentNode).Scene.NextEventTime)
      else
        FField_c.EventOut.Send(FBack_c, Time);
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FField_d <> nil then
    begin
      FField_d.Value := Fd;
      FBack_d.Value := Fd;
      if (FField_d.ParentNode is TX3DNode) and (TX3DNode(FField_d.ParentNode).Scene <> nil) then
        FField_d.EventOut.Send(FBack_d, TX3DNode(FField_d.ParentNode).Scene.NextEventTime)
      else
        FField_d.EventOut.Send(FBack_d, Time);
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FField_pdelta <> nil then
    begin
      FField_pdelta.Value := Fpdelta;
      FBack_pdelta.Value := Fpdelta;
      if (FField_pdelta.ParentNode is TX3DNode) and (TX3DNode(FField_pdelta.ParentNode).Scene <> nil) then
        FField_pdelta.EventOut.Send(FBack_pdelta, TX3DNode(FField_pdelta.ParentNode).Scene.NextEventTime)
      else
        FField_pdelta.EventOut.Send(FBack_pdelta, Time);
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FField_tdelta <> nil then
    begin
      FField_tdelta.Value := Ftdelta;
      FBack_tdelta.Value := Ftdelta;
      if (FField_tdelta.ParentNode is TX3DNode) and (TX3DNode(FField_tdelta.ParentNode).Scene <> nil) then
        FField_tdelta.EventOut.Send(FBack_tdelta, TX3DNode(FField_tdelta.ParentNode).Scene.NextEventTime)
      else
        FField_tdelta.EventOut.Send(FBack_tdelta, Time);
    end;
  end;
end;

procedure TScript127Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript127Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  theta: Single;
  phi: Single;
  delta: Single;
  crds: TScript127Script_MFVec3Array;
  vecCount: Integer;
  i: Integer;
  j: Integer;
  rho: Single;
  cis: TScript127Script_MFInt32Array;
  intCount: Integer;
begin
  FScriptInitialized := True;
  resolution := 100;
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (resolution - 1);
  crds := nil;
  vecCount := 0;
  for i := 0 to (resolution) - 1 do
  begin
    for j := 0 to (resolution) - 1 do
    begin
      rho := Fa + Fb * Cos(Fc * theta + Ftdelta) * Cos(Fd * phi + Fpdelta);
      if (vecCount) >= Length(crds) then SetLength(crds, (vecCount) + 1);
      crds[vecCount] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      vecCount := vecCount + 1;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := crds;
  FDirty_coordinates := True;
  cis := nil;
  intCount := 0;
  for i := 0 to (resolution - 1) - 1 do
  begin
    for j := 0 to (resolution - 1) - 1 do
    begin
      if (Trunc(intCount)) >= Length(cis) then SetLength(cis, (Trunc(intCount)) + 1);
      cis[Trunc(intCount)] := i * resolution + j;
      intCount := intCount + 1;
      if (Trunc(intCount)) >= Length(cis) then SetLength(cis, (Trunc(intCount)) + 1);
      cis[Trunc(intCount)] := i * resolution + j + 1;
      intCount := intCount + 1;
      if (Trunc(intCount)) >= Length(cis) then SetLength(cis, (Trunc(intCount)) + 1);
      cis[Trunc(intCount)] := (i + 1) * resolution + j + 1;
      intCount := intCount + 1;
      if (Trunc(intCount)) >= Length(cis) then SetLength(cis, (Trunc(intCount)) + 1);
      cis[Trunc(intCount)] := (i + 1) * resolution + j;
      intCount := intCount + 1;
      if (Trunc(intCount)) >= Length(cis) then SetLength(cis, (Trunc(intCount)) + 1);
      cis[Trunc(intCount)] := -1;
      intCount := intCount + 1;
    end;
  end;
  FcoordIndexes := cis;
  FDirty_coordIndexes := True;
  FlushOutputs(Time);
end;

procedure TbumpyfreewrljsonverseScriptBinder.BindNode(Node: TX3DNode);
var
  S: TScriptNode;
  UrlText, Prefix: String;
  Idx: Integer;
begin
  S := Node as TScriptNode;
  for Idx := 0 to High(FBound) do
    if FBound[Idx] = S then Exit;
  SetLength(FBound, Length(FBound) + 1);
  FBound[High(FBound)] := S;
  if S.FdUrl.Items.Count = 0 then Exit;
  UrlText := S.FdUrl.Items.Text;
  if Pos('=Script51_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript51List);
    Prefix := 'Script51_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript51List, Idx + 1);
    CompiledScript51List[Idx] := TScript51Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script127_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript127List);
    Prefix := 'Script127_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript127List, Idx + 1);
    CompiledScript127List[Idx] := TScript127Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbumpyfreewrljsonversePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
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
X3D0.Components['DIS'] := 2;
X3D0.Meta['title'] := 'bumpyfreewrljsonverse.x3d';
X3D0.Meta['description'] := '*enter description here, short-sentence summaries preferred*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['translator'] := '*if manually translating VRML-to-X3D, enter name of person translating here*';
X3D0.Meta['created'] := '*enter date of initial version here*';
X3D0.Meta['translated'] := '*enter date of translation here*';
X3D0.Meta['modified'] := 'Thu, 10 Dec 2026 07:54:51 GMT';
X3D0.Meta['version'] := '*enter version here, if any*';
X3D0.Meta['reference'] := '*enter reference citation or relative/online url here*';
X3D0.Meta['reference'] := '*enter additional url/bibliographic reference information here*';
X3D0.Meta['requires'] := '*enter reference resource here if required to support function, delivery, or coherence of content*';
X3D0.Meta['drawing'] := '*enter drawing filename/url here*';
X3D0.Meta['MovingImage'] := '*enter movie filename/url here*';
X3D0.Meta['photo'] := '*enter photo filename/url here*';
X3D0.Meta['subject'] := '*enter subject keywords here*';
X3D0.Meta['accessRights'] := '*enter permission statements or url here*';
X3D0.Meta['identifier'] := '*enter online Uniform Resource Identifier (URI) or Uniform Resource Locator (URL) address for this file here*';
Group28 := TGroupNode.Create;
ProtoDeclare29 := CreateEmptyPrototype('SliderProto');
ProtoDeclare29.X3DName := 'SliderProto';
FieldVal31 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFVec3f.CreateUndefined(nil, True, 'transformTranslation');
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitbumpyfreewrljsonversePart1;
begin
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl32);
FieldVal33 := TSFVec3f.CreateUndefined(nil, True, 'sensorTranslation');
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl35);
FieldVal36 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl36 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl36.FieldOrEvent := FieldVal36;
FieldVal36.ParentInterfaceDeclaration := FieldDecl36;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl36);
FieldVal37 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl37 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl37.FieldOrEvent := FieldVal37;
FieldVal37.ParentInterfaceDeclaration := FieldDecl37;
ProtoDeclare29.InterfaceDeclarations.Add(FieldDecl37);
Group39 := TGroupNode.Create;
Transform40 := TTransformNode.Create;
Transform40.X3DName := 'protoSlider';
Transform41 := TTransformNode.Create;
Transform41.X3DName := 'protoTransform';
PlaneSensor42 := TPlaneSensorNode.Create;
PlaneSensor42.X3DName := 'protoSensor';
PlaneSensor42.MaxPosition := Vector2(1, 0);
Transform41.FdChildren.Add(PlaneSensor42);
Transform43 := TTransformNode.Create;
TouchSensor44 := TTouchSensorNode.Create;
TouchSensor44.X3DName := 'protoTS';
end;

procedure InitbumpyfreewrljsonversePart2;
begin
Transform43.FdChildren.Add(TouchSensor44);
Transform41.FdChildren.Add(Transform43);
Transform45 := TTransformNode.Create;
Shape46 := TShapeNode.Create;
Appearance47 := TAppearanceNode.Create;
Material48 := TMaterialNode.Create;
Appearance47.Material := Material48;
Shape46.Appearance := Appearance47;
Text49 := TTextNode.Create;
Text49.X3DName := 'protoText';
FontStyle50 := TFontStyleNode.Create;
FontStyle50.Size := 0.23;
Text49.FontStyle := FontStyle50;
Text49.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
Shape46.Geometry := Text49;
Transform45.FdChildren.Add(Shape46);
Transform41.FdChildren.Add(Transform45);
Transform41.FieldOrEvent('translation', True).IsClauseNamesAdd('transformTranslation');
Transform41.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
Transform40.FdChildren.Add(Transform41);
Transform40.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Group39.FdChildren.Add(Transform40);
Script51 := TScriptNode.Create;
Script51.X3DName := 'protoValueTransformerScript';
Script51.DirectOutput := True;
Script51.MustEvaluate := True;
FieldVal52 := TSFFloat.CreateUndefined(Script51, True, 'protoScale');
Script51.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFString.CreateUndefined(Script51, True, 'protoParameterName');
Script51.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFNode.CreateUndefined(Script51, True, 'shader');
Script51.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFVec3f.CreateEvent(Script51, 'newTranslation', True);
Script51.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFFloat.CreateEvent(Script51, 'protoValue_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TMFString.CreateEvent(Script51, 'protoText_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal57);
Script51.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script51.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
end;

procedure InitbumpyfreewrljsonversePart3;
begin
Script51.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script51.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script51_newTranslation']);
Group39.FdChildren.Add(Script51);
ProtoDeclare29.Node.FdChildren.Add(Group39);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
ProtoDeclare29.Node.AddRoute(PlaneSensor42.AnyEvent('translation_changed', True), Transform41.FdTranslation.EventIn);
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
ProtoDeclare29.Node.AddRoute(PlaneSensor42.AnyEvent('translation_changed', True), FieldVal55);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.set_string }
ProtoDeclare29.Node.AddRoute(FieldVal57, Text49.FdString.EventIn);
X3D0.AddPrototype(ProtoDeclare29);
NavigationInfo61 := TNavigationInfoNode.Create;
NavigationInfo61.SetType(['EXAMINE']);
NavigationInfo61.SetAvatarSize([0.25, 1.75, 0.75]);
Group28.FdChildren.Add(NavigationInfo61);
DirectionalLight62 := TDirectionalLightNode.Create;
DirectionalLight62.AmbientIntensity := 0.2;
DirectionalLight62.Direction := Vector3(0, -1, 0);
Group28.FdChildren.Add(DirectionalLight62);
DirectionalLight63 := TDirectionalLightNode.Create;
DirectionalLight63.AmbientIntensity := 0.2;
DirectionalLight63.Direction := Vector3(-1, -0.1, -1);
Group28.FdChildren.Add(DirectionalLight63);
Viewpoint64 := TViewpointNode.Create;
Viewpoint64.Description := 'My Overview';
Viewpoint64.Position := Vector3(0, 1.75, 60);
Viewpoint64.FieldOfView := 1.570796;
Group28.FdChildren.Add(Viewpoint64);
LayerSet65 := TLayerSetNode.Create;
LayerSet65.ActiveLayer := 1;
LayerSet65.SetOrder([1, 2]);
Layer66 := TLayerNode.Create;
Group67 := TGroupNode.Create;
Transform68 := TTransformNode.Create;
Transform68.Translation := Vector3(25, 0, 0);
Transform68.Rotation := Vector4(0, 0, -1, 1.57);
Shape69 := TShapeNode.Create;
Appearance70 := TAppearanceNode.Create;
Material71 := TMaterialNode.Create;
Material71.X3DName := 'RED';
end;

procedure InitbumpyfreewrljsonversePart4;
begin
Material71.DiffuseColor := Vector3(1, 0, 0);
Material71.EmissiveColor := Vector3(1, 0, 0);
Appearance70.Material := Material71;
Shape69.Appearance := Appearance70;
Cylinder72 := TCylinderNode.Create;
Cylinder72.X3DName := 'Shaft';
Cylinder72.Height := 50;
Cylinder72.Radius := 0.35;
Shape69.Geometry := Cylinder72;
Transform68.FdChildren.Add(Shape69);
Group67.FdChildren.Add(Transform68);
Transform73 := TTransformNode.Create;
Transform73.Translation := Vector3(50, 0, 0);
Transform73.Rotation := Vector4(0, 0, -1, 1.57);
Shape74 := TShapeNode.Create;
Appearance75 := TAppearanceNode.Create;
Appearance75.Material := Material71;
Shape74.Appearance := Appearance75;
Cone77 := TConeNode.Create;
Cone77.X3DName := 'Tip';
Cone77.Height := 3;
Cone77.BottomRadius := 0.8;
Shape74.Geometry := Cone77;
Transform73.FdChildren.Add(Shape74);
Group67.FdChildren.Add(Transform73);
Transform78 := TTransformNode.Create;
Transform78.Translation := Vector3(0, 25, 0);
Shape79 := TShapeNode.Create;
Appearance80 := TAppearanceNode.Create;
Material81 := TMaterialNode.Create;
Material81.X3DName := 'GREEN';
Material81.DiffuseColor := Vector3(0, 1, 0);
Material81.EmissiveColor := Vector3(0, 1, 0);
Appearance80.Material := Material81;
Shape79.Appearance := Appearance80;
Shape79.Geometry := Cylinder72;
Transform78.FdChildren.Add(Shape79);
Group67.FdChildren.Add(Transform78);
Transform83 := TTransformNode.Create;
Transform83.Translation := Vector3(0, 50, 0);
end;

procedure InitbumpyfreewrljsonversePart5;
begin
Shape84 := TShapeNode.Create;
Appearance85 := TAppearanceNode.Create;
Appearance85.Material := Material81;
Shape84.Appearance := Appearance85;
Shape84.Geometry := Cone77;
Transform83.FdChildren.Add(Shape84);
Group67.FdChildren.Add(Transform83);
Transform88 := TTransformNode.Create;
Transform88.Translation := Vector3(0, 0, 25);
Transform88.Rotation := Vector4(1, 0, 0, 1.57);
Shape89 := TShapeNode.Create;
Appearance90 := TAppearanceNode.Create;
Material91 := TMaterialNode.Create;
Material91.X3DName := 'BLUE';
Material91.DiffuseColor := Vector3(0, 0, 1);
Material91.EmissiveColor := Vector3(0, 0, 1);
Appearance90.Material := Material91;
Shape89.Appearance := Appearance90;
Shape89.Geometry := Cylinder72;
Transform88.FdChildren.Add(Shape89);
Group67.FdChildren.Add(Transform88);
Transform93 := TTransformNode.Create;
Transform93.Translation := Vector3(0, 0, 50);
Transform93.Rotation := Vector4(1, 0, 0, 1.57);
Shape94 := TShapeNode.Create;
Appearance95 := TAppearanceNode.Create;
Appearance95.Material := Material91;
Shape94.Appearance := Appearance95;
Shape94.Geometry := Cone77;
Transform93.FdChildren.Add(Shape94);
Group67.FdChildren.Add(Transform93);
Layer66.FdChildren.Add(Group67);
Transform98 := TTransformNode.Create;
Transform98.X3DName := 'FlowerTransform';
Background99 := TBackgroundNode.Create;
Background99.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background99.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background99.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background99.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background99.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
end;

procedure InitbumpyfreewrljsonversePart6;
begin
Background99.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Transform98.FdChildren.Add(Background99);
Transform100 := TTransformNode.Create;
Shape101 := TShapeNode.Create;
Appearance102 := TAppearanceNode.Create;
Material103 := TMaterialNode.Create;
Material103.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material103.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance102.Material := Material103;
ComposedCubeMapTexture104 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture104.X3DName := 'texture';
ImageTexture105 := TImageTextureNode.Create;
ImageTexture105.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture104.Front := ImageTexture105;
ImageTexture106 := TImageTextureNode.Create;
ImageTexture106.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture104.Back := ImageTexture106;
ImageTexture107 := TImageTextureNode.Create;
ImageTexture107.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture104.Left := ImageTexture107;
ImageTexture108 := TImageTextureNode.Create;
ImageTexture108.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture104.Right := ImageTexture108;
ImageTexture109 := TImageTextureNode.Create;
ImageTexture109.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture104.Top := ImageTexture109;
ImageTexture110 := TImageTextureNode.Create;
ImageTexture110.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture104.Bottom := ImageTexture110;
Appearance102.Texture := ComposedCubeMapTexture104;
ComposedShader111 := TComposedShaderNode.Create;
ComposedShader111.X3DName := 'freewrlShader';
ComposedShader111.Language := slGLSL;
ShaderPart112 := TShaderPartNode.Create;
ShaderPart112.SetUrl(['../shaders/freewrl_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/freewrl_flowers_chromatic.vs']);
ComposedShader111.FdParts.Add(ShaderPart112);
ShaderPart113 := TShaderPartNode.Create;
ShaderPart113.ShaderType := stFragment;
ShaderPart113.SetUrl(['../shaders/freewrl.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/freewrl_bubbles.fs']);
ComposedShader111.FdParts.Add(ShaderPart113);
end;

procedure InitbumpyfreewrljsonversePart7;
begin
FieldVal114 := TSFVec3f.CreateEvent(ComposedShader111, 'chromaticDispertion', True);
ComposedShader111.AddCustomFieldOrEvent(FieldVal114);
FieldVal115 := TSFInt32.CreateEvent(ComposedShader111, 'fw_textureCoordGenType', True);
ComposedShader111.AddCustomFieldOrEvent(FieldVal115);
FieldVal116 := TSFFloat.CreateEvent(ComposedShader111, 'bias', True);
ComposedShader111.AddCustomFieldOrEvent(FieldVal116);
FieldVal117 := TSFFloat.CreateEvent(ComposedShader111, 'scale', True);
ComposedShader111.AddCustomFieldOrEvent(FieldVal117);
FieldVal118 := TSFFloat.CreateEvent(ComposedShader111, 'power', True);
ComposedShader111.AddCustomFieldOrEvent(FieldVal118);
FieldVal119 := TSFFloat.Create(ComposedShader111, True, 'a', 15);
ComposedShader111.AddCustomFieldOrEvent(FieldVal119);
FieldVal120 := TSFFloat.Create(ComposedShader111, True, 'b', 5);
ComposedShader111.AddCustomFieldOrEvent(FieldVal120);
FieldVal121 := TSFFloat.Create(ComposedShader111, True, 'c', 5);
ComposedShader111.AddCustomFieldOrEvent(FieldVal121);
FieldVal122 := TSFFloat.Create(ComposedShader111, True, 'd', 5);
ComposedShader111.AddCustomFieldOrEvent(FieldVal122);
FieldVal123 := TSFFloat.CreateUndefined(ComposedShader111, True, 'tdelta');
ComposedShader111.AddCustomFieldOrEvent(FieldVal123);
FieldVal124 := TSFFloat.CreateUndefined(ComposedShader111, True, 'pdelta');
ComposedShader111.AddCustomFieldOrEvent(FieldVal124);
Appearance102.FdShaders.Add(ComposedShader111);
Shape101.Appearance := Appearance102;
IndexedFaceSet125 := TIndexedFaceSetNode.Create;
IndexedFaceSet125.X3DName := 'Orbit';
IndexedFaceSet125.Convex := False;
Coordinate126 := TCoordinateNode.Create;
Coordinate126.X3DName := 'OrbitCoordinates';
IndexedFaceSet125.Coord := Coordinate126;
Shape101.Geometry := IndexedFaceSet125;
Transform100.FdChildren.Add(Shape101);
Transform98.FdChildren.Add(Transform100);
Layer66.FdChildren.Add(Transform98);
Script127 := TScriptNode.Create;
Script127.X3DName := 'OrbitScript';
FieldVal128 := TMFVec3f.CreateUndefined(Script127, True, 'coordinates');
Script127.AddCustomFieldOrEvent(FieldVal128);
FieldVal129 := TMFInt32.CreateEvent(Script127, 'coordIndexes', False);
Script127.AddCustomFieldOrEvent(FieldVal129);
end;

procedure InitbumpyfreewrljsonversePart8;
begin
FieldVal130 := TSFFloat.Create(Script127, True, 'a', 10);
Script127.AddCustomFieldOrEvent(FieldVal130);
FieldVal131 := TSFFloat.Create(Script127, True, 'b', 10);
Script127.AddCustomFieldOrEvent(FieldVal131);
FieldVal132 := TSFFloat.Create(Script127, True, 'c', 2);
Script127.AddCustomFieldOrEvent(FieldVal132);
FieldVal133 := TSFFloat.Create(Script127, True, 'd', 2);
Script127.AddCustomFieldOrEvent(FieldVal133);
FieldVal134 := TSFFloat.CreateUndefined(Script127, True, 'pdelta');
Script127.AddCustomFieldOrEvent(FieldVal134);
FieldVal135 := TSFFloat.CreateUndefined(Script127, True, 'tdelta');
Script127.AddCustomFieldOrEvent(FieldVal135);
Script127.SetUrl(['compiled:' + LineEnding +
  'initialize=Script127_initialize']);
Layer66.FdChildren.Add(Script127);
DISEntityManager136 := TDISEntityManagerNode.Create;
DISEntityManager136.X3DName := 'EntityManager';
DISEntityTypeMapping137 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping137.SetUrl(['../data/Gramps8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Gramps8Final.x3d']);
DISEntityTypeMapping137.Category := 77;
DISEntityTypeMapping137.Specific := 1;
DISEntityManager136.FdChildren.Add(DISEntityTypeMapping137);
DISEntityTypeMapping138 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping138.SetUrl(['../data/Leif8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Leif8Final.x3d']);
DISEntityTypeMapping138.Category := 77;
DISEntityTypeMapping138.Specific := 2;
DISEntityManager136.FdChildren.Add(DISEntityTypeMapping138);
DISEntityTypeMapping139 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping139.SetUrl(['../data/Lily8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Lily8Final.x3d']);
DISEntityTypeMapping139.Category := 77;
DISEntityTypeMapping139.Specific := 3;
DISEntityManager136.FdChildren.Add(DISEntityTypeMapping139);
DISEntityTypeMapping140 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping140.SetUrl(['../data/Tufani8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Tufani8Final.x3d']);
DISEntityTypeMapping140.Category := 77;
DISEntityTypeMapping140.Specific := 4;
DISEntityManager136.FdChildren.Add(DISEntityTypeMapping140);
Layer66.FdChildren.Add(DISEntityManager136);
Collision141 := TCollisionNode.Create;
Collision141.Enabled := False;
Group142 := TGroupNode.Create;
end;

procedure InitbumpyfreewrljsonversePart9;
begin
Group142.X3DName := 'AvatarHolder';
Collision141.Proxy := Group142;
Layer66.FdChildren.Add(Collision141);
LayerSet65.FdLayers.Add(Layer66);
LayoutLayer143 := TLayoutLayerNode.Create;
Layout144 := TLayoutNode.Create;
Layout144.SetAlign(['LEFT', 'BOTTOM']);
Layout144.SetOffset([-0.2, 0.19]);
Layout144.SetSize([0.4, 0.6]);
LayoutLayer143.Layout := Layout144;
Viewport145 := TViewportNode.Create;
LayoutLayer143.FdViewport.Value := Viewport145;
Transform146 := TTransformNode.Create;
Transform146.Translation := Vector3(0, 0, -3);
Shape147 := TShapeNode.Create;
Appearance148 := TAppearanceNode.Create;
Material149 := TMaterialNode.Create;
Material149.DiffuseColor := Vector3(0, 0, 0);
Material149.Transparency := 0.7;
Appearance148.Material := Material149;
Shape147.Appearance := Appearance148;
Box150 := TBoxNode.Create;
Box150.Size := Vector3(100, 100, 0.02);
Shape147.Geometry := Box150;
Transform146.FdChildren.Add(Shape147);
LayoutLayer143.FdChildren.Add(Transform146);
Transform151 := TTransformNode.Create;
Transform151.X3DName := 'equationTransform';
Transform152 := TTransformNode.Create;
Transform152.Translation := Vector3(0, 0, -20);
Shape153 := TShapeNode.Create;
Appearance154 := TAppearanceNode.Create;
Material155 := TMaterialNode.Create;
Material155.DiffuseColor := Vector3(1, 1, 0);
Appearance154.Material := Material155;
Shape153.Appearance := Appearance154;
Text156 := TTextNode.Create;
Text156.X3DName := 'equation';
Text156.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle157 := TFontStyleNode.Create;
end;

procedure InitbumpyfreewrljsonversePart10;
begin
FontStyle157.Size := 0.09;
Text156.FontStyle := FontStyle157;
Shape153.Geometry := Text156;
Transform152.FdChildren.Add(Shape153);
Transform151.FdChildren.Add(Transform152);
LayoutLayer143.FdChildren.Add(Transform151);
ProtoInstance158 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance158.X3DName := 'aPI';
if ProtoInstance158.Field('shaderNode') <> nil then (ProtoInstance158.Field('shaderNode') as TSFNode).Value := ComposedShader111;
ProtoInstance158Inst := ProtoInstance158.Instantiate;
LayoutLayer143.FdChildren.Add(ProtoInstance158Inst);
ProtoInstance161 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance161.X3DName := 'bPI';
if ProtoInstance161.Field('sliderTranslation') <> nil then (ProtoInstance161.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if ProtoInstance161.Field('textString') <> nil then (ProtoInstance161.Field('textString') as TMFString).Send(['b=']);
if ProtoInstance161.Field('parameterName') <> nil then (ProtoInstance161.Field('parameterName') as TSFString).Value := 'b';
if ProtoInstance161.Field('shaderNode') <> nil then (ProtoInstance161.Field('shaderNode') as TSFNode).Value := ComposedShader111;
ProtoInstance161Inst := ProtoInstance161.Instantiate;
LayoutLayer143.FdChildren.Add(ProtoInstance161Inst);
ProtoInstance167 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance167.X3DName := 'cPI';
if ProtoInstance167.Field('sliderTranslation') <> nil then (ProtoInstance167.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if ProtoInstance167.Field('textString') <> nil then (ProtoInstance167.Field('textString') as TMFString).Send(['c=']);
if ProtoInstance167.Field('parameterScale') <> nil then (ProtoInstance167.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance167.Field('parameterName') <> nil then (ProtoInstance167.Field('parameterName') as TSFString).Value := 'c';
if ProtoInstance167.Field('shaderNode') <> nil then (ProtoInstance167.Field('shaderNode') as TSFNode).Value := ComposedShader111;
ProtoInstance167Inst := ProtoInstance167.Instantiate;
LayoutLayer143.FdChildren.Add(ProtoInstance167Inst);
ProtoInstance174 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance174.X3DName := 'dPI';
if ProtoInstance174.Field('sliderTranslation') <> nil then (ProtoInstance174.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if ProtoInstance174.Field('textString') <> nil then (ProtoInstance174.Field('textString') as TMFString).Send(['d=']);
if ProtoInstance174.Field('parameterScale') <> nil then (ProtoInstance174.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance174.Field('parameterName') <> nil then (ProtoInstance174.Field('parameterName') as TSFString).Value := 'd';
if ProtoInstance174.Field('shaderNode') <> nil then (ProtoInstance174.Field('shaderNode') as TSFNode).Value := ComposedShader111;
ProtoInstance174Inst := ProtoInstance174.Instantiate;
LayoutLayer143.FdChildren.Add(ProtoInstance174Inst);
ProtoInstance181 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance181.X3DName := 'tdeltaPI';
if ProtoInstance181.Field('sliderTranslation') <> nil then (ProtoInstance181.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
end;

procedure InitbumpyfreewrljsonversePart11;
begin
if ProtoInstance181.Field('textString') <> nil then (ProtoInstance181.Field('textString') as TMFString).Send(['tdelta=']);
if ProtoInstance181.Field('parameterScale') <> nil then (ProtoInstance181.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance181.Field('parameterName') <> nil then (ProtoInstance181.Field('parameterName') as TSFString).Value := 'tdelta';
if ProtoInstance181.Field('shaderNode') <> nil then (ProtoInstance181.Field('shaderNode') as TSFNode).Value := ComposedShader111;
ProtoInstance181Inst := ProtoInstance181.Instantiate;
LayoutLayer143.FdChildren.Add(ProtoInstance181Inst);
ProtoInstance188 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare29);
ProtoInstance188.X3DName := 'pdeltaPI';
if ProtoInstance188.Field('sliderTranslation') <> nil then (ProtoInstance188.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if ProtoInstance188.Field('textString') <> nil then (ProtoInstance188.Field('textString') as TMFString).Send(['pdelta=']);
if ProtoInstance188.Field('parameterScale') <> nil then (ProtoInstance188.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance188.Field('parameterName') <> nil then (ProtoInstance188.Field('parameterName') as TSFString).Value := 'pdelta';
if ProtoInstance188.Field('shaderNode') <> nil then (ProtoInstance188.Field('shaderNode') as TSFNode).Value := ComposedShader111;
ProtoInstance188Inst := ProtoInstance188.Instantiate;
LayoutLayer143.FdChildren.Add(ProtoInstance188Inst);
LayerSet65.FdLayers.Add(LayoutLayer143);
Group28.FdChildren.Add(LayerSet65);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
Group28.AddRoute(FieldVal129, IndexedFaceSet125.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates_changed TO OrbitCoordinates.set_point }
Group28.AddRoute(FieldVal128.EventOut, Coordinate126.FdPoint.EventIn);
{ ROUTE EntityManager.addedEntities TO AvatarHolder.addChildren }
Group28.AddRoute(DISEntityManager136.EventAddedEntities, Group142.EventAddChildren);
{ ROUTE EntityManager.removedEntities TO AvatarHolder.removeChildren }
Group28.AddRoute(DISEntityManager136.EventRemovedEntities, Group142.EventRemoveChildren);
X3D0.AddChildren([Group28]);
end;

function Createbumpyfreewrljsonverse: TX3DRootNode;
var
  Binder: TbumpyfreewrljsonverseScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript51List) do
    FreeAndNil(CompiledScript51List[_i]);
  SetLength(CompiledScript51List, 0);
  for _i := 0 to High(CompiledScript127List) do
    FreeAndNil(CompiledScript127List[_i]);
  SetLength(CompiledScript127List, 0);
  InitbumpyfreewrljsonversePart0;
  InitbumpyfreewrljsonversePart1;
  InitbumpyfreewrljsonversePart2;
  InitbumpyfreewrljsonversePart3;
  InitbumpyfreewrljsonversePart4;
  InitbumpyfreewrljsonversePart5;
  InitbumpyfreewrljsonversePart6;
  InitbumpyfreewrljsonversePart7;
  InitbumpyfreewrljsonversePart8;
  InitbumpyfreewrljsonversePart9;
  InitbumpyfreewrljsonversePart10;
  InitbumpyfreewrljsonversePart11;
  Binder := TbumpyfreewrljsonverseScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbumpyfreewrljsonverseScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript51List) do
  begin
    CompiledScript51List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript127List) do
  begin
    CompiledScript127List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript127List[_i].Initialized) then
      CompiledScript127List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachbumpyfreewrljsonverseScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript51List) do
  begin
    CompiledScript51List[_i].Detach;
    FreeAndNil(CompiledScript51List[_i]);
  end;
  SetLength(CompiledScript51List, 0);
  for _i := 0 to High(CompiledScript127List) do
  begin
    CompiledScript127List[_i].Detach;
    FreeAndNil(CompiledScript127List[_i]);
  end;
  SetLength(CompiledScript127List, 0);
end;

finalization
  while Length(CompiledScript51List) > 0 do
  begin
    FreeAndNil(CompiledScript51List[High(CompiledScript51List)]);
    SetLength(CompiledScript51List, Length(CompiledScript51List) - 1);
  end;
  while Length(CompiledScript127List) > 0 do
  begin
    FreeAndNil(CompiledScript127List[High(CompiledScript127List)]);
    SetLength(CompiledScript127List, Length(CompiledScript127List) - 1);
  end;
end.
