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

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

type
  TScript40Script_JsTimerKind = (TScript40Script_tkSayLater, TScript40Script_tkDelayedBeep, TScript40Script_tkGeneric);
  TScript40Script_JsTimer = record
    Id: Integer;
    Kind: TScript40Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript40Script_JsTimerArray = array of TScript40Script_JsTimer;
  TScript40Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript40Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript40Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript40Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript40Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript40Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript40Script_MFFloatArray = array of Single;
  TScript40Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FtargetMaterial: TX3DNode;
    FmatNode: TScript40Script_MFFloatArray;
    FMasterGain: Single;
    FTimers: TScript40Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript40Script_JsBeepEvent;
    FOnSpeak: TScript40Script_JsSpeechEvent;
    FOnStopSpeech: TScript40Script_JsStopSpeechEvent;
    FOnSaveText: TScript40Script_JsSaveTextEvent;
    FOnApplyImport: TScript40Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript40Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function GetNodeMFFloat(const Node: TX3DNode; const FieldName: String): TScript40Script_MFFloatArray;
  public
    constructor Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript40Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript40Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript40Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript40Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript40Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript40Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_color(Value: TX3DField; const Time: TX3DTime);
    procedure Set_roughness(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript53Script_JsTimerKind = (TScript53Script_tkSayLater, TScript53Script_tkDelayedBeep, TScript53Script_tkGeneric);
  TScript53Script_JsTimer = record
    Id: Integer;
    Kind: TScript53Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript53Script_JsTimerArray = array of TScript53Script_JsTimer;
  TScript53Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript53Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript53Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript53Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript53Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript53Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript53Script_MFFloatArray = array of Single;
  TScript53Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FtargetMaterial: TX3DNode;
    FmatNode: TScript53Script_MFFloatArray;
    FMasterGain: Single;
    FTimers: TScript53Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript53Script_JsBeepEvent;
    FOnSpeak: TScript53Script_JsSpeechEvent;
    FOnStopSpeech: TScript53Script_JsStopSpeechEvent;
    FOnSaveText: TScript53Script_JsSaveTextEvent;
    FOnApplyImport: TScript53Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript53Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function GetNodeMFFloat(const Node: TX3DNode; const FieldName: String): TScript53Script_MFFloatArray;
  public
    constructor Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript53Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript53Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript53Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript53Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript53Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript53Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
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
  Group5: TGroupNode;
  WorldInfo6: TWorldInfoNode;
  NavigationInfo7: TNavigationInfoNode;
  Background8: TBackgroundNode;
  Viewpoint9: TViewpointNode;
  DirectionalLight10: TDirectionalLightNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  PhysicalMaterial14: TPhysicalMaterialNode;
  Sphere15: TSphereNode;
  Transform16: TTransformNode;
  Shape17: TShapeNode;
  Appearance18: TAppearanceNode;
  PhysicalMaterial19: TPhysicalMaterialNode;
  Sphere20: TSphereNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  PhysicalMaterial24: TPhysicalMaterialNode;
  Sphere25: TSphereNode;
  Transform26: TTransformNode;
  Shape27: TShapeNode;
  Appearance28: TAppearanceNode;
  PhysicalMaterial29: TPhysicalMaterialNode;
  Sphere30: TSphereNode;
  Transform31: TTransformNode;
  Shape32: TShapeNode;
  Appearance33: TAppearanceNode;
  PhysicalMaterial34: TPhysicalMaterialNode;
  Sphere35: TSphereNode;
  TimeSensor36: TTimeSensorNode;
  PositionInterpolator37: TPositionInterpolatorNode;
  ColorInterpolator38: TColorInterpolatorNode;
  ScalarInterpolator39: TScalarInterpolatorNode;
  Script40: TScriptNode;
  FieldVal41: TX3DEvent;
  FieldVal42: TX3DEvent;
  FieldVal43: TSFNode;
  CompiledScript40List: array of TScript40Script;
  Transform45: TTransformNode;
  Shape46: TShapeNode;
  Appearance47: TAppearanceNode;
  PhysicalMaterial48: TPhysicalMaterialNode;
  Sphere49: TSphereNode;
  TimeSensor50: TTimeSensorNode;
  PositionInterpolator51: TPositionInterpolatorNode;
  ScalarInterpolator52: TScalarInterpolatorNode;
  Script53: TScriptNode;
  FieldVal54: TX3DEvent;
  FieldVal55: TSFNode;
  CompiledScript53List: array of TScript53Script;
  Transform57: TTransformNode;
  Shape58: TShapeNode;
  Appearance59: TAppearanceNode;
  PhysicalMaterial60: TPhysicalMaterialNode;
  IORMaterialExtension61: TIORMaterialExtensionNode;
  Sphere62: TSphereNode;
  TimeSensor63: TTimeSensorNode;
  PositionInterpolator64: TPositionInterpolatorNode;
  ScalarInterpolator65: TScalarInterpolatorNode;
  Transform66: TTransformNode;
  Shape67: TShapeNode;
  Appearance68: TAppearanceNode;
  PhysicalMaterial69: TPhysicalMaterialNode;
  IridescenceMaterialExtension70: TIridescenceMaterialExtensionNode;
  Sphere71: TSphereNode;
  TimeSensor72: TTimeSensorNode;
  PositionInterpolator73: TPositionInterpolatorNode;
  ScalarInterpolator74: TScalarInterpolatorNode;

constructor TScript40Script.Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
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

class function TScript40Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript40Script;
begin
  Result := TScript40Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('targetMaterial') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript40Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript40Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript40Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript40Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript40Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript40Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript40Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript40Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript40Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript40Script.JsSpeechCancel;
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

function TScript40Script.JsSetTimeout(const AKind: TScript40Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript40Script.JsClearTimeout(const AId: Integer);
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

function TScript40Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript40Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript40Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript40Script.Consume(const E: String);
begin
end;

procedure TScript40Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript40Script_JsTimer;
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
      TScript40Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript40Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript40Script.GetNodeMFFloat(const Node: TX3DNode; const FieldName: String): TScript40Script_MFFloatArray;
var
  FOE: TX3DFieldOrEvent;
  _i: Integer;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TMFFloat then
  begin
    SetLength(Result, TMFFloat(FOE).Items.Count);
    for _i := 0 to TMFFloat(FOE).Items.Count - 1 do
      Result[_i] := TMFFloat(FOE).Items[_i];
  end;
end;

procedure TScript40Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_color', {$ifdef FPC}@{$endif}Set_color);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_roughness', {$ifdef FPC}@{$endif}Set_roughness);
end;

procedure TScript40Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FmatNode := GetNodeMFFloat(FtargetMaterial, 'value');
end;

procedure TScript40Script.Set_color(Value: TX3DField; const Time: TX3DTime);
begin
  if (Length(FmatNode) > 0) then
  begin
    FmatNode.baseColor := (TSFColor(Value)).Value;
  end;
end;

procedure TScript40Script.Set_roughness(Value: TX3DField; const Time: TX3DTime);
begin
  if (Length(FmatNode) > 0) then
  begin
    FmatNode.roughness := (TSFFloat(Value)).Value;
  end;
end;

constructor TScript53Script.Create(const AHandlerPrefix: String; const AField_targetMaterial: TSFNode = nil);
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

class function TScript53Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript53Script;
begin
  Result := TScript53Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('targetMaterial') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript53Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript53Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript53Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript53Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript53Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript53Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript53Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript53Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript53Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript53Script.JsSpeechCancel;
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

function TScript53Script.JsSetTimeout(const AKind: TScript53Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript53Script.JsClearTimeout(const AId: Integer);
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

function TScript53Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript53Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript53Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript53Script.Consume(const E: String);
begin
end;

procedure TScript53Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript53Script_JsTimer;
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
      TScript53Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript53Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript53Script.GetNodeMFFloat(const Node: TX3DNode; const FieldName: String): TScript53Script_MFFloatArray;
var
  FOE: TX3DFieldOrEvent;
  _i: Integer;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TMFFloat then
  begin
    SetLength(Result, TMFFloat(FOE).Items.Count);
    for _i := 0 to TMFFloat(FOE).Items.Count - 1 do
      Result[_i] := TMFFloat(FOE).Items[_i];
  end;
end;

procedure TScript53Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_roughness', {$ifdef FPC}@{$endif}Set_roughness);
end;

procedure TScript53Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FmatNode := GetNodeMFFloat(FtargetMaterial, 'value');
end;

procedure TScript53Script.Set_roughness(Value: TX3DField; const Time: TX3DTime);
begin
  if (Length(FmatNode) > 0) then
  begin
    FmatNode.roughness := (TSFFloat(Value)).Value;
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
  if Pos('=Script40_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript40List);
    Prefix := 'Script40_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_color=' + Prefix + 'set_color' + LineEnding +
      'set_roughness=' + Prefix + 'set_roughness']);
    SetLength(CompiledScript40List, Idx + 1);
    CompiledScript40List[Idx] := TScript40Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script53_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript53List);
    Prefix := 'Script53_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_roughness=' + Prefix + 'set_roughness']);
    SetLength(CompiledScript53List, Idx + 1);
    CompiledScript53List[Idx] := TScript53Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbobblespheresPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['X_ITE'] := 1;
X3D0.Meta['title'] := 'Bobble Spheres Full Animation (Final Working)';
X3D0.Meta['description'] := 'Full scene with corrected Script nodes that use the initialize() function to safely reference nodes and prevent race conditions.';
Group5 := TGroupNode.Create;
WorldInfo6 := TWorldInfoNode.Create;
WorldInfo6.Title := 'Bobble Spheres (PBR Full Animation)';
Group5.FdChildren.Add(WorldInfo6);
NavigationInfo7 := TNavigationInfoNode.Create;
Group5.FdChildren.Add(NavigationInfo7);
Background8 := TBackgroundNode.Create;
Background8.SetSkyAngle([1.57]);
Background8.SetSkyColor([Vector3(0.15, 0.25, 0.8), Vector3(0.9, 0.9, 0.9)]);
Group5.FdChildren.Add(Background8);
Viewpoint9 := TViewpointNode.Create;
Viewpoint9.Description := 'Initial Camera';
Viewpoint9.Position := Vector3(-70, 15, -25);
Viewpoint9.Orientation := Vector4(0.147, 0.989, 0.005, -1.82);
Viewpoint9.FieldOfView := 0.349;
Group5.FdChildren.Add(Viewpoint9);
DirectionalLight10 := TDirectionalLightNode.Create;
DirectionalLight10.Intensity := 2;
DirectionalLight10.Direction := Vector3(-0.5, -1, -0.5);
Group5.FdChildren.Add(DirectionalLight10);
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(0, -1000, -1);
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
PhysicalMaterial14 := TPhysicalMaterialNode.Create;
PhysicalMaterial14.BaseColor := Vector3(0.5, 0.5, 0.5);
Appearance13.Material := PhysicalMaterial14;
Shape12.Appearance := Appearance13;
Sphere15 := TSphereNode.Create;
Sphere15.Radius := 1000;
Shape12.Geometry := Sphere15;
Transform11.FdChildren.Add(Shape12);
Group5.FdChildren.Add(Transform11);
end;

procedure InitbobblespheresPart1;
begin
Transform16 := TTransformNode.Create;
Transform16.Translation := Vector3(0, 1, 0);
Shape17 := TShapeNode.Create;
Appearance18 := TAppearanceNode.Create;
PhysicalMaterial19 := TPhysicalMaterialNode.Create;
PhysicalMaterial19.BaseColor := Vector3(0.9, 0.9, 0.9);
PhysicalMaterial19.Roughness := 0;
Appearance18.Material := PhysicalMaterial19;
Shape17.Appearance := Appearance18;
Sphere20 := TSphereNode.Create;
Shape17.Geometry := Sphere20;
Transform16.FdChildren.Add(Shape17);
Group5.FdChildren.Add(Transform16);
Transform21 := TTransformNode.Create;
Transform21.Translation := Vector3(-4, 1, 0);
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
PhysicalMaterial24 := TPhysicalMaterialNode.Create;
PhysicalMaterial24.BaseColor := Vector3(1, 0.95, 0.9);
PhysicalMaterial24.Roughness := 0.05;
Appearance23.Material := PhysicalMaterial24;
Shape22.Appearance := Appearance23;
Sphere25 := TSphereNode.Create;
Shape22.Geometry := Sphere25;
Transform21.FdChildren.Add(Shape22);
Group5.FdChildren.Add(Transform21);
Transform26 := TTransformNode.Create;
Transform26.Translation := Vector3(4, 1, 0);
Shape27 := TShapeNode.Create;
Appearance28 := TAppearanceNode.Create;
PhysicalMaterial29 := TPhysicalMaterialNode.Create;
PhysicalMaterial29.BaseColor := Vector3(0.7, 0.6, 0.5);
PhysicalMaterial29.Roughness := 0.1;
Appearance28.Material := PhysicalMaterial29;
Shape27.Appearance := Appearance28;
Sphere30 := TSphereNode.Create;
Shape27.Geometry := Sphere30;
Transform26.FdChildren.Add(Shape27);
Group5.FdChildren.Add(Transform26);
Transform31 := TTransformNode.Create;
end;

procedure InitbobblespheresPart2;
begin
Transform31.X3DName := 'T_0';
Transform31.Translation := Vector3(-10.871, 0.2465259, -10.453);
Shape32 := TShapeNode.Create;
Appearance33 := TAppearanceNode.Create;
PhysicalMaterial34 := TPhysicalMaterialNode.Create;
PhysicalMaterial34.X3DName := 'M_0';
PhysicalMaterial34.BaseColor := Vector3(0.627, 0.003, 0.165);
Appearance33.Material := PhysicalMaterial34;
Shape32.Appearance := Appearance33;
Sphere35 := TSphereNode.Create;
Sphere35.Radius := 0.2;
Shape32.Geometry := Sphere35;
Transform31.FdChildren.Add(Shape32);
Group5.FdChildren.Add(Transform31);
TimeSensor36 := TTimeSensorNode.Create;
TimeSensor36.X3DName := 'C_0';
TimeSensor36.CycleInterval := 5.21;
TimeSensor36.Loop := True;
Group5.FdChildren.Add(TimeSensor36);
PositionInterpolator37 := TPositionInterpolatorNode.Create;
PositionInterpolator37.X3DName := 'PI_0';
PositionInterpolator37.SetKey([0, 0.5, 1]);
PositionInterpolator37.SetKeyValue([Vector3(-10.871, 0.2, -10.453), Vector3(-10.871, 0.6, -10.453), Vector3(-10.871, 0.2, -10.453)]);
Group5.FdChildren.Add(PositionInterpolator37);
ColorInterpolator38 := TColorInterpolatorNode.Create;
ColorInterpolator38.X3DName := 'CI_0';
ColorInterpolator38.SetKey([0, 0.5, 1]);
ColorInterpolator38.SetKeyValue([Vector3(0.627, 0.003, 0.165), Vector3(0.011, 0.583, 0.443), Vector3(0.627, 0.003, 0.165)]);
Group5.FdChildren.Add(ColorInterpolator38);
ScalarInterpolator39 := TScalarInterpolatorNode.Create;
ScalarInterpolator39.X3DName := 'SI_0';
ScalarInterpolator39.SetKey([0, 0.5, 1]);
ScalarInterpolator39.SetKeyValue([1, 0.4, 1]);
Group5.FdChildren.Add(ScalarInterpolator39);
Script40 := TScriptNode.Create;
Script40.X3DName := 'Animator_0';
FieldVal41 := TSFColor.CreateEvent(Script40, 'set_color', True);
Script40.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.CreateEvent(Script40, 'set_roughness', True);
Script40.AddCustomFieldOrEvent(FieldVal42);
end;

procedure InitbobblespheresPart3;
begin
FieldVal43 := TSFNode.CreateUndefined(Script40, False, 'targetMaterial');
Script40.AddCustomFieldOrEvent(FieldVal43);
FieldVal43.Value := PhysicalMaterial34;
Script40.SetUrl(['compiled:' + LineEnding +
  'initialize=Script40_initialize' + LineEnding +
  'set_color=Script40_set_color' + LineEnding +
  'set_roughness=Script40_set_roughness']);
Group5.FdChildren.Add(Script40);
Transform45 := TTransformNode.Create;
Transform45.X3DName := 'T_1';
Transform45.Translation := Vector3(-10.411, 0.3343615, -9.16);
Shape46 := TShapeNode.Create;
Appearance47 := TAppearanceNode.Create;
PhysicalMaterial48 := TPhysicalMaterialNode.Create;
PhysicalMaterial48.X3DName := 'M_1';
PhysicalMaterial48.BaseColor := Vector3(0.707, 0.888, 0.536);
PhysicalMaterial48.Roughness := 0.2;
Appearance47.Material := PhysicalMaterial48;
Shape46.Appearance := Appearance47;
Sphere49 := TSphereNode.Create;
Sphere49.Radius := 0.2;
Shape46.Geometry := Sphere49;
Transform45.FdChildren.Add(Shape46);
Group5.FdChildren.Add(Transform45);
TimeSensor50 := TTimeSensorNode.Create;
TimeSensor50.X3DName := 'C_1';
TimeSensor50.CycleInterval := 4.15;
TimeSensor50.Loop := True;
Group5.FdChildren.Add(TimeSensor50);
PositionInterpolator51 := TPositionInterpolatorNode.Create;
PositionInterpolator51.X3DName := 'PI_1';
PositionInterpolator51.SetKey([0, 0.5, 1]);
PositionInterpolator51.SetKeyValue([Vector3(-10.411, 0.2, -9.16), Vector3(-10.411, 0.6, -9.16), Vector3(-10.411, 0.2, -9.16)]);
Group5.FdChildren.Add(PositionInterpolator51);
ScalarInterpolator52 := TScalarInterpolatorNode.Create;
ScalarInterpolator52.X3DName := 'SI_1';
ScalarInterpolator52.SetKey([0, 0.5, 1]);
ScalarInterpolator52.SetKeyValue([0.5, 0, 0.5]);
Group5.FdChildren.Add(ScalarInterpolator52);
Script53 := TScriptNode.Create;
Script53.X3DName := 'Animator_1';
FieldVal54 := TSFFloat.CreateEvent(Script53, 'set_roughness', True);
Script53.AddCustomFieldOrEvent(FieldVal54);
end;

procedure InitbobblespheresPart4;
begin
FieldVal55 := TSFNode.CreateUndefined(Script53, False, 'targetMaterial');
Script53.AddCustomFieldOrEvent(FieldVal55);
FieldVal55.Value := PhysicalMaterial48;
Script53.SetUrl(['compiled:' + LineEnding +
  'initialize=Script53_initialize' + LineEnding +
  'set_roughness=Script53_set_roughness']);
Group5.FdChildren.Add(Script53);
Transform57 := TTransformNode.Create;
Transform57.X3DName := 'T_2';
Transform57.Translation := Vector3(-10.155, 0.2035052, -8.324);
Shape58 := TShapeNode.Create;
Appearance59 := TAppearanceNode.Create;
PhysicalMaterial60 := TPhysicalMaterialNode.Create;
PhysicalMaterial60.Roughness := 0.05;
IORMaterialExtension61 := TIORMaterialExtensionNode.Create;
IORMaterialExtension61.X3DName := 'IOR_2';
IORMaterialExtension61.IndexOfRefraction := '1.402629';
PhysicalMaterial60.AddIORMaterialExtension([IORMaterialExtension61]);
Appearance59.Material := PhysicalMaterial60;
Shape58.Appearance := Appearance59;
Sphere62 := TSphereNode.Create;
Sphere62.Radius := 0.2;
Shape58.Geometry := Sphere62;
Transform57.FdChildren.Add(Shape58);
Group5.FdChildren.Add(Transform57);
TimeSensor63 := TTimeSensorNode.Create;
TimeSensor63.X3DName := 'C_2';
TimeSensor63.CycleInterval := 3.88;
TimeSensor63.Loop := True;
Group5.FdChildren.Add(TimeSensor63);
PositionInterpolator64 := TPositionInterpolatorNode.Create;
PositionInterpolator64.X3DName := 'PI_2';
PositionInterpolator64.SetKey([0, 0.5, 1]);
PositionInterpolator64.SetKeyValue([Vector3(-10.155, 0.2, -8.324), Vector3(-10.155, 0.6, -8.324), Vector3(-10.155, 0.2, -8.324)]);
Group5.FdChildren.Add(PositionInterpolator64);
ScalarInterpolator65 := TScalarInterpolatorNode.Create;
ScalarInterpolator65.X3DName := 'SI_2';
ScalarInterpolator65.SetKey([0, 0.5, 1]);
ScalarInterpolator65.SetKeyValue([1.4, 1.7, 1.4]);
Group5.FdChildren.Add(ScalarInterpolator65);
Transform66 := TTransformNode.Create;
Transform66.X3DName := 'T_3';
end;

procedure InitbobblespheresPart5;
begin
Transform66.Translation := Vector3(-10.518, 0.5862667, -7.283);
Shape67 := TShapeNode.Create;
Appearance68 := TAppearanceNode.Create;
PhysicalMaterial69 := TPhysicalMaterialNode.Create;
PhysicalMaterial69.Roughness := 0.05;
IridescenceMaterialExtension70 := TIridescenceMaterialExtensionNode.Create;
IridescenceMaterialExtension70.X3DName := 'IRI_3';
IridescenceMaterialExtension70.Iridescence := '1';
IridescenceMaterialExtension70.IridescenceThicknessMaximum := '679.4';
PhysicalMaterial69.AddIridescenceMaterialExtension([IridescenceMaterialExtension70]);
Appearance68.Material := PhysicalMaterial69;
Shape67.Appearance := Appearance68;
Sphere71 := TSphereNode.Create;
Sphere71.Radius := 0.2;
Shape67.Geometry := Sphere71;
Transform66.FdChildren.Add(Shape67);
Group5.FdChildren.Add(Transform66);
TimeSensor72 := TTimeSensorNode.Create;
TimeSensor72.X3DName := 'C_3';
TimeSensor72.CycleInterval := 6;
TimeSensor72.Loop := True;
Group5.FdChildren.Add(TimeSensor72);
PositionInterpolator73 := TPositionInterpolatorNode.Create;
PositionInterpolator73.X3DName := 'PI_3';
PositionInterpolator73.SetKey([0, 0.5, 1]);
PositionInterpolator73.SetKeyValue([Vector3(-10.518, 0.2, -7.283), Vector3(-10.518, 0.6, -7.283), Vector3(-10.518, 0.2, -7.283)]);
Group5.FdChildren.Add(PositionInterpolator73);
ScalarInterpolator74 := TScalarInterpolatorNode.Create;
ScalarInterpolator74.X3DName := 'SI_3';
ScalarInterpolator74.SetKey([0, 0.5, 1]);
ScalarInterpolator74.SetKeyValue([100, 700, 100]);
Group5.FdChildren.Add(ScalarInterpolator74);
{ ROUTE C_0.fraction_changed TO PI_0.set_fraction }
Group5.AddRoute(TimeSensor36.AnyEvent('fraction_changed', True), PositionInterpolator37.EventSet_fraction);
{ ROUTE PI_0.value_changed TO T_0.set_translation }
Group5.AddRoute(PositionInterpolator37.AnyEvent('value_changed', True), Transform31.FdTranslation.EventIn);
{ ROUTE C_0.fraction_changed TO CI_0.set_fraction }
Group5.AddRoute(TimeSensor36.AnyEvent('fraction_changed', True), ColorInterpolator38.EventSet_fraction);
{ ROUTE CI_0.value_changed TO Animator_0.set_color }
Group5.AddRoute(ColorInterpolator38.AnyEvent('value_changed', True), FieldVal41);
end;

procedure InitbobblespheresPart6;
begin
{ ROUTE C_0.fraction_changed TO SI_0.set_fraction }
Group5.AddRoute(TimeSensor36.AnyEvent('fraction_changed', True), ScalarInterpolator39.EventSet_fraction);
{ ROUTE SI_0.value_changed TO Animator_0.set_roughness }
Group5.AddRoute(ScalarInterpolator39.AnyEvent('value_changed', True), FieldVal42);
{ ROUTE C_1.fraction_changed TO PI_1.set_fraction }
Group5.AddRoute(TimeSensor50.AnyEvent('fraction_changed', True), PositionInterpolator51.EventSet_fraction);
{ ROUTE PI_1.value_changed TO T_1.set_translation }
Group5.AddRoute(PositionInterpolator51.AnyEvent('value_changed', True), Transform45.FdTranslation.EventIn);
{ ROUTE C_1.fraction_changed TO SI_1.set_fraction }
Group5.AddRoute(TimeSensor50.AnyEvent('fraction_changed', True), ScalarInterpolator52.EventSet_fraction);
{ ROUTE SI_1.value_changed TO Animator_1.set_roughness }
Group5.AddRoute(ScalarInterpolator52.AnyEvent('value_changed', True), FieldVal54);
{ ROUTE C_2.fraction_changed TO PI_2.set_fraction }
Group5.AddRoute(TimeSensor63.AnyEvent('fraction_changed', True), PositionInterpolator64.EventSet_fraction);
{ ROUTE PI_2.value_changed TO T_2.set_translation }
Group5.AddRoute(PositionInterpolator64.AnyEvent('value_changed', True), Transform57.FdTranslation.EventIn);
{ ROUTE C_2.fraction_changed TO SI_2.set_fraction }
Group5.AddRoute(TimeSensor63.AnyEvent('fraction_changed', True), ScalarInterpolator65.EventSet_fraction);
{ ROUTE SI_2.value_changed TO IOR_2.set_indexOfRefraction }
Group5.AddRoute(ScalarInterpolator65.AnyEvent('value_changed', True), IORMaterialExtension61.FdIndexOfRefraction.EventIn);
{ ROUTE C_3.fraction_changed TO PI_3.set_fraction }
Group5.AddRoute(TimeSensor72.AnyEvent('fraction_changed', True), PositionInterpolator73.EventSet_fraction);
{ ROUTE PI_3.value_changed TO T_3.set_translation }
Group5.AddRoute(PositionInterpolator73.AnyEvent('value_changed', True), Transform66.FdTranslation.EventIn);
{ ROUTE C_3.fraction_changed TO SI_3.set_fraction }
Group5.AddRoute(TimeSensor72.AnyEvent('fraction_changed', True), ScalarInterpolator74.EventSet_fraction);
{ ROUTE SI_3.value_changed TO IRI_3.set_iridescenceThicknessMaximum }
Group5.AddRoute(ScalarInterpolator74.AnyEvent('value_changed', True), IridescenceMaterialExtension70.FdIridescenceThicknessMaximum.EventIn);
X3D0.AddChildren([Group5]);
end;

function Createbobblespheres: TX3DRootNode;
var
  Binder: TbobblespheresScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript40List) do
    FreeAndNil(CompiledScript40List[_i]);
  SetLength(CompiledScript40List, 0);
  for _i := 0 to High(CompiledScript53List) do
    FreeAndNil(CompiledScript53List[_i]);
  SetLength(CompiledScript53List, 0);
  InitbobblespheresPart0;
  InitbobblespheresPart1;
  InitbobblespheresPart2;
  InitbobblespheresPart3;
  InitbobblespheresPart4;
  InitbobblespheresPart5;
  InitbobblespheresPart6;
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
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript40List) do
  begin
    CompiledScript40List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript40List[_i].Initialized) then
      CompiledScript40List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript53List) do
  begin
    CompiledScript53List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript53List[_i].Initialized) then
      CompiledScript53List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachbobblespheresScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript40List) do
  begin
    CompiledScript40List[_i].Detach;
    FreeAndNil(CompiledScript40List[_i]);
  end;
  SetLength(CompiledScript40List, 0);
  for _i := 0 to High(CompiledScript53List) do
  begin
    CompiledScript53List[_i].Detach;
    FreeAndNil(CompiledScript53List[_i]);
  end;
  SetLength(CompiledScript53List, 0);
end;

procedure UpdatebobblespheresScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript40List) do
    CompiledScript40List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript53List) do
    CompiledScript53List[_i].Update(SecondsPassed);
end;

function HandleKeybobblespheresScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript40List) > 0 do
  begin
    FreeAndNil(CompiledScript40List[High(CompiledScript40List)]);
    SetLength(CompiledScript40List, Length(CompiledScript40List) - 1);
  end;
  while Length(CompiledScript53List) > 0 do
  begin
    FreeAndNil(CompiledScript53List[High(CompiledScript53List)]);
    SetLength(CompiledScript53List, Length(CompiledScript53List) - 1);
  end;
end.
