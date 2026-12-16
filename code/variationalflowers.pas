unit variationalflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createvariationalflowers: TX3DRootNode;
procedure RegistervariationalflowersScripts(const Scene: TCastleSceneCore);
procedure DetachvariationalflowersScripts;
procedure UpdatevariationalflowersScripts(const SecondsPassed: Single);
function HandleKeyvariationalflowersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

type
  TScript41Script_JsTimerKind = (TScript41Script_tkSayLater, TScript41Script_tkDelayedBeep, TScript41Script_tkGeneric);
  TScript41Script_JsTimer = record
    Id: Integer;
    Kind: TScript41Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript41Script_JsTimerArray = array of TScript41Script_JsTimer;
  TScript41Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript41Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript41Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript41Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript41Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript41Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript41Script_MFFloatArray = array of Single;
  TScript41Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fvalues: TScript41Script_MFFloatArray;
    FField_values: TMFFloat;
    FBack_values: TMFFloat;
    FDirty_values: Boolean;
    Fvariations: TScript41Script_MFFloatArray;
    FField_variations: TMFFloat;
    FBack_variations: TMFFloat;
    FDirty_variations: Boolean;
    Flastframe: Single;
    FField_lastframe: TSFFloat;
    FBack_lastframe: TSFFloat;
    FDirty_lastframe: Boolean;
    Fupdaterate: Single;
    FField_updaterate: TSFFloat;
    FBack_updaterate: TSFFloat;
    FDirty_updaterate: Boolean;
    FMasterGain: Single;
    FTimers: TScript41Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript41Script_JsBeepEvent;
    FOnSpeak: TScript41Script_JsSpeechEvent;
    FOnStopSpeech: TScript41Script_JsStopSpeechEvent;
    FOnSaveText: TScript41Script_JsSaveTextEvent;
    FOnApplyImport: TScript41Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript41Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_values: TMFFloat = nil; const AField_variations: TMFFloat = nil; const AField_lastframe: TSFFloat = nil; const AField_updaterate: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript41Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript41Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript41Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript41Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript41Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TvariationalflowersScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group13: TGroupNode;
  WorldInfo14: TWorldInfoNode;
  NavigationInfo15: TNavigationInfoNode;
  Viewpoint16: TViewpointNode;
  Background17: TBackgroundNode;
  Transform18: TTransformNode;
  ParticleSystem19: TParticleSystemNode;
  ExplosionEmitter20: TExplosionEmitterNode;
  Appearance21: TAppearanceNode;
  Material22: TMaterialNode;
  ComposedCubeMapTexture23: TComposedCubeMapTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ComposedShader30: TComposedShaderNode;
  ShaderPart31: TShaderPartNode;
  ShaderPart32: TShaderPartNode;
  FieldVal33: TSFVec3f;
  FieldVal34: TSFNode;
  FieldVal36: TSFFloat;
  FieldVal37: TSFFloat;
  FieldVal38: TSFFloat;
  FieldVal39: TMFFloat;
  Sphere40: TSphereNode;
  Script41: TScriptNode;
  FieldVal42: TX3DEvent;
  FieldVal43: TMFFloat;
  FieldVal44: TMFFloat;
  FieldVal45: TSFFloat;
  FieldVal46: TSFFloat;
  CompiledScript41List: array of TScript41Script;
  TimeSensor47: TTimeSensorNode;

constructor TScript41Script.Create(const AHandlerPrefix: String; const AField_values: TMFFloat = nil; const AField_variations: TMFFloat = nil; const AField_lastframe: TSFFloat = nil; const AField_updaterate: TSFFloat = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fvalues := nil;
  FField_values := nil;
  FBack_values := TMFFloat.CreateUndefined(nil, False, 'values');
  FDirty_values := False;
  Fvariations := nil;
  FField_variations := nil;
  FBack_variations := TMFFloat.CreateUndefined(nil, False, 'variations');
  FDirty_variations := False;
  Flastframe := 0.0;
  FField_lastframe := nil;
  FBack_lastframe := TSFFloat.Create(nil, False, 'lastframe', 0.0);
  FDirty_lastframe := False;
  Fupdaterate := 0.0;
  FField_updaterate := nil;
  FBack_updaterate := TSFFloat.Create(nil, False, 'updaterate', 0.0);
  FDirty_updaterate := False;
  FField_values := AField_values;
  if AField_values <> nil then
  begin
    SetLength(Fvalues, AField_values.Items.Count);
    for _i := 0 to AField_values.Items.Count - 1 do
      Fvalues[_i] := AField_values.Items[_i];
  end;
  FField_variations := AField_variations;
  if AField_variations <> nil then
  begin
    SetLength(Fvariations, AField_variations.Items.Count);
    for _i := 0 to AField_variations.Items.Count - 1 do
      Fvariations[_i] := AField_variations.Items[_i];
  end;
  FField_lastframe := AField_lastframe;
  if AField_lastframe <> nil then Flastframe := AField_lastframe.Value;
  FField_updaterate := AField_updaterate;
  if AField_updaterate <> nil then Fupdaterate := AField_updaterate.Value;
end;

class function TScript41Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
begin
  Result := TScript41Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('values') as TMFFloat, AScriptNode.FieldOrEvent('variations') as TMFFloat, AScriptNode.FieldOrEvent('lastframe') as TSFFloat, AScriptNode.FieldOrEvent('updaterate') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript41Script.Destroy;
begin
  FreeAndNil(FBack_values);
  FreeAndNil(FBack_variations);
  FreeAndNil(FBack_lastframe);
  FreeAndNil(FBack_updaterate);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript41Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript41Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_values then
  begin
    FDirty_values := False;
    if FField_values <> nil then
    begin
      FField_values.Items.Clear;
      FBack_values.Items.Clear;
      for _i := 0 to High(Fvalues) do
      begin
        FField_values.Items.Add(Fvalues[_i]);
        FBack_values.Items.Add(Fvalues[_i]);
      end;
      if (FField_values.ParentNode is TX3DNode) and (TX3DNode(FField_values.ParentNode).Scene <> nil) then
        FField_values.EventOut.Send(FBack_values, TX3DNode(FField_values.ParentNode).Scene.NextEventTime)
      else
        FField_values.EventOut.Send(FBack_values, Time);
    end;
  end;
  if FDirty_variations then
  begin
    FDirty_variations := False;
    if FField_variations <> nil then
    begin
      FField_variations.Items.Clear;
      FBack_variations.Items.Clear;
      for _i := 0 to High(Fvariations) do
      begin
        FField_variations.Items.Add(Fvariations[_i]);
        FBack_variations.Items.Add(Fvariations[_i]);
      end;
      if (FField_variations.ParentNode is TX3DNode) and (TX3DNode(FField_variations.ParentNode).Scene <> nil) then
        FField_variations.EventOut.Send(FBack_variations, TX3DNode(FField_variations.ParentNode).Scene.NextEventTime)
      else
        FField_variations.EventOut.Send(FBack_variations, Time);
    end;
  end;
  if FDirty_lastframe then
  begin
    FDirty_lastframe := False;
    if FField_lastframe <> nil then
    begin
      FField_lastframe.Value := Flastframe;
      FBack_lastframe.Value := Flastframe;
      if (FField_lastframe.ParentNode is TX3DNode) and (TX3DNode(FField_lastframe.ParentNode).Scene <> nil) then
        FField_lastframe.EventOut.Send(FBack_lastframe, TX3DNode(FField_lastframe.ParentNode).Scene.NextEventTime)
      else
        FField_lastframe.EventOut.Send(FBack_lastframe, Time);
    end;
  end;
  if FDirty_updaterate then
  begin
    FDirty_updaterate := False;
    if FField_updaterate <> nil then
    begin
      FField_updaterate.Value := Fupdaterate;
      FBack_updaterate.Value := Fupdaterate;
      if (FField_updaterate.ParentNode is TX3DNode) and (TX3DNode(FField_updaterate.ParentNode).Scene <> nil) then
        FField_updaterate.EventOut.Send(FBack_updaterate, TX3DNode(FField_updaterate.ParentNode).Scene.NextEventTime)
      else
        FField_updaterate.EventOut.Send(FBack_updaterate, Time);
    end;
  end;
end;

function TScript41Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript41Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript41Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript41Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript41Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript41Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript41Script.JsSpeechCancel;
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

function TScript41Script.JsSetTimeout(const AKind: TScript41Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript41Script.JsClearTimeout(const AId: Integer);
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

function TScript41Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript41Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript41Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript41Script.Consume(const E: String);
begin
end;

procedure TScript41Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript41Script_JsTimer;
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
      TScript41Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript41Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript41Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript41Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  v: Integer;
begin
  if Flastframe + Fupdaterate < Time.Seconds then
  begin
    Flastframe := Time.Seconds;
    FDirty_lastframe := True;
    for v := 0 to High(Fvalues) do
    begin
      if (v) >= Length(Fvalues) then SetLength(Fvalues, (v) + 1);
      Fvalues[v] := Fvalues[v] + (2 * Random - 1) * Fvariations[v];
      FDirty_values := True;
    end;
  end;
  FlushOutputs(Time);
end;

procedure TvariationalflowersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script41_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript41List);
    Prefix := 'Script41_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript41List, Idx + 1);
    CompiledScript41List[Idx] := TScript41Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitvariationalflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['ParticleSystems'] := 3;
X3D0.Meta['title'] := 'particleflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := 'A flower proto with configurable shaders';
Group13 := TGroupNode.Create;
WorldInfo14 := TWorldInfoNode.Create;
WorldInfo14.Title := 'particleflowers.x3d';
Group13.FdChildren.Add(WorldInfo14);
NavigationInfo15 := TNavigationInfoNode.Create;
NavigationInfo15.SetType(['ANY', 'EXAMINE', 'FLY', 'LOOKAT']);
Group13.FdChildren.Add(NavigationInfo15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.Description := 'Tour Views';
Viewpoint16.Position := Vector3(0, 0, 12);
Group13.FdChildren.Add(Viewpoint16);
Background17 := TBackgroundNode.Create;
Background17.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background17.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background17.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background17.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background17.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background17.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group13.FdChildren.Add(Background17);
Transform18 := TTransformNode.Create;
ParticleSystem19 := TParticleSystemNode.Create;
ParticleSystem19.FdGeometryType.Value := 'GEOMETRY';
ParticleSystem19.MaxParticles := 100;
ExplosionEmitter20 := TExplosionEmitterNode.Create;
ExplosionEmitter20.Speed := 1;
end;

procedure InitvariationalflowersPart1;
begin
ExplosionEmitter20.Variation := 0.75;
ParticleSystem19.Emitter := ExplosionEmitter20;
Appearance21 := TAppearanceNode.Create;
Material22 := TMaterialNode.Create;
Material22.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material22.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance21.Material := Material22;
ComposedCubeMapTexture23 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture23.X3DName := 'texture';
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture23.Front := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture23.Back := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture23.Left := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture23.Right := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture23.Top := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture23.Bottom := ImageTexture29;
Appearance21.Texture := ComposedCubeMapTexture23;
ComposedShader30 := TComposedShaderNode.Create;
ComposedShader30.X3DName := 'x_ite';
ComposedShader30.Language := slGLSL;
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.SetUrl(['../shaders/x_ite_variations.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_variations.vs']);
ComposedShader30.FdParts.Add(ShaderPart31);
ShaderPart32 := TShaderPartNode.Create;
ShaderPart32.ShaderType := stFragment;
ShaderPart32.SetUrl(['../shaders/commonnew.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/commonnew.fs']);
ComposedShader30.FdParts.Add(ShaderPart32);
FieldVal33 := TSFVec3f.Create(ComposedShader30, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader30.AddCustomFieldOrEvent(FieldVal33);
end;

procedure InitvariationalflowersPart2;
begin
FieldVal34 := TSFNode.CreateUndefined(ComposedShader30, False, 'cube');
ComposedShader30.AddCustomFieldOrEvent(FieldVal34);
FieldVal34.Value := ComposedCubeMapTexture23;
FieldVal36 := TSFFloat.Create(ComposedShader30, False, 'bias', 0.5);
ComposedShader30.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.Create(ComposedShader30, False, 'scale', 0.5);
ComposedShader30.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.Create(ComposedShader30, False, 'power', 2);
ComposedShader30.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TMFFloat.Create(ComposedShader30, True, 'x3d_ParticleValues', [2, 1, 4, 4, 0, 0]);
ComposedShader30.AddCustomFieldOrEvent(FieldVal39);
Appearance21.FdShaders.Add(ComposedShader30);
ParticleSystem19.Appearance := Appearance21;
Sphere40 := TSphereNode.Create;
ParticleSystem19.Geometry := Sphere40;
Transform18.FdChildren.Add(ParticleSystem19);
Script41 := TScriptNode.Create;
Script41.X3DName := 'Animate';
FieldVal42 := TSFFloat.CreateEvent(Script41, 'set_fraction', True);
Script41.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TMFFloat.Create(Script41, True, 'values', [2, 2, 5, 5, 0, 0]);
Script41.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TMFFloat.Create(Script41, True, 'variations', [0.2, 0.1, 0.3, 0.3, 0.01, 0.01]);
Script41.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.CreateUndefined(Script41, True, 'lastframe');
Script41.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFFloat.Create(Script41, True, 'updaterate', 0.1);
Script41.AddCustomFieldOrEvent(FieldVal46);
Script41.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script41_set_fraction']);
Transform18.FdChildren.Add(Script41);
TimeSensor47 := TTimeSensorNode.Create;
TimeSensor47.X3DName := 'TourTime';
TimeSensor47.CycleInterval := 45;
TimeSensor47.Loop := True;
Transform18.FdChildren.Add(TimeSensor47);
Group13.FdChildren.Add(Transform18);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
Group13.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), FieldVal42);
{ ROUTE Animate.values_changed TO x_ite.set_x3d_ParticleValues }
Group13.AddRoute(FieldVal43.EventOut, FieldVal39.EventIn);
end;

procedure InitvariationalflowersPart3;
begin
X3D0.AddChildren([Group13]);
end;

function Createvariationalflowers: TX3DRootNode;
var
  Binder: TvariationalflowersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript41List) do
    FreeAndNil(CompiledScript41List[_i]);
  SetLength(CompiledScript41List, 0);
  InitvariationalflowersPart0;
  InitvariationalflowersPart1;
  InitvariationalflowersPart2;
  InitvariationalflowersPart3;
  Binder := TvariationalflowersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegistervariationalflowersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachvariationalflowersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].Detach;
    FreeAndNil(CompiledScript41List[_i]);
  end;
  SetLength(CompiledScript41List, 0);
end;

procedure UpdatevariationalflowersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript41List) do
    CompiledScript41List[_i].Update(SecondsPassed);
end;

function HandleKeyvariationalflowersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript41List) > 0 do
  begin
    FreeAndNil(CompiledScript41List[High(CompiledScript41List)]);
    SetLength(CompiledScript41List, Length(CompiledScript41List) - 1);
  end;
end.
