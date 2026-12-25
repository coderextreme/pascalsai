unit bumpyx_itesliders_sai;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbumpyx_itesliders_sai: TX3DRootNode;
procedure Registerbumpyx_itesliders_saiScripts(const Scene: TCastleSceneCore);
procedure Detachbumpyx_itesliders_saiScripts;
procedure Updatebumpyx_itesliders_saiScripts(const SecondsPassed: Single);
function HandleKeybumpyx_itesliders_saiScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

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
  TScript39Script_JsTimerKind = (TScript39Script_tkSayLater, TScript39Script_tkDelayedBeep, TScript39Script_tkGeneric);
  TScript39Script_JsTimer = record
    Id: Integer;
    Kind: TScript39Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript39Script_JsTimerArray = array of TScript39Script_JsTimer;
  TScript39Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript39Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript39Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript39Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript39Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript39Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript39Script_MFStringArray = array of String;
  TScript39Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FpetNames: TScript39Script_MFStringArray;
    FField_petNames: TMFString;
    FBack_petNames: TMFString;
    FDirty_petNames: Boolean;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    Fshader: TX3DNode;
    FField_shader: TSFNode;
    FBack_shader: TSFNode;
    FDirty_shader: Boolean;
    FprotoValue_changed: Single;
    FEvent_protoValue_changed: TX3DEvent;
    FBack_protoValue_changed: TSFFloat;
    FDirty_protoValue_changed: Boolean;
    FprotoText_changed: TScript39Script_MFStringArray;
    FEvent_protoText_changed: TX3DEvent;
    FBack_protoText_changed: TMFString;
    FDirty_protoText_changed: Boolean;
    FMasterGain: Single;
    FTimers: TScript39Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript39Script_JsBeepEvent;
    FOnSpeak: TScript39Script_JsSpeechEvent;
    FOnStopSpeech: TScript39Script_JsStopSpeechEvent;
    FOnSaveText: TScript39Script_JsSaveTextEvent;
    FOnApplyImport: TScript39Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript39Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript39Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript39Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript39Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript39Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript39Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript39Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript116Script_JsTimerKind = (TScript116Script_tkSayLater, TScript116Script_tkDelayedBeep, TScript116Script_tkGeneric);
  TScript116Script_JsTimer = record
    Id: Integer;
    Kind: TScript116Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript116Script_JsTimerArray = array of TScript116Script_JsTimer;
  TScript116Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript116Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript116Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript116Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript116Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript116Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript116Script_MFVec3Array = array of TVector3;
  TScript116Script_MFInt32Array = array of Int32;
  TScript116Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript116Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript116Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fa: Single;
    FField_a: TSFFloat;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    Fb: Single;
    FField_b: TSFFloat;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    Fc: Single;
    FField_c: TSFFloat;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    Fd: Single;
    FField_d: TSFFloat;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    FMasterGain: Single;
    FTimers: TScript116Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript116Script_JsBeepEvent;
    FOnSpeak: TScript116Script_JsSpeechEvent;
    FOnStopSpeech: TScript116Script_JsStopSpeechEvent;
    FOnSaveText: TScript116Script_JsSaveTextEvent;
    FOnApplyImport: TScript116Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript116Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript116Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript116Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript116Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript116Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript116Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript116Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript185Script_JsTimerKind = (TScript185Script_tkSayLater, TScript185Script_tkDelayedBeep, TScript185Script_tkGeneric);
  TScript185Script_JsTimer = record
    Id: Integer;
    Kind: TScript185Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript185Script_JsTimerArray = array of TScript185Script_JsTimer;
  TScript185Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript185Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript185Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript185Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript185Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript185Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript185Script_MFVec3Array = array of TVector3;
  TScript185Script_MFInt32Array = array of Int32;
  TScript185Script_MFFloatArray = array of Single;
  TScript185Script_MFStringArray = array of String;
  TScript185Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FMasterGain: Single;
    FTimers: TScript185Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript185Script_JsBeepEvent;
    FOnSpeak: TScript185Script_JsSpeechEvent;
    FOnStopSpeech: TScript185Script_JsStopSpeechEvent;
    FOnSaveText: TScript185Script_JsSaveTextEvent;
    FOnApplyImport: TScript185Script_JsApplyImportEvent;
    FScene: TCastleSceneCore;
    FNamedKeys: array of String;
    FNamedNodes: array of TX3DNode;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript185Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function X3DCreateNode(const AName: String): TX3DNode;
    function GetNodeString(const Node: TX3DNode; const FieldName: String): String;
    procedure X3DAddNamedNode(const AName: String; const ANode: TX3DNode);
    function GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    function GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
    function GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
    procedure SendNodeSFNode(const Node: TX3DNode; const EventName: String; const Val: TX3DNode; const Time: TX3DTime);
    procedure SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
    procedure SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
    procedure X3DPushNode(const Parent: TX3DNode; const FieldName: String; const Child: TX3DNode);
    function X3DGetNamedNode(const AName: String): TX3DNode;
    function JsSplit(const S, Sep: String): TScript185Script_MFStringArray;
    function FieldToMFString(const Field: TX3DField): TScript185Script_MFStringArray;
  public
    constructor Create(const AHandlerPrefix: String);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript185Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript185Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript185Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript185Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript185Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript185Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function AddHAnimJoint(const node: TX3DNode; const Time: TX3DTime): TX3DNode;
    procedure UpdateJointPosition(const node: TX3DNode; const hAnimJoint: TX3DNode; const Time: TX3DTime);
    procedure UpdateJointSphere(const node: TX3DNode; const hAnimSegment: TX3DNode; const Time: TX3DTime);
    function AddHAnimSegment(const link: String; const sourceNode: TX3DNode; const targetNode: TX3DNode; const Time: TX3DTime): TX3DNode;
    procedure AddChild(const node: TX3DNode; const value: TX3DNode; const Time: TX3DTime);
    function EnsureHumanoidExists(const nick: String; const humanoidGroup: TX3DNode; const Time: TX3DTime): TX3DNode;
    function X3d_serveravatar(const usernumber: Integer; const dml: TScript185Script_MFFloatArray; const allowedToken: TX3DNode; const Time: TX3DTime): Boolean;
    procedure AvatarData(Value: TX3DField; const Time: TX3DTime);
  end;

  Tbumpyx_itesliders_saiScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  ProtoDeclare16: TX3DPrototype;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFVec3f;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFVec3f;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFVec3f;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TMFString;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFFloat;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFString;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TMFString;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFNode;
  Group27: TGroupNode;
  Transform28: TTransformNode;
  Transform29: TTransformNode;
  PlaneSensor30: TPlaneSensorNode;
  Transform31: TTransformNode;
  TouchSensor32: TTouchSensorNode;
  Transform33: TTransformNode;
  Shape34: TShapeNode;
  Appearance35: TAppearanceNode;
  Material36: TMaterialNode;
  Text37: TTextNode;
  FontStyle38: TFontStyleNode;
  Script39: TScriptNode;
  FieldVal40: TSFFloat;
  FieldVal41: TMFString;
  FieldVal42: TSFString;
  FieldVal43: TSFNode;
  FieldVal44: TX3DEvent;
  FieldVal45: TX3DEvent;
  FieldVal46: TX3DEvent;
  CompiledScript39List: array of TScript39Script;
  LayerSet50: TLayerSetNode;
  Layer51: TLayerNode;
  NavigationInfo52: TNavigationInfoNode;
  DirectionalLight53: TDirectionalLightNode;
  DirectionalLight54: TDirectionalLightNode;
  Viewpoint55: TViewpointNode;
  Group56: TGroupNode;
  Transform57: TTransformNode;
  Shape58: TShapeNode;
  Appearance59: TAppearanceNode;
  Material60: TMaterialNode;
  Cylinder61: TCylinderNode;
  Transform62: TTransformNode;
  Shape63: TShapeNode;
  Appearance64: TAppearanceNode;
  Cone66: TConeNode;
  Transform67: TTransformNode;
  Shape68: TShapeNode;
  Appearance69: TAppearanceNode;
  Material70: TMaterialNode;
  Transform72: TTransformNode;
  Shape73: TShapeNode;
  Appearance74: TAppearanceNode;
  Transform77: TTransformNode;
  Shape78: TShapeNode;
  Appearance79: TAppearanceNode;
  Material80: TMaterialNode;
  Transform82: TTransformNode;
  Shape83: TShapeNode;
  Appearance84: TAppearanceNode;
  Transform87: TTransformNode;
  Background88: TBackgroundNode;
  Transform89: TTransformNode;
  Shape90: TShapeNode;
  Appearance91: TAppearanceNode;
  Material92: TMaterialNode;
  ComposedCubeMapTexture93: TComposedCubeMapTextureNode;
  ImageTexture94: TImageTextureNode;
  ImageTexture95: TImageTextureNode;
  ImageTexture96: TImageTextureNode;
  ImageTexture97: TImageTextureNode;
  ImageTexture98: TImageTextureNode;
  ImageTexture99: TImageTextureNode;
  ComposedShader100: TComposedShaderNode;
  ShaderPart101: TShaderPartNode;
  ShaderPart102: TShaderPartNode;
  FieldVal103: TX3DEvent;
  FieldVal104: TX3DEvent;
  FieldVal105: TX3DEvent;
  FieldVal106: TX3DEvent;
  FieldVal107: TX3DEvent;
  FieldVal108: TSFFloat;
  FieldVal109: TSFFloat;
  FieldVal110: TSFFloat;
  FieldVal111: TSFFloat;
  FieldVal112: TSFFloat;
  FieldVal113: TSFFloat;
  IndexedFaceSet114: TIndexedFaceSetNode;
  Coordinate115: TCoordinateNode;
  Script116: TScriptNode;
  FieldVal117: TMFVec3f;
  FieldVal118: TX3DEvent;
  FieldVal119: TSFFloat;
  FieldVal120: TSFFloat;
  FieldVal121: TSFFloat;
  FieldVal122: TSFFloat;
  FieldVal123: TSFFloat;
  FieldVal124: TSFFloat;
  CompiledScript116List: array of TScript116Script;
  LayoutLayer125: TLayoutLayerNode;
  Layout126: TLayoutNode;
  Viewport127: TViewportNode;
  Transform128: TTransformNode;
  Shape129: TShapeNode;
  Appearance130: TAppearanceNode;
  Material131: TMaterialNode;
  Box132: TBoxNode;
  Transform133: TTransformNode;
  Transform134: TTransformNode;
  Shape135: TShapeNode;
  Appearance136: TAppearanceNode;
  Material137: TMaterialNode;
  Text138: TTextNode;
  FontStyle139: TFontStyleNode;
  ProtoInstance140: TX3DPrototypeNode;
  ProtoInstance140Inst: TX3DNode;
  ProtoInstance144: TX3DPrototypeNode;
  ProtoInstance144Inst: TX3DNode;
  ProtoInstance151: TX3DPrototypeNode;
  ProtoInstance151Inst: TX3DNode;
  ProtoInstance159: TX3DPrototypeNode;
  ProtoInstance159Inst: TX3DNode;
  ProtoInstance167: TX3DPrototypeNode;
  ProtoInstance167Inst: TX3DNode;
  ProtoInstance175: TX3DPrototypeNode;
  ProtoInstance175Inst: TX3DNode;
  Layer183: TLayerNode;
  Viewpoint184: TViewpointNode;
  Script185: TScriptNode;
  FieldVal186: TX3DEvent;
  CompiledScript185List: array of TScript185Script;
  Group187: TGroupNode;
  Group188: TGroupNode;

constructor TScript39Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FprotoScale := 0.0;
  FField_protoScale := nil;
  FBack_protoScale := TSFFloat.Create(nil, False, 'protoScale', 0.0);
  FDirty_protoScale := False;
  FpetNames := nil;
  FField_petNames := nil;
  FBack_petNames := TMFString.CreateUndefined(nil, False, 'petNames');
  FDirty_petNames := False;
  FprotoParameterName := '';
  FField_protoParameterName := nil;
  FBack_protoParameterName := TSFString.Create(nil, False, 'protoParameterName', '');
  FDirty_protoParameterName := False;
  Fshader := nil;
  FField_shader := nil;
  FBack_shader := TSFNode.CreateUndefined(nil, False, 'shader');
  FDirty_shader := False;
  FprotoValue_changed := 0.0;
  FEvent_protoValue_changed := nil;
  FBack_protoValue_changed := TSFFloat.Create(nil, False, 'protoValue_changed', 0.0);
  FDirty_protoValue_changed := False;
  FprotoText_changed := nil;
  FEvent_protoText_changed := nil;
  FBack_protoText_changed := TMFString.CreateUndefined(nil, False, 'protoText_changed');
  FDirty_protoText_changed := False;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
  FField_petNames := AField_petNames;
  if AField_petNames <> nil then
  begin
    SetLength(FpetNames, AField_petNames.Items.Count);
    for _i := 0 to AField_petNames.Items.Count - 1 do
      FpetNames[_i] := AField_petNames.Items[_i];
  end;
  FField_protoParameterName := AField_protoParameterName;
  if AField_protoParameterName <> nil then FprotoParameterName := AField_protoParameterName.Value;
  FField_shader := AField_shader;
  if AField_shader <> nil then Fshader := AField_shader.Value;
  FEvent_protoValue_changed := AEvent_protoValue_changed;
  FEvent_protoText_changed := AEvent_protoText_changed;
end;

class function TScript39Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript39Script;
begin
  Result := TScript39Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('petNames') as TMFString, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.AnyEvent('protoValue_changed'), AScriptNode.AnyEvent('protoText_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript39Script.Destroy;
begin
  FreeAndNil(FBack_protoScale);
  FreeAndNil(FBack_petNames);
  FreeAndNil(FBack_protoParameterName);
  FreeAndNil(FBack_shader);
  FreeAndNil(FBack_protoValue_changed);
  FreeAndNil(FBack_protoText_changed);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript39Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript39Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_protoScale then
  begin
    FDirty_protoScale := False;
    if FField_protoScale <> nil then
    begin
      FField_protoScale.Value := FprotoScale;
      FBack_protoScale.Value := FprotoScale;
      if (FField_protoScale.ParentNode is TX3DNode) and (TX3DNode(FField_protoScale.ParentNode).Scene <> nil) then
        FField_protoScale.EventOut.Send(FBack_protoScale, TX3DNode(FField_protoScale.ParentNode).Scene.NextEventTime)
      else
        FField_protoScale.EventOut.Send(FBack_protoScale, Time);
    end;
  end;
  if FDirty_petNames then
  begin
    FDirty_petNames := False;
    if FField_petNames <> nil then
    begin
      FField_petNames.Items.Clear;
      FBack_petNames.Items.Clear;
      for _i := 0 to High(FpetNames) do
      begin
        FField_petNames.Items.Add(FpetNames[_i]);
        FBack_petNames.Items.Add(FpetNames[_i]);
      end;
      if (FField_petNames.ParentNode is TX3DNode) and (TX3DNode(FField_petNames.ParentNode).Scene <> nil) then
        FField_petNames.EventOut.Send(FBack_petNames, TX3DNode(FField_petNames.ParentNode).Scene.NextEventTime)
      else
        FField_petNames.EventOut.Send(FBack_petNames, Time);
    end;
  end;
  if FDirty_protoParameterName then
  begin
    FDirty_protoParameterName := False;
    if FField_protoParameterName <> nil then
    begin
      FField_protoParameterName.Value := FprotoParameterName;
      FBack_protoParameterName.Value := FprotoParameterName;
      if (FField_protoParameterName.ParentNode is TX3DNode) and (TX3DNode(FField_protoParameterName.ParentNode).Scene <> nil) then
        FField_protoParameterName.EventOut.Send(FBack_protoParameterName, TX3DNode(FField_protoParameterName.ParentNode).Scene.NextEventTime)
      else
        FField_protoParameterName.EventOut.Send(FBack_protoParameterName, Time);
    end;
  end;
  if FDirty_shader then
  begin
    FDirty_shader := False;
    if FField_shader <> nil then
    begin
      FField_shader.Value := Fshader;
      FBack_shader.Value := Fshader;
      if (FField_shader.ParentNode is TX3DNode) and (TX3DNode(FField_shader.ParentNode).Scene <> nil) then
        FField_shader.EventOut.Send(FBack_shader, TX3DNode(FField_shader.ParentNode).Scene.NextEventTime)
      else
        FField_shader.EventOut.Send(FBack_shader, Time);
    end;
  end;
  if FDirty_protoValue_changed then
  begin
    FDirty_protoValue_changed := False;
    if FEvent_protoValue_changed <> nil then
    begin
      FBack_protoValue_changed.Value := FprotoValue_changed;
      FEvent_protoValue_changed.Send(FBack_protoValue_changed, Time);
    end;
  end;
  if FDirty_protoText_changed then
  begin
    FDirty_protoText_changed := False;
    if FEvent_protoText_changed <> nil then
    begin
      FBack_protoText_changed.Items.Clear;
      for _i := 0 to High(FprotoText_changed) do FBack_protoText_changed.Items.Add(FprotoText_changed[_i]);
      FEvent_protoText_changed.Send(FBack_protoText_changed, Time);
    end;
  end;
end;

function TScript39Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript39Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript39Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript39Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript39Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript39Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript39Script.JsSpeechCancel;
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

function TScript39Script.JsSetTimeout(const AKind: TScript39Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript39Script.JsClearTimeout(const AId: Integer);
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

function TScript39Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript39Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript39Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript39Script.Consume(const E: String);
begin
end;

procedure TScript39Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript39Script_JsTimer;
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
      TScript39Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript39Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript39Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

function TScript39Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript39Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript39Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  scaled: Single;
  _mf0: TScript39Script_MFStringArray;
begin
  scaled := (TSFVec3f(Value)).Value.X * FprotoScale;
  if ((Fshader) <> nil) then
  begin
    SendNodeFloat(Fshader, FprotoParameterName, scaled, Time);
  end
  else
  begin
    WriteLn('SliderProto: no shaderNode for ' + FprotoParameterName);
  end;
  FprotoValue_changed := scaled;
  FDirty_protoValue_changed := True;
  SetLength(_mf0, 1);
  _mf0[0] := FprotoParameterName + '=' + JsToFixed(scaled, 2);
  FprotoText_changed := _mf0;
  FDirty_protoText_changed := True;
  FlushOutputs(Time);
end;

constructor TScript116Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fcoordinates := nil;
  FField_coordinates := nil;
  FBack_coordinates := TMFVec3f.CreateUndefined(nil, False, 'coordinates');
  FDirty_coordinates := False;
  FcoordIndexes := nil;
  FEvent_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fa := 0.0;
  FField_a := nil;
  FBack_a := TSFFloat.Create(nil, False, 'a', 0.0);
  FDirty_a := False;
  Fb := 0.0;
  FField_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  Fc := 0.0;
  FField_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  Fd := 0.0;
  FField_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
  FEvent_coordIndexes := AEvent_coordIndexes;
  FField_a := AField_a;
  if AField_a <> nil then Fa := AField_a.Value;
  FField_b := AField_b;
  if AField_b <> nil then Fb := AField_b.Value;
  FField_c := AField_c;
  if AField_c <> nil then Fc := AField_c.Value;
  FField_d := AField_d;
  if AField_d <> nil then Fd := AField_d.Value;
  FField_pdelta := AField_pdelta;
  if AField_pdelta <> nil then Fpdelta := AField_pdelta.Value;
  FField_tdelta := AField_tdelta;
  if AField_tdelta <> nil then Ftdelta := AField_tdelta.Value;
end;

class function TScript116Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript116Script;
begin
  Result := TScript116Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript116Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_a);
  FreeAndNil(FBack_b);
  FreeAndNil(FBack_c);
  FreeAndNil(FBack_d);
  FreeAndNil(FBack_pdelta);
  FreeAndNil(FBack_tdelta);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript116Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript116Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_coordinates then
  begin
    FDirty_coordinates := False;
    if FField_coordinates <> nil then
    begin
      FField_coordinates.Items.Clear;
      FBack_coordinates.Items.Clear;
      for _i := 0 to High(Fcoordinates) do
      begin
        FField_coordinates.Items.Add(Fcoordinates[_i]);
        FBack_coordinates.Items.Add(Fcoordinates[_i]);
      end;
      if (FField_coordinates.ParentNode is TX3DNode) and (TX3DNode(FField_coordinates.ParentNode).Scene <> nil) then
        FField_coordinates.EventOut.Send(FBack_coordinates, TX3DNode(FField_coordinates.ParentNode).Scene.NextEventTime)
      else
        FField_coordinates.EventOut.Send(FBack_coordinates, Time);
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
  if FDirty_a then
  begin
    FDirty_a := False;
    if FField_a <> nil then
    begin
      FField_a.Value := Fa;
      FBack_a.Value := Fa;
      if (FField_a.ParentNode is TX3DNode) and (TX3DNode(FField_a.ParentNode).Scene <> nil) then
        FField_a.EventOut.Send(FBack_a, TX3DNode(FField_a.ParentNode).Scene.NextEventTime)
      else
        FField_a.EventOut.Send(FBack_a, Time);
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FField_b <> nil then
    begin
      FField_b.Value := Fb;
      FBack_b.Value := Fb;
      if (FField_b.ParentNode is TX3DNode) and (TX3DNode(FField_b.ParentNode).Scene <> nil) then
        FField_b.EventOut.Send(FBack_b, TX3DNode(FField_b.ParentNode).Scene.NextEventTime)
      else
        FField_b.EventOut.Send(FBack_b, Time);
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FField_c <> nil then
    begin
      FField_c.Value := Fc;
      FBack_c.Value := Fc;
      if (FField_c.ParentNode is TX3DNode) and (TX3DNode(FField_c.ParentNode).Scene <> nil) then
        FField_c.EventOut.Send(FBack_c, TX3DNode(FField_c.ParentNode).Scene.NextEventTime)
      else
        FField_c.EventOut.Send(FBack_c, Time);
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FField_d <> nil then
    begin
      FField_d.Value := Fd;
      FBack_d.Value := Fd;
      if (FField_d.ParentNode is TX3DNode) and (TX3DNode(FField_d.ParentNode).Scene <> nil) then
        FField_d.EventOut.Send(FBack_d, TX3DNode(FField_d.ParentNode).Scene.NextEventTime)
      else
        FField_d.EventOut.Send(FBack_d, Time);
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FField_pdelta <> nil then
    begin
      FField_pdelta.Value := Fpdelta;
      FBack_pdelta.Value := Fpdelta;
      if (FField_pdelta.ParentNode is TX3DNode) and (TX3DNode(FField_pdelta.ParentNode).Scene <> nil) then
        FField_pdelta.EventOut.Send(FBack_pdelta, TX3DNode(FField_pdelta.ParentNode).Scene.NextEventTime)
      else
        FField_pdelta.EventOut.Send(FBack_pdelta, Time);
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FField_tdelta <> nil then
    begin
      FField_tdelta.Value := Ftdelta;
      FBack_tdelta.Value := Ftdelta;
      if (FField_tdelta.ParentNode is TX3DNode) and (TX3DNode(FField_tdelta.ParentNode).Scene <> nil) then
        FField_tdelta.EventOut.Send(FBack_tdelta, TX3DNode(FField_tdelta.ParentNode).Scene.NextEventTime)
      else
        FField_tdelta.EventOut.Send(FBack_tdelta, Time);
    end;
  end;
end;

function TScript116Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript116Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript116Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript116Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript116Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript116Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript116Script.JsSpeechCancel;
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

function TScript116Script.JsSetTimeout(const AKind: TScript116Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript116Script.JsClearTimeout(const AId: Integer);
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

function TScript116Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript116Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript116Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript116Script.Consume(const E: String);
begin
end;

procedure TScript116Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript116Script_JsTimer;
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
      TScript116Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript116Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript116Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript116Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  theta: Single;
  phi: Single;
  delta: Single;
  crds: TScript116Script_MFVec3Array;
  i: Integer;
  j: Integer;
  rho: Single;
  cis: TScript116Script_MFInt32Array;
begin
  FScriptInitialized := True;
  resolution := 300;
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (resolution - 1);
  crds := nil;
  for i := 0 to (resolution) - 1 do
  begin
    for j := 0 to (resolution) - 1 do
    begin
      rho := Fa + Fb * Cos(Fc * theta + Ftdelta) * Cos(Fd * phi + Fpdelta);
      SetLength(crds, Length(crds) + 1);
      crds[High(crds)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := crds;
  FDirty_coordinates := True;
  cis := nil;
  for i := 0 to (resolution - 1) - 1 do
  begin
    for j := 0 to (resolution - 1) - 1 do
    begin
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := i * resolution + j;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := i * resolution + j + 1;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := (i + 1) * resolution + j + 1;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := (i + 1) * resolution + j;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := -1;
    end;
  end;
  FcoordIndexes := cis;
  FDirty_coordIndexes := True;
  FlushOutputs(Time);
end;

constructor TScript185Script.Create(const AHandlerPrefix: String);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FScene := nil;
end;

class function TScript185Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript185Script;
begin
  Result := TScript185Script.Create(AHandlerPrefix);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript185Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript185Script.Detach;
begin
  FScriptNode := nil;
  FScene := nil;
    SetLength(FTimers, 0);
end;

procedure TScript185Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript185Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript185Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript185Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript185Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript185Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript185Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript185Script.JsSpeechCancel;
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

function TScript185Script.JsSetTimeout(const AKind: TScript185Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript185Script.JsClearTimeout(const AId: Integer);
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

function TScript185Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript185Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript185Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript185Script.Consume(const E: String);
begin
end;

procedure TScript185Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript185Script_JsTimer;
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
      TScript185Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript185Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript185Script.X3DCreateNode(const AName: String): TX3DNode;
begin
  if AName = 'HAnimJoint' then Result := THAnimJointNode.Create
  else if AName = 'Shape' then Result := TShapeNode.Create
  else if AName = 'Appearance' then Result := TAppearanceNode.Create
  else if AName = 'Material' then Result := TMaterialNode.Create
  else if AName = 'HAnimSegment' then Result := THAnimSegmentNode.Create
  else if AName = 'Transform' then Result := TTransformNode.Create
  else if AName = 'Sphere' then Result := TSphereNode.Create
  else if AName = 'LineSet' then Result := TLineSetNode.Create
  else if AName = 'Coordinate' then Result := TCoordinateNode.Create
  else if AName = 'HAnimHumanoid' then Result := THAnimHumanoidNode.Create
  else raise Exception.Create('createNode: unsupported node type ' + AName);
end;

function TScript185Script.GetNodeString(const Node: TX3DNode; const FieldName: String): String;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := '';
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFString then Result := TSFString(FOE).Value;
end;

procedure TScript185Script.X3DAddNamedNode(const AName: String; const ANode: TX3DNode);
var
  _i: Integer;
begin
  if ANode = nil then Exit;
  ANode.X3DName := AName;
  for _i := 0 to High(FNamedKeys) do
    if FNamedKeys[_i] = AName then
    begin
      FNamedNodes[_i] := ANode;
      Exit;
    end;
  SetLength(FNamedKeys, Length(FNamedKeys) + 1);
  SetLength(FNamedNodes, Length(FNamedNodes) + 1);
  FNamedKeys[High(FNamedKeys)] := AName;
  FNamedNodes[High(FNamedNodes)] := ANode;
end;

function TScript185Script.GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := 0.0;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFFloat then Result := TSFFloat(FOE).Value
  else if FOE is TSFDouble then Result := TSFDouble(FOE).Value
  else if FOE is TSFTime then Result := TSFTime(FOE).Value;
end;

procedure TScript185Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

function TScript185Script.GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFNode) and (Idx >= 0) and (Idx < TMFNode(FOE).Count) then
    Result := TMFNode(FOE)[Idx];
end;

function TScript185Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript185Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

procedure TScript185Script.SendNodeSFNode(const Node: TX3DNode; const EventName: String; const Val: TX3DNode; const Time: TX3DTime);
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
  if E is TSFNodeEvent then TSFNodeEvent(E).Send(Val, Time);
end;

procedure TScript185Script.SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
  Tmp: TMFVec3f;
  _i: Integer;
begin
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(EventName);
  if (FOE is TX3DField) and TX3DField(FOE).Exposed then
    E := TX3DField(FOE).EventIn
  else if FOE is TX3DEvent then
    E := TX3DEvent(FOE)
  else
  begin
    if FOE is TMFVec3f then
    begin
      TMFVec3f(FOE).Items.Clear;
      for _i := 0 to High(Val) do TMFVec3f(FOE).Items.Add(Val[_i]);
      TMFVec3f(FOE).Changed;
    end;
    Exit;
  end;
  Tmp := TMFVec3f.CreateUndefined(nil, False, EventName);
  try
    for _i := 0 to High(Val) do Tmp.Items.Add(Val[_i]);
    E.Send(Tmp, Time);
  finally
    FreeAndNil(Tmp);
  end;
end;

procedure TScript185Script.SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
  Tmp: TMFInt32;
  _i: Integer;
begin
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(EventName);
  if (FOE is TX3DField) and TX3DField(FOE).Exposed then
    E := TX3DField(FOE).EventIn
  else if FOE is TX3DEvent then
    E := TX3DEvent(FOE)
  else
  begin
    if FOE is TMFInt32 then
    begin
      TMFInt32(FOE).Items.Clear;
      for _i := 0 to High(Val) do TMFInt32(FOE).Items.Add(Val[_i]);
      TMFInt32(FOE).Changed;
    end;
    Exit;
  end;
  Tmp := TMFInt32.CreateUndefined(nil, False, EventName);
  try
    for _i := 0 to High(Val) do Tmp.Items.Add(Val[_i]);
    E.Send(Tmp, Time);
  finally
    FreeAndNil(Tmp);
  end;
end;

procedure TScript185Script.X3DPushNode(const Parent: TX3DNode; const FieldName: String; const Child: TX3DNode);
var
  FOE: TX3DFieldOrEvent;
begin
  if (Parent = nil) or (Child = nil) then Exit;
  FOE := Parent.FieldOrEvent(FieldName);
  if FOE is TMFNode then
    TMFNode(FOE).Add(Child)
  else if FOE is TSFNode then
    TSFNode(FOE).Value := Child;
end;

function TScript185Script.X3DGetNamedNode(const AName: String): TX3DNode;
var
  _i: Integer;
begin
  Result := nil;
  for _i := 0 to High(FNamedKeys) do
    if FNamedKeys[_i] = AName then
    begin
      Result := FNamedNodes[_i];
      Exit;
    end;
  if (FScene <> nil) and (FScene.RootNode <> nil) then
    Result := FScene.RootNode.FindNode(TX3DNode, AName);
  if Result = nil then
    raise Exception.Create('getNamedNode: no node named ' + AName);
end;

function TScript185Script.JsSplit(const S, Sep: String): TScript185Script_MFStringArray;
var
  CurPos, MatchPos, SepLen: Integer;
begin
  Result := nil;
  SepLen := Length(Sep);
  if SepLen = 0 then
  begin
    SetLength(Result, Length(S));
    for CurPos := 1 to Length(S) do
      Result[CurPos - 1] := S[CurPos];
    Exit;
  end;
  CurPos := 1;
  while True do
  begin
    MatchPos := Pos(Sep, Copy(S, CurPos, Length(S) - CurPos + 1));
    SetLength(Result, Length(Result) + 1);
    if MatchPos = 0 then
    begin
      Result[High(Result)] := Copy(S, CurPos, Length(S) - CurPos + 1);
      Break;
    end;
    Result[High(Result)] := Copy(S, CurPos, MatchPos - 1);
    CurPos := CurPos + MatchPos - 1 + SepLen;
  end;
end;

function TScript185Script.FieldToMFString(const Field: TX3DField): TScript185Script_MFStringArray;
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

procedure TScript185Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  FScene := Scene;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'avatarData', {$ifdef FPC}@{$endif}AvatarData);
end;

function TScript185Script.AddHAnimJoint(const node: TX3DNode; const Time: TX3DTime): TX3DNode;
var
  hAnimJoint: TX3DNode;
begin
  hAnimJoint := X3DCreateNode('HAnimJoint');
  X3DAddNamedNode(GetNodeString(node, 'id'), hAnimJoint);
  UpdateJointPosition(node, hAnimJoint, Time);
  Result := hAnimJoint;
  Exit;
end;

procedure TScript185Script.UpdateJointPosition(const node: TX3DNode; const hAnimJoint: TX3DNode; const Time: TX3DTime);
begin
  SendNodeVec3(hAnimJoint, 'center', Vector3(GetNodeFloat(node, 'x'), GetNodeFloat(node, 'y'), GetNodeFloat(node, 'z')), Time);
  SendNodeVec3(hAnimJoint, 'translation', Vector3(GetNodeFloat(node, 'offsetx'), GetNodeFloat(node, 'offsety'), GetNodeFloat(node, 'offsetz')), Time);
end;

procedure TScript185Script.UpdateJointSphere(const node: TX3DNode; const hAnimSegment: TX3DNode; const Time: TX3DTime);
begin
  SendNodeVec3(GetNodeSFNode(GetNodeSFNode(GetNodeMFNodeItem(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'children', 0), 'appearance'), 'material'), 'diffuseColor', Vector3(GetNodeFloat(node, 'red'), GetNodeFloat(node, 'green'), GetNodeFloat(node, 'blue')), Time);
  SendNodeVec3(GetNodeSFNode(GetNodeSFNode(GetNodeMFNodeItem(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'children', 0), 'appearance'), 'material'), 'emissiveColor', Vector3(GetNodeFloat(node, 'red'), GetNodeFloat(node, 'green'), GetNodeFloat(node, 'blue')), Time);
  SendNodeVec3(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'translation', Vector3(GetNodeFloat(node, 'x') + GetNodeFloat(node, 'offsetx'), GetNodeFloat(node, 'y') + GetNodeFloat(node, 'offsety'), GetNodeFloat(node, 'z') + GetNodeFloat(node, 'offsetz')), Time);
end;

function TScript185Script.AddHAnimSegment(const link: String; const sourceNode: TX3DNode; const targetNode: TX3DNode; const Time: TX3DTime): TX3DNode;
var
  shape: TX3DNode;
  appearance: TX3DNode;
  material: TX3DNode;
  hAnimSegment: TX3DNode;
  transform: TX3DNode;
  shape2: TX3DNode;
  appearance2: TX3DNode;
  material2: TX3DNode;
  sphere: TX3DNode;
  lineSet: TX3DNode;
  coordinate: TX3DNode;
  _mf0: TScript185Script_MFVec3Array;
  _mf1: TScript185Script_MFInt32Array;
begin
  shape := X3DCreateNode('Shape');
  appearance := X3DCreateNode('Appearance');
  material := X3DCreateNode('Material');
  hAnimSegment := X3DCreateNode('HAnimSegment');
  X3DAddNamedNode('trans' + link, hAnimSegment);
  transform := X3DCreateNode('Transform');
  shape2 := X3DCreateNode('Shape');
  appearance2 := X3DCreateNode('Appearance');
  material2 := X3DCreateNode('Material');
  sphere := X3DCreateNode('Sphere');
  SendNodeFloat(sphere, 'radius', 3, Time);
  SendNodeFloat(material2, 'transparency', 0.0, Time);
  SendNodeSFNode(appearance2, 'material', material2, Time);
  SendNodeSFNode(shape2, 'geometry', sphere, Time);
  SendNodeSFNode(shape2, 'appearance', appearance2, Time);
  AddChild(transform, shape2, Time);
  AddChild(hAnimSegment, transform, Time);
  SendNodeVec3(material, 'diffuseColor', Vector3(1.0, 1.0, 1.0), Time);
  SendNodeVec3(material, 'emissiveColor', Vector3(1.0, 1.0, 1.0), Time);
  SendNodeSFNode(appearance, 'material', material, Time);
  lineSet := X3DCreateNode('LineSet');
  coordinate := X3DCreateNode('Coordinate');
  if (((coordinate) <> nil)) and (True) then
  begin
    SetLength(_mf0, 2);
    _mf0[0] := Vector3(GetNodeFloat(sourceNode, 'x') + GetNodeFloat(sourceNode, 'offsetx'), GetNodeFloat(sourceNode, 'y') + GetNodeFloat(sourceNode, 'offsety'), GetNodeFloat(sourceNode, 'z') + GetNodeFloat(sourceNode, 'offsetz'));
    _mf0[1] := Vector3(GetNodeFloat(targetNode, 'x') + GetNodeFloat(targetNode, 'offsetx'), GetNodeFloat(targetNode, 'y') + GetNodeFloat(targetNode, 'offsety'), GetNodeFloat(targetNode, 'z') + GetNodeFloat(targetNode, 'offsetz'));
    SendNodeMFVec3(coordinate, 'point', _mf0, Time);
  end;
  X3DAddNamedNode('point' + link, coordinate);
  SendNodeSFNode(lineSet, 'coord', coordinate, Time);
  SetLength(_mf1, 1);
  _mf1[0] := 2;
  SendNodeMFInt32(lineSet, 'vertexCount', _mf1, Time);
  SendNodeSFNode(shape, 'appearance', appearance, Time);
  SendNodeSFNode(shape, 'geometry', lineSet, Time);
  AddChild(hAnimSegment, shape, Time);
  Result := hAnimSegment;
  Exit;
end;

procedure TScript185Script.AddChild(const node: TX3DNode; const value: TX3DNode; const Time: TX3DTime);
begin
  X3DPushNode(node, 'children', value);
end;

function TScript185Script.EnsureHumanoidExists(const nick: String; const humanoidGroup: TX3DNode; const Time: TX3DTime): TX3DNode;
var
  hAnimHumanoid: TX3DNode;
  humanoidDEF: String;
begin
  hAnimHumanoid := nil;
  humanoidDEF := nick + '_humanoid';
  try
    hAnimHumanoid := X3DGetNamedNode(humanoidDEF);
  except
    hAnimHumanoid := X3DCreateNode('HAnimHumanoid');
    X3DAddNamedNode(humanoidDEF, hAnimHumanoid);
    X3DPushNode(humanoidGroup, 'children', hAnimHumanoid);
  end;
  Result := hAnimHumanoid;
  Exit;
end;

function TScript185Script.X3d_serveravatar(const usernumber: Integer; const dml: TScript185Script_MFFloatArray; const allowedToken: TX3DNode; const Time: TX3DTime): Boolean;
var
  header: TScript185Script_MFStringArray;
  command: TScript185Script_MFStringArray;
  _fe_i_0: Integer;
  line: Single;
  index: Integer;
  header_command: TScript185Script_MFStringArray;
  timestamp: Integer;
  sequence: Integer;
  NICK: Integer;
  GEOMETRY: Integer;
  ID: Integer;
  SQL: Integer;
  RED: Integer;
  SOURCE: Integer;
  GREEN: Integer;
  TARGET: Integer;
  BLUE: Integer;
  X: Integer;
  Y: Integer;
  Z: Integer;
  OFFSET_X: Integer;
  OFFSET_Y: Integer;
  OFFSET_Z: Integer;
  nick_2: String;
  humanoidGroup: TX3DNode;
  hAnimHumanoid: TX3DNode;
  sql_2: String;
  link: String;
  coordinate: TX3DNode;
begin
  SetLength(header, 2);
  header[0] := '0';
  header[1] := '0';
  SetLength(command, 1);
  command[0] := 'DUMMY';
  for _fe_i_0 := 0 to (Length(dml)) - 1 do
  begin
    line := dml[_fe_i_0];
    index := _fe_i_0;
    header_command := line.split(',');
    if Length(header_command) = 1 then
    begin
      command := JsSplit(header_command[0], '|');
    end
    else if Length(header_command) = 2 then
    begin
      header := JsSplit(header_command[0], '|');
      command := JsSplit(header_command[1], '|');
    end;
    timestamp := StrToIntDef(SysUtils.Trim(header[0]), 0);
    sequence := StrToIntDef(SysUtils.Trim(header[1]), 0);
    NICK := 0;
    GEOMETRY := 1;
    ID := 2;
    SQL := 3;
    RED := 4;
    SOURCE := 4;
    GREEN := 5;
    TARGET := 5;
    BLUE := 6;
    X := 7;
    Y := 8;
    Z := 9;
    OFFSET_X := 10;
    OFFSET_Y := 11;
    OFFSET_Z := 12;
    nick_2 := command[NICK];
    if command[GEOMETRY] = 'J' then
    begin
      { Browser/DOM variable omitted: node }
      { Browser/DOM conditional omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      { Browser/DOM statement omitted }
      humanoidGroup := X3DGetNamedNode('humanoidGroup');
      hAnimHumanoid := EnsureHumanoidExists(nick_2, humanoidGroup, Time);
      { Browser/DOM variable omitted: hAnimJoint }
      try
        { Browser/DOM statement omitted }
      except
        { Browser/DOM statement omitted }
      end;
      { Browser/DOM conditional omitted }
      { Browser/DOM conditional omitted }
      { Browser/DOM conditional omitted }
    end
    else if command[GEOMETRY] = 'S' then
    begin
      { Browser/DOM variable omitted: sourceNode }
      { Browser/DOM variable omitted: targetNode }
      sql_2 := command[SQL];
      link := nick_2 + command[SOURCE] + command[TARGET];
      { Browser/DOM conditional omitted }
    end
    else
    begin
      WriteLn('DEBUG', line);
    end;
  end;
end;

procedure TScript185Script.AvatarData(Value: TX3DField; const Time: TX3DTime);
var
  _arg_value: TScript185Script_MFStringArray;
begin
  _arg_value := FieldToMFString(Value);
  X3d_serveravatar(0, _arg_value, nil, Time);
end;

procedure Tbumpyx_itesliders_saiScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script39_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript39List);
    Prefix := 'Script39_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript39List, Idx + 1);
    CompiledScript39List[Idx] := TScript39Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script116_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript116List);
    Prefix := 'Script116_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript116List, Idx + 1);
    CompiledScript116List[Idx] := TScript116Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script185_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript185List);
    Prefix := 'Script185_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'avatarData=' + Prefix + 'avatarData']);
    SetLength(CompiledScript185List, Idx + 1);
    CompiledScript185List[Idx] := TScript185Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initbumpyx_itesliders_saiPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'bumpyx_itesliders_sai.x3d';
X3D0.Meta['description'] := '*Bumpy flower with prototype sliders*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https://github.com/coderextreme/JSONverse/public/x3d/bumpyx_itesliders_sai.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.8, https://www.npmjs.com/package/x3d-tidy';
Group15 := TGroupNode.Create;
ProtoDeclare16 := CreateEmptyPrototype('SliderProto');
ProtoDeclare16.X3DName := 'SliderProto';
FieldVal18 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFVec3f.CreateUndefined(nil, True, 'transformTranslation');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFVec3f.CreateUndefined(nil, True, 'sensorTranslation');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl21);
end;

procedure Initbumpyx_itesliders_saiPart1;
begin
FieldVal22 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TMFString.CreateUndefined(nil, True, 'petNames');
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl25);
Group27 := TGroupNode.Create;
Transform28 := TTransformNode.Create;
Transform28.X3DName := 'protoSlider';
Transform29 := TTransformNode.Create;
Transform29.X3DName := 'protoTransform';
PlaneSensor30 := TPlaneSensorNode.Create;
PlaneSensor30.X3DName := 'protoSensor';
PlaneSensor30.Description := 'Grab with mouse to adjust slider';
PlaneSensor30.MaxPosition := Vector2(1, 0);
Transform29.FdChildren.Add(PlaneSensor30);
Transform31 := TTransformNode.Create;
TouchSensor32 := TTouchSensorNode.Create;
TouchSensor32.X3DName := 'protoTS';
Transform31.FdChildren.Add(TouchSensor32);
Transform29.FdChildren.Add(Transform31);
Transform33 := TTransformNode.Create;
Shape34 := TShapeNode.Create;
Appearance35 := TAppearanceNode.Create;
Material36 := TMaterialNode.Create;
Appearance35.Material := Material36;
end;

procedure Initbumpyx_itesliders_saiPart2;
begin
Shape34.Appearance := Appearance35;
Text37 := TTextNode.Create;
Text37.X3DName := 'protoText';
FontStyle38 := TFontStyleNode.Create;
FontStyle38.Size := 0.23;
Text37.FontStyle := FontStyle38;
Text37.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
Shape34.Geometry := Text37;
Transform33.FdChildren.Add(Shape34);
Transform29.FdChildren.Add(Transform33);
Transform29.FieldOrEvent('translation', True).IsClauseNamesAdd('transformTranslation');
Transform29.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
Transform28.FdChildren.Add(Transform29);
Transform28.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Group27.FdChildren.Add(Transform28);
Script39 := TScriptNode.Create;
Script39.X3DName := 'protoValueTransformerScript';
Script39.DirectOutput := True;
Script39.MustEvaluate := True;
FieldVal40 := TSFFloat.CreateUndefined(Script39, True, 'protoScale');
Script39.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TMFString.CreateUndefined(Script39, True, 'petNames');
Script39.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFString.CreateUndefined(Script39, True, 'protoParameterName');
Script39.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFNode.CreateUndefined(Script39, True, 'shader');
Script39.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFVec3f.CreateEvent(Script39, 'newTranslation', True);
Script39.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.CreateEvent(Script39, 'protoValue_changed', False);
Script39.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TMFString.CreateEvent(Script39, 'protoText_changed', False);
Script39.AddCustomFieldOrEvent(FieldVal46);
Script39.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script39.FieldOrEvent('petNames', True).IsClauseNamesAdd('petNames');
Script39.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script39.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script39.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script39_newTranslation']);
Group27.FdChildren.Add(Script39);
ProtoDeclare16.Node.FdChildren.Add(Group27);
end;

procedure Initbumpyx_itesliders_saiPart3;
begin
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
ProtoDeclare16.Node.AddRoute(PlaneSensor30.AnyEvent('translation_changed', True), Transform29.FdTranslation.EventIn);
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
ProtoDeclare16.Node.AddRoute(PlaneSensor30.AnyEvent('translation_changed', True), FieldVal44);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.set_string }
ProtoDeclare16.Node.AddRoute(FieldVal46, Text37.FdString.EventIn);
X3D0.AddPrototype(ProtoDeclare16);
LayerSet50 := TLayerSetNode.Create;
LayerSet50.ActiveLayer := 1;
LayerSet50.SetOrder([1, 2, 3]);
Layer51 := TLayerNode.Create;
NavigationInfo52 := TNavigationInfoNode.Create;
NavigationInfo52.SetType(['EXAMINE']);
NavigationInfo52.SetAvatarSize([0.25, 1.75, 0.75]);
Layer51.FdChildren.Add(NavigationInfo52);
DirectionalLight53 := TDirectionalLightNode.Create;
DirectionalLight53.AmbientIntensity := 0.2;
DirectionalLight53.Direction := Vector3(0, -1, 0);
Layer51.FdChildren.Add(DirectionalLight53);
DirectionalLight54 := TDirectionalLightNode.Create;
DirectionalLight54.AmbientIntensity := 0.2;
DirectionalLight54.Direction := Vector3(-1, -0.1, -1);
Layer51.FdChildren.Add(DirectionalLight54);
Viewpoint55 := TViewpointNode.Create;
Viewpoint55.Description := 'My Overview';
Viewpoint55.Position := Vector3(0, 1.75, 60);
Viewpoint55.FieldOfView := 1.570796;
Layer51.FdChildren.Add(Viewpoint55);
Group56 := TGroupNode.Create;
Transform57 := TTransformNode.Create;
Transform57.Translation := Vector3(25, 0, 0);
Transform57.Rotation := Vector4(0, 0, -1, 1.57);
Shape58 := TShapeNode.Create;
Appearance59 := TAppearanceNode.Create;
Material60 := TMaterialNode.Create;
Material60.X3DName := 'RED';
Material60.DiffuseColor := Vector3(1, 0, 0);
Material60.EmissiveColor := Vector3(1, 0, 0);
Appearance59.Material := Material60;
Shape58.Appearance := Appearance59;
end;

procedure Initbumpyx_itesliders_saiPart4;
begin
Cylinder61 := TCylinderNode.Create;
Cylinder61.X3DName := 'Shaft';
Cylinder61.Height := 50;
Cylinder61.Radius := 0.35;
Shape58.Geometry := Cylinder61;
Transform57.FdChildren.Add(Shape58);
Group56.FdChildren.Add(Transform57);
Transform62 := TTransformNode.Create;
Transform62.Translation := Vector3(50, 0, 0);
Transform62.Rotation := Vector4(0, 0, -1, 1.57);
Shape63 := TShapeNode.Create;
Appearance64 := TAppearanceNode.Create;
Appearance64.Material := Material60;
Shape63.Appearance := Appearance64;
Cone66 := TConeNode.Create;
Cone66.X3DName := 'Tip';
Cone66.Height := 3;
Cone66.BottomRadius := 0.8;
Shape63.Geometry := Cone66;
Transform62.FdChildren.Add(Shape63);
Group56.FdChildren.Add(Transform62);
Transform67 := TTransformNode.Create;
Transform67.Translation := Vector3(0, 25, 0);
Shape68 := TShapeNode.Create;
Appearance69 := TAppearanceNode.Create;
Material70 := TMaterialNode.Create;
Material70.X3DName := 'GREEN';
Material70.DiffuseColor := Vector3(0, 1, 0);
Material70.EmissiveColor := Vector3(0, 1, 0);
Appearance69.Material := Material70;
Shape68.Appearance := Appearance69;
Shape68.Geometry := Cylinder61;
Transform67.FdChildren.Add(Shape68);
Group56.FdChildren.Add(Transform67);
Transform72 := TTransformNode.Create;
Transform72.Translation := Vector3(0, 50, 0);
Shape73 := TShapeNode.Create;
Appearance74 := TAppearanceNode.Create;
Appearance74.Material := Material70;
Shape73.Appearance := Appearance74;
end;

procedure Initbumpyx_itesliders_saiPart5;
begin
Shape73.Geometry := Cone66;
Transform72.FdChildren.Add(Shape73);
Group56.FdChildren.Add(Transform72);
Transform77 := TTransformNode.Create;
Transform77.Translation := Vector3(0, 0, 25);
Transform77.Rotation := Vector4(1, 0, 0, 1.57);
Shape78 := TShapeNode.Create;
Appearance79 := TAppearanceNode.Create;
Material80 := TMaterialNode.Create;
Material80.X3DName := 'BLUE';
Material80.DiffuseColor := Vector3(0, 0, 1);
Material80.EmissiveColor := Vector3(0, 0, 1);
Appearance79.Material := Material80;
Shape78.Appearance := Appearance79;
Shape78.Geometry := Cylinder61;
Transform77.FdChildren.Add(Shape78);
Group56.FdChildren.Add(Transform77);
Transform82 := TTransformNode.Create;
Transform82.Translation := Vector3(0, 0, 50);
Transform82.Rotation := Vector4(1, 0, 0, 1.57);
Shape83 := TShapeNode.Create;
Appearance84 := TAppearanceNode.Create;
Appearance84.Material := Material80;
Shape83.Appearance := Appearance84;
Shape83.Geometry := Cone66;
Transform82.FdChildren.Add(Shape83);
Group56.FdChildren.Add(Transform82);
Layer51.FdChildren.Add(Group56);
Transform87 := TTransformNode.Create;
Transform87.X3DName := 'FlowerTransform';
Background88 := TBackgroundNode.Create;
Background88.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background88.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background88.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background88.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background88.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background88.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Transform87.FdChildren.Add(Background88);
Transform89 := TTransformNode.Create;
Shape90 := TShapeNode.Create;
end;

procedure Initbumpyx_itesliders_saiPart6;
begin
Appearance91 := TAppearanceNode.Create;
Material92 := TMaterialNode.Create;
Material92.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material92.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance91.Material := Material92;
ComposedCubeMapTexture93 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture93.X3DName := 'texture';
ImageTexture94 := TImageTextureNode.Create;
ImageTexture94.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture93.Front := ImageTexture94;
ImageTexture95 := TImageTextureNode.Create;
ImageTexture95.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture93.Back := ImageTexture95;
ImageTexture96 := TImageTextureNode.Create;
ImageTexture96.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture93.Left := ImageTexture96;
ImageTexture97 := TImageTextureNode.Create;
ImageTexture97.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture93.Right := ImageTexture97;
ImageTexture98 := TImageTextureNode.Create;
ImageTexture98.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture93.Top := ImageTexture98;
ImageTexture99 := TImageTextureNode.Create;
ImageTexture99.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture93.Bottom := ImageTexture99;
Appearance91.Texture := ComposedCubeMapTexture93;
ComposedShader100 := TComposedShaderNode.Create;
ComposedShader100.X3DName := 'x_iteShader';
ComposedShader100.Language := slGLSL;
ShaderPart101 := TShaderPartNode.Create;
ShaderPart101.SetUrl(['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ComposedShader100.FdParts.Add(ShaderPart101);
ShaderPart102 := TShaderPartNode.Create;
ShaderPart102.ShaderType := stFragment;
ShaderPart102.SetUrl(['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ComposedShader100.FdParts.Add(ShaderPart102);
FieldVal103 := TSFVec3f.CreateEvent(ComposedShader100, 'chromaticDispertion', True);
ComposedShader100.AddCustomFieldOrEvent(FieldVal103);
FieldVal104 := TSFNode.CreateEvent(ComposedShader100, 'cube', True);
ComposedShader100.AddCustomFieldOrEvent(FieldVal104);
end;

procedure Initbumpyx_itesliders_saiPart7;
begin
FieldVal105 := TSFFloat.CreateEvent(ComposedShader100, 'bias', True);
ComposedShader100.AddCustomFieldOrEvent(FieldVal105);
FieldVal106 := TSFFloat.CreateEvent(ComposedShader100, 'scale', True);
ComposedShader100.AddCustomFieldOrEvent(FieldVal106);
FieldVal107 := TSFFloat.CreateEvent(ComposedShader100, 'power', True);
ComposedShader100.AddCustomFieldOrEvent(FieldVal107);
FieldVal108 := TSFFloat.Create(ComposedShader100, True, 'a', 15);
ComposedShader100.AddCustomFieldOrEvent(FieldVal108);
FieldVal109 := TSFFloat.Create(ComposedShader100, True, 'b', 5);
ComposedShader100.AddCustomFieldOrEvent(FieldVal109);
FieldVal110 := TSFFloat.Create(ComposedShader100, True, 'c', 5);
ComposedShader100.AddCustomFieldOrEvent(FieldVal110);
FieldVal111 := TSFFloat.Create(ComposedShader100, True, 'd', 5);
ComposedShader100.AddCustomFieldOrEvent(FieldVal111);
FieldVal112 := TSFFloat.CreateUndefined(ComposedShader100, True, 'tdelta');
ComposedShader100.AddCustomFieldOrEvent(FieldVal112);
FieldVal113 := TSFFloat.CreateUndefined(ComposedShader100, True, 'pdelta');
ComposedShader100.AddCustomFieldOrEvent(FieldVal113);
Appearance91.FdShaders.Add(ComposedShader100);
Shape90.Appearance := Appearance91;
IndexedFaceSet114 := TIndexedFaceSetNode.Create;
IndexedFaceSet114.X3DName := 'Orbit';
IndexedFaceSet114.Convex := False;
Coordinate115 := TCoordinateNode.Create;
Coordinate115.X3DName := 'OrbitCoordinates';
IndexedFaceSet114.Coord := Coordinate115;
Shape90.Geometry := IndexedFaceSet114;
Transform89.FdChildren.Add(Shape90);
Transform87.FdChildren.Add(Transform89);
Layer51.FdChildren.Add(Transform87);
Script116 := TScriptNode.Create;
Script116.X3DName := 'OrbitScript';
FieldVal117 := TMFVec3f.CreateUndefined(Script116, True, 'coordinates');
Script116.AddCustomFieldOrEvent(FieldVal117);
FieldVal118 := TMFInt32.CreateEvent(Script116, 'coordIndexes', False);
Script116.AddCustomFieldOrEvent(FieldVal118);
FieldVal119 := TSFFloat.Create(Script116, True, 'a', 10);
Script116.AddCustomFieldOrEvent(FieldVal119);
FieldVal120 := TSFFloat.Create(Script116, True, 'b', 10);
Script116.AddCustomFieldOrEvent(FieldVal120);
end;

procedure Initbumpyx_itesliders_saiPart8;
begin
FieldVal121 := TSFFloat.Create(Script116, True, 'c', 2);
Script116.AddCustomFieldOrEvent(FieldVal121);
FieldVal122 := TSFFloat.Create(Script116, True, 'd', 2);
Script116.AddCustomFieldOrEvent(FieldVal122);
FieldVal123 := TSFFloat.CreateUndefined(Script116, True, 'pdelta');
Script116.AddCustomFieldOrEvent(FieldVal123);
FieldVal124 := TSFFloat.CreateUndefined(Script116, True, 'tdelta');
Script116.AddCustomFieldOrEvent(FieldVal124);
Script116.SetUrl(['compiled:' + LineEnding +
  'initialize=Script116_initialize']);
Layer51.FdChildren.Add(Script116);
LayerSet50.FdLayers.Add(Layer51);
LayoutLayer125 := TLayoutLayerNode.Create;
Layout126 := TLayoutNode.Create;
Layout126.SetAlign(['LEFT', 'BOTTOM']);
Layout126.SetOffset([-0.2, 0.19]);
Layout126.SetSize([0.4, 0.6]);
LayoutLayer125.Layout := Layout126;
Viewport127 := TViewportNode.Create;
LayoutLayer125.FdViewport.Value := Viewport127;
Transform128 := TTransformNode.Create;
Transform128.Translation := Vector3(0, 0, -3);
Shape129 := TShapeNode.Create;
Appearance130 := TAppearanceNode.Create;
Material131 := TMaterialNode.Create;
Material131.DiffuseColor := Vector3(0, 0, 0);
Material131.Transparency := 0.7;
Appearance130.Material := Material131;
Shape129.Appearance := Appearance130;
Box132 := TBoxNode.Create;
Box132.Size := Vector3(100, 100, 0.02);
Shape129.Geometry := Box132;
Transform128.FdChildren.Add(Shape129);
LayoutLayer125.FdChildren.Add(Transform128);
Transform133 := TTransformNode.Create;
Transform133.X3DName := 'equationTransform';
Transform134 := TTransformNode.Create;
Transform134.Translation := Vector3(0, 0, -20);
Shape135 := TShapeNode.Create;
Appearance136 := TAppearanceNode.Create;
Material137 := TMaterialNode.Create;
end;

procedure Initbumpyx_itesliders_saiPart9;
begin
Material137.DiffuseColor := Vector3(1, 1, 0);
Appearance136.Material := Material137;
Shape135.Appearance := Appearance136;
Text138 := TTextNode.Create;
Text138.X3DName := 'equation';
Text138.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle139 := TFontStyleNode.Create;
FontStyle139.Size := 0.09;
Text138.FontStyle := FontStyle139;
Shape135.Geometry := Text138;
Transform134.FdChildren.Add(Shape135);
Transform133.FdChildren.Add(Transform134);
LayoutLayer125.FdChildren.Add(Transform133);
ProtoInstance140 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance140.X3DName := 'aPI';
if ProtoInstance140.Field('petNames') <> nil then (ProtoInstance140.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if ProtoInstance140.Field('shaderNode') <> nil then (ProtoInstance140.Field('shaderNode') as TSFNode).Value := ComposedShader100;
ProtoInstance140Inst := ProtoInstance140.Instantiate;
LayoutLayer125.FdChildren.Add(ProtoInstance140Inst);
ProtoInstance144 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance144.X3DName := 'bPI';
if ProtoInstance144.Field('sliderTranslation') <> nil then (ProtoInstance144.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if ProtoInstance144.Field('textString') <> nil then (ProtoInstance144.Field('textString') as TMFString).Send(['b=']);
if ProtoInstance144.Field('parameterName') <> nil then (ProtoInstance144.Field('parameterName') as TSFString).Value := 'b';
if ProtoInstance144.Field('petNames') <> nil then (ProtoInstance144.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if ProtoInstance144.Field('shaderNode') <> nil then (ProtoInstance144.Field('shaderNode') as TSFNode).Value := ComposedShader100;
ProtoInstance144Inst := ProtoInstance144.Instantiate;
LayoutLayer125.FdChildren.Add(ProtoInstance144Inst);
ProtoInstance151 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance151.X3DName := 'cPI';
if ProtoInstance151.Field('sliderTranslation') <> nil then (ProtoInstance151.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if ProtoInstance151.Field('textString') <> nil then (ProtoInstance151.Field('textString') as TMFString).Send(['c=']);
if ProtoInstance151.Field('parameterScale') <> nil then (ProtoInstance151.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance151.Field('parameterName') <> nil then (ProtoInstance151.Field('parameterName') as TSFString).Value := 'c';
if ProtoInstance151.Field('petNames') <> nil then (ProtoInstance151.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if ProtoInstance151.Field('shaderNode') <> nil then (ProtoInstance151.Field('shaderNode') as TSFNode).Value := ComposedShader100;
ProtoInstance151Inst := ProtoInstance151.Instantiate;
LayoutLayer125.FdChildren.Add(ProtoInstance151Inst);
ProtoInstance159 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance159.X3DName := 'dPI';
end;

procedure Initbumpyx_itesliders_saiPart10;
begin
if ProtoInstance159.Field('sliderTranslation') <> nil then (ProtoInstance159.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if ProtoInstance159.Field('textString') <> nil then (ProtoInstance159.Field('textString') as TMFString).Send(['d=']);
if ProtoInstance159.Field('parameterScale') <> nil then (ProtoInstance159.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance159.Field('parameterName') <> nil then (ProtoInstance159.Field('parameterName') as TSFString).Value := 'd';
if ProtoInstance159.Field('petNames') <> nil then (ProtoInstance159.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if ProtoInstance159.Field('shaderNode') <> nil then (ProtoInstance159.Field('shaderNode') as TSFNode).Value := ComposedShader100;
ProtoInstance159Inst := ProtoInstance159.Instantiate;
LayoutLayer125.FdChildren.Add(ProtoInstance159Inst);
ProtoInstance167 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance167.X3DName := 'tdeltaPI';
if ProtoInstance167.Field('sliderTranslation') <> nil then (ProtoInstance167.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if ProtoInstance167.Field('textString') <> nil then (ProtoInstance167.Field('textString') as TMFString).Send(['tdelta=']);
if ProtoInstance167.Field('parameterScale') <> nil then (ProtoInstance167.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance167.Field('parameterName') <> nil then (ProtoInstance167.Field('parameterName') as TSFString).Value := 'tdelta';
if ProtoInstance167.Field('petNames') <> nil then (ProtoInstance167.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if ProtoInstance167.Field('shaderNode') <> nil then (ProtoInstance167.Field('shaderNode') as TSFNode).Value := ComposedShader100;
ProtoInstance167Inst := ProtoInstance167.Instantiate;
LayoutLayer125.FdChildren.Add(ProtoInstance167Inst);
ProtoInstance175 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
ProtoInstance175.X3DName := 'pdeltaPI';
if ProtoInstance175.Field('sliderTranslation') <> nil then (ProtoInstance175.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if ProtoInstance175.Field('textString') <> nil then (ProtoInstance175.Field('textString') as TMFString).Send(['pdelta=']);
if ProtoInstance175.Field('parameterScale') <> nil then (ProtoInstance175.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance175.Field('parameterName') <> nil then (ProtoInstance175.Field('parameterName') as TSFString).Value := 'pdelta';
if ProtoInstance175.Field('petNames') <> nil then (ProtoInstance175.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if ProtoInstance175.Field('shaderNode') <> nil then (ProtoInstance175.Field('shaderNode') as TSFNode).Value := ComposedShader100;
ProtoInstance175Inst := ProtoInstance175.Instantiate;
LayoutLayer125.FdChildren.Add(ProtoInstance175Inst);
LayerSet50.FdLayers.Add(LayoutLayer125);
Layer183 := TLayerNode.Create;
Viewpoint184 := TViewpointNode.Create;
Viewpoint184.Description := 'My Humanoids';
Viewpoint184.Position := Vector3(0, 1.75, 80);
Viewpoint184.FieldOfView := 1.570796;
Layer183.FdChildren.Add(Viewpoint184);
Script185 := TScriptNode.Create;
Script185.X3DName := 'HumanoidScript';
Script185.DirectOutput := True;
Script185.MustEvaluate := True;
FieldVal186 := TMFString.CreateEvent(Script185, 'avatarData', True);
end;

procedure Initbumpyx_itesliders_saiPart11;
begin
Script185.AddCustomFieldOrEvent(FieldVal186);
Script185.SetUrl(['compiled:' + LineEnding +
  'avatarData=Script185_avatarData']);
Layer183.FdChildren.Add(Script185);
Group187 := TGroupNode.Create;
Group187.X3DName := 'humanoidGroup';
Group188 := TGroupNode.Create;
Group187.FdChildren.Add(Group188);
Layer183.FdChildren.Add(Group187);
LayerSet50.FdLayers.Add(Layer183);
Group15.FdChildren.Add(LayerSet50);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
Group15.AddRoute(FieldVal118, IndexedFaceSet114.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates_changed TO OrbitCoordinates.set_point }
Group15.AddRoute(FieldVal117.EventOut, Coordinate115.FdPoint.EventIn);
X3D0.AddChildren([Group15]);
end;

function Createbumpyx_itesliders_sai: TX3DRootNode;
var
  Binder: Tbumpyx_itesliders_saiScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript39List) do
    FreeAndNil(CompiledScript39List[_i]);
  SetLength(CompiledScript39List, 0);
  for _i := 0 to High(CompiledScript116List) do
    FreeAndNil(CompiledScript116List[_i]);
  SetLength(CompiledScript116List, 0);
  for _i := 0 to High(CompiledScript185List) do
    FreeAndNil(CompiledScript185List[_i]);
  SetLength(CompiledScript185List, 0);
  Initbumpyx_itesliders_saiPart0;
  Initbumpyx_itesliders_saiPart1;
  Initbumpyx_itesliders_saiPart2;
  Initbumpyx_itesliders_saiPart3;
  Initbumpyx_itesliders_saiPart4;
  Initbumpyx_itesliders_saiPart5;
  Initbumpyx_itesliders_saiPart6;
  Initbumpyx_itesliders_saiPart7;
  Initbumpyx_itesliders_saiPart8;
  Initbumpyx_itesliders_saiPart9;
  Initbumpyx_itesliders_saiPart10;
  Initbumpyx_itesliders_saiPart11;
  Binder := Tbumpyx_itesliders_saiScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerbumpyx_itesliders_saiScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript39List) do
  begin
    CompiledScript39List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript116List) do
  begin
    CompiledScript116List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript116List[_i].Initialized) then
      CompiledScript116List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript185List) do
  begin
    CompiledScript185List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachbumpyx_itesliders_saiScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript39List) do
  begin
    CompiledScript39List[_i].Detach;
    FreeAndNil(CompiledScript39List[_i]);
  end;
  SetLength(CompiledScript39List, 0);
  for _i := 0 to High(CompiledScript116List) do
  begin
    CompiledScript116List[_i].Detach;
    FreeAndNil(CompiledScript116List[_i]);
  end;
  SetLength(CompiledScript116List, 0);
  for _i := 0 to High(CompiledScript185List) do
  begin
    CompiledScript185List[_i].Detach;
    FreeAndNil(CompiledScript185List[_i]);
  end;
  SetLength(CompiledScript185List, 0);
end;

procedure Updatebumpyx_itesliders_saiScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript39List) do
    CompiledScript39List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript116List) do
    CompiledScript116List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript185List) do
    CompiledScript185List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyx_itesliders_saiScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript39List) > 0 do
  begin
    FreeAndNil(CompiledScript39List[High(CompiledScript39List)]);
    SetLength(CompiledScript39List, Length(CompiledScript39List) - 1);
  end;
  while Length(CompiledScript116List) > 0 do
  begin
    FreeAndNil(CompiledScript116List[High(CompiledScript116List)]);
    SetLength(CompiledScript116List, Length(CompiledScript116List) - 1);
  end;
  while Length(CompiledScript185List) > 0 do
  begin
    FreeAndNil(CompiledScript185List[High(CompiledScript185List)]);
    SetLength(CompiledScript185List, Length(CompiledScript185List) - 1);
  end;
end.
