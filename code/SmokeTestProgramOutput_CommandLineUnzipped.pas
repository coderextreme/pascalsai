unit SmokeTestProgramOutput_CommandLineUnzipped;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateSmokeTestProgramOutput_CommandLineUnzipped: TX3DRootNode;
procedure RegisterSmokeTestProgramOutput_CommandLineUnzippedScripts(const Scene: TCastleSceneCore);
procedure DetachSmokeTestProgramOutput_CommandLineUnzippedScripts;
procedure UpdateSmokeTestProgramOutput_CommandLineUnzippedScripts(const SecondsPassed: Single);
function HandleKeySmokeTestProgramOutput_CommandLineUnzippedScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript77Script_JsTimerKind = (TScript77Script_tkSayLater, TScript77Script_tkDelayedBeep, TScript77Script_tkGeneric);
  TScript77Script_JsTimer = record
    Id: Integer;
    Kind: TScript77Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript77Script_JsTimerArray = array of TScript77Script_JsTimer;
  TScript77Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript77Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript77Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript77Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript77Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript77Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript77Script_MFVec3Array = array of TVector3;
  TScript77Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FcolorsOutput: TScript77Script_MFVec3Array;
    FEvent_colorsOutput: TX3DEvent;
    FBack_colorsOutput: TMFColor;
    FDirty_colorsOutput: Boolean;
    FMasterGain: Single;
    FTimers: TScript77Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript77Script_JsBeepEvent;
    FOnSpeak: TScript77Script_JsSpeechEvent;
    FOnStopSpeech: TScript77Script_JsStopSpeechEvent;
    FOnSaveText: TScript77Script_JsSaveTextEvent;
    FOnApplyImport: TScript77Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript77Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript77Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript77Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript77Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript77Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript77Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript77Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure ColorInput(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript121Script_JsTimerKind = (TScript121Script_tkSayLater, TScript121Script_tkDelayedBeep, TScript121Script_tkGeneric);
  TScript121Script_JsTimer = record
    Id: Integer;
    Kind: TScript121Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript121Script_JsTimerArray = array of TScript121Script_JsTimer;
  TScript121Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript121Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript121Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript121Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript121Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript121Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript121Script = class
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
    FTimers: TScript121Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript121Script_JsBeepEvent;
    FOnSpeak: TScript121Script_JsSpeechEvent;
    FOnStopSpeech: TScript121Script_JsStopSpeechEvent;
    FOnSaveText: TScript121Script_JsSaveTextEvent;
    FOnApplyImport: TScript121Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript121Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_enabled: TSFBool = nil; const AField_diffuseColor: TSFColor = nil; const AEvent_newColor: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript121Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript121Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript121Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript121Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript121Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript121Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure ClockTrigger(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript190Script_JsTimerKind = (TScript190Script_tkSayLater, TScript190Script_tkDelayedBeep, TScript190Script_tkGeneric);
  TScript190Script_JsTimer = record
    Id: Integer;
    Kind: TScript190Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript190Script_JsTimerArray = array of TScript190Script_JsTimer;
  TScript190Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript190Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript190Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript190Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript190Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript190Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript190Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FMasterGain: Single;
    FTimers: TScript190Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript190Script_JsBeepEvent;
    FOnSpeak: TScript190Script_JsSpeechEvent;
    FOnStopSpeech: TScript190Script_JsStopSpeechEvent;
    FOnSaveText: TScript190Script_JsSaveTextEvent;
    FOnApplyImport: TScript190Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript190Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript190Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript190Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript190Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript190Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript190Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript190Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
  end;

  TSmokeTestProgramOutput_CommandLineUnzippedScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group32: TGroupNode;
  ViewpointGroup33: TViewpointGroupNode;
  Viewpoint34: TViewpointNode;
  NavigationInfo35: TNavigationInfoNode;
  Viewpoint36: TViewpointNode;
  NavigationInfo37: TNavigationInfoNode;
  WorldInfo38: TWorldInfoNode;
  MetadataString41: TMetadataStringNode;
  LayerSet42: TLayerSetNode;
  Transform43: TTransformNode;
  Anchor44: TAnchorNode;
  Shape45: TShapeNode;
  Appearance46: TAppearanceNode;
  Material47: TMaterialNode;
  ImageTexture48: TImageTextureNode;
  Box49: TBoxNode;
  Shape50: TShapeNode;
  Appearance51: TAppearanceNode;
  Material52: TMaterialNode;
  IndexedLineSet53: TIndexedLineSetNode;
  Coordinate54: TCoordinateNode;
  PositionInterpolator55: TPositionInterpolatorNode;
  TimeSensor56: TTimeSensorNode;
  Transform59: TTransformNode;
  Shape60: TShapeNode;
  Appearance61: TAppearanceNode;
  Text63: TTextNode;
  MetadataSet64: TMetadataSetNode;
  MetadataString65: TMetadataStringNode;
  MetadataString66: TMetadataStringNode;
  FontStyle67: TFontStyleNode;
  Collision68: TCollisionNode;
  Shape69: TShapeNode;
  Text70: TTextNode;
  OrientationInterpolator71: TOrientationInterpolatorNode;
  TimeSensor72: TTimeSensorNode;
  Group75: TGroupNode;
  Background76: TBackgroundNode;
  Script77: TScriptNode;
  FieldVal78: TX3DEvent;
  FieldVal79: TX3DEvent;
  CompiledScript77List: array of TScript77Script;
  ColorInterpolator80: TColorInterpolatorNode;
  TimeSensor81: TTimeSensorNode;
  ProtoDeclare85: TX3DPrototype;
  FieldDecl87: TX3DInterfaceDeclaration;
  FieldVal87: TSFString;
  FieldDecl88: TX3DInterfaceDeclaration;
  FieldVal88: TSFBool;
  Material90: TMaterialNode;
  TouchSensor91: TTouchSensorNode;
  X3DExternalPrototype92: TX3DExternalPrototype;
  FieldDecl93: TX3DInterfaceDeclaration;
  FieldVal93: TSFString;
  Shape94: TShapeNode;
  Appearance95: TAppearanceNode;
  ProtoInstance96: TX3DPrototypeNode;
  ProtoInstance96Inst: TX3DNode;
  Sphere98: TSphereNode;
  Shape99: TShapeNode;
  Appearance100: TAppearanceNode;
  ProtoInstance101: TX3DPrototypeNode;
  ProtoInstance101Inst: TX3DNode;
  Cone102: TConeNode;
  Shape103: TShapeNode;
  Appearance104: TAppearanceNode;
  Cylinder106: TCylinderNode;
  Inline107: TInlineNode;
  Import108: TX3DImport;
  ProtoDeclare110: TX3DPrototype;
  FieldDecl112: TX3DInterfaceDeclaration;
  FieldVal112: TSFBool;
  FieldDecl113: TX3DInterfaceDeclaration;
  FieldVal113: TSFColor;
  FieldDecl114: TX3DInterfaceDeclaration;
  FieldVal114: TSFColor;
  FieldDecl115: TX3DInterfaceDeclaration;
  FieldVal115: TSFColor;
  FieldDecl116: TX3DInterfaceDeclaration;
  FieldVal116: TSFFloat;
  FieldDecl117: TX3DInterfaceDeclaration;
  FieldVal117: TSFFloat;
  FieldDecl118: TX3DInterfaceDeclaration;
  FieldVal118: TSFFloat;
  Material120: TMaterialNode;
  Script121: TScriptNode;
  FieldVal122: TSFBool;
  FieldVal123: TSFColor;
  FieldVal124: TX3DEvent;
  FieldVal125: TX3DEvent;
  CompiledScript121List: array of TScript121Script;
  Group126: TGroupNode;
  Shape127: TShapeNode;
  MetadataString128: TMetadataStringNode;
  Appearance129: TAppearanceNode;
  ProtoInstance130: TX3DPrototypeNode;
  ProtoInstance130Inst: TX3DNode;
  Cone131: TConeNode;
  Group132: TGroupNode;
  Sound133: TSoundNode;
  AudioClip134: TAudioClipNode;
  Sound135: TSoundNode;
  MovieTexture136: TMovieTextureNode;
  Shape137: TShapeNode;
  Appearance138: TAppearanceNode;
  Material139: TMaterialNode;
  Extrusion140: TExtrusionNode;
  Group141: TGroupNode;
  ProtoDeclare142: TX3DPrototype;
  FieldDecl144: TX3DInterfaceDeclaration;
  FieldVal144: TSFString;
  WorldInfo146: TWorldInfoNode;
  ProtoInstance147: TX3DPrototypeNode;
  ProtoInstance147Inst: TX3DNode;
  Group149: TGroupNode;
  ProtoInstance150: TX3DPrototypeNode;
  ProtoInstance150Inst: TX3DNode;
  Transform151: TTransformNode;
  ProtoDeclare152: TX3DPrototype;
  ProgramShader154: TProgramShaderNode;
  Shape155: TShapeNode;
  Appearance156: TAppearanceNode;
  ProgramShader157: TProgramShaderNode;
  ShaderProgram158: TShaderProgramNode;
  ProtoInstance159: TX3DPrototypeNode;
  ProtoInstance159Inst: TX3DNode;
  ComposedShader160: TComposedShaderNode;
  ShaderPart161: TShaderPartNode;
  Transform162: TTransformNode;
  CADLayer163: TCADLayerNode;
  CADAssembly164: TCADAssemblyNode;
  CADPart165: TCADPartNode;
  CADFace166: TCADFaceNode;
  EspduTransform167: TEspduTransformNode;
  ReceiverPdu168: TReceiverPduNode;
  SignalPdu169: TSignalPduNode;
  TransmitterPdu170: TTransmitterPduNode;
  DISEntityManager171: TDISEntityManagerNode;
  DISEntityTypeMapping172: TDISEntityTypeMappingNode;
  EspduTransform173: TEspduTransformNode;
  WorldInfo174: TWorldInfoNode;
  ReceiverPdu175: TReceiverPduNode;
  SignalPdu176: TSignalPduNode;
  TransmitterPdu177: TTransmitterPduNode;
  DISEntityManager178: TDISEntityManagerNode;
  DISEntityTypeMapping179: TDISEntityTypeMappingNode;
  LoadSensor180: TLoadSensorNode;
  DISEntityTypeMapping183: TDISEntityTypeMappingNode;
  GeoMetadata184: TGeoMetadataNode;
  AudioClip185: TAudioClipNode;
  ImageCubeMapTexture186: TImageCubeMapTextureNode;
  ImageTexture3D187: TImageTexture3DNode;
  ImageTexture188: TImageTextureNode;
  MovieTexture189: TMovieTextureNode;
  Script190: TScriptNode;
  CompiledScript190List: array of TScript190Script;
  PackagedShader191: TPackagedShaderNode;
  ShaderPart192: TShaderPartNode;
  ShaderProgram193: TShaderProgramNode;
  OrthoViewpoint194: TOrthoViewpointNode;

constructor TScript77Script.Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent = nil);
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

class function TScript77Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript77Script;
begin
  Result := TScript77Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('colorsOutput'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript77Script.Destroy;
begin
  FreeAndNil(FBack_colorsOutput);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript77Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript77Script.FlushOutputs(const Time: TX3DTime);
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

function TScript77Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript77Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript77Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript77Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript77Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript77Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript77Script.JsSpeechCancel;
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

function TScript77Script.JsSetTimeout(const AKind: TScript77Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript77Script.JsClearTimeout(const AId: Integer);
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

function TScript77Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript77Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript77Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript77Script.Consume(const E: String);
begin
end;

procedure TScript77Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript77Script_JsTimer;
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
      TScript77Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript77Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript77Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'colorInput', {$ifdef FPC}@{$endif}ColorInput);
end;

procedure TScript77Script.ColorInput(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript77Script_MFVec3Array;
begin
  if not (Value is TSFColor) then Exit;
  SetLength(_mf0, 1);
  _mf0[0] := (TSFColor(Value)).Value;
  FcolorsOutput := _mf0;
  FDirty_colorsOutput := True;
  FlushOutputs(Time);
end;

constructor TScript121Script.Create(const AHandlerPrefix: String; const AField_enabled: TSFBool = nil; const AField_diffuseColor: TSFColor = nil; const AEvent_newColor: TX3DEvent = nil);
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

class function TScript121Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript121Script;
begin
  Result := TScript121Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('diffuseColor') as TSFColor, AScriptNode.AnyEvent('newColor'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript121Script.Destroy;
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

procedure TScript121Script.Detach;
begin
  FScriptNode := nil;
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript121Script.FlushOutputs(const Time: TX3DTime);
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

function TScript121Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript121Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript121Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript121Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript121Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript121Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript121Script.JsSpeechCancel;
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

function TScript121Script.JsSetTimeout(const AKind: TScript121Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript121Script.JsClearTimeout(const AId: Integer);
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

function TScript121Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript121Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript121Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript121Script.Consume(const E: String);
begin
end;

procedure TScript121Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript121Script_JsTimer;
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
      TScript121Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript121Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript121Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript121Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'clockTrigger', {$ifdef FPC}@{$endif}ClockTrigger);
end;

procedure TScript121Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FnewColor := FdiffuseColor;
  FDirty_newColor := True;
  FlushOutputs(Time);
end;

procedure TScript121Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript121Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_enabled then Exit;
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  if not (Value is TSFBool) then Exit;
  Fenabled := (TSFBool(Value)).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript121Script.ClockTrigger(Value: TX3DField; const Time: TX3DTime);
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

constructor TScript190Script.Create(const AHandlerPrefix: String);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
end;

class function TScript190Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript190Script;
begin
  Result := TScript190Script.Create(AHandlerPrefix);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript190Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript190Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript190Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript190Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript190Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript190Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript190Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript190Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript190Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript190Script.JsSpeechCancel;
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

function TScript190Script.JsSetTimeout(const AKind: TScript190Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript190Script.JsClearTimeout(const AId: Integer);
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

function TScript190Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript190Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript190Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript190Script.Consume(const E: String);
begin
end;

procedure TScript190Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript190Script_JsTimer;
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
      TScript190Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript190Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript190Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
end;

procedure TSmokeTestProgramOutput_CommandLineUnzippedScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script77_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript77List);
    Prefix := 'Script77_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'colorInput=' + Prefix + 'colorInput']);
    SetLength(CompiledScript77List, Idx + 1);
    CompiledScript77List[Idx] := TScript77Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script121_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript121List);
    Prefix := 'Script121_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'clockTrigger=' + Prefix + 'clockTrigger']);
    SetLength(CompiledScript121List, Idx + 1);
    CompiledScript121List[Idx] := TScript121Script.CreateForNode(S, Prefix);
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

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
{ X3D model top-level comment }
{ comment #1 }
{ comment #2 }
{ comment #3 }
{ comment #4 }
X3D0.Components['Navigation'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CADGeometry'] := 2;
X3D0.Components['DIS'] := 2;
X3D0.Components['HAnim'] := 1;
X3D0.Components['Grouping'] := 1;
X3D0.Components['Layering'] := 1;
X3D0.Meta['title'] := 'SmokeTestProgramOutput.x3d';
X3D0.Meta['info'] := 'continued development and testing in progress';
X3D0.Meta['description'] := 'Example SmokeTestProgram creates an X3D model using the X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['reference'] := 'https://www.web3d.org/specifications/java/X3DJSAIL.html';
X3D0.Meta['generator'] := 'SmokeTestProgramOutput.java';
X3D0.Meta['created'] := '6 September 2016';
X3D0.Meta['modified'] := '31 October 2026';
X3D0.Meta['generator'] := 'X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['generator'] := 'https://www.web3d.org/specifications/java/examples/SmokeTestProgram.java';
X3D0.Meta['generator'] := 'Netbeans https://www.netbeans.org';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['reference'] := 'https://sourceforge.net/p/x3d/code/HEAD/tree/www.web3d.org/x3d/stylesheets/java/examples/SmokeTestProgramOutput.x3d';
X3D0.Meta['reference'] := 'Console output, ClassicVRML encoding, VRML97 encoding and pretty-print documentation:';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.txt';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.x3dv';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.wrl';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.html';
X3D0.Meta['reference'] := 'https://savage.nps.edu/X3dValidator?url=https://www.web3d.org/specifications/java/examples/SmokeTestProgramOutput.x3d';
X3D0.Meta['identifier'] := 'https://www.web3d.org/specifications/java/examples/SmokeTestProgramOutput.x3d';
X3D0.Meta['license'] := '../license.html';
Group32 := TGroupNode.Create;
ViewpointGroup33 := TViewpointGroupNode.Create;
ViewpointGroup33.Description := 'Available viewpoints';
Viewpoint34 := TViewpointNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart1;
begin
Viewpoint34.X3DName := 'DefaultView';
Viewpoint34.Description := 'Hello X3DJSAIL';
NavigationInfo35 := TNavigationInfoNode.Create;
NavigationInfo35.X3DName := 'ViewpointChildNavigationInfo';
Viewpoint34.NavigationInfo := NavigationInfo35;
ViewpointGroup33.FdChildren.Add(Viewpoint34);
Viewpoint36 := TViewpointNode.Create;
Viewpoint36.X3DName := 'TopDownView';
Viewpoint36.Description := 'top-down view from above';
Viewpoint36.Orientation := Vector4(1, 0, 0, -1.5708);
Viewpoint36.Position := Vector3(0, 100, 0);
ViewpointGroup33.FdChildren.Add(Viewpoint36);
Group32.FdChildren.Add(ViewpointGroup33);
NavigationInfo37 := TNavigationInfoNode.Create;
NavigationInfo37.SetType(['EXAMINE', 'FLY', 'ANY']);
Group32.FdChildren.Add(NavigationInfo37);
WorldInfo38 := TWorldInfoNode.Create;
WorldInfo38.X3DName := 'WorldInfoDEF';
WorldInfo38.Title := 'SmokeTestProgram produced by X3D Java SAI Library (X3DJSAIL)';
Group32.FdChildren.Add(WorldInfo38);
Group32.FdChildren.Add(WorldInfo38);
Group32.FdChildren.Add(WorldInfo38);
MetadataString41 := TMetadataStringNode.Create;
MetadataString41.X3DName := 'test';
MetadataString41.X3DName := 'scene.addChildMetadata';
MetadataString41.SetValue(['Top-level root Metadata node beneath Scene needs to be one of ''-children'' in JSON encoding']);
Group32.FdMetadata.Value := MetadataString41;
LayerSet42 := TLayerSetNode.Create;
LayerSet42.X3DName := 'scene.addChildLayerSetTest';
X3D0.FdChildren.Add(LayerSet42);
Transform43 := TTransformNode.Create;
Transform43.X3DName := 'LogoGeometryTransform';
Transform43.Translation := Vector3(0, 1.5, 0);
Anchor44 := TAnchorNode.Create;
Anchor44.X3DName := 'siteAnchor';
Anchor44.Description := 'select for X3D Java SAI Library (X3DJSAIL) description';
Anchor44.SetUrl(['../X3DJSAIL.html', 'https://www.web3d.org/specifications/java/X3DJSAIL.html']);
Shape45 := TShapeNode.Create;
Shape45.X3DName := 'BoxShape';
Appearance46 := TAppearanceNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart2;
begin
Material47 := TMaterialNode.Create;
Material47.X3DName := 'GreenMaterial';
Material47.DiffuseColor := Vector3(0, 1, 1);
Material47.EmissiveColor := Vector3(0.8, 0, 0);
Material47.Transparency := 0.1;
Appearance46.Material := Material47;
ImageTexture48 := TImageTextureNode.Create;
ImageTexture48.SetUrl(['images/X3dJavaSceneAccessInterfaceSaiLibrary.png', 'https://www.web3d.org/specifications/java/examples/images/X3dJavaSceneAccessInterfaceSaiLibrary.png']);
Appearance46.Texture := ImageTexture48;
Shape45.Appearance := Appearance46;
Box49 := TBoxNode.Create;
Box49.X3DName := 'test-NMTOKEN_regex.0123456789';
Shape45.Geometry := Box49;
Anchor44.FdChildren.Add(Shape45);
Transform43.FdChildren.Add(Anchor44);
Group32.FdChildren.Add(Transform43);
Shape50 := TShapeNode.Create;
Shape50.X3DName := 'LineShape';
Appearance51 := TAppearanceNode.Create;
Material52 := TMaterialNode.Create;
Material52.EmissiveColor := Vector3(0.6, 0.1961, 0.8);
Appearance51.Material := Material52;
Shape50.Appearance := Appearance51;
IndexedLineSet53 := TIndexedLineSetNode.Create;
IndexedLineSet53.SetCoordIndex([0, 1, 2, 3, 4, 0]);
{ Coordinate 3-tuple point count: 6 }
Coordinate54 := TCoordinateNode.Create;
Coordinate54.SetPoint([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
IndexedLineSet53.Coord := Coordinate54;
AddLinePickGeometry(Group32, IndexedLineSet53);
Shape50.Geometry := IndexedLineSet53;
Group32.FdChildren.Add(Shape50);
PositionInterpolator55 := TPositionInterpolatorNode.Create;
PositionInterpolator55.X3DName := 'BoxPathAnimator';
PositionInterpolator55.SetKey([0, 0.125, 0.375, 0.625, 0.875, 1]);
PositionInterpolator55.SetKeyValue([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
Group32.FdChildren.Add(PositionInterpolator55);
TimeSensor56 := TTimeSensorNode.Create;
TimeSensor56.X3DName := 'OrbitClock';
TimeSensor56.CycleInterval := 8;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart3;
begin
TimeSensor56.Loop := True;
Group32.FdChildren.Add(TimeSensor56);
{ ROUTE OrbitClock.fraction_changed TO BoxPathAnimator.set_fraction }
SafeAddRoute(Group32, TimeSensor56.AnyEvent('fraction_changed', False), PositionInterpolator55.EventSet_fraction);
{ ROUTE BoxPathAnimator.value_changed TO LogoGeometryTransform.set_translation }
SafeAddRoute(Group32, PositionInterpolator55.AnyEvent('value_changed', False), Transform43.AnyEvent('set_translation', False));
Transform59 := TTransformNode.Create;
Transform59.X3DName := 'TextTransform';
Transform59.Translation := Vector3(0, -1.5, 0);
Shape60 := TShapeNode.Create;
Appearance61 := TAppearanceNode.Create;
Appearance61.Material := Material47;
Shape60.Appearance := Appearance61;
Text63 := TTextNode.Create;
Text63.SetText(['X3D Java', 'SAI Library', 'X3DJSAIL']);
{ Comment example A, plain quotation marks: He said, "Immel did it!" }
{ Comment example B, XML character entities: He said, &quot;Immel did it!&quot; }
MetadataSet64 := TMetadataSetNode.Create;
MetadataSet64.X3DName := 'EscapedQuotationMarksMetadataSet';
MetadataString65 := TMetadataStringNode.Create;
MetadataString65.X3DName := 'quotesTestC';
MetadataString65.SetValue(['MFString example C, backslash-escaped quotes: He said, "Immel did it!"']);
MetadataSet64.FdValue.Add(MetadataString65);
MetadataString66 := TMetadataStringNode.Create;
MetadataString66.X3DName := 'extraChildTest';
MetadataString66.SetValue(['checks MetadataSet addValue() method']);
MetadataSet64.FdValue.Add(MetadataString66);
Text63.FdMetadata.Value := MetadataSet64;
FontStyle67 := TFontStyleNode.Create;
FontStyle67.Justify := fjMiddle;
FontStyle67.JustifyMinor := fjMiddle;
Text63.FontStyle := FontStyle67;
Shape60.Geometry := Text63;
Transform59.FdChildren.Add(Shape60);
Collision68 := TCollisionNode.Create;
{ test containerField='proxy' }
Shape69 := TShapeNode.Create;
Shape69.X3DName := 'ProxyShape';
{ alternative XML encoding: Text string='"One, Two, Comment" "" "He said, \&quot;Immel did it!\&quot;"' }
{ alternative XML encoding: Text string='"One, Two, Comment" "" "He said, \&quot;Immel did it!\&quot;" ""' }
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart4;
begin
(* alternative Java source: .setString(new String [] {"One, Two, Comment", "", "He said, \""Immel did it!\"""}) *)
{ reference: https://www.web3d.org/x3d/content/examples/Basic/X3dSpecifications/StringArrayEncodingExamplesIndex.html }
Text70 := TTextNode.Create;
Text70.SetText(['One, Two, Text', 'He said, "Immel did it!" ""']);
Shape69.Geometry := Text70;
Collision68.Proxy := Shape69;
Transform59.FdChildren.Add(Collision68);
{ It's a beautiful world }
{ ... for you! }
{ https://en.wikipedia.org/wiki/Beautiful_World_(Devo_song) }
Group32.FdChildren.Add(Transform59);
{ repeatedly spin 180 degrees as a readable special effect }
OrientationInterpolator71 := TOrientationInterpolatorNode.Create;
OrientationInterpolator71.X3DName := 'SpinInterpolator';
OrientationInterpolator71.SetKey([0, 0.5, 1]);
OrientationInterpolator71.SetKeyValue([Vector4(0, 1, 0, 4.7124), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 1.5708)]);
Group32.FdChildren.Add(OrientationInterpolator71);
TimeSensor72 := TTimeSensorNode.Create;
TimeSensor72.X3DName := 'SpinClock';
TimeSensor72.CycleInterval := 5;
TimeSensor72.Loop := True;
Group32.FdChildren.Add(TimeSensor72);
{ ROUTE SpinClock.fraction_changed TO SpinInterpolator.set_fraction }
SafeAddRoute(Group32, TimeSensor72.AnyEvent('fraction_changed', False), OrientationInterpolator71.EventSet_fraction);
{ ROUTE SpinInterpolator.value_changed TO TextTransform.rotation }
SafeAddRoute(Group32, OrientationInterpolator71.AnyEvent('value_changed', False), Transform59.FdRotation.EventIn);
Group75 := TGroupNode.Create;
Group75.X3DName := 'BackgroundGroup';
Background76 := TBackgroundNode.Create;
Background76.X3DName := 'GradualBackground';
Group75.FdChildren.Add(Background76);
Script77 := TScriptNode.Create;
Script77.X3DName := 'colorTypeConversionScript';
FieldVal78 := TSFColor.CreateEvent(Script77, 'colorInput', True);
Script77.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TMFColor.CreateEvent(Script77, 'colorsOutput', False);
Script77.AddCustomFieldOrEvent(FieldVal79);
Script77.SetUrl(['compiled:' + LineEnding +
  'colorInput=Script77_colorInput']);
Group75.FdChildren.Add(Script77);
ColorInterpolator80 := TColorInterpolatorNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart5;
begin
ColorInterpolator80.X3DName := 'ColorAnimator';
ColorInterpolator80.SetKey([0, 0.5, 1]);
ColorInterpolator80.SetKeyValue([Vector3(0.9412, 1, 1), Vector3(0.2941, 0, 0.5098), Vector3(0.9412, 1, 1)]);
{ AZURE to INDIGO and back again }
Group75.FdChildren.Add(ColorInterpolator80);
TimeSensor81 := TTimeSensorNode.Create;
TimeSensor81.X3DName := 'ColorClock';
TimeSensor81.CycleInterval := 60;
TimeSensor81.Loop := True;
Group75.FdChildren.Add(TimeSensor81);
{ ROUTE colorTypeConversionScript.colorsOutput TO GradualBackground.skyColor }
SafeAddRoute(Group75, FieldVal79, Background76.FdSkyColor.EventIn);
{ ROUTE ColorAnimator.value_changed TO colorTypeConversionScript.colorInput }
SafeAddRoute(Group75, ColorInterpolator80.AnyEvent('value_changed', False), FieldVal78);
{ ROUTE ColorClock.fraction_changed TO ColorAnimator.set_fraction }
SafeAddRoute(Group75, TimeSensor81.AnyEvent('fraction_changed', False), ColorInterpolator80.EventSet_fraction);
Group32.FdChildren.Add(Group75);
ProtoDeclare85 := CreateEmptyPrototype('ArtDeco01');
ProtoDeclare85.X3DName := 'ArtDeco01';
FieldVal87 := TSFString.Create(nil, True, 'description', 'ArtDeco01Material prototype is a Material node');
FieldDecl87 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl87.FieldOrEvent := FieldVal87;
FieldVal87.ParentInterfaceDeclaration := FieldDecl87;
ProtoDeclare85.InterfaceDeclarations.Add(FieldDecl87);
FieldVal88 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl88 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl88.FieldOrEvent := FieldVal88;
FieldVal88.ParentInterfaceDeclaration := FieldDecl88;
ProtoDeclare85.InterfaceDeclarations.Add(FieldDecl88);
{ Initial node of ProtoBody determines prototype node type }
Material90 := TMaterialNode.Create;
Material90.AmbientIntensity := 0.25;
Material90.DiffuseColor := Vector3(0.2824, 0.0852, 0.1345);
Material90.Shininess := 0.1273;
Material90.SpecularColor := Vector3(0.2763, 0.1143, 0.1399);
ProtoDeclare85.Node.FdChildren.Add(Material90);
{ [SmokeTestProgram diagnostic] should be connected to scene graph: artDeco01ProtoDeclare.getNodeType()="Material" }
{ presence of follow-on TouchSensor shows that additional nodes are allowed in ProtoBody after initial node, regardless of node types }
TouchSensor91 := TTouchSensorNode.Create;
TouchSensor91.Description := 'within ProtoBody';
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart6;
begin
TouchSensor91.FieldOrEvent('description', True).IsClauseNamesAdd('description');
TouchSensor91.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
ProtoDeclare85.Node.FdChildren.Add(TouchSensor91);
X3D0.AddPrototype(ProtoDeclare85);
X3DExternalPrototype92 := TX3DExternalPrototype.Create;
X3DExternalPrototype92.X3DName := 'ArtDeco02';
X3DExternalPrototype92.UrlList.Send(['https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3d#ArtDeco02', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3dv#ArtDeco02']);
{ [SmokeTestProgram diagnostic] artDeco02ExternProtoDeclare.getNodeType()="ERROR_UNKNOWN_EXTERNPROTODECLARE_NODE_TYPE: ExternProtoDeclare name='ArtDeco02' type cannot be remotely accessed at run time. TODO X3DJSAIL needs to add further capability that retrieves the ExternProtoDeclare file." }
FieldVal93 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl93 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl93.FieldOrEvent := FieldVal93;
FieldVal93.ParentInterfaceDeclaration := FieldDecl93;
X3DExternalPrototype92.InterfaceDeclarations.Add(FieldDecl93);
if X3D0.BaseUrl <> '' then X3DExternalPrototype92.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype92.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype92.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype92);
{ Tested ArtDeco01ProtoInstance, ArtDeco02ProtoInstance for improper node type when ProtoInstance is added in wrong place }
Shape94 := TShapeNode.Create;
Shape94.X3DName := 'TestShape1';
Appearance95 := TAppearanceNode.Create;
Appearance95.X3DName := 'TestAppearance1';
{ ArtDeco01Material prototype goes here... }
ProtoInstance96 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare85);
{ [SmokeTestProgram diagnostic] ArtDeco01ProtoInstance.getNodeType()="Material" }
if (ProtoInstance96 <> nil) and (ProtoInstance96.Field('description') <> nil) then (ProtoInstance96.Field('description') as TSFString).Value := 'ArtDeco01Material can substitute for a Material node';
ProtoInstance96Inst := nil;
if ProtoInstance96 <> nil then
  try
    ProtoInstance96Inst := ProtoInstance96.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance96);
      ProtoInstance96Inst := nil;
    end;
  end;
if ProtoInstance96Inst <> nil then Appearance95.FdMaterial.Value := ProtoInstance96Inst;
Shape94.Appearance := Appearance95;
Sphere98 := TSphereNode.Create;
Sphere98.Radius := 0.001;
Shape94.Geometry := Sphere98;
Group32.FdChildren.Add(Shape94);
Shape99 := TShapeNode.Create;
Shape99.X3DName := 'TestShape2';
Appearance100 := TAppearanceNode.Create;
Appearance100.X3DName := 'TestAppearance2';
{ ArtDeco02Material ProtoInstance goes here... }
ProtoInstance101 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype92);
ProtoInstance101.X3DName := 'ArtDeco02MaterialDEF';
{ [SmokeTestProgram diagnostic] ArtDeco02ProtoInstance.getNodeType()="ERROR_UNKNOWN_EXTERNPROTODECLARE_NODE_TYPE: ExternProtoDeclare name='ArtDeco02' type cannot be remotely accessed at run time. TODO X3DJSAIL needs to add further capability that retrieves the ExternProtoDeclare file." }
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart7;
begin
ProtoInstance101Inst := nil;
if ProtoInstance101 <> nil then
  try
    ProtoInstance101Inst := ProtoInstance101.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance101);
      ProtoInstance101Inst := nil;
    end;
  end;
if ProtoInstance101Inst <> nil then Appearance100.FdMaterial.Value := ProtoInstance101Inst;
Shape99.Appearance := Appearance100;
Cone102 := TConeNode.Create;
Cone102.BottomRadius := 0.001;
Cone102.Height := 0.001;
Shape99.Geometry := Cone102;
Group32.FdChildren.Add(Shape99);
Shape103 := TShapeNode.Create;
Shape103.X3DName := 'TestShape3';
Appearance104 := TAppearanceNode.Create;
Appearance104.X3DName := 'TestAppearance3';
{ ArtDeco02Material ProtoInstance USE goes here. Note that name field is REQUIRED as part of ProtoInstance USE. }
if ProtoInstance101Inst <> nil then Appearance104.FdMaterial.Value := ProtoInstance101Inst;
Shape103.Appearance := Appearance104;
Cylinder106 := TCylinderNode.Create;
Cylinder106.Height := 0.001;
Cylinder106.Radius := 0.001;
Shape103.Geometry := Cylinder106;
Group32.FdChildren.Add(Shape103);
Inline107 := TInlineNode.Create;
Inline107.X3DName := 'inlineScene';
Inline107.SetUrl(['newScene.x3d', 'https://www.web3d.org/specifications/java/examples/newScene.x3d']);
Group32.FdChildren.Add(Inline107);
Import108 := TX3DImport.Create;
Import108.InlineNodeName := 'inlineScene';
Import108.ImportedNodeName := 'WorldInfoDEF';
Import108.ImportedNodeAlias := 'WorldInfoDEF2';
X3D0.AddImport(Import108);
X3D0.ExportNode(WorldInfo38, 'WorldInfoDEF3');
ProtoDeclare110 := CreateEmptyPrototype('MaterialModulator');
ProtoDeclare110.X3DName := 'MaterialModulator';
FieldVal112 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl112 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl112.FieldOrEvent := FieldVal112;
FieldVal112.ParentInterfaceDeclaration := FieldDecl112;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl112);
FieldVal113 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(0, 0, 0));
FieldDecl113 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl113.FieldOrEvent := FieldVal113;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart8;
begin
FieldVal113.ParentInterfaceDeclaration := FieldDecl113;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl113);
FieldVal114 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.05, 0.05, 0.5));
FieldDecl114 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl114.FieldOrEvent := FieldVal114;
FieldVal114.ParentInterfaceDeclaration := FieldDecl114;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl114);
FieldVal115 := TSFColor.Create(nil, True, 'specularColor', Vector3(0, 0, 0));
FieldDecl115 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl115.FieldOrEvent := FieldVal115;
FieldVal115.ParentInterfaceDeclaration := FieldDecl115;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl115);
FieldVal116 := TSFFloat.Create(nil, True, 'transparency', 0);
FieldDecl116 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl116.FieldOrEvent := FieldVal116;
FieldVal116.ParentInterfaceDeclaration := FieldDecl116;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl116);
FieldVal117 := TSFFloat.Create(nil, True, 'shininess', 0);
FieldDecl117 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl117.FieldOrEvent := FieldVal117;
FieldVal117.ParentInterfaceDeclaration := FieldDecl117;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl117);
FieldVal118 := TSFFloat.Create(nil, True, 'ambientIntensity', 0);
FieldDecl118 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl118.FieldOrEvent := FieldVal118;
FieldVal118.ParentInterfaceDeclaration := FieldDecl118;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl118);
Material120 := TMaterialNode.Create;
Material120.X3DName := 'MaterialNode';
Material120.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material120.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Material120.FieldOrEvent('specularColor', True).IsClauseNamesAdd('specularColor');
Material120.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
Material120.FieldOrEvent('shininess', True).IsClauseNamesAdd('shininess');
Material120.FieldOrEvent('ambientIntensity', True).IsClauseNamesAdd('ambientIntensity');
ProtoDeclare110.Node.FdChildren.Add(Material120);
{ Only first node (the node type for the prototype) is renderable, others are along for the ride }
Script121 := TScriptNode.Create;
Script121.X3DName := 'MaterialModulatorScript';
FieldVal122 := TSFBool.CreateUndefined(Script121, True, 'enabled');
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart9;
begin
Script121.AddCustomFieldOrEvent(FieldVal122);
FieldVal123 := TSFColor.CreateUndefined(Script121, True, 'diffuseColor');
Script121.AddCustomFieldOrEvent(FieldVal123);
FieldVal124 := TSFColor.CreateEvent(Script121, 'newColor', False);
Script121.AddCustomFieldOrEvent(FieldVal124);
FieldVal125 := TSFTime.CreateEvent(Script121, 'clockTrigger', True);
Script121.AddCustomFieldOrEvent(FieldVal125);
Script121.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
Script121.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Script121.SetUrl(['compiled:' + LineEnding +
  'initialize=Script121_initialize' + LineEnding +
  'set_enabled=Script121_set_enabled' + LineEnding +
  'enabled=Script121_enabled' + LineEnding +
  'clockTrigger=Script121_clockTrigger']);
ProtoDeclare110.Node.FdChildren.Add(Script121);
X3D0.AddPrototype(ProtoDeclare110);
{ Test success: declarative statement createDeclarativeShapeTests() }
Group126 := TGroupNode.Create;
Group126.X3DName := 'DeclarativeGroupExample';
Shape127 := TShapeNode.Create;
MetadataString128 := TMetadataStringNode.Create;
MetadataString128.X3DName := 'findThisNameValue';
MetadataString128.X3DName := 'FindableMetadataStringTest';
MetadataString128.SetValue(['test case']);
Shape127.FdMetadata.Value := MetadataString128;
Appearance129 := TAppearanceNode.Create;
Appearance129.X3DName := 'DeclarativeAppearanceExample';
{ DeclarativeMaterialExample gets overridden by subsequently added MaterialModulator ProtoInstance }
ProtoInstance130 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance130.X3DName := 'MyMaterialModulator';
ProtoInstance130Inst := nil;
if ProtoInstance130 <> nil then
  try
    ProtoInstance130Inst := ProtoInstance130.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance130);
      ProtoInstance130Inst := nil;
    end;
  end;
if ProtoInstance130Inst <> nil then Appearance129.FdMaterial.Value := ProtoInstance130Inst;
Shape127.Appearance := Appearance129;
Cone131 := TConeNode.Create;
Cone131.Bottom := False;
Cone131.BottomRadius := 0.05;
Cone131.Height := 0.1;
Shape127.Geometry := Cone131;
Group126.FdChildren.Add(Shape127);
{ Test success: declarativeGroup.addChild() singleton pipeline method }
Group32.FdChildren.Add(Group126);
{ Test success: declarative statement addChild() }
{ Test success: x3dModel.findNodeByDEF(DeclarativeAppearanceExample) = <Appearance DEF='DeclarativeAppearanceExample'/> i.e. <Appearance DEF='DeclarativeAppearanceExample'> <!- - DeclarativeMaterialExample gets overridden by subsequently added MaterialModulator ProtoInstance - -> <ProtoInstance DEF='MyMaterialModulator' containerField='material' name='MaterialModulator'/> </Appearance> }
{ Test success: x3dModel.findElementByNameValue(findThisNameValue) = <MetadataString DEF='FindableMetadataStringTest' name='findThisNameValue' value='"test case"'/> }
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart10;
begin
{ Test success: x3dModel.findElementByNameValue("ArtDeco01", "ProtoDeclare") found }
{ Test success: x3dModel.findElementByNameValue("MaterialModulator", "ProtoDeclare") found }
{ Test success: x3dModel.findElementByNameValue("MaterialModulator", "ProtoInstance") found }
Group132 := TGroupNode.Create;
Group132.X3DName := 'TestFieldObjectsGroup';
{ testFieldObjects() results }
{ SFBool default=false, true=true, false=false, negate()=true }
{ MFBool default=, initial=true false true, negate()=false true false }
{ SFFloat default=0.0, initial=1, setValue(2)=2, setValue(3.0f)=3, setValue(4.0)=4 }
{ MFFloat default=, initial=1 2 3, append(5)=1 2 3 5, inserts(3,4)(0,0)=0 1 2 3 4 5, append(6)=0 1 2 3 4 5 6, size()=7 }
{ ... get1Value[3]=3.0, remove[1]=0 2 3 4 5 6, set1Value(0,10)=10 2 3 4 5 6, multiply(2)=20 4 6 8 10 12, clear= }
{ SFVec3f default=0 0 0, initial=1 2 3, setValue=4 5 6, multiply(2)=8 10 12, normalize()=0.4558 0.5698 0.6838, regex matches()=true }
{ regex test SFVec3f().matches("1 2 3")=true, regex test SFVec3f().matches("1 2 3 4")=false, regex test (SFRotation.matches("0 0 0 0")=true, failure detecting illegal (zero axis) rotation value }
Group32.FdChildren.Add(Group132);
Sound133 := TSoundNode.Create;
Sound133.Location := Vector3(0, 1.6, 0);
{ set sound-ellipsoid location height at 1.6m to match typical avatar height }
AudioClip134 := TAudioClipNode.Create;
AudioClip134.Description := 'chimes';
AudioClip134.SetUrl(['chimes.wav', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Sounds/AudioClip/chimes.wav']);
{ Scene example fragment from https://www.web3d.org/x3d/content/examples/ConformanceNist/Sounds/AudioClip/default.x3d }
Sound133.Source := AudioClip134;
Group32.FdChildren.Add(Sound133);
Sound135 := TSoundNode.Create;
Sound135.Location := Vector3(0, 1.6, 0);
{ set sound-ellipsoid location height at 1.6m to match typical avatar height }
MovieTexture136 := TMovieTextureNode.Create;
MovieTexture136.Description := 'mpgsys.mpg from ConformanceNist suite';
MovieTexture136.SetUrl(['mpgsys.mpg', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/MovieTexture/mpgsys.mpg']);
{ Scene example fragment from https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/MovieTexture/mpeg1-systems.x3d }
{ Expected containerField='source', allowed containerField values="texture" "source" "back" "bottom" "front" "left" "right" "top" "backTexture" "bottomTexture" "frontTexture" "leftTexture" "rightTexture" "topTexture" "children" }
Sound135.Source := MovieTexture136;
Group32.FdChildren.Add(Sound135);
{ Test success: Anchor.isNode()=true, siteAnchor.isNode()=true }
{ Test success: Anchor.isStatement()=false, siteAnchor.isStatement()=false }
{ Test success: ROUTE.isNode()=false, orbitPositionROUTE.isNode()=false }
{ Test success: ROUTE.isStatement()=true, orbitPositionROUTE.isStatement()=true }
{ Test success: CommentsBlock.isNode()=false, testComments.isNode()=false }
{ Test failure: CommentsBlock.isStatement()=true, testComments.isStatement()=true }
Shape137 := TShapeNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart11;
begin
Shape137.X3DName := 'ExtrusionShape';
{ ExampleExtrusion isCrossSectionClosed()=true, crossSection='[1.0, 1.0, 1.0, -1.0, -1.0, -1.0, -1.0, 1.0, 1.0, 1.0]' }
{ ExampleExtrusion isSpineClosed()=false, spine='[0.0, 0.0, 0.0, 0.0, 1.0, 0.0]' }
Appearance138 := TAppearanceNode.Create;
Appearance138.X3DName := 'TransparentAppearance';
Material139 := TMaterialNode.Create;
Material139.Transparency := 1;
Appearance138.Material := Material139;
Shape137.Appearance := Appearance138;
Extrusion140 := TExtrusionNode.Create;
Extrusion140.X3DName := 'ExampleExtrusion';
Shape137.Geometry := Extrusion140;
Group32.FdChildren.Add(Shape137);
Group141 := TGroupNode.Create;
{ Test MFNode children array as an ordered list consisting of comments, statements, ProtoInstance and nodes }
ProtoDeclare142 := CreateEmptyPrototype('NewWorldInfo');
ProtoDeclare142.X3DName := 'NewWorldInfo';
FieldVal144 := TSFString.CreateUndefined(nil, False, 'description');
FieldDecl144 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl144.FieldOrEvent := FieldVal144;
FieldVal144.ParentInterfaceDeclaration := FieldDecl144;
ProtoDeclare142.InterfaceDeclarations.Add(FieldDecl144);
WorldInfo146 := TWorldInfoNode.Create;
ProtoDeclare142.Node.FdChildren.Add(WorldInfo146);
X3D0.AddPrototype(ProtoDeclare142);
ProtoInstance147 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare142);
ProtoInstance147.X3DName := 'Proto1';
if (ProtoInstance147 <> nil) and (ProtoInstance147.Field('description') <> nil) then (ProtoInstance147.Field('description') as TSFString).Value := 'testing 1 2 3';
ProtoInstance147Inst := nil;
if ProtoInstance147 <> nil then
  try
    ProtoInstance147Inst := ProtoInstance147.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance147);
      ProtoInstance147Inst := nil;
    end;
  end;
if ProtoInstance147Inst <> nil then Group141.FdChildren.Add(ProtoInstance147Inst);
Group149 := TGroupNode.Create;
Group149.X3DName := 'Node2';
{ intentionally empty }
Group141.FdChildren.Add(Group149);
ProtoInstance150 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare142);
ProtoInstance150.X3DName := 'Proto3';
ProtoInstance150Inst := nil;
if ProtoInstance150 <> nil then
  try
    ProtoInstance150Inst := ProtoInstance150.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance150);
      ProtoInstance150Inst := nil;
    end;
  end;
if ProtoInstance150Inst <> nil then Group141.FdChildren.Add(ProtoInstance150Inst);
Transform151 := TTransformNode.Create;
Transform151.X3DName := 'Node4';
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart12;
begin
{ intentionally empty }
Group141.FdChildren.Add(Transform151);
{ Test satisfactorily creates MFNode children array as an ordered list with mixed content }
Group32.FdChildren.Add(Group141);
ProtoDeclare152 := CreateEmptyPrototype('ShaderProto');
ProtoDeclare152.X3DName := 'ShaderProto';
ProgramShader154 := TProgramShaderNode.Create;
ProtoDeclare152.Node.FdChildren.Add(ProgramShader154);
X3D0.AddPrototype(ProtoDeclare152);
Shape155 := TShapeNode.Create;
Appearance156 := TAppearanceNode.Create;
{ Test MFNode shaders array as an ordered list consisting of comments, ProtoInstance and nodes }
{ Test satisfactorily creates MFNode shaders array as an ordered list with mixed content }
ProgramShader157 := TProgramShaderNode.Create;
ProgramShader157.X3DName := 'TestShader1';
ShaderProgram158 := TShaderProgramNode.Create;
ShaderProgram158.X3DName := 'TestShader2';
ProgramShader157.FdPrograms.Add(ShaderProgram158);
Appearance156.FdShaders.Add(ProgramShader157);
ProtoInstance159 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare152);
ProtoInstance159.X3DName := 'TestShader3';
ProtoInstance159Inst := nil;
if ProtoInstance159 <> nil then
  try
    ProtoInstance159Inst := ProtoInstance159.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance159);
      ProtoInstance159Inst := nil;
    end;
  end;
if ProtoInstance159Inst <> nil then Appearance156.FdShaders.Add(ProtoInstance159Inst);
ComposedShader160 := TComposedShaderNode.Create;
ComposedShader160.X3DName := 'TestShader4';
ShaderPart161 := TShaderPartNode.Create;
ShaderPart161.X3DName := 'TestShader5';
ShaderPart161.ShaderType := stVertex;
ComposedShader160.FdParts.Add(ShaderPart161);
Appearance156.FdShaders.Add(ComposedShader160);
Shape155.Appearance := Appearance156;
Group32.FdChildren.Add(Shape155);
Transform162 := TTransformNode.Create;
Transform162.X3DName := 'SpecialtyNodes';
CADLayer163 := TCADLayerNode.Create;
CADAssembly164 := TCADAssemblyNode.Create;
CADPart165 := TCADPartNode.Create;
CADFace166 := TCADFaceNode.Create;
CADPart165.FdChildren.Add(CADFace166);
CADAssembly164.FdChildren.Add(CADPart165);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart13;
begin
CADLayer163.FdChildren.Add(CADAssembly164);
Transform162.FdChildren.Add(CADLayer163);
EspduTransform167 := TEspduTransformNode.Create;
Transform162.FdChildren.Add(EspduTransform167);
ReceiverPdu168 := TReceiverPduNode.Create;
Transform162.FdChildren.Add(ReceiverPdu168);
SignalPdu169 := TSignalPduNode.Create;
Transform162.FdChildren.Add(SignalPdu169);
TransmitterPdu170 := TTransmitterPduNode.Create;
Transform162.FdChildren.Add(TransmitterPdu170);
DISEntityManager171 := TDISEntityManagerNode.Create;
DISEntityTypeMapping172 := TDISEntityTypeMappingNode.Create;
DISEntityManager171.FdChildren.Add(DISEntityTypeMapping172);
Transform162.FdChildren.Add(DISEntityManager171);
Group32.FdChildren.Add(Transform162);
EspduTransform173 := TEspduTransformNode.Create;
WorldInfo174 := TWorldInfoNode.Create;
EspduTransform173.FdChildren.Add(WorldInfo174);
Group32.FdChildren.Add(EspduTransform173);
ReceiverPdu175 := TReceiverPduNode.Create;
Group32.FdChildren.Add(ReceiverPdu175);
SignalPdu176 := TSignalPduNode.Create;
Group32.FdChildren.Add(SignalPdu176);
TransmitterPdu177 := TTransmitterPduNode.Create;
Group32.FdChildren.Add(TransmitterPdu177);
DISEntityManager178 := TDISEntityManagerNode.Create;
DISEntityTypeMapping179 := TDISEntityTypeMappingNode.Create;
DISEntityManager178.FdChildren.Add(DISEntityTypeMapping179);
Group32.FdChildren.Add(DISEntityManager178);
LoadSensor180 := TLoadSensorNode.Create;
{ Contained nodes typically must be USE references for nodes previously DEFined in the scene }
{ The following nodes are test cases for all X3DUrlObject nodes }
LoadSensor180.FdWatchList.Add(Anchor44);
LoadSensor180.FdWatchList.Add(Inline107);
DISEntityTypeMapping183 := TDISEntityTypeMappingNode.Create;
LoadSensor180.FdWatchList.Add(DISEntityTypeMapping183);
GeoMetadata184 := TGeoMetadataNode.Create;
LoadSensor180.FdWatchList.Add(GeoMetadata184);
AudioClip185 := TAudioClipNode.Create;
LoadSensor180.FdWatchList.Add(AudioClip185);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart14;
begin
ImageCubeMapTexture186 := TImageCubeMapTextureNode.Create;
LoadSensor180.FdWatchList.Add(ImageCubeMapTexture186);
ImageTexture3D187 := TImageTexture3DNode.Create;
LoadSensor180.FdWatchList.Add(ImageTexture3D187);
ImageTexture188 := TImageTextureNode.Create;
LoadSensor180.FdWatchList.Add(ImageTexture188);
MovieTexture189 := TMovieTextureNode.Create;
LoadSensor180.FdWatchList.Add(MovieTexture189);
Script190 := TScriptNode.Create;
Script190.X3DName := 'DummyScript';
Script190.SetUrl(['compiled:' + LineEnding +
  '']);
LoadSensor180.FdWatchList.Add(Script190);
PackagedShader191 := TPackagedShaderNode.Create;
LoadSensor180.FdWatchList.Add(PackagedShader191);
ShaderPart192 := TShaderPartNode.Create;
ShaderPart192.ShaderType := stVertex;
LoadSensor180.FdWatchList.Add(ShaderPart192);
ShaderProgram193 := TShaderProgramNode.Create;
LoadSensor180.FdWatchList.Add(ShaderProgram193);
Group32.FdChildren.Add(LoadSensor180);
OrthoViewpoint194 := TOrthoViewpointNode.Create;
OrthoViewpoint194.X3DName := 'SpecialTestOrthoViewpoint';
OrthoViewpoint194.SetFieldOfView([1, 3, 2, 4]);
Group32.FdChildren.Add(OrthoViewpoint194);
X3D0.AddChildren([Group32]);
end;

function CreateSmokeTestProgramOutput_CommandLineUnzipped: TX3DRootNode;
var
  Binder: TSmokeTestProgramOutput_CommandLineUnzippedScriptBinder;
  _i: Integer;
begin
  EnableBlockingDownloads := True;
  for _i := 0 to High(CompiledScript77List) do
    FreeAndNil(CompiledScript77List[_i]);
  SetLength(CompiledScript77List, 0);
  for _i := 0 to High(CompiledScript121List) do
    FreeAndNil(CompiledScript121List[_i]);
  SetLength(CompiledScript121List, 0);
  for _i := 0 to High(CompiledScript190List) do
    FreeAndNil(CompiledScript190List[_i]);
  SetLength(CompiledScript190List, 0);
  InitSmokeTestProgramOutput_CommandLineUnzippedPart0;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart1;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart2;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart3;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart4;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart5;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart6;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart7;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart8;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart9;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart10;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart11;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart12;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart13;
  InitSmokeTestProgramOutput_CommandLineUnzippedPart14;
  Binder := TSmokeTestProgramOutput_CommandLineUnzippedScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterSmokeTestProgramOutput_CommandLineUnzippedScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript77List) do
  begin
    CompiledScript77List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript121List) do
  begin
    CompiledScript121List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript121List[_i].Initialized) then
      CompiledScript121List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript190List) do
  begin
    CompiledScript190List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachSmokeTestProgramOutput_CommandLineUnzippedScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript77List) do
  begin
    CompiledScript77List[_i].Detach;
    FreeAndNil(CompiledScript77List[_i]);
  end;
  SetLength(CompiledScript77List, 0);
  for _i := 0 to High(CompiledScript121List) do
  begin
    CompiledScript121List[_i].Detach;
    FreeAndNil(CompiledScript121List[_i]);
  end;
  SetLength(CompiledScript121List, 0);
  for _i := 0 to High(CompiledScript190List) do
  begin
    CompiledScript190List[_i].Detach;
    FreeAndNil(CompiledScript190List[_i]);
  end;
  SetLength(CompiledScript190List, 0);
end;

procedure UpdateSmokeTestProgramOutput_CommandLineUnzippedScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript77List) do
    CompiledScript77List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript121List) do
    CompiledScript121List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript190List) do
    CompiledScript190List[_i].Update(SecondsPassed);
end;

function HandleKeySmokeTestProgramOutput_CommandLineUnzippedScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript77List) > 0 do
  begin
    FreeAndNil(CompiledScript77List[High(CompiledScript77List)]);
    SetLength(CompiledScript77List, Length(CompiledScript77List) - 1);
  end;
  while Length(CompiledScript121List) > 0 do
  begin
    FreeAndNil(CompiledScript121List[High(CompiledScript121List)]);
    SetLength(CompiledScript121List, Length(CompiledScript121List) - 1);
  end;
  while Length(CompiledScript190List) > 0 do
  begin
    FreeAndNil(CompiledScript190List[High(CompiledScript190List)]);
    SetLength(CompiledScript190List, Length(CompiledScript190List) - 1);
  end;
end.
