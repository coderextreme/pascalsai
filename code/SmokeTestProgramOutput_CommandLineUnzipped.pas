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

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleDownload;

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
  TScript49Script_JsTimerKind = (TScript49Script_tkSayLater, TScript49Script_tkDelayedBeep, TScript49Script_tkGeneric);
  TScript49Script_JsTimer = record
    Id: Integer;
    Kind: TScript49Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript49Script_JsTimerArray = array of TScript49Script_JsTimer;
  TScript49Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript49Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript49Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript49Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript49Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript49Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript49Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fenabled: Boolean;
    FField_enabled: TSFBool;
    FBack_enabled: TSFBool;
    FDirty_enabled: Boolean;
    FdiffuseColor: TVector3;
    FField_diffuseColor: TSFColor;
    FBack_diffuseColor: TSFColor;
    FDirty_diffuseColor: Boolean;
    FnewColor: TVector3;
    FEvent_newColor: TX3DEvent;
    FBack_newColor: TSFColor;
    FDirty_newColor: Boolean;
    FLastTime_set_enabled: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript49Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript49Script_JsBeepEvent;
    FOnSpeak: TScript49Script_JsSpeechEvent;
    FOnStopSpeech: TScript49Script_JsStopSpeechEvent;
    FOnSaveText: TScript49Script_JsSaveTextEvent;
    FOnApplyImport: TScript49Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript49Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_enabled: TSFBool = nil; const AField_diffuseColor: TSFColor = nil; const AEvent_newColor: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript49Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript49Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript49Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript49Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript49Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript49Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure ClockTrigger(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript103Script_JsTimerKind = (TScript103Script_tkSayLater, TScript103Script_tkDelayedBeep, TScript103Script_tkGeneric);
  TScript103Script_JsTimer = record
    Id: Integer;
    Kind: TScript103Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript103Script_JsTimerArray = array of TScript103Script_JsTimer;
  TScript103Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript103Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript103Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript103Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript103Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript103Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript103Script_MFVec3Array = array of TVector3;
  TScript103Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FcolorsOutput: TScript103Script_MFVec3Array;
    FEvent_colorsOutput: TX3DEvent;
    FBack_colorsOutput: TMFColor;
    FDirty_colorsOutput: Boolean;
    FMasterGain: Single;
    FTimers: TScript103Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript103Script_JsBeepEvent;
    FOnSpeak: TScript103Script_JsSpeechEvent;
    FOnStopSpeech: TScript103Script_JsStopSpeechEvent;
    FOnSaveText: TScript103Script_JsSaveTextEvent;
    FOnApplyImport: TScript103Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript103Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript103Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript103Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript103Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript103Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript103Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript103Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure ColorInput(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript177Script_JsTimerKind = (TScript177Script_tkSayLater, TScript177Script_tkDelayedBeep, TScript177Script_tkGeneric);
  TScript177Script_JsTimer = record
    Id: Integer;
    Kind: TScript177Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript177Script_JsTimerArray = array of TScript177Script_JsTimer;
  TScript177Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript177Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript177Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript177Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript177Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript177Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript177Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FMasterGain: Single;
    FTimers: TScript177Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript177Script_JsBeepEvent;
    FOnSpeak: TScript177Script_JsSpeechEvent;
    FOnStopSpeech: TScript177Script_JsStopSpeechEvent;
    FOnSaveText: TScript177Script_JsSaveTextEvent;
    FOnApplyImport: TScript177Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript177Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript177Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript177Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript177Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript177Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript177Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript177Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
  end;

  TSmokeTestProgramOutput_CommandLineUnzippedScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group28: TGroupNode;
  X3DExternalPrototype29: TX3DExternalPrototype;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFString;
  ProtoDeclare31: TX3DPrototype;
  FieldDecl33: TX3DInterfaceDeclaration;
  FieldVal33: TSFString;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TSFBool;
  Material36: TMaterialNode;
  TouchSensor37: TTouchSensorNode;
  ProtoDeclare38: TX3DPrototype;
  FieldDecl40: TX3DInterfaceDeclaration;
  FieldVal40: TSFBool;
  FieldDecl41: TX3DInterfaceDeclaration;
  FieldVal41: TSFColor;
  FieldDecl42: TX3DInterfaceDeclaration;
  FieldVal42: TSFColor;
  FieldDecl43: TX3DInterfaceDeclaration;
  FieldVal43: TSFColor;
  FieldDecl44: TX3DInterfaceDeclaration;
  FieldVal44: TSFFloat;
  FieldDecl45: TX3DInterfaceDeclaration;
  FieldVal45: TSFFloat;
  FieldDecl46: TX3DInterfaceDeclaration;
  FieldVal46: TSFFloat;
  Material48: TMaterialNode;
  Script49: TScriptNode;
  FieldVal50: TSFBool;
  FieldVal51: TSFColor;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  CompiledScript49List: array of TScript49Script;
  ProtoDeclare54: TX3DPrototype;
  FieldDecl56: TX3DInterfaceDeclaration;
  FieldVal56: TSFString;
  WorldInfo58: TWorldInfoNode;
  ProtoDeclare59: TX3DPrototype;
  ProgramShader62: TProgramShaderNode;
  MetadataSet63: TMetadataSetNode;
  ViewpointGroup64: TViewpointGroupNode;
  Viewpoint65: TViewpointNode;
  Viewpoint66: TViewpointNode;
  NavigationInfo67: TNavigationInfoNode;
  WorldInfo68: TWorldInfoNode;
  MetadataString71: TMetadataStringNode;
  LayerSet72: TLayerSetNode;
  Transform73: TTransformNode;
  Anchor74: TAnchorNode;
  Shape75: TShapeNode;
  Appearance76: TAppearanceNode;
  Material77: TMaterialNode;
  ImageTexture78: TImageTextureNode;
  Box79: TBoxNode;
  Shape80: TShapeNode;
  Appearance81: TAppearanceNode;
  Material82: TMaterialNode;
  IndexedLineSet83: TIndexedLineSetNode;
  Coordinate84: TCoordinateNode;
  PositionInterpolator85: TPositionInterpolatorNode;
  TimeSensor86: TTimeSensorNode;
  Transform87: TTransformNode;
  Shape88: TShapeNode;
  Appearance89: TAppearanceNode;
  Text91: TTextNode;
  MetadataSet92: TMetadataSetNode;
  MetadataString93: TMetadataStringNode;
  MetadataString94: TMetadataStringNode;
  FontStyle95: TFontStyleNode;
  Collision96: TCollisionNode;
  Shape97: TShapeNode;
  Text98: TTextNode;
  OrientationInterpolator99: TOrientationInterpolatorNode;
  TimeSensor100: TTimeSensorNode;
  Group101: TGroupNode;
  Background102: TBackgroundNode;
  Script103: TScriptNode;
  FieldVal104: TX3DEvent;
  FieldVal105: TX3DEvent;
  CompiledScript103List: array of TScript103Script;
  ColorInterpolator106: TColorInterpolatorNode;
  TimeSensor107: TTimeSensorNode;
  Shape108: TShapeNode;
  Appearance109: TAppearanceNode;
  ProtoInstance110: TX3DPrototypeNode;
  ProtoInstance110Inst: TX3DNode;
  Sphere112: TSphereNode;
  Shape113: TShapeNode;
  Appearance114: TAppearanceNode;
  ProtoInstance115: TX3DPrototypeNode;
  ProtoInstance115Inst: TX3DNode;
  Cone116: TConeNode;
  Shape117: TShapeNode;
  Appearance118: TAppearanceNode;
  Cylinder120: TCylinderNode;
  Inline121: TInlineNode;
  Group122: TGroupNode;
  Shape123: TShapeNode;
  Appearance124: TAppearanceNode;
  ProtoInstance125: TX3DPrototypeNode;
  ProtoInstance125Inst: TX3DNode;
  Cone126: TConeNode;
  Group127: TGroupNode;
  Sound128: TSoundNode;
  AudioClip129: TAudioClipNode;
  Sound130: TSoundNode;
  MovieTexture131: TMovieTextureNode;
  Shape132: TShapeNode;
  Appearance133: TAppearanceNode;
  Material134: TMaterialNode;
  Extrusion135: TExtrusionNode;
  Group136: TGroupNode;
  ProtoInstance137: TX3DPrototypeNode;
  ProtoInstance137Inst: TX3DNode;
  Group139: TGroupNode;
  ProtoInstance140: TX3DPrototypeNode;
  ProtoInstance140Inst: TX3DNode;
  Transform141: TTransformNode;
  Shape142: TShapeNode;
  Appearance143: TAppearanceNode;
  ProgramShader144: TProgramShaderNode;
  ShaderProgram145: TShaderProgramNode;
  ProtoInstance146: TX3DPrototypeNode;
  ProtoInstance146Inst: TX3DNode;
  ComposedShader147: TComposedShaderNode;
  ShaderPart148: TShaderPartNode;
  Transform149: TTransformNode;
  CADLayer150: TCADLayerNode;
  CADAssembly151: TCADAssemblyNode;
  CADPart152: TCADPartNode;
  CADFace153: TCADFaceNode;
  EspduTransform154: TEspduTransformNode;
  ReceiverPdu155: TReceiverPduNode;
  SignalPdu156: TSignalPduNode;
  TransmitterPdu157: TTransmitterPduNode;
  DISEntityManager158: TDISEntityManagerNode;
  DISEntityTypeMapping159: TDISEntityTypeMappingNode;
  EspduTransform160: TEspduTransformNode;
  WorldInfo161: TWorldInfoNode;
  ReceiverPdu162: TReceiverPduNode;
  SignalPdu163: TSignalPduNode;
  TransmitterPdu164: TTransmitterPduNode;
  DISEntityManager165: TDISEntityManagerNode;
  DISEntityTypeMapping166: TDISEntityTypeMappingNode;
  LoadSensor167: TLoadSensorNode;
  DISEntityTypeMapping170: TDISEntityTypeMappingNode;
  GeoMetadata171: TGeoMetadataNode;
  AudioClip172: TAudioClipNode;
  ImageCubeMapTexture173: TImageCubeMapTextureNode;
  ImageTexture3D174: TImageTexture3DNode;
  ImageTexture175: TImageTextureNode;
  MovieTexture176: TMovieTextureNode;
  Script177: TScriptNode;
  CompiledScript177List: array of TScript177Script;
  PackagedShader178: TPackagedShaderNode;
  ShaderPart179: TShaderPartNode;
  ShaderProgram180: TShaderProgramNode;
  OrthoViewpoint181: TOrthoViewpointNode;
  Import182: TX3DImport;

constructor TScript49Script.Create(const AHandlerPrefix: String; const AField_enabled: TSFBool = nil; const AField_diffuseColor: TSFColor = nil; const AEvent_newColor: TX3DEvent = nil);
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
  FdiffuseColor := Vector3(0, 0, 0);
  FField_diffuseColor := nil;
  FBack_diffuseColor := TSFColor.Create(nil, False, 'diffuseColor', Vector3(0, 0, 0));
  FDirty_diffuseColor := False;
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

class function TScript49Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript49Script;
begin
  Result := TScript49Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('diffuseColor') as TSFColor, AScriptNode.AnyEvent('newColor'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript49Script.Destroy;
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

procedure TScript49Script.Detach;
begin
  FScriptNode := nil;
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript49Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_enabled then
  begin
    FDirty_enabled := False;
    if FField_enabled <> nil then
    begin
      FField_enabled.Value := Fenabled;
      FBack_enabled.Value := Fenabled;
      if (FField_enabled.ParentNode is TX3DNode) and (TX3DNode(FField_enabled.ParentNode).Scene <> nil) then
        FField_enabled.EventOut.Send(FBack_enabled, TX3DNode(FField_enabled.ParentNode).Scene.NextEventTime)
      else
        FField_enabled.EventOut.Send(FBack_enabled, Time);
    end;
  end;
  if FDirty_diffuseColor then
  begin
    FDirty_diffuseColor := False;
    if FField_diffuseColor <> nil then
    begin
      FField_diffuseColor.Value := FdiffuseColor;
      FBack_diffuseColor.Value := FdiffuseColor;
      if (FField_diffuseColor.ParentNode is TX3DNode) and (TX3DNode(FField_diffuseColor.ParentNode).Scene <> nil) then
        FField_diffuseColor.EventOut.Send(FBack_diffuseColor, TX3DNode(FField_diffuseColor.ParentNode).Scene.NextEventTime)
      else
        FField_diffuseColor.EventOut.Send(FBack_diffuseColor, Time);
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

function TScript49Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript49Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript49Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript49Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript49Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript49Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript49Script.JsSpeechCancel;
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

function TScript49Script.JsSetTimeout(const AKind: TScript49Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript49Script.JsClearTimeout(const AId: Integer);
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

function TScript49Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript49Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript49Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript49Script.Consume(const E: String);
begin
end;

procedure TScript49Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript49Script_JsTimer;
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
      TScript49Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript49Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript49Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript49Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'clockTrigger', {$ifdef FPC}@{$endif}ClockTrigger);
end;

procedure TScript49Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FnewColor := FdiffuseColor;
  FDirty_newColor := True;
  FlushOutputs(Time);
end;

procedure TScript49Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript49Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  Fenabled := (TSFBool(Value)).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript49Script.ClockTrigger(Value: TX3DField; const Time: TX3DTime);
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

constructor TScript103Script.Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent = nil);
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

class function TScript103Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript103Script;
begin
  Result := TScript103Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('colorsOutput'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript103Script.Destroy;
begin
  FreeAndNil(FBack_colorsOutput);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript103Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript103Script.FlushOutputs(const Time: TX3DTime);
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

function TScript103Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript103Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript103Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript103Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript103Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript103Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript103Script.JsSpeechCancel;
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

function TScript103Script.JsSetTimeout(const AKind: TScript103Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript103Script.JsClearTimeout(const AId: Integer);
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

function TScript103Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript103Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript103Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript103Script.Consume(const E: String);
begin
end;

procedure TScript103Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript103Script_JsTimer;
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
      TScript103Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript103Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript103Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'colorInput', {$ifdef FPC}@{$endif}ColorInput);
end;

procedure TScript103Script.ColorInput(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript103Script_MFVec3Array;
begin
  SetLength(_mf0, 1);
  _mf0[0] := (TSFColor(Value)).Value;
  FcolorsOutput := _mf0;
  FDirty_colorsOutput := True;
  FlushOutputs(Time);
end;

constructor TScript177Script.Create(const AHandlerPrefix: String);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
end;

class function TScript177Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript177Script;
begin
  Result := TScript177Script.Create(AHandlerPrefix);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript177Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript177Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript177Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript177Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript177Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript177Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript177Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript177Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript177Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript177Script.JsSpeechCancel;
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

function TScript177Script.JsSetTimeout(const AKind: TScript177Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript177Script.JsClearTimeout(const AId: Integer);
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

function TScript177Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript177Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript177Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript177Script.Consume(const E: String);
begin
end;

procedure TScript177Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript177Script_JsTimer;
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
      TScript177Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript177Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript177Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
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
  if Pos('=Script49_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript49List);
    Prefix := 'Script49_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'clockTrigger=' + Prefix + 'clockTrigger']);
    SetLength(CompiledScript49List, Idx + 1);
    CompiledScript49List[Idx] := TScript49Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script103_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript103List);
    Prefix := 'Script103_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'colorInput=' + Prefix + 'colorInput']);
    SetLength(CompiledScript103List, Idx + 1);
    CompiledScript103List[Idx] := TScript103Script.CreateForNode(S, Prefix);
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
X3D0.ForceVersion.Minor := 1;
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
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'SmokeTestProgramOutput.java';
X3D0.Meta['generator'] := 'X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['generator'] := 'https://www.web3d.org/specifications/java/examples/SmokeTestProgram.java';
X3D0.Meta['generator'] := 'Netbeans https://www.netbeans.org';
X3D0.Meta['created'] := '6 September 2016';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:08:31 GMT';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['reference'] := 'https://sourceforge.net/p/x3d/code/HEAD/tree/www.web3d.org/x3d/stylesheets/java/examples/SmokeTestProgramOutput.x3d';
X3D0.Meta['reference'] := 'Console output, ClassicVRML encoding, VRML97 encoding and pretty-print documentation:';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.txt';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.x3dv';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.wrl';
X3D0.Meta['reference'] := 'SmokeTestProgramOutput.html';
Group28 := TGroupNode.Create;
X3DExternalPrototype29 := TX3DExternalPrototype.Create;
X3DExternalPrototype29.X3DName := 'ArtDeco02';
X3DExternalPrototype29.UrlList.Send(['https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3d#ArtDeco02', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3dv#ArtDeco02']);
FieldVal30 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
X3DExternalPrototype29.InterfaceDeclarations.Add(FieldDecl30);
if X3D0.BaseUrl <> '' then X3DExternalPrototype29.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype29.BaseUrl := 'castle-data:/';
X3DExternalPrototype29.LoadReferenced(X3D0.ForceVersion);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart1;
begin
X3D0.AddPrototype(X3DExternalPrototype29);
ProtoDeclare31 := CreateEmptyPrototype('ArtDeco01');
ProtoDeclare31.X3DName := 'ArtDeco01';
FieldVal33 := TSFString.Create(nil, True, 'description', 'ArtDeco01Material prototype is a Material node');
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
ProtoDeclare31.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare31.InterfaceDeclarations.Add(FieldDecl34);
Material36 := TMaterialNode.Create;
Material36.AmbientIntensity := 0.25;
Material36.DiffuseColor := Vector3(0.2824, 0.0852, 0.1345);
Material36.SpecularColor := Vector3(0.2763, 0.1143, 0.1399);
Material36.Shininess := 0.1273;
ProtoDeclare31.Node.FdChildren.Add(Material36);
TouchSensor37 := TTouchSensorNode.Create;
TouchSensor37.FieldOrEvent('description', True).IsClauseNamesAdd('description');
TouchSensor37.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
ProtoDeclare31.Node.FdChildren.Add(TouchSensor37);
X3D0.AddPrototype(ProtoDeclare31);
ProtoDeclare38 := CreateEmptyPrototype('MaterialModulator');
ProtoDeclare38.X3DName := 'MaterialModulator';
FieldVal40 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl40 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl40.FieldOrEvent := FieldVal40;
FieldVal40.ParentInterfaceDeclaration := FieldDecl40;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl40);
FieldVal41 := TSFColor.CreateUndefined(nil, True, 'diffuseColor');
FieldDecl41 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl41.FieldOrEvent := FieldVal41;
FieldVal41.ParentInterfaceDeclaration := FieldDecl41;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl41);
FieldVal42 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.05, 0.05, 0.5));
FieldDecl42 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl42.FieldOrEvent := FieldVal42;
FieldVal42.ParentInterfaceDeclaration := FieldDecl42;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart2;
begin
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl42);
FieldVal43 := TSFColor.CreateUndefined(nil, True, 'specularColor');
FieldDecl43 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl43.FieldOrEvent := FieldVal43;
FieldVal43.ParentInterfaceDeclaration := FieldDecl43;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl43);
FieldVal44 := TSFFloat.CreateUndefined(nil, True, 'transparency');
FieldDecl44 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl44.FieldOrEvent := FieldVal44;
FieldVal44.ParentInterfaceDeclaration := FieldDecl44;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl44);
FieldVal45 := TSFFloat.CreateUndefined(nil, True, 'shininess');
FieldDecl45 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl45.FieldOrEvent := FieldVal45;
FieldVal45.ParentInterfaceDeclaration := FieldDecl45;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl45);
FieldVal46 := TSFFloat.CreateUndefined(nil, True, 'ambientIntensity');
FieldDecl46 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl46.FieldOrEvent := FieldVal46;
FieldVal46.ParentInterfaceDeclaration := FieldDecl46;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl46);
Material48 := TMaterialNode.Create;
Material48.X3DName := 'MaterialNode';
Material48.FieldOrEvent('ambientIntensity', True).IsClauseNamesAdd('ambientIntensity');
Material48.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material48.FieldOrEvent('specularColor', True).IsClauseNamesAdd('specularColor');
Material48.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Material48.FieldOrEvent('shininess', True).IsClauseNamesAdd('shininess');
Material48.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
ProtoDeclare38.Node.FdChildren.Add(Material48);
Script49 := TScriptNode.Create;
Script49.X3DName := 'MaterialModulatorScript';
FieldVal50 := TSFBool.CreateUndefined(Script49, True, 'enabled');
Script49.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFColor.CreateUndefined(Script49, True, 'diffuseColor');
Script49.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFColor.CreateEvent(Script49, 'newColor', False);
Script49.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFTime.CreateEvent(Script49, 'clockTrigger', True);
Script49.AddCustomFieldOrEvent(FieldVal53);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart3;
begin
Script49.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
Script49.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Script49.SetUrl(['compiled:' + LineEnding +
  'initialize=Script49_initialize' + LineEnding +
  'set_enabled=Script49_set_enabled' + LineEnding +
  'enabled=Script49_enabled' + LineEnding +
  'clockTrigger=Script49_clockTrigger']);
ProtoDeclare38.Node.FdChildren.Add(Script49);
X3D0.AddPrototype(ProtoDeclare38);
ProtoDeclare54 := CreateEmptyPrototype('NewWorldInfo');
ProtoDeclare54.X3DName := 'NewWorldInfo';
FieldVal56 := TSFString.CreateUndefined(nil, False, 'description');
FieldDecl56 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl56.FieldOrEvent := FieldVal56;
FieldVal56.ParentInterfaceDeclaration := FieldDecl56;
ProtoDeclare54.InterfaceDeclarations.Add(FieldDecl56);
WorldInfo58 := TWorldInfoNode.Create;
ProtoDeclare54.Node.FdChildren.Add(WorldInfo58);
X3D0.AddPrototype(ProtoDeclare54);
ProtoDeclare59 := CreateEmptyPrototype('ShaderProto');
ProtoDeclare59.X3DName := 'ShaderProto';
ProgramShader62 := TProgramShaderNode.Create;
ProtoDeclare59.Node.FdChildren.Add(ProgramShader62);
X3D0.AddPrototype(ProtoDeclare59);
MetadataSet63 := TMetadataSetNode.Create;
MetadataSet63.X3DName := 'topLevelSceneMetadata';
Group28.FdMetadata.Value := MetadataSet63;
ViewpointGroup64 := TViewpointGroupNode.Create;
ViewpointGroup64.Description := 'Available viewpoints';
Viewpoint65 := TViewpointNode.Create;
Viewpoint65.X3DName := 'DefaultView';
Viewpoint65.Description := 'Hello X3DJSAIL';
ViewpointGroup64.FdChildren.Add(Viewpoint65);
Viewpoint66 := TViewpointNode.Create;
Viewpoint66.X3DName := 'TopDownView';
Viewpoint66.Description := 'top-down view from above';
Viewpoint66.Position := Vector3(0, 100, 0);
Viewpoint66.Orientation := Vector4(1, 0, 0, -1.5708);
ViewpointGroup64.FdChildren.Add(Viewpoint66);
Group28.FdChildren.Add(ViewpointGroup64);
NavigationInfo67 := TNavigationInfoNode.Create;
NavigationInfo67.SetType(['EXAMINE', 'FLY', 'ANY']);
Group28.FdChildren.Add(NavigationInfo67);
WorldInfo68 := TWorldInfoNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart4;
begin
WorldInfo68.X3DName := 'WorldInfoDEF';
WorldInfo68.Title := 'SmokeTestProgram produced by X3D Java SAI Library (X3DJSAIL)';
Group28.FdChildren.Add(WorldInfo68);
Group28.FdChildren.Add(WorldInfo68);
Group28.FdChildren.Add(WorldInfo68);
MetadataString71 := TMetadataStringNode.Create;
MetadataString71.X3DName := 'scene_addChildMetadata';
MetadataString71.X3DName := 'test';
MetadataString71.SetValue(['Top-level root Metadata node beneath Scene needs to be one of ''-children'' in JSON encoding']);
Group28.FdMetadata.Value := MetadataString71;
LayerSet72 := TLayerSetNode.Create;
LayerSet72.X3DName := 'scene_addChildLayerSetTest';
Group28.FdChildren.Add(LayerSet72);
Transform73 := TTransformNode.Create;
Transform73.X3DName := 'LogoGeometryTransform';
Transform73.Translation := Vector3(-0.2140002, 1.5, 0);
Anchor74 := TAnchorNode.Create;
Anchor74.X3DName := 'siteAnchor';
Anchor74.Description := 'select for X3D Java SAI Library (X3DJSAIL) description';
Anchor74.SetUrl(['../X3DJSAIL.html', 'https://www.web3d.org/specifications/java/X3DJSAIL.html']);
Shape75 := TShapeNode.Create;
Shape75.X3DName := 'BoxShape';
Appearance76 := TAppearanceNode.Create;
Material77 := TMaterialNode.Create;
Material77.X3DName := 'GreenMaterial';
Material77.DiffuseColor := Vector3(0, 1, 1);
Material77.EmissiveColor := Vector3(0.8, 0, 0);
Material77.Transparency := 0.1;
Appearance76.Material := Material77;
ImageTexture78 := TImageTextureNode.Create;
ImageTexture78.SetUrl(['images/X3dJavaSceneAccessInterfaceSaiLibrary.png', 'https://www.web3d.org/specifications/java/examples/images/X3dJavaSceneAccessInterfaceSaiLibrary.png']);
Appearance76.Texture := ImageTexture78;
Shape75.Appearance := Appearance76;
Box79 := TBoxNode.Create;
Box79.X3DName := 'test-NMTOKEN_regex_0123456789';
Shape75.Geometry := Box79;
Anchor74.FdChildren.Add(Shape75);
Transform73.FdChildren.Add(Anchor74);
Group28.FdChildren.Add(Transform73);
Shape80 := TShapeNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart5;
begin
Shape80.X3DName := 'LineShape';
Appearance81 := TAppearanceNode.Create;
Material82 := TMaterialNode.Create;
Material82.EmissiveColor := Vector3(0.6, 0.1961, 0.8);
Appearance81.Material := Material82;
Shape80.Appearance := Appearance81;
IndexedLineSet83 := TIndexedLineSetNode.Create;
IndexedLineSet83.SetCoordIndex([0, 1, 2, 3, 4, 0]);
Coordinate84 := TCoordinateNode.Create;
Coordinate84.SetPoint([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
IndexedLineSet83.Coord := Coordinate84;
AddLinePickGeometry(Group28, IndexedLineSet83);
Shape80.Geometry := IndexedLineSet83;
Group28.FdChildren.Add(Shape80);
PositionInterpolator85 := TPositionInterpolatorNode.Create;
PositionInterpolator85.X3DName := 'BoxPathAnimator';
PositionInterpolator85.SetKey([0, 0.125, 0.375, 0.625, 0.875, 1]);
PositionInterpolator85.SetKeyValue([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
Group28.FdChildren.Add(PositionInterpolator85);
TimeSensor86 := TTimeSensorNode.Create;
TimeSensor86.X3DName := 'OrbitClock';
TimeSensor86.CycleInterval := 8;
TimeSensor86.Loop := True;
Group28.FdChildren.Add(TimeSensor86);
Transform87 := TTransformNode.Create;
Transform87.X3DName := 'TextTransform';
Transform87.Translation := Vector3(0, -1.5, 0);
Transform87.Rotation := Vector4(0, 1, 0, 5.90179863879083);
Shape88 := TShapeNode.Create;
Appearance89 := TAppearanceNode.Create;
Appearance89.Material := Material77;
Shape88.Appearance := Appearance89;
Text91 := TTextNode.Create;
Text91.SetText(['X3D Java', 'SAI Library', 'X3DJSAIL']);
MetadataSet92 := TMetadataSetNode.Create;
MetadataSet92.X3DName := 'EscapedQuotationMarksMetadataSet';
MetadataString93 := TMetadataStringNode.Create;
MetadataString93.X3DName := 'quotesTestC';
MetadataString93.SetValue(['MFString example C, backslash-escaped quotes: He said, "Immel did it!"']);
MetadataSet92.FdValue.Add(MetadataString93);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart6;
begin
MetadataString94 := TMetadataStringNode.Create;
MetadataString94.X3DName := 'extraChildTest';
MetadataString94.SetValue(['checks MetadataSet addValue() method']);
MetadataSet92.FdValue.Add(MetadataString94);
Text91.FdMetadata.Value := MetadataSet92;
FontStyle95 := TFontStyleNode.Create;
FontStyle95.Justify := fjMiddle;
FontStyle95.JustifyMinor := fjMiddle;
Text91.FontStyle := FontStyle95;
Shape88.Geometry := Text91;
Transform87.FdChildren.Add(Shape88);
Collision96 := TCollisionNode.Create;
Shape97 := TShapeNode.Create;
Shape97.X3DName := 'ProxyShape';
Text98 := TTextNode.Create;
Text98.SetText(['One, Two, Text', 'He said, "Immel did it!" ""']);
Shape97.Geometry := Text98;
Collision96.Proxy := Shape97;
Transform87.FdChildren.Add(Collision96);
Group28.FdChildren.Add(Transform87);
OrientationInterpolator99 := TOrientationInterpolatorNode.Create;
OrientationInterpolator99.X3DName := 'SpinInterpolator';
OrientationInterpolator99.SetKey([0, 0.5, 1]);
OrientationInterpolator99.SetKeyValue([Vector4(0, 1, 0, 4.7124), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 1.5708)]);
Group28.FdChildren.Add(OrientationInterpolator99);
TimeSensor100 := TTimeSensorNode.Create;
TimeSensor100.X3DName := 'SpinClock';
TimeSensor100.CycleInterval := 5;
TimeSensor100.Loop := True;
Group28.FdChildren.Add(TimeSensor100);
Group101 := TGroupNode.Create;
Group101.X3DName := 'BackgroundGroup';
Background102 := TBackgroundNode.Create;
Background102.X3DName := 'GradualBackground';
Group101.FdChildren.Add(Background102);
Script103 := TScriptNode.Create;
Script103.X3DName := 'colorTypeConversionScript';
FieldVal104 := TSFColor.CreateEvent(Script103, 'colorInput', True);
Script103.AddCustomFieldOrEvent(FieldVal104);
FieldVal105 := TMFColor.CreateEvent(Script103, 'colorsOutput', False);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart7;
begin
Script103.AddCustomFieldOrEvent(FieldVal105);
Script103.SetUrl(['compiled:' + LineEnding +
  'colorInput=Script103_colorInput']);
Group101.FdChildren.Add(Script103);
ColorInterpolator106 := TColorInterpolatorNode.Create;
ColorInterpolator106.X3DName := 'ColorAnimator';
ColorInterpolator106.SetKey([0, 0.5, 1]);
ColorInterpolator106.SetKeyValue([Vector3(0.9412, 1, 1), Vector3(0.2941, 0, 0.5098), Vector3(0.9412, 1, 1)]);
Group101.FdChildren.Add(ColorInterpolator106);
TimeSensor107 := TTimeSensorNode.Create;
TimeSensor107.X3DName := 'ColorClock';
TimeSensor107.CycleInterval := 60;
TimeSensor107.Loop := True;
Group101.FdChildren.Add(TimeSensor107);
Group28.FdChildren.Add(Group101);
Shape108 := TShapeNode.Create;
Shape108.X3DName := 'TestShape1';
Appearance109 := TAppearanceNode.Create;
Appearance109.X3DName := 'TestAppearance1';
ProtoInstance110 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare31);
if ProtoInstance110.Field('description') <> nil then (ProtoInstance110.Field('description') as TSFString).Value := 'ArtDeco01Material can substitute for a Material node';
ProtoInstance110Inst := ProtoInstance110.Instantiate;
Appearance109.FdMaterial.Value := ProtoInstance110Inst;
Shape108.Appearance := Appearance109;
Sphere112 := TSphereNode.Create;
Sphere112.Radius := 0.001;
Shape108.Geometry := Sphere112;
Group28.FdChildren.Add(Shape108);
Shape113 := TShapeNode.Create;
Shape113.X3DName := 'TestShape2';
Appearance114 := TAppearanceNode.Create;
Appearance114.X3DName := 'TestAppearance2';
ProtoInstance115 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype29);
ProtoInstance115.X3DName := 'ArtDeco02MaterialDEF';
ProtoInstance115Inst := ProtoInstance115.Instantiate;
Appearance114.FdMaterial.Value := ProtoInstance115Inst;
Shape113.Appearance := Appearance114;
Cone116 := TConeNode.Create;
Cone116.Height := 0.001;
Cone116.BottomRadius := 0.001;
Shape113.Geometry := Cone116;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart8;
begin
Group28.FdChildren.Add(Shape113);
Shape117 := TShapeNode.Create;
Shape117.X3DName := 'TestShape3';
Appearance118 := TAppearanceNode.Create;
Appearance118.X3DName := 'TestAppearance3';
Appearance118.FdMaterial.Value := ProtoInstance115Inst;
Shape117.Appearance := Appearance118;
Cylinder120 := TCylinderNode.Create;
Cylinder120.Height := 0.001;
Cylinder120.Radius := 0.001;
Shape117.Geometry := Cylinder120;
Group28.FdChildren.Add(Shape117);
Inline121 := TInlineNode.Create;
Inline121.X3DName := 'inlineScene';
Inline121.SetUrl(['newScene.x3d', 'https://www.web3d.org/specifications/java/examples/newScene.x3d']);
Group28.FdChildren.Add(Inline121);
Group122 := TGroupNode.Create;
Group122.X3DName := 'DeclarativeGroupExample';
Shape123 := TShapeNode.Create;
Appearance124 := TAppearanceNode.Create;
Appearance124.X3DName := 'DeclarativeAppearanceExample';
ProtoInstance125 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance125.X3DName := 'MyMaterialModulator';
ProtoInstance125Inst := ProtoInstance125.Instantiate;
Appearance124.FdMaterial.Value := ProtoInstance125Inst;
Shape123.Appearance := Appearance124;
Cone126 := TConeNode.Create;
Cone126.Bottom := False;
Cone126.Height := 0.1;
Cone126.BottomRadius := 0.05;
Shape123.Geometry := Cone126;
Group122.FdChildren.Add(Shape123);
Group28.FdChildren.Add(Group122);
Group127 := TGroupNode.Create;
Group127.X3DName := 'TestFieldObjectsGroup';
Group28.FdChildren.Add(Group127);
Sound128 := TSoundNode.Create;
Sound128.Location := Vector3(0, 1.6, 0);
AudioClip129 := TAudioClipNode.Create;
AudioClip129.Description := 'chimes';
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart9;
begin
AudioClip129.SetUrl(['chimes.wav', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Sounds/AudioClip/chimes.wav']);
Sound128.Source := AudioClip129;
Group28.FdChildren.Add(Sound128);
Sound130 := TSoundNode.Create;
Sound130.Location := Vector3(0, 1.6, 0);
MovieTexture131 := TMovieTextureNode.Create;
MovieTexture131.Description := 'mpgsys.mpg from ConformanceNist suite';
MovieTexture131.SetUrl(['mpgsys.mpg', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/MovieTexture/mpgsys.mpg']);
Sound130.Source := MovieTexture131;
Group28.FdChildren.Add(Sound130);
Shape132 := TShapeNode.Create;
Shape132.X3DName := 'ExtrusionShape';
Appearance133 := TAppearanceNode.Create;
Appearance133.X3DName := 'TransparentAppearance';
Material134 := TMaterialNode.Create;
Material134.Transparency := 1;
Appearance133.Material := Material134;
Shape132.Appearance := Appearance133;
Extrusion135 := TExtrusionNode.Create;
Extrusion135.X3DName := 'ExampleExtrusion';
Shape132.Geometry := Extrusion135;
Group28.FdChildren.Add(Shape132);
Group136 := TGroupNode.Create;
ProtoInstance137 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare54);
ProtoInstance137.X3DName := 'Proto1';
if ProtoInstance137.Field('description') <> nil then (ProtoInstance137.Field('description') as TSFString).Value := 'testing 1 2 3';
ProtoInstance137Inst := ProtoInstance137.Instantiate;
Group136.FdChildren.Add(ProtoInstance137Inst);
Group139 := TGroupNode.Create;
Group139.X3DName := 'Node2';
Group136.FdChildren.Add(Group139);
ProtoInstance140 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare54);
ProtoInstance140.X3DName := 'Proto3';
ProtoInstance140Inst := ProtoInstance140.Instantiate;
Group136.FdChildren.Add(ProtoInstance140Inst);
Transform141 := TTransformNode.Create;
Transform141.X3DName := 'Node4';
Group136.FdChildren.Add(Transform141);
Group28.FdChildren.Add(Group136);
Shape142 := TShapeNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart10;
begin
Appearance143 := TAppearanceNode.Create;
ProgramShader144 := TProgramShaderNode.Create;
ProgramShader144.X3DName := 'TestShader1';
ShaderProgram145 := TShaderProgramNode.Create;
ShaderProgram145.X3DName := 'TestShader2';
ProgramShader144.FdPrograms.Add(ShaderProgram145);
Appearance143.FdShaders.Add(ProgramShader144);
ProtoInstance146 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare59);
ProtoInstance146.X3DName := 'TestShader3';
ProtoInstance146Inst := ProtoInstance146.Instantiate;
Appearance143.FdShaders.Add(ProtoInstance146Inst);
ComposedShader147 := TComposedShaderNode.Create;
ComposedShader147.X3DName := 'TestShader4';
ShaderPart148 := TShaderPartNode.Create;
ShaderPart148.X3DName := 'TestShader5';
ComposedShader147.FdParts.Add(ShaderPart148);
Appearance143.FdShaders.Add(ComposedShader147);
Shape142.Appearance := Appearance143;
Group28.FdChildren.Add(Shape142);
Transform149 := TTransformNode.Create;
Transform149.X3DName := 'SpecialtyNodes';
CADLayer150 := TCADLayerNode.Create;
CADAssembly151 := TCADAssemblyNode.Create;
CADPart152 := TCADPartNode.Create;
CADFace153 := TCADFaceNode.Create;
CADPart152.FdChildren.Add(CADFace153);
CADAssembly151.FdChildren.Add(CADPart152);
CADLayer150.FdChildren.Add(CADAssembly151);
Transform149.FdChildren.Add(CADLayer150);
EspduTransform154 := TEspduTransformNode.Create;
Transform149.FdChildren.Add(EspduTransform154);
ReceiverPdu155 := TReceiverPduNode.Create;
Transform149.FdChildren.Add(ReceiverPdu155);
SignalPdu156 := TSignalPduNode.Create;
Transform149.FdChildren.Add(SignalPdu156);
TransmitterPdu157 := TTransmitterPduNode.Create;
Transform149.FdChildren.Add(TransmitterPdu157);
DISEntityManager158 := TDISEntityManagerNode.Create;
DISEntityTypeMapping159 := TDISEntityTypeMappingNode.Create;
DISEntityManager158.FdChildren.Add(DISEntityTypeMapping159);
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart11;
begin
Transform149.FdChildren.Add(DISEntityManager158);
Group28.FdChildren.Add(Transform149);
EspduTransform160 := TEspduTransformNode.Create;
WorldInfo161 := TWorldInfoNode.Create;
EspduTransform160.FdChildren.Add(WorldInfo161);
Group28.FdChildren.Add(EspduTransform160);
ReceiverPdu162 := TReceiverPduNode.Create;
Group28.FdChildren.Add(ReceiverPdu162);
SignalPdu163 := TSignalPduNode.Create;
Group28.FdChildren.Add(SignalPdu163);
TransmitterPdu164 := TTransmitterPduNode.Create;
Group28.FdChildren.Add(TransmitterPdu164);
DISEntityManager165 := TDISEntityManagerNode.Create;
DISEntityTypeMapping166 := TDISEntityTypeMappingNode.Create;
DISEntityManager165.FdChildren.Add(DISEntityTypeMapping166);
Group28.FdChildren.Add(DISEntityManager165);
LoadSensor167 := TLoadSensorNode.Create;
LoadSensor167.FdWatchList.Add(Anchor74);
LoadSensor167.FdWatchList.Add(Inline121);
DISEntityTypeMapping170 := TDISEntityTypeMappingNode.Create;
LoadSensor167.FdWatchList.Add(DISEntityTypeMapping170);
GeoMetadata171 := TGeoMetadataNode.Create;
LoadSensor167.FdWatchList.Add(GeoMetadata171);
AudioClip172 := TAudioClipNode.Create;
LoadSensor167.FdWatchList.Add(AudioClip172);
ImageCubeMapTexture173 := TImageCubeMapTextureNode.Create;
LoadSensor167.FdWatchList.Add(ImageCubeMapTexture173);
ImageTexture3D174 := TImageTexture3DNode.Create;
LoadSensor167.FdWatchList.Add(ImageTexture3D174);
ImageTexture175 := TImageTextureNode.Create;
LoadSensor167.FdWatchList.Add(ImageTexture175);
MovieTexture176 := TMovieTextureNode.Create;
LoadSensor167.FdWatchList.Add(MovieTexture176);
Script177 := TScriptNode.Create;
Script177.X3DName := 'DummyScript';
Script177.SetUrl(['compiled:' + LineEnding +
  '']);
LoadSensor167.FdWatchList.Add(Script177);
PackagedShader178 := TPackagedShaderNode.Create;
LoadSensor167.FdWatchList.Add(PackagedShader178);
ShaderPart179 := TShaderPartNode.Create;
end;

procedure InitSmokeTestProgramOutput_CommandLineUnzippedPart12;
begin
LoadSensor167.FdWatchList.Add(ShaderPart179);
ShaderProgram180 := TShaderProgramNode.Create;
LoadSensor167.FdWatchList.Add(ShaderProgram180);
Group28.FdChildren.Add(LoadSensor167);
OrthoViewpoint181 := TOrthoViewpointNode.Create;
OrthoViewpoint181.X3DName := 'SpecialTestOrthoViewpoint';
OrthoViewpoint181.SetFieldOfView([1, 3, 2, 4]);
Group28.FdChildren.Add(OrthoViewpoint181);
Import182 := TX3DImport.Create;
Import182.InlineNodeName := 'inlineScene';
Import182.ImportedNodeName := 'WorldInfoDEF';
Import182.ImportedNodeAlias := 'WorldInfoDEF2';
X3D0.AddImport(Import182);
{ ROUTE OrbitClock.fraction_changed TO BoxPathAnimator.set_fraction }
Group28.AddRoute(TimeSensor86.AnyEvent('fraction_changed', True), PositionInterpolator85.EventSet_fraction);
{ ROUTE BoxPathAnimator.value_changed TO LogoGeometryTransform.set_translation }
Group28.AddRoute(PositionInterpolator85.AnyEvent('value_changed', True), Transform73.FdTranslation.EventIn);
{ ROUTE SpinClock.fraction_changed TO SpinInterpolator.set_fraction }
Group28.AddRoute(TimeSensor100.AnyEvent('fraction_changed', True), OrientationInterpolator99.EventSet_fraction);
{ ROUTE SpinInterpolator.value_changed TO TextTransform.set_rotation }
Group28.AddRoute(OrientationInterpolator99.AnyEvent('value_changed', True), Transform87.FdRotation.EventIn);
{ ROUTE colorTypeConversionScript.colorsOutput TO GradualBackground.set_skyColor }
Group28.AddRoute(FieldVal105, Background102.FdSkyColor.EventIn);
{ ROUTE ColorAnimator.value_changed TO colorTypeConversionScript.colorInput }
Group28.AddRoute(ColorInterpolator106.AnyEvent('value_changed', True), FieldVal104);
{ ROUTE ColorClock.fraction_changed TO ColorAnimator.set_fraction }
Group28.AddRoute(TimeSensor107.AnyEvent('fraction_changed', True), ColorInterpolator106.EventSet_fraction);
X3D0.ExportNode(WorldInfo68, 'WorldInfoDEF3');
X3D0.AddChildren([Group28]);
end;

function CreateSmokeTestProgramOutput_CommandLineUnzipped: TX3DRootNode;
var
  Binder: TSmokeTestProgramOutput_CommandLineUnzippedScriptBinder;
  _i: Integer;
begin
  EnableBlockingDownloads := True;
  for _i := 0 to High(CompiledScript49List) do
    FreeAndNil(CompiledScript49List[_i]);
  SetLength(CompiledScript49List, 0);
  for _i := 0 to High(CompiledScript103List) do
    FreeAndNil(CompiledScript103List[_i]);
  SetLength(CompiledScript103List, 0);
  for _i := 0 to High(CompiledScript177List) do
    FreeAndNil(CompiledScript177List[_i]);
  SetLength(CompiledScript177List, 0);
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
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript49List) do
  begin
    CompiledScript49List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript49List[_i].Initialized) then
      CompiledScript49List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript103List) do
  begin
    CompiledScript103List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript177List) do
  begin
    CompiledScript177List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachSmokeTestProgramOutput_CommandLineUnzippedScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript49List) do
  begin
    CompiledScript49List[_i].Detach;
    FreeAndNil(CompiledScript49List[_i]);
  end;
  SetLength(CompiledScript49List, 0);
  for _i := 0 to High(CompiledScript103List) do
  begin
    CompiledScript103List[_i].Detach;
    FreeAndNil(CompiledScript103List[_i]);
  end;
  SetLength(CompiledScript103List, 0);
  for _i := 0 to High(CompiledScript177List) do
  begin
    CompiledScript177List[_i].Detach;
    FreeAndNil(CompiledScript177List[_i]);
  end;
  SetLength(CompiledScript177List, 0);
end;

procedure UpdateSmokeTestProgramOutput_CommandLineUnzippedScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript49List) do
    CompiledScript49List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript103List) do
    CompiledScript103List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript177List) do
    CompiledScript177List[_i].Update(SecondsPassed);
end;

function HandleKeySmokeTestProgramOutput_CommandLineUnzippedScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript49List) > 0 do
  begin
    FreeAndNil(CompiledScript49List[High(CompiledScript49List)]);
    SetLength(CompiledScript49List, Length(CompiledScript49List) - 1);
  end;
  while Length(CompiledScript103List) > 0 do
  begin
    FreeAndNil(CompiledScript103List[High(CompiledScript103List)]);
    SetLength(CompiledScript103List, Length(CompiledScript103List) - 1);
  end;
  while Length(CompiledScript177List) > 0 do
  begin
    FreeAndNil(CompiledScript177List[High(CompiledScript177List)]);
    SetLength(CompiledScript177List, Length(CompiledScript177List) - 1);
  end;
end.
