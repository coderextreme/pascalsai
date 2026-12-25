unit bumpyfreewrlsliders;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbumpyfreewrlsliders: TX3DRootNode;
procedure RegisterbumpyfreewrlslidersScripts(const Scene: TCastleSceneCore);
procedure DetachbumpyfreewrlslidersScripts;
procedure UpdatebumpyfreewrlslidersScripts(const SecondsPassed: Single);
function HandleKeybumpyfreewrlslidersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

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
  TScript134Script_JsTimerKind = (TScript134Script_tkSayLater, TScript134Script_tkDelayedBeep, TScript134Script_tkGeneric);
  TScript134Script_JsTimer = record
    Id: Integer;
    Kind: TScript134Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript134Script_JsTimerArray = array of TScript134Script_JsTimer;
  TScript134Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript134Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript134Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript134Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript134Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript134Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript134Script_MFStringArray = array of String;
  TScript134Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    Fshader: TX3DNode;
    FField_shader: TSFNode;
    FBack_shader: TSFNode;
    FDirty_shader: Boolean;
    FnewTranslation: TVector3;
    FField_newTranslation: TSFVec3f;
    FBack_newTranslation: TSFVec3f;
    FDirty_newTranslation: Boolean;
    FprotoValue_changed: Single;
    FField_protoValue_changed: TSFFloat;
    FBack_protoValue_changed: TSFFloat;
    FDirty_protoValue_changed: Boolean;
    FprotoNumber_changed: TScript134Script_MFStringArray;
    FField_protoNumber_changed: TMFString;
    FBack_protoNumber_changed: TMFString;
    FDirty_protoNumber_changed: Boolean;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    FLastTime_newTranslation: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript134Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript134Script_JsBeepEvent;
    FOnSpeak: TScript134Script_JsSpeechEvent;
    FOnStopSpeech: TScript134Script_JsStopSpeechEvent;
    FOnSaveText: TScript134Script_JsSaveTextEvent;
    FOnApplyImport: TScript134Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript134Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    function NodeToStr(const Node: TX3DNode): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_shader: TSFNode = nil; const AField_newTranslation: TSFVec3f = nil; const AField_protoValue_changed: TSFFloat = nil; const AField_protoNumber_changed: TMFString = nil; const AField_protoParameterName: TSFString = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript134Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript134Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript134Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript134Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript134Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript134Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_newTranslation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TbumpyfreewrlslidersScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group17: TGroupNode;
  LayerSet18: TLayerSetNode;
  Layer19: TLayerNode;
  NavigationInfo20: TNavigationInfoNode;
  DirectionalLight21: TDirectionalLightNode;
  DirectionalLight22: TDirectionalLightNode;
  Viewpoint23: TViewpointNode;
  Group24: TGroupNode;
  Transform25: TTransformNode;
  Shape26: TShapeNode;
  Cylinder27: TCylinderNode;
  Appearance28: TAppearanceNode;
  Material29: TMaterialNode;
  Transform30: TTransformNode;
  Shape31: TShapeNode;
  Cone32: TConeNode;
  Appearance33: TAppearanceNode;
  Transform35: TTransformNode;
  Shape36: TShapeNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Transform40: TTransformNode;
  Shape41: TShapeNode;
  Appearance43: TAppearanceNode;
  Transform45: TTransformNode;
  Shape46: TShapeNode;
  Appearance48: TAppearanceNode;
  Material49: TMaterialNode;
  Transform50: TTransformNode;
  Shape51: TShapeNode;
  Appearance53: TAppearanceNode;
  Transform55: TTransformNode;
  Background56: TBackgroundNode;
  Transform57: TTransformNode;
  Shape58: TShapeNode;
  Sphere59: TSphereNode;
  Appearance60: TAppearanceNode;
  Material61: TMaterialNode;
  ComposedCubeMapTexture62: TComposedCubeMapTextureNode;
  ImageTexture63: TImageTextureNode;
  ImageTexture64: TImageTextureNode;
  ImageTexture65: TImageTextureNode;
  ImageTexture66: TImageTextureNode;
  ImageTexture67: TImageTextureNode;
  ImageTexture68: TImageTextureNode;
  ComposedShader69: TComposedShaderNode;
  FieldVal70: TSFInt32;
  FieldVal71: TSFVec3f;
  FieldVal72: TSFFloat;
  FieldVal73: TSFFloat;
  FieldVal74: TSFFloat;
  FieldVal75: TSFFloat;
  FieldVal76: TSFFloat;
  FieldVal77: TSFFloat;
  FieldVal78: TSFFloat;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  ShaderPart81: TShaderPartNode;
  ShaderPart82: TShaderPartNode;
  DISEntityManager83: TDISEntityManagerNode;
  DISEntityTypeMapping84: TDISEntityTypeMappingNode;
  DISEntityTypeMapping85: TDISEntityTypeMappingNode;
  DISEntityTypeMapping86: TDISEntityTypeMappingNode;
  DISEntityTypeMapping87: TDISEntityTypeMappingNode;
  Collision88: TCollisionNode;
  Group89: TGroupNode;
  LayoutLayer92: TLayoutLayerNode;
  Transform93: TTransformNode;
  Shape94: TShapeNode;
  Appearance95: TAppearanceNode;
  Material96: TMaterialNode;
  Box97: TBoxNode;
  Transform98: TTransformNode;
  Transform99: TTransformNode;
  Shape100: TShapeNode;
  Text101: TTextNode;
  FontStyle102: TFontStyleNode;
  Appearance103: TAppearanceNode;
  Material104: TMaterialNode;
  ProtoDeclare105: TX3DPrototype;
  FieldDecl107: TX3DInterfaceDeclaration;
  FieldVal107: TSFVec3f;
  FieldDecl108: TX3DInterfaceDeclaration;
  FieldVal108: TSFVec3f;
  FieldDecl109: TX3DInterfaceDeclaration;
  FieldVal109: TSFVec3f;
  FieldDecl110: TX3DInterfaceDeclaration;
  FieldVal110: TSFVec3f;
  FieldDecl111: TX3DInterfaceDeclaration;
  FieldVal111: TMFString;
  FieldDecl112: TX3DInterfaceDeclaration;
  FieldVal112: TSFString;
  FieldDecl113: TX3DInterfaceDeclaration;
  FieldVal113: TSFFloat;
  FieldDecl114: TX3DInterfaceDeclaration;
  FieldVal114: TSFNode;
  Group116: TGroupNode;
  Transform117: TTransformNode;
  Transform118: TTransformNode;
  PlaneSensor119: TPlaneSensorNode;
  Transform120: TTransformNode;
  TouchSensor121: TTouchSensorNode;
  Transform122: TTransformNode;
  Shape123: TShapeNode;
  Text124: TTextNode;
  FontStyle125: TFontStyleNode;
  Appearance126: TAppearanceNode;
  Material127: TMaterialNode;
  Transform128: TTransformNode;
  Shape129: TShapeNode;
  Text130: TTextNode;
  FontStyle131: TFontStyleNode;
  Appearance132: TAppearanceNode;
  Material133: TMaterialNode;
  Script134: TScriptNode;
  FieldVal135: TSFFloat;
  FieldVal136: TSFNode;
  FieldVal137: TSFVec3f;
  FieldVal138: TSFFloat;
  FieldVal139: TMFString;
  FieldVal140: TSFString;
  CompiledScript134List: array of TScript134Script;
  ProtoInstance144: TX3DPrototypeNode;
  ProtoInstance144Inst: TX3DNode;
  ProtoInstance154: TX3DPrototypeNode;
  ProtoInstance154Inst: TX3DNode;
  ProtoInstance164: TX3DPrototypeNode;
  ProtoInstance164Inst: TX3DNode;
  ProtoInstance174: TX3DPrototypeNode;
  ProtoInstance174Inst: TX3DNode;
  ProtoInstance184: TX3DPrototypeNode;
  ProtoInstance184Inst: TX3DNode;
  ProtoInstance194: TX3DPrototypeNode;
  ProtoInstance194Inst: TX3DNode;
  Layout204: TLayoutNode;
  Viewport205: TViewportNode;

constructor TScript134Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_shader: TSFNode = nil; const AField_newTranslation: TSFVec3f = nil; const AField_protoValue_changed: TSFFloat = nil; const AField_protoNumber_changed: TMFString = nil; const AField_protoParameterName: TSFString = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FprotoScale := 0.0;
  FField_protoScale := nil;
  FBack_protoScale := TSFFloat.Create(nil, False, 'protoScale', 0.0);
  FDirty_protoScale := False;
  Fshader := nil;
  FField_shader := nil;
  FBack_shader := TSFNode.CreateUndefined(nil, False, 'shader');
  FDirty_shader := False;
  FnewTranslation := Vector3(0, 0, 0);
  FField_newTranslation := nil;
  FBack_newTranslation := TSFVec3f.Create(nil, False, 'newTranslation', Vector3(0, 0, 0));
  FDirty_newTranslation := False;
  FprotoValue_changed := 0.0;
  FField_protoValue_changed := nil;
  FBack_protoValue_changed := TSFFloat.Create(nil, False, 'protoValue_changed', 0.0);
  FDirty_protoValue_changed := False;
  FprotoNumber_changed := nil;
  FField_protoNumber_changed := nil;
  FBack_protoNumber_changed := TMFString.CreateUndefined(nil, False, 'protoNumber_changed');
  FDirty_protoNumber_changed := False;
  FprotoParameterName := '';
  FField_protoParameterName := nil;
  FBack_protoParameterName := TSFString.Create(nil, False, 'protoParameterName', '');
  FDirty_protoParameterName := False;
  FLastTime_newTranslation := TX3DTime.Oldest;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
  FField_shader := AField_shader;
  if AField_shader <> nil then Fshader := AField_shader.Value;
  FField_newTranslation := AField_newTranslation;
  if AField_newTranslation <> nil then FnewTranslation := AField_newTranslation.Value;
  FField_protoValue_changed := AField_protoValue_changed;
  if AField_protoValue_changed <> nil then FprotoValue_changed := AField_protoValue_changed.Value;
  FField_protoNumber_changed := AField_protoNumber_changed;
  if AField_protoNumber_changed <> nil then
  begin
    SetLength(FprotoNumber_changed, AField_protoNumber_changed.Items.Count);
    for _i := 0 to AField_protoNumber_changed.Items.Count - 1 do
      FprotoNumber_changed[_i] := AField_protoNumber_changed.Items[_i];
  end;
  FField_protoParameterName := AField_protoParameterName;
  if AField_protoParameterName <> nil then FprotoParameterName := AField_protoParameterName.Value;
  if FField_newTranslation <> nil then
    FField_newTranslation.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_newTranslation);
end;

class function TScript134Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript134Script;
begin
  Result := TScript134Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.FieldOrEvent('newTranslation') as TSFVec3f, AScriptNode.FieldOrEvent('protoValue_changed') as TSFFloat, AScriptNode.FieldOrEvent('protoNumber_changed') as TMFString, AScriptNode.FieldOrEvent('protoParameterName') as TSFString);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript134Script.Destroy;
begin
  FreeAndNil(FBack_protoScale);
  FreeAndNil(FBack_shader);
  FreeAndNil(FBack_newTranslation);
  FreeAndNil(FBack_protoValue_changed);
  FreeAndNil(FBack_protoNumber_changed);
  FreeAndNil(FBack_protoParameterName);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript134Script.Detach;
begin
  FScriptNode := nil;
  if FField_newTranslation <> nil then
  begin
    FField_newTranslation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_newTranslation);
    FField_newTranslation := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript134Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_newTranslation then
  begin
    FDirty_newTranslation := False;
    if FField_newTranslation <> nil then
    begin
      FField_newTranslation.Value := FnewTranslation;
      FBack_newTranslation.Value := FnewTranslation;
      if (FField_newTranslation.ParentNode is TX3DNode) and (TX3DNode(FField_newTranslation.ParentNode).Scene <> nil) then
        FField_newTranslation.EventOut.Send(FBack_newTranslation, TX3DNode(FField_newTranslation.ParentNode).Scene.NextEventTime)
      else
        FField_newTranslation.EventOut.Send(FBack_newTranslation, Time);
    end;
  end;
  if FDirty_protoValue_changed then
  begin
    FDirty_protoValue_changed := False;
    if FField_protoValue_changed <> nil then
    begin
      FField_protoValue_changed.Value := FprotoValue_changed;
      FBack_protoValue_changed.Value := FprotoValue_changed;
      if (FField_protoValue_changed.ParentNode is TX3DNode) and (TX3DNode(FField_protoValue_changed.ParentNode).Scene <> nil) then
        FField_protoValue_changed.EventOut.Send(FBack_protoValue_changed, TX3DNode(FField_protoValue_changed.ParentNode).Scene.NextEventTime)
      else
        FField_protoValue_changed.EventOut.Send(FBack_protoValue_changed, Time);
    end;
  end;
  if FDirty_protoNumber_changed then
  begin
    FDirty_protoNumber_changed := False;
    if FField_protoNumber_changed <> nil then
    begin
      FField_protoNumber_changed.Items.Clear;
      FBack_protoNumber_changed.Items.Clear;
      for _i := 0 to High(FprotoNumber_changed) do
      begin
        FField_protoNumber_changed.Items.Add(FprotoNumber_changed[_i]);
        FBack_protoNumber_changed.Items.Add(FprotoNumber_changed[_i]);
      end;
      if (FField_protoNumber_changed.ParentNode is TX3DNode) and (TX3DNode(FField_protoNumber_changed.ParentNode).Scene <> nil) then
        FField_protoNumber_changed.EventOut.Send(FBack_protoNumber_changed, TX3DNode(FField_protoNumber_changed.ParentNode).Scene.NextEventTime)
      else
        FField_protoNumber_changed.EventOut.Send(FBack_protoNumber_changed, Time);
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
end;

function TScript134Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript134Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript134Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
const
  RIFF_HDR: array[0..3] of Byte = ($52, $49, $46, $46);
  WAVE_HDR: array[0..3] of Byte = ($57, $41, $56, $45);
  FMT_HDR:  array[0..3] of Byte = ($66, $6D, $74, $20);
  DATA_HDR: array[0..3] of Byte = ($64, $61, $74, $61);
var
  SampleRate, TotalSamples, DataBytes, i: Integer;
  LeftSample, RightSample: Integer;
  PeakVol, LeftGain, RightGain, T, Env, Phase, SVal, SampleVal: Single;
  Attack: Single;
  Mem: TMemoryStream;
  Sound: TCastleSound;
  Playing: TCastlePlayingSound;
  U16: Word;
  U32: Cardinal;
  I16: SmallInt;
begin
  if Assigned(FOnBeep) then
    FOnBeep(Self, AFreq, ADur, AType, AVol, APan, ADelay);

  if FMasterGain <= 0.001 then
    FMasterGain := 0.6;
  PeakVol := AVol * FMasterGain;
  if PeakVol < 0.0 then PeakVol := 0.0 else if PeakVol > 1.0 then PeakVol := 1.0;
  if (PeakVol <= 0.0001) or (ADur <= 0.001) or (AFreq <= 1.0) then Exit;

  SoundEngine.Enabled := True;
  SampleRate := 22050;
  TotalSamples := Round(ADur * Single(SampleRate));
  if TotalSamples < 1 then TotalSamples := 1;
  DataBytes := TotalSamples * 4;

  LeftGain := Sqrt(Max(0.0, 0.5 * (1.0 - APan)));
  RightGain := Sqrt(Max(0.0, 0.5 * (1.0 + APan)));

  Attack := Min(0.008, ADur * 0.2);

  Mem := TMemoryStream.Create;
  try
    Mem.WriteBuffer(RIFF_HDR, 4);
    U32 := 36 + Cardinal(DataBytes);
    Mem.WriteBuffer(U32, 4);
    Mem.WriteBuffer(WAVE_HDR, 4);
    Mem.WriteBuffer(FMT_HDR, 4);
    U32 := 16;
    Mem.WriteBuffer(U32, 4);
    U16 := 1;
    Mem.WriteBuffer(U16, 2);
    U16 := 2;
    Mem.WriteBuffer(U16, 2);
    U32 := Cardinal(SampleRate);
    Mem.WriteBuffer(U32, 4);
    U32 := Cardinal(SampleRate * 4);
    Mem.WriteBuffer(U32, 4);
    U16 := 4;
    Mem.WriteBuffer(U16, 2);
    U16 := 16;
    Mem.WriteBuffer(U16, 2);
    Mem.WriteBuffer(DATA_HDR, 4);
    U32 := Cardinal(DataBytes);
    Mem.WriteBuffer(U32, 4);

    for i := 0 to TotalSamples - 1 do
    begin
      T := i / Single(SampleRate);
      if (Attack > 0.0001) and (T < Attack) then
        Env := T / Attack
      else if ADur > Attack then
        Env := Power(0.01, (T - Attack) / (ADur - Attack))
      else
        Env := 1.0;
      if (ADur - T) < 0.002 then
        Env := Env * Max(0.0, (ADur - T) / 0.002);

      Phase := 2.0 * Pi * AFreq * T;
      if (AType = 'square') or (AType = 'sq') then
      begin
        if Sin(Phase) >= 0.0 then SVal := 1.0 else SVal := -1.0;
      end
      else if (AType = 'sawtooth') or (AType = 'saw') then
      begin
        SVal := 2.0 * Frac(AFreq * T + 0.5) - 1.0;
      end
      else if (AType = 'triangle') or (AType = 'tri') then
      begin
        SVal := 2.0 * Abs(2.0 * Frac(AFreq * T + 0.75) - 1.0) - 1.0;
      end
      else
      begin
        SVal := Sin(Phase);
      end;

      SampleVal := SVal * PeakVol * Env;
      LeftSample := Round(SampleVal * LeftGain * 32760.0);
      RightSample := Round(SampleVal * RightGain * 32760.0);
      if LeftSample < -32767 then LeftSample := -32767 else if LeftSample > 32767 then LeftSample := 32767;
      if RightSample < -32767 then RightSample := -32767 else if RightSample > 32767 then RightSample := 32767;

      I16 := SmallInt(LeftSample);
      Mem.WriteBuffer(I16, 2);
      I16 := SmallInt(RightSample);
      Mem.WriteBuffer(I16, 2);
    end;

    Mem.Position := 0;
    Playing := nil;
    try
      Playing := TCastlePlayingSound.Create(nil);
      Playing.Volume := 1.0;
      Sound := TCastleSound.Create(Playing);
      Sound.LoadFromStream(Mem, 'audio/wav');
      Playing.Sound := Sound;
      Playing.FreeOnStop := True;
      SoundEngine.Play(Playing);
    except
      FreeAndNil(Playing);
    end;
  finally
    Mem.Free;
  end;
end;

procedure TScript134Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript134Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript134Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
{$ifdef MSWINDOWS}
var
  SavedMask: {$ifdef FPC}TFPUExceptionMask{$else}TArithmeticExceptionMask{$endif};
  SapiRate: Integer;
{$endif}
{$if defined(FPC) and defined(UNIX) and not defined(ANDROID) and not defined(IOS) and not defined(CASTLE_IOS)}
var
  P: TProcess;
  {$if not defined(DARWIN)}
  Spoken: Boolean;
  {$endif}
{$endif}
begin
  if Assigned(FOnSpeak) then
    FOnSpeak(Self, AMsg, ARate);
  try
    {$ifdef MSWINDOWS}
    SavedMask := GetExceptionMask;
    try
      SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide, exOverflow, exUnderflow, exPrecision]);
      if VarIsEmpty(FSapiVoice) or VarIsNull(FSapiVoice) then
        FSapiVoice := CreateOleObject('SAPI.SpVoice');
      if not (VarIsEmpty(FSapiVoice) or VarIsNull(FSapiVoice)) then
      begin
        SapiRate := Round((ARate - 1.0) * 5.0);
        if SapiRate < -10 then SapiRate := -10 else if SapiRate > 10 then SapiRate := 10;
        FSapiVoice.Rate := SapiRate;
        FSapiVoice.Speak(WideString(AMsg), 3);
      end;
    finally
      SetExceptionMask(SavedMask);
    end;
    {$endif}
    {$if defined(DARWIN) and not defined(IOS) and not defined(CASTLE_IOS)}
    {$ifdef FPC}
    P := TProcess.Create(nil);
    try
      P.Executable := '/usr/bin/say';
      P.Parameters.Add('-r');
      P.Parameters.Add(IntToStr(Round(ARate * 175)));
      P.Parameters.Add(AMsg);
      P.Options := [];
      P.Execute;
    finally
      P.Free;
    end;
    {$endif}
    {$endif}
    {$if defined(UNIX) and not defined(DARWIN) and not defined(ANDROID) and not defined(IOS) and not defined(CASTLE_IOS)}
    {$ifdef FPC}
    Spoken := False;
    try
      P := TProcess.Create(nil);
      try
        P.Executable := 'spd-say';
        P.Parameters.Add('-r');
        P.Parameters.Add(IntToStr(Round((ARate - 1.0) * 50)));
        P.Parameters.Add(AMsg);
        P.Options := [];
        P.Execute;
        Spoken := True;
      finally
        P.Free;
      end;
    except
    end;
    if not Spoken then
    begin
      try
        P := TProcess.Create(nil);
        try
          P.Executable := 'espeak-ng';
          P.Parameters.Add('-s');
          P.Parameters.Add(IntToStr(Round(ARate * 175)));
          P.Parameters.Add(AMsg);
          P.Options := [];
          P.Execute;
          Spoken := True;
        finally
          P.Free;
        end;
      except
      end;
    end;
    if not Spoken then
    begin
      P := TProcess.Create(nil);
      try
        P.Executable := 'espeak';
        P.Parameters.Add('-s');
        P.Parameters.Add(IntToStr(Round(ARate * 175)));
        P.Parameters.Add(AMsg);
        P.Options := [];
        P.Execute;
      finally
        P.Free;
      end;
    end;
    {$endif}
    {$endif}
    {$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}
    Messaging.Send(['speech-speak', AMsg, FloatToStr(ARate)]);
    {$endif}
  except
  end;
end;

procedure TScript134Script.JsSpeechCancel;
{$ifdef MSWINDOWS}
var
  SavedMask: {$ifdef FPC}TFPUExceptionMask{$else}TArithmeticExceptionMask{$endif};
{$endif}
{$if defined(FPC) and defined(UNIX) and not defined(ANDROID) and not defined(IOS) and not defined(CASTLE_IOS)}
var
  P: TProcess;
{$endif}
begin
  if Assigned(FOnStopSpeech) then
    FOnStopSpeech(Self);
  {$ifdef MSWINDOWS}
  try
    if not (VarIsEmpty(FSapiVoice) or VarIsNull(FSapiVoice)) then
    begin
      SavedMask := GetExceptionMask;
      try
        SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide, exOverflow, exUnderflow, exPrecision]);
        FSapiVoice.Speak(WideString(''), 2);
      finally
        SetExceptionMask(SavedMask);
      end;
    end;
  except
  end;
  {$endif}
  {$if defined(DARWIN) and not defined(IOS) and not defined(CASTLE_IOS) and defined(FPC)}
  try
    P := TProcess.Create(nil);
    try
      P.Executable := '/usr/bin/killall';
      P.Parameters.Add('say');
      P.Options := [];
      P.Execute;
    finally
      P.Free;
    end;
  except
  end;
  {$endif}
  {$if defined(UNIX) and not defined(DARWIN) and not defined(ANDROID) and not defined(IOS) and not defined(CASTLE_IOS) and defined(FPC)}
  try
    P := TProcess.Create(nil);
    try
      P.Executable := 'spd-say';
      P.Parameters.Add('-C');
      P.Options := [];
      P.Execute;
    finally
      P.Free;
    end;
  except
  end;
  {$endif}
  {$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}
  Messaging.Send(['speech-cancel']);
  {$endif}
end;

function TScript134Script.JsSetTimeout(const AKind: TScript134Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Result := FNextTimerId;
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := Result;
  FTimers[Idx].Kind := AKind;
  FTimers[Idx].RemainingSec := Max(0.0, AMilliseconds) / 1000.0;
  FTimers[Idx].Msg := AMsg;
  FTimers[Idx].Freq := 0;
  FTimers[Idx].Dur := 0;
  FTimers[Idx].Vol := 0;
  FTimers[Idx].Pan := 0;
  FTimers[Idx].WaveType := '';
end;

procedure TScript134Script.JsClearTimeout(const AId: Integer);
var
  _i, _j: Integer;
begin
  if AId = 0 then Exit;
  for _i := 0 to High(FTimers) do
  begin
    if FTimers[_i].Id = AId then
    begin
      for _j := _i to High(FTimers) - 1 do
        FTimers[_j] := FTimers[_j + 1];
      SetLength(FTimers, Length(FTimers) - 1);
      Break;
    end;
  end;
end;

function TScript134Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript134Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript134Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript134Script.Consume(const E: String);
begin
end;

procedure TScript134Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript134Script_JsTimer;
begin
  if Length(FTimers) = 0 then Exit;
  SetLength(_fired, 0);
  _newLen := 0;
  for _i := 0 to High(FTimers) do
  begin
    FTimers[_i].RemainingSec := FTimers[_i].RemainingSec - SecondsPassed;
    if FTimers[_i].RemainingSec <= 0.0001 then
    begin
      SetLength(_fired, Length(_fired) + 1);
      _fired[High(_fired)] := FTimers[_i];
    end
    else
    begin
      FTimers[_newLen] := FTimers[_i];
      Inc(_newLen);
    end;
  end;
  SetLength(FTimers, _newLen);

  for _i := 0 to High(_fired) do
  begin
    case _fired[_i].Kind of
      TScript134Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript134Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript134Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

function TScript134Script.NodeToStr(const Node: TX3DNode): String;
begin
  if Node = nil then Result := 'nil' else Result := Node.X3DName;
end;

procedure TScript134Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript134Script.OnNotif_newTranslation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  NewTranslation(Value, Time);
end;

procedure TScript134Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript134Script_MFStringArray;
begin
  if (Time.Seconds = FLastTime_newTranslation.Seconds) and (Time.PlusTicks = FLastTime_newTranslation.PlusTicks) then Exit;
  FLastTime_newTranslation := Time;
  FprotoValue_changed := (TSFVec3f(Value)).Value.X * FprotoScale;
  FDirty_protoValue_changed := True;
  SetLength(_mf0, 1);
  _mf0[0] := JsToFixed(FprotoValue_changed, 2);
  FprotoNumber_changed := _mf0;
  FDirty_protoNumber_changed := True;
  WriteLn('In newTranslation:');
  WriteLn(NodeToStr(Fshader));
  WriteLn((TSFVec3f(Value)).Value.X);
  WriteLn((TSFVec3f(Value)).Value.X);
  WriteLn(FprotoScale);
  WriteLn((TSFVec3f(Value)).Value.X * FprotoScale);
  WriteLn(FprotoParameterName);
  FlushOutputs(Time);
end;

procedure TbumpyfreewrlslidersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script134_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript134List);
    Prefix := 'Script134_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation' + LineEnding +
      'set_newTranslation=' + Prefix + 'set_newTranslation']);
    SetLength(CompiledScript134List, Idx + 1);
    CompiledScript134List[Idx] := TScript134Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbumpyfreewrlslidersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Shape'] := 4;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['DIS'] := 2;
X3D0.Meta['title'] := 'bumpyfreewrlsliders.x3d';
X3D0.Meta['description'] := 'Bumpy Orbitals with Sliders for FreeWRL';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https:/coderextreme.net/X3DJSONLD/src/main/data/bumpyfreewrlsliders.x3d';
X3D0.Meta['license'] := 'license.html';
Group17 := TGroupNode.Create;
{ LayerSet with two layers, navigation happens in layer 1 }
LayerSet18 := TLayerSetNode.Create;
LayerSet18.ActiveLayer := 1;
LayerSet18.SetOrder([1, 2]);
{ the first Layer contains the main scenery - "The Review of the Flower (DIS Multiuser)" }
{ the second layer contains the sliders that are moved with the user's display }
{ like a HUD (heads up display) }
Layer19 := TLayerNode.Create;
Layer19.Pickable := True;
Layer19.SetObjectType(['ALL']);
{ basic nodes, which might be present in any scene }
NavigationInfo20 := TNavigationInfoNode.Create;
NavigationInfo20.SetType(['EXAMINE', 'FLY', 'LOOKAT', 'ANY']);
NavigationInfo20.SetAvatarSize([0.25, 1.75, 0.75]);
Layer19.FdChildren.Add(NavigationInfo20);
DirectionalLight21 := TDirectionalLightNode.Create;
DirectionalLight21.AmbientIntensity := 0.2;
DirectionalLight21.Direction := Vector3(0, -1, 0);
Layer19.FdChildren.Add(DirectionalLight21);
DirectionalLight22 := TDirectionalLightNode.Create;
end;

procedure InitbumpyfreewrlslidersPart1;
begin
DirectionalLight22.AmbientIntensity := 0.2;
DirectionalLight22.Direction := Vector3(-1, -0.1, -1);
Layer19.FdChildren.Add(DirectionalLight22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.Description := 'My Overview';
Viewpoint23.FieldOfView := 1.570796;
Viewpoint23.Position := Vector3(0, 1.75, 60);
Layer19.FdChildren.Add(Viewpoint23);
{ this group contains the red/green/blue 3D crosshair }
Group24 := TGroupNode.Create;
{ Arrow X }
Transform25 := TTransformNode.Create;
Transform25.Translation := Vector3(25, 0, 0);
Transform25.Rotation := Vector4(0, 0, -1, 1.57);
Shape26 := TShapeNode.Create;
Cylinder27 := TCylinderNode.Create;
Cylinder27.X3DName := 'Shaft';
Cylinder27.Radius := 0.35;
Cylinder27.Height := 50;
Shape26.Geometry := Cylinder27;
Appearance28 := TAppearanceNode.Create;
Material29 := TMaterialNode.Create;
Material29.X3DName := 'RED';
Material29.DiffuseColor := Vector3(1, 0, 0);
Material29.EmissiveColor := Vector3(1, 0, 0);
Appearance28.Material := Material29;
Shape26.Appearance := Appearance28;
Transform25.FdChildren.Add(Shape26);
Group24.FdChildren.Add(Transform25);
Transform30 := TTransformNode.Create;
Transform30.Translation := Vector3(50, 0, 0);
Transform30.Rotation := Vector4(0, 0, -1, 1.57);
Shape31 := TShapeNode.Create;
Cone32 := TConeNode.Create;
Cone32.X3DName := 'Tip';
Cone32.BottomRadius := 0.8;
Cone32.Height := 3;
Shape31.Geometry := Cone32;
Appearance33 := TAppearanceNode.Create;
Appearance33.Material := Material29;
end;

procedure InitbumpyfreewrlslidersPart2;
begin
Shape31.Appearance := Appearance33;
Transform30.FdChildren.Add(Shape31);
Group24.FdChildren.Add(Transform30);
{ Arrow Y }
Transform35 := TTransformNode.Create;
Transform35.Translation := Vector3(0, 25, 0);
Shape36 := TShapeNode.Create;
Shape36.Geometry := Cylinder27;
Appearance38 := TAppearanceNode.Create;
Material39 := TMaterialNode.Create;
Material39.X3DName := 'GREEN';
Material39.DiffuseColor := Vector3(0, 1, 0);
Material39.EmissiveColor := Vector3(0, 1, 0);
Appearance38.Material := Material39;
Shape36.Appearance := Appearance38;
Transform35.FdChildren.Add(Shape36);
Group24.FdChildren.Add(Transform35);
Transform40 := TTransformNode.Create;
Transform40.Translation := Vector3(0, 50, 0);
Shape41 := TShapeNode.Create;
Shape41.Geometry := Cone32;
Appearance43 := TAppearanceNode.Create;
Appearance43.Material := Material39;
Shape41.Appearance := Appearance43;
Transform40.FdChildren.Add(Shape41);
Group24.FdChildren.Add(Transform40);
{ Arrow Z }
Transform45 := TTransformNode.Create;
Transform45.Translation := Vector3(0, 0, 25);
Transform45.Rotation := Vector4(1, 0, 0, 1.57);
Shape46 := TShapeNode.Create;
Shape46.Geometry := Cylinder27;
Appearance48 := TAppearanceNode.Create;
Material49 := TMaterialNode.Create;
Material49.X3DName := 'BLUE';
Material49.DiffuseColor := Vector3(0, 0, 1);
Material49.EmissiveColor := Vector3(0, 0, 1);
Appearance48.Material := Material49;
Shape46.Appearance := Appearance48;
Transform45.FdChildren.Add(Shape46);
end;

procedure InitbumpyfreewrlslidersPart3;
begin
Group24.FdChildren.Add(Transform45);
Transform50 := TTransformNode.Create;
Transform50.Translation := Vector3(0, 0, 50);
Transform50.Rotation := Vector4(1, 0, 0, 1.57);
Shape51 := TShapeNode.Create;
Shape51.Geometry := Cone32;
Appearance53 := TAppearanceNode.Create;
Appearance53.Material := Material49;
Shape51.Appearance := Appearance53;
Transform50.FdChildren.Add(Shape51);
Group24.FdChildren.Add(Transform50);
Layer19.FdChildren.Add(Group24);
{ the model that is being reviewed by the users of this scene }
Transform55 := TTransformNode.Create;
Transform55.X3DName := 'FlowerTransform';
{ <Inline DEF="Flower" url='"bumpyfreewrl.x3d"' /> }
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background56 := TBackgroundNode.Create;
Background56.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background56.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background56.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background56.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background56.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background56.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Transform55.FdChildren.Add(Background56);
Transform57 := TTransformNode.Create;
Shape58 := TShapeNode.Create;
Sphere59 := TSphereNode.Create;
Sphere59.Radius := 5;
Shape58.Geometry := Sphere59;
{ <IndexedFaceSet convex="false" DEF="Orbit" creaseAngle="0"> }
{ <Coordinate DEF="OrbitCoordinates"/> }
{ </IndexedFaceSet> }
Appearance60 := TAppearanceNode.Create;
Material61 := TMaterialNode.Create;
Material61.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material61.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance60.Material := Material61;
ComposedCubeMapTexture62 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture62.X3DName := 'texture';
end;

procedure InitbumpyfreewrlslidersPart4;
begin
ImageTexture63 := TImageTextureNode.Create;
ImageTexture63.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture62.Back := ImageTexture63;
ImageTexture64 := TImageTextureNode.Create;
ImageTexture64.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture62.Bottom := ImageTexture64;
ImageTexture65 := TImageTextureNode.Create;
ImageTexture65.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture62.Front := ImageTexture65;
ImageTexture66 := TImageTextureNode.Create;
ImageTexture66.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture62.Left := ImageTexture66;
ImageTexture67 := TImageTextureNode.Create;
ImageTexture67.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture62.Right := ImageTexture67;
ImageTexture68 := TImageTextureNode.Create;
ImageTexture68.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture62.Top := ImageTexture68;
Appearance60.Texture := ComposedCubeMapTexture62;
ComposedShader69 := TComposedShaderNode.Create;
ComposedShader69.X3DName := 'freewrlShader';
ComposedShader69.Language := slGLSL;
FieldVal70 := TSFInt32.Create(ComposedShader69, True, 'fw_textureCoordGenType', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFVec3f.Create(ComposedShader69, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader69.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TSFFloat.Create(ComposedShader69, True, 'bias', 0.5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TSFFloat.Create(ComposedShader69, True, 'scale', 0.5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFFloat.Create(ComposedShader69, True, 'power', 2);
ComposedShader69.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFFloat.Create(ComposedShader69, True, 'a', 15);
ComposedShader69.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFFloat.Create(ComposedShader69, True, 'b', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFFloat.Create(ComposedShader69, True, 'c', 20);
ComposedShader69.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFFloat.Create(ComposedShader69, True, 'd', 20);
ComposedShader69.AddCustomFieldOrEvent(FieldVal78);
end;

procedure InitbumpyfreewrlslidersPart5;
begin
FieldVal79 := TSFFloat.Create(ComposedShader69, True, 'tdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(ComposedShader69, True, 'pdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal80);
{ <field name='cube' type='SFNode' accessType="inputOutput"> }
{ <ComposedCubeMapTexture USE="texture"/> }
{ </field> }
ShaderPart81 := TShaderPartNode.Create;
ShaderPart81.ShaderType := stVertex;
ShaderPart81.FieldOrEvent('url', True).IsClauseNamesAdd('vertex');
ComposedShader69.FdParts.Add(ShaderPart81);
ShaderPart82 := TShaderPartNode.Create;
ShaderPart82.ShaderType := stFragment;
ShaderPart82.FieldOrEvent('url', True).IsClauseNamesAdd('fragment');
ComposedShader69.FdParts.Add(ShaderPart82);
Appearance60.FdShaders.Add(ComposedShader69);
{ <ComposedShader DEF="freewrlShader" language="GLSL"> }
{ <field name='fw_textureCoordGenType' accessType='inputOutput' type='SFInt32' value='0'></field> }
{ <field name='chromaticDispertion' accessType='initializeOnly' type='SFVec3f' value='0.98 1.0 1.033'></field> }
{ <field name='bias' type='SFFloat' accessType='inputOutput' value='0.5'></field> }
{ <field name='scale' type='SFFloat' accessType='inputOutput' value='0.5'></field> }
{ <field name='power' type='SFFloat' accessType='inputOutput' value='2'></field> }
{ <field name='a' type='SFFloat' accessType='inputOutput' value='15'></field> }
{ <field name='b' type='SFFloat' accessType='inputOutput' value='5'></field> }
{ <field name='c' type='SFFloat' accessType='inputOutput' value='20'></field> }
{ <field name='d' type='SFFloat' accessType='inputOutput' value='20'></field> }
{ <field name='tdelta' type='SFFloat' accessType='inputOutput' value='0'></field> }
{ <field name='pdelta' type='SFFloat' accessType='inputOutput' value='0'></field> }
{ <ShaderPart type='VERTEX'> }
{ <IS> }
{ <connect nodeField="url" protoField="vertex"/> }
{ </IS> }
{ </ShaderPart> }
{ <ShaderPart type='FRAGMENT'> }
{ <IS> }
{ <connect nodeField="url" protoField="fragment"/> }
{ </IS> }
{ </ShaderPart> }
{ </ComposedShader> }
Shape58.Appearance := Appearance60;
end;

procedure InitbumpyfreewrlslidersPart6;
begin
Transform57.FdChildren.Add(Shape58);
Transform55.FdChildren.Add(Transform57);
Layer19.FdChildren.Add(Transform55);
{ <Script DEF="OrbitScript"> }
{ <field accessType="inputOutput" name="coordinates" type="MFVec3f"/> }
{ <field accessType="outputOnly" name="coordIndexes" type="MFInt32"/> }
{ <field name='a' type='SFFloat' accessType='inputOutput' value='10'></field> }
{ <field name='b' type='SFFloat' accessType='inputOutput' value='10'></field> }
{ <field name='c' type='SFFloat' accessType='inputOutput' value='2'></field> }
{ <field name='d' type='SFFloat' accessType='inputOutput' value='2'></field> }
{ <field name='pdelta' type='SFFloat' accessType='inputOutput' value='0'></field> }
{ <field name='tdelta' type='SFFloat' accessType='inputOutput' value='0'></field> }
(* <![CDATA[ecmascript: function initialize() { var resolution = 300; var theta = 0.0; var phi = 0.0; var delta = (2 * 3.141592653) / (resolution-1); var crds = new MFVec3f(); for ( i = 0; i < resolution; i++) { for ( j = 0; j < resolution; j++) { var rho = a + b * Math.cos(c * theta + tdelta) * Math.cos(d * phi + pdelta); crds.push(new SFVec3f( rho * Math.cos(phi) * Math.cos(theta), rho * Math.cos(phi) * Math.sin(theta), rho * Math.sin(phi) )); theta += delta; } phi += delta; } coordinates = crds; var cis = new MFInt32(); for ( i = 0; i < resolution-1; i++) { for ( j = 0; j < resolution-1; j++) { cis.push(i*resolution+j); cis.push(i*resolution+j+1); cis.push((i+1)*resolution+j+1); cis.push((i+1)*resolution+j); cis.push(-1); } } coordIndexes = cis; } ]]></Script> *)
{ <ROUTE fromField="coordIndexes" fromNode="OrbitScript" toField="set_coordIndex" toNode="Orbit"/> }
{ <ROUTE fromField="coordinates" fromNode="OrbitScript" toField="set_point" toNode="OrbitCoordinates"/> }
{ DIS multiuser facilities }
DISEntityManager83 := TDISEntityManagerNode.Create;
DISEntityManager83.X3DName := 'EntityManager';
DISEntityTypeMapping84 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping84.Category := 77;
DISEntityTypeMapping84.Specific := 1;
DISEntityTypeMapping84.SetUrl(['../data/Leif8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Leif8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping84);
DISEntityTypeMapping85 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping85.Category := 77;
DISEntityTypeMapping85.Specific := 2;
DISEntityTypeMapping85.SetUrl(['../data/Lily8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Lily8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping85);
DISEntityTypeMapping86 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping86.Category := 77;
DISEntityTypeMapping86.Specific := 3;
DISEntityTypeMapping86.SetUrl(['../data/Tufani8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Tufani8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping86);
DISEntityTypeMapping87 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping87.Category := 77;
DISEntityTypeMapping87.Specific := 4;
DISEntityTypeMapping87.SetUrl(['../data/Gramps8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Gramps8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping87);
Layer19.FdChildren.Add(DISEntityManager83);
Collision88 := TCollisionNode.Create;
end;

procedure InitbumpyfreewrlslidersPart7;
begin
Group89 := TGroupNode.Create;
Group89.X3DName := 'AvatarHolder';
Collision88.Proxy := Group89;
Layer19.FdChildren.Add(Collision88);
{ ROUTE EntityManager.addedEntities TO AvatarHolder.addChildren }
Layer19.AddRoute(DISEntityManager83.EventAddedEntities, Group89.EventAddChildren);
{ ROUTE EntityManager.removedEntities TO AvatarHolder.removeChildren }
Layer19.AddRoute(DISEntityManager83.EventRemovedEntities, Group89.EventRemoveChildren);
LayerSet18.FdLayers.Add(Layer19);
LayoutLayer92 := TLayoutLayerNode.Create;
LayoutLayer92.Pickable := True;
LayoutLayer92.SetObjectType(['ALL']);
{ positioning the LayoutLayer }
{ clipping the LayoutLayer }
{ the content (children) of the LayoutLayer }
{ first, the slider for scaling the model }
Transform93 := TTransformNode.Create;
Transform93.Translation := Vector3(0, 0, -3);
Shape94 := TShapeNode.Create;
Appearance95 := TAppearanceNode.Create;
Material96 := TMaterialNode.Create;
Material96.DiffuseColor := Vector3(0.1, 0.1, 0.1);
Material96.Transparency := 1;
Appearance95.Material := Material96;
Shape94.Appearance := Appearance95;
Box97 := TBoxNode.Create;
Box97.Size := Vector3(100, 100, 0.02);
Shape94.Geometry := Box97;
Transform93.FdChildren.Add(Shape94);
LayoutLayer92.FdChildren.Add(Transform93);
Transform98 := TTransformNode.Create;
Transform98.X3DName := 'equationTransform';
Transform99 := TTransformNode.Create;
Transform99.Translation := Vector3(0, 0, -20);
Shape100 := TShapeNode.Create;
Text101 := TTextNode.Create;
Text101.X3DName := 'equation';
Text101.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle102 := TFontStyleNode.Create;
FontStyle102.Size := 0.09;
end;

procedure InitbumpyfreewrlslidersPart8;
begin
Text101.FontStyle := FontStyle102;
Shape100.Geometry := Text101;
Appearance103 := TAppearanceNode.Create;
Material104 := TMaterialNode.Create;
Material104.DiffuseColor := Vector3(0, 1, 1);
Appearance103.Material := Material104;
Shape100.Appearance := Appearance103;
Transform99.FdChildren.Add(Shape100);
Transform98.FdChildren.Add(Transform99);
LayoutLayer92.FdChildren.Add(Transform98);
ProtoDeclare105 := CreateEmptyPrototype('SliderProto');
ProtoDeclare105.X3DName := 'SliderProto';
FieldVal107 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl107 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl107.FieldOrEvent := FieldVal107;
FieldVal107.ParentInterfaceDeclaration := FieldDecl107;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl107);
FieldVal108 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl108 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl108.FieldOrEvent := FieldVal108;
FieldVal108.ParentInterfaceDeclaration := FieldDecl108;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl108);
FieldVal109 := TSFVec3f.Create(nil, True, 'sensorTranslation', Vector3(0, 0, 0));
FieldDecl109 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl109.FieldOrEvent := FieldVal109;
FieldVal109.ParentInterfaceDeclaration := FieldDecl109;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl109);
FieldVal110 := TSFVec3f.Create(nil, True, 'numberTranslation', Vector3(0.2, 0, 0));
FieldDecl110 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl110.FieldOrEvent := FieldVal110;
FieldVal110.ParentInterfaceDeclaration := FieldDecl110;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl110);
FieldVal111 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl111 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl111.FieldOrEvent := FieldVal111;
FieldVal111.ParentInterfaceDeclaration := FieldDecl111;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl111);
FieldVal112 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl112 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl112.FieldOrEvent := FieldVal112;
end;

procedure InitbumpyfreewrlslidersPart9;
begin
FieldVal112.ParentInterfaceDeclaration := FieldDecl112;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl112);
FieldVal113 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl113 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl113.FieldOrEvent := FieldVal113;
FieldVal113.ParentInterfaceDeclaration := FieldDecl113;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl113);
FieldVal114 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl114 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl114.FieldOrEvent := FieldVal114;
FieldVal114.ParentInterfaceDeclaration := FieldDecl114;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl114);
Group116 := TGroupNode.Create;
Transform117 := TTransformNode.Create;
Transform117.X3DName := 'protoSlider';
Transform117.Translation := Vector3(0, 0.7, 0);
Transform117.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform118 := TTransformNode.Create;
Transform118.X3DName := 'protoTransform';
Transform118.Translation := Vector3(0, 0, 0.1);
Transform118.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
PlaneSensor119 := TPlaneSensorNode.Create;
PlaneSensor119.X3DName := 'protoSensor';
PlaneSensor119.MaxPosition := Vector2(2, 0);
Transform118.FdChildren.Add(PlaneSensor119);
Transform120 := TTransformNode.Create;
Transform120.Translation := Vector3(0, 0, 0);
TouchSensor121 := TTouchSensorNode.Create;
TouchSensor121.X3DName := 'protoTS';
Transform120.FdChildren.Add(TouchSensor121);
Transform118.FdChildren.Add(Transform120);
Transform122 := TTransformNode.Create;
Shape123 := TShapeNode.Create;
Text124 := TTextNode.Create;
Text124.X3DName := 'protoText';
Text124.SetText(['a=']);
Text124.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
FontStyle125 := TFontStyleNode.Create;
FontStyle125.Size := 0.2;
Text124.FontStyle := FontStyle125;
end;

procedure InitbumpyfreewrlslidersPart10;
begin
Shape123.Geometry := Text124;
Appearance126 := TAppearanceNode.Create;
Material127 := TMaterialNode.Create;
Material127.DiffuseColor := Vector3(1, 1, 1);
Appearance126.Material := Material127;
Shape123.Appearance := Appearance126;
Transform122.FdChildren.Add(Shape123);
Transform128 := TTransformNode.Create;
Transform128.FieldOrEvent('translation', True).IsClauseNamesAdd('numberTranslation');
Shape129 := TShapeNode.Create;
Text130 := TTextNode.Create;
Text130.X3DName := 'protoNumber';
Text130.SetText(['0']);
FontStyle131 := TFontStyleNode.Create;
FontStyle131.Size := 0.2;
Text130.FontStyle := FontStyle131;
Shape129.Geometry := Text130;
Appearance132 := TAppearanceNode.Create;
Material133 := TMaterialNode.Create;
Material133.DiffuseColor := Vector3(1, 1, 1);
Appearance132.Material := Material133;
Shape129.Appearance := Appearance132;
Transform128.FdChildren.Add(Shape129);
Transform122.FdChildren.Add(Transform128);
Transform118.FdChildren.Add(Transform122);
Transform117.FdChildren.Add(Transform118);
Group116.FdChildren.Add(Transform117);
Script134 := TScriptNode.Create;
Script134.X3DName := 'protoValueTransformerScript';
Script134.DirectOutput := True;
Script134.MustEvaluate := True;
FieldVal135 := TSFFloat.Create(Script134, True, 'protoScale', 30);
Script134.AddCustomFieldOrEvent(FieldVal135);
FieldVal136 := TSFNode.CreateUndefined(Script134, True, 'shader');
Script134.AddCustomFieldOrEvent(FieldVal136);
FieldVal137 := TSFVec3f.Create(Script134, True, 'newTranslation', Vector3(1, 1, 1));
Script134.AddCustomFieldOrEvent(FieldVal137);
FieldVal138 := TSFFloat.Create(Script134, True, 'protoValue_changed', 1);
Script134.AddCustomFieldOrEvent(FieldVal138);
FieldVal139 := TMFString.Create(Script134, True, 'protoNumber_changed', ['0.0']);
end;

procedure InitbumpyfreewrlslidersPart11;
begin
Script134.AddCustomFieldOrEvent(FieldVal139);
FieldVal140 := TSFString.Create(Script134, True, 'protoParameterName', 'a');
Script134.AddCustomFieldOrEvent(FieldVal140);
Script134.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script134.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script134.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script134.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script134_newTranslation' + LineEnding +
  'set_newTranslation=Script134_set_newTranslation']);
Group116.FdChildren.Add(Script134);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
Group116.AddRoute(PlaneSensor119.AnyEvent('translation_changed', True), Transform118.FdTranslation.EventIn);
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
Group116.AddRoute(PlaneSensor119.AnyEvent('translation_changed', True), FieldVal137.EventIn);
{ ROUTE protoValueTransformerScript.protoNumber_changed TO protoNumber.string }
Group116.AddRoute(FieldVal139.EventOut, Text130.FdString.EventIn);
ProtoDeclare105.Node.FdChildren.Add(Group116);
X3D0.AddPrototype(ProtoDeclare105);
ProtoInstance144 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance144.X3DName := 'aPI';
if ProtoInstance144.Field('sliderTranslation') <> nil then (ProtoInstance144.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if ProtoInstance144.Field('transformTranslation') <> nil then (ProtoInstance144.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance144.Field('sensorTranslation') <> nil then (ProtoInstance144.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance144.Field('numberTranslation') <> nil then (ProtoInstance144.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance144.Field('textString') <> nil then (ProtoInstance144.Field('textString') as TMFString).Send(['a=']);
if ProtoInstance144.Field('parameterName') <> nil then (ProtoInstance144.Field('parameterName') as TSFString).Value := 'a';
if ProtoInstance144.Field('parameterScale') <> nil then (ProtoInstance144.Field('parameterScale') as TSFFloat).Value := 30;
if ProtoInstance144.Field('shaderNode') <> nil then (ProtoInstance144.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance144Inst := ProtoInstance144.Instantiate;
LayoutLayer92.FdChildren.Add(ProtoInstance144Inst);
ProtoInstance154 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance154.X3DName := 'bPI';
if ProtoInstance154.Field('sliderTranslation') <> nil then (ProtoInstance154.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if ProtoInstance154.Field('transformTranslation') <> nil then (ProtoInstance154.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance154.Field('sensorTranslation') <> nil then (ProtoInstance154.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance154.Field('numberTranslation') <> nil then (ProtoInstance154.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance154.Field('textString') <> nil then (ProtoInstance154.Field('textString') as TMFString).Send(['b=']);
if ProtoInstance154.Field('parameterName') <> nil then (ProtoInstance154.Field('parameterName') as TSFString).Value := 'b';
if ProtoInstance154.Field('parameterScale') <> nil then (ProtoInstance154.Field('parameterScale') as TSFFloat).Value := 30;
if ProtoInstance154.Field('shaderNode') <> nil then (ProtoInstance154.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance154Inst := ProtoInstance154.Instantiate;
LayoutLayer92.FdChildren.Add(ProtoInstance154Inst);
end;

procedure InitbumpyfreewrlslidersPart12;
begin
ProtoInstance164 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance164.X3DName := 'cPI';
if ProtoInstance164.Field('sliderTranslation') <> nil then (ProtoInstance164.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if ProtoInstance164.Field('transformTranslation') <> nil then (ProtoInstance164.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance164.Field('sensorTranslation') <> nil then (ProtoInstance164.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance164.Field('numberTranslation') <> nil then (ProtoInstance164.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance164.Field('textString') <> nil then (ProtoInstance164.Field('textString') as TMFString).Send(['c=']);
if ProtoInstance164.Field('parameterName') <> nil then (ProtoInstance164.Field('parameterName') as TSFString).Value := 'c';
if ProtoInstance164.Field('parameterScale') <> nil then (ProtoInstance164.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance164.Field('shaderNode') <> nil then (ProtoInstance164.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance164Inst := ProtoInstance164.Instantiate;
LayoutLayer92.FdChildren.Add(ProtoInstance164Inst);
ProtoInstance174 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance174.X3DName := 'dPI';
if ProtoInstance174.Field('sliderTranslation') <> nil then (ProtoInstance174.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if ProtoInstance174.Field('transformTranslation') <> nil then (ProtoInstance174.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance174.Field('sensorTranslation') <> nil then (ProtoInstance174.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance174.Field('numberTranslation') <> nil then (ProtoInstance174.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance174.Field('textString') <> nil then (ProtoInstance174.Field('textString') as TMFString).Send(['d=']);
if ProtoInstance174.Field('parameterName') <> nil then (ProtoInstance174.Field('parameterName') as TSFString).Value := 'd';
if ProtoInstance174.Field('parameterScale') <> nil then (ProtoInstance174.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance174.Field('shaderNode') <> nil then (ProtoInstance174.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance174Inst := ProtoInstance174.Instantiate;
LayoutLayer92.FdChildren.Add(ProtoInstance174Inst);
ProtoInstance184 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance184.X3DName := 'tdeltaPI';
if ProtoInstance184.Field('sliderTranslation') <> nil then (ProtoInstance184.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if ProtoInstance184.Field('transformTranslation') <> nil then (ProtoInstance184.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance184.Field('sensorTranslation') <> nil then (ProtoInstance184.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance184.Field('numberTranslation') <> nil then (ProtoInstance184.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.8, 0, 0);
if ProtoInstance184.Field('textString') <> nil then (ProtoInstance184.Field('textString') as TMFString).Send(['tdelta=']);
if ProtoInstance184.Field('parameterName') <> nil then (ProtoInstance184.Field('parameterName') as TSFString).Value := 'tdelta';
if ProtoInstance184.Field('parameterScale') <> nil then (ProtoInstance184.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance184.Field('shaderNode') <> nil then (ProtoInstance184.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance184Inst := ProtoInstance184.Instantiate;
LayoutLayer92.FdChildren.Add(ProtoInstance184Inst);
ProtoInstance194 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance194.X3DName := 'pdeltaPI';
if ProtoInstance194.Field('sliderTranslation') <> nil then (ProtoInstance194.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if ProtoInstance194.Field('transformTranslation') <> nil then (ProtoInstance194.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
end;

procedure InitbumpyfreewrlslidersPart13;
begin
if ProtoInstance194.Field('sensorTranslation') <> nil then (ProtoInstance194.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance194.Field('numberTranslation') <> nil then (ProtoInstance194.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.8, 0, 0);
if ProtoInstance194.Field('textString') <> nil then (ProtoInstance194.Field('textString') as TMFString).Send(['pdelta=']);
if ProtoInstance194.Field('parameterName') <> nil then (ProtoInstance194.Field('parameterName') as TSFString).Value := 'pdelta';
if ProtoInstance194.Field('parameterScale') <> nil then (ProtoInstance194.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance194.Field('shaderNode') <> nil then (ProtoInstance194.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance194Inst := ProtoInstance194.Instantiate;
LayoutLayer92.FdChildren.Add(ProtoInstance194Inst);
Layout204 := TLayoutNode.Create;
Layout204.SetAlign(['LEFT', 'BOTTOM']);
Layout204.SetOffset([-0.5, 0]);
LayoutLayer92.Layout := Layout204;
Viewport205 := TViewportNode.Create;
LayoutLayer92.FdViewport.Value := Viewport205;
LayerSet18.FdLayers.Add(LayoutLayer92);
Group17.FdChildren.Add(LayerSet18);
X3D0.AddChildren([Group17]);
end;

function Createbumpyfreewrlsliders: TX3DRootNode;
var
  Binder: TbumpyfreewrlslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript134List) do
    FreeAndNil(CompiledScript134List[_i]);
  SetLength(CompiledScript134List, 0);
  InitbumpyfreewrlslidersPart0;
  InitbumpyfreewrlslidersPart1;
  InitbumpyfreewrlslidersPart2;
  InitbumpyfreewrlslidersPart3;
  InitbumpyfreewrlslidersPart4;
  InitbumpyfreewrlslidersPart5;
  InitbumpyfreewrlslidersPart6;
  InitbumpyfreewrlslidersPart7;
  InitbumpyfreewrlslidersPart8;
  InitbumpyfreewrlslidersPart9;
  InitbumpyfreewrlslidersPart10;
  InitbumpyfreewrlslidersPart11;
  InitbumpyfreewrlslidersPart12;
  InitbumpyfreewrlslidersPart13;
  Binder := TbumpyfreewrlslidersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbumpyfreewrlslidersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript134List) do
  begin
    CompiledScript134List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachbumpyfreewrlslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript134List) do
  begin
    CompiledScript134List[_i].Detach;
    FreeAndNil(CompiledScript134List[_i]);
  end;
  SetLength(CompiledScript134List, 0);
end;

procedure UpdatebumpyfreewrlslidersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript134List) do
    CompiledScript134List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyfreewrlslidersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript134List) > 0 do
  begin
    FreeAndNil(CompiledScript134List[High(CompiledScript134List)]);
    SetLength(CompiledScript134List, Length(CompiledScript134List) - 1);
  end;
end.
