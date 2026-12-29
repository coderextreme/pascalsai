unit bobblespheres;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbobblespheres: TX3DRootNode;
procedure RegisterbobblespheresScripts(const Scene: TCastleSceneCore);
procedure DetachbobblespheresScripts;
procedure UpdatebobblespheresScripts(const SecondsPassed: Single);
function HandleKeybobblespheresScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleLog;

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
  TScript41Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FtargetMaterial: TX3DNode;
    FmatNode: TX3DNode;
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
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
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
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_color(Value: TX3DField; const Time: TX3DTime);
    procedure Set_roughness(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript60Script_JsTimerKind = (TScript60Script_tkSayLater, TScript60Script_tkDelayedBeep, TScript60Script_tkGeneric);
  TScript60Script_JsTimer = record
    Id: Integer;
    Kind: TScript60Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript60Script_JsTimerArray = array of TScript60Script_JsTimer;
  TScript60Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript60Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript60Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript60Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript60Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript60Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript60Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FtargetMaterial: TX3DNode;
    FmatNode: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript60Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript60Script_JsBeepEvent;
    FOnSpeak: TScript60Script_JsSpeechEvent;
    FOnStopSpeech: TScript60Script_JsStopSpeechEvent;
    FOnSaveText: TScript60Script_JsSaveTextEvent;
    FOnApplyImport: TScript60Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript60Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript60Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript60Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript60Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript60Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript60Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript60Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_roughness(Value: TX3DField; const Time: TX3DTime);
  end;

  TbobblespheresScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  WorldInfo7: TWorldInfoNode;
  NavigationInfo8: TNavigationInfoNode;
  Background9: TBackgroundNode;
  Viewpoint10: TViewpointNode;
  DirectionalLight11: TDirectionalLightNode;
  Transform12: TTransformNode;
  Shape13: TShapeNode;
  Appearance14: TAppearanceNode;
  PhysicalMaterial15: TPhysicalMaterialNode;
  Sphere16: TSphereNode;
  Transform17: TTransformNode;
  Shape18: TShapeNode;
  Appearance19: TAppearanceNode;
  PhysicalMaterial20: TPhysicalMaterialNode;
  Sphere21: TSphereNode;
  Transform22: TTransformNode;
  Shape23: TShapeNode;
  Appearance24: TAppearanceNode;
  PhysicalMaterial25: TPhysicalMaterialNode;
  Sphere26: TSphereNode;
  Transform27: TTransformNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  PhysicalMaterial30: TPhysicalMaterialNode;
  Sphere31: TSphereNode;
  Transform32: TTransformNode;
  Shape33: TShapeNode;
  Appearance34: TAppearanceNode;
  PhysicalMaterial35: TPhysicalMaterialNode;
  Sphere36: TSphereNode;
  TimeSensor37: TTimeSensorNode;
  PositionInterpolator38: TPositionInterpolatorNode;
  ColorInterpolator39: TColorInterpolatorNode;
  ScalarInterpolator40: TScalarInterpolatorNode;
  Script41: TScriptNode;
  FieldVal42: TX3DEvent;
  FieldVal43: TX3DEvent;
  FieldVal44: TSFNode;
  CompiledScript41List: array of TScript41Script;
  Transform52: TTransformNode;
  Shape53: TShapeNode;
  Appearance54: TAppearanceNode;
  PhysicalMaterial55: TPhysicalMaterialNode;
  Sphere56: TSphereNode;
  TimeSensor57: TTimeSensorNode;
  PositionInterpolator58: TPositionInterpolatorNode;
  ScalarInterpolator59: TScalarInterpolatorNode;
  Script60: TScriptNode;
  FieldVal61: TX3DEvent;
  FieldVal62: TSFNode;
  CompiledScript60List: array of TScript60Script;
  Transform68: TTransformNode;
  Shape69: TShapeNode;
  Appearance70: TAppearanceNode;
  PhysicalMaterial71: TPhysicalMaterialNode;
  IORMaterialExtension72: TIORMaterialExtensionNode;
  Sphere73: TSphereNode;
  TimeSensor74: TTimeSensorNode;
  PositionInterpolator75: TPositionInterpolatorNode;
  ScalarInterpolator76: TScalarInterpolatorNode;
  Transform81: TTransformNode;
  Shape82: TShapeNode;
  Appearance83: TAppearanceNode;
  PhysicalMaterial84: TPhysicalMaterialNode;
  IridescenceMaterialExtension85: TIridescenceMaterialExtensionNode;
  Sphere86: TSphereNode;
  TimeSensor87: TTimeSensorNode;
  PositionInterpolator88: TPositionInterpolatorNode;
  ScalarInterpolator89: TScalarInterpolatorNode;

constructor TScript41Script.Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FtargetMaterial := nil;
  FmatNode := nil;
  if AField_targetMaterial <> nil then FtargetMaterial := AField_targetMaterial.Value;
  FmatNode := nil;
end;

class function TScript41Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
begin
  Result := TScript41Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('targetMaterial') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript41Script.Destroy;
begin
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
begin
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
procedure TScript41Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
begin
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(EventName);
  if (FOE is TX3DField) and TX3DField(FOE).Exposed then
    E := TX3DField(FOE).EventIn
  else if FOE is TX3DEvent then
    E := TX3DEvent(FOE)
  else
    Exit;
  if E is TSFVec3fEvent then TSFVec3fEvent(E).Send(Val, Time)
  else if E is TSFColorEvent then TSFColorEvent(E).Send(Val, Time);
end;

procedure TScript41Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
begin
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(EventName);
  if (FOE is TX3DField) and TX3DField(FOE).Exposed then
    E := TX3DField(FOE).EventIn
  else if FOE is TX3DEvent then
    E := TX3DEvent(FOE)
  else
    Exit;
  if E is TSFFloatEvent then TSFFloatEvent(E).Send(Val, Time)
  else if E is TSFDoubleEvent then TSFDoubleEvent(E).Send(Val, Time)
  else if E is TSFTimeEvent then TSFTimeEvent(E).Send(Val, Time)
  else if E is TSFInt32Event then TSFInt32Event(E).Send(System.Round(Val), Time)
  else if E is TSFBoolEvent then TSFBoolEvent(E).Send(Val <> 0, Time);
end;

procedure TScript41Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_color', {$ifdef FPC}@{$endif}Set_color);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_roughness', {$ifdef FPC}@{$endif}Set_roughness);
end;

procedure TScript41Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FmatNode := FtargetMaterial;
end;

procedure TScript41Script.Set_color(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFColor) then Exit;
  if ((FmatNode) <> nil) then
  begin
    SendNodeVec3(FmatNode, 'baseColor', (TSFColor(Value)).Value, Time);
  end;
end;

procedure TScript41Script.Set_roughness(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  if ((FmatNode) <> nil) then
  begin
    SendNodeFloat(FmatNode, 'roughness', (TSFFloat(Value)).Value, Time);
  end;
end;

constructor TScript60Script.Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FtargetMaterial := nil;
  FmatNode := nil;
  if AField_targetMaterial <> nil then FtargetMaterial := AField_targetMaterial.Value;
  FmatNode := nil;
end;

class function TScript60Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript60Script;
begin
  Result := TScript60Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('targetMaterial') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript60Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript60Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript60Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript60Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript60Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript60Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript60Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript60Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript60Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript60Script.JsSpeechCancel;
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

function TScript60Script.JsSetTimeout(const AKind: TScript60Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript60Script.JsClearTimeout(const AId: Integer);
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

function TScript60Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript60Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript60Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript60Script.Consume(const E: String);
begin
end;

procedure TScript60Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript60Script_JsTimer;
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
      TScript60Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript60Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript60Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
begin
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(EventName);
  if (FOE is TX3DField) and TX3DField(FOE).Exposed then
    E := TX3DField(FOE).EventIn
  else if FOE is TX3DEvent then
    E := TX3DEvent(FOE)
  else
    Exit;
  if E is TSFFloatEvent then TSFFloatEvent(E).Send(Val, Time)
  else if E is TSFDoubleEvent then TSFDoubleEvent(E).Send(Val, Time)
  else if E is TSFTimeEvent then TSFTimeEvent(E).Send(Val, Time)
  else if E is TSFInt32Event then TSFInt32Event(E).Send(System.Round(Val), Time)
  else if E is TSFBoolEvent then TSFBoolEvent(E).Send(Val <> 0, Time);
end;

procedure TScript60Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_roughness', {$ifdef FPC}@{$endif}Set_roughness);
end;

procedure TScript60Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FmatNode := FtargetMaterial;
end;

procedure TScript60Script.Set_roughness(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  if ((FmatNode) <> nil) then
  begin
    SendNodeFloat(FmatNode, 'roughness', (TSFFloat(Value)).Value, Time);
  end;
end;

procedure TbobblespheresScriptBinder.BindNode(Node: TX3DNode);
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
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_color=' + Prefix + 'set_color' + LineEnding +
      'set_roughness=' + Prefix + 'set_roughness']);
    SetLength(CompiledScript41List, Idx + 1);
    CompiledScript41List[Idx] := TScript41Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script60_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript60List);
    Prefix := 'Script60_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_roughness=' + Prefix + 'set_roughness']);
    SetLength(CompiledScript60List, Idx + 1);
    CompiledScript60List[Idx] := TScript60Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbobblespheresPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['X_ITE'] := 1;
X3D0.Meta['title'] := 'Bobble Spheres Full Animation (Final Working)';
X3D0.Meta['description'] := 'Full scene with corrected Script nodes that use the initialize() function to safely reference nodes and prevent race conditions.';
X3D0.Meta['creator'] := 'Generated from Python script by John Carlson';
Group6 := TGroupNode.Create;
WorldInfo7 := TWorldInfoNode.Create;
WorldInfo7.Title := 'Bobble Spheres (PBR Full Animation)';
Group6.FdChildren.Add(WorldInfo7);
NavigationInfo8 := TNavigationInfoNode.Create;
Group6.FdChildren.Add(NavigationInfo8);
Background9 := TBackgroundNode.Create;
Background9.SetSkyAngle([1.57]);
Background9.SetSkyColor([Vector3(0.15, 0.25, 0.8), Vector3(0.9, 0.9, 0.9)]);
Group6.FdChildren.Add(Background9);
Viewpoint10 := TViewpointNode.Create;
Viewpoint10.Description := 'Initial Camera';
Viewpoint10.Position := Vector3(-70, 15, -25);
Viewpoint10.Orientation := Vector4(0.147, 0.989, 0.005, -1.82);
Viewpoint10.FieldOfView := 0.349;
Group6.FdChildren.Add(Viewpoint10);
DirectionalLight11 := TDirectionalLightNode.Create;
DirectionalLight11.Direction := Vector3(-0.5, -1, -0.5);
DirectionalLight11.Intensity := 2;
Group6.FdChildren.Add(DirectionalLight11);
{ Static objects }
Transform12 := TTransformNode.Create;
Transform12.Translation := Vector3(0, -1000, -1);
Shape13 := TShapeNode.Create;
Appearance14 := TAppearanceNode.Create;
PhysicalMaterial15 := TPhysicalMaterialNode.Create;
PhysicalMaterial15.BaseColor := Vector3(0.5, 0.5, 0.5);
Appearance14.Material := PhysicalMaterial15;
Shape13.Appearance := Appearance14;
Sphere16 := TSphereNode.Create;
Sphere16.Radius := 1000;
Shape13.Geometry := Sphere16;
end;

procedure InitbobblespheresPart1;
begin
Transform12.FdChildren.Add(Shape13);
Group6.FdChildren.Add(Transform12);
Transform17 := TTransformNode.Create;
Transform17.Translation := Vector3(0, 1, 0);
Shape18 := TShapeNode.Create;
Appearance19 := TAppearanceNode.Create;
PhysicalMaterial20 := TPhysicalMaterialNode.Create;
PhysicalMaterial20.BaseColor := Vector3(0.9, 0.9, 0.9);
PhysicalMaterial20.Transparency := 0.9; { mapped from transmissionFactor }
PhysicalMaterial20.Roughness := 0;
{ PhysicalMaterial.indexOfRefraction = 1.5 skipped (use IORMaterialExtension in CGE) }
Appearance19.Material := PhysicalMaterial20;
Shape18.Appearance := Appearance19;
Sphere21 := TSphereNode.Create;
Shape18.Geometry := Sphere21;
Transform17.FdChildren.Add(Shape18);
Group6.FdChildren.Add(Transform17);
Transform22 := TTransformNode.Create;
Transform22.Translation := Vector3(-4, 1, 0);
Shape23 := TShapeNode.Create;
Appearance24 := TAppearanceNode.Create;
PhysicalMaterial25 := TPhysicalMaterialNode.Create;
PhysicalMaterial25.BaseColor := Vector3(1, 0.95, 0.9);
PhysicalMaterial25.Transparency := 0.8; { mapped from transmissionFactor }
PhysicalMaterial25.Roughness := 0.05;
{ PhysicalMaterial.indexOfRefraction = 1.1 skipped (use IORMaterialExtension in CGE) }
Appearance24.Material := PhysicalMaterial25;
Shape23.Appearance := Appearance24;
Sphere26 := TSphereNode.Create;
Shape23.Geometry := Sphere26;
Transform22.FdChildren.Add(Shape23);
Group6.FdChildren.Add(Transform22);
Transform27 := TTransformNode.Create;
Transform27.Translation := Vector3(4, 1, 0);
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
PhysicalMaterial30 := TPhysicalMaterialNode.Create;
PhysicalMaterial30.BaseColor := Vector3(0.7, 0.6, 0.5);
PhysicalMaterial30.Roughness := 0.1;
Appearance29.Material := PhysicalMaterial30;
end;

procedure InitbobblespheresPart2;
begin
Shape28.Appearance := Appearance29;
Sphere31 := TSphereNode.Create;
Shape28.Geometry := Sphere31;
Transform27.FdChildren.Add(Shape28);
Group6.FdChildren.Add(Transform27);
{ === DYNAMICALLY GENERATED SPHERES === }
{ Example: Matte Sphere with animated color and roughness (Using initialize()) }
Transform32 := TTransformNode.Create;
Transform32.X3DName := 'T_0';
Transform32.Translation := Vector3(-10.871, 0.2, -10.453);
Shape33 := TShapeNode.Create;
Appearance34 := TAppearanceNode.Create;
PhysicalMaterial35 := TPhysicalMaterialNode.Create;
PhysicalMaterial35.X3DName := 'M_0';
PhysicalMaterial35.BaseColor := Vector3(0.627, 0.003, 0.165);
Appearance34.Material := PhysicalMaterial35;
Shape33.Appearance := Appearance34;
Sphere36 := TSphereNode.Create;
Sphere36.Radius := 0.2;
Shape33.Geometry := Sphere36;
Transform32.FdChildren.Add(Shape33);
Group6.FdChildren.Add(Transform32);
TimeSensor37 := TTimeSensorNode.Create;
TimeSensor37.X3DName := 'C_0';
TimeSensor37.CycleInterval := 5.21;
TimeSensor37.Loop := True;
Group6.FdChildren.Add(TimeSensor37);
PositionInterpolator38 := TPositionInterpolatorNode.Create;
PositionInterpolator38.X3DName := 'PI_0';
PositionInterpolator38.SetKey([0, 0.5, 1]);
PositionInterpolator38.SetKeyValue([Vector3(-10.871, 0.2, -10.453), Vector3(-10.871, 0.6, -10.453), Vector3(-10.871, 0.2, -10.453)]);
Group6.FdChildren.Add(PositionInterpolator38);
ColorInterpolator39 := TColorInterpolatorNode.Create;
ColorInterpolator39.X3DName := 'CI_0';
ColorInterpolator39.SetKey([0, 0.5, 1]);
ColorInterpolator39.SetKeyValue([Vector3(0.627, 0.003, 0.165), Vector3(0.011, 0.583, 0.443), Vector3(0.627, 0.003, 0.165)]);
Group6.FdChildren.Add(ColorInterpolator39);
ScalarInterpolator40 := TScalarInterpolatorNode.Create;
ScalarInterpolator40.X3DName := 'SI_0';
ScalarInterpolator40.SetKey([0, 0.5, 1]);
end;

procedure InitbobblespheresPart3;
begin
ScalarInterpolator40.SetKeyValue([1, 0.4, 1]);
Group6.FdChildren.Add(ScalarInterpolator40);
Script41 := TScriptNode.Create;
Script41.X3DName := 'Animator_0';
FieldVal42 := TSFColor.CreateEvent(Script41, 'set_color', True);
Script41.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.CreateEvent(Script41, 'set_roughness', True);
Script41.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFNode.CreateUndefined(Script41, False, 'targetMaterial');
Script41.AddCustomFieldOrEvent(FieldVal44);
FieldVal44.Value := PhysicalMaterial35;
Script41.SetUrl(['compiled:' + LineEnding +
  'initialize=Script41_initialize' + LineEnding +
  'set_color=Script41_set_color' + LineEnding +
  'set_roughness=Script41_set_roughness']);
Group6.FdChildren.Add(Script41);
{ ROUTE C_0.fraction_changed TO PI_0.set_fraction }
SafeAddRoute(Group6, TimeSensor37.AnyEvent('fraction_changed', False), PositionInterpolator38.EventSet_fraction);
{ ROUTE PI_0.value_changed TO T_0.set_translation }
SafeAddRoute(Group6, PositionInterpolator38.AnyEvent('value_changed', False), Transform32.AnyEvent('set_translation', False));
{ ROUTE C_0.fraction_changed TO CI_0.set_fraction }
SafeAddRoute(Group6, TimeSensor37.AnyEvent('fraction_changed', False), ColorInterpolator39.EventSet_fraction);
{ ROUTE CI_0.value_changed TO Animator_0.set_color }
SafeAddRoute(Group6, ColorInterpolator39.AnyEvent('value_changed', False), FieldVal42);
{ ROUTE C_0.fraction_changed TO SI_0.set_fraction }
SafeAddRoute(Group6, TimeSensor37.AnyEvent('fraction_changed', False), ScalarInterpolator40.EventSet_fraction);
{ ROUTE SI_0.value_changed TO Animator_0.set_roughness }
SafeAddRoute(Group6, ScalarInterpolator40.AnyEvent('value_changed', False), FieldVal43);
{ Example: Metal Sphere with animated roughness (Using initialize()) }
Transform52 := TTransformNode.Create;
Transform52.X3DName := 'T_1';
Transform52.Translation := Vector3(-10.411, 0.2, -9.16);
Shape53 := TShapeNode.Create;
Appearance54 := TAppearanceNode.Create;
PhysicalMaterial55 := TPhysicalMaterialNode.Create;
PhysicalMaterial55.X3DName := 'M_1';
PhysicalMaterial55.BaseColor := Vector3(0.707, 0.888, 0.536);
PhysicalMaterial55.Roughness := 0.2;
Appearance54.Material := PhysicalMaterial55;
Shape53.Appearance := Appearance54;
Sphere56 := TSphereNode.Create;
Sphere56.Radius := 0.2;
Shape53.Geometry := Sphere56;
end;

procedure InitbobblespheresPart4;
begin
Transform52.FdChildren.Add(Shape53);
Group6.FdChildren.Add(Transform52);
TimeSensor57 := TTimeSensorNode.Create;
TimeSensor57.X3DName := 'C_1';
TimeSensor57.CycleInterval := 4.15;
TimeSensor57.Loop := True;
Group6.FdChildren.Add(TimeSensor57);
PositionInterpolator58 := TPositionInterpolatorNode.Create;
PositionInterpolator58.X3DName := 'PI_1';
PositionInterpolator58.SetKey([0, 0.5, 1]);
PositionInterpolator58.SetKeyValue([Vector3(-10.411, 0.2, -9.16), Vector3(-10.411, 0.6, -9.16), Vector3(-10.411, 0.2, -9.16)]);
Group6.FdChildren.Add(PositionInterpolator58);
ScalarInterpolator59 := TScalarInterpolatorNode.Create;
ScalarInterpolator59.X3DName := 'SI_1';
ScalarInterpolator59.SetKey([0, 0.5, 1]);
ScalarInterpolator59.SetKeyValue([0.5, 0, 0.5]);
Group6.FdChildren.Add(ScalarInterpolator59);
Script60 := TScriptNode.Create;
Script60.X3DName := 'Animator_1';
FieldVal61 := TSFFloat.CreateEvent(Script60, 'set_roughness', True);
Script60.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TSFNode.CreateUndefined(Script60, False, 'targetMaterial');
Script60.AddCustomFieldOrEvent(FieldVal62);
FieldVal62.Value := PhysicalMaterial55;
Script60.SetUrl(['compiled:' + LineEnding +
  'initialize=Script60_initialize' + LineEnding +
  'set_roughness=Script60_set_roughness']);
Group6.FdChildren.Add(Script60);
{ ROUTE C_1.fraction_changed TO PI_1.set_fraction }
SafeAddRoute(Group6, TimeSensor57.AnyEvent('fraction_changed', False), PositionInterpolator58.EventSet_fraction);
{ ROUTE PI_1.value_changed TO T_1.set_translation }
SafeAddRoute(Group6, PositionInterpolator58.AnyEvent('value_changed', False), Transform52.AnyEvent('set_translation', False));
{ ROUTE C_1.fraction_changed TO SI_1.set_fraction }
SafeAddRoute(Group6, TimeSensor57.AnyEvent('fraction_changed', False), ScalarInterpolator59.EventSet_fraction);
{ ROUTE SI_1.value_changed TO Animator_1.set_roughness }
SafeAddRoute(Group6, ScalarInterpolator59.AnyEvent('value_changed', False), FieldVal61);
{ The extension-based spheres were already correct and need no changes }
Transform68 := TTransformNode.Create;
Transform68.X3DName := 'T_2';
Transform68.Translation := Vector3(-10.155, 0.2, -8.324);
Shape69 := TShapeNode.Create;
Appearance70 := TAppearanceNode.Create;
end;

procedure InitbobblespheresPart5;
begin
PhysicalMaterial71 := TPhysicalMaterialNode.Create;
PhysicalMaterial71.Transparency := 0.95; { mapped from transmissionFactor }
PhysicalMaterial71.Roughness := 0.05;
IORMaterialExtension72 := TIORMaterialExtensionNode.Create;
IORMaterialExtension72.X3DName := 'IOR_2';
IORMaterialExtension72.IndexOfRefraction := 1.5;
PhysicalMaterial71.FdExtensions.Add(IORMaterialExtension72);
Appearance70.Material := PhysicalMaterial71;
Shape69.Appearance := Appearance70;
Sphere73 := TSphereNode.Create;
Sphere73.Radius := 0.2;
Shape69.Geometry := Sphere73;
Transform68.FdChildren.Add(Shape69);
Group6.FdChildren.Add(Transform68);
TimeSensor74 := TTimeSensorNode.Create;
TimeSensor74.X3DName := 'C_2';
TimeSensor74.CycleInterval := 3.88;
TimeSensor74.Loop := True;
Group6.FdChildren.Add(TimeSensor74);
PositionInterpolator75 := TPositionInterpolatorNode.Create;
PositionInterpolator75.X3DName := 'PI_2';
PositionInterpolator75.SetKey([0, 0.5, 1]);
PositionInterpolator75.SetKeyValue([Vector3(-10.155, 0.2, -8.324), Vector3(-10.155, 0.6, -8.324), Vector3(-10.155, 0.2, -8.324)]);
Group6.FdChildren.Add(PositionInterpolator75);
ScalarInterpolator76 := TScalarInterpolatorNode.Create;
ScalarInterpolator76.X3DName := 'SI_2';
ScalarInterpolator76.SetKey([0, 0.5, 1]);
ScalarInterpolator76.SetKeyValue([1.4, 1.7, 1.4]);
Group6.FdChildren.Add(ScalarInterpolator76);
{ ROUTE C_2.fraction_changed TO PI_2.set_fraction }
SafeAddRoute(Group6, TimeSensor74.AnyEvent('fraction_changed', False), PositionInterpolator75.EventSet_fraction);
{ ROUTE PI_2.value_changed TO T_2.set_translation }
SafeAddRoute(Group6, PositionInterpolator75.AnyEvent('value_changed', False), Transform68.AnyEvent('set_translation', False));
{ ROUTE C_2.fraction_changed TO SI_2.set_fraction }
SafeAddRoute(Group6, TimeSensor74.AnyEvent('fraction_changed', False), ScalarInterpolator76.EventSet_fraction);
{ ROUTE SI_2.value_changed TO IOR_2.set_indexOfRefraction }
SafeAddRoute(Group6, ScalarInterpolator76.AnyEvent('value_changed', False), IORMaterialExtension72.AnyEvent('set_indexOfRefraction', False));
Transform81 := TTransformNode.Create;
Transform81.X3DName := 'T_3';
Transform81.Translation := Vector3(-10.518, 0.2, -7.283);
end;

procedure InitbobblespheresPart6;
begin
Shape82 := TShapeNode.Create;
Appearance83 := TAppearanceNode.Create;
PhysicalMaterial84 := TPhysicalMaterialNode.Create;
PhysicalMaterial84.Transparency := 0.95; { mapped from transmissionFactor }
PhysicalMaterial84.Roughness := 0.05;
{ PhysicalMaterial.indexOfRefraction = 1.33 skipped (use IORMaterialExtension in CGE) }
IridescenceMaterialExtension85 := TIridescenceMaterialExtensionNode.Create;
IridescenceMaterialExtension85.X3DName := 'IRI_3';
IridescenceMaterialExtension85.Iridescence := 1;
IridescenceMaterialExtension85.IridescenceIndexOfRefraction := 1.3;
IridescenceMaterialExtension85.IridescenceThicknessMinimum := 100;
PhysicalMaterial84.FdExtensions.Add(IridescenceMaterialExtension85);
Appearance83.Material := PhysicalMaterial84;
Shape82.Appearance := Appearance83;
Sphere86 := TSphereNode.Create;
Sphere86.Radius := 0.2;
Shape82.Geometry := Sphere86;
Transform81.FdChildren.Add(Shape82);
Group6.FdChildren.Add(Transform81);
TimeSensor87 := TTimeSensorNode.Create;
TimeSensor87.X3DName := 'C_3';
TimeSensor87.CycleInterval := 6;
TimeSensor87.Loop := True;
Group6.FdChildren.Add(TimeSensor87);
PositionInterpolator88 := TPositionInterpolatorNode.Create;
PositionInterpolator88.X3DName := 'PI_3';
PositionInterpolator88.SetKey([0, 0.5, 1]);
PositionInterpolator88.SetKeyValue([Vector3(-10.518, 0.2, -7.283), Vector3(-10.518, 0.6, -7.283), Vector3(-10.518, 0.2, -7.283)]);
Group6.FdChildren.Add(PositionInterpolator88);
ScalarInterpolator89 := TScalarInterpolatorNode.Create;
ScalarInterpolator89.X3DName := 'SI_3';
ScalarInterpolator89.SetKey([0, 0.5, 1]);
ScalarInterpolator89.SetKeyValue([100, 700, 100]);
Group6.FdChildren.Add(ScalarInterpolator89);
{ ROUTE C_3.fraction_changed TO PI_3.set_fraction }
SafeAddRoute(Group6, TimeSensor87.AnyEvent('fraction_changed', False), PositionInterpolator88.EventSet_fraction);
{ ROUTE PI_3.value_changed TO T_3.set_translation }
SafeAddRoute(Group6, PositionInterpolator88.AnyEvent('value_changed', False), Transform81.AnyEvent('set_translation', False));
{ ROUTE C_3.fraction_changed TO SI_3.set_fraction }
SafeAddRoute(Group6, TimeSensor87.AnyEvent('fraction_changed', False), ScalarInterpolator89.EventSet_fraction);
end;

procedure InitbobblespheresPart7;
begin
{ ROUTE SI_3.value_changed TO IRI_3.set_iridescenceThicknessMaximum }
SafeAddRoute(Group6, ScalarInterpolator89.AnyEvent('value_changed', False), IridescenceMaterialExtension85.AnyEvent('set_iridescenceThicknessMaximum', False));
X3D0.AddChildren([Group6]);
end;

function Createbobblespheres: TX3DRootNode;
var
  Binder: TbobblespheresScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript41List) do
    FreeAndNil(CompiledScript41List[_i]);
  SetLength(CompiledScript41List, 0);
  for _i := 0 to High(CompiledScript60List) do
    FreeAndNil(CompiledScript60List[_i]);
  SetLength(CompiledScript60List, 0);
  InitbobblespheresPart0;
  InitbobblespheresPart1;
  InitbobblespheresPart2;
  InitbobblespheresPart3;
  InitbobblespheresPart4;
  InitbobblespheresPart5;
  InitbobblespheresPart6;
  InitbobblespheresPart7;
  Binder := TbobblespheresScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbobblespheresScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript41List[_i].Initialized) then
      CompiledScript41List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript60List) do
  begin
    CompiledScript60List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript60List[_i].Initialized) then
      CompiledScript60List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachbobblespheresScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].Detach;
    FreeAndNil(CompiledScript41List[_i]);
  end;
  SetLength(CompiledScript41List, 0);
  for _i := 0 to High(CompiledScript60List) do
  begin
    CompiledScript60List[_i].Detach;
    FreeAndNil(CompiledScript60List[_i]);
  end;
  SetLength(CompiledScript60List, 0);
end;

procedure UpdatebobblespheresScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript41List) do
    CompiledScript41List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript60List) do
    CompiledScript60List[_i].Update(SecondsPassed);
end;

function HandleKeybobblespheresScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript41List) > 0 do
  begin
    FreeAndNil(CompiledScript41List[High(CompiledScript41List)]);
    SetLength(CompiledScript41List, Length(CompiledScript41List) - 1);
  end;
  while Length(CompiledScript60List) > 0 do
  begin
    FreeAndNil(CompiledScript60List[High(CompiledScript60List)]);
    SetLength(CompiledScript60List, Length(CompiledScript60List) - 1);
  end;
end.
