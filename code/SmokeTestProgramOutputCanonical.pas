unit SmokeTestProgramOutputCanonical;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateSmokeTestProgramOutputCanonical: TX3DRootNode;
procedure RegisterSmokeTestProgramOutputCanonicalScripts(const Scene: TCastleSceneCore);
procedure DetachSmokeTestProgramOutputCanonicalScripts;
procedure UpdateSmokeTestProgramOutputCanonicalScripts(const SecondsPassed: Single);
function HandleKeySmokeTestProgramOutputCanonicalScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions, CastleDownload, CastleLog;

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
  TScript70Script_JsTimerKind = (TScript70Script_tkSayLater, TScript70Script_tkDelayedBeep, TScript70Script_tkGeneric);
  TScript70Script_JsTimer = record
    Id: Integer;
    Kind: TScript70Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript70Script_JsTimerArray = array of TScript70Script_JsTimer;
  TScript70Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript70Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript70Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript70Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript70Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript70Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript70Script_MFVec3Array = array of TVector3;
  TScript70Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FcolorsOutput: TScript70Script_MFVec3Array;
    FEvent_colorsOutput: TX3DEvent;
    FBack_colorsOutput: TMFColor;
    FDirty_colorsOutput: Boolean;
    FMasterGain: Single;
    FTimers: TScript70Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript70Script_JsBeepEvent;
    FOnSpeak: TScript70Script_JsSpeechEvent;
    FOnStopSpeech: TScript70Script_JsStopSpeechEvent;
    FOnSaveText: TScript70Script_JsSaveTextEvent;
    FOnApplyImport: TScript70Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript70Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript70Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript70Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript70Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript70Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript70Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript70Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure ColorInput(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript115Script_JsTimerKind = (TScript115Script_tkSayLater, TScript115Script_tkDelayedBeep, TScript115Script_tkGeneric);
  TScript115Script_JsTimer = record
    Id: Integer;
    Kind: TScript115Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript115Script_JsTimerArray = array of TScript115Script_JsTimer;
  TScript115Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript115Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript115Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript115Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript115Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript115Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript115Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fenabled: Boolean;
    FField_enabled: TSFBool;
    FBack_enabled: TSFBool;
    FDirty_enabled: Boolean;
    FFlushing_enabled: Boolean;
    FdiffuseColor: TVector3;
    FField_diffuseColor: TSFColor;
    FBack_diffuseColor: TSFColor;
    FDirty_diffuseColor: Boolean;
    FFlushing_diffuseColor: Boolean;
    FnewColor: TVector3;
    FEvent_newColor: TX3DEvent;
    FBack_newColor: TSFColor;
    FDirty_newColor: Boolean;
    FLastTime_set_enabled: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript115Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript115Script_JsBeepEvent;
    FOnSpeak: TScript115Script_JsSpeechEvent;
    FOnStopSpeech: TScript115Script_JsStopSpeechEvent;
    FOnSaveText: TScript115Script_JsSaveTextEvent;
    FOnApplyImport: TScript115Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript115Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_enabled: TSFBool = nil; const AField_diffuseColor: TSFColor = nil; const AEvent_newColor: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript115Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript115Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript115Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript115Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript115Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript115Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure ClockTrigger(Value: TX3DField; const Time: TX3DTime);
  end;

  TSmokeTestProgramOutputCanonicalScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group26: TGroupNode;
  ViewpointGroup27: TViewpointGroupNode;
  Viewpoint28: TViewpointNode;
  Viewpoint29: TViewpointNode;
  NavigationInfo30: TNavigationInfoNode;
  WorldInfo31: TWorldInfoNode;
  MetadataString34: TMetadataStringNode;
  LayerSet35: TLayerSetNode;
  Transform36: TTransformNode;
  Anchor37: TAnchorNode;
  Shape38: TShapeNode;
  Appearance39: TAppearanceNode;
  Material40: TMaterialNode;
  ImageTexture41: TImageTextureNode;
  Box42: TBoxNode;
  Shape43: TShapeNode;
  Appearance44: TAppearanceNode;
  Material45: TMaterialNode;
  IndexedLineSet46: TIndexedLineSetNode;
  Coordinate47: TCoordinateNode;
  PositionInterpolator48: TPositionInterpolatorNode;
  TimeSensor49: TTimeSensorNode;
  Transform52: TTransformNode;
  Shape53: TShapeNode;
  Appearance54: TAppearanceNode;
  Text56: TTextNode;
  MetadataSet57: TMetadataSetNode;
  MetadataString58: TMetadataStringNode;
  MetadataString59: TMetadataStringNode;
  FontStyle60: TFontStyleNode;
  Collision61: TCollisionNode;
  Shape62: TShapeNode;
  Text63: TTextNode;
  OrientationInterpolator64: TOrientationInterpolatorNode;
  TimeSensor65: TTimeSensorNode;
  Group68: TGroupNode;
  Background69: TBackgroundNode;
  Script70: TScriptNode;
  FieldVal71: TX3DEvent;
  FieldVal72: TX3DEvent;
  CompiledScript70List: array of TScript70Script;
  ColorInterpolator73: TColorInterpolatorNode;
  TimeSensor74: TTimeSensorNode;
  ProtoDeclare78: TX3DPrototype;
  FieldDecl80: TX3DInterfaceDeclaration;
  FieldVal80: TSFString;
  FieldDecl81: TX3DInterfaceDeclaration;
  FieldVal81: TSFBool;
  Material83: TMaterialNode;
  TouchSensor84: TTouchSensorNode;
  X3DExternalPrototype85: TX3DExternalPrototype;
  FieldDecl86: TX3DInterfaceDeclaration;
  FieldVal86: TSFString;
  Shape87: TShapeNode;
  Appearance88: TAppearanceNode;
  ProtoInstance89: TX3DPrototypeNode;
  ProtoInstance89Inst: TX3DNode;
  Sphere91: TSphereNode;
  Shape92: TShapeNode;
  Appearance93: TAppearanceNode;
  ProtoInstance94: TX3DPrototypeNode;
  ProtoInstance94Inst: TX3DNode;
  Cone96: TConeNode;
  Shape97: TShapeNode;
  Appearance98: TAppearanceNode;
  Cylinder100: TCylinderNode;
  Inline101: TInlineNode;
  Import102: TX3DImport;
  ProtoDeclare104: TX3DPrototype;
  FieldDecl106: TX3DInterfaceDeclaration;
  FieldVal106: TSFBool;
  FieldDecl107: TX3DInterfaceDeclaration;
  FieldVal107: TSFColor;
  FieldDecl108: TX3DInterfaceDeclaration;
  FieldVal108: TSFColor;
  FieldDecl109: TX3DInterfaceDeclaration;
  FieldVal109: TSFColor;
  FieldDecl110: TX3DInterfaceDeclaration;
  FieldVal110: TSFFloat;
  FieldDecl111: TX3DInterfaceDeclaration;
  FieldVal111: TSFFloat;
  FieldDecl112: TX3DInterfaceDeclaration;
  FieldVal112: TSFFloat;
  Material114: TMaterialNode;
  Script115: TScriptNode;
  FieldVal116: TSFBool;
  FieldVal117: TSFColor;
  FieldVal118: TX3DEvent;
  FieldVal119: TX3DEvent;
  CompiledScript115List: array of TScript115Script;
  Group120: TGroupNode;
  Shape121: TShapeNode;
  MetadataString122: TMetadataStringNode;
  Appearance123: TAppearanceNode;
  ProtoInstance124: TX3DPrototypeNode;
  ProtoInstance124Inst: TX3DNode;
  Cone125: TConeNode;
  Group126: TGroupNode;
  Sound127: TSoundNode;
  AudioClip128: TAudioClipNode;
  Sound129: TSoundNode;
  MovieTexture130: TMovieTextureNode;
  Shape131: TShapeNode;
  Appearance132: TAppearanceNode;
  Material133: TMaterialNode;
  Extrusion134: TExtrusionNode;
  Group135: TGroupNode;
  ProtoDeclare136: TX3DPrototype;
  FieldDecl138: TX3DInterfaceDeclaration;
  FieldVal138: TSFString;
  WorldInfo140: TWorldInfoNode;
  ProtoInstance141: TX3DPrototypeNode;
  ProtoInstance141Inst: TX3DNode;
  Group143: TGroupNode;
  ProtoInstance144: TX3DPrototypeNode;
  ProtoInstance144Inst: TX3DNode;
  Transform145: TTransformNode;
  ProtoDeclare146: TX3DPrototype;
  ProgramShader148: TProgramShaderNode;
  Shape149: TShapeNode;
  Appearance150: TAppearanceNode;
  ProgramShader151: TProgramShaderNode;
  ShaderProgram152: TShaderProgramNode;
  ProtoInstance153: TX3DPrototypeNode;
  ProtoInstance153Inst: TX3DNode;
  ComposedShader154: TComposedShaderNode;
  ShaderPart155: TShaderPartNode;

constructor TScript70Script.Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FcolorsOutput := nil;
  FEvent_colorsOutput := nil;
  FBack_colorsOutput := TMFColor.CreateUndefined(nil, False, 'colorsOutput');
  FDirty_colorsOutput := False;
  FEvent_colorsOutput := AEvent_colorsOutput;
end;

class function TScript70Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript70Script;
begin
  Result := TScript70Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('colorsOutput'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript70Script.Destroy;
begin
  FreeAndNil(FBack_colorsOutput);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript70Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript70Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_colorsOutput then
  begin
    FDirty_colorsOutput := False;
    if FEvent_colorsOutput <> nil then
    begin
      FBack_colorsOutput.Items.Clear;
      for _i := 0 to High(FcolorsOutput) do FBack_colorsOutput.Items.Add(FcolorsOutput[_i]);
      FEvent_colorsOutput.Send(FBack_colorsOutput, Time);
    end;
  end;
end;

function TScript70Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript70Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript70Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript70Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript70Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript70Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript70Script.JsSpeechCancel;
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

function TScript70Script.JsSetTimeout(const AKind: TScript70Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript70Script.JsClearTimeout(const AId: Integer);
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

function TScript70Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript70Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript70Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript70Script.Consume(const E: String);
begin
end;

procedure TScript70Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript70Script_JsTimer;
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
      TScript70Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript70Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript70Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'colorInput', {$ifdef FPC}@{$endif}ColorInput);
end;

procedure TScript70Script.ColorInput(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript70Script_MFVec3Array;
begin
  if not (Value is TSFColor) then Exit;
  SetLength(_mf0, 1);
  _mf0[0] := (TSFColor(Value)).Value;
  FcolorsOutput := _mf0;
  FDirty_colorsOutput := True;
  FlushOutputs(Time);
end;

constructor TScript115Script.Create(const AHandlerPrefix: String; const AField_enabled: TSFBool = nil; const AField_diffuseColor: TSFColor = nil; const AEvent_newColor: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fenabled := False;
  FField_enabled := nil;
  FBack_enabled := TSFBool.Create(nil, False, 'enabled', False);
  FDirty_enabled := False;
  FFlushing_enabled := False;
  FdiffuseColor := Vector3(0, 0, 0);
  FField_diffuseColor := nil;
  FBack_diffuseColor := TSFColor.Create(nil, False, 'diffuseColor', Vector3(0, 0, 0));
  FDirty_diffuseColor := False;
  FFlushing_diffuseColor := False;
  FnewColor := Vector3(0, 0, 0);
  FEvent_newColor := nil;
  FBack_newColor := TSFColor.Create(nil, False, 'newColor', Vector3(0, 0, 0));
  FDirty_newColor := False;
  FLastTime_set_enabled := TX3DTime.Oldest;
  FField_enabled := AField_enabled;
  if AField_enabled <> nil then Fenabled := AField_enabled.Value;
  FField_diffuseColor := AField_diffuseColor;
  if AField_diffuseColor <> nil then FdiffuseColor := AField_diffuseColor.Value;
  FEvent_newColor := AEvent_newColor;
  if FField_enabled <> nil then
    FField_enabled.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
end;

class function TScript115Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript115Script;
begin
  Result := TScript115Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('diffuseColor') as TSFColor, AScriptNode.AnyEvent('newColor'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript115Script.Destroy;
begin
  FreeAndNil(FBack_enabled);
  FreeAndNil(FBack_diffuseColor);
  FreeAndNil(FBack_newColor);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript115Script.Detach;
begin
  FScriptNode := nil;
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript115Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_enabled then
  begin
    FDirty_enabled := False;
    if FField_enabled <> nil then
    begin
      FField_enabled.Value := Fenabled;
      FBack_enabled.Value := Fenabled;
      FFlushing_enabled := True;
      try
        if (FField_enabled.ParentNode is TX3DNode) and (TX3DNode(FField_enabled.ParentNode).Scene <> nil) then
          FField_enabled.EventOut.Send(FBack_enabled, TX3DNode(FField_enabled.ParentNode).Scene.NextEventTime)
        else
          FField_enabled.EventOut.Send(FBack_enabled, Time);
      finally
        FFlushing_enabled := False;
      end;
    end;
  end;
  if FDirty_diffuseColor then
  begin
    FDirty_diffuseColor := False;
    if FField_diffuseColor <> nil then
    begin
      FField_diffuseColor.Value := FdiffuseColor;
      FBack_diffuseColor.Value := FdiffuseColor;
      FFlushing_diffuseColor := True;
      try
        if (FField_diffuseColor.ParentNode is TX3DNode) and (TX3DNode(FField_diffuseColor.ParentNode).Scene <> nil) then
          FField_diffuseColor.EventOut.Send(FBack_diffuseColor, TX3DNode(FField_diffuseColor.ParentNode).Scene.NextEventTime)
        else
          FField_diffuseColor.EventOut.Send(FBack_diffuseColor, Time);
      finally
        FFlushing_diffuseColor := False;
      end;
    end;
  end;
  if FDirty_newColor then
  begin
    FDirty_newColor := False;
    if FEvent_newColor <> nil then
    begin
      FBack_newColor.Value := FnewColor;
      FEvent_newColor.Send(FBack_newColor, Time);
    end;
  end;
end;

function TScript115Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript115Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript115Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript115Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript115Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript115Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript115Script.JsSpeechCancel;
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

function TScript115Script.JsSetTimeout(const AKind: TScript115Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript115Script.JsClearTimeout(const AId: Integer);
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

function TScript115Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript115Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript115Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript115Script.Consume(const E: String);
begin
end;

procedure TScript115Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript115Script_JsTimer;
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
      TScript115Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript115Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript115Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript115Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'clockTrigger', {$ifdef FPC}@{$endif}ClockTrigger);
end;

procedure TScript115Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FnewColor := FdiffuseColor;
  FDirty_newColor := True;
  FlushOutputs(Time);
end;

procedure TScript115Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript115Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_enabled then Exit;
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  if not (Value is TSFBool) then Exit;
  Fenabled := (TSFBool(Value)).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript115Script.ClockTrigger(Value: TX3DField; const Time: TX3DTime);
var
  red: Single;
  green: Single;
  blue: Single;
begin
  if not (Fenabled) then
    Exit;
  red := FnewColor.X;
  green := FnewColor.Y;
  blue := FnewColor.Z;
  FnewColor := Vector3((red + 0.02) mod 1, (green + 0.03) mod 1, (blue + 0.04) mod 1);
  FDirty_newColor := True;
  if Fenabled then
  begin
    WriteLn('diffuseColor=(' + FloatToStr(red) + ',' + FloatToStr(green) + ',' + FloatToStr(blue) + ') newColor=' + FnewColor.ToString + #10);
  end;
  FlushOutputs(Time);
end;

procedure TSmokeTestProgramOutputCanonicalScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script70_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript70List);
    Prefix := 'Script70_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'colorInput=' + Prefix + 'colorInput']);
    SetLength(CompiledScript70List, Idx + 1);
    CompiledScript70List[Idx] := TScript70Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script115_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript115List);
    Prefix := 'Script115_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'clockTrigger=' + Prefix + 'clockTrigger']);
    SetLength(CompiledScript115List, Idx + 1);
    CompiledScript115List[Idx] := TScript115Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure AddLinePickGeometry(const AParent: TX3DNode; const AGeometry: TX3DNode);
var
  CoordNode: TCoordinateNode;
  Pts: TMFVec3f;
  VC, CoordIdx: TMFInt32;
  PtIdx, Seg, Cnt, S, Idx1, Idx2, I: Integer;
  ParentGroup: TAbstractGroupingNode;

  procedure AddProxyCylinder(const Pt1, Pt2: TVector3);
  var
    D, M, RAxis: TVector3;
    L, ALen, CA, RAng: Single;
    R: TVector4;
    TN: TTransformNode;
    SN: TShapeNode;
    CN: TCylinderNode;
    AN: TAppearanceNode;
    MN: TMaterialNode;
  begin
    D := Pt2 - Pt1;
    L := Sqrt(Sqr(D.X) + Sqr(D.Y) + Sqr(D.Z));
    if L < 0.0001 then Exit;
    D := Vector3(D.X / L, D.Y / L, D.Z / L);
    M := Vector3((Pt1.X + Pt2.X) * 0.5, (Pt1.Y + Pt2.Y) * 0.5, (Pt1.Z + Pt2.Z) * 0.5);

    if D.Y > 0.9999 then
      R := Vector4(0, 1, 0, 0)
    else if D.Y < -0.9999 then
      R := Vector4(1, 0, 0, Pi)
    else
    begin
      RAxis := Vector3(D.Z, 0, -D.X);
      ALen := Sqrt(Sqr(RAxis.X) + Sqr(RAxis.Y) + Sqr(RAxis.Z));
      if ALen > 0.0001 then
        RAxis := Vector3(RAxis.X / ALen, RAxis.Y / ALen, RAxis.Z / ALen)
      else
        RAxis := Vector3(1, 0, 0);
      CA := D.Y;
      if CA > 1.0 then CA := 1.0 else if CA < -1.0 then CA := -1.0;
      RAng := ArcCos(CA);
      R := Vector4(RAxis.X, RAxis.Y, RAxis.Z, RAng);
    end;

    TN := TTransformNode.Create;
    TN.FdTranslation.Value := M;
    TN.FdRotation.Value := R;

    SN := TShapeNode.Create;
    CN := TCylinderNode.Create;
    CN.FdRadius.Value := 0.025;
    CN.FdHeight.Value := L;
    SN.FdGeometry.Value := CN;

    AN := TAppearanceNode.Create;
    MN := TMaterialNode.Create;
    MN.FdTransparency.Value := 0.99;
    AN.FdMaterial.Value := MN;
    SN.FdAppearance.Value := AN;

    TN.FdChildren.Add(SN);
    ParentGroup.FdChildren.Add(TN);
  end;

begin
  if (AParent = nil) or (AGeometry = nil) then Exit;
  if not (AParent is TAbstractGroupingNode) then Exit;
  ParentGroup := AParent as TAbstractGroupingNode;

  if AGeometry is TLineSetNode then
  begin
    if TLineSetNode(AGeometry).FdCoord.Value = nil then Exit;
    if not (TLineSetNode(AGeometry).FdCoord.Value is TCoordinateNode) then Exit;
    CoordNode := TCoordinateNode(TLineSetNode(AGeometry).FdCoord.Value);
    Pts := CoordNode.FdPoint;
    if Pts.Count < 2 then Exit;

    VC := TLineSetNode(AGeometry).FdVertexCount;
    PtIdx := 0;
    if VC.Count > 0 then
    begin
      for Seg := 0 to VC.Count - 1 do
      begin
        Cnt := VC.Items[Seg];
        if Cnt >= 2 then
        begin
          for S := 0 to Cnt - 2 do
            if PtIdx + S + 1 < Pts.Count then
              AddProxyCylinder(Pts.Items[PtIdx + S], Pts.Items[PtIdx + S + 1]);
        end;
        Inc(PtIdx, Cnt);
      end;
    end
    else
    begin
      for S := 0 to Pts.Count - 2 do
        AddProxyCylinder(Pts.Items[S], Pts.Items[S + 1]);
    end;
  end
  else if AGeometry is TIndexedLineSetNode then
  begin
    if TIndexedLineSetNode(AGeometry).FdCoord.Value = nil then Exit;
    if not (TIndexedLineSetNode(AGeometry).FdCoord.Value is TCoordinateNode) then Exit;
    CoordNode := TCoordinateNode(TIndexedLineSetNode(AGeometry).FdCoord.Value);
    Pts := CoordNode.FdPoint;
    if Pts.Count < 2 then Exit;

    CoordIdx := TIndexedLineSetNode(AGeometry).FdCoordIndex;
    I := 0;
    while I < CoordIdx.Count - 1 do
    begin
      Idx1 := CoordIdx.Items[I];
      if Idx1 = -1 then
      begin
        Inc(I);
        Continue;
      end;
      Idx2 := CoordIdx.Items[I + 1];
      if Idx2 = -1 then
      begin
        Inc(I, 2);
        Continue;
      end;
      if (Idx1 >= 0) and (Idx1 < Pts.Count) and (Idx2 >= 0) and (Idx2 < Pts.Count) then
        AddProxyCylinder(Pts.Items[Idx1], Pts.Items[Idx2]);
      Inc(I);
    end;
  end;
end;

procedure InitSmokeTestProgramOutputCanonicalPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
{ x3dVersionComparisonTest for this model: supportsX3dVersion(X3DObject.VERSION_3_0)=true }
{ comment #1 }
{ comment #2 }
{ comment #3 }
{ comment #4 }
X3D0.Components['Navigation'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['Layering'] := 1;
X3D0.Meta['title'] := 'HelloWorldProgramOutput.x3d';
X3D0.Meta['description'] := 'Example HelloWorldProgram creates an X3D model using the X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['reference'] := 'https://www.web3d.org/specifications/java/X3DJSAIL.html';
X3D0.Meta['generator'] := 'HelloWorldProgramOutput.java';
X3D0.Meta['created'] := '6 September 2016';
X3D0.Meta['modified'] := '27 December 2018';
X3D0.Meta['generator'] := 'X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['generator'] := 'https://www.web3d.org/specifications/java/examples/HelloWorldProgram.java';
X3D0.Meta['generator'] := 'Netbeans http://www.netbeans.org';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['reference'] := 'https://sourceforge.net/p/x3d/code/HEAD/tree/www.web3d.org/x3d/stylesheets/java/examples/HelloWorldProgramOutput.x3d';
X3D0.Meta['reference'] := 'Console output, ClassicVRML encoding, VRML97 encoding and pretty-print documentation:';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.txt';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.x3dv';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.wrl';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.html';
X3D0.Meta['reference'] := 'https://savage.nps.edu/X3dValidator?url=https://www.web3d.org/specifications/java/examples/HelloWorldProgramOutput.x3d';
X3D0.Meta['identifier'] := 'https://www.web3d.org/specifications/java/examples/HelloWorldProgramOutput.x3d';
X3D0.Meta['license'] := '../license.html';
Group26 := TGroupNode.Create;
ViewpointGroup27 := TViewpointGroupNode.Create;
ViewpointGroup27.Description := 'Available viewpoints';
Viewpoint28 := TViewpointNode.Create;
Viewpoint28.X3DName := 'DefaultView';
Viewpoint28.Description := 'Hello X3DJSAIL';
ViewpointGroup27.FdChildren.Add(Viewpoint28);
Viewpoint29 := TViewpointNode.Create;
Viewpoint29.X3DName := 'TopDownView';
end;

procedure InitSmokeTestProgramOutputCanonicalPart1;
begin
Viewpoint29.Description := 'top-down view from above';
Viewpoint29.Orientation := Vector4(1, 0, 0, -1.570796);
Viewpoint29.Position := Vector3(0, 100, 0);
ViewpointGroup27.FdChildren.Add(Viewpoint29);
Group26.FdChildren.Add(ViewpointGroup27);
NavigationInfo30 := TNavigationInfoNode.Create;
NavigationInfo30.SetType(['EXAMINE', 'FLY', 'ANY']);
Group26.FdChildren.Add(NavigationInfo30);
WorldInfo31 := TWorldInfoNode.Create;
WorldInfo31.X3DName := 'WorldInfoDEF';
WorldInfo31.Title := 'HelloWorldProgram produced by X3D Java SAI Library (X3DJSAIL)';
Group26.FdChildren.Add(WorldInfo31);
Group26.FdChildren.Add(WorldInfo31);
Group26.FdChildren.Add(WorldInfo31);
MetadataString34 := TMetadataStringNode.Create;
MetadataString34.X3DName := 'test';
MetadataString34.X3DName := 'scene.addChildMetadata';
MetadataString34.SetValue(['Top-level root Metadata node beneath Scene needs to be one of ''-children'' in JSON encoding']);
Group26.FdMetadata.Value := MetadataString34;
LayerSet35 := TLayerSetNode.Create;
LayerSet35.X3DName := 'scene.addChildLayerSetTest';
X3D0.FdChildren.Add(LayerSet35);
Transform36 := TTransformNode.Create;
Transform36.X3DName := 'LogoGeometryTransform';
Transform36.Translation := Vector3(0, 1.5, 0);
Anchor37 := TAnchorNode.Create;
Anchor37.Description := 'select for X3D Java SAI Library (X3DJSAIL) description';
Anchor37.SetUrl(['../X3DJSAIL.html', 'https://www.web3d.org/specifications/java/X3DJSAIL.html']);
Shape38 := TShapeNode.Create;
Shape38.X3DName := 'BoxShape';
Appearance39 := TAppearanceNode.Create;
Material40 := TMaterialNode.Create;
Material40.X3DName := 'GreenMaterial';
Material40.DiffuseColor := Vector3(0, 1, 1);
Material40.EmissiveColor := Vector3(0.8, 0, 0);
Material40.Transparency := 0.1;
Appearance39.Material := Material40;
ImageTexture41 := TImageTextureNode.Create;
ImageTexture41.SetUrl(['images/X3dJavaSceneAccessInterfaceSaiLibrary.png', 'https://www.web3d.org/specifications/java/examples/images/X3dJavaSceneAccessInterfaceSaiLibrary.png']);
Appearance39.Texture := ImageTexture41;
end;

procedure InitSmokeTestProgramOutputCanonicalPart2;
begin
Shape38.Appearance := Appearance39;
Box42 := TBoxNode.Create;
Box42.X3DName := 'test-NMTOKEN_regex.0123456789';
Shape38.Geometry := Box42;
Anchor37.FdChildren.Add(Shape38);
Transform36.FdChildren.Add(Anchor37);
Group26.FdChildren.Add(Transform36);
Shape43 := TShapeNode.Create;
Shape43.X3DName := 'LineShape';
Appearance44 := TAppearanceNode.Create;
Material45 := TMaterialNode.Create;
Material45.EmissiveColor := Vector3(0.6, 0.19607843, 0.8);
Appearance44.Material := Material45;
Shape43.Appearance := Appearance44;
IndexedLineSet46 := TIndexedLineSetNode.Create;
IndexedLineSet46.SetCoordIndex([0, 1, 2, 3, 4, 0]);
{ Coordinate 3-tuple point count: 6 }
Coordinate47 := TCoordinateNode.Create;
Coordinate47.SetPoint([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
IndexedLineSet46.Coord := Coordinate47;
AddLinePickGeometry(Group26, IndexedLineSet46);
Shape43.Geometry := IndexedLineSet46;
Group26.FdChildren.Add(Shape43);
PositionInterpolator48 := TPositionInterpolatorNode.Create;
PositionInterpolator48.X3DName := 'BoxPathAnimator';
PositionInterpolator48.SetKey([0, 0.125, 0.375, 0.625, 0.875, 1]);
PositionInterpolator48.SetKeyValue([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
Group26.FdChildren.Add(PositionInterpolator48);
TimeSensor49 := TTimeSensorNode.Create;
TimeSensor49.X3DName := 'OrbitClock';
TimeSensor49.CycleInterval := 8;
TimeSensor49.Loop := True;
Group26.FdChildren.Add(TimeSensor49);
{ ROUTE OrbitClock.fraction_changed TO BoxPathAnimator.set_fraction }
SafeAddRoute(Group26, TimeSensor49.AnyEvent('fraction_changed', False), PositionInterpolator48.EventSet_fraction);
{ ROUTE BoxPathAnimator.value_changed TO LogoGeometryTransform.set_translation }
SafeAddRoute(Group26, PositionInterpolator48.AnyEvent('value_changed', False), Transform36.AnyEvent('set_translation', False));
Transform52 := TTransformNode.Create;
Transform52.X3DName := 'TextTransform';
Transform52.Translation := Vector3(0, -1.5, 0);
end;

procedure InitSmokeTestProgramOutputCanonicalPart3;
begin
Shape53 := TShapeNode.Create;
Appearance54 := TAppearanceNode.Create;
Appearance54.Material := Material40;
Shape53.Appearance := Appearance54;
Text56 := TTextNode.Create;
Text56.SetText(['X3D Java', 'SAI Library', 'X3DJSAIL']);
{ Comment example A, plain quotation marks: He said, "Immel did it!" }
{ Comment example B, XML character entities: He said, &quot;Immel did it!&quot; }
MetadataSet57 := TMetadataSetNode.Create;
MetadataSet57.X3DName := 'EscapedQuotationMarksMetadataSet';
MetadataString58 := TMetadataStringNode.Create;
MetadataString58.X3DName := 'quotesTestC';
MetadataString58.SetValue(['MFString example C, backslash-escaped quotes: He said, "Immel did it!"']);
MetadataSet57.FdValue.Add(MetadataString58);
MetadataString59 := TMetadataStringNode.Create;
MetadataString59.X3DName := 'extraChildTest';
MetadataString59.SetValue(['checks MetadataSetObject addValue() method']);
MetadataSet57.FdValue.Add(MetadataString59);
Text56.FdMetadata.Value := MetadataSet57;
FontStyle60 := TFontStyleNode.Create;
FontStyle60.Justify := fjMiddle;
FontStyle60.JustifyMinor := fjMiddle;
Text56.FontStyle := FontStyle60;
Shape53.Geometry := Text56;
Transform52.FdChildren.Add(Shape53);
Collision61 := TCollisionNode.Create;
{ test containerField='proxy' }
Shape62 := TShapeNode.Create;
Shape62.X3DName := 'ProxyShape';
{ alternative XML encoding: Text string='"One, Two, Comment" "" "He said, \&quot;Immel did it!\&quot;"' }
{ alternative XML encoding: Text string='"One, Two, Comment" "" "He said, \&quot;Immel did it!\&quot;" ""' }
(* alternative Java source: .setString(new String [] {"One, Two, Comment", "", "He said, \""Immel did it!\"""}) *)
{ reference: https://www.web3d.org/x3d/content/examples/Basic/X3dSpecifications/StringArrayEncodingExamplesIndex.html }
Text63 := TTextNode.Create;
Text63.SetText(['One, Two, Text', 'He said, "Immel did it!" ""']);
Shape62.Geometry := Text63;
Collision61.Proxy := Shape62;
Transform52.FdChildren.Add(Collision61);
{ It's a beautiful world }
{ ... for you! }
end;

procedure InitSmokeTestProgramOutputCanonicalPart4;
begin
{ https://en.wikipedia.org/wiki/Beautiful_World_(Devo_song) }
Group26.FdChildren.Add(Transform52);
{ repeatedly spin 180 degrees as a readable special effect }
OrientationInterpolator64 := TOrientationInterpolatorNode.Create;
OrientationInterpolator64.X3DName := 'SpinInterpolator';
OrientationInterpolator64.SetKey([0, 0.5, 1]);
OrientationInterpolator64.SetKeyValue([Vector4(0, 1, 0, 4.712389), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 1.5707964)]);
Group26.FdChildren.Add(OrientationInterpolator64);
TimeSensor65 := TTimeSensorNode.Create;
TimeSensor65.X3DName := 'SpinClock';
TimeSensor65.CycleInterval := 5;
TimeSensor65.Loop := True;
Group26.FdChildren.Add(TimeSensor65);
{ ROUTE SpinClock.fraction_changed TO SpinInterpolator.set_fraction }
SafeAddRoute(Group26, TimeSensor65.AnyEvent('fraction_changed', False), OrientationInterpolator64.EventSet_fraction);
{ ROUTE SpinInterpolator.value_changed TO TextTransform.rotation }
SafeAddRoute(Group26, OrientationInterpolator64.AnyEvent('value_changed', False), Transform52.FdRotation.EventIn);
Group68 := TGroupNode.Create;
Group68.X3DName := 'BackgroundGroup';
Background69 := TBackgroundNode.Create;
Background69.X3DName := 'GradualBackground';
Group68.FdChildren.Add(Background69);
Script70 := TScriptNode.Create;
Script70.X3DName := 'colorTypeConversionScript';
FieldVal71 := TSFColor.CreateEvent(Script70, 'colorInput', True);
Script70.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TMFColor.CreateEvent(Script70, 'colorsOutput', False);
Script70.AddCustomFieldOrEvent(FieldVal72);
Script70.SetUrl(['compiled:' + LineEnding +
  'colorInput=Script70_colorInput']);
Group68.FdChildren.Add(Script70);
ColorInterpolator73 := TColorInterpolatorNode.Create;
ColorInterpolator73.X3DName := 'ColorAnimator';
ColorInterpolator73.SetKey([0, 0.5, 1]);
ColorInterpolator73.SetKeyValue([Vector3(0.9411765, 1, 1), Vector3(0.29411766, 0, 0.50980395), Vector3(0.9411765, 1, 1)]);
{ AZURE to INDIGO and back again }
Group68.FdChildren.Add(ColorInterpolator73);
TimeSensor74 := TTimeSensorNode.Create;
TimeSensor74.X3DName := 'ColorClock';
TimeSensor74.CycleInterval := 60;
TimeSensor74.Loop := True;
end;

procedure InitSmokeTestProgramOutputCanonicalPart5;
begin
Group68.FdChildren.Add(TimeSensor74);
{ ROUTE colorTypeConversionScript.colorsOutput TO GradualBackground.skyColor }
SafeAddRoute(Group68, FieldVal72, Background69.FdSkyColor.EventIn);
{ ROUTE ColorAnimator.value_changed TO colorTypeConversionScript.colorInput }
SafeAddRoute(Group68, ColorInterpolator73.AnyEvent('value_changed', False), FieldVal71);
{ ROUTE ColorClock.fraction_changed TO ColorAnimator.set_fraction }
SafeAddRoute(Group68, TimeSensor74.AnyEvent('fraction_changed', False), ColorInterpolator73.EventSet_fraction);
Group26.FdChildren.Add(Group68);
ProtoDeclare78 := CreateEmptyPrototype('ArtDeco01Material');
ProtoDeclare78.X3DName := 'ArtDeco01Material';
FieldVal80 := TSFString.Create(nil, True, 'description', 'ArtDeco01Material prototype is a Material node');
FieldDecl80 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl80.FieldOrEvent := FieldVal80;
FieldVal80.ParentInterfaceDeclaration := FieldDecl80;
ProtoDeclare78.InterfaceDeclarations.Add(FieldDecl80);
FieldVal81 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl81 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl81.FieldOrEvent := FieldVal81;
FieldVal81.ParentInterfaceDeclaration := FieldDecl81;
ProtoDeclare78.InterfaceDeclarations.Add(FieldDecl81);
{ Initial node of ProtoBody determines prototype node type }
Material83 := TMaterialNode.Create;
Material83.AmbientIntensity := 0.25;
Material83.DiffuseColor := Vector3(0.282435, 0.085159, 0.134462);
Material83.Shininess := 0.127273;
Material83.SpecularColor := Vector3(0.276305, 0.11431, 0.139857);
ProtoDeclare78.Node.FdChildren.Add(Material83);
{ [HelloWorldProgram diagnostic] should be connected to scene graph: artDeco01ProtoDeclare.getNodeType()="Material" }
{ presence of follow-on TouchSensor shows that additional nodes are allowed in ProtoBody after initial node, regardless of node types }
TouchSensor84 := TTouchSensorNode.Create;
TouchSensor84.Description := 'within ProtoBody';
TouchSensor84.FieldOrEvent('description', True).IsClauseNamesAdd('description');
TouchSensor84.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
ProtoDeclare78.Node.FdChildren.Add(TouchSensor84);
X3D0.AddPrototype(ProtoDeclare78);
X3DExternalPrototype85 := TX3DExternalPrototype.Create;
X3DExternalPrototype85.X3DName := 'ArtDeco02Material';
X3DExternalPrototype85.UrlList.Send(['http://X3dGraphics.com/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3d#ArtDeco02Material', 'http://X3dGraphics.com/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3dv#ArtDeco02Material']);
{ [HelloWorldProgram diagnostic] artDeco02ExternProtoDeclare.getNodeType()="ERROR_UNKNOWN_EXTERNPROTODECLARE_NODE_TYPE: ExternProtoDeclare name='ArtDeco02Material' type cannot be remotely accessed at run time. TODO X3DJSAIL needs to add further capability that retrieves the ExternProtoDeclare file." }
FieldVal86 := TSFString.CreateUndefined(nil, True, 'description');
end;

procedure InitSmokeTestProgramOutputCanonicalPart6;
begin
FieldDecl86 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl86.FieldOrEvent := FieldVal86;
FieldVal86.ParentInterfaceDeclaration := FieldDecl86;
X3DExternalPrototype85.InterfaceDeclarations.Add(FieldDecl86);
if X3D0.BaseUrl <> '' then X3DExternalPrototype85.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype85.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype85.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype85);
{ Tested ArtDeco01ProtoInstance, ArtDeco02ProtoInstance for improper node type when ProtoInstance is added in wrong place }
Shape87 := TShapeNode.Create;
Shape87.X3DName := 'TestShape1';
Appearance88 := TAppearanceNode.Create;
Appearance88.X3DName := 'TestAppearance1';
{ ArtDeco01Material prototype goes here... TODO ensure setContainerField is handled in exported Java }
ProtoInstance89 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare78);
{ [HelloWorldProgram diagnostic] ArtDeco01ProtoInstance.getNodeType()="Material" }
if (ProtoInstance89 <> nil) and (ProtoInstance89.Field('description') <> nil) then (ProtoInstance89.Field('description') as TSFString).Value := 'ArtDeco01Material can substitute for a Material node';
ProtoInstance89Inst := nil;
if ProtoInstance89 <> nil then
  try
    ProtoInstance89Inst := ProtoInstance89.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance89);
      ProtoInstance89Inst := nil;
    end;
  end;
if ProtoInstance89Inst <> nil then Appearance88.FdMaterial.Value := ProtoInstance89Inst;
Shape87.Appearance := Appearance88;
Sphere91 := TSphereNode.Create;
Sphere91.Radius := 0.001;
Shape87.Geometry := Sphere91;
Group26.FdChildren.Add(Shape87);
Shape92 := TShapeNode.Create;
Shape92.X3DName := 'TestShape2';
Appearance93 := TAppearanceNode.Create;
Appearance93.X3DName := 'TestAppearance2';
{ ArtDeco02Material prototype goes here... TODO ensure setContainerField is handled in exported Java }
ProtoInstance94 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype85);
ProtoInstance94.X3DName := 'ArtDeco02MaterialDEF';
{ [HelloWorldProgram diagnostic] ArtDeco02ProtoInstance.getNodeType()="ERROR_UNKNOWN_EXTERNPROTODECLARE_NODE_TYPE: ExternProtoDeclare name='ArtDeco02Material' type cannot be remotely accessed at run time. TODO X3DJSAIL needs to add further capability that retrieves the ExternProtoDeclare file." }
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('description') <> nil) then (ProtoInstance94.Field('description') as TSFString).Value := 'ArtDeco02Material can substitute for another Material node';
ProtoInstance94Inst := nil;
if ProtoInstance94 <> nil then
  try
    ProtoInstance94Inst := ProtoInstance94.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance94);
      ProtoInstance94Inst := nil;
    end;
  end;
if ProtoInstance94Inst <> nil then Appearance93.FdMaterial.Value := ProtoInstance94Inst;
Shape92.Appearance := Appearance93;
Cone96 := TConeNode.Create;
Cone96.BottomRadius := 0.001;
Cone96.Height := 0.001;
Shape92.Geometry := Cone96;
Group26.FdChildren.Add(Shape92);
end;

procedure InitSmokeTestProgramOutputCanonicalPart7;
begin
Shape97 := TShapeNode.Create;
Shape97.X3DName := 'TestShape3';
Appearance98 := TAppearanceNode.Create;
Appearance98.X3DName := 'TestAppearance3';
{ ArtDeco02Material ProtoInstance USE goes here. Note that name field is NOT defined as part of ProtoInstance USE. }
if ProtoInstance94Inst <> nil then Appearance98.FdMaterial.Value := ProtoInstance94Inst;
Shape97.Appearance := Appearance98;
Cylinder100 := TCylinderNode.Create;
Cylinder100.Height := 0.001;
Cylinder100.Radius := 0.001;
Shape97.Geometry := Cylinder100;
Group26.FdChildren.Add(Shape97);
Inline101 := TInlineNode.Create;
Inline101.X3DName := 'inlineSceneDef';
Inline101.SetUrl(['someOtherScene.x3d', 'https://www.web3d.org/specifications/java/examples/someOtherScene.x3d']);
Group26.FdChildren.Add(Inline101);
Import102 := TX3DImport.Create;
Import102.InlineNodeName := 'inlineSceneDef';
Import102.ImportedNodeName := 'WorldInfoDEF';
Import102.ImportedNodeAlias := 'WorldInfoDEF2';
X3D0.AddImport(Import102);
X3D0.ExportNode(WorldInfo31, 'WorldInfoDEF3');
ProtoDeclare104 := CreateEmptyPrototype('MaterialModulator');
ProtoDeclare104.X3DName := 'MaterialModulator';
FieldVal106 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl106 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl106.FieldOrEvent := FieldVal106;
FieldVal106.ParentInterfaceDeclaration := FieldDecl106;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl106);
FieldVal107 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(0, 0, 0));
FieldDecl107 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl107.FieldOrEvent := FieldVal107;
FieldVal107.ParentInterfaceDeclaration := FieldDecl107;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl107);
FieldVal108 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.05, 0.05, 0.5));
FieldDecl108 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl108.FieldOrEvent := FieldVal108;
FieldVal108.ParentInterfaceDeclaration := FieldDecl108;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl108);
FieldVal109 := TSFColor.Create(nil, True, 'specularColor', Vector3(0, 0, 0));
end;

procedure InitSmokeTestProgramOutputCanonicalPart8;
begin
FieldDecl109 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl109.FieldOrEvent := FieldVal109;
FieldVal109.ParentInterfaceDeclaration := FieldDecl109;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl109);
FieldVal110 := TSFFloat.Create(nil, True, 'transparency', 0);
FieldDecl110 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl110.FieldOrEvent := FieldVal110;
FieldVal110.ParentInterfaceDeclaration := FieldDecl110;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl110);
FieldVal111 := TSFFloat.Create(nil, True, 'shininess', 0);
FieldDecl111 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl111.FieldOrEvent := FieldVal111;
FieldVal111.ParentInterfaceDeclaration := FieldDecl111;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl111);
FieldVal112 := TSFFloat.Create(nil, True, 'ambientIntensity', 0);
FieldDecl112 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl112.FieldOrEvent := FieldVal112;
FieldVal112.ParentInterfaceDeclaration := FieldDecl112;
ProtoDeclare104.InterfaceDeclarations.Add(FieldDecl112);
Material114 := TMaterialNode.Create;
Material114.X3DName := 'MaterialNode';
Material114.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material114.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Material114.FieldOrEvent('specularColor', True).IsClauseNamesAdd('specularColor');
Material114.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
Material114.FieldOrEvent('shininess', True).IsClauseNamesAdd('shininess');
Material114.FieldOrEvent('ambientIntensity', True).IsClauseNamesAdd('ambientIntensity');
ProtoDeclare104.Node.FdChildren.Add(Material114);
{ Only first node (the node type) is renderable, others are along for the ride }
Script115 := TScriptNode.Create;
Script115.X3DName := 'MaterialModulatorScript';
FieldVal116 := TSFBool.CreateUndefined(Script115, True, 'enabled');
Script115.AddCustomFieldOrEvent(FieldVal116);
FieldVal117 := TSFColor.CreateUndefined(Script115, True, 'diffuseColor');
Script115.AddCustomFieldOrEvent(FieldVal117);
FieldVal118 := TSFColor.CreateEvent(Script115, 'newColor', False);
Script115.AddCustomFieldOrEvent(FieldVal118);
FieldVal119 := TSFTime.CreateEvent(Script115, 'clockTrigger', True);
Script115.AddCustomFieldOrEvent(FieldVal119);
Script115.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
end;

procedure InitSmokeTestProgramOutputCanonicalPart9;
begin
Script115.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Script115.SetUrl(['compiled:' + LineEnding +
  'initialize=Script115_initialize' + LineEnding +
  'set_enabled=Script115_set_enabled' + LineEnding +
  'enabled=Script115_enabled' + LineEnding +
  'clockTrigger=Script115_clockTrigger']);
ProtoDeclare104.Node.FdChildren.Add(Script115);
X3D0.AddPrototype(ProtoDeclare104);
{ Test success: declarative statement createDeclarativeShapeTests() }
Group120 := TGroupNode.Create;
Group120.X3DName := 'DeclarativeGroupExample';
Shape121 := TShapeNode.Create;
MetadataString122 := TMetadataStringNode.Create;
MetadataString122.X3DName := 'findThisNameValue';
MetadataString122.X3DName := 'FindableMetadataStringTest';
MetadataString122.SetValue(['test case']);
Shape121.FdMetadata.Value := MetadataString122;
Appearance123 := TAppearanceNode.Create;
Appearance123.X3DName := 'DeclarativeAppearanceExample';
{ DeclarativeMaterialExample gets overridden by subsequently added MaterialModulator ProtoInstance }
ProtoInstance124 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare104);
ProtoInstance124.X3DName := 'MyMaterialModulator';
ProtoInstance124Inst := nil;
if ProtoInstance124 <> nil then
  try
    ProtoInstance124Inst := ProtoInstance124.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance124);
      ProtoInstance124Inst := nil;
    end;
  end;
if ProtoInstance124Inst <> nil then Appearance123.FdMaterial.Value := ProtoInstance124Inst;
Shape121.Appearance := Appearance123;
Cone125 := TConeNode.Create;
Cone125.Bottom := False;
Cone125.BottomRadius := 0.05;
Cone125.Height := 0.1;
Shape121.Geometry := Cone125;
Group120.FdChildren.Add(Shape121);
{ Test success: declarativeGroup.addChild() singleton pipeline method }
Group26.FdChildren.Add(Group120);
{ Test success: declarative statement addChild() }
{ Test success: x3dModel.findNodeByDEF(DeclarativeAppearanceExample) = <Appearance DEF='DeclarativeAppearanceExample'/> i.e. <Appearance DEF='DeclarativeAppearanceExample'> <!- - DeclarativeMaterialExample gets overridden by subsequently added MaterialModulator ProtoInstance - -> <ProtoInstance DEF='MyMaterialModulator' name='MaterialModulator' containerField='material'/> </Appearance> }
{ Test success: x3dModel.findElementByNameValue(findThisNameValue) = <MetadataString DEF='FindableMetadataStringTest' name='findThisNameValue' value='"test case"'/> }
{ Test success: x3dModel.findElementByNameValue("ArtDeco01Material", "ProtoDeclare") found }
{ Test success: x3dModel.findElementByNameValue("MaterialModulator", "ProtoDeclare") found }
{ Test success: x3dModel.findElementByNameValue("MaterialModulator", "ProtoInstance") found }
Group126 := TGroupNode.Create;
Group126.X3DName := 'TestFieldObjectsGroup';
{ testFieldObjects() results }
{ SFBool default=true, true=true, false=false, negate()=true }
{ MFBool default=, initial=true false true, negate()=false true false }
end;

procedure InitSmokeTestProgramOutputCanonicalPart10;
begin
{ SFFloat default=0.0, initial=1.0, setValue(2)=2.0, setValue(3.0f)=3.0, setValue(4.0)=4.0 }
{ MFFloat default=, initial=1 2 3, append(5)=1 2 3 5, inserts(3,4)(0,0)=0 1 2 3 4 5, append(6)=0 1 2 3 4 5 6, size()=7 }
{ ... get1Value[3]=3.0, remove[1]=0 2 3 4 5 6, set1Value(0,10)=10 2 3 4 5 6, multiply(2)=20 4 6 8 10 12, clear= }
{ SFVec3f default=0 0 0, initial=1 2 3, setValue=4 5 6, multiply(2)=8 10 12, normalize()=0.45584232 0.5698029 0.68376344, regex matches()=true }
{ regex test SFVec3f().matches("1 2 3")=true, regex test SFVec3f().matches("1 2 3 4")=false, regex test (SFRotationObject.matches("0 0 0 0")=true, failure detecting illegal (zero axis) rotation value }
Group26.FdChildren.Add(Group126);
Sound127 := TSoundNode.Create;
Sound127.Location := Vector3(0, 1.6, 0);
{ set sound-ellipsoid location height at 1.6m to match typical avatar height }
AudioClip128 := TAudioClipNode.Create;
AudioClip128.Description := 'chimes';
AudioClip128.SetUrl(['chimes.wav', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Sounds/AudioClip/chimes.wav']);
{ Scene example fragment from https://www.web3d.org/x3d/content/examples/ConformanceNist/Sounds/AudioClip/default.x3d }
Sound127.Source := AudioClip128;
Group26.FdChildren.Add(Sound127);
Sound129 := TSoundNode.Create;
Sound129.Location := Vector3(0, 1.6, 0);
{ set sound-ellipsoid location height at 1.6m to match typical avatar height }
MovieTexture130 := TMovieTextureNode.Create;
MovieTexture130.Description := 'mpgsys.mpg from ConformanceNist suite';
MovieTexture130.SetUrl(['mpgsys.mpg', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/MovieTexture/mpgsys.mpg']);
{ Scene example fragment from https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/MovieTexture/mpeg1-systems.x3d }
{ Expected containerField='source', allowed containerField values="texture" "source" "back" "bottom" "front" "left" "right" "top" "backTexture" "bottomTexture" "frontTexture" "leftTexture" "rightTexture" "topTexture" "watchList" }
Sound129.Source := MovieTexture130;
Group26.FdChildren.Add(Sound129);
{ Test success: AnchorObject.isNode()=true, siteAnchor.isNode()=true }
{ Test success: AnchorObject.isStatement()=false, siteAnchor.isStatement()=false }
{ Test success: ROUTEObject.isNode()=false, orbitPositionROUTE.isNode()=false }
{ Test success: ROUTEObject.isStatement()=true, orbitPositionROUTE.isStatement()=true }
{ Test success: CommentsBlock.isNode()=false, testComments.isNode()=false }
{ Test failure: CommentsBlock.isStatement()=true, testComments.isStatement()=true }
Shape131 := TShapeNode.Create;
Shape131.X3DName := 'ExtrusionShape';
{ ExampleExtrusion isCrossSectionClosed()=true, crossSection='[1.0, 1.0, 1.0, -1.0, -1.0, -1.0, -1.0, 1.0, 1.0, 1.0]' }
{ ExampleExtrusion isSpineClosed()=false, spine='[0.0, 0.0, 0.0, 0.0, 1.0, 0.0]' }
Appearance132 := TAppearanceNode.Create;
Appearance132.X3DName := 'TransparentAppearance';
Material133 := TMaterialNode.Create;
Material133.Transparency := 1;
Appearance132.Material := Material133;
end;

procedure InitSmokeTestProgramOutputCanonicalPart11;
begin
Shape131.Appearance := Appearance132;
Extrusion134 := TExtrusionNode.Create;
Extrusion134.X3DName := 'ExampleExtrusion';
Shape131.Geometry := Extrusion134;
Group26.FdChildren.Add(Shape131);
Group135 := TGroupNode.Create;
{ Test MFNode children array as an ordered list consisting of comments, statements, ProtoInstance and nodes }
ProtoDeclare136 := CreateEmptyPrototype('NewWorldInfo');
ProtoDeclare136.X3DName := 'NewWorldInfo';
FieldVal138 := TSFString.CreateUndefined(nil, False, 'description');
FieldDecl138 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl138.FieldOrEvent := FieldVal138;
FieldVal138.ParentInterfaceDeclaration := FieldDecl138;
ProtoDeclare136.InterfaceDeclarations.Add(FieldDecl138);
WorldInfo140 := TWorldInfoNode.Create;
ProtoDeclare136.Node.FdChildren.Add(WorldInfo140);
X3D0.AddPrototype(ProtoDeclare136);
ProtoInstance141 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare136);
ProtoInstance141.X3DName := 'Proto1';
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('description') <> nil) then (ProtoInstance141.Field('description') as TSFString).Value := 'testing 1 2 3';
ProtoInstance141Inst := nil;
if ProtoInstance141 <> nil then
  try
    ProtoInstance141Inst := ProtoInstance141.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance141);
      ProtoInstance141Inst := nil;
    end;
  end;
if ProtoInstance141Inst <> nil then Group135.FdChildren.Add(ProtoInstance141Inst);
Group143 := TGroupNode.Create;
Group143.X3DName := 'Node2';
{ intentionally empty }
Group135.FdChildren.Add(Group143);
ProtoInstance144 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare136);
ProtoInstance144.X3DName := 'Proto3';
ProtoInstance144Inst := nil;
if ProtoInstance144 <> nil then
  try
    ProtoInstance144Inst := ProtoInstance144.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance144);
      ProtoInstance144Inst := nil;
    end;
  end;
if ProtoInstance144Inst <> nil then Group135.FdChildren.Add(ProtoInstance144Inst);
Transform145 := TTransformNode.Create;
Transform145.X3DName := 'Node4';
{ intentionally empty }
Group135.FdChildren.Add(Transform145);
{ Test satisfactorily creates MFNode children array as an ordered list with mixed content }
Group26.FdChildren.Add(Group135);
ProtoDeclare146 := CreateEmptyPrototype('ShaderProto');
ProtoDeclare146.X3DName := 'ShaderProto';
ProgramShader148 := TProgramShaderNode.Create;
ProtoDeclare146.Node.FdChildren.Add(ProgramShader148);
end;

procedure InitSmokeTestProgramOutputCanonicalPart12;
begin
X3D0.AddPrototype(ProtoDeclare146);
Shape149 := TShapeNode.Create;
Appearance150 := TAppearanceNode.Create;
{ Test MFNode shaders array as an ordered list consisting of comments, ProtoInstance and nodes }
{ Test satisfactorily creates MFNode shaders array as an ordered list with mixed content }
ProgramShader151 := TProgramShaderNode.Create;
ProgramShader151.X3DName := 'TestShader1';
ShaderProgram152 := TShaderProgramNode.Create;
ShaderProgram152.X3DName := 'TestShader2';
ProgramShader151.FdPrograms.Add(ShaderProgram152);
Appearance150.FdShaders.Add(ProgramShader151);
ProtoInstance153 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare146);
ProtoInstance153.X3DName := 'TestShader3';
ProtoInstance153Inst := nil;
if ProtoInstance153 <> nil then
  try
    ProtoInstance153Inst := ProtoInstance153.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance153);
      ProtoInstance153Inst := nil;
    end;
  end;
if ProtoInstance153Inst <> nil then Appearance150.FdShaders.Add(ProtoInstance153Inst);
ComposedShader154 := TComposedShaderNode.Create;
ComposedShader154.X3DName := 'TestShader4';
ShaderPart155 := TShaderPartNode.Create;
ShaderPart155.X3DName := 'TestShader5';
ShaderPart155.ShaderType := stVertex;
ComposedShader154.FdParts.Add(ShaderPart155);
Appearance150.FdShaders.Add(ComposedShader154);
Shape149.Appearance := Appearance150;
Group26.FdChildren.Add(Shape149);
X3D0.AddChildren([Group26]);
end;

function CreateSmokeTestProgramOutputCanonical: TX3DRootNode;
var
  Binder: TSmokeTestProgramOutputCanonicalScriptBinder;
  _i: Integer;
begin
  EnableBlockingDownloads := True;
  for _i := 0 to High(CompiledScript70List) do
    FreeAndNil(CompiledScript70List[_i]);
  SetLength(CompiledScript70List, 0);
  for _i := 0 to High(CompiledScript115List) do
    FreeAndNil(CompiledScript115List[_i]);
  SetLength(CompiledScript115List, 0);
  InitSmokeTestProgramOutputCanonicalPart0;
  InitSmokeTestProgramOutputCanonicalPart1;
  InitSmokeTestProgramOutputCanonicalPart2;
  InitSmokeTestProgramOutputCanonicalPart3;
  InitSmokeTestProgramOutputCanonicalPart4;
  InitSmokeTestProgramOutputCanonicalPart5;
  InitSmokeTestProgramOutputCanonicalPart6;
  InitSmokeTestProgramOutputCanonicalPart7;
  InitSmokeTestProgramOutputCanonicalPart8;
  InitSmokeTestProgramOutputCanonicalPart9;
  InitSmokeTestProgramOutputCanonicalPart10;
  InitSmokeTestProgramOutputCanonicalPart11;
  InitSmokeTestProgramOutputCanonicalPart12;
  Binder := TSmokeTestProgramOutputCanonicalScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterSmokeTestProgramOutputCanonicalScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript70List) do
  begin
    CompiledScript70List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript115List) do
  begin
    CompiledScript115List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript115List[_i].Initialized) then
      CompiledScript115List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachSmokeTestProgramOutputCanonicalScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript70List) do
  begin
    CompiledScript70List[_i].Detach;
    FreeAndNil(CompiledScript70List[_i]);
  end;
  SetLength(CompiledScript70List, 0);
  for _i := 0 to High(CompiledScript115List) do
  begin
    CompiledScript115List[_i].Detach;
    FreeAndNil(CompiledScript115List[_i]);
  end;
  SetLength(CompiledScript115List, 0);
end;

procedure UpdateSmokeTestProgramOutputCanonicalScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript70List) do
    CompiledScript70List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript115List) do
    CompiledScript115List[_i].Update(SecondsPassed);
end;

function HandleKeySmokeTestProgramOutputCanonicalScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript70List) > 0 do
  begin
    FreeAndNil(CompiledScript70List[High(CompiledScript70List)]);
    SetLength(CompiledScript70List, Length(CompiledScript70List) - 1);
  end;
  while Length(CompiledScript115List) > 0 do
  begin
    FreeAndNil(CompiledScript115List[High(CompiledScript115List)]);
    SetLength(CompiledScript115List, Length(CompiledScript115List) - 1);
  end;
end.
