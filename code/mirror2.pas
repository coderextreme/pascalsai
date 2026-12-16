unit mirror2;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createmirror2: TX3DRootNode;
procedure Registermirror2Scripts(const Scene: TCastleSceneCore);
procedure Detachmirror2Scripts;
procedure Updatemirror2Scripts(const SecondsPassed: Single);
function HandleKeymirror2Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

type
  TScript45Script_JsTimerKind = (TScript45Script_tkSayLater, TScript45Script_tkDelayedBeep, TScript45Script_tkGeneric);
  TScript45Script_JsTimer = record
    Id: Integer;
    Kind: TScript45Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript45Script_JsTimerArray = array of TScript45Script_JsTimer;
  TScript45Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript45Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript45Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript45Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript45Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript45Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript45Script_MFStringArray = array of String;
  TScript45Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FfrontUrls: TScript45Script_MFStringArray;
    FbackUrls: TScript45Script_MFStringArray;
    FleftUrls: TScript45Script_MFStringArray;
    FrightUrls: TScript45Script_MFStringArray;
    FtopUrls: TScript45Script_MFStringArray;
    FbottomUrls: TScript45Script_MFStringArray;
    Ffront_changed: TScript45Script_MFStringArray;
    FEvent_front_changed: TX3DEvent;
    FBack_front_changed: TMFString;
    FDirty_front_changed: Boolean;
    Fback_changed: TScript45Script_MFStringArray;
    FEvent_back_changed: TX3DEvent;
    FBack_back_changed: TMFString;
    FDirty_back_changed: Boolean;
    Fleft_changed: TScript45Script_MFStringArray;
    FEvent_left_changed: TX3DEvent;
    FBack_left_changed: TMFString;
    FDirty_left_changed: Boolean;
    Fright_changed: TScript45Script_MFStringArray;
    FEvent_right_changed: TX3DEvent;
    FBack_right_changed: TMFString;
    FDirty_right_changed: Boolean;
    Ftop_changed: TScript45Script_MFStringArray;
    FEvent_top_changed: TX3DEvent;
    FBack_top_changed: TMFString;
    FDirty_top_changed: Boolean;
    Fbottom_changed: TScript45Script_MFStringArray;
    FEvent_bottom_changed: TX3DEvent;
    FBack_bottom_changed: TMFString;
    FDirty_bottom_changed: Boolean;
    Fold: Int32;
    FField_old: TSFInt32;
    FBack_old: TSFInt32;
    FDirty_old: Boolean;
    FMasterGain: Single;
    FTimers: TScript45Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript45Script_JsBeepEvent;
    FOnSpeak: TScript45Script_JsSpeechEvent;
    FOnStopSpeech: TScript45Script_JsStopSpeechEvent;
    FOnSaveText: TScript45Script_JsSaveTextEvent;
    FOnApplyImport: TScript45Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript45Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AEvent_front_changed: TX3DEvent = nil; const AEvent_back_changed: TX3DEvent = nil; const AEvent_left_changed: TX3DEvent = nil; const AEvent_right_changed: TX3DEvent = nil; const AEvent_top_changed: TX3DEvent = nil; const AEvent_bottom_changed: TX3DEvent = nil; const AField_old: TSFInt32 = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript45Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript45Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript45Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript45Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript45Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript45Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tmirror2ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  Viewpoint15: TViewpointNode;
  Background16: TBackgroundNode;
  Transform17: TTransformNode;
  Shape18: TShapeNode;
  Appearance19: TAppearanceNode;
  Material20: TMaterialNode;
  ComposedCubeMapTexture21: TComposedCubeMapTextureNode;
  ImageTexture22: TImageTextureNode;
  ImageTexture23: TImageTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ComposedShader28: TComposedShaderNode;
  ShaderPart29: TShaderPartNode;
  ShaderPart30: TShaderPartNode;
  FieldVal31: TSFVec3f;
  FieldVal32: TSFInt32;
  FieldVal33: TSFFloat;
  FieldVal34: TSFFloat;
  FieldVal35: TSFFloat;
  ComposedShader36: TComposedShaderNode;
  ShaderPart37: TShaderPartNode;
  ShaderPart38: TShaderPartNode;
  FieldVal39: TSFVec3f;
  FieldVal40: TSFInt32;
  FieldVal41: TSFFloat;
  FieldVal42: TSFFloat;
  FieldVal43: TSFFloat;
  Sphere44: TSphereNode;
  Script45: TScriptNode;
  FieldVal46: TMFString;
  FieldVal47: TMFString;
  FieldVal48: TMFString;
  FieldVal49: TMFString;
  FieldVal50: TMFString;
  FieldVal51: TMFString;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  FieldVal58: TX3DEvent;
  FieldVal59: TSFInt32;
  CompiledScript45List: array of TScript45Script;
  TimeSensor60: TTimeSensorNode;

constructor TScript45Script.Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AEvent_front_changed: TX3DEvent = nil; const AEvent_back_changed: TX3DEvent = nil; const AEvent_left_changed: TX3DEvent = nil; const AEvent_right_changed: TX3DEvent = nil; const AEvent_top_changed: TX3DEvent = nil; const AEvent_bottom_changed: TX3DEvent = nil; const AField_old: TSFInt32 = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FfrontUrls := nil;
  FbackUrls := nil;
  FleftUrls := nil;
  FrightUrls := nil;
  FtopUrls := nil;
  FbottomUrls := nil;
  Ffront_changed := nil;
  FEvent_front_changed := nil;
  FBack_front_changed := TMFString.CreateUndefined(nil, False, 'front_changed');
  FDirty_front_changed := False;
  Fback_changed := nil;
  FEvent_back_changed := nil;
  FBack_back_changed := TMFString.CreateUndefined(nil, False, 'back_changed');
  FDirty_back_changed := False;
  Fleft_changed := nil;
  FEvent_left_changed := nil;
  FBack_left_changed := TMFString.CreateUndefined(nil, False, 'left_changed');
  FDirty_left_changed := False;
  Fright_changed := nil;
  FEvent_right_changed := nil;
  FBack_right_changed := TMFString.CreateUndefined(nil, False, 'right_changed');
  FDirty_right_changed := False;
  Ftop_changed := nil;
  FEvent_top_changed := nil;
  FBack_top_changed := TMFString.CreateUndefined(nil, False, 'top_changed');
  FDirty_top_changed := False;
  Fbottom_changed := nil;
  FEvent_bottom_changed := nil;
  FBack_bottom_changed := TMFString.CreateUndefined(nil, False, 'bottom_changed');
  FDirty_bottom_changed := False;
  Fold := 0;
  FField_old := nil;
  FBack_old := TSFInt32.Create(nil, False, 'old', 0);
  FDirty_old := False;
  if AField_frontUrls <> nil then
  begin
    SetLength(FfrontUrls, AField_frontUrls.Items.Count);
    for _i := 0 to AField_frontUrls.Items.Count - 1 do
      FfrontUrls[_i] := AField_frontUrls.Items[_i];
  end;
  if AField_backUrls <> nil then
  begin
    SetLength(FbackUrls, AField_backUrls.Items.Count);
    for _i := 0 to AField_backUrls.Items.Count - 1 do
      FbackUrls[_i] := AField_backUrls.Items[_i];
  end;
  if AField_leftUrls <> nil then
  begin
    SetLength(FleftUrls, AField_leftUrls.Items.Count);
    for _i := 0 to AField_leftUrls.Items.Count - 1 do
      FleftUrls[_i] := AField_leftUrls.Items[_i];
  end;
  if AField_rightUrls <> nil then
  begin
    SetLength(FrightUrls, AField_rightUrls.Items.Count);
    for _i := 0 to AField_rightUrls.Items.Count - 1 do
      FrightUrls[_i] := AField_rightUrls.Items[_i];
  end;
  if AField_topUrls <> nil then
  begin
    SetLength(FtopUrls, AField_topUrls.Items.Count);
    for _i := 0 to AField_topUrls.Items.Count - 1 do
      FtopUrls[_i] := AField_topUrls.Items[_i];
  end;
  if AField_bottomUrls <> nil then
  begin
    SetLength(FbottomUrls, AField_bottomUrls.Items.Count);
    for _i := 0 to AField_bottomUrls.Items.Count - 1 do
      FbottomUrls[_i] := AField_bottomUrls.Items[_i];
  end;
  FEvent_front_changed := AEvent_front_changed;
  FEvent_back_changed := AEvent_back_changed;
  FEvent_left_changed := AEvent_left_changed;
  FEvent_right_changed := AEvent_right_changed;
  FEvent_top_changed := AEvent_top_changed;
  FEvent_bottom_changed := AEvent_bottom_changed;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
end;

class function TScript45Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript45Script;
begin
  Result := TScript45Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('frontUrls') as TMFString, AScriptNode.FieldOrEvent('backUrls') as TMFString, AScriptNode.FieldOrEvent('leftUrls') as TMFString, AScriptNode.FieldOrEvent('rightUrls') as TMFString, AScriptNode.FieldOrEvent('topUrls') as TMFString, AScriptNode.FieldOrEvent('bottomUrls') as TMFString, AScriptNode.AnyEvent('front_changed'), AScriptNode.AnyEvent('back_changed'), AScriptNode.AnyEvent('left_changed'), AScriptNode.AnyEvent('right_changed'), AScriptNode.AnyEvent('top_changed'), AScriptNode.AnyEvent('bottom_changed'), AScriptNode.FieldOrEvent('old') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript45Script.Destroy;
begin
  FreeAndNil(FBack_front_changed);
  FreeAndNil(FBack_back_changed);
  FreeAndNil(FBack_left_changed);
  FreeAndNil(FBack_right_changed);
  FreeAndNil(FBack_top_changed);
  FreeAndNil(FBack_bottom_changed);
  FreeAndNil(FBack_old);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript45Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript45Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_front_changed then
  begin
    FDirty_front_changed := False;
    if FEvent_front_changed <> nil then
    begin
      FBack_front_changed.Items.Clear;
      for _i := 0 to High(Ffront_changed) do FBack_front_changed.Items.Add(Ffront_changed[_i]);
      FEvent_front_changed.Send(FBack_front_changed, Time);
    end;
  end;
  if FDirty_back_changed then
  begin
    FDirty_back_changed := False;
    if FEvent_back_changed <> nil then
    begin
      FBack_back_changed.Items.Clear;
      for _i := 0 to High(Fback_changed) do FBack_back_changed.Items.Add(Fback_changed[_i]);
      FEvent_back_changed.Send(FBack_back_changed, Time);
    end;
  end;
  if FDirty_left_changed then
  begin
    FDirty_left_changed := False;
    if FEvent_left_changed <> nil then
    begin
      FBack_left_changed.Items.Clear;
      for _i := 0 to High(Fleft_changed) do FBack_left_changed.Items.Add(Fleft_changed[_i]);
      FEvent_left_changed.Send(FBack_left_changed, Time);
    end;
  end;
  if FDirty_right_changed then
  begin
    FDirty_right_changed := False;
    if FEvent_right_changed <> nil then
    begin
      FBack_right_changed.Items.Clear;
      for _i := 0 to High(Fright_changed) do FBack_right_changed.Items.Add(Fright_changed[_i]);
      FEvent_right_changed.Send(FBack_right_changed, Time);
    end;
  end;
  if FDirty_top_changed then
  begin
    FDirty_top_changed := False;
    if FEvent_top_changed <> nil then
    begin
      FBack_top_changed.Items.Clear;
      for _i := 0 to High(Ftop_changed) do FBack_top_changed.Items.Add(Ftop_changed[_i]);
      FEvent_top_changed.Send(FBack_top_changed, Time);
    end;
  end;
  if FDirty_bottom_changed then
  begin
    FDirty_bottom_changed := False;
    if FEvent_bottom_changed <> nil then
    begin
      FBack_bottom_changed.Items.Clear;
      for _i := 0 to High(Fbottom_changed) do FBack_bottom_changed.Items.Add(Fbottom_changed[_i]);
      FEvent_bottom_changed.Send(FBack_bottom_changed, Time);
    end;
  end;
  if FDirty_old then
  begin
    FDirty_old := False;
    if FField_old <> nil then
    begin
      FField_old.Value := Fold;
      FBack_old.Value := Fold;
      if (FField_old.ParentNode is TX3DNode) and (TX3DNode(FField_old.ParentNode).Scene <> nil) then
        FField_old.EventOut.Send(FBack_old, TX3DNode(FField_old.ParentNode).Scene.NextEventTime)
      else
        FField_old.EventOut.Send(FBack_old, Time);
    end;
  end;
end;

function TScript45Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript45Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript45Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript45Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript45Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript45Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript45Script.JsSpeechCancel;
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

function TScript45Script.JsSetTimeout(const AKind: TScript45Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript45Script.JsClearTimeout(const AId: Integer);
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

function TScript45Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript45Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript45Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript45Script.Consume(const E: String);
begin
end;

procedure TScript45Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript45Script_JsTimer;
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
      TScript45Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript45Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript45Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript45Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  side: Integer;
begin
  side := Floor((TSFFloat(Value)).Value * Length(FfrontUrls));
  if side > Length(FfrontUrls) - 1 then
  begin
    side := 0;
  end;
  if side <> Fold then
  begin
    Fold := side;
    FDirty_old := True;
    if (0) >= Length(Ffront_changed) then SetLength(Ffront_changed, (0) + 1);
    Ffront_changed[0] := FfrontUrls[side];
    FDirty_front_changed := True;
    if (0) >= Length(Fback_changed) then SetLength(Fback_changed, (0) + 1);
    Fback_changed[0] := FbackUrls[side];
    FDirty_back_changed := True;
    if (0) >= Length(Fleft_changed) then SetLength(Fleft_changed, (0) + 1);
    Fleft_changed[0] := FleftUrls[side];
    FDirty_left_changed := True;
    if (0) >= Length(Fright_changed) then SetLength(Fright_changed, (0) + 1);
    Fright_changed[0] := FrightUrls[side];
    FDirty_right_changed := True;
    if (0) >= Length(Ftop_changed) then SetLength(Ftop_changed, (0) + 1);
    Ftop_changed[0] := FtopUrls[side];
    FDirty_top_changed := True;
    if (0) >= Length(Fbottom_changed) then SetLength(Fbottom_changed, (0) + 1);
    Fbottom_changed[0] := FbottomUrls[side];
    FDirty_bottom_changed := True;
  end;
  FlushOutputs(Time);
end;

procedure Tmirror2ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script45_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript45List);
    Prefix := 'Script45_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript45List, Idx + 1);
    CompiledScript45List[Idx] := TScript45Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initmirror2Part0;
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
X3D0.Meta['title'] := 'mirror2.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group14 := TGroupNode.Create;
Viewpoint15 := TViewpointNode.Create;
Viewpoint15.Description := 'Switch background and images texture';
Viewpoint15.Position := Vector3(0, 5, 100);
Group14.FdChildren.Add(Viewpoint15);
Background16 := TBackgroundNode.Create;
Background16.X3DName := 'cube';
Background16.SetFrontUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
Background16.SetBackUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
Background16.SetLeftUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
Background16.SetRightUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
Background16.SetTopUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
Background16.SetBottomUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
Group14.FdChildren.Add(Background16);
Transform17 := TTransformNode.Create;
Shape18 := TShapeNode.Create;
Appearance19 := TAppearanceNode.Create;
Material20 := TMaterialNode.Create;
Material20.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material20.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance19.Material := Material20;
ComposedCubeMapTexture21 := TComposedCubeMapTextureNode.Create;
ImageTexture22 := TImageTextureNode.Create;
ImageTexture22.X3DName := 'frontShader';
end;

procedure Initmirror2Part1;
begin
ImageTexture22.SetUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
ComposedCubeMapTexture21.Front := ImageTexture22;
ImageTexture23 := TImageTextureNode.Create;
ImageTexture23.X3DName := 'backShader';
ImageTexture23.SetUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
ComposedCubeMapTexture21.Back := ImageTexture23;
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.X3DName := 'leftShader';
ImageTexture24.SetUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
ComposedCubeMapTexture21.Left := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.X3DName := 'rightShader';
ImageTexture25.SetUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
ComposedCubeMapTexture21.Right := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.X3DName := 'topShader';
ImageTexture26.SetUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
ComposedCubeMapTexture21.Top := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.X3DName := 'bottomShader';
ImageTexture27.SetUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
ComposedCubeMapTexture21.Bottom := ImageTexture27;
Appearance19.Texture := ComposedCubeMapTexture21;
ComposedShader28 := TComposedShaderNode.Create;
ComposedShader28.X3DName := 'x_ite';
ComposedShader28.Language := slGLSL;
ShaderPart29 := TShaderPartNode.Create;
ShaderPart29.SetUrl(['../shaders/x_ite.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs']);
ComposedShader28.FdParts.Add(ShaderPart29);
ShaderPart30 := TShaderPartNode.Create;
ShaderPart30.ShaderType := stFragment;
ShaderPart30.SetUrl(['../shaders/x_itemix.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_itemix.fs']);
ComposedShader28.FdParts.Add(ShaderPart30);
FieldVal31 := TSFVec3f.Create(ComposedShader28, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader28.AddCustomFieldOrEvent(FieldVal31);
FieldVal32 := TSFInt32.CreateUndefined(ComposedShader28, True, 'cube');
ComposedShader28.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFFloat.Create(ComposedShader28, True, 'bias', 0.5);
ComposedShader28.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.Create(ComposedShader28, True, 'scale', 0.5);
end;

procedure Initmirror2Part2;
begin
ComposedShader28.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.Create(ComposedShader28, True, 'power', 2);
ComposedShader28.AddCustomFieldOrEvent(FieldVal35);
Appearance19.FdShaders.Add(ComposedShader28);
ComposedShader36 := TComposedShaderNode.Create;
ComposedShader36.X3DName := 'x3dom';
ComposedShader36.Language := slGLSL;
ShaderPart37 := TShaderPartNode.Create;
ShaderPart37.SetUrl(['../shaders/x3dom.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom.vs']);
ComposedShader36.FdParts.Add(ShaderPart37);
ShaderPart38 := TShaderPartNode.Create;
ShaderPart38.ShaderType := stFragment;
ShaderPart38.SetUrl(['../shaders/mix.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/mix.fs']);
ComposedShader36.FdParts.Add(ShaderPart38);
FieldVal39 := TSFVec3f.Create(ComposedShader36, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader36.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFInt32.CreateUndefined(ComposedShader36, True, 'cube');
ComposedShader36.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.Create(ComposedShader36, True, 'bias', 0.5);
ComposedShader36.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.Create(ComposedShader36, True, 'scale', 0.5);
ComposedShader36.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.Create(ComposedShader36, True, 'power', 2);
ComposedShader36.AddCustomFieldOrEvent(FieldVal43);
Appearance19.FdShaders.Add(ComposedShader36);
Shape18.Appearance := Appearance19;
Sphere44 := TSphereNode.Create;
Sphere44.Radius := 30;
Shape18.Geometry := Sphere44;
Transform17.FdChildren.Add(Shape18);
Script45 := TScriptNode.Create;
Script45.X3DName := 'UrlSelector';
Script45.DirectOutput := True;
FieldVal46 := TMFString.Create(Script45, False, 'frontUrls', ['../resources/images/all_probes/beach_cross/beach_front.png', '../resources/images/all_probes/building_cross/building_front.png', '../resources/images/all_probes/campus_cross/campus_front.png', '../resources/images/all_probes/galileo_cross/galileo_front.png', '../resources/images/all_probes/grace_cross/grace_front.png', '../resources/images/all_probes/kitchen_cross/kitchen_front.png', '../resources/images/all_probes/rnl_cross/rnl_front.png', '../resources/images/all_probes/stpeters_cross/stpeters_front.png', '../resources/images/all_probes/uffizi_cross/uffizi_front.png']);
Script45.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TMFString.Create(Script45, False, 'backUrls', ['../resources/images/all_probes/beach_cross/beach_back.png', '../resources/images/all_probes/building_cross/building_back.png', '../resources/images/all_probes/campus_cross/campus_back.png', '../resources/images/all_probes/galileo_cross/galileo_back.png', '../resources/images/all_probes/grace_cross/grace_back.png', '../resources/images/all_probes/kitchen_cross/kitchen_back.png', '../resources/images/all_probes/rnl_cross/rnl_back.png', '../resources/images/all_probes/stpeters_cross/stpeters_back.png', '../resources/images/all_probes/uffizi_cross/uffizi_back.png']);
Script45.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TMFString.Create(Script45, False, 'leftUrls', ['../resources/images/all_probes/beach_cross/beach_left.png', '../resources/images/all_probes/building_cross/building_left.png', '../resources/images/all_probes/campus_cross/campus_left.png', '../resources/images/all_probes/galileo_cross/galileo_left.png', '../resources/images/all_probes/grace_cross/grace_left.png', '../resources/images/all_probes/kitchen_cross/kitchen_left.png', '../resources/images/all_probes/rnl_cross/rnl_left.png', '../resources/images/all_probes/stpeters_cross/stpeters_left.png', '../resources/images/all_probes/uffizi_cross/uffizi_left.png']);
Script45.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TMFString.Create(Script45, False, 'rightUrls', ['../resources/images/all_probes/beach_cross/beach_right.png', '../resources/images/all_probes/building_cross/building_right.png', '../resources/images/all_probes/campus_cross/campus_right.png', '../resources/images/all_probes/galileo_cross/galileo_right.png', '../resources/images/all_probes/grace_cross/grace_right.png', '../resources/images/all_probes/kitchen_cross/kitchen_right.png', '../resources/images/all_probes/rnl_cross/rnl_right.png', '../resources/images/all_probes/stpeters_cross/stpeters_right.png', '../resources/images/all_probes/uffizi_cross/uffizi_right.png']);
end;

procedure Initmirror2Part3;
begin
Script45.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TMFString.Create(Script45, False, 'topUrls', ['../resources/images/all_probes/beach_cross/beach_top.png', '../resources/images/all_probes/building_cross/building_top.png', '../resources/images/all_probes/campus_cross/campus_top.png', '../resources/images/all_probes/galileo_cross/galileo_top.png', '../resources/images/all_probes/grace_cross/grace_top.png', '../resources/images/all_probes/kitchen_cross/kitchen_top.png', '../resources/images/all_probes/rnl_cross/rnl_top.png', '../resources/images/all_probes/stpeters_cross/stpeters_top.png', '../resources/images/all_probes/uffizi_cross/uffizi_top.png']);
Script45.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TMFString.Create(Script45, False, 'bottomUrls', ['../resources/images/all_probes/beach_cross/beach_bottom.png', '../resources/images/all_probes/building_cross/building_bottom.png', '../resources/images/all_probes/campus_cross/campus_bottom.png', '../resources/images/all_probes/galileo_cross/galileo_bottom.png', '../resources/images/all_probes/grace_cross/grace_bottom.png', '../resources/images/all_probes/kitchen_cross/kitchen_bottom.png', '../resources/images/all_probes/rnl_cross/rnl_bottom.png', '../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', '../resources/images/all_probes/uffizi_cross/uffizi_bottom.png']);
Script45.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TMFString.CreateEvent(Script45, 'front_changed', False);
Script45.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TMFString.CreateEvent(Script45, 'back_changed', False);
Script45.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TMFString.CreateEvent(Script45, 'left_changed', False);
Script45.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TMFString.CreateEvent(Script45, 'right_changed', False);
Script45.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TMFString.CreateEvent(Script45, 'top_changed', False);
Script45.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TMFString.CreateEvent(Script45, 'bottom_changed', False);
Script45.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TSFFloat.CreateEvent(Script45, 'set_fraction', True);
Script45.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFInt32.Create(Script45, True, 'old', -1);
Script45.AddCustomFieldOrEvent(FieldVal59);
Script45.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script45_set_fraction']);
Transform17.FdChildren.Add(Script45);
TimeSensor60 := TTimeSensorNode.Create;
TimeSensor60.X3DName := 'Clock';
TimeSensor60.CycleInterval := 45;
TimeSensor60.Loop := True;
Transform17.FdChildren.Add(TimeSensor60);
Group14.FdChildren.Add(Transform17);
{ ROUTE Clock.fraction_changed TO UrlSelector.set_fraction }
Group14.AddRoute(TimeSensor60.AnyEvent('fraction_changed', True), FieldVal58);
{ ROUTE UrlSelector.front_changed TO cube.set_frontUrl }
Group14.AddRoute(FieldVal52, Background16.FdFrontUrl.EventIn);
{ ROUTE UrlSelector.back_changed TO cube.set_backUrl }
Group14.AddRoute(FieldVal53, Background16.FdBackUrl.EventIn);
{ ROUTE UrlSelector.left_changed TO cube.set_leftUrl }
Group14.AddRoute(FieldVal54, Background16.FdLeftUrl.EventIn);
{ ROUTE UrlSelector.right_changed TO cube.set_rightUrl }
Group14.AddRoute(FieldVal55, Background16.FdRightUrl.EventIn);
{ ROUTE UrlSelector.top_changed TO cube.set_topUrl }
end;

procedure Initmirror2Part4;
begin
Group14.AddRoute(FieldVal56, Background16.FdTopUrl.EventIn);
{ ROUTE UrlSelector.bottom_changed TO cube.set_bottomUrl }
Group14.AddRoute(FieldVal57, Background16.FdBottomUrl.EventIn);
{ ROUTE UrlSelector.front_changed TO frontShader.set_url }
Group14.AddRoute(FieldVal52, ImageTexture22.FdUrl.EventIn);
{ ROUTE UrlSelector.back_changed TO backShader.set_url }
Group14.AddRoute(FieldVal53, ImageTexture23.FdUrl.EventIn);
{ ROUTE UrlSelector.left_changed TO leftShader.set_url }
Group14.AddRoute(FieldVal54, ImageTexture24.FdUrl.EventIn);
{ ROUTE UrlSelector.right_changed TO rightShader.set_url }
Group14.AddRoute(FieldVal55, ImageTexture25.FdUrl.EventIn);
{ ROUTE UrlSelector.top_changed TO topShader.set_url }
Group14.AddRoute(FieldVal56, ImageTexture26.FdUrl.EventIn);
{ ROUTE UrlSelector.bottom_changed TO bottomShader.set_url }
Group14.AddRoute(FieldVal57, ImageTexture27.FdUrl.EventIn);
X3D0.AddChildren([Group14]);
end;

function Createmirror2: TX3DRootNode;
var
  Binder: Tmirror2ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript45List) do
    FreeAndNil(CompiledScript45List[_i]);
  SetLength(CompiledScript45List, 0);
  Initmirror2Part0;
  Initmirror2Part1;
  Initmirror2Part2;
  Initmirror2Part3;
  Initmirror2Part4;
  Binder := Tmirror2ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registermirror2Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript45List) do
  begin
    CompiledScript45List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachmirror2Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript45List) do
  begin
    CompiledScript45List[_i].Detach;
    FreeAndNil(CompiledScript45List[_i]);
  end;
  SetLength(CompiledScript45List, 0);
end;

procedure Updatemirror2Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript45List) do
    CompiledScript45List[_i].Update(SecondsPassed);
end;

function HandleKeymirror2Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript45List) > 0 do
  begin
    FreeAndNil(CompiledScript45List[High(CompiledScript45List)]);
    SetLength(CompiledScript45List, Length(CompiledScript45List) - 1);
  end;
end.
