unit pp3;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createpp3: TX3DRootNode;
procedure Registerpp3Scripts(const Scene: TCastleSceneCore);
procedure Detachpp3Scripts;
procedure Updatepp3Scripts(const SecondsPassed: Single);
function HandleKeypp3Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript59Script_JsTimerKind = (TScript59Script_tkSayLater, TScript59Script_tkDelayedBeep, TScript59Script_tkGeneric);
  TScript59Script_JsTimer = record
    Id: Integer;
    Kind: TScript59Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript59Script_JsTimerArray = array of TScript59Script_JsTimer;
  TScript59Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript59Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript59Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript59Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript59Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript59Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript59Script_MFStringArray = array of String;
  TScript59Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Frightlines: TScript59Script_MFStringArray;
    FEvent_rightlines: TX3DEvent;
    FBack_rightlines: TMFString;
    FDirty_rightlines: Boolean;
    FMasterGain: Single;
    FTimers: TScript59Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript59Script_JsBeepEvent;
    FOnSpeak: TScript59Script_JsSpeechEvent;
    FOnStopSpeech: TScript59Script_JsStopSpeechEvent;
    FOnSaveText: TScript59Script_JsSaveTextEvent;
    FOnApplyImport: TScript59Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript59Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_rightlines: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript59Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript59Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript59Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript59Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript59Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript59Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_rightstring(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript62Script_JsTimerKind = (TScript62Script_tkSayLater, TScript62Script_tkDelayedBeep, TScript62Script_tkGeneric);
  TScript62Script_JsTimer = record
    Id: Integer;
    Kind: TScript62Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript62Script_JsTimerArray = array of TScript62Script_JsTimer;
  TScript62Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript62Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript62Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript62Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript62Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript62Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript62Script_MFStringArray = array of String;
  TScript62Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fuplines: TScript62Script_MFStringArray;
    FEvent_uplines: TX3DEvent;
    FBack_uplines: TMFString;
    FDirty_uplines: Boolean;
    FMasterGain: Single;
    FTimers: TScript62Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript62Script_JsBeepEvent;
    FOnSpeak: TScript62Script_JsSpeechEvent;
    FOnStopSpeech: TScript62Script_JsStopSpeechEvent;
    FOnSaveText: TScript62Script_JsSaveTextEvent;
    FOnApplyImport: TScript62Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript62Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_uplines: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript62Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript62Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript62Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript62Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript62Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript62Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_upstring(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript65Script_JsTimerKind = (TScript65Script_tkSayLater, TScript65Script_tkDelayedBeep, TScript65Script_tkGeneric);
  TScript65Script_JsTimer = record
    Id: Integer;
    Kind: TScript65Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript65Script_JsTimerArray = array of TScript65Script_JsTimer;
  TScript65Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript65Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript65Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript65Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript65Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript65Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript65Script_MFStringArray = array of String;
  TScript65Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcenterlines: TScript65Script_MFStringArray;
    FEvent_centerlines: TX3DEvent;
    FBack_centerlines: TMFString;
    FDirty_centerlines: Boolean;
    FMasterGain: Single;
    FTimers: TScript65Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript65Script_JsBeepEvent;
    FOnSpeak: TScript65Script_JsSpeechEvent;
    FOnStopSpeech: TScript65Script_JsStopSpeechEvent;
    FOnSaveText: TScript65Script_JsSaveTextEvent;
    FOnApplyImport: TScript65Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript65Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_centerlines: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript65Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript65Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript65Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript65Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript65Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript65Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_centerstring(Value: TX3DField; const Time: TX3DTime);
  end;

  Tpp3ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  ProtoDeclare9: TX3DPrototype;
  Group12: TGroupNode;
  Transform13: TTransformNode;
  Shape14: TShapeNode;
  Appearance15: TAppearanceNode;
  Material16: TMaterialNode;
  Extrusion17: TExtrusionNode;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  Extrusion22: TExtrusionNode;
  Transform23: TTransformNode;
  Shape24: TShapeNode;
  Appearance25: TAppearanceNode;
  Material26: TMaterialNode;
  Text27: TTextNode;
  StringSensor28: TStringSensorNode;
  TouchSensor29: TTouchSensorNode;
  Transform30: TTransformNode;
  Shape31: TShapeNode;
  Appearance32: TAppearanceNode;
  Material33: TMaterialNode;
  Extrusion34: TExtrusionNode;
  Transform35: TTransformNode;
  Shape36: TShapeNode;
  Appearance37: TAppearanceNode;
  Text39: TTextNode;
  StringSensor40: TStringSensorNode;
  TouchSensor41: TTouchSensorNode;
  Transform42: TTransformNode;
  Shape43: TShapeNode;
  Appearance44: TAppearanceNode;
  Material45: TMaterialNode;
  Extrusion46: TExtrusionNode;
  Transform47: TTransformNode;
  Shape48: TShapeNode;
  Appearance49: TAppearanceNode;
  Material50: TMaterialNode;
  Sphere51: TSphereNode;
  Transform52: TTransformNode;
  Shape53: TShapeNode;
  Appearance54: TAppearanceNode;
  Text56: TTextNode;
  StringSensor57: TStringSensorNode;
  TouchSensor58: TTouchSensorNode;
  Script59: TScriptNode;
  FieldVal60: TX3DEvent;
  FieldVal61: TX3DEvent;
  CompiledScript59List: array of TScript59Script;
  Script62: TScriptNode;
  FieldVal63: TX3DEvent;
  FieldVal64: TX3DEvent;
  CompiledScript62List: array of TScript62Script;
  Script65: TScriptNode;
  FieldVal66: TX3DEvent;
  FieldVal67: TX3DEvent;
  CompiledScript65List: array of TScript65Script;
  NavigationInfo77: TNavigationInfoNode;
  Viewpoint78: TViewpointNode;
  Transform79: TTransformNode;
  ProtoInstance80: TX3DPrototypeNode;
  ProtoInstance80Inst: TX3DNode;
  Transform81: TTransformNode;
  ProtoInstance82: TX3DPrototypeNode;
  ProtoInstance82Inst: TX3DNode;
  Transform83: TTransformNode;
  ProtoInstance84: TX3DPrototypeNode;
  ProtoInstance84Inst: TX3DNode;

constructor TScript59Script.Create(const AHandlerPrefix: String; const AEvent_rightlines: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Frightlines := nil;
  FEvent_rightlines := nil;
  FBack_rightlines := TMFString.CreateUndefined(nil, False, 'rightlines');
  FDirty_rightlines := False;
  FEvent_rightlines := AEvent_rightlines;
end;

class function TScript59Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript59Script;
begin
  Result := TScript59Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('rightlines'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript59Script.Destroy;
begin
  FreeAndNil(FBack_rightlines);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript59Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript59Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_rightlines then
  begin
    FDirty_rightlines := False;
    if FEvent_rightlines <> nil then
    begin
      FBack_rightlines.Items.Clear;
      for _i := 0 to High(Frightlines) do FBack_rightlines.Items.Add(Frightlines[_i]);
      FEvent_rightlines.Send(FBack_rightlines, Time);
    end;
  end;
end;

function TScript59Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript59Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript59Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript59Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript59Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript59Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript59Script.JsSpeechCancel;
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

function TScript59Script.JsSetTimeout(const AKind: TScript59Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript59Script.JsClearTimeout(const AId: Integer);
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

function TScript59Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript59Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript59Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript59Script.Consume(const E: String);
begin
end;

procedure TScript59Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript59Script_JsTimer;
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
      TScript59Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript59Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript59Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_rightstring', {$ifdef FPC}@{$endif}Set_rightstring);
end;

procedure TScript59Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript59Script_MFStringArray;
begin
  FScriptInitialized := True;
  SetLength(_mf0, 1);
  _mf0[0] := '';
  Frightlines := _mf0;
  FDirty_rightlines := True;
  FlushOutputs(Time);
end;

procedure TScript59Script.Set_rightstring(Value: TX3DField; const Time: TX3DTime);
var
  _mf1: TScript59Script_MFStringArray;
begin
  SetLength(_mf1, 1);
  _mf1[0] := (TSFString(Value)).Value;
  Frightlines := _mf1;
  FDirty_rightlines := True;
  FlushOutputs(Time);
end;

constructor TScript62Script.Create(const AHandlerPrefix: String; const AEvent_uplines: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fuplines := nil;
  FEvent_uplines := nil;
  FBack_uplines := TMFString.CreateUndefined(nil, False, 'uplines');
  FDirty_uplines := False;
  FEvent_uplines := AEvent_uplines;
end;

class function TScript62Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript62Script;
begin
  Result := TScript62Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('uplines'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript62Script.Destroy;
begin
  FreeAndNil(FBack_uplines);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript62Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript62Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_uplines then
  begin
    FDirty_uplines := False;
    if FEvent_uplines <> nil then
    begin
      FBack_uplines.Items.Clear;
      for _i := 0 to High(Fuplines) do FBack_uplines.Items.Add(Fuplines[_i]);
      FEvent_uplines.Send(FBack_uplines, Time);
    end;
  end;
end;

function TScript62Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript62Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript62Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript62Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript62Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript62Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript62Script.JsSpeechCancel;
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

function TScript62Script.JsSetTimeout(const AKind: TScript62Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript62Script.JsClearTimeout(const AId: Integer);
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

function TScript62Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript62Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript62Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript62Script.Consume(const E: String);
begin
end;

procedure TScript62Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript62Script_JsTimer;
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
      TScript62Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript62Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript62Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_upstring', {$ifdef FPC}@{$endif}Set_upstring);
end;

procedure TScript62Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript62Script_MFStringArray;
begin
  FScriptInitialized := True;
  SetLength(_mf0, 1);
  _mf0[0] := '';
  Fuplines := _mf0;
  FDirty_uplines := True;
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_upstring(Value: TX3DField; const Time: TX3DTime);
var
  _mf1: TScript62Script_MFStringArray;
begin
  SetLength(_mf1, 1);
  _mf1[0] := (TSFString(Value)).Value;
  Fuplines := _mf1;
  FDirty_uplines := True;
  FlushOutputs(Time);
end;

constructor TScript65Script.Create(const AHandlerPrefix: String; const AEvent_centerlines: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fcenterlines := nil;
  FEvent_centerlines := nil;
  FBack_centerlines := TMFString.CreateUndefined(nil, False, 'centerlines');
  FDirty_centerlines := False;
  FEvent_centerlines := AEvent_centerlines;
end;

class function TScript65Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript65Script;
begin
  Result := TScript65Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('centerlines'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript65Script.Destroy;
begin
  FreeAndNil(FBack_centerlines);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript65Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript65Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_centerlines then
  begin
    FDirty_centerlines := False;
    if FEvent_centerlines <> nil then
    begin
      FBack_centerlines.Items.Clear;
      for _i := 0 to High(Fcenterlines) do FBack_centerlines.Items.Add(Fcenterlines[_i]);
      FEvent_centerlines.Send(FBack_centerlines, Time);
    end;
  end;
end;

function TScript65Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript65Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript65Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript65Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript65Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript65Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript65Script.JsSpeechCancel;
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

function TScript65Script.JsSetTimeout(const AKind: TScript65Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript65Script.JsClearTimeout(const AId: Integer);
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

function TScript65Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript65Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript65Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript65Script.Consume(const E: String);
begin
end;

procedure TScript65Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript65Script_JsTimer;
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
      TScript65Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript65Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript65Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_centerstring', {$ifdef FPC}@{$endif}Set_centerstring);
end;

procedure TScript65Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript65Script_MFStringArray;
begin
  FScriptInitialized := True;
  SetLength(_mf0, 1);
  _mf0[0] := '';
  Fcenterlines := _mf0;
  FDirty_centerlines := True;
  FlushOutputs(Time);
end;

procedure TScript65Script.Set_centerstring(Value: TX3DField; const Time: TX3DTime);
var
  _mf1: TScript65Script_MFStringArray;
begin
  SetLength(_mf1, 1);
  _mf1[0] := (TSFString(Value)).Value;
  Fcenterlines := _mf1;
  FDirty_centerlines := True;
  FlushOutputs(Time);
end;

procedure Tpp3ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script59_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript59List);
    Prefix := 'Script59_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_rightstring=' + Prefix + 'set_rightstring']);
    SetLength(CompiledScript59List, Idx + 1);
    CompiledScript59List[Idx] := TScript59Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script62_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript62List);
    Prefix := 'Script62_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_upstring=' + Prefix + 'set_upstring']);
    SetLength(CompiledScript62List, Idx + 1);
    CompiledScript62List[Idx] := TScript62Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script65_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript65List);
    Prefix := 'Script65_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_centerstring=' + Prefix + 'set_centerstring']);
    SetLength(CompiledScript65List, Idx + 1);
    CompiledScript65List[Idx] := TScript65Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initpp3Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'pp3.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['translator'] := 'John Carlson';
X3D0.Meta['created'] := '5 May 2015';
X3D0.Meta['modified'] := 'Sun, 13 Dec 2026 17:48:43 GMT';
X3D0.Meta['description'] := 'A process pipeline between three spheres (try typing on spheres and blue';
Group8 := TGroupNode.Create;
ProtoDeclare9 := CreateEmptyPrototype('Process');
ProtoDeclare9.X3DName := 'Process';
Group12 := TGroupNode.Create;
Transform13 := TTransformNode.Create;
Transform13.Scale := Vector3(0.5, 0.5, 0.5);
Shape14 := TShapeNode.Create;
Appearance15 := TAppearanceNode.Create;
Material16 := TMaterialNode.Create;
Material16.DiffuseColor := Vector3(0.7, 1, 0);
Material16.Transparency := 0.5;
Appearance15.Material := Material16;
Shape14.Appearance := Appearance15;
Extrusion17 := TExtrusionNode.Create;
Extrusion17.CreaseAngle := 0.785;
Extrusion17.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion17.SetSpine([Vector3(-2.5, 0, 0), Vector3(-2, 0, 0), Vector3(-1.5, 0, 0)]);
Shape14.Geometry := Extrusion17;
Transform13.FdChildren.Add(Shape14);
Group12.FdChildren.Add(Transform13);
Transform18 := TTransformNode.Create;
Transform18.Scale := Vector3(0.5, 0.5, 0.5);
Shape19 := TShapeNode.Create;
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0, 0.7, 1);
Material21.Transparency := 0.5;
Appearance20.Material := Material21;
Shape19.Appearance := Appearance20;
Extrusion22 := TExtrusionNode.Create;
end;

procedure Initpp3Part1;
begin
Extrusion22.CreaseAngle := 0.785;
Extrusion22.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion22.SetSpine([Vector3(1.5, 0, 0), Vector3(2, 0, 0), Vector3(2.5, 0, 0)]);
Shape19.Geometry := Extrusion22;
Transform18.FdChildren.Add(Shape19);
Transform23 := TTransformNode.Create;
Transform23.Translation := Vector3(2, 0, 0);
Shape24 := TShapeNode.Create;
Appearance25 := TAppearanceNode.Create;
Material26 := TMaterialNode.Create;
Material26.X3DName := 'MaterialLightBlue';
Material26.DiffuseColor := Vector3(1, 1, 1);
Appearance25.Material := Material26;
Shape24.Appearance := Appearance25;
Text27 := TTextNode.Create;
Text27.X3DName := 'RightString';
Text27.SetText(['r']);
Shape24.Geometry := Text27;
Transform23.FdChildren.Add(Shape24);
Transform18.FdChildren.Add(Transform23);
StringSensor28 := TStringSensorNode.Create;
StringSensor28.X3DName := 'RightSensor';
StringSensor28.Enabled := False;
Transform18.FdChildren.Add(StringSensor28);
TouchSensor29 := TTouchSensorNode.Create;
TouchSensor29.X3DName := 'RightTouch';
TouchSensor29.Description := 'touch to activate';
Transform18.FdChildren.Add(TouchSensor29);
Group12.FdChildren.Add(Transform18);
Transform30 := TTransformNode.Create;
Transform30.Scale := Vector3(0.5, 0.5, 0.5);
Shape31 := TShapeNode.Create;
Appearance32 := TAppearanceNode.Create;
Material33 := TMaterialNode.Create;
Material33.DiffuseColor := Vector3(0, 0.7, 1);
Material33.Transparency := 0.5;
Appearance32.Material := Material33;
Shape31.Appearance := Appearance32;
Extrusion34 := TExtrusionNode.Create;
Extrusion34.CreaseAngle := 0.785;
end;

procedure Initpp3Part2;
begin
Extrusion34.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion34.SetSpine([Vector3(0, 1.5, 0), Vector3(0, 2, 0), Vector3(0, 2.5, 0)]);
Shape31.Geometry := Extrusion34;
Transform30.FdChildren.Add(Shape31);
Transform35 := TTransformNode.Create;
Transform35.Translation := Vector3(-0.5, 2, 0);
Shape36 := TShapeNode.Create;
Appearance37 := TAppearanceNode.Create;
Appearance37.Material := Material26;
Shape36.Appearance := Appearance37;
Text39 := TTextNode.Create;
Text39.X3DName := 'UpString';
Text39.SetText(['u']);
Shape36.Geometry := Text39;
Transform35.FdChildren.Add(Shape36);
Transform30.FdChildren.Add(Transform35);
StringSensor40 := TStringSensorNode.Create;
StringSensor40.X3DName := 'UpSensor';
StringSensor40.Enabled := False;
Transform30.FdChildren.Add(StringSensor40);
TouchSensor41 := TTouchSensorNode.Create;
TouchSensor41.X3DName := 'UpTouch';
TouchSensor41.Description := 'touch to activate';
Transform30.FdChildren.Add(TouchSensor41);
Group12.FdChildren.Add(Transform30);
Transform42 := TTransformNode.Create;
Transform42.Scale := Vector3(0.5, 0.5, 0.5);
Shape43 := TShapeNode.Create;
Appearance44 := TAppearanceNode.Create;
Material45 := TMaterialNode.Create;
Material45.DiffuseColor := Vector3(0.7, 1, 0);
Material45.Transparency := 0.5;
Appearance44.Material := Material45;
Shape43.Appearance := Appearance44;
Extrusion46 := TExtrusionNode.Create;
Extrusion46.CreaseAngle := 0.785;
Extrusion46.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion46.SetSpine([Vector3(0, -2.5, 0), Vector3(0, -2, 0), Vector3(0, -1.5, 0)]);
Shape43.Geometry := Extrusion46;
Transform42.FdChildren.Add(Shape43);
end;

procedure Initpp3Part3;
begin
Group12.FdChildren.Add(Transform42);
Transform47 := TTransformNode.Create;
Shape48 := TShapeNode.Create;
Appearance49 := TAppearanceNode.Create;
Material50 := TMaterialNode.Create;
Material50.DiffuseColor := Vector3(1, 0, 0.7);
Appearance49.Material := Material50;
Shape48.Appearance := Appearance49;
Sphere51 := TSphereNode.Create;
Shape48.Geometry := Sphere51;
Transform47.FdChildren.Add(Shape48);
Transform52 := TTransformNode.Create;
Transform52.Translation := Vector3(-0.5, 0, 1);
Transform52.Scale := Vector3(0.5, 0.5, 0.5);
Shape53 := TShapeNode.Create;
Appearance54 := TAppearanceNode.Create;
Appearance54.Material := Material26;
Shape53.Appearance := Appearance54;
Text56 := TTextNode.Create;
Text56.X3DName := 'CenterString';
Shape53.Geometry := Text56;
Transform52.FdChildren.Add(Shape53);
Transform47.FdChildren.Add(Transform52);
StringSensor57 := TStringSensorNode.Create;
StringSensor57.X3DName := 'CenterSensor';
StringSensor57.Enabled := False;
Transform47.FdChildren.Add(StringSensor57);
TouchSensor58 := TTouchSensorNode.Create;
TouchSensor58.X3DName := 'CenterTouch';
TouchSensor58.Description := 'touch to activate';
Transform47.FdChildren.Add(TouchSensor58);
Group12.FdChildren.Add(Transform47);
ProtoDeclare9.Node.FdChildren.Add(Group12);
Script59 := TScriptNode.Create;
Script59.X3DName := 'RightSingleToMultiString';
FieldVal60 := TSFString.CreateEvent(Script59, 'set_rightstring', True);
Script59.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TMFString.CreateEvent(Script59, 'rightlines', False);
Script59.AddCustomFieldOrEvent(FieldVal61);
Script59.SetUrl(['compiled:' + LineEnding +
  'initialize=Script59_initialize' + LineEnding +
  'set_rightstring=Script59_set_rightstring']);
end;

procedure Initpp3Part4;
begin
ProtoDeclare9.Node.FdChildren.Add(Script59);
Script62 := TScriptNode.Create;
Script62.X3DName := 'UpSingleToMultiString';
FieldVal63 := TSFString.CreateEvent(Script62, 'set_upstring', True);
Script62.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TMFString.CreateEvent(Script62, 'uplines', False);
Script62.AddCustomFieldOrEvent(FieldVal64);
Script62.SetUrl(['compiled:' + LineEnding +
  'initialize=Script62_initialize' + LineEnding +
  'set_upstring=Script62_set_upstring']);
ProtoDeclare9.Node.FdChildren.Add(Script62);
Script65 := TScriptNode.Create;
Script65.X3DName := 'CenterSingleToMultiString';
FieldVal66 := TSFString.CreateEvent(Script65, 'set_centerstring', True);
Script65.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TMFString.CreateEvent(Script65, 'centerlines', False);
Script65.AddCustomFieldOrEvent(FieldVal67);
Script65.SetUrl(['compiled:' + LineEnding +
  'initialize=Script65_initialize' + LineEnding +
  'set_centerstring=Script65_set_centerstring']);
ProtoDeclare9.Node.FdChildren.Add(Script65);
{ ROUTE CenterSensor.enteredText TO CenterSingleToMultiString.set_centerstring }
ProtoDeclare9.Node.AddRoute(StringSensor57.EventEnteredText, FieldVal66);
{ ROUTE CenterSingleToMultiString.centerlines TO CenterString.set_string }
ProtoDeclare9.Node.AddRoute(FieldVal67, Text56.FdString.EventIn);
{ ROUTE CenterTouch.isOver TO CenterSensor.set_enabled }
ProtoDeclare9.Node.AddRoute(TouchSensor58.EventIsOver, StringSensor57.FdEnabled.EventIn);
{ ROUTE RightSensor.enteredText TO RightSingleToMultiString.set_rightstring }
ProtoDeclare9.Node.AddRoute(StringSensor28.EventEnteredText, FieldVal60);
{ ROUTE RightSingleToMultiString.rightlines TO RightString.set_string }
ProtoDeclare9.Node.AddRoute(FieldVal61, Text27.FdString.EventIn);
{ ROUTE RightTouch.isOver TO RightSensor.set_enabled }
ProtoDeclare9.Node.AddRoute(TouchSensor29.EventIsOver, StringSensor28.FdEnabled.EventIn);
{ ROUTE UpSensor.enteredText TO UpSingleToMultiString.set_upstring }
ProtoDeclare9.Node.AddRoute(StringSensor40.EventEnteredText, FieldVal63);
{ ROUTE UpSingleToMultiString.uplines TO UpString.set_string }
ProtoDeclare9.Node.AddRoute(FieldVal64, Text39.FdString.EventIn);
{ ROUTE UpTouch.isOver TO UpSensor.set_enabled }
ProtoDeclare9.Node.AddRoute(TouchSensor41.EventIsOver, StringSensor40.FdEnabled.EventIn);
X3D0.AddPrototype(ProtoDeclare9);
NavigationInfo77 := TNavigationInfoNode.Create;
Group8.FdChildren.Add(NavigationInfo77);
Viewpoint78 := TViewpointNode.Create;
Viewpoint78.Description := 'Process pipes';
end;

procedure Initpp3Part5;
begin
Viewpoint78.Position := Vector3(0, 5, 12);
Viewpoint78.Orientation := Vector4(1, 0, 0, -0.4);
Group8.FdChildren.Add(Viewpoint78);
Transform79 := TTransformNode.Create;
Transform79.Translation := Vector3(0, -2.5, 0);
ProtoInstance80 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance80Inst := ProtoInstance80.Instantiate;
Transform79.FdChildren.Add(ProtoInstance80Inst);
Group8.FdChildren.Add(Transform79);
Transform81 := TTransformNode.Create;
ProtoInstance82 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance82Inst := ProtoInstance82.Instantiate;
Transform81.FdChildren.Add(ProtoInstance82Inst);
Group8.FdChildren.Add(Transform81);
Transform83 := TTransformNode.Create;
Transform83.Translation := Vector3(0, 2.5, 0);
ProtoInstance84 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance84Inst := ProtoInstance84.Instantiate;
Transform83.FdChildren.Add(ProtoInstance84Inst);
Group8.FdChildren.Add(Transform83);
X3D0.AddChildren([Group8]);
end;

function Createpp3: TX3DRootNode;
var
  Binder: Tpp3ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript59List) do
    FreeAndNil(CompiledScript59List[_i]);
  SetLength(CompiledScript59List, 0);
  for _i := 0 to High(CompiledScript62List) do
    FreeAndNil(CompiledScript62List[_i]);
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript65List) do
    FreeAndNil(CompiledScript65List[_i]);
  SetLength(CompiledScript65List, 0);
  Initpp3Part0;
  Initpp3Part1;
  Initpp3Part2;
  Initpp3Part3;
  Initpp3Part4;
  Initpp3Part5;
  Binder := Tpp3ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerpp3Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript59List) do
  begin
    CompiledScript59List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript59List[_i].Initialized) then
      CompiledScript59List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript62List[_i].Initialized) then
      CompiledScript62List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript65List) do
  begin
    CompiledScript65List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript65List[_i].Initialized) then
      CompiledScript65List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachpp3Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript59List) do
  begin
    CompiledScript59List[_i].Detach;
    FreeAndNil(CompiledScript59List[_i]);
  end;
  SetLength(CompiledScript59List, 0);
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].Detach;
    FreeAndNil(CompiledScript62List[_i]);
  end;
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript65List) do
  begin
    CompiledScript65List[_i].Detach;
    FreeAndNil(CompiledScript65List[_i]);
  end;
  SetLength(CompiledScript65List, 0);
end;

procedure Updatepp3Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript59List) do
    CompiledScript59List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript62List) do
    CompiledScript62List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript65List) do
    CompiledScript65List[_i].Update(SecondsPassed);
end;

function HandleKeypp3Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript59List) > 0 do
  begin
    FreeAndNil(CompiledScript59List[High(CompiledScript59List)]);
    SetLength(CompiledScript59List, Length(CompiledScript59List) - 1);
  end;
  while Length(CompiledScript62List) > 0 do
  begin
    FreeAndNil(CompiledScript62List[High(CompiledScript62List)]);
    SetLength(CompiledScript62List, Length(CompiledScript62List) - 1);
  end;
  while Length(CompiledScript65List) > 0 do
  begin
    FreeAndNil(CompiledScript65List[High(CompiledScript65List)]);
    SetLength(CompiledScript65List, Length(CompiledScript65List) - 1);
  end;
end.
