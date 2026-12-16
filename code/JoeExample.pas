unit JoeExample;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateJoeExample: TX3DRootNode;
procedure RegisterJoeExampleScripts(const Scene: TCastleSceneCore);
procedure DetachJoeExampleScripts;
procedure UpdateJoeExampleScripts(const SecondsPassed: Single);
function HandleKeyJoeExampleScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

type
  TScript3Script_JsTimerKind = (TScript3Script_tkSayLater, TScript3Script_tkDelayedBeep, TScript3Script_tkGeneric);
  TScript3Script_JsTimer = record
    Id: Integer;
    Kind: TScript3Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript3Script_JsTimerArray = array of TScript3Script_JsTimer;
  TScript3Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript3Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript3Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript3Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript3Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript3Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript3Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FvaultUnlocked: Double;
    FEvent_vaultUnlocked: TX3DEvent;
    FBack_vaultUnlocked: TSFTime;
    FDirty_vaultUnlocked: Boolean;
    Funlocked: Boolean;
    FMasterGain: Single;
    FTimers: TScript3Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript3Script_JsBeepEvent;
    FOnSpeak: TScript3Script_JsSpeechEvent;
    FOnStopSpeech: TScript3Script_JsStopSpeechEvent;
    FOnSaveText: TScript3Script_JsSaveTextEvent;
    FOnApplyImport: TScript3Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript3Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_vaultUnlocked: TX3DEvent = nil; const AField_unlocked: TSFBool = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript3Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript3Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript3Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript3Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript3Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript3Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure CombinationEntered(Value: TX3DField; const Time: TX3DTime);
    procedure OpenVault(Value: TX3DField; const Time: TX3DTime);
  end;

  TJoeExampleScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group2: TGroupNode;
  Script3: TScriptNode;
  FieldVal4: TX3DEvent;
  FieldVal5: TX3DEvent;
  FieldVal6: TX3DEvent;
  FieldVal7: TSFBool;
  CompiledScript3List: array of TScript3Script;
  Shape8: TShapeNode;
  Appearance9: TAppearanceNode;
  Material10: TMaterialNode;
  Sphere11: TSphereNode;
  Sound12: TSoundNode;
  AudioClip13: TAudioClipNode;
  TouchSensor14: TTouchSensorNode;

constructor TScript3Script.Create(const AHandlerPrefix: String; const AEvent_vaultUnlocked: TX3DEvent = nil; const AField_unlocked: TSFBool = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FvaultUnlocked := 0.0;
  FEvent_vaultUnlocked := nil;
  FBack_vaultUnlocked := TSFTime.Create(nil, False, 'vaultUnlocked', 0.0);
  FDirty_vaultUnlocked := False;
  Funlocked := False;
  FEvent_vaultUnlocked := AEvent_vaultUnlocked;
  if AField_unlocked <> nil then Funlocked := AField_unlocked.Value;
end;

class function TScript3Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript3Script;
begin
  Result := TScript3Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('vaultUnlocked'), AScriptNode.FieldOrEvent('unlocked') as TSFBool);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript3Script.Destroy;
begin
  FreeAndNil(FBack_vaultUnlocked);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript3Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript3Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_vaultUnlocked then
  begin
    FDirty_vaultUnlocked := False;
    if FEvent_vaultUnlocked <> nil then
    begin
      FBack_vaultUnlocked.Value := FvaultUnlocked;
      FEvent_vaultUnlocked.Send(FBack_vaultUnlocked, Time);
    end;
  end;
end;

function TScript3Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript3Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript3Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript3Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript3Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript3Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript3Script.JsSpeechCancel;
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

function TScript3Script.JsSetTimeout(const AKind: TScript3Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript3Script.JsClearTimeout(const AId: Integer);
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

function TScript3Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript3Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript3Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript3Script.Consume(const E: String);
begin
end;

procedure TScript3Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript3Script_JsTimer;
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
      TScript3Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript3Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript3Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'combinationEntered', {$ifdef FPC}@{$endif}CombinationEntered);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'openVault', {$ifdef FPC}@{$endif}OpenVault);
end;

procedure TScript3Script.CombinationEntered(Value: TX3DField; const Time: TX3DTime);
begin
  Funlocked := (TSFBool(Value)).Value;
  FlushOutputs(Time);
end;

procedure TScript3Script.OpenVault(Value: TX3DField; const Time: TX3DTime);
begin
  if Funlocked then
  begin
    FvaultUnlocked := (TSFTime(Value)).Value;
    FDirty_vaultUnlocked := True;
  end;
  FlushOutputs(Time);
end;

procedure TJoeExampleScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script3_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript3List);
    Prefix := 'Script3_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'combinationEntered=' + Prefix + 'combinationEntered' + LineEnding +
      'openVault=' + Prefix + 'openVault']);
    SetLength(CompiledScript3List, Idx + 1);
    CompiledScript3List[Idx] := TScript3Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitJoeExamplePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
Group2 := TGroupNode.Create;
Script3 := TScriptNode.Create;
Script3.X3DName := 'OpenVault';
FieldVal4 := TSFTime.CreateEvent(Script3, 'openVault', True);
Script3.AddCustomFieldOrEvent(FieldVal4);
FieldVal5 := TSFBool.CreateEvent(Script3, 'combinationEntered', True);
Script3.AddCustomFieldOrEvent(FieldVal5);
FieldVal6 := TSFTime.CreateEvent(Script3, 'vaultUnlocked', False);
Script3.AddCustomFieldOrEvent(FieldVal6);
FieldVal7 := TSFBool.CreateUndefined(Script3, False, 'unlocked');
Script3.AddCustomFieldOrEvent(FieldVal7);
Script3.SetUrl(['compiled:' + LineEnding +
  'combinationEntered=Script3_combinationEntered' + LineEnding +
  'openVault=Script3_openVault']);
Group2.FdChildren.Add(Script3);
Shape8 := TShapeNode.Create;
Appearance9 := TAppearanceNode.Create;
Material10 := TMaterialNode.Create;
Material10.DiffuseColor := Vector3(1, 0, 0);
Appearance9.Material := Material10;
Shape8.Appearance := Appearance9;
Sphere11 := TSphereNode.Create;
Shape8.Geometry := Sphere11;
Group2.FdChildren.Add(Shape8);
Sound12 := TSoundNode.Create;
Sound12.MinBack := 1000;
Sound12.MinFront := 1000;
Sound12.MaxBack := 1000;
Sound12.MaxFront := 1000;
AudioClip13 := TAudioClipNode.Create;
AudioClip13.X3DName := 'Click';
AudioClip13.Description := 'clicking sound';
AudioClip13.SetUrl(['../resources/chandubabamusic1.wav']);
AudioClip13.StopTime := 1;
Sound12.Source := AudioClip13;
Group2.FdChildren.Add(Sound12);
TouchSensor14 := TTouchSensorNode.Create;
TouchSensor14.X3DName := 'TS';
end;

procedure InitJoeExamplePart1;
begin
Group2.FdChildren.Add(TouchSensor14);
{ ROUTE TS.isOver TO OpenVault.combinationEntered }
Group2.AddRoute(TouchSensor14.EventIsOver, FieldVal5);
{ ROUTE TS.touchTime TO OpenVault.openVault }
Group2.AddRoute(TouchSensor14.EventTouchTime, FieldVal4);
{ ROUTE OpenVault.vaultUnlocked TO Click.set_startTime }
Group2.AddRoute(FieldVal6, AudioClip13.FdStartTime.EventIn);
X3D0.AddChildren([Group2]);
end;

function CreateJoeExample: TX3DRootNode;
var
  Binder: TJoeExampleScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript3List) do
    FreeAndNil(CompiledScript3List[_i]);
  SetLength(CompiledScript3List, 0);
  InitJoeExamplePart0;
  InitJoeExamplePart1;
  Binder := TJoeExampleScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterJoeExampleScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript3List) do
  begin
    CompiledScript3List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachJoeExampleScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript3List) do
  begin
    CompiledScript3List[_i].Detach;
    FreeAndNil(CompiledScript3List[_i]);
  end;
  SetLength(CompiledScript3List, 0);
end;

procedure UpdateJoeExampleScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript3List) do
    CompiledScript3List[_i].Update(SecondsPassed);
end;

function HandleKeyJoeExampleScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript3List) > 0 do
  begin
    FreeAndNil(CompiledScript3List[High(CompiledScript3List)]);
    SetLength(CompiledScript3List, Length(CompiledScript3List) - 1);
  end;
end.
