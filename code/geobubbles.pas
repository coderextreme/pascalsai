unit geobubbles;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Creategeobubbles: TX3DRootNode;
procedure RegistergeobubblesScripts(const Scene: TCastleSceneCore);
procedure DetachgeobubblesScripts;
procedure UpdategeobubblesScripts(const SecondsPassed: Single);
function HandleKeygeobubblesScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleProjection, CastleLog;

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
  TScript18Script_JsTimerKind = (TScript18Script_tkSayLater, TScript18Script_tkDelayedBeep, TScript18Script_tkGeneric);
  TScript18Script_JsTimer = record
    Id: Integer;
    Kind: TScript18Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript18Script_JsTimerArray = array of TScript18Script_JsTimer;
  TScript18Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript18Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript18Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript18Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript18Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript18Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript18Script_MFVec3DoubleArray = array of TVector3Double;
  TScript18Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fval: Single;
    FField_val: TSFFloat;
    FBack_val: TSFFloat;
    FDirty_val: Boolean;
    FFlushing_val: Boolean;
    Fpositions: TScript18Script_MFVec3DoubleArray;
    FField_positions: TMFVec3d;
    FBack_positions: TMFVec3d;
    FDirty_positions: Boolean;
    FFlushing_positions: Boolean;
    Fposition: TScript18Script_MFVec3DoubleArray;
    FField_position: TMFVec3d;
    FBack_position: TMFVec3d;
    FDirty_position: Boolean;
    FFlushing_position: Boolean;
    FMasterGain: Single;
    FTimers: TScript18Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript18Script_JsBeepEvent;
    FOnSpeak: TScript18Script_JsSpeechEvent;
    FOnStopSpeech: TScript18Script_JsStopSpeechEvent;
    FOnSaveText: TScript18Script_JsSaveTextEvent;
    FOnApplyImport: TScript18Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript18Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_val: TSFFloat = nil; const AField_positions: TMFVec3d = nil; const AField_position: TMFVec3d = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript18Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript18Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript18Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript18Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript18Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript18Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_cycle(Value: TX3DField; const Time: TX3DTime);
  end;

  TgeobubblesScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

  TSafeGeoViewpointNode = class(TGeoViewpointNode)
  public
    class function ProjectionType: TProjectionType; override;
  end;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  GeoViewpoint9: TGeoViewpointNode;
  Background10: TBackgroundNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Sphere13: TSphereNode;
  Appearance14: TAppearanceNode;
  Material15: TMaterialNode;
  TimeSensor16: TTimeSensorNode;
  GeoPositionInterpolator17: TGeoPositionInterpolatorNode;
  Script18: TScriptNode;
  FieldVal19: TX3DEvent;
  FieldVal20: TSFFloat;
  FieldVal21: TMFVec3d;
  FieldVal22: TMFVec3d;
  CompiledScript18List: array of TScript18Script;

class function TSafeGeoViewpointNode.ProjectionType: TProjectionType;
begin
  Result := ptPerspective;
end;

constructor TScript18Script.Create(const AHandlerPrefix: String; const AField_val: TSFFloat = nil; const AField_positions: TMFVec3d = nil; const AField_position: TMFVec3d = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fval := 0.0;
  FField_val := nil;
  FBack_val := TSFFloat.Create(nil, False, 'val', 0.0);
  FDirty_val := False;
  FFlushing_val := False;
  Fpositions := nil;
  FField_positions := nil;
  FBack_positions := TMFVec3d.CreateUndefined(nil, False, 'positions');
  FDirty_positions := False;
  FFlushing_positions := False;
  Fposition := nil;
  FField_position := nil;
  FBack_position := TMFVec3d.CreateUndefined(nil, False, 'position');
  FDirty_position := False;
  FFlushing_position := False;
  FField_val := AField_val;
  if AField_val <> nil then Fval := AField_val.Value;
  FField_positions := AField_positions;
  if AField_positions <> nil then
  begin
    SetLength(Fpositions, AField_positions.Items.Count);
    for _i := 0 to AField_positions.Items.Count - 1 do
      Fpositions[_i] := AField_positions.Items[_i];
  end;
  FField_position := AField_position;
  if AField_position <> nil then
  begin
    SetLength(Fposition, AField_position.Items.Count);
    for _i := 0 to AField_position.Items.Count - 1 do
      Fposition[_i] := AField_position.Items[_i];
  end;
end;

class function TScript18Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript18Script;
begin
  Result := TScript18Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('val') as TSFFloat, AScriptNode.FieldOrEvent('positions') as TMFVec3d, AScriptNode.FieldOrEvent('position') as TMFVec3d);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript18Script.Destroy;
begin
  FreeAndNil(FBack_val);
  FreeAndNil(FBack_positions);
  FreeAndNil(FBack_position);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript18Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript18Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_val then
  begin
    FDirty_val := False;
    if FField_val <> nil then
    begin
      FField_val.Value := Fval;
      FBack_val.Value := Fval;
      FFlushing_val := True;
      try
        if (FField_val.ParentNode is TX3DNode) and (TX3DNode(FField_val.ParentNode).Scene <> nil) then
          FField_val.EventOut.Send(FBack_val, TX3DNode(FField_val.ParentNode).Scene.NextEventTime)
        else
          FField_val.EventOut.Send(FBack_val, Time);
      finally
        FFlushing_val := False;
      end;
    end;
  end;
  if FDirty_positions then
  begin
    FDirty_positions := False;
    if FField_positions <> nil then
    begin
      FField_positions.Items.Clear;
      FBack_positions.Items.Clear;
      for _i := 0 to High(Fpositions) do
      begin
        FField_positions.Items.Add(Fpositions[_i]);
        FBack_positions.Items.Add(Fpositions[_i]);
      end;
      FFlushing_positions := True;
      try
        if (FField_positions.ParentNode is TX3DNode) and (TX3DNode(FField_positions.ParentNode).Scene <> nil) then
          FField_positions.EventOut.Send(FBack_positions, TX3DNode(FField_positions.ParentNode).Scene.NextEventTime)
        else
          FField_positions.EventOut.Send(FBack_positions, Time);
      finally
        FFlushing_positions := False;
      end;
    end;
  end;
  if FDirty_position then
  begin
    FDirty_position := False;
    if FField_position <> nil then
    begin
      FField_position.Items.Clear;
      FBack_position.Items.Clear;
      for _i := 0 to High(Fposition) do
      begin
        FField_position.Items.Add(Fposition[_i]);
        FBack_position.Items.Add(Fposition[_i]);
      end;
      FFlushing_position := True;
      try
        if (FField_position.ParentNode is TX3DNode) and (TX3DNode(FField_position.ParentNode).Scene <> nil) then
          FField_position.EventOut.Send(FBack_position, TX3DNode(FField_position.ParentNode).Scene.NextEventTime)
        else
          FField_position.EventOut.Send(FBack_position, Time);
      finally
        FFlushing_position := False;
      end;
    end;
  end;
end;

function TScript18Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript18Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript18Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript18Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript18Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript18Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript18Script.JsSpeechCancel;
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

function TScript18Script.JsSetTimeout(const AKind: TScript18Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript18Script.JsClearTimeout(const AId: Integer);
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

function TScript18Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript18Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript18Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript18Script.Consume(const E: String);
begin
end;

procedure TScript18Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript18Script_JsTimer;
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
      TScript18Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript18Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript18Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_cycle', {$ifdef FPC}@{$endif}Set_cycle);
end;

procedure TScript18Script.Set_cycle(Value: TX3DField; const Time: TX3DTime);
var
  cartesianMult: Integer;
  ov: Single;
  vc: Single;
begin
  cartesianMult := -150;
  ov := Fval;
  repeat
    Fval := Floor(Random * 2);
    FDirty_val := True;
    vc := Fval;
    if (System.Trunc(vc)) >= Length(Fpositions) then SetLength(Fpositions, (System.Trunc(vc)) + 1);
    Fpositions[System.Trunc(vc)] := Vector3Double(Round(Random * 2) * 0.0015708 * cartesianMult, Round(Random * 2) * 0.0015708 * cartesianMult, 4);
    FDirty_positions := True;
  until not (((Fpositions[System.Trunc(ov)].X = Fpositions[System.Trunc(vc)].X) and (Fpositions[System.Trunc(ov)].Y = Fpositions[System.Trunc(vc)].Y)) and (Fpositions[System.Trunc(ov)].Z = Fpositions[System.Trunc(vc)].Z));
  Fposition := nil;
  FDirty_position := True;
  if (0) >= Length(Fposition) then SetLength(Fposition, (0) + 1);
  Fposition[0] := Vector3Double(Fpositions[System.Trunc(ov)].X, Fpositions[System.Trunc(ov)].Y, Fpositions[System.Trunc(ov)].Z);
  FDirty_position := True;
  if (1) >= Length(Fposition) then SetLength(Fposition, (1) + 1);
  Fposition[1] := Vector3Double(Fpositions[System.Trunc(vc)].X, Fpositions[System.Trunc(vc)].Y, Fpositions[System.Trunc(vc)].Z);
  FDirty_position := True;
  FlushOutputs(Time);
end;

procedure TgeobubblesScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script18_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript18List);
    Prefix := 'Script18_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_cycle=' + Prefix + 'set_cycle']);
    SetLength(CompiledScript18List, Idx + 1);
    CompiledScript18List[Idx] := TScript18Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitgeobubblesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Geospatial'] := 1;
X3D0.Meta['title'] := 'geobubbles.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/geobubbles.x3d';
X3D0.Meta['description'] := 'geo bubbles';
Group8 := TGroupNode.Create;
{ Viewpoint DEF='Tour' position='0 0 4' orientation='1 0 0 0' description='Tour Views'/ }
{ PositionInterpolator DEF='TourPosition' key='0 1' keyValue='-0.5 -0.5 4 -0.5 0.5 4'/ }
GeoViewpoint9 := TSafeGeoViewpointNode.Create;
GeoViewpoint9.X3DName := 'Tour';
GeoViewpoint9.Position := Vector3(0, 0, 4);
GeoViewpoint9.Orientation := Vector4(1, 0, 0, 0);
GeoViewpoint9.Description := 'Tour Views';
Group8.FdChildren.Add(GeoViewpoint9);
Background10 := TBackgroundNode.Create;
Background10.SetBackUrl(['../resources/images/BK.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/BK.png']);
Background10.SetBottomUrl(['../resources/images/BT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/BT.png']);
Background10.SetFrontUrl(['../resources/images/FR.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/FR.png']);
Background10.SetLeftUrl(['../resources/images/LF.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/LF.png']);
Background10.SetRightUrl(['../resources/images/RT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/RT.png']);
Background10.SetTopUrl(['../resources/images/TP.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/TP.png']);
Group8.FdChildren.Add(Background10);
Transform11 := TTransformNode.Create;
Shape12 := TShapeNode.Create;
Sphere13 := TSphereNode.Create;
Shape12.Geometry := Sphere13;
Appearance14 := TAppearanceNode.Create;
Material15 := TMaterialNode.Create;
Material15.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material15.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance14.Material := Material15;
Shape12.Appearance := Appearance14;
Transform11.FdChildren.Add(Shape12);
Group8.FdChildren.Add(Transform11);
TimeSensor16 := TTimeSensorNode.Create;
end;

procedure InitgeobubblesPart1;
begin
TimeSensor16.X3DName := 'TourTime';
TimeSensor16.CycleInterval := 5;
TimeSensor16.Loop := True;
Group8.FdChildren.Add(TimeSensor16);
GeoPositionInterpolator17 := TGeoPositionInterpolatorNode.Create;
GeoPositionInterpolator17.X3DName := 'TourPosition';
GeoPositionInterpolator17.SetKey([0, 1]);
GeoPositionInterpolator17.SetKeyValue([Vector3Double(0.0015708, 0, 4), Vector3Double(0, 0.0015708, 4)]);
Group8.FdChildren.Add(GeoPositionInterpolator17);
Script18 := TScriptNode.Create;
Script18.X3DName := 'RandomTourTime';
FieldVal19 := TSFTime.CreateEvent(Script18, 'set_cycle', True);
Script18.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TSFFloat.Create(Script18, True, 'val', 0);
Script18.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TMFVec3d.Create(Script18, True, 'positions', [Vector3Double(0.0015708, 0, 4), Vector3Double(0, 0.0015708, 4)]);
Script18.AddCustomFieldOrEvent(FieldVal21);
FieldVal22 := TMFVec3d.Create(Script18, True, 'position', [Vector3Double(0.0015708, 0, 4), Vector3Double(0, 0.0015708, 4)]);
Script18.AddCustomFieldOrEvent(FieldVal22);
Script18.SetUrl(['compiled:' + LineEnding +
  'set_cycle=Script18_set_cycle']);
Group8.FdChildren.Add(Script18);
{ ROUTE TourTime.cycleTime TO RandomTourTime.set_cycle }
SafeAddRoute(Group8, TimeSensor16.EventCycleTime, FieldVal19);
{ ROUTE RandomTourTime.position TO TourPosition.keyValue }
SafeAddRoute(Group8, FieldVal22.EventOut, GeoPositionInterpolator17.FdKeyValue.EventIn);
{ ROUTE TourTime.fraction_changed TO TourPosition.set_fraction }
SafeAddRoute(Group8, TimeSensor16.AnyEvent('fraction_changed', False), GeoPositionInterpolator17.EventSet_fraction);
{ ROUTE TourPosition.geovalue_changed TO Tour.set_position }
SafeAddRoute(Group8, GeoPositionInterpolator17.AnyEvent('geovalue_changed', False), GeoViewpoint9.AnyEvent('set_position', False));
X3D0.AddChildren([Group8]);
end;

function Creategeobubbles: TX3DRootNode;
var
  Binder: TgeobubblesScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
    FreeAndNil(CompiledScript18List[_i]);
  SetLength(CompiledScript18List, 0);
  InitgeobubblesPart0;
  InitgeobubblesPart1;
  Binder := TgeobubblesScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegistergeobubblesScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript18List) do
  begin
    CompiledScript18List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachgeobubblesScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
  begin
    CompiledScript18List[_i].Detach;
    FreeAndNil(CompiledScript18List[_i]);
  end;
  SetLength(CompiledScript18List, 0);
end;

procedure UpdategeobubblesScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
    CompiledScript18List[_i].Update(SecondsPassed);
end;

function HandleKeygeobubblesScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript18List) > 0 do
  begin
    FreeAndNil(CompiledScript18List[High(CompiledScript18List)]);
    SetLength(CompiledScript18List, Length(CompiledScript18List) - 1);
  end;
end.
