unit mirror;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createmirror: TX3DRootNode;
procedure RegistermirrorScripts(const Scene: TCastleSceneCore);
procedure DetachmirrorScripts;
procedure UpdatemirrorScripts(const SecondsPassed: Single);
function HandleKeymirrorScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

type
  TScript51Script_JsTimerKind = (TScript51Script_tkSayLater, TScript51Script_tkDelayedBeep, TScript51Script_tkGeneric);
  TScript51Script_JsTimer = record
    Id: Integer;
    Kind: TScript51Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript51Script_JsTimerArray = array of TScript51Script_JsTimer;
  TScript51Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript51Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript51Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript51Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript51Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript51Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript51Script_MFStringArray = array of String;
  TScript51Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FfrontUrls: TScript51Script_MFStringArray;
    FbackUrls: TScript51Script_MFStringArray;
    FleftUrls: TScript51Script_MFStringArray;
    FrightUrls: TScript51Script_MFStringArray;
    FtopUrls: TScript51Script_MFStringArray;
    FbottomUrls: TScript51Script_MFStringArray;
    Ffront_changed: TScript51Script_MFStringArray;
    FEvent_front_changed: TX3DEvent;
    FBack_front_changed: TMFString;
    FDirty_front_changed: Boolean;
    Fback_changed: TScript51Script_MFStringArray;
    FEvent_back_changed: TX3DEvent;
    FBack_back_changed: TMFString;
    FDirty_back_changed: Boolean;
    Fleft_changed: TScript51Script_MFStringArray;
    FEvent_left_changed: TX3DEvent;
    FBack_left_changed: TMFString;
    FDirty_left_changed: Boolean;
    Fright_changed: TScript51Script_MFStringArray;
    FEvent_right_changed: TX3DEvent;
    FBack_right_changed: TMFString;
    FDirty_right_changed: Boolean;
    Ftop_changed: TScript51Script_MFStringArray;
    FEvent_top_changed: TX3DEvent;
    FBack_top_changed: TMFString;
    FDirty_top_changed: Boolean;
    Fbottom_changed: TScript51Script_MFStringArray;
    FEvent_bottom_changed: TX3DEvent;
    FBack_bottom_changed: TMFString;
    FDirty_bottom_changed: Boolean;
    Fold: Int32;
    FField_old: TSFInt32;
    FBack_old: TSFInt32;
    FDirty_old: Boolean;
    FMasterGain: Single;
    FTimers: TScript51Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript51Script_JsBeepEvent;
    FOnSpeak: TScript51Script_JsSpeechEvent;
    FOnStopSpeech: TScript51Script_JsStopSpeechEvent;
    FOnSaveText: TScript51Script_JsSaveTextEvent;
    FOnApplyImport: TScript51Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript51Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AEvent_front_changed: TX3DEvent = nil; const AEvent_back_changed: TX3DEvent = nil; const AEvent_left_changed: TX3DEvent = nil; const AEvent_right_changed: TX3DEvent = nil; const AEvent_top_changed: TX3DEvent = nil; const AEvent_bottom_changed: TX3DEvent = nil; const AField_old: TSFInt32 = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript51Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript51Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript51Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript51Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript51Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript51Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TmirrorScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  Viewpoint15: TViewpointNode;
  TextureBackground16: TTextureBackgroundNode;
  ImageTexture17: TImageTextureNode;
  ImageTexture18: TImageTextureNode;
  ImageTexture19: TImageTextureNode;
  ImageTexture20: TImageTextureNode;
  ImageTexture21: TImageTextureNode;
  ImageTexture22: TImageTextureNode;
  Transform23: TTransformNode;
  Shape24: TShapeNode;
  Appearance25: TAppearanceNode;
  Material26: TMaterialNode;
  ComposedCubeMapTexture27: TComposedCubeMapTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ImageTexture30: TImageTextureNode;
  ImageTexture31: TImageTextureNode;
  ImageTexture32: TImageTextureNode;
  ImageTexture33: TImageTextureNode;
  ComposedShader34: TComposedShaderNode;
  ShaderPart35: TShaderPartNode;
  ShaderPart36: TShaderPartNode;
  FieldVal37: TSFVec3f;
  FieldVal38: TSFInt32;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  FieldVal41: TSFFloat;
  ComposedShader42: TComposedShaderNode;
  ShaderPart43: TShaderPartNode;
  ShaderPart44: TShaderPartNode;
  FieldVal45: TSFVec3f;
  FieldVal46: TSFInt32;
  FieldVal47: TSFFloat;
  FieldVal48: TSFFloat;
  FieldVal49: TSFFloat;
  Sphere50: TSphereNode;
  Script51: TScriptNode;
  FieldVal52: TMFString;
  FieldVal53: TMFString;
  FieldVal54: TMFString;
  FieldVal55: TMFString;
  FieldVal56: TMFString;
  FieldVal57: TMFString;
  FieldVal58: TX3DEvent;
  FieldVal59: TX3DEvent;
  FieldVal60: TX3DEvent;
  FieldVal61: TX3DEvent;
  FieldVal62: TX3DEvent;
  FieldVal63: TX3DEvent;
  FieldVal64: TX3DEvent;
  FieldVal65: TSFInt32;
  CompiledScript51List: array of TScript51Script;
  TimeSensor66: TTimeSensorNode;

constructor TScript51Script.Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AEvent_front_changed: TX3DEvent = nil; const AEvent_back_changed: TX3DEvent = nil; const AEvent_left_changed: TX3DEvent = nil; const AEvent_right_changed: TX3DEvent = nil; const AEvent_top_changed: TX3DEvent = nil; const AEvent_bottom_changed: TX3DEvent = nil; const AField_old: TSFInt32 = nil);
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

class function TScript51Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript51Script;
begin
  Result := TScript51Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('frontUrls') as TMFString, AScriptNode.FieldOrEvent('backUrls') as TMFString, AScriptNode.FieldOrEvent('leftUrls') as TMFString, AScriptNode.FieldOrEvent('rightUrls') as TMFString, AScriptNode.FieldOrEvent('topUrls') as TMFString, AScriptNode.FieldOrEvent('bottomUrls') as TMFString, AScriptNode.AnyEvent('front_changed'), AScriptNode.AnyEvent('back_changed'), AScriptNode.AnyEvent('left_changed'), AScriptNode.AnyEvent('right_changed'), AScriptNode.AnyEvent('top_changed'), AScriptNode.AnyEvent('bottom_changed'), AScriptNode.FieldOrEvent('old') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript51Script.Destroy;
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

procedure TScript51Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript51Script.FlushOutputs(const Time: TX3DTime);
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

function TScript51Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript51Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript51Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript51Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript51Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript51Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript51Script.JsSpeechCancel;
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

function TScript51Script.JsSetTimeout(const AKind: TScript51Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript51Script.JsClearTimeout(const AId: Integer);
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

function TScript51Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript51Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript51Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript51Script.Consume(const E: String);
begin
end;

procedure TScript51Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript51Script_JsTimer;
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
      TScript51Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript51Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript51Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript51Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript51Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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
    WriteLn(FloatToStr((TSFFloat(Value)).Value) + ' ' + IntToStr(side));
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

procedure TmirrorScriptBinder.BindNode(Node: TX3DNode);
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
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript51List, Idx + 1);
    CompiledScript51List[Idx] := TScript51Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitmirrorPart0;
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
X3D0.Meta['title'] := 'mirror.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group14 := TGroupNode.Create;
Viewpoint15 := TViewpointNode.Create;
Viewpoint15.Description := 'Switch background and images texture';
Viewpoint15.Position := Vector3(0, 5, 100);
Group14.FdChildren.Add(Viewpoint15);
TextureBackground16 := TTextureBackgroundNode.Create;
ImageTexture17 := TImageTextureNode.Create;
ImageTexture17.X3DName := 'frontBackgroundTexture';
ImageTexture17.SetUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
TextureBackground16.FrontTexture := ImageTexture17;
ImageTexture18 := TImageTextureNode.Create;
ImageTexture18.X3DName := 'backBackgroundTexture';
ImageTexture18.SetUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
TextureBackground16.BackTexture := ImageTexture18;
ImageTexture19 := TImageTextureNode.Create;
ImageTexture19.X3DName := 'leftBackgroundTexture';
ImageTexture19.SetUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
TextureBackground16.LeftTexture := ImageTexture19;
ImageTexture20 := TImageTextureNode.Create;
ImageTexture20.X3DName := 'rightBackgroundTexture';
ImageTexture20.SetUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
TextureBackground16.RightTexture := ImageTexture20;
ImageTexture21 := TImageTextureNode.Create;
ImageTexture21.X3DName := 'topBackgroundTexture';
end;

procedure InitmirrorPart1;
begin
ImageTexture21.SetUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
TextureBackground16.TopTexture := ImageTexture21;
ImageTexture22 := TImageTextureNode.Create;
ImageTexture22.X3DName := 'bottomBackgroundTexture';
ImageTexture22.SetUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
TextureBackground16.BottomTexture := ImageTexture22;
Group14.FdChildren.Add(TextureBackground16);
Transform23 := TTransformNode.Create;
Shape24 := TShapeNode.Create;
Appearance25 := TAppearanceNode.Create;
Material26 := TMaterialNode.Create;
Material26.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material26.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance25.Material := Material26;
ComposedCubeMapTexture27 := TComposedCubeMapTextureNode.Create;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.X3DName := 'frontShader';
ImageTexture28.SetUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
ComposedCubeMapTexture27.Front := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.X3DName := 'backShader';
ImageTexture29.SetUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
ComposedCubeMapTexture27.Back := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.X3DName := 'leftShader';
ImageTexture30.SetUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
ComposedCubeMapTexture27.Left := ImageTexture30;
ImageTexture31 := TImageTextureNode.Create;
ImageTexture31.X3DName := 'rightShader';
ImageTexture31.SetUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
ComposedCubeMapTexture27.Right := ImageTexture31;
ImageTexture32 := TImageTextureNode.Create;
ImageTexture32.X3DName := 'topShader';
ImageTexture32.SetUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
ComposedCubeMapTexture27.Top := ImageTexture32;
ImageTexture33 := TImageTextureNode.Create;
ImageTexture33.X3DName := 'bottomShader';
ImageTexture33.SetUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextrme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
ComposedCubeMapTexture27.Bottom := ImageTexture33;
Appearance25.Texture := ComposedCubeMapTexture27;
end;

procedure InitmirrorPart2;
begin
ComposedShader34 := TComposedShaderNode.Create;
ComposedShader34.X3DName := 'x3dom';
ComposedShader34.Language := slGLSL;
ShaderPart35 := TShaderPartNode.Create;
ShaderPart35.SetUrl(['../shaders/x3dom.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom.vs']);
ComposedShader34.FdParts.Add(ShaderPart35);
ShaderPart36 := TShaderPartNode.Create;
ShaderPart36.ShaderType := stFragment;
ShaderPart36.SetUrl(['../shaders/mix.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/mix.fs']);
ComposedShader34.FdParts.Add(ShaderPart36);
FieldVal37 := TSFVec3f.Create(ComposedShader34, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader34.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFInt32.CreateUndefined(ComposedShader34, True, 'cube');
ComposedShader34.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(ComposedShader34, True, 'bias', 0.5);
ComposedShader34.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.Create(ComposedShader34, True, 'scale', 0.5);
ComposedShader34.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.Create(ComposedShader34, True, 'power', 2);
ComposedShader34.AddCustomFieldOrEvent(FieldVal41);
Appearance25.FdShaders.Add(ComposedShader34);
ComposedShader42 := TComposedShaderNode.Create;
ComposedShader42.X3DName := 'x_ite';
ComposedShader42.Language := slGLSL;
ShaderPart43 := TShaderPartNode.Create;
ShaderPart43.SetUrl(['../shaders/x_ite.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs']);
ComposedShader42.FdParts.Add(ShaderPart43);
ShaderPart44 := TShaderPartNode.Create;
ShaderPart44.ShaderType := stFragment;
ShaderPart44.SetUrl(['../shaders/x_itemix.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_itemix.fs']);
ComposedShader42.FdParts.Add(ShaderPart44);
FieldVal45 := TSFVec3f.Create(ComposedShader42, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader42.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFInt32.CreateUndefined(ComposedShader42, True, 'cube');
ComposedShader42.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFFloat.Create(ComposedShader42, True, 'bias', 0.5);
ComposedShader42.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFFloat.Create(ComposedShader42, True, 'scale', 0.5);
ComposedShader42.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFFloat.Create(ComposedShader42, True, 'power', 2);
end;

procedure InitmirrorPart3;
begin
ComposedShader42.AddCustomFieldOrEvent(FieldVal49);
Appearance25.FdShaders.Add(ComposedShader42);
Shape24.Appearance := Appearance25;
Sphere50 := TSphereNode.Create;
Sphere50.Radius := 30;
Shape24.Geometry := Sphere50;
Transform23.FdChildren.Add(Shape24);
Script51 := TScriptNode.Create;
Script51.X3DName := 'UrlSelector';
Script51.DirectOutput := True;
FieldVal52 := TMFString.Create(Script51, False, 'frontUrls', ['../resources/images/all_probes/beach_cross/beach_front.png', '../resources/images/all_probes/building_cross/building_front.png', '../resources/images/all_probes/campus_cross/campus_front.png', '../resources/images/all_probes/galileo_cross/galileo_front.png', '../resources/images/all_probes/grace_cross/grace_front.png', '../resources/images/all_probes/kitchen_cross/kitchen_front.png', '../resources/images/all_probes/rnl_cross/rnl_front.png', '../resources/images/all_probes/stpeters_cross/stpeters_front.png', '../resources/images/all_probes/uffizi_cross/uffizi_front.png']);
Script51.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TMFString.Create(Script51, False, 'backUrls', ['../resources/images/all_probes/beach_cross/beach_back.png', '../resources/images/all_probes/building_cross/building_back.png', '../resources/images/all_probes/campus_cross/campus_back.png', '../resources/images/all_probes/galileo_cross/galileo_back.png', '../resources/images/all_probes/grace_cross/grace_back.png', '../resources/images/all_probes/kitchen_cross/kitchen_back.png', '../resources/images/all_probes/rnl_cross/rnl_back.png', '../resources/images/all_probes/stpeters_cross/stpeters_back.png', '../resources/images/all_probes/uffizi_cross/uffizi_back.png']);
Script51.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TMFString.Create(Script51, False, 'leftUrls', ['../resources/images/all_probes/beach_cross/beach_left.png', '../resources/images/all_probes/building_cross/building_left.png', '../resources/images/all_probes/campus_cross/campus_left.png', '../resources/images/all_probes/galileo_cross/galileo_left.png', '../resources/images/all_probes/grace_cross/grace_left.png', '../resources/images/all_probes/kitchen_cross/kitchen_left.png', '../resources/images/all_probes/rnl_cross/rnl_left.png', '../resources/images/all_probes/stpeters_cross/stpeters_left.png', '../resources/images/all_probes/uffizi_cross/uffizi_left.png']);
Script51.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TMFString.Create(Script51, False, 'rightUrls', ['../resources/images/all_probes/beach_cross/beach_right.png', '../resources/images/all_probes/building_cross/building_right.png', '../resources/images/all_probes/campus_cross/campus_right.png', '../resources/images/all_probes/galileo_cross/galileo_right.png', '../resources/images/all_probes/grace_cross/grace_right.png', '../resources/images/all_probes/kitchen_cross/kitchen_right.png', '../resources/images/all_probes/rnl_cross/rnl_right.png', '../resources/images/all_probes/stpeters_cross/stpeters_right.png', '../resources/images/all_probes/uffizi_cross/uffizi_right.png']);
Script51.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TMFString.Create(Script51, False, 'topUrls', ['../resources/images/all_probes/beach_cross/beach_top.png', '../resources/images/all_probes/building_cross/building_top.png', '../resources/images/all_probes/campus_cross/campus_top.png', '../resources/images/all_probes/galileo_cross/galileo_top.png', '../resources/images/all_probes/grace_cross/grace_top.png', '../resources/images/all_probes/kitchen_cross/kitchen_top.png', '../resources/images/all_probes/rnl_cross/rnl_top.png', '../resources/images/all_probes/stpeters_cross/stpeters_top.png', '../resources/images/all_probes/uffizi_cross/uffizi_top.png']);
Script51.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TMFString.Create(Script51, False, 'bottomUrls', ['../resources/images/all_probes/beach_cross/beach_bottom.png', '../resources/images/all_probes/building_cross/building_bottom.png', '../resources/images/all_probes/campus_cross/campus_bottom.png', '../resources/images/all_probes/galileo_cross/galileo_bottom.png', '../resources/images/all_probes/grace_cross/grace_bottom.png', '../resources/images/all_probes/kitchen_cross/kitchen_bottom.png', '../resources/images/all_probes/rnl_cross/rnl_bottom.png', '../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', '../resources/images/all_probes/uffizi_cross/uffizi_bottom.png']);
Script51.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TMFString.CreateEvent(Script51, 'front_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TMFString.CreateEvent(Script51, 'back_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal59);
FieldVal60 := TMFString.CreateEvent(Script51, 'left_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TMFString.CreateEvent(Script51, 'right_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TMFString.CreateEvent(Script51, 'top_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal62);
FieldVal63 := TMFString.CreateEvent(Script51, 'bottom_changed', False);
Script51.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TSFFloat.CreateEvent(Script51, 'set_fraction', True);
Script51.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TSFInt32.Create(Script51, True, 'old', -1);
Script51.AddCustomFieldOrEvent(FieldVal65);
Script51.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script51_set_fraction']);
Transform23.FdChildren.Add(Script51);
end;

procedure InitmirrorPart4;
begin
TimeSensor66 := TTimeSensorNode.Create;
TimeSensor66.X3DName := 'Clock';
TimeSensor66.CycleInterval := 45;
TimeSensor66.Loop := True;
Transform23.FdChildren.Add(TimeSensor66);
Group14.FdChildren.Add(Transform23);
{ ROUTE Clock.fraction_changed TO UrlSelector.set_fraction }
Group14.AddRoute(TimeSensor66.AnyEvent('fraction_changed', True), FieldVal64);
{ ROUTE UrlSelector.front_changed TO frontBackgroundTexture.set_url }
Group14.AddRoute(FieldVal58, ImageTexture17.FdUrl.EventIn);
{ ROUTE UrlSelector.back_changed TO backBackgroundTexture.set_url }
Group14.AddRoute(FieldVal59, ImageTexture18.FdUrl.EventIn);
{ ROUTE UrlSelector.left_changed TO leftBackgroundTexture.set_url }
Group14.AddRoute(FieldVal60, ImageTexture19.FdUrl.EventIn);
{ ROUTE UrlSelector.right_changed TO rightBackgroundTexture.set_url }
Group14.AddRoute(FieldVal61, ImageTexture20.FdUrl.EventIn);
{ ROUTE UrlSelector.top_changed TO topBackgroundTexture.set_url }
Group14.AddRoute(FieldVal62, ImageTexture21.FdUrl.EventIn);
{ ROUTE UrlSelector.bottom_changed TO bottomBackgroundTexture.set_url }
Group14.AddRoute(FieldVal63, ImageTexture22.FdUrl.EventIn);
{ ROUTE UrlSelector.front_changed TO frontShader.set_url }
Group14.AddRoute(FieldVal58, ImageTexture28.FdUrl.EventIn);
{ ROUTE UrlSelector.back_changed TO backShader.set_url }
Group14.AddRoute(FieldVal59, ImageTexture29.FdUrl.EventIn);
{ ROUTE UrlSelector.left_changed TO leftShader.set_url }
Group14.AddRoute(FieldVal60, ImageTexture30.FdUrl.EventIn);
{ ROUTE UrlSelector.right_changed TO rightShader.set_url }
Group14.AddRoute(FieldVal61, ImageTexture31.FdUrl.EventIn);
{ ROUTE UrlSelector.top_changed TO topShader.set_url }
Group14.AddRoute(FieldVal62, ImageTexture32.FdUrl.EventIn);
{ ROUTE UrlSelector.bottom_changed TO bottomShader.set_url }
Group14.AddRoute(FieldVal63, ImageTexture33.FdUrl.EventIn);
X3D0.AddChildren([Group14]);
end;

function Createmirror: TX3DRootNode;
var
  Binder: TmirrorScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript51List) do
    FreeAndNil(CompiledScript51List[_i]);
  SetLength(CompiledScript51List, 0);
  InitmirrorPart0;
  InitmirrorPart1;
  InitmirrorPart2;
  InitmirrorPart3;
  InitmirrorPart4;
  Binder := TmirrorScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegistermirrorScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript51List) do
  begin
    CompiledScript51List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachmirrorScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript51List) do
  begin
    CompiledScript51List[_i].Detach;
    FreeAndNil(CompiledScript51List[_i]);
  end;
  SetLength(CompiledScript51List, 0);
end;

procedure UpdatemirrorScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript51List) do
    CompiledScript51List[_i].Update(SecondsPassed);
end;

function HandleKeymirrorScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript51List) > 0 do
  begin
    FreeAndNil(CompiledScript51List[High(CompiledScript51List)]);
    SetLength(CompiledScript51List, Length(CompiledScript51List) - 1);
  end;
end.
