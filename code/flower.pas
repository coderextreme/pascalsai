unit flower;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createflower: TX3DRootNode;
procedure RegisterflowerScripts(const Scene: TCastleSceneCore);
procedure DetachflowerScripts;
procedure UpdateflowerScripts(const SecondsPassed: Single);
function HandleKeyflowerScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

type
  TScript17Script_JsTimerKind = (TScript17Script_tkSayLater, TScript17Script_tkDelayedBeep, TScript17Script_tkGeneric);
  TScript17Script_JsTimer = record
    Id: Integer;
    Kind: TScript17Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript17Script_JsTimerArray = array of TScript17Script_JsTimer;
  TScript17Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript17Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript17Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript17Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript17Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript17Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript17Script_MFVec3Array = array of TVector3;
  TScript17Script_MFInt32Array = array of Int32;
  TScript17Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript17Script_MFVec3Array;
    FEvent_coordinates: TX3DEvent;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript17Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fe: Integer;
    Ff: Integer;
    Fg: Integer;
    Fh: Integer;
    Fresolution: Integer;
    Ft: Single;
    Fp: Single;
    FMasterGain: Single;
    FTimers: TScript17Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript17Script_JsBeepEvent;
    FOnSpeak: TScript17Script_JsSpeechEvent;
    FOnStopSpeech: TScript17Script_JsStopSpeechEvent;
    FOnSaveText: TScript17Script_JsSaveTextEvent;
    FOnApplyImport: TScript17Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript17Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent = nil; const AEvent_coordIndexes: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript17Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript17Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript17Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript17Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript17Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure GenerateCoordinates(const resolution: Integer; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TflowerScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  NavigationInfo7: TNavigationInfoNode;
  DirectionalLight8: TDirectionalLightNode;
  Background9: TBackgroundNode;
  Viewpoint10: TViewpointNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  IndexedFaceSet15: TIndexedFaceSetNode;
  Coordinate16: TCoordinateNode;
  Script17: TScriptNode;
  FieldVal18: TX3DEvent;
  FieldVal19: TX3DEvent;
  FieldVal20: TX3DEvent;
  CompiledScript17List: array of TScript17Script;
  TimeSensor21: TTimeSensorNode;

constructor TScript17Script.Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent = nil; const AEvent_coordIndexes: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fcoordinates := nil;
  FEvent_coordinates := nil;
  FBack_coordinates := TMFVec3f.CreateUndefined(nil, False, 'coordinates');
  FDirty_coordinates := False;
  FcoordIndexes := nil;
  FEvent_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fe := 0;
  Ff := 0;
  Fg := 0;
  Fh := 0;
  Fresolution := 0;
  Ft := 0.0;
  Fp := 0.0;
  FEvent_coordinates := AEvent_coordinates;
  FEvent_coordIndexes := AEvent_coordIndexes;
  Fe := 5;
  Ff := 5;
  Fg := 5;
  Fh := 5;
  Fresolution := 100;
  Ft := 0;
  Fp := 0;
end;

class function TScript17Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
begin
  Result := TScript17Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('coordinates'), AScriptNode.AnyEvent('coordIndexes'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript17Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript17Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript17Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_coordinates then
  begin
    FDirty_coordinates := False;
    if FEvent_coordinates <> nil then
    begin
      FBack_coordinates.Items.Clear;
      for _i := 0 to High(Fcoordinates) do FBack_coordinates.Items.Add(Fcoordinates[_i]);
      FEvent_coordinates.Send(FBack_coordinates, Time);
    end;
  end;
  if FDirty_coordIndexes then
  begin
    FDirty_coordIndexes := False;
    if FEvent_coordIndexes <> nil then
    begin
      FBack_coordIndexes.Items.Clear;
      for _i := 0 to High(FcoordIndexes) do FBack_coordIndexes.Items.Add(FcoordIndexes[_i]);
      FEvent_coordIndexes.Send(FBack_coordIndexes, Time);
    end;
  end;
end;

function TScript17Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript17Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript17Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript17Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript17Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript17Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript17Script.JsSpeechCancel;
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

function TScript17Script.JsSetTimeout(const AKind: TScript17Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript17Script.JsClearTimeout(const AId: Integer);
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

function TScript17Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript17Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript17Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript17Script.Consume(const E: String);
begin
end;

procedure TScript17Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript17Script_JsTimer;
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
      TScript17Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript17Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript17Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript17Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  localci: TScript17Script_MFInt32Array;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
begin
  FScriptInitialized := True;
  GenerateCoordinates(Fresolution, Time);
  localci := nil;
  arrIndex := 0;
  for i := 0 to (Fresolution - 1) - 1 do
  begin
    for j := 0 to (Fresolution - 1) - 1 do
    begin
      if (System.Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (System.Trunc(arrIndex)) + 1);
      localci[System.Trunc(arrIndex)] := i * Fresolution + j;
      arrIndex := arrIndex + 1;
      if (System.Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (System.Trunc(arrIndex)) + 1);
      localci[System.Trunc(arrIndex)] := i * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      if (System.Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (System.Trunc(arrIndex)) + 1);
      localci[System.Trunc(arrIndex)] := (i + 1) * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      if (System.Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (System.Trunc(arrIndex)) + 1);
      localci[System.Trunc(arrIndex)] := (i + 1) * Fresolution + j;
      arrIndex := arrIndex + 1;
      if (System.Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (System.Trunc(arrIndex)) + 1);
      localci[System.Trunc(arrIndex)] := -1;
      arrIndex := arrIndex + 1;
    end;
  end;
  FcoordIndexes := localci;
  FDirty_coordIndexes := True;
  FlushOutputs(Time);
end;

procedure TScript17Script.GenerateCoordinates(const resolution: Integer; const Time: TX3DTime);
var
  theta: Single;
  phi: Single;
  delta: Single;
  localc: TScript17Script_MFVec3Array;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
  rho: Single;
begin
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (resolution - 1);
  localc := nil;
  arrIndex := 0;
  for i := 0 to (resolution) - 1 do
  begin
    for j := 0 to (resolution) - 1 do
    begin
      rho := Fe + Ff * Cos(Fg * theta) * Cos(Fh * phi);
      if (System.Trunc(arrIndex)) >= Length(localc) then SetLength(localc, (System.Trunc(arrIndex)) + 1);
      localc[System.Trunc(arrIndex)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      arrIndex := arrIndex + 1;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := localc;
  FDirty_coordinates := True;
end;

procedure TScript17Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  choice: Integer;
begin
  Ft := Ft + (0.5);
  Fp := Fp + (0.5);
  choice := Floor(Random * 4);
  case choice of
    0:
    begin
      Fe := Fe + (Floor(Random * 2) * 2 - 1);
    end;
    1:
    begin
      Ff := Ff + (Floor(Random * 2) * 2 - 1);
    end;
    2:
    begin
      Fg := Fg + (Floor(Random * 2) * 2 - 1);
    end;
    3:
    begin
      Fh := Fh + (Floor(Random * 2) * 2 - 1);
    end;
  end;
  if Ff < 1 then
  begin
    Ff := 10;
  end;
  if Fg < 1 then
  begin
    Fg := 4;
  end;
  if Fh < 1 then
  begin
    Fh := 4;
  end;
  GenerateCoordinates(Fresolution, Time);
  FlushOutputs(Time);
end;

procedure TflowerScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script17_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript17List);
    Prefix := 'Script17_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript17List, Idx + 1);
    CompiledScript17List[Idx] := TScript17Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitflowerPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'flower.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
NavigationInfo7 := TNavigationInfoNode.Create;
Group6.FdChildren.Add(NavigationInfo7);
DirectionalLight8 := TDirectionalLightNode.Create;
DirectionalLight8.Intensity := 0.5;
DirectionalLight8.Direction := Vector3(0, -0.8, -0.2);
Group6.FdChildren.Add(DirectionalLight8);
Background9 := TBackgroundNode.Create;
Background9.SetSkyColor([Vector3(1, 1, 1)]);
Group6.FdChildren.Add(Background9);
Viewpoint10 := TViewpointNode.Create;
Viewpoint10.Description := 'One mathematical orbital';
Viewpoint10.Position := Vector3(0, 0, 50);
Group6.FdChildren.Add(Viewpoint10);
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(0, -1, 1);
Transform11.Rotation := Vector4(0, 1, 0, 3.1415926);
Transform11.Scale := Vector3(1.5, 1.5, 1.5);
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(0.9, 0.3, 0.3);
Material14.SpecularColor := Vector3(0.8, 0.8, 0.8);
Material14.Shininess := 0.145;
Material14.Transparency := 0.1;
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
IndexedFaceSet15 := TIndexedFaceSetNode.Create;
IndexedFaceSet15.X3DName := 'Orbit';
IndexedFaceSet15.Ccw := False;
IndexedFaceSet15.Convex := False;
IndexedFaceSet15.SetCoordIndex([0, 1, 2, -1]);
end;

procedure InitflowerPart1;
begin
Coordinate16 := TCoordinateNode.Create;
Coordinate16.X3DName := 'OrbitCoordinates';
Coordinate16.SetPoint([Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0)]);
IndexedFaceSet15.Coord := Coordinate16;
Shape12.Geometry := IndexedFaceSet15;
Transform11.FdChildren.Add(Shape12);
Group6.FdChildren.Add(Transform11);
Script17 := TScriptNode.Create;
Script17.X3DName := 'OrbitScript';
FieldVal18 := TSFFloat.CreateEvent(Script17, 'set_fraction', True);
Script17.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TMFVec3f.CreateEvent(Script17, 'coordinates', False);
Script17.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TMFInt32.CreateEvent(Script17, 'coordIndexes', False);
Script17.AddCustomFieldOrEvent(FieldVal20);
Script17.SetUrl(['compiled:' + LineEnding +
  'initialize=Script17_initialize' + LineEnding +
  'set_fraction=Script17_set_fraction']);
Group6.FdChildren.Add(Script17);
TimeSensor21 := TTimeSensorNode.Create;
TimeSensor21.X3DName := 'Clock';
TimeSensor21.CycleInterval := 16;
TimeSensor21.Loop := True;
Group6.FdChildren.Add(TimeSensor21);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
Group6.AddRoute(FieldVal20, IndexedFaceSet15.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
Group6.AddRoute(FieldVal19, Coordinate16.FdPoint.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitScript.set_fraction }
Group6.AddRoute(TimeSensor21.AnyEvent('fraction_changed', True), FieldVal18);
X3D0.AddChildren([Group6]);
end;

function Createflower: TX3DRootNode;
var
  Binder: TflowerScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    FreeAndNil(CompiledScript17List[_i]);
  SetLength(CompiledScript17List, 0);
  InitflowerPart0;
  InitflowerPart1;
  Binder := TflowerScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterflowerScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript17List[_i].Initialized) then
      CompiledScript17List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachflowerScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].Detach;
    FreeAndNil(CompiledScript17List[_i]);
  end;
  SetLength(CompiledScript17List, 0);
end;

procedure UpdateflowerScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    CompiledScript17List[_i].Update(SecondsPassed);
end;

function HandleKeyflowerScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript17List) > 0 do
  begin
    FreeAndNil(CompiledScript17List[High(CompiledScript17List)]);
    SetLength(CompiledScript17List, Length(CompiledScript17List) - 1);
  end;
end.
