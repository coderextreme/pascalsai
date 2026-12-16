unit Lottery;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateLottery: TX3DRootNode;
procedure RegisterLotteryScripts(const Scene: TCastleSceneCore);
procedure DetachLotteryScripts;
procedure UpdateLotteryScripts(const SecondsPassed: Single);
function HandleKeyLotteryScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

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
  TScript19Script_JsTimerKind = (TScript19Script_tkSayLater, TScript19Script_tkDelayedBeep, TScript19Script_tkGeneric);
  TScript19Script_JsTimer = record
    Id: Integer;
    Kind: TScript19Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript19Script_JsTimerArray = array of TScript19Script_JsTimer;
  TScript19Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript19Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript19Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript19Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript19Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript19Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript19Script_MFStringArray = array of String;
  TScript19Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FlotteryTickets: TScript19Script_MFStringArray;
    FField_lotteryTickets: TMFString;
    FBack_lotteryTickets: TMFString;
    FDirty_lotteryTickets: Boolean;
    FLastTime_set_lotteryTickets: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript19Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript19Script_JsBeepEvent;
    FOnSpeak: TScript19Script_JsSpeechEvent;
    FOnStopSpeech: TScript19Script_JsStopSpeechEvent;
    FOnSaveText: TScript19Script_JsSaveTextEvent;
    FOnApplyImport: TScript19Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript19Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function FieldToMFString(const Field: TX3DField): TScript19Script_MFStringArray;
  public
    constructor Create(const AHandlerPrefix: String; const AField_lotteryTickets: TMFString = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript19Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript19Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript19Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript19Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript19Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript19Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_lotteryTickets(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_lotteryTickets(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TLotteryScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  ProtoDeclare9: TX3DPrototype;
  FieldDecl11: TX3DInterfaceDeclaration;
  FieldVal11: TMFString;
  Group13: TGroupNode;
  Shape14: TShapeNode;
  Appearance15: TAppearanceNode;
  Material16: TMaterialNode;
  Text17: TTextNode;
  FontStyle18: TFontStyleNode;
  Script19: TScriptNode;
  FieldVal20: TMFString;
  CompiledScript19List: array of TScript19Script;
  WorldInfo21: TWorldInfoNode;
  ProtoInstance22: TX3DPrototypeNode;
  ProtoInstance22Inst: TX3DNode;

constructor TScript19Script.Create(const AHandlerPrefix: String; const AField_lotteryTickets: TMFString = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FlotteryTickets := nil;
  FField_lotteryTickets := nil;
  FBack_lotteryTickets := TMFString.CreateUndefined(nil, False, 'lotteryTickets');
  FDirty_lotteryTickets := False;
  FLastTime_set_lotteryTickets := TX3DTime.Oldest;
  FField_lotteryTickets := AField_lotteryTickets;
  if AField_lotteryTickets <> nil then
  begin
    SetLength(FlotteryTickets, AField_lotteryTickets.Items.Count);
    for _i := 0 to AField_lotteryTickets.Items.Count - 1 do
      FlotteryTickets[_i] := AField_lotteryTickets.Items[_i];
  end;
  if FField_lotteryTickets <> nil then
    FField_lotteryTickets.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_lotteryTickets);
end;

class function TScript19Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript19Script;
begin
  Result := TScript19Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('lotteryTickets') as TMFString);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript19Script.Destroy;
begin
  FreeAndNil(FBack_lotteryTickets);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript19Script.Detach;
begin
  FScriptNode := nil;
  if FField_lotteryTickets <> nil then
  begin
    FField_lotteryTickets.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_lotteryTickets);
    FField_lotteryTickets := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript19Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_lotteryTickets then
  begin
    FDirty_lotteryTickets := False;
    if FField_lotteryTickets <> nil then
    begin
      FField_lotteryTickets.Items.Clear;
      FBack_lotteryTickets.Items.Clear;
      for _i := 0 to High(FlotteryTickets) do
      begin
        FField_lotteryTickets.Items.Add(FlotteryTickets[_i]);
        FBack_lotteryTickets.Items.Add(FlotteryTickets[_i]);
      end;
      if (FField_lotteryTickets.ParentNode is TX3DNode) and (TX3DNode(FField_lotteryTickets.ParentNode).Scene <> nil) then
        FField_lotteryTickets.EventOut.Send(FBack_lotteryTickets, TX3DNode(FField_lotteryTickets.ParentNode).Scene.NextEventTime)
      else
        FField_lotteryTickets.EventOut.Send(FBack_lotteryTickets, Time);
    end;
  end;
end;

function TScript19Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript19Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript19Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript19Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript19Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript19Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript19Script.JsSpeechCancel;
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

function TScript19Script.JsSetTimeout(const AKind: TScript19Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript19Script.JsClearTimeout(const AId: Integer);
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

function TScript19Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript19Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript19Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript19Script.Consume(const E: String);
begin
end;

procedure TScript19Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript19Script_JsTimer;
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
      TScript19Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript19Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript19Script.FieldToMFString(const Field: TX3DField): TScript19Script_MFStringArray;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFString then
  begin
    SetLength(Result, TMFString(Field).Items.Count);
    for _i := 0 to TMFString(Field).Items.Count - 1 do
      Result[_i] := TMFString(Field).Items[_i];
  end;
end;

procedure TScript19Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_lotteryTickets', {$ifdef FPC}@{$endif}Set_lotteryTickets);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'lotteryTickets', {$ifdef FPC}@{$endif}Set_lotteryTickets);
end;

procedure TScript19Script.OnNotif_set_lotteryTickets(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_lotteryTickets(Value, Time);
end;

procedure TScript19Script.Set_lotteryTickets(Value: TX3DField; const Time: TX3DTime);
var
  _arg_value: TScript19Script_MFStringArray;
begin
  if (Time.Seconds = FLastTime_set_lotteryTickets.Seconds) and (Time.PlusTicks = FLastTime_set_lotteryTickets.PlusTicks) then Exit;
  FLastTime_set_lotteryTickets := Time;
  _arg_value := FieldToMFString(Value);
  FlushOutputs(Time);
end;

procedure TLotteryScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script19_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript19List);
    Prefix := 'Script19_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_lotteryTickets=' + Prefix + 'set_lotteryTickets' + LineEnding +
      'lotteryTickets=' + Prefix + 'lotteryTickets']);
    SetLength(CompiledScript19List, Idx + 1);
    CompiledScript19List[Idx] := TScript19Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitLotteryPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'Lottery.x3d';
X3D0.Meta['description'] := 'Example of two strings, Scratcher and Power Ball being displayed in a Text node';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := '11 Dec 2026';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/I_have_not_uploaded_yet/Lottery.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group8 := TGroupNode.Create;
ProtoDeclare9 := CreateEmptyPrototype('Lottery');
ProtoDeclare9.X3DName := 'Lottery';
FieldVal11 := TMFString.Create(nil, True, 'lotteryTickets', ['Overwritten', 'Buggy']);
FieldDecl11 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl11.FieldOrEvent := FieldVal11;
FieldVal11.ParentInterfaceDeclaration := FieldDecl11;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl11);
Group13 := TGroupNode.Create;
Shape14 := TShapeNode.Create;
Appearance15 := TAppearanceNode.Create;
Material16 := TMaterialNode.Create;
Material16.DiffuseColor := Vector3(1, 1, 1);
Appearance15.Material := Material16;
Shape14.Appearance := Appearance15;
Text17 := TTextNode.Create;
FontStyle18 := TFontStyleNode.Create;
FontStyle18.Size := 0.23;
Text17.FontStyle := FontStyle18;
Text17.FieldOrEvent('string', True).IsClauseNamesAdd('lotteryTickets');
Shape14.Geometry := Text17;
Group13.FdChildren.Add(Shape14);
Script19 := TScriptNode.Create;
Script19.X3DName := 'protoValueTransformerScript';
Script19.DirectOutput := True;
Script19.MustEvaluate := True;
FieldVal20 := TMFString.CreateUndefined(Script19, True, 'lotteryTickets');
Script19.AddCustomFieldOrEvent(FieldVal20);
Script19.FieldOrEvent('lotteryTickets', True).IsClauseNamesAdd('lotteryTickets');
Script19.SetUrl(['compiled:' + LineEnding +
  'set_lotteryTickets=Script19_set_lotteryTickets' + LineEnding +
  'lotteryTickets=Script19_lotteryTickets']);
end;

procedure InitLotteryPart1;
begin
Group13.FdChildren.Add(Script19);
ProtoDeclare9.Node.FdChildren.Add(Group13);
X3D0.AddPrototype(ProtoDeclare9);
WorldInfo21 := TWorldInfoNode.Create;
WorldInfo21.Title := 'Lottery.x3d';
Group8.FdChildren.Add(WorldInfo21);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance22.X3DName := 'lotto';
if ProtoInstance22.Field('lotteryTickets') <> nil then (ProtoInstance22.Field('lotteryTickets') as TMFString).Send(['Scratcher', 'Power Ball']);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
Group8.FdChildren.Add(ProtoInstance22Inst);
X3D0.AddChildren([Group8]);
end;

function CreateLottery: TX3DRootNode;
var
  Binder: TLotteryScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript19List) do
    FreeAndNil(CompiledScript19List[_i]);
  SetLength(CompiledScript19List, 0);
  InitLotteryPart0;
  InitLotteryPart1;
  Binder := TLotteryScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterLotteryScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript19List) do
  begin
    CompiledScript19List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachLotteryScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript19List) do
  begin
    CompiledScript19List[_i].Detach;
    FreeAndNil(CompiledScript19List[_i]);
  end;
  SetLength(CompiledScript19List, 0);
end;

procedure UpdateLotteryScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript19List) do
    CompiledScript19List[_i].Update(SecondsPassed);
end;

function HandleKeyLotteryScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript19List) > 0 do
  begin
    FreeAndNil(CompiledScript19List[High(CompiledScript19List)]);
    SetLength(CompiledScript19List, Length(CompiledScript19List) - 1);
  end;
end.
