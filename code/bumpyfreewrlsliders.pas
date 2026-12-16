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
  TScript46Script_JsTimerKind = (TScript46Script_tkSayLater, TScript46Script_tkDelayedBeep, TScript46Script_tkGeneric);
  TScript46Script_JsTimer = record
    Id: Integer;
    Kind: TScript46Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript46Script_JsTimerArray = array of TScript46Script_JsTimer;
  TScript46Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript46Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript46Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript46Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript46Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript46Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript46Script_MFStringArray = array of String;
  TScript46Script = class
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
    FprotoNumber_changed: TScript46Script_MFStringArray;
    FField_protoNumber_changed: TMFString;
    FBack_protoNumber_changed: TMFString;
    FDirty_protoNumber_changed: Boolean;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    FLastTime_newTranslation: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript46Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript46Script_JsBeepEvent;
    FOnSpeak: TScript46Script_JsSpeechEvent;
    FOnStopSpeech: TScript46Script_JsStopSpeechEvent;
    FOnSaveText: TScript46Script_JsSaveTextEvent;
    FOnApplyImport: TScript46Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript46Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    function NodeToStr(const Node: TX3DNode): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_shader: TSFNode = nil; const AField_newTranslation: TSFVec3f = nil; const AField_protoValue_changed: TSFFloat = nil; const AField_protoNumber_changed: TMFString = nil; const AField_protoParameterName: TSFString = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript46Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript46Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript46Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript46Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript46Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript46Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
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
  Group16: TGroupNode;
  ProtoDeclare17: TX3DPrototype;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFVec3f;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFVec3f;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFVec3f;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFVec3f;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TMFString;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFString;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFFloat;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFNode;
  Group28: TGroupNode;
  Transform29: TTransformNode;
  Transform30: TTransformNode;
  PlaneSensor31: TPlaneSensorNode;
  Transform32: TTransformNode;
  TouchSensor33: TTouchSensorNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  Text38: TTextNode;
  FontStyle39: TFontStyleNode;
  Transform40: TTransformNode;
  Shape41: TShapeNode;
  Appearance42: TAppearanceNode;
  Material43: TMaterialNode;
  Text44: TTextNode;
  FontStyle45: TFontStyleNode;
  Script46: TScriptNode;
  FieldVal47: TSFFloat;
  FieldVal48: TSFNode;
  FieldVal49: TSFVec3f;
  FieldVal50: TSFFloat;
  FieldVal51: TMFString;
  FieldVal52: TSFString;
  CompiledScript46List: array of TScript46Script;
  LayerSet56: TLayerSetNode;
  Layer57: TLayerNode;
  NavigationInfo58: TNavigationInfoNode;
  DirectionalLight59: TDirectionalLightNode;
  DirectionalLight60: TDirectionalLightNode;
  Viewpoint61: TViewpointNode;
  Group62: TGroupNode;
  Transform63: TTransformNode;
  Shape64: TShapeNode;
  Appearance65: TAppearanceNode;
  Material66: TMaterialNode;
  Cylinder67: TCylinderNode;
  Transform68: TTransformNode;
  Shape69: TShapeNode;
  Appearance70: TAppearanceNode;
  Cone72: TConeNode;
  Transform73: TTransformNode;
  Shape74: TShapeNode;
  Appearance75: TAppearanceNode;
  Material76: TMaterialNode;
  Transform78: TTransformNode;
  Shape79: TShapeNode;
  Appearance80: TAppearanceNode;
  Transform83: TTransformNode;
  Shape84: TShapeNode;
  Appearance85: TAppearanceNode;
  Material86: TMaterialNode;
  Transform88: TTransformNode;
  Shape89: TShapeNode;
  Appearance90: TAppearanceNode;
  Transform93: TTransformNode;
  Background94: TBackgroundNode;
  Transform95: TTransformNode;
  Shape96: TShapeNode;
  Appearance97: TAppearanceNode;
  Material98: TMaterialNode;
  ComposedCubeMapTexture99: TComposedCubeMapTextureNode;
  ImageTexture100: TImageTextureNode;
  ImageTexture101: TImageTextureNode;
  ImageTexture102: TImageTextureNode;
  ImageTexture103: TImageTextureNode;
  ImageTexture104: TImageTextureNode;
  ImageTexture105: TImageTextureNode;
  ComposedShader106: TComposedShaderNode;
  ShaderPart107: TShaderPartNode;
  ShaderPart108: TShaderPartNode;
  FieldVal109: TSFInt32;
  FieldVal110: TSFVec3f;
  FieldVal111: TSFFloat;
  FieldVal112: TSFFloat;
  FieldVal113: TSFFloat;
  FieldVal114: TSFFloat;
  FieldVal115: TSFFloat;
  FieldVal116: TSFFloat;
  FieldVal117: TSFFloat;
  FieldVal118: TSFFloat;
  FieldVal119: TSFFloat;
  Sphere120: TSphereNode;
  DISEntityManager121: TDISEntityManagerNode;
  DISEntityTypeMapping122: TDISEntityTypeMappingNode;
  DISEntityTypeMapping123: TDISEntityTypeMappingNode;
  DISEntityTypeMapping124: TDISEntityTypeMappingNode;
  DISEntityTypeMapping125: TDISEntityTypeMappingNode;
  Collision126: TCollisionNode;
  Group127: TGroupNode;
  LayoutLayer128: TLayoutLayerNode;
  Layout129: TLayoutNode;
  Viewport130: TViewportNode;
  Transform131: TTransformNode;
  Shape132: TShapeNode;
  Appearance133: TAppearanceNode;
  Material134: TMaterialNode;
  Box135: TBoxNode;
  Transform136: TTransformNode;
  Transform137: TTransformNode;
  Shape138: TShapeNode;
  Appearance139: TAppearanceNode;
  Material140: TMaterialNode;
  Text141: TTextNode;
  FontStyle142: TFontStyleNode;
  ProtoInstance143: TX3DPrototypeNode;
  ProtoInstance143Inst: TX3DNode;
  ProtoInstance147: TX3DPrototypeNode;
  ProtoInstance147Inst: TX3DNode;
  ProtoInstance154: TX3DPrototypeNode;
  ProtoInstance154Inst: TX3DNode;
  ProtoInstance162: TX3DPrototypeNode;
  ProtoInstance162Inst: TX3DNode;
  ProtoInstance170: TX3DPrototypeNode;
  ProtoInstance170Inst: TX3DNode;
  ProtoInstance178: TX3DPrototypeNode;
  ProtoInstance178Inst: TX3DNode;

constructor TScript46Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_shader: TSFNode = nil; const AField_newTranslation: TSFVec3f = nil; const AField_protoValue_changed: TSFFloat = nil; const AField_protoNumber_changed: TMFString = nil; const AField_protoParameterName: TSFString = nil);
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

class function TScript46Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript46Script;
begin
  Result := TScript46Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.FieldOrEvent('newTranslation') as TSFVec3f, AScriptNode.FieldOrEvent('protoValue_changed') as TSFFloat, AScriptNode.FieldOrEvent('protoNumber_changed') as TMFString, AScriptNode.FieldOrEvent('protoParameterName') as TSFString);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript46Script.Destroy;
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

procedure TScript46Script.Detach;
begin
  FScriptNode := nil;
  if FField_newTranslation <> nil then
  begin
    FField_newTranslation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_newTranslation);
    FField_newTranslation := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript46Script.FlushOutputs(const Time: TX3DTime);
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

function TScript46Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript46Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript46Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript46Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript46Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript46Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript46Script.JsSpeechCancel;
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

function TScript46Script.JsSetTimeout(const AKind: TScript46Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript46Script.JsClearTimeout(const AId: Integer);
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

function TScript46Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript46Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript46Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript46Script.Consume(const E: String);
begin
end;

procedure TScript46Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript46Script_JsTimer;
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
      TScript46Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript46Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript46Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

function TScript46Script.NodeToStr(const Node: TX3DNode): String;
begin
  if Node = nil then Result := 'nil' else Result := Node.X3DName;
end;

procedure TScript46Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript46Script.OnNotif_newTranslation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  NewTranslation(Value, Time);
end;

procedure TScript46Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript46Script_MFStringArray;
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
  if Pos('=Script46_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript46List);
    Prefix := 'Script46_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation' + LineEnding +
      'set_newTranslation=' + Prefix + 'set_newTranslation']);
    SetLength(CompiledScript46List, Idx + 1);
    CompiledScript46List[Idx] := TScript46Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbumpyfreewrlslidersPart0;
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
X3D0.Components['Shape'] := 4;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['DIS'] := 2;
X3D0.Meta['title'] := 'bumpyfreewrlsliders.x3d';
X3D0.Meta['description'] := 'Bumpy Orbitals with Sliders for FreeWRL';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https:/coderextreme.net/X3DJSONLD/src/main/data/bumpyfreewrlsliders.x3d';
Group16 := TGroupNode.Create;
ProtoDeclare17 := CreateEmptyPrototype('SliderProto');
ProtoDeclare17.X3DName := 'SliderProto';
FieldVal19 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFVec3f.CreateUndefined(nil, True, 'transformTranslation');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFVec3f.CreateUndefined(nil, True, 'sensorTranslation');
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFVec3f.Create(nil, True, 'numberTranslation', Vector3(0.2, 0, 0));
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
end;

procedure InitbumpyfreewrlslidersPart1;
begin
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl26);
Group28 := TGroupNode.Create;
Transform29 := TTransformNode.Create;
Transform29.X3DName := 'protoSlider';
Transform30 := TTransformNode.Create;
Transform30.X3DName := 'protoTransform';
PlaneSensor31 := TPlaneSensorNode.Create;
PlaneSensor31.X3DName := 'protoSensor';
PlaneSensor31.MaxPosition := Vector2(2, 0);
Transform30.FdChildren.Add(PlaneSensor31);
Transform32 := TTransformNode.Create;
TouchSensor33 := TTouchSensorNode.Create;
TouchSensor33.X3DName := 'protoTS';
Transform32.FdChildren.Add(TouchSensor33);
Transform30.FdChildren.Add(Transform32);
Transform34 := TTransformNode.Create;
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(1, 1, 1);
end;

procedure InitbumpyfreewrlslidersPart2;
begin
Appearance36.Material := Material37;
Shape35.Appearance := Appearance36;
Text38 := TTextNode.Create;
Text38.X3DName := 'protoText';
FontStyle39 := TFontStyleNode.Create;
FontStyle39.Size := 0.2;
Text38.FontStyle := FontStyle39;
Text38.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
Shape35.Geometry := Text38;
Transform34.FdChildren.Add(Shape35);
Transform40 := TTransformNode.Create;
Shape41 := TShapeNode.Create;
Appearance42 := TAppearanceNode.Create;
Material43 := TMaterialNode.Create;
Material43.DiffuseColor := Vector3(1, 1, 1);
Appearance42.Material := Material43;
Shape41.Appearance := Appearance42;
Text44 := TTextNode.Create;
Text44.X3DName := 'protoNumber';
Text44.SetText(['0']);
FontStyle45 := TFontStyleNode.Create;
FontStyle45.Size := 0.2;
Text44.FontStyle := FontStyle45;
Shape41.Geometry := Text44;
Transform40.FdChildren.Add(Shape41);
Transform40.FieldOrEvent('translation', True).IsClauseNamesAdd('numberTranslation');
Transform34.FdChildren.Add(Transform40);
Transform30.FdChildren.Add(Transform34);
Transform30.FieldOrEvent('translation', True).IsClauseNamesAdd('transformTranslation');
Transform30.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
Transform29.FdChildren.Add(Transform30);
Transform29.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Group28.FdChildren.Add(Transform29);
Script46 := TScriptNode.Create;
Script46.X3DName := 'protoValueTransformerScript';
Script46.DirectOutput := True;
Script46.MustEvaluate := True;
FieldVal47 := TSFFloat.CreateUndefined(Script46, True, 'protoScale');
Script46.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFNode.CreateUndefined(Script46, True, 'shader');
end;

procedure InitbumpyfreewrlslidersPart3;
begin
Script46.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFVec3f.Create(Script46, True, 'newTranslation', Vector3(1, 1, 1));
Script46.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.Create(Script46, True, 'protoValue_changed', 1);
Script46.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TMFString.Create(Script46, True, 'protoNumber_changed', ['0.0']);
Script46.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFString.CreateUndefined(Script46, True, 'protoParameterName');
Script46.AddCustomFieldOrEvent(FieldVal52);
Script46.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script46.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script46.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script46.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script46_newTranslation' + LineEnding +
  'set_newTranslation=Script46_set_newTranslation']);
Group28.FdChildren.Add(Script46);
ProtoDeclare17.Node.FdChildren.Add(Group28);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
ProtoDeclare17.Node.AddRoute(PlaneSensor31.AnyEvent('translation_changed', True), Transform30.FdTranslation.EventIn);
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.set_newTranslation }
ProtoDeclare17.Node.AddRoute(PlaneSensor31.AnyEvent('translation_changed', True), FieldVal49.EventIn);
{ ROUTE protoValueTransformerScript.protoNumber_changed_changed TO protoNumber.set_string }
ProtoDeclare17.Node.AddRoute(FieldVal51.EventOut, Text44.FdString.EventIn);
X3D0.AddPrototype(ProtoDeclare17);
LayerSet56 := TLayerSetNode.Create;
LayerSet56.ActiveLayer := 1;
LayerSet56.SetOrder([1, 2]);
Layer57 := TLayerNode.Create;
NavigationInfo58 := TNavigationInfoNode.Create;
NavigationInfo58.SetType(['EXAMINE', 'FLY', 'LOOKAT', 'ANY']);
NavigationInfo58.SetAvatarSize([0.25, 1.75, 0.75]);
Layer57.FdChildren.Add(NavigationInfo58);
DirectionalLight59 := TDirectionalLightNode.Create;
DirectionalLight59.AmbientIntensity := 0.2;
DirectionalLight59.Direction := Vector3(0, -1, 0);
Layer57.FdChildren.Add(DirectionalLight59);
DirectionalLight60 := TDirectionalLightNode.Create;
DirectionalLight60.AmbientIntensity := 0.2;
DirectionalLight60.Direction := Vector3(-1, -0.1, -1);
Layer57.FdChildren.Add(DirectionalLight60);
Viewpoint61 := TViewpointNode.Create;
Viewpoint61.Description := 'My Overview';
end;

procedure InitbumpyfreewrlslidersPart4;
begin
Viewpoint61.Position := Vector3(0, 1.75, 60);
Viewpoint61.FieldOfView := 1.570796;
Layer57.FdChildren.Add(Viewpoint61);
Group62 := TGroupNode.Create;
Transform63 := TTransformNode.Create;
Transform63.Translation := Vector3(25, 0, 0);
Transform63.Rotation := Vector4(0, 0, -1, 1.57);
Shape64 := TShapeNode.Create;
Appearance65 := TAppearanceNode.Create;
Material66 := TMaterialNode.Create;
Material66.X3DName := 'RED';
Material66.DiffuseColor := Vector3(1, 0, 0);
Material66.EmissiveColor := Vector3(1, 0, 0);
Appearance65.Material := Material66;
Shape64.Appearance := Appearance65;
Cylinder67 := TCylinderNode.Create;
Cylinder67.X3DName := 'Shaft';
Cylinder67.Height := 50;
Cylinder67.Radius := 0.35;
Shape64.Geometry := Cylinder67;
Transform63.FdChildren.Add(Shape64);
Group62.FdChildren.Add(Transform63);
Transform68 := TTransformNode.Create;
Transform68.Translation := Vector3(50, 0, 0);
Transform68.Rotation := Vector4(0, 0, -1, 1.57);
Shape69 := TShapeNode.Create;
Appearance70 := TAppearanceNode.Create;
Appearance70.Material := Material66;
Shape69.Appearance := Appearance70;
Cone72 := TConeNode.Create;
Cone72.X3DName := 'Tip';
Cone72.Height := 3;
Cone72.BottomRadius := 0.8;
Shape69.Geometry := Cone72;
Transform68.FdChildren.Add(Shape69);
Group62.FdChildren.Add(Transform68);
Transform73 := TTransformNode.Create;
Transform73.Translation := Vector3(0, 25, 0);
Shape74 := TShapeNode.Create;
Appearance75 := TAppearanceNode.Create;
end;

procedure InitbumpyfreewrlslidersPart5;
begin
Material76 := TMaterialNode.Create;
Material76.X3DName := 'GREEN';
Material76.DiffuseColor := Vector3(0, 1, 0);
Material76.EmissiveColor := Vector3(0, 1, 0);
Appearance75.Material := Material76;
Shape74.Appearance := Appearance75;
Shape74.Geometry := Cylinder67;
Transform73.FdChildren.Add(Shape74);
Group62.FdChildren.Add(Transform73);
Transform78 := TTransformNode.Create;
Transform78.Translation := Vector3(0, 50, 0);
Shape79 := TShapeNode.Create;
Appearance80 := TAppearanceNode.Create;
Appearance80.Material := Material76;
Shape79.Appearance := Appearance80;
Shape79.Geometry := Cone72;
Transform78.FdChildren.Add(Shape79);
Group62.FdChildren.Add(Transform78);
Transform83 := TTransformNode.Create;
Transform83.Translation := Vector3(0, 0, 25);
Transform83.Rotation := Vector4(1, 0, 0, 1.57);
Shape84 := TShapeNode.Create;
Appearance85 := TAppearanceNode.Create;
Material86 := TMaterialNode.Create;
Material86.X3DName := 'BLUE';
Material86.DiffuseColor := Vector3(0, 0, 1);
Material86.EmissiveColor := Vector3(0, 0, 1);
Appearance85.Material := Material86;
Shape84.Appearance := Appearance85;
Shape84.Geometry := Cylinder67;
Transform83.FdChildren.Add(Shape84);
Group62.FdChildren.Add(Transform83);
Transform88 := TTransformNode.Create;
Transform88.Translation := Vector3(0, 0, 50);
Transform88.Rotation := Vector4(1, 0, 0, 1.57);
Shape89 := TShapeNode.Create;
Appearance90 := TAppearanceNode.Create;
Appearance90.Material := Material86;
Shape89.Appearance := Appearance90;
Shape89.Geometry := Cone72;
end;

procedure InitbumpyfreewrlslidersPart6;
begin
Transform88.FdChildren.Add(Shape89);
Group62.FdChildren.Add(Transform88);
Layer57.FdChildren.Add(Group62);
Transform93 := TTransformNode.Create;
Transform93.X3DName := 'FlowerTransform';
Background94 := TBackgroundNode.Create;
Background94.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background94.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background94.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background94.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background94.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background94.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Transform93.FdChildren.Add(Background94);
Transform95 := TTransformNode.Create;
Shape96 := TShapeNode.Create;
Appearance97 := TAppearanceNode.Create;
Material98 := TMaterialNode.Create;
Material98.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material98.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance97.Material := Material98;
ComposedCubeMapTexture99 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture99.X3DName := 'texture';
ImageTexture100 := TImageTextureNode.Create;
ImageTexture100.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture99.Front := ImageTexture100;
ImageTexture101 := TImageTextureNode.Create;
ImageTexture101.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture99.Back := ImageTexture101;
ImageTexture102 := TImageTextureNode.Create;
ImageTexture102.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture99.Left := ImageTexture102;
ImageTexture103 := TImageTextureNode.Create;
ImageTexture103.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture99.Right := ImageTexture103;
ImageTexture104 := TImageTextureNode.Create;
ImageTexture104.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture99.Top := ImageTexture104;
ImageTexture105 := TImageTextureNode.Create;
ImageTexture105.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture99.Bottom := ImageTexture105;
end;

procedure InitbumpyfreewrlslidersPart7;
begin
Appearance97.Texture := ComposedCubeMapTexture99;
ComposedShader106 := TComposedShaderNode.Create;
ComposedShader106.X3DName := 'freewrlShader';
ComposedShader106.Language := slGLSL;
ShaderPart107 := TShaderPartNode.Create;
ComposedShader106.FdParts.Add(ShaderPart107);
ShaderPart108 := TShaderPartNode.Create;
ShaderPart108.ShaderType := stFragment;
ComposedShader106.FdParts.Add(ShaderPart108);
FieldVal109 := TSFInt32.CreateUndefined(ComposedShader106, True, 'fw_textureCoordGenType');
ComposedShader106.AddCustomFieldOrEvent(FieldVal109);
FieldVal110 := TSFVec3f.Create(ComposedShader106, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader106.AddCustomFieldOrEvent(FieldVal110);
FieldVal111 := TSFFloat.Create(ComposedShader106, True, 'bias', 0.5);
ComposedShader106.AddCustomFieldOrEvent(FieldVal111);
FieldVal112 := TSFFloat.Create(ComposedShader106, True, 'scale', 0.5);
ComposedShader106.AddCustomFieldOrEvent(FieldVal112);
FieldVal113 := TSFFloat.Create(ComposedShader106, True, 'power', 2);
ComposedShader106.AddCustomFieldOrEvent(FieldVal113);
FieldVal114 := TSFFloat.Create(ComposedShader106, True, 'a', 15);
ComposedShader106.AddCustomFieldOrEvent(FieldVal114);
FieldVal115 := TSFFloat.Create(ComposedShader106, True, 'b', 5);
ComposedShader106.AddCustomFieldOrEvent(FieldVal115);
FieldVal116 := TSFFloat.Create(ComposedShader106, True, 'c', 20);
ComposedShader106.AddCustomFieldOrEvent(FieldVal116);
FieldVal117 := TSFFloat.Create(ComposedShader106, True, 'd', 20);
ComposedShader106.AddCustomFieldOrEvent(FieldVal117);
FieldVal118 := TSFFloat.CreateUndefined(ComposedShader106, True, 'tdelta');
ComposedShader106.AddCustomFieldOrEvent(FieldVal118);
FieldVal119 := TSFFloat.CreateUndefined(ComposedShader106, True, 'pdelta');
ComposedShader106.AddCustomFieldOrEvent(FieldVal119);
Appearance97.FdShaders.Add(ComposedShader106);
Shape96.Appearance := Appearance97;
Sphere120 := TSphereNode.Create;
Sphere120.Radius := 5;
Shape96.Geometry := Sphere120;
Transform95.FdChildren.Add(Shape96);
Transform93.FdChildren.Add(Transform95);
Layer57.FdChildren.Add(Transform93);
DISEntityManager121 := TDISEntityManagerNode.Create;
end;

procedure InitbumpyfreewrlslidersPart8;
begin
DISEntityManager121.X3DName := 'EntityManager';
DISEntityTypeMapping122 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping122.SetUrl(['../data/Leif8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Leif8Final.x3d']);
DISEntityTypeMapping122.Category := 77;
DISEntityTypeMapping122.Specific := 1;
DISEntityManager121.FdChildren.Add(DISEntityTypeMapping122);
DISEntityTypeMapping123 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping123.SetUrl(['../data/Lily8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Lily8Final.x3d']);
DISEntityTypeMapping123.Category := 77;
DISEntityTypeMapping123.Specific := 2;
DISEntityManager121.FdChildren.Add(DISEntityTypeMapping123);
DISEntityTypeMapping124 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping124.SetUrl(['../data/Tufani8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Tufani8Final.x3d']);
DISEntityTypeMapping124.Category := 77;
DISEntityTypeMapping124.Specific := 3;
DISEntityManager121.FdChildren.Add(DISEntityTypeMapping124);
DISEntityTypeMapping125 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping125.SetUrl(['../data/Gramps8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Gramps8Final.x3d']);
DISEntityTypeMapping125.Category := 77;
DISEntityTypeMapping125.Specific := 4;
DISEntityManager121.FdChildren.Add(DISEntityTypeMapping125);
Layer57.FdChildren.Add(DISEntityManager121);
Collision126 := TCollisionNode.Create;
Group127 := TGroupNode.Create;
Group127.X3DName := 'AvatarHolder';
Collision126.Proxy := Group127;
Layer57.FdChildren.Add(Collision126);
LayerSet56.FdLayers.Add(Layer57);
LayoutLayer128 := TLayoutLayerNode.Create;
Layout129 := TLayoutNode.Create;
Layout129.SetAlign(['LEFT', 'BOTTOM']);
Layout129.SetOffset([-0.5, 0]);
LayoutLayer128.Layout := Layout129;
Viewport130 := TViewportNode.Create;
LayoutLayer128.FdViewport.Value := Viewport130;
Transform131 := TTransformNode.Create;
Transform131.Translation := Vector3(0, 0, -3);
Shape132 := TShapeNode.Create;
Appearance133 := TAppearanceNode.Create;
Material134 := TMaterialNode.Create;
end;

procedure InitbumpyfreewrlslidersPart9;
begin
Material134.DiffuseColor := Vector3(0.1, 0.1, 0.1);
Material134.Transparency := 1;
Appearance133.Material := Material134;
Shape132.Appearance := Appearance133;
Box135 := TBoxNode.Create;
Box135.Size := Vector3(100, 100, 0.02);
Shape132.Geometry := Box135;
Transform131.FdChildren.Add(Shape132);
LayoutLayer128.FdChildren.Add(Transform131);
Transform136 := TTransformNode.Create;
Transform136.X3DName := 'equationTransform';
Transform137 := TTransformNode.Create;
Transform137.Translation := Vector3(0, 0, -20);
Shape138 := TShapeNode.Create;
Appearance139 := TAppearanceNode.Create;
Material140 := TMaterialNode.Create;
Material140.DiffuseColor := Vector3(0, 1, 1);
Appearance139.Material := Material140;
Shape138.Appearance := Appearance139;
Text141 := TTextNode.Create;
Text141.X3DName := 'equation';
Text141.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle142 := TFontStyleNode.Create;
FontStyle142.Size := 0.09;
Text141.FontStyle := FontStyle142;
Shape138.Geometry := Text141;
Transform137.FdChildren.Add(Shape138);
Transform136.FdChildren.Add(Transform137);
LayoutLayer128.FdChildren.Add(Transform136);
ProtoInstance143 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance143.X3DName := 'aPI';
if ProtoInstance143.Field('numberTranslation') <> nil then (ProtoInstance143.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance143.Field('shaderNode') <> nil then (ProtoInstance143.Field('shaderNode') as TSFNode).Value := ComposedShader106;
ProtoInstance143Inst := ProtoInstance143.Instantiate;
LayoutLayer128.FdChildren.Add(ProtoInstance143Inst);
ProtoInstance147 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance147.X3DName := 'bPI';
if ProtoInstance147.Field('sliderTranslation') <> nil then (ProtoInstance147.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if ProtoInstance147.Field('numberTranslation') <> nil then (ProtoInstance147.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance147.Field('textString') <> nil then (ProtoInstance147.Field('textString') as TMFString).Send(['b=']);
end;

procedure InitbumpyfreewrlslidersPart10;
begin
if ProtoInstance147.Field('parameterName') <> nil then (ProtoInstance147.Field('parameterName') as TSFString).Value := 'b';
if ProtoInstance147.Field('shaderNode') <> nil then (ProtoInstance147.Field('shaderNode') as TSFNode).Value := ComposedShader106;
ProtoInstance147Inst := ProtoInstance147.Instantiate;
LayoutLayer128.FdChildren.Add(ProtoInstance147Inst);
ProtoInstance154 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance154.X3DName := 'cPI';
if ProtoInstance154.Field('sliderTranslation') <> nil then (ProtoInstance154.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if ProtoInstance154.Field('numberTranslation') <> nil then (ProtoInstance154.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance154.Field('textString') <> nil then (ProtoInstance154.Field('textString') as TMFString).Send(['c=']);
if ProtoInstance154.Field('parameterName') <> nil then (ProtoInstance154.Field('parameterName') as TSFString).Value := 'c';
if ProtoInstance154.Field('parameterScale') <> nil then (ProtoInstance154.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance154.Field('shaderNode') <> nil then (ProtoInstance154.Field('shaderNode') as TSFNode).Value := ComposedShader106;
ProtoInstance154Inst := ProtoInstance154.Instantiate;
LayoutLayer128.FdChildren.Add(ProtoInstance154Inst);
ProtoInstance162 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance162.X3DName := 'dPI';
if ProtoInstance162.Field('sliderTranslation') <> nil then (ProtoInstance162.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if ProtoInstance162.Field('numberTranslation') <> nil then (ProtoInstance162.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if ProtoInstance162.Field('textString') <> nil then (ProtoInstance162.Field('textString') as TMFString).Send(['d=']);
if ProtoInstance162.Field('parameterName') <> nil then (ProtoInstance162.Field('parameterName') as TSFString).Value := 'd';
if ProtoInstance162.Field('parameterScale') <> nil then (ProtoInstance162.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance162.Field('shaderNode') <> nil then (ProtoInstance162.Field('shaderNode') as TSFNode).Value := ComposedShader106;
ProtoInstance162Inst := ProtoInstance162.Instantiate;
LayoutLayer128.FdChildren.Add(ProtoInstance162Inst);
ProtoInstance170 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance170.X3DName := 'tdeltaPI';
if ProtoInstance170.Field('sliderTranslation') <> nil then (ProtoInstance170.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if ProtoInstance170.Field('numberTranslation') <> nil then (ProtoInstance170.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.8, 0, 0);
if ProtoInstance170.Field('textString') <> nil then (ProtoInstance170.Field('textString') as TMFString).Send(['tdelta=']);
if ProtoInstance170.Field('parameterName') <> nil then (ProtoInstance170.Field('parameterName') as TSFString).Value := 'tdelta';
if ProtoInstance170.Field('parameterScale') <> nil then (ProtoInstance170.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance170.Field('shaderNode') <> nil then (ProtoInstance170.Field('shaderNode') as TSFNode).Value := ComposedShader106;
ProtoInstance170Inst := ProtoInstance170.Instantiate;
LayoutLayer128.FdChildren.Add(ProtoInstance170Inst);
ProtoInstance178 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance178.X3DName := 'pdeltaPI';
if ProtoInstance178.Field('sliderTranslation') <> nil then (ProtoInstance178.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if ProtoInstance178.Field('numberTranslation') <> nil then (ProtoInstance178.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.8, 0, 0);
if ProtoInstance178.Field('textString') <> nil then (ProtoInstance178.Field('textString') as TMFString).Send(['pdelta=']);
if ProtoInstance178.Field('parameterName') <> nil then (ProtoInstance178.Field('parameterName') as TSFString).Value := 'pdelta';
end;

procedure InitbumpyfreewrlslidersPart11;
begin
if ProtoInstance178.Field('parameterScale') <> nil then (ProtoInstance178.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance178.Field('shaderNode') <> nil then (ProtoInstance178.Field('shaderNode') as TSFNode).Value := ComposedShader106;
ProtoInstance178Inst := ProtoInstance178.Instantiate;
LayoutLayer128.FdChildren.Add(ProtoInstance178Inst);
LayerSet56.FdLayers.Add(LayoutLayer128);
Group16.FdChildren.Add(LayerSet56);
{ ROUTE EntityManager.addedEntities TO AvatarHolder.addChildren }
Group16.AddRoute(DISEntityManager121.EventAddedEntities, Group127.EventAddChildren);
{ ROUTE EntityManager.removedEntities TO AvatarHolder.removeChildren }
Group16.AddRoute(DISEntityManager121.EventRemovedEntities, Group127.EventRemoveChildren);
X3D0.AddChildren([Group16]);
end;

function Createbumpyfreewrlsliders: TX3DRootNode;
var
  Binder: TbumpyfreewrlslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript46List) do
    FreeAndNil(CompiledScript46List[_i]);
  SetLength(CompiledScript46List, 0);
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
  for _i := 0 to High(CompiledScript46List) do
  begin
    CompiledScript46List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachbumpyfreewrlslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript46List) do
  begin
    CompiledScript46List[_i].Detach;
    FreeAndNil(CompiledScript46List[_i]);
  end;
  SetLength(CompiledScript46List, 0);
end;

procedure UpdatebumpyfreewrlslidersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript46List) do
    CompiledScript46List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyfreewrlslidersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript46List) > 0 do
  begin
    FreeAndNil(CompiledScript46List[High(CompiledScript46List)]);
    SetLength(CompiledScript46List, Length(CompiledScript46List) - 1);
  end;
end.
