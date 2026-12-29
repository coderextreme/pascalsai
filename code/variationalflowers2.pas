unit variationalflowers2;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createvariationalflowers2: TX3DRootNode;
procedure Registervariationalflowers2Scripts(const Scene: TCastleSceneCore);
procedure Detachvariationalflowers2Scripts;
procedure Updatevariationalflowers2Scripts(const SecondsPassed: Single);
function HandleKeyvariationalflowers2Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions, CastleLog;

procedure SafeAddRoute(const Parent: TX3DNode; const Source, Destination: TX3DFieldOrEvent);
begin
  if (Parent = nil) or (Source = nil) or (Destination = nil) then
  begin
    WriteLnWarning('ROUTE', 'Skipping route with nil endpoint or parent');
    Exit;
  end;
  if (Source.ParentNode = nil) or (Destination.ParentNode = nil) then
  begin
    WriteLnWarning('ROUTE', 'Skipping route with detached endpoint');
    Exit;
  end;
  Parent.AddRoute(Source, Destination);
end;

type
  TScript43Script_JsTimerKind = (TScript43Script_tkSayLater, TScript43Script_tkDelayedBeep, TScript43Script_tkGeneric);
  TScript43Script_JsTimer = record
    Id: Integer;
    Kind: TScript43Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript43Script_JsTimerArray = array of TScript43Script_JsTimer;
  TScript43Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript43Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript43Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript43Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript43Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript43Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript43Script_MFFloatArray = array of Single;
  TScript43Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fvalues: TScript43Script_MFFloatArray;
    FField_values: TMFFloat;
    FBack_values: TMFFloat;
    FDirty_values: Boolean;
    FFlushing_values: Boolean;
    Fvariations: TScript43Script_MFFloatArray;
    FField_variations: TMFFloat;
    FBack_variations: TMFFloat;
    FDirty_variations: Boolean;
    FFlushing_variations: Boolean;
    Flastframe: Single;
    FField_lastframe: TSFFloat;
    FBack_lastframe: TSFFloat;
    FDirty_lastframe: Boolean;
    FFlushing_lastframe: Boolean;
    Fupdaterate: Single;
    FField_updaterate: TSFFloat;
    FBack_updaterate: TSFFloat;
    FDirty_updaterate: Boolean;
    FFlushing_updaterate: Boolean;
    FMasterGain: Single;
    FTimers: TScript43Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript43Script_JsBeepEvent;
    FOnSpeak: TScript43Script_JsSpeechEvent;
    FOnStopSpeech: TScript43Script_JsStopSpeechEvent;
    FOnSaveText: TScript43Script_JsSaveTextEvent;
    FOnApplyImport: TScript43Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript43Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_values: TMFFloat = nil; const AField_variations: TMFFloat = nil; const AField_lastframe: TSFFloat = nil; const AField_updaterate: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript43Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript43Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript43Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript43Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript43Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript43Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tvariationalflowers2ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  WorldInfo15: TWorldInfoNode;
  NavigationInfo16: TNavigationInfoNode;
  Viewpoint17: TViewpointNode;
  Background18: TBackgroundNode;
  Transform19: TTransformNode;
  ParticleSystem20: TParticleSystemNode;
  VariationPhysicsModel21: TVariationPhysicsModelNode;
  ExplosionEmitter22: TExplosionEmitterNode;
  Sphere23: TSphereNode;
  Appearance24: TAppearanceNode;
  Material25: TMaterialNode;
  ComposedCubeMapTexture26: TComposedCubeMapTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ImageTexture30: TImageTextureNode;
  ImageTexture31: TImageTextureNode;
  ImageTexture32: TImageTextureNode;
  ComposedShader33: TComposedShaderNode;
  FieldVal34: TSFVec3f;
  FieldVal35: TSFNode;
  FieldVal37: TSFFloat;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TMFFloat;
  ShaderPart41: TShaderPartNode;
  ShaderPart42: TShaderPartNode;
  Script43: TScriptNode;
  FieldVal44: TX3DEvent;
  FieldVal45: TMFFloat;
  FieldVal46: TMFFloat;
  FieldVal47: TSFFloat;
  FieldVal48: TSFFloat;
  CompiledScript43List: array of TScript43Script;
  TimeSensor49: TTimeSensorNode;

constructor TScript43Script.Create(const AHandlerPrefix: String; const AField_values: TMFFloat = nil; const AField_variations: TMFFloat = nil; const AField_lastframe: TSFFloat = nil; const AField_updaterate: TSFFloat = nil);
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
  FFlushing_values := False;
  Fvariations := nil;
  FField_variations := nil;
  FBack_variations := TMFFloat.CreateUndefined(nil, False, 'variations');
  FDirty_variations := False;
  FFlushing_variations := False;
  Flastframe := 0.0;
  FField_lastframe := nil;
  FBack_lastframe := TSFFloat.Create(nil, False, 'lastframe', 0.0);
  FDirty_lastframe := False;
  FFlushing_lastframe := False;
  Fupdaterate := 0.0;
  FField_updaterate := nil;
  FBack_updaterate := TSFFloat.Create(nil, False, 'updaterate', 0.0);
  FDirty_updaterate := False;
  FFlushing_updaterate := False;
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

class function TScript43Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript43Script;
begin
  Result := TScript43Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('values') as TMFFloat, AScriptNode.FieldOrEvent('variations') as TMFFloat, AScriptNode.FieldOrEvent('lastframe') as TSFFloat, AScriptNode.FieldOrEvent('updaterate') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript43Script.Destroy;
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

procedure TScript43Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript43Script.FlushOutputs(const Time: TX3DTime);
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
      FFlushing_values := True;
      try
        if (FField_values.ParentNode is TX3DNode) and (TX3DNode(FField_values.ParentNode).Scene <> nil) then
          FField_values.EventOut.Send(FBack_values, TX3DNode(FField_values.ParentNode).Scene.NextEventTime)
        else
          FField_values.EventOut.Send(FBack_values, Time);
      finally
        FFlushing_values := False;
      end;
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
      FFlushing_variations := True;
      try
        if (FField_variations.ParentNode is TX3DNode) and (TX3DNode(FField_variations.ParentNode).Scene <> nil) then
          FField_variations.EventOut.Send(FBack_variations, TX3DNode(FField_variations.ParentNode).Scene.NextEventTime)
        else
          FField_variations.EventOut.Send(FBack_variations, Time);
      finally
        FFlushing_variations := False;
      end;
    end;
  end;
  if FDirty_lastframe then
  begin
    FDirty_lastframe := False;
    if FField_lastframe <> nil then
    begin
      FField_lastframe.Value := Flastframe;
      FBack_lastframe.Value := Flastframe;
      FFlushing_lastframe := True;
      try
        if (FField_lastframe.ParentNode is TX3DNode) and (TX3DNode(FField_lastframe.ParentNode).Scene <> nil) then
          FField_lastframe.EventOut.Send(FBack_lastframe, TX3DNode(FField_lastframe.ParentNode).Scene.NextEventTime)
        else
          FField_lastframe.EventOut.Send(FBack_lastframe, Time);
      finally
        FFlushing_lastframe := False;
      end;
    end;
  end;
  if FDirty_updaterate then
  begin
    FDirty_updaterate := False;
    if FField_updaterate <> nil then
    begin
      FField_updaterate.Value := Fupdaterate;
      FBack_updaterate.Value := Fupdaterate;
      FFlushing_updaterate := True;
      try
        if (FField_updaterate.ParentNode is TX3DNode) and (TX3DNode(FField_updaterate.ParentNode).Scene <> nil) then
          FField_updaterate.EventOut.Send(FBack_updaterate, TX3DNode(FField_updaterate.ParentNode).Scene.NextEventTime)
        else
          FField_updaterate.EventOut.Send(FBack_updaterate, Time);
      finally
        FFlushing_updaterate := False;
      end;
    end;
  end;
end;

function TScript43Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript43Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript43Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript43Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript43Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript43Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript43Script.JsSpeechCancel;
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

function TScript43Script.JsSetTimeout(const AKind: TScript43Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript43Script.JsClearTimeout(const AId: Integer);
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

function TScript43Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript43Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript43Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript43Script.Consume(const E: String);
begin
end;

procedure TScript43Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript43Script_JsTimer;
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
      TScript43Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript43Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript43Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript43Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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

procedure Tvariationalflowers2ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script43_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript43List);
    Prefix := 'Script43_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript43List, Idx + 1);
    CompiledScript43List[Idx] := TScript43Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initvariationalflowers2Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['ParticleSystems'] := 3;
X3D0.Meta['title'] := 'variationalflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := 'A flower particle system';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/variationalflowers.x3d';
Group14 := TGroupNode.Create;
WorldInfo15 := TWorldInfoNode.Create;
WorldInfo15.Title := 'variationalflowers.x3d';
Group14.FdChildren.Add(WorldInfo15);
NavigationInfo16 := TNavigationInfoNode.Create;
NavigationInfo16.SetType(['ANY', 'EXAMINE', 'FLY', 'LOOKAT']);
Group14.FdChildren.Add(NavigationInfo16);
Viewpoint17 := TViewpointNode.Create;
Viewpoint17.Description := 'Tour Views';
Viewpoint17.Position := Vector3(0, 0, 12);
Group14.FdChildren.Add(Viewpoint17);
Background18 := TBackgroundNode.Create;
Background18.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background18.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background18.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background18.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background18.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background18.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Group14.FdChildren.Add(Background18);
Transform19 := TTransformNode.Create;
ParticleSystem20 := TParticleSystemNode.Create;
ParticleSystem20.MaxParticles := 20;
ParticleSystem20.FdGeometryType.Value := 'GEOMETRY';
{ * values - array of MFFloats to pass to ComposedShader }
end;

procedure Initvariationalflowers2Part1;
begin
{ * variations in values - array of MFFloats to pass to ComposedShader that varies values }
VariationPhysicsModel21 := TVariationPhysicsModelNode.Create;
VariationPhysicsModel21.Values := '2 2 5 5 0 0';
VariationPhysicsModel21.Variations := '0.2 0.1 0.3 0.3 0.01 0.01';
ParticleSystem20.FdPhysics.Add(VariationPhysicsModel21);
ExplosionEmitter22 := TExplosionEmitterNode.Create;
ExplosionEmitter22.Speed := 1;
ExplosionEmitter22.Variation := 0.75;
ParticleSystem20.Emitter := ExplosionEmitter22;
Sphere23 := TSphereNode.Create;
ParticleSystem20.Geometry := Sphere23;
Appearance24 := TAppearanceNode.Create;
Material25 := TMaterialNode.Create;
Material25.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material25.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance24.Material := Material25;
ComposedCubeMapTexture26 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture26.X3DName := 'texture';
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture26.Back := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture26.Bottom := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture26.Front := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture26.Left := ImageTexture30;
ImageTexture31 := TImageTextureNode.Create;
ImageTexture31.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture26.Right := ImageTexture31;
ImageTexture32 := TImageTextureNode.Create;
ImageTexture32.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture26.Top := ImageTexture32;
Appearance24.Texture := ComposedCubeMapTexture26;
ComposedShader33 := TComposedShaderNode.Create;
ComposedShader33.X3DName := 'x_ite';
ComposedShader33.Language := slGLSL;
end;

procedure Initvariationalflowers2Part2;
begin
FieldVal34 := TSFVec3f.Create(ComposedShader33, False, 'chromaticDispersion', Vector3(0.98, 1, 1.033));
ComposedShader33.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFNode.CreateUndefined(ComposedShader33, False, 'cube');
ComposedShader33.AddCustomFieldOrEvent(FieldVal35);
FieldVal35.Value := ComposedCubeMapTexture26;
FieldVal37 := TSFFloat.Create(ComposedShader33, False, 'bias', 0.5);
ComposedShader33.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.Create(ComposedShader33, False, 'scale', 0.5);
ComposedShader33.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(ComposedShader33, False, 'power', 2);
ComposedShader33.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TMFFloat.Create(ComposedShader33, True, 'x3d_ParticleValues', [2, 1, 4, 4, 0, 0]);
ComposedShader33.AddCustomFieldOrEvent(FieldVal40);
ShaderPart41 := TShaderPartNode.Create;
ShaderPart41.SetUrl(['../shaders/x_ite_variations.vs']);
ShaderPart41.ShaderType := stVertex;
ComposedShader33.FdParts.Add(ShaderPart41);
ShaderPart42 := TShaderPartNode.Create;
ShaderPart42.SetUrl(['../shaders/commonnew.fs']);
ShaderPart42.ShaderType := stFragment;
ComposedShader33.FdParts.Add(ShaderPart42);
Appearance24.FdShaders.Add(ComposedShader33);
ParticleSystem20.Appearance := Appearance24;
Transform19.FdChildren.Add(ParticleSystem20);
Script43 := TScriptNode.Create;
Script43.X3DName := 'Animate';
FieldVal44 := TSFFloat.CreateEvent(Script43, 'set_fraction', True);
Script43.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TMFFloat.Create(Script43, True, 'values', [2, 2, 5, 5, 0, 0]);
Script43.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TMFFloat.Create(Script43, True, 'variations', [0.2, 0.1, 0.3, 0.3, 0.01, 0.01]);
Script43.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFFloat.Create(Script43, True, 'lastframe', 0);
Script43.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFFloat.Create(Script43, True, 'updaterate', 0.1);
Script43.AddCustomFieldOrEvent(FieldVal48);
Script43.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script43_set_fraction']);
Transform19.FdChildren.Add(Script43);
TimeSensor49 := TTimeSensorNode.Create;
TimeSensor49.X3DName := 'TourTime';
end;

procedure Initvariationalflowers2Part3;
begin
TimeSensor49.CycleInterval := 45;
TimeSensor49.Loop := True;
Transform19.FdChildren.Add(TimeSensor49);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
SafeAddRoute(Transform19, TimeSensor49.AnyEvent('fraction_changed', False), FieldVal44);
{ ROUTE Animate.values TO x_ite.x3d_ParticleValues }
SafeAddRoute(Transform19, FieldVal45.EventOut, FieldVal40.EventIn);
Group14.FdChildren.Add(Transform19);
X3D0.AddChildren([Group14]);
end;

function Createvariationalflowers2: TX3DRootNode;
var
  Binder: Tvariationalflowers2ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript43List) do
    FreeAndNil(CompiledScript43List[_i]);
  SetLength(CompiledScript43List, 0);
  Initvariationalflowers2Part0;
  Initvariationalflowers2Part1;
  Initvariationalflowers2Part2;
  Initvariationalflowers2Part3;
  Binder := Tvariationalflowers2ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registervariationalflowers2Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript43List) do
  begin
    CompiledScript43List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachvariationalflowers2Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript43List) do
  begin
    CompiledScript43List[_i].Detach;
    FreeAndNil(CompiledScript43List[_i]);
  end;
  SetLength(CompiledScript43List, 0);
end;

procedure Updatevariationalflowers2Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript43List) do
    CompiledScript43List[_i].Update(SecondsPassed);
end;

function HandleKeyvariationalflowers2Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript43List) > 0 do
  begin
    FreeAndNil(CompiledScript43List[High(CompiledScript43List)]);
    SetLength(CompiledScript43List, Length(CompiledScript43List) - 1);
  end;
end.
