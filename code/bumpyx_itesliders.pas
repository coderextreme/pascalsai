unit bumpyx_itesliders;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbumpyx_itesliders: TX3DRootNode;
procedure Registerbumpyx_iteslidersScripts(const Scene: TCastleSceneCore);
procedure Detachbumpyx_iteslidersScripts;
procedure Updatebumpyx_iteslidersScripts(const SecondsPassed: Single);
function HandleKeybumpyx_iteslidersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions, CastleLog;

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
  TScript84Script_JsTimerKind = (TScript84Script_tkSayLater, TScript84Script_tkDelayedBeep, TScript84Script_tkGeneric);
  TScript84Script_JsTimer = record
    Id: Integer;
    Kind: TScript84Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript84Script_JsTimerArray = array of TScript84Script_JsTimer;
  TScript84Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript84Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript84Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript84Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript84Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript84Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript84Script_MFVec3Array = array of TVector3;
  TScript84Script_MFInt32Array = array of Int32;
  TScript84Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript84Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FFlushing_coordinates: Boolean;
    FcoordIndexes: TScript84Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fa: Single;
    FField_a: TSFFloat;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    FFlushing_a: Boolean;
    Fb: Single;
    FField_b: TSFFloat;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    FFlushing_b: Boolean;
    Fc: Single;
    FField_c: TSFFloat;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    FFlushing_c: Boolean;
    Fd: Single;
    FField_d: TSFFloat;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    FFlushing_d: Boolean;
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    FFlushing_pdelta: Boolean;
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    FFlushing_tdelta: Boolean;
    FMasterGain: Single;
    FTimers: TScript84Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript84Script_JsBeepEvent;
    FOnSpeak: TScript84Script_JsSpeechEvent;
    FOnStopSpeech: TScript84Script_JsStopSpeechEvent;
    FOnSaveText: TScript84Script_JsSaveTextEvent;
    FOnApplyImport: TScript84Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript84Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript84Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript84Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript84Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript84Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript84Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript84Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript133Script_JsTimerKind = (TScript133Script_tkSayLater, TScript133Script_tkDelayedBeep, TScript133Script_tkGeneric);
  TScript133Script_JsTimer = record
    Id: Integer;
    Kind: TScript133Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript133Script_JsTimerArray = array of TScript133Script_JsTimer;
  TScript133Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript133Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript133Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript133Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript133Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript133Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript133Script_MFStringArray = array of String;
  TScript133Script_MFFloatArray = array of Single;
  TScript133Script_StrNodePair = record
    Key: String;
    Val: TX3DNode;
  end;
  TScript133Script_StrNodeMap = array of TScript133Script_StrNodePair;
  TScript133Script_Rec0 = record
    Session_Petname: String;
    Session_Token: String;
    Session_Type: Single;
    Session_Link: Single;
  end;
  TScript133Script_Rec1 = record
    value: String;
    text: String;
  end;
  TScript133Script_Rec2 = record
    value: Single;
    text: Single;
  end;
  TScript133Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FFlushing_protoScale: Boolean;
    FpetNames: TScript133Script_MFStringArray;
    FField_petNames: TMFString;
    FBack_petNames: TMFString;
    FDirty_petNames: Boolean;
    FFlushing_petNames: Boolean;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    FFlushing_protoParameterName: Boolean;
    Fshader: TX3DNode;
    FField_shader: TSFNode;
    FBack_shader: TSFNode;
    FDirty_shader: Boolean;
    FFlushing_shader: Boolean;
    FprotoValue_changed: Single;
    FEvent_protoValue_changed: TX3DEvent;
    FBack_protoValue_changed: TSFFloat;
    FDirty_protoValue_changed: Boolean;
    FprotoText_changed: TScript133Script_MFStringArray;
    FEvent_protoText_changed: TX3DEvent;
    FBack_protoText_changed: TMFString;
    FDirty_protoText_changed: Boolean;
    Fx3duser: Single;
    FUserGlobalSessions: array of TScript133Script_Rec0;
    Fsession: Single;
    Fsessionname: Single;
    Fsocket: TX3DNode;
    FunpackedSessions: array of TScript133Script_Rec0;
    Fsessionnames: TScript133Script_MFStringArray;
    Fsessiontokens: TScript133Script_MFStringArray;
    FunpackedSession: TScript133Script_Rec0;
    Fusername: Single;
    Fsessiontoken: Single;
    Fsessionlink: Single;
    Foldsession: Single;
    Fsessions: Single;
    Fnoop: Single;
    Foption: Single;
    Fhref: String;
    Fi: Integer;
    Fusersessions: Single;
    FhAnimJoints: TScript133Script_StrNodeMap;
    FlinksShapes: TScript133Script_StrNodeMap;
    Fnodes: TScript133Script_MFFloatArray;
    FMasterGain: Single;
    FTimers: TScript133Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript133Script_JsBeepEvent;
    FOnSpeak: TScript133Script_JsSpeechEvent;
    FOnStopSpeech: TScript133Script_JsStopSpeechEvent;
    FOnSaveText: TScript133Script_JsSaveTextEvent;
    FOnApplyImport: TScript133Script_JsApplyImportEvent;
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
    function JsSetTimeout(const AKind: TScript133Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    function JsParseFloat(const S: String): Single;
    function X3DGetNamedNode(const AName: String): TX3DNode;
    function GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    function GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
    function MakeRec0(const A_Session_Petname: String; const A_Session_Token: String; const A_Session_Type: Single; const A_Session_Link: Single): TScript133Script_Rec0;
    function MakeRec1(const A_value: String; const A_text: String): TScript133Script_Rec1;
    function MakeRec2(const A_value: Single; const A_text: Single): TScript133Script_Rec2;
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript133Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript133Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript133Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript133Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript133Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript133Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure X3d_serverupdate(const usernumber: Single; const position: TScript133Script_MFFloatArray; const orientation: TScript133Script_MFFloatArray; const allowedToken: Single; const Time: TX3DTime);
    procedure Reconnect(const x3duser: TX3DNode; const Time: TX3DTime);
    function Token_test(const test_token: Single; const Time: TX3DTime): Boolean;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript206Script_JsTimerKind = (TScript206Script_tkSayLater, TScript206Script_tkDelayedBeep, TScript206Script_tkGeneric);
  TScript206Script_JsTimer = record
    Id: Integer;
    Kind: TScript206Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript206Script_JsTimerArray = array of TScript206Script_JsTimer;
  TScript206Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript206Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript206Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript206Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript206Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript206Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript206Script_MFNodeArray = array of TX3DNode;
  TScript206Script_MFVec3Array = array of TVector3;
  TScript206Script_MFInt32Array = array of Int32;
  TScript206Script_MFFloatArray = array of Single;
  TScript206Script_MFStringArray = array of String;
  TScript206Script_JsObject = class
    id: String;
    sql: String;
    red: Single;
    green: Single;
    blue: Single;
    x: Single;
    y: Single;
    z: Single;
    offsetx: Single;
    offsety: Single;
    offsetz: Single;
  end;
  TScript206Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fnodes: TX3DNode;
    Fn: TX3DNode;
    FhAnimJoints: TScript206Script_MFNodeArray;
    FlinksShapes: TScript206Script_MFNodeArray;
    FMasterGain: Single;
    FTimers: TScript206Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript206Script_JsBeepEvent;
    FOnSpeak: TScript206Script_JsSpeechEvent;
    FOnStopSpeech: TScript206Script_JsStopSpeechEvent;
    FOnSaveText: TScript206Script_JsSaveTextEvent;
    FOnApplyImport: TScript206Script_JsApplyImportEvent;
    FScene: TCastleSceneCore;
    FNamedKeys: array of String;
    FNamedNodes: array of TX3DNode;
    FJsOwned: array of TScript206Script_JsObject;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript206Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function X3DCreateNode(const AName: String): TX3DNode;
    procedure X3DAddNamedNode(const AName: String; const ANode: TX3DNode);
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    function GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
    function GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
    procedure SendNodeSFNode(const Node: TX3DNode; const EventName: String; const Val: TX3DNode; const Time: TX3DTime);
    procedure SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
    procedure SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
    procedure X3DPushNode(const Parent: TX3DNode; const FieldName: String; const Child: TX3DNode);
    function X3DGetNamedNode(const AName: String): TX3DNode;
    function JsSplit(const S, Sep: String): TScript206Script_MFStringArray;
    function JsParseFloat(const S: String): Single;
    function GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
    function GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
    function NewJsObject: TScript206Script_JsObject;
    function FindObjectBy_id(const A: array of TScript206Script_JsObject; const V: String): TScript206Script_JsObject;
  public
    constructor Create(const AHandlerPrefix: String; const AField_nodes: TSFNode = nil; const AField_n: TSFNode = nil; const AField_hAnimJoints: TMFNode = nil; const AField_linksShapes: TMFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript206Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript206Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript206Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript206Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript206Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript206Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function AddHAnimJoint(const node: TScript206Script_JsObject; const Time: TX3DTime): TX3DNode;
    procedure UpdateJointPosition(const node: TScript206Script_JsObject; const hAnimJoint: TX3DNode; const Time: TX3DTime);
    procedure UpdateJointSphere(const node: TScript206Script_JsObject; const hAnimSegment: TX3DNode; const Time: TX3DTime);
    function AddHAnimSegment(const link: String; const sourceNode: TScript206Script_JsObject; const targetNode: TScript206Script_JsObject; const Time: TX3DTime): TX3DNode;
    procedure AddChild(const node: TX3DNode; const value: TX3DNode; const Time: TX3DTime);
    function EnsureHumanoidExists(const nick: String; const humanoidGroup: TX3DNode; const Time: TX3DTime): TX3DNode;
    function X3d_serveravatar(const usernumber: Single; const dml: TScript206Script_MFFloatArray; const allowedToken: Single; const Time: TX3DTime): Boolean;
    procedure Reconnect(const x3duser: TX3DNode; const Time: TX3DTime);
  end;

  Tbumpyx_iteslidersScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  LayerSet17: TLayerSetNode;
  Layer18: TLayerNode;
  NavigationInfo19: TNavigationInfoNode;
  DirectionalLight20: TDirectionalLightNode;
  DirectionalLight21: TDirectionalLightNode;
  Viewpoint22: TViewpointNode;
  Group23: TGroupNode;
  Transform24: TTransformNode;
  Shape25: TShapeNode;
  Cylinder26: TCylinderNode;
  Appearance27: TAppearanceNode;
  Material28: TMaterialNode;
  Transform29: TTransformNode;
  Shape30: TShapeNode;
  Cone31: TConeNode;
  Appearance32: TAppearanceNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance37: TAppearanceNode;
  Material38: TMaterialNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Appearance42: TAppearanceNode;
  Transform44: TTransformNode;
  Shape45: TShapeNode;
  Appearance47: TAppearanceNode;
  Material48: TMaterialNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Appearance52: TAppearanceNode;
  Transform54: TTransformNode;
  Background55: TBackgroundNode;
  Transform56: TTransformNode;
  Shape57: TShapeNode;
  IndexedFaceSet58: TIndexedFaceSetNode;
  Coordinate59: TCoordinateNode;
  Appearance60: TAppearanceNode;
  Material61: TMaterialNode;
  ComposedCubeMapTexture62: TComposedCubeMapTextureNode;
  ImageTexture63: TImageTextureNode;
  ImageTexture64: TImageTextureNode;
  ImageTexture65: TImageTextureNode;
  ImageTexture66: TImageTextureNode;
  ImageTexture67: TImageTextureNode;
  ImageTexture68: TImageTextureNode;
  ComposedShader69: TComposedShaderNode;
  FieldVal70: TX3DEvent;
  FieldVal71: TSFNode;
  FieldVal73: TX3DEvent;
  FieldVal74: TX3DEvent;
  FieldVal75: TX3DEvent;
  FieldVal76: TSFFloat;
  FieldVal77: TSFFloat;
  FieldVal78: TSFFloat;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  FieldVal81: TSFFloat;
  ShaderPart82: TShaderPartNode;
  ShaderPart83: TShaderPartNode;
  Script84: TScriptNode;
  FieldVal85: TMFVec3f;
  FieldVal86: TX3DEvent;
  FieldVal87: TSFFloat;
  FieldVal88: TSFFloat;
  FieldVal89: TSFFloat;
  FieldVal90: TSFFloat;
  FieldVal91: TSFFloat;
  FieldVal92: TSFFloat;
  CompiledScript84List: array of TScript84Script;
  LayoutLayer95: TLayoutLayerNode;
  Layout96: TLayoutNode;
  Viewport97: TViewportNode;
  Transform98: TTransformNode;
  Shape99: TShapeNode;
  Appearance100: TAppearanceNode;
  Material101: TMaterialNode;
  Box102: TBoxNode;
  Transform103: TTransformNode;
  Transform104: TTransformNode;
  Shape105: TShapeNode;
  Text106: TTextNode;
  FontStyle107: TFontStyleNode;
  Appearance108: TAppearanceNode;
  Material109: TMaterialNode;
  ProtoDeclare110: TX3DPrototype;
  FieldDecl112: TX3DInterfaceDeclaration;
  FieldVal112: TSFVec3f;
  FieldDecl113: TX3DInterfaceDeclaration;
  FieldVal113: TSFVec3f;
  FieldDecl114: TX3DInterfaceDeclaration;
  FieldVal114: TSFVec3f;
  FieldDecl115: TX3DInterfaceDeclaration;
  FieldVal115: TMFString;
  FieldDecl116: TX3DInterfaceDeclaration;
  FieldVal116: TSFFloat;
  FieldDecl117: TX3DInterfaceDeclaration;
  FieldVal117: TSFString;
  FieldDecl118: TX3DInterfaceDeclaration;
  FieldVal118: TMFString;
  FieldDecl119: TX3DInterfaceDeclaration;
  FieldVal119: TSFNode;
  Group121: TGroupNode;
  Transform122: TTransformNode;
  Transform123: TTransformNode;
  PlaneSensor124: TPlaneSensorNode;
  Transform125: TTransformNode;
  TouchSensor126: TTouchSensorNode;
  Transform127: TTransformNode;
  Shape128: TShapeNode;
  Text129: TTextNode;
  FontStyle130: TFontStyleNode;
  Appearance131: TAppearanceNode;
  Material132: TMaterialNode;
  Script133: TScriptNode;
  FieldVal134: TSFFloat;
  FieldVal135: TMFString;
  FieldVal136: TSFString;
  FieldVal137: TSFNode;
  FieldVal138: TX3DEvent;
  FieldVal139: TX3DEvent;
  FieldVal140: TX3DEvent;
  CompiledScript133List: array of TScript133Script;
  ProtoInstance144: TX3DPrototypeNode;
  ProtoInstance144Inst: TX3DNode;
  ProtoInstance154: TX3DPrototypeNode;
  ProtoInstance154Inst: TX3DNode;
  ProtoInstance164: TX3DPrototypeNode;
  ProtoInstance164Inst: TX3DNode;
  ProtoInstance174: TX3DPrototypeNode;
  ProtoInstance174Inst: TX3DNode;
  ProtoInstance184: TX3DPrototypeNode;
  ProtoInstance184Inst: TX3DNode;
  ProtoInstance194: TX3DPrototypeNode;
  ProtoInstance194Inst: TX3DNode;
  Layer204: TLayerNode;
  Viewpoint205: TViewpointNode;
  Script206: TScriptNode;
  CompiledScript206List: array of TScript206Script;
  Group207: TGroupNode;
  Group208: TGroupNode;

constructor TScript84Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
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
  FFlushing_coordinates := False;
  FcoordIndexes := nil;
  FEvent_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fa := 0.0;
  FField_a := nil;
  FBack_a := TSFFloat.Create(nil, False, 'a', 0.0);
  FDirty_a := False;
  FFlushing_a := False;
  Fb := 0.0;
  FField_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  FFlushing_b := False;
  Fc := 0.0;
  FField_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  FFlushing_c := False;
  Fd := 0.0;
  FField_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  FFlushing_d := False;
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  FFlushing_pdelta := False;
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  FFlushing_tdelta := False;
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

class function TScript84Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript84Script;
begin
  Result := TScript84Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript84Script.Destroy;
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

procedure TScript84Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript84Script.FlushOutputs(const Time: TX3DTime);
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
      FFlushing_coordinates := True;
      try
        if (FField_coordinates.ParentNode is TX3DNode) and (TX3DNode(FField_coordinates.ParentNode).Scene <> nil) then
          FField_coordinates.EventOut.Send(FBack_coordinates, TX3DNode(FField_coordinates.ParentNode).Scene.NextEventTime)
        else
          FField_coordinates.EventOut.Send(FBack_coordinates, Time);
      finally
        FFlushing_coordinates := False;
      end;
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
      FFlushing_a := True;
      try
        if (FField_a.ParentNode is TX3DNode) and (TX3DNode(FField_a.ParentNode).Scene <> nil) then
          FField_a.EventOut.Send(FBack_a, TX3DNode(FField_a.ParentNode).Scene.NextEventTime)
        else
          FField_a.EventOut.Send(FBack_a, Time);
      finally
        FFlushing_a := False;
      end;
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FField_b <> nil then
    begin
      FField_b.Value := Fb;
      FBack_b.Value := Fb;
      FFlushing_b := True;
      try
        if (FField_b.ParentNode is TX3DNode) and (TX3DNode(FField_b.ParentNode).Scene <> nil) then
          FField_b.EventOut.Send(FBack_b, TX3DNode(FField_b.ParentNode).Scene.NextEventTime)
        else
          FField_b.EventOut.Send(FBack_b, Time);
      finally
        FFlushing_b := False;
      end;
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FField_c <> nil then
    begin
      FField_c.Value := Fc;
      FBack_c.Value := Fc;
      FFlushing_c := True;
      try
        if (FField_c.ParentNode is TX3DNode) and (TX3DNode(FField_c.ParentNode).Scene <> nil) then
          FField_c.EventOut.Send(FBack_c, TX3DNode(FField_c.ParentNode).Scene.NextEventTime)
        else
          FField_c.EventOut.Send(FBack_c, Time);
      finally
        FFlushing_c := False;
      end;
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FField_d <> nil then
    begin
      FField_d.Value := Fd;
      FBack_d.Value := Fd;
      FFlushing_d := True;
      try
        if (FField_d.ParentNode is TX3DNode) and (TX3DNode(FField_d.ParentNode).Scene <> nil) then
          FField_d.EventOut.Send(FBack_d, TX3DNode(FField_d.ParentNode).Scene.NextEventTime)
        else
          FField_d.EventOut.Send(FBack_d, Time);
      finally
        FFlushing_d := False;
      end;
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FField_pdelta <> nil then
    begin
      FField_pdelta.Value := Fpdelta;
      FBack_pdelta.Value := Fpdelta;
      FFlushing_pdelta := True;
      try
        if (FField_pdelta.ParentNode is TX3DNode) and (TX3DNode(FField_pdelta.ParentNode).Scene <> nil) then
          FField_pdelta.EventOut.Send(FBack_pdelta, TX3DNode(FField_pdelta.ParentNode).Scene.NextEventTime)
        else
          FField_pdelta.EventOut.Send(FBack_pdelta, Time);
      finally
        FFlushing_pdelta := False;
      end;
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FField_tdelta <> nil then
    begin
      FField_tdelta.Value := Ftdelta;
      FBack_tdelta.Value := Ftdelta;
      FFlushing_tdelta := True;
      try
        if (FField_tdelta.ParentNode is TX3DNode) and (TX3DNode(FField_tdelta.ParentNode).Scene <> nil) then
          FField_tdelta.EventOut.Send(FBack_tdelta, TX3DNode(FField_tdelta.ParentNode).Scene.NextEventTime)
        else
          FField_tdelta.EventOut.Send(FBack_tdelta, Time);
      finally
        FFlushing_tdelta := False;
      end;
    end;
  end;
end;

function TScript84Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript84Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript84Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript84Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript84Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript84Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript84Script.JsSpeechCancel;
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

function TScript84Script.JsSetTimeout(const AKind: TScript84Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript84Script.JsClearTimeout(const AId: Integer);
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

function TScript84Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript84Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript84Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript84Script.Consume(const E: String);
begin
end;

procedure TScript84Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript84Script_JsTimer;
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
      TScript84Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript84Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript84Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript84Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  theta: Single;
  phi: Single;
  delta: Single;
  crds: TScript84Script_MFVec3Array;
  i: Integer;
  j: Integer;
  rho: Single;
  cis: TScript84Script_MFInt32Array;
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

function JsStrNodeMapGet(const M: TScript133Script_StrNodeMap; const K: String): TX3DNode; overload;
var
  _i: Integer;
begin
  for _i := 0 to High(M) do
    if M[_i].Key = K then
    begin
      Result := M[_i].Val;
      Exit;
    end;
  Result := nil;
end;

procedure JsStrNodeMapSet(var M: TScript133Script_StrNodeMap; const K: String; const V: TX3DNode); overload;
var
  _i: Integer;
begin
  for _i := 0 to High(M) do
    if M[_i].Key = K then
    begin
      M[_i].Val := V;
      Exit;
    end;
  SetLength(M, Length(M) + 1);
  M[High(M)].Key := K;
  M[High(M)].Val := V;
end;

constructor TScript133Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
var
  _i: Integer;
  Time: TX3DTime;
  _mf0: Single;
  _mf1: Single;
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
  FFlushing_protoScale := False;
  FpetNames := nil;
  FField_petNames := nil;
  FBack_petNames := TMFString.CreateUndefined(nil, False, 'petNames');
  FDirty_petNames := False;
  FFlushing_petNames := False;
  FprotoParameterName := '';
  FField_protoParameterName := nil;
  FBack_protoParameterName := TSFString.Create(nil, False, 'protoParameterName', '');
  FDirty_protoParameterName := False;
  FFlushing_protoParameterName := False;
  Fshader := nil;
  FField_shader := nil;
  FBack_shader := TSFNode.CreateUndefined(nil, False, 'shader');
  FDirty_shader := False;
  FFlushing_shader := False;
  FprotoValue_changed := 0.0;
  FEvent_protoValue_changed := nil;
  FBack_protoValue_changed := TSFFloat.Create(nil, False, 'protoValue_changed', 0.0);
  FDirty_protoValue_changed := False;
  FprotoText_changed := nil;
  FEvent_protoText_changed := nil;
  FBack_protoText_changed := TMFString.CreateUndefined(nil, False, 'protoText_changed');
  FDirty_protoText_changed := False;
  Fx3duser := 0.0;
  FUserGlobalSessions := nil;
  Fsession := 0.0;
  Fsessionname := 0.0;
  Fsocket := nil;
  FunpackedSessions := nil;
  Fsessionnames := nil;
  Fsessiontokens := nil;
  FunpackedSession := MakeRec0('', '', 0.0, 0.0);
  Fusername := 0.0;
  Fsessiontoken := 0.0;
  Fsessionlink := 0.0;
  Foldsession := 0.0;
  Fsessions := 0.0;
  Fnoop := 0.0;
  Foption := 0.0;
  Fhref := '';
  Fi := 0;
  Fusersessions := 0.0;
  FhAnimJoints := nil;
  FlinksShapes := nil;
  Fnodes := nil;
  FScene := nil;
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
  Time := TX3DTime.Oldest;
  L_class;
  Sessions;
  begin
    get;
    user();
    begin
      Result := this._user;
      Exit;
    end;
    L_set;
    user(value);
    begin
      this._user := value;
    end;
    get;
    sockets();
    begin
      Result := this._sockets;
      Exit;
    end;
    L_set;
    sockets(value);
    begin
      this._sockets := value;
    end;
    L_constructor();
    begin
      this._user := this;
      this._sockets := nil;
      this.reconnect();
    end;
    operateOnSessions(callback);
    begin
      FUserGlobalSessions := JSON.parse(_('#sessionjson').val());
      if (((FUserGlobalSessions <> nil) and (True)) and (Length(FUserGlobalSessions) > 0)) and (True) then
      begin
        FUserGlobalSessions := this.updateSessions();
        for g := 0 to High(FUserGlobalSessions) do
        begin
          if (((FUserGlobalSessions.hasOwnProperty(g)) <> 0)) and (StrToIntDef(SysUtils.Trim(FloatToStr(g)), 0) >= 0) then
          begin
            Fsession := FUserGlobalSessions[System.Trunc(g)];
            Fsessionname := Fsession[System.Trunc('Session Petname')];
            Fsocket := this._user._sockets[System.Trunc(Fsessionname)];
            if ((Fsocket) <> nil) then
            begin
              WriteLn('Loading', FUserGlobalSessions);
              Fsocket.emit('clientsessions', FUserGlobalSessions);
            end;
            callback(Fsessionname, Fsession, this);
          end;
        end;
        _('#sessionjson').val(JSON.stringify(FUserGlobalSessions, nil, 2));
      end;
    end;
    updateSessions();
    begin
      FUserGlobalSessions := JSON.parse(_('#sessionjson').val());
      FunpackedSessions := nil;
      for g := 0 to High(FUserGlobalSessions) do
      begin
        if (((FUserGlobalSessions.hasOwnProperty(g)) <> 0)) and (StrToIntDef(SysUtils.Trim(FloatToStr(g)), 0) >= 0) then
        begin
          Fsession := FUserGlobalSessions[System.Trunc(g)];
          Fsessionnames := Fsession[System.Trunc('Session Petname')].split(':');
          Fsessiontokens := Fsession[System.Trunc('Session Token')].split(':');
          if Length(Fsessionnames) <> Length(Fsessiontokens) then
          begin
            alert('Corrupted sessions, see matching colons');
          end
          else
          begin
            for us := 0 to High(Fsessiontokens) do
            begin
              FunpackedSession := MakeRec0(Fsessionnames[System.Trunc(us)], Fsessiontokens[System.Trunc(us)], Fsession[System.Trunc('Session Type')], Fsession[System.Trunc('Session Link')]);
              SetLength(FunpackedSessions, Length(FunpackedSessions) + 1);
              FunpackedSessions[High(FunpackedSessions)] := FunpackedSession;
            end;
          end;
        end;
      end;
      FUserGlobalSessions := FunpackedSessions;
      _('#sessionjson').val(JSON.stringify(FUserGlobalSessions, nil, 2));
      Result := FUserGlobalSessions;
      Exit;
    end;
    disconnect();
    begin
      for sn := 0 to High(this._sockets) do
      begin
        WriteLn('disconnecting ' + FloatToStr(sn));
        Fsocket := this._sockets[System.Trunc(sn)];
        if Fsocket <> nil then
        begin
          Fsocket.disconnect();
          this._sockets[System.Trunc(sn)];
        end;
      end;
      this._sockets := nil;
    end;
    Reconnect(nil, Time);
    begin
      'use strict';
      WriteLn('Reconnecting');
      Fusername := _('#username').val();
      while Fusername.trim() = '' do
      begin
        Fusername := prompt('Please specify a username:');
        _('#username').val(Fusername);
      end;
      this.disconnect();
      { Browser/DOM statement omitted }
    end;
    serversessions(msg);
    begin
      Foldsession := _('#session').val();
      _('#session').empty();
      Fsessions := msg;
      Fnoop := _('<option>', MakeRec1('common room', 'common room'));
      _('#session').append(Fnoop);
      _('#blocksessions').empty();
      for g := 0 to High(Fsessions) do
      begin
        if (((Fsessions.hasOwnProperty(g)) <> 0)) and (StrToIntDef(SysUtils.Trim(FloatToStr(g)), 0) >= 0) then
        begin
          Fsession := Fsessions[System.Trunc(g)];
          Foption := _('<option>', MakeRec2(Fsession[System.Trunc('Session Token')], Fsession[System.Trunc('Session Petname')]));
          _('#session').append(Foption);
          _('#blocksessions').append(Foption);
        end;
      end;
      _('#session').val(Foldsession);
    end;
    html_servermessage(msg);
    begin
      _('#messages').append(_('<li>').text(msg));
      WriteLn('message from server', msg);
      scrollToBottom();
    end;
    serverpeers(msg);
    begin
      _('#score').empty();
      _('#score').append(_('<li>').text('Session members:'));
      _('#score').append(_('<li>').text(msg));
    end;
    html_serverupdate(p);
    begin
      if ((p) <> 0) then
      begin
        this.html_servermessage(FloatToStr(p.username) + '#' + FloatToStr(p.usernumber) + ' at ' + FloatToStr(p.position) + ' turns ' + FloatToStr(p.orientation));
      end;
    end;
    servercapability();
    begin
      if ((history.pushState) <> 0) then
      begin
        Fhref := location.href;
        Fi := (Pos('?', Fhref) - 1);
        if Fi >= 0 then
        begin
          Fhref := Copy(Fhref, (0) + 1, (Fi) - (0));
        end;
        { Browser/DOM statement omitted }
      end;
    end;
  end;
  Fusersessions := nil;
  FhAnimJoints := nil;
  FlinksShapes := nil;
  Fnodes := nil;
  L_class;
  X3DUser;
  begin
    get;
    sockets();
    begin
      Result := this._sockets;
      Exit;
    end;
    L_set;
    sockets(value);
    begin
      this._sockets := value;
    end;
    L_constructor(Fsessions);
    begin
      Fx3duser := this;
      this._x3duser := this;
      this._sessions := Fsessions;
      this._sockets := this._sessions._sockets;
    end;
    emit(api, FUserGlobalSessions);
    begin
      this.socket.emit(api, FUserGlobalSessions);
    end;
    updateSessions();
    begin
      try
        FUserGlobalSessions := JSON.parse(_('#sessionjson').val());
        FunpackedSessions := nil;
        for g := 0 to High(FUserGlobalSessions) do
        begin
          if (((FUserGlobalSessions.hasOwnProperty(g)) <> 0)) and (StrToIntDef(SysUtils.Trim(FloatToStr(g)), 0) >= 0) then
          begin
            Fsession := FUserGlobalSessions[System.Trunc(g)];
            Fsessionnames := Fsession[System.Trunc('Session Petname')].split(':');
            Fsessiontokens := Fsession[System.Trunc('Session Token')].split(':');
            if Length(Fsessionnames) <> Length(Fsessiontokens) then
            begin
              alert('Corrupted sessions, see matching colons');
            end
            else
            begin
              for us := 0 to High(Fsessiontokens) do
              begin
                FunpackedSession := MakeRec0(Fsessionnames[System.Trunc(us)], Fsessiontokens[System.Trunc(us)], Fsession[System.Trunc('Session Type')], Fsession[System.Trunc('Session Link')]);
                SetLength(FunpackedSessions, Length(FunpackedSessions) + 1);
                FunpackedSessions[High(FunpackedSessions)] := FunpackedSession;
              end;
            end;
          end;
        end;
        FUserGlobalSessions := FunpackedSessions;
        _('#sessionjson').val(JSON.stringify(FUserGlobalSessions, nil, 2));
        Result := FUserGlobalSessions;
        Exit;
      except
        on _E0: Exception do
        begin
          WriteLn(_E0.Message);
        end;
      end;
    end;
    loadX3D(selector, x3d);
    begin
      try
        { Browser/DOM conditional omitted }
      except
        on _E1: Exception do
        begin
          WriteLn(_E1.Message);
        end;
      end;
    end;
    loadURL(selector, url);
    begin
      try
        { Browser/DOM conditional omitted }
      except
        on _E2: Exception do
        begin
          WriteLn(_E2.Message);
        end;
      end;
    end;
    serverpublish(msg);
    begin
      SetLength(_mf0, 1);
      _mf0[0] := Fusersessions;
      Fx3duser := _mf0;
      WriteLn('Receiving publish', msg);
      if (((msg[0].startsWith('http://')) <> 0)) or (((msg[0].startsWith('https://')) <> 0)) then
      begin
        Fx3duser.loadURL('#scene', msg[0]);
      end
      else
      begin
        Fx3duser.loadX3D('#scene', msg[0]);
      end;
      Reconnect(Fx3duser, Time);
    end;
    servercapability();
    begin
      if ((history.pushState) <> 0) then
      begin
        Fhref := location.href;
        Fi := (Pos('?', Fhref) - 1);
        if Fi >= 0 then
        begin
          Fhref := Copy(Fhref, (0) + 1, (Fi) - (0));
        end;
        { Browser/DOM statement omitted }
      end;
    end;
  end;
  SetLength(_mf1, 1);
  _mf1[0] := Fusersessions;
  Fx3duser := _mf1;
  Reconnect(Fx3duser, Time);
end;

class function TScript133Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript133Script;
begin
  Result := TScript133Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('petNames') as TMFString, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.AnyEvent('protoValue_changed'), AScriptNode.AnyEvent('protoText_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript133Script.Destroy;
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

procedure TScript133Script.Detach;
begin
  FScriptNode := nil;
  FScene := nil;
    SetLength(FTimers, 0);
end;

procedure TScript133Script.FlushOutputs(const Time: TX3DTime);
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
      FFlushing_protoScale := True;
      try
        if (FField_protoScale.ParentNode is TX3DNode) and (TX3DNode(FField_protoScale.ParentNode).Scene <> nil) then
          FField_protoScale.EventOut.Send(FBack_protoScale, TX3DNode(FField_protoScale.ParentNode).Scene.NextEventTime)
        else
          FField_protoScale.EventOut.Send(FBack_protoScale, Time);
      finally
        FFlushing_protoScale := False;
      end;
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
      FFlushing_petNames := True;
      try
        if (FField_petNames.ParentNode is TX3DNode) and (TX3DNode(FField_petNames.ParentNode).Scene <> nil) then
          FField_petNames.EventOut.Send(FBack_petNames, TX3DNode(FField_petNames.ParentNode).Scene.NextEventTime)
        else
          FField_petNames.EventOut.Send(FBack_petNames, Time);
      finally
        FFlushing_petNames := False;
      end;
    end;
  end;
  if FDirty_protoParameterName then
  begin
    FDirty_protoParameterName := False;
    if FField_protoParameterName <> nil then
    begin
      FField_protoParameterName.Value := FprotoParameterName;
      FBack_protoParameterName.Value := FprotoParameterName;
      FFlushing_protoParameterName := True;
      try
        if (FField_protoParameterName.ParentNode is TX3DNode) and (TX3DNode(FField_protoParameterName.ParentNode).Scene <> nil) then
          FField_protoParameterName.EventOut.Send(FBack_protoParameterName, TX3DNode(FField_protoParameterName.ParentNode).Scene.NextEventTime)
        else
          FField_protoParameterName.EventOut.Send(FBack_protoParameterName, Time);
      finally
        FFlushing_protoParameterName := False;
      end;
    end;
  end;
  if FDirty_shader then
  begin
    FDirty_shader := False;
    if FField_shader <> nil then
    begin
      FField_shader.Value := Fshader;
      FBack_shader.Value := Fshader;
      FFlushing_shader := True;
      try
        if (FField_shader.ParentNode is TX3DNode) and (TX3DNode(FField_shader.ParentNode).Scene <> nil) then
          FField_shader.EventOut.Send(FBack_shader, TX3DNode(FField_shader.ParentNode).Scene.NextEventTime)
        else
          FField_shader.EventOut.Send(FBack_shader, Time);
      finally
        FFlushing_shader := False;
      end;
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

function TScript133Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript133Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript133Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript133Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript133Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript133Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript133Script.JsSpeechCancel;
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

function TScript133Script.JsSetTimeout(const AKind: TScript133Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript133Script.JsClearTimeout(const AId: Integer);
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

function TScript133Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript133Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript133Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript133Script.Consume(const E: String);
begin
end;

procedure TScript133Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript133Script_JsTimer;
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
      TScript133Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript133Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript133Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

function TScript133Script.JsParseFloat(const S: String): Single;
var
  T, NumPart: String;
  _i, _n: Integer;
  HasDot, HasExp, HasDigit: Boolean;
  FS: TFormatSettings;
  V: Double;
begin
  T := SysUtils.Trim(S);
  _n := Length(T);
  _i := 1;
  HasDot := False; HasExp := False; HasDigit := False;
  if (_i <= _n) and ((T[_i] = '+') or (T[_i] = '-')) then Inc(_i);
  while _i <= _n do
  begin
    if (T[_i] >= '0') and (T[_i] <= '9') then
    begin
      HasDigit := True;
      Inc(_i);
    end
    else if (T[_i] = '.') and not HasDot and not HasExp then
    begin
      HasDot := True;
      Inc(_i);
    end
    else if ((T[_i] = 'e') or (T[_i] = 'E')) and HasDigit and not HasExp then
    begin
      HasExp := True;
      Inc(_i);
      if (_i <= _n) and ((T[_i] = '+') or (T[_i] = '-')) then Inc(_i);
    end
    else
      Break;
  end;
  if not HasDigit then
  begin
    Result := NaN;
    Exit;
  end;
  NumPart := System.Copy(T, 1, _i - 1);
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  if TryStrToFloat(NumPart, V, FS) then
    Result := V
  else
    Result := NaN;
end;

function TScript133Script.X3DGetNamedNode(const AName: String): TX3DNode;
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

function TScript133Script.GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := 0.0;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFFloat) and (Idx >= 0) and (Idx < TMFFloat(FOE).Items.Count) then
    Result := TMFFloat(FOE).Items[Idx];
end;

procedure TScript133Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

function TScript133Script.GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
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

procedure TScript133Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

function TScript133Script.MakeRec0(const A_Session_Petname: String; const A_Session_Token: String; const A_Session_Type: Single; const A_Session_Link: Single): TScript133Script_Rec0;
begin
  Result.Session_Petname := A_Session_Petname;
  Result.Session_Token := A_Session_Token;
  Result.Session_Type := A_Session_Type;
  Result.Session_Link := A_Session_Link;
end;

function TScript133Script.MakeRec1(const A_value: String; const A_text: String): TScript133Script_Rec1;
begin
  Result.value := A_value;
  Result.text := A_text;
end;

function TScript133Script.MakeRec2(const A_value: Single; const A_text: Single): TScript133Script_Rec2;
begin
  Result.value := A_value;
  Result.text := A_text;
end;

procedure TScript133Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  FScene := Scene;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript133Script.X3d_serverupdate(const usernumber: Single; const position: TScript133Script_MFFloatArray; const orientation: TScript133Script_MFFloatArray; const allowedToken: Single; const Time: TX3DTime);
var
  ps: TX3DNode;
  t: TX3DNode;
  txt: TX3DNode;
  stringField: Single;
  L_label: String;
  _mf2: TScript133Script_MFStringArray;
begin
  'use strict';
  WriteLn('Called x3d_serverupdate with', usernumber, position, orientation, allowedToken);
  WriteLn('Relevant extra info', allowedToken, Token_test(allowedToken, Time));
  if (((position <> nil) and (orientation <> nil)) and (Token_test(allowedToken, Time))) and (position[0] = FprotoParameterName) then
  begin
    if (0) >= Length(orientation) then SetLength(orientation, (0) + 1);
    orientation[0] := JsParseFloat(FloatToStr(orientation[0]));
    ps := X3DGetNamedNode('protoSensor');
    t := X3DGetNamedNode('protoTransform');
    txt := X3DGetNamedNode('protoText');
    if ((Fshader) <> nil) then
    begin
      WriteLn('old', Fshader.getField(FprotoParameterName).getValue());
      Fshader.getField(FprotoParameterName).setValue(orientation[0] * FprotoScale);
      WriteLn('new', Fshader.getField(FprotoParameterName).getValue());
    end
    else
    begin
      WriteLn('ComposedShader not found');
    end;
    if ((txt) <> nil) then
    begin
      stringField := txt.getField('string');
      WriteLn('old', stringField.getValue());
      L_label := FprotoParameterName;
      SetLength(_mf2, 1);
      _mf2[0] := L_label + '=' + JsToFixed(orientation[0] * FprotoScale, 2);
      stringField.setValue(_mf2);
      WriteLn('new', stringField.getValue());
    end
    else
    begin
      WriteLn('ComposedShader not found');
    end;
    if ((ps) <> nil) then
    begin
      SendNodeVec3(ps, 'offset', Vector3(orientation[0], GetNodeMFFloatItem(ps, 'offset', 1), GetNodeMFFloatItem(ps, 'offset', 2)), Time);
    end
    else
    begin
      WriteLn('Not found protoSensor');
    end;
    if ((t) <> nil) then
    begin
      SendNodeVec3(t, 'translation', Vector3(orientation[0], GetNodeMFFloatItem(t, 'translation', 1), GetNodeMFFloatItem(t, 'translation', 2)), Time);
    end
    else
    begin
      WriteLn('Not found protoTransform');
    end;
  end;
end;

procedure TScript133Script.Reconnect(const x3duser: TX3DNode; const Time: TX3DTime);
var
  UserGlobalSessions: Single;
  g: Integer;
  session: Single;
  sessionname: Single;
  sessiontoken: Single;
  socket: Single;
begin
  'use strict';
  try
    SendNodeFloat(x3duser, '_sockets', GetNodeFloat(x3duser, '_sessions')._sockets, Time);
    WriteLn('reconnect!');
    UserGlobalSessions := x3duser.updateSessions();
    for g := 0 to High(UserGlobalSessions) do
    begin
      session := UserGlobalSessions[g];
      sessionname := session[System.Trunc('Session Petname')];
      sessiontoken := session[System.Trunc('Session Token')];
      socket := GetNodeMFFloatItem(x3duser, '_sockets', sessionname);
      socket.emit('x3d_clientsessions', UserGlobalSessions);
      socket.emit('x3d_clientactivesession', sessiontoken);
      GetNodeMFFloatItem(x3duser, '_sockets', sessionname).on('x3d_serverupdate', x3d_serverupdate);
      { Browser/DOM statement omitted }
      socket.on('serverpublish', X3DUser.prototype.serverpublish);
      socket.on('servercapability', X3DUser.prototype.servercapability);
    end;
  except
    on _E0: Exception do
    begin
      WriteLn('ERROR RECONNECTING', _E0.Message);
    end;
  end;
end;

function TScript133Script.Token_test(const test_token: Single; const Time: TX3DTime): Boolean;
var
  UserGlobalSessions: Single;
  g: Integer;
  session: Single;
  sessiontoken: Single;
begin
  'use strict';
  UserGlobalSessions := Fx3duser.updateSessions();
  for g := 0 to High(UserGlobalSessions) do
  begin
    session := UserGlobalSessions[g];
    sessiontoken := session[System.Trunc('Session Token')];
    if test_token = sessiontoken then
    begin
      Result := True;
      Exit;
    end;
  end;
  Fx3duser.emit('x3d_clientsessions', UserGlobalSessions);
  Result := False;
  Exit;
end;

procedure TScript133Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  'use strict';
  WriteLn('Called intialize');
  Reconnect(Fx3duser, Time);
  FlushOutputs(Time);
end;

procedure TScript133Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  p: Integer;
  petName: String;
  _mf3: TScript133Script_MFStringArray;
  _arr4: TScript133Script_MFStringArray;
  _arr5: TScript133Script_MFFloatArray;
begin
  if not (Value is TSFVec3f) then Exit;
  'use strict';
  for p := 0 to High(FpetNames) do
  begin
    petName := FpetNames[p];
    if (True) and (True) then
    begin
      FprotoValue_changed := (TSFVec3f(Value)).Value.X * FprotoScale;
      FDirty_protoValue_changed := True;
      SetLength(_mf3, 1);
      _mf3[0] := FprotoParameterName + '=' + JsToFixed(FprotoValue_changed, 2);
      FprotoText_changed := _mf3;
      FDirty_protoText_changed := True;
      SetLength(_arr4, 1);
      _arr4[0] := FprotoParameterName;
      SetLength(_arr5, 1);
      _arr5[0] := (TSFVec3f(Value)).Value.X;
      Fx3duser._sockets[System.Trunc(petName)].emit('x3d_clientmove', _arr4, _arr5);
    end
    else
    begin
      WriteLn('No socket for ', petName);
    end;
  end;
  FlushOutputs(Time);
end;

constructor TScript206Script.Create(const AHandlerPrefix: String; const AField_nodes: TSFNode = nil; const AField_n: TSFNode = nil; const AField_hAnimJoints: TMFNode = nil; const AField_linksShapes: TMFNode = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fnodes := nil;
  Fn := nil;
  FhAnimJoints := nil;
  FlinksShapes := nil;
  FScene := nil;
  if AField_nodes <> nil then Fnodes := AField_nodes.Value;
  if AField_n <> nil then Fn := AField_n.Value;
  if AField_hAnimJoints <> nil then
  begin
    SetLength(FhAnimJoints, AField_hAnimJoints.Count);
    for _i := 0 to AField_hAnimJoints.Count - 1 do
      FhAnimJoints[_i] := AField_hAnimJoints[_i];
  end;
  if AField_linksShapes <> nil then
  begin
    SetLength(FlinksShapes, AField_linksShapes.Count);
    for _i := 0 to AField_linksShapes.Count - 1 do
      FlinksShapes[_i] := AField_linksShapes[_i];
  end;
end;

class function TScript206Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript206Script;
begin
  Result := TScript206Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('nodes') as TSFNode, AScriptNode.FieldOrEvent('n') as TSFNode, AScriptNode.FieldOrEvent('hAnimJoints') as TMFNode, AScriptNode.FieldOrEvent('linksShapes') as TMFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript206Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
    while Length(FJsOwned) > 0 do
    begin
      FJsOwned[High(FJsOwned)].Free;
      SetLength(FJsOwned, Length(FJsOwned) - 1);
    end;
  inherited Destroy;
end;

procedure TScript206Script.Detach;
begin
  FScriptNode := nil;
  FScene := nil;
    SetLength(FTimers, 0);
end;

procedure TScript206Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript206Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript206Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript206Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript206Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript206Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript206Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript206Script.JsSpeechCancel;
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

function TScript206Script.JsSetTimeout(const AKind: TScript206Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript206Script.JsClearTimeout(const AId: Integer);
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

function TScript206Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript206Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript206Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript206Script.Consume(const E: String);
begin
end;

procedure TScript206Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript206Script_JsTimer;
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
      TScript206Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript206Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript206Script.X3DCreateNode(const AName: String): TX3DNode;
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

procedure TScript206Script.X3DAddNamedNode(const AName: String; const ANode: TX3DNode);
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

procedure TScript206Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

function TScript206Script.GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFNode) and (Idx >= 0) and (Idx < TMFNode(FOE).Count) then
    Result := TMFNode(FOE)[Idx];
end;

function TScript206Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript206Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

procedure TScript206Script.SendNodeSFNode(const Node: TX3DNode; const EventName: String; const Val: TX3DNode; const Time: TX3DTime);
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

procedure TScript206Script.SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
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

procedure TScript206Script.SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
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

procedure TScript206Script.X3DPushNode(const Parent: TX3DNode; const FieldName: String; const Child: TX3DNode);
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

function TScript206Script.X3DGetNamedNode(const AName: String): TX3DNode;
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

function TScript206Script.JsSplit(const S, Sep: String): TScript206Script_MFStringArray;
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

function TScript206Script.JsParseFloat(const S: String): Single;
var
  T, NumPart: String;
  _i, _n: Integer;
  HasDot, HasExp, HasDigit: Boolean;
  FS: TFormatSettings;
  V: Double;
begin
  T := SysUtils.Trim(S);
  _n := Length(T);
  _i := 1;
  HasDot := False; HasExp := False; HasDigit := False;
  if (_i <= _n) and ((T[_i] = '+') or (T[_i] = '-')) then Inc(_i);
  while _i <= _n do
  begin
    if (T[_i] >= '0') and (T[_i] <= '9') then
    begin
      HasDigit := True;
      Inc(_i);
    end
    else if (T[_i] = '.') and not HasDot and not HasExp then
    begin
      HasDot := True;
      Inc(_i);
    end
    else if ((T[_i] = 'e') or (T[_i] = 'E')) and HasDigit and not HasExp then
    begin
      HasExp := True;
      Inc(_i);
      if (_i <= _n) and ((T[_i] = '+') or (T[_i] = '-')) then Inc(_i);
    end
    else
      Break;
  end;
  if not HasDigit then
  begin
    Result := NaN;
    Exit;
  end;
  NumPart := System.Copy(T, 1, _i - 1);
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  if TryStrToFloat(NumPart, V, FS) then
    Result := V
  else
    Result := NaN;
end;

function TScript206Script.GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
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

function TScript206Script.GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := 0.0;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFFloat) and (Idx >= 0) and (Idx < TMFFloat(FOE).Items.Count) then
    Result := TMFFloat(FOE).Items[Idx];
end;

function TScript206Script.NewJsObject: TScript206Script_JsObject;
begin
  Result := TScript206Script_JsObject.Create;
  SetLength(FJsOwned, Length(FJsOwned) + 1);
  FJsOwned[High(FJsOwned)] := Result;
end;

function TScript206Script.FindObjectBy_id(const A: array of TScript206Script_JsObject; const V: String): TScript206Script_JsObject;
var
  _i: Integer;
begin
  Result := nil;
  for _i := 0 to High(A) do
    if A[_i].id = V then
    begin
      Result := A[_i];
      Exit;
    end;
end;

procedure TScript206Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  FScene := Scene;
end;

function TScript206Script.AddHAnimJoint(const node: TScript206Script_JsObject; const Time: TX3DTime): TX3DNode;
var
  hAnimJoint: TX3DNode;
begin
  hAnimJoint := X3DCreateNode('HAnimJoint');
  X3DAddNamedNode(node.id, hAnimJoint);
  UpdateJointPosition(node, hAnimJoint, Time);
  Result := hAnimJoint;
  Exit;
end;

procedure TScript206Script.UpdateJointPosition(const node: TScript206Script_JsObject; const hAnimJoint: TX3DNode; const Time: TX3DTime);
begin
  SendNodeVec3(hAnimJoint, 'center', Vector3(node.X, node.Y, node.Z), Time);
  SendNodeVec3(hAnimJoint, 'translation', Vector3(node.offsetx, node.offsety, node.offsetz), Time);
end;

procedure TScript206Script.UpdateJointSphere(const node: TScript206Script_JsObject; const hAnimSegment: TX3DNode; const Time: TX3DTime);
begin
  SendNodeVec3(GetNodeSFNode(GetNodeSFNode(GetNodeMFNodeItem(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'children', 0), 'appearance'), 'material'), 'diffuseColor', Vector3(node.red, node.green, node.blue), Time);
  SendNodeVec3(GetNodeSFNode(GetNodeSFNode(GetNodeMFNodeItem(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'children', 0), 'appearance'), 'material'), 'emissiveColor', Vector3(node.red, node.green, node.blue), Time);
  SendNodeVec3(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'translation', Vector3(node.X + node.offsetx, node.Y + node.offsety, node.Z + node.offsetz), Time);
end;

function TScript206Script.AddHAnimSegment(const link: String; const sourceNode: TScript206Script_JsObject; const targetNode: TScript206Script_JsObject; const Time: TX3DTime): TX3DNode;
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
  _mf0: TScript206Script_MFVec3Array;
  _mf1: TScript206Script_MFInt32Array;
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
    _mf0[0] := Vector3(sourceNode.X + sourceNode.offsetx, sourceNode.Y + sourceNode.offsety, sourceNode.Z + sourceNode.offsetz);
    _mf0[1] := Vector3(targetNode.X + targetNode.offsetx, targetNode.Y + targetNode.offsety, targetNode.Z + targetNode.offsetz);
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

procedure TScript206Script.AddChild(const node: TX3DNode; const value: TX3DNode; const Time: TX3DTime);
begin
  X3DPushNode(node, 'children', value);
end;

function TScript206Script.EnsureHumanoidExists(const nick: String; const humanoidGroup: TX3DNode; const Time: TX3DTime): TX3DNode;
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

function TScript206Script.X3d_serveravatar(const usernumber: Single; const dml: TScript206Script_MFFloatArray; const allowedToken: Single; const Time: TX3DTime): Boolean;
var
  header: TScript206Script_MFStringArray;
  command: TScript206Script_MFStringArray;
  _fe_i_0: Integer;
  line: Single;
  index: Integer;
  header_command: TScript206Script_MFStringArray;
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
  node: TScript206Script_JsObject;
  humanoidGroup: TX3DNode;
  hAnimHumanoid: TX3DNode;
  hAnimJoint: TX3DNode;
  sourceNode: TScript206Script_JsObject;
  targetNode: TScript206Script_JsObject;
  sql_2: String;
  link: String;
  hAnimSegment: TX3DNode;
  coordinate: TX3DNode;
  _mf2: TScript206Script_MFVec3Array;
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
      node := FindObjectBy_id(Fnodes, nick_2 + command[ID]);
      if node = nil then
      begin
        node := NewJsObject;
      end;
      node.id := nick_2 + command[ID];
      node.sql := command[SQL];
      node.red := JsParseFloat(command[RED]);
      node.green := JsParseFloat(command[GREEN]);
      node.blue := JsParseFloat(command[BLUE]);
      node.X := 10 * JsParseFloat(command[X]);
      node.Y := 10 * JsParseFloat(command[Y]);
      node.Z := JsParseFloat(command[Z]);
      node.offsetx := JsParseFloat(command[OFFSET_X]);
      node.offsety := JsParseFloat(command[OFFSET_Y]);
      node.offsetz := JsParseFloat(command[OFFSET_Z]);
      humanoidGroup := X3DGetNamedNode('humanoidGroup');
      hAnimHumanoid := EnsureHumanoidExists(nick_2, humanoidGroup, Time);
      hAnimJoint := nil;
      try
        hAnimJoint := X3DGetNamedNode(node.id);
      except
        hAnimJoint := nil;
      end;
      if hAnimJoint = nil then
      begin
        hAnimJoint := AddHAnimJoint(node, Time);
      end;
      if node.sql = 'U' then
      begin
        UpdateJointPosition(node, hAnimJoint, Time);
      end;
      if not (((FhAnimJoints[System.Trunc(node.id)]) <> nil)) then
      begin
        if hAnimHumanoid <> nil then
        begin
          X3DPushNode(hAnimHumanoid, 'skeleton', hAnimJoint);
        end
        else
        begin
          WriteLn('FATAL JOINT', node.id);
        end;
        if (System.Trunc(node.id)) >= Length(FhAnimJoints) then SetLength(FhAnimJoints, (System.Trunc(node.id)) + 1);
        FhAnimJoints[System.Trunc(node.id)] := hAnimJoint;
        SetLength(Fnodes, Length(Fnodes) + 1);
        Fnodes[High(Fnodes)] := node;
      end
      else
      begin
        if (System.Trunc(node.id)) >= Length(FhAnimJoints) then SetLength(FhAnimJoints, (System.Trunc(node.id)) + 1);
        FhAnimJoints[System.Trunc(node.id)] := hAnimJoint;
      end;
    end
    else if command[GEOMETRY] = 'S' then
    begin
      sourceNode := FindObjectBy_id(Fnodes, nick_2 + command[SOURCE]);
      targetNode := FindObjectBy_id(Fnodes, nick_2 + command[TARGET]);
      sql_2 := command[SQL];
      link := nick_2 + command[SOURCE] + command[TARGET];
      if (sourceNode <> nil) and (targetNode <> nil) then
      begin
        hAnimSegment := nil;
        try
          hAnimSegment := X3DGetNamedNode('trans' + link);
        except
          hAnimSegment := nil;
        end;
        if hAnimSegment = nil then
        begin
          hAnimSegment := AddHAnimSegment(link, sourceNode, targetNode, Time);
          if (hAnimSegment <> nil) and (not (((FlinksShapes[System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)]) <> nil))) then
          begin
            if (System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)) >= Length(FlinksShapes) then SetLength(FlinksShapes, (System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)) + 1);
            FlinksShapes[System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)] := hAnimSegment;
            AddChild(FhAnimJoints[System.Trunc(sourceNode.id)], hAnimSegment, Time);
            WriteLn('SUCCESSFUL SEGMENT', link, sourceNode.id, targetNode.id);
          end;
        end;
        UpdateJointSphere(sourceNode, hAnimSegment, Time);
        if sql_2 = 'U' then
        begin
          coordinate := X3DGetNamedNode('point' + link);
          if ((coordinate) <> nil) then
          begin
            SetLength(_mf2, 2);
            _mf2[0] := Vector3(sourceNode.X + sourceNode.offsetx, sourceNode.Y + sourceNode.offsety, sourceNode.Z + sourceNode.offsetz);
            _mf2[1] := Vector3(targetNode.X + targetNode.offsetx, targetNode.Y + targetNode.offsety, targetNode.Z + targetNode.offsetz);
            SendNodeMFVec3(coordinate, 'point', _mf2, Time);
          end
          else
          begin
            WriteLn('COULDN''T FIND COORDINATE', link);
          end;
        end;
      end;
    end
    else
    begin
      WriteLn('DEBUG', line);
    end;
  end;
end;

procedure TScript206Script.Reconnect(const x3duser: TX3DNode; const Time: TX3DTime);
var
  UserGlobalSessions: Single;
  g: Integer;
  session: Single;
  sessionname: Single;
  sessiontoken: Single;
  socket: Single;
begin
  'use strict';
  try
    SendNodeFloat(x3duser, '_sockets', GetNodeFloat(x3duser, '_sessions')._sockets, Time);
    WriteLn('reconnect!');
    UserGlobalSessions := x3duser.updateSessions();
    for g := 0 to High(UserGlobalSessions) do
    begin
      session := UserGlobalSessions[g];
      sessionname := session[System.Trunc('Session Petname')];
      sessiontoken := session[System.Trunc('Session Token')];
      socket := GetNodeMFFloatItem(x3duser, '_sockets', sessionname);
      GetNodeMFFloatItem(x3duser, '_sockets', sessionname).on('x3d_serveravatar', x3d_serveravatar);
    end;
  except
    on _E0: Exception do
    begin
      WriteLn('ERROR RECONNECTING', _E0.Message);
    end;
  end;
end;

procedure Tbumpyx_iteslidersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script84_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript84List);
    Prefix := 'Script84_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript84List, Idx + 1);
    CompiledScript84List[Idx] := TScript84Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script133_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript133List);
    Prefix := 'Script133_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript133List, Idx + 1);
    CompiledScript133List[Idx] := TScript133Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initbumpyx_iteslidersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
{ <component name='Shape' level='4'></component> }
{ <component name='DIS' level='2'></component> }
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'bumpyx_itesliders.x3d';
X3D0.Meta['description'] := '*Bumpy flower with prototype sliders*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https://github.com/coderextreme/JSONverse/public/x3d/bumpyx_itesliders.x3d';
X3D0.Meta['generator'] := 'PSPad, http://www.pspad.com/';
X3D0.Meta['license'] := 'license.html';
{ "The Flower Review (TPREV)", a simple MU scene using DIS Sensor Event Distribution, }
{ It is assumed the reviewers (users) have a non-X3D voice channel (e.g. TeamSpeak) }
{ open for their "discussion about the teapot" }
{ LayerSet with two layers, navigation happens in layer 1 }
LayerSet17 := TLayerSetNode.Create;
LayerSet17.ActiveLayer := 1;
LayerSet17.SetOrder([1, 2, 3]);
{ the first Layer contains the main scenery - "The Review of the Flower (DIS Multiuser)" }
Layer18 := TLayerNode.Create;
Layer18.Pickable := True;
Layer18.SetObjectType(['ALL']);
{ basic nodes, which might be present in any scene }
NavigationInfo19 := TNavigationInfoNode.Create;
NavigationInfo19.SetType(['EXAMINE']);
NavigationInfo19.SetAvatarSize([0.25, 1.75, 0.75]);
Layer18.FdChildren.Add(NavigationInfo19);
DirectionalLight20 := TDirectionalLightNode.Create;
DirectionalLight20.AmbientIntensity := 0.2;
DirectionalLight20.Direction := Vector3(0, -1, 0);
Layer18.FdChildren.Add(DirectionalLight20);
end;

procedure Initbumpyx_iteslidersPart1;
begin
DirectionalLight21 := TDirectionalLightNode.Create;
DirectionalLight21.AmbientIntensity := 0.2;
DirectionalLight21.Direction := Vector3(-1, -0.1, -1);
Layer18.FdChildren.Add(DirectionalLight21);
Viewpoint22 := TViewpointNode.Create;
Viewpoint22.Description := 'My Overview';
Viewpoint22.FieldOfView := 1.570796;
Viewpoint22.Position := Vector3(0, 1.75, 60);
Layer18.FdChildren.Add(Viewpoint22);
{ this group contains the red/green/blue 3D crosshair }
Group23 := TGroupNode.Create;
{ Arrow X }
Transform24 := TTransformNode.Create;
Transform24.Translation := Vector3(25, 0, 0);
Transform24.Rotation := Vector4(0, 0, -1, 1.57);
Shape25 := TShapeNode.Create;
Cylinder26 := TCylinderNode.Create;
Cylinder26.X3DName := 'Shaft';
Cylinder26.Radius := 0.35;
Cylinder26.Height := 50;
Shape25.Geometry := Cylinder26;
Appearance27 := TAppearanceNode.Create;
Material28 := TMaterialNode.Create;
Material28.X3DName := 'RED';
Material28.DiffuseColor := Vector3(1, 0, 0);
Material28.EmissiveColor := Vector3(1, 0, 0);
Appearance27.Material := Material28;
Shape25.Appearance := Appearance27;
Transform24.FdChildren.Add(Shape25);
Group23.FdChildren.Add(Transform24);
Transform29 := TTransformNode.Create;
Transform29.Translation := Vector3(50, 0, 0);
Transform29.Rotation := Vector4(0, 0, -1, 1.57);
Shape30 := TShapeNode.Create;
Cone31 := TConeNode.Create;
Cone31.X3DName := 'Tip';
Cone31.BottomRadius := 0.8;
Cone31.Height := 3;
Shape30.Geometry := Cone31;
Appearance32 := TAppearanceNode.Create;
end;

procedure Initbumpyx_iteslidersPart2;
begin
Appearance32.Material := Material28;
Shape30.Appearance := Appearance32;
Transform29.FdChildren.Add(Shape30);
Group23.FdChildren.Add(Transform29);
{ Arrow Y }
Transform34 := TTransformNode.Create;
Transform34.Translation := Vector3(0, 25, 0);
Shape35 := TShapeNode.Create;
Shape35.Geometry := Cylinder26;
Appearance37 := TAppearanceNode.Create;
Material38 := TMaterialNode.Create;
Material38.X3DName := 'GREEN';
Material38.DiffuseColor := Vector3(0, 1, 0);
Material38.EmissiveColor := Vector3(0, 1, 0);
Appearance37.Material := Material38;
Shape35.Appearance := Appearance37;
Transform34.FdChildren.Add(Shape35);
Group23.FdChildren.Add(Transform34);
Transform39 := TTransformNode.Create;
Transform39.Translation := Vector3(0, 50, 0);
Shape40 := TShapeNode.Create;
Shape40.Geometry := Cone31;
Appearance42 := TAppearanceNode.Create;
Appearance42.Material := Material38;
Shape40.Appearance := Appearance42;
Transform39.FdChildren.Add(Shape40);
Group23.FdChildren.Add(Transform39);
{ Arrow Z }
Transform44 := TTransformNode.Create;
Transform44.Translation := Vector3(0, 0, 25);
Transform44.Rotation := Vector4(1, 0, 0, 1.57);
Shape45 := TShapeNode.Create;
Shape45.Geometry := Cylinder26;
Appearance47 := TAppearanceNode.Create;
Material48 := TMaterialNode.Create;
Material48.X3DName := 'BLUE';
Material48.DiffuseColor := Vector3(0, 0, 1);
Material48.EmissiveColor := Vector3(0, 0, 1);
Appearance47.Material := Material48;
Shape45.Appearance := Appearance47;
end;

procedure Initbumpyx_iteslidersPart3;
begin
Transform44.FdChildren.Add(Shape45);
Group23.FdChildren.Add(Transform44);
Transform49 := TTransformNode.Create;
Transform49.Translation := Vector3(0, 0, 50);
Transform49.Rotation := Vector4(1, 0, 0, 1.57);
Shape50 := TShapeNode.Create;
Shape50.Geometry := Cone31;
Appearance52 := TAppearanceNode.Create;
Appearance52.Material := Material48;
Shape50.Appearance := Appearance52;
Transform49.FdChildren.Add(Shape50);
Group23.FdChildren.Add(Transform49);
Layer18.FdChildren.Add(Group23);
{ the model that is being reviewed by the users of this scene }
Transform54 := TTransformNode.Create;
Transform54.X3DName := 'FlowerTransform';
{ <Inline DEF="Flower" url='"bumpyx_ite.x3d"' /> }
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background55 := TBackgroundNode.Create;
Background55.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background55.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background55.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background55.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background55.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background55.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Transform56 := TTransformNode.Create;
Shape57 := TShapeNode.Create;
{ <Sphere radius='40'></Sphere> }
IndexedFaceSet58 := TIndexedFaceSetNode.Create;
IndexedFaceSet58.Convex := False;
IndexedFaceSet58.X3DName := 'Orbit';
Coordinate59 := TCoordinateNode.Create;
Coordinate59.X3DName := 'OrbitCoordinates';
IndexedFaceSet58.Coord := Coordinate59;
Shape57.Geometry := IndexedFaceSet58;
Appearance60 := TAppearanceNode.Create;
Material61 := TMaterialNode.Create;
Material61.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material61.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance60.Material := Material61;
end;

procedure Initbumpyx_iteslidersPart4;
begin
ComposedCubeMapTexture62 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture62.X3DName := 'texture';
ImageTexture63 := TImageTextureNode.Create;
ImageTexture63.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture62.Back := ImageTexture63;
ImageTexture64 := TImageTextureNode.Create;
ImageTexture64.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture62.Bottom := ImageTexture64;
ImageTexture65 := TImageTextureNode.Create;
ImageTexture65.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture62.Front := ImageTexture65;
ImageTexture66 := TImageTextureNode.Create;
ImageTexture66.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture62.Left := ImageTexture66;
ImageTexture67 := TImageTextureNode.Create;
ImageTexture67.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture62.Right := ImageTexture67;
ImageTexture68 := TImageTextureNode.Create;
ImageTexture68.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture62.Top := ImageTexture68;
Appearance60.Texture := ComposedCubeMapTexture62;
ComposedShader69 := TComposedShaderNode.Create;
ComposedShader69.X3DName := 'x_iteShader';
ComposedShader69.Language := slGLSL;
FieldVal70 := TSFVec3f.CreateEvent(ComposedShader69, 'chromaticDispersion', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFNode.CreateUndefined(ComposedShader69, True, 'cube');
ComposedShader69.AddCustomFieldOrEvent(FieldVal71);
FieldVal71.Value := ComposedCubeMapTexture62;
FieldVal73 := TSFFloat.CreateEvent(ComposedShader69, 'bias', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFFloat.CreateEvent(ComposedShader69, 'scale', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFFloat.CreateEvent(ComposedShader69, 'power', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFFloat.Create(ComposedShader69, True, 'a', 15);
ComposedShader69.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFFloat.Create(ComposedShader69, True, 'b', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFFloat.Create(ComposedShader69, True, 'c', 5);
end;

procedure Initbumpyx_iteslidersPart5;
begin
ComposedShader69.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.Create(ComposedShader69, True, 'd', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(ComposedShader69, True, 'tdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFFloat.Create(ComposedShader69, True, 'pdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal81);
ShaderPart82 := TShaderPartNode.Create;
ShaderPart82.SetUrl(['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ShaderPart82.ShaderType := stVertex;
ComposedShader69.FdParts.Add(ShaderPart82);
ShaderPart83 := TShaderPartNode.Create;
ShaderPart83.SetUrl(['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ShaderPart83.ShaderType := stFragment;
ComposedShader69.FdParts.Add(ShaderPart83);
{ TO CONVERT TO A SPHERE }
{ <ShaderPart url='"../shaders/x_ite.vs" "https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs"' type="VERTEX" containerField='parts'></ShaderPart> }
{ <ShaderPart url='"../shaders/x_itebubbles.fs" "https://coderextreme.net/X3DJSONLD/src/main/shaders/xite_bubbles.fs"' containerField='parts' type='FRAGMENT'></ShaderPart> }
Appearance60.FdShaders.Add(ComposedShader69);
Shape57.Appearance := Appearance60;
Transform56.FdChildren.Add(Shape57);
Transform54.FdChildren.Add(Transform56);
Layer18.FdChildren.Add(Transform54);
Script84 := TScriptNode.Create;
Script84.X3DName := 'OrbitScript';
FieldVal85 := TMFVec3f.CreateUndefined(Script84, True, 'coordinates');
Script84.AddCustomFieldOrEvent(FieldVal85);
FieldVal86 := TMFInt32.CreateEvent(Script84, 'coordIndexes', False);
Script84.AddCustomFieldOrEvent(FieldVal86);
FieldVal87 := TSFFloat.Create(Script84, True, 'a', 10);
Script84.AddCustomFieldOrEvent(FieldVal87);
FieldVal88 := TSFFloat.Create(Script84, True, 'b', 10);
Script84.AddCustomFieldOrEvent(FieldVal88);
FieldVal89 := TSFFloat.Create(Script84, True, 'c', 2);
Script84.AddCustomFieldOrEvent(FieldVal89);
FieldVal90 := TSFFloat.Create(Script84, True, 'd', 2);
Script84.AddCustomFieldOrEvent(FieldVal90);
FieldVal91 := TSFFloat.Create(Script84, True, 'pdelta', 0);
Script84.AddCustomFieldOrEvent(FieldVal91);
FieldVal92 := TSFFloat.Create(Script84, True, 'tdelta', 0);
end;

procedure Initbumpyx_iteslidersPart6;
begin
Script84.AddCustomFieldOrEvent(FieldVal92);
Script84.SetUrl(['compiled:' + LineEnding +
  'initialize=Script84_initialize']);
Layer18.FdChildren.Add(Script84);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
SafeAddRoute(Layer18, FieldVal86, IndexedFaceSet58.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
SafeAddRoute(Layer18, FieldVal85.EventOut, Coordinate59.AnyEvent('set_point', False));
LayerSet17.FdLayers.Add(Layer18);
LayoutLayer95 := TLayoutLayerNode.Create;
LayoutLayer95.Pickable := True;
LayoutLayer95.SetObjectType(['ALL']);
Layout96 := TLayoutNode.Create;
Layout96.SetAlign(['LEFT', 'BOTTOM']);
Layout96.SetOffset([-0.2, 0.19]);
Layout96.SetSize([0.4, 0.6]);
LayoutLayer95.Layout := Layout96;
Viewport97 := TViewportNode.Create;
Viewport97.SetClipBoundary([0, 1, 0, 1]);
LayoutLayer95.FdViewport.Value := Viewport97;
Transform98 := TTransformNode.Create;
Transform98.Translation := Vector3(0, 0, -3);
Shape99 := TShapeNode.Create;
Appearance100 := TAppearanceNode.Create;
Material101 := TMaterialNode.Create;
Material101.DiffuseColor := Vector3(0, 0, 0);
Material101.Transparency := 0.7;
Appearance100.Material := Material101;
Shape99.Appearance := Appearance100;
Box102 := TBoxNode.Create;
Box102.Size := Vector3(100, 100, 0.02);
Shape99.Geometry := Box102;
Transform98.FdChildren.Add(Shape99);
LayoutLayer95.FdChildren.Add(Transform98);
Transform103 := TTransformNode.Create;
Transform103.X3DName := 'equationTransform';
Transform104 := TTransformNode.Create;
Transform104.Translation := Vector3(0, 0, -20);
Shape105 := TShapeNode.Create;
Text106 := TTextNode.Create;
Text106.X3DName := 'equation';
end;

procedure Initbumpyx_iteslidersPart7;
begin
Text106.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle107 := TFontStyleNode.Create;
FontStyle107.Size := 0.09;
Text106.FontStyle := FontStyle107;
Shape105.Geometry := Text106;
Appearance108 := TAppearanceNode.Create;
Material109 := TMaterialNode.Create;
Material109.DiffuseColor := Vector3(1, 1, 0);
Appearance108.Material := Material109;
Shape105.Appearance := Appearance108;
Transform104.FdChildren.Add(Shape105);
Transform103.FdChildren.Add(Transform104);
LayoutLayer95.FdChildren.Add(Transform103);
ProtoDeclare110 := CreateEmptyPrototype('SliderProto');
ProtoDeclare110.X3DName := 'SliderProto';
FieldVal112 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl112 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl112.FieldOrEvent := FieldVal112;
FieldVal112.ParentInterfaceDeclaration := FieldDecl112;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl112);
FieldVal113 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl113 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl113.FieldOrEvent := FieldVal113;
FieldVal113.ParentInterfaceDeclaration := FieldDecl113;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl113);
FieldVal114 := TSFVec3f.Create(nil, True, 'sensorTranslation', Vector3(0, 0, 0));
FieldDecl114 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl114.FieldOrEvent := FieldVal114;
FieldVal114.ParentInterfaceDeclaration := FieldDecl114;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl114);
FieldVal115 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl115 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl115.FieldOrEvent := FieldVal115;
FieldVal115.ParentInterfaceDeclaration := FieldDecl115;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl115);
FieldVal116 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl116 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl116.FieldOrEvent := FieldVal116;
FieldVal116.ParentInterfaceDeclaration := FieldDecl116;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl116);
end;

procedure Initbumpyx_iteslidersPart8;
begin
FieldVal117 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl117 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl117.FieldOrEvent := FieldVal117;
FieldVal117.ParentInterfaceDeclaration := FieldDecl117;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl117);
FieldVal118 := TMFString.CreateUndefined(nil, True, 'petNames');
FieldDecl118 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl118.FieldOrEvent := FieldVal118;
FieldVal118.ParentInterfaceDeclaration := FieldDecl118;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl118);
FieldVal119 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl119 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl119.FieldOrEvent := FieldVal119;
FieldVal119.ParentInterfaceDeclaration := FieldDecl119;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl119);
Group121 := TGroupNode.Create;
Transform122 := TTransformNode.Create;
Transform122.X3DName := 'protoSlider';
Transform122.Translation := Vector3(0, 0.7, 0);
Transform122.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform123 := TTransformNode.Create;
Transform123.X3DName := 'protoTransform';
Transform123.Translation := Vector3(0, 0, 0.1);
Transform123.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
PlaneSensor124 := TPlaneSensorNode.Create;
PlaneSensor124.X3DName := 'protoSensor';
PlaneSensor124.Description := 'Grab with mouse to adjust slider';
PlaneSensor124.MaxPosition := Vector2(1, 0);
Transform123.FdChildren.Add(PlaneSensor124);
Transform125 := TTransformNode.Create;
Transform125.Translation := Vector3(0, 0, 0);
TouchSensor126 := TTouchSensorNode.Create;
TouchSensor126.X3DName := 'protoTS';
Transform125.FdChildren.Add(TouchSensor126);
Transform123.FdChildren.Add(Transform125);
Transform127 := TTransformNode.Create;
Shape128 := TShapeNode.Create;
Text129 := TTextNode.Create;
Text129.X3DName := 'protoText';
Text129.SetText(['a=']);
end;

procedure Initbumpyx_iteslidersPart9;
begin
Text129.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
FontStyle130 := TFontStyleNode.Create;
FontStyle130.Size := 0.23;
Text129.FontStyle := FontStyle130;
Shape128.Geometry := Text129;
Appearance131 := TAppearanceNode.Create;
Material132 := TMaterialNode.Create;
Appearance131.Material := Material132;
Shape128.Appearance := Appearance131;
Transform127.FdChildren.Add(Shape128);
Transform123.FdChildren.Add(Transform127);
Transform122.FdChildren.Add(Transform123);
Group121.FdChildren.Add(Transform122);
Script133 := TScriptNode.Create;
Script133.X3DName := 'protoValueTransformerScript';
Script133.DirectOutput := True;
Script133.MustEvaluate := True;
FieldVal134 := TSFFloat.CreateUndefined(Script133, True, 'protoScale');
Script133.AddCustomFieldOrEvent(FieldVal134);
FieldVal135 := TMFString.CreateUndefined(Script133, True, 'petNames');
Script133.AddCustomFieldOrEvent(FieldVal135);
FieldVal136 := TSFString.CreateUndefined(Script133, True, 'protoParameterName');
Script133.AddCustomFieldOrEvent(FieldVal136);
FieldVal137 := TSFNode.CreateUndefined(Script133, True, 'shader');
Script133.AddCustomFieldOrEvent(FieldVal137);
FieldVal138 := TSFVec3f.CreateEvent(Script133, 'newTranslation', True);
Script133.AddCustomFieldOrEvent(FieldVal138);
FieldVal139 := TSFFloat.CreateEvent(Script133, 'protoValue_changed', False);
Script133.AddCustomFieldOrEvent(FieldVal139);
FieldVal140 := TMFString.CreateEvent(Script133, 'protoText_changed', False);
Script133.AddCustomFieldOrEvent(FieldVal140);
Script133.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script133.FieldOrEvent('petNames', True).IsClauseNamesAdd('petNames');
Script133.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script133.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script133.SetUrl(['compiled:' + LineEnding +
  'initialize=Script133_initialize' + LineEnding +
  'newTranslation=Script133_newTranslation']);
Group121.FdChildren.Add(Script133);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
SafeAddRoute(Group121, PlaneSensor124.AnyEvent('translation_changed', False), Transform123.AnyEvent('set_translation', False));
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
end;

procedure Initbumpyx_iteslidersPart10;
begin
SafeAddRoute(Group121, PlaneSensor124.AnyEvent('translation_changed', False), FieldVal138);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.string }
SafeAddRoute(Group121, FieldVal140, Text129.FdString.EventIn);
ProtoDeclare110.Node.FdChildren.Add(Group121);
X3D0.AddPrototype(ProtoDeclare110);
ProtoInstance144 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance144.X3DName := 'aPI';
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('sliderTranslation') <> nil) then (ProtoInstance144.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('transformTranslation') <> nil) then (ProtoInstance144.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('sensorTranslation') <> nil) then (ProtoInstance144.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('textString') <> nil) then (ProtoInstance144.Field('textString') as TMFString).Send(['a=']);
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('parameterScale') <> nil) then (ProtoInstance144.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('parameterName') <> nil) then (ProtoInstance144.Field('parameterName') as TSFString).Value := 'a';
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('petNames') <> nil) then (ProtoInstance144.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if (ProtoInstance144 <> nil) and (ProtoInstance144.Field('shaderNode') <> nil) then (ProtoInstance144.Field('shaderNode') as TSFNode).Value := ComposedShader69;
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
if ProtoInstance144Inst <> nil then LayoutLayer95.FdChildren.Add(ProtoInstance144Inst);
ProtoInstance154 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance154.X3DName := 'bPI';
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('sliderTranslation') <> nil) then (ProtoInstance154.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('transformTranslation') <> nil) then (ProtoInstance154.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('sensorTranslation') <> nil) then (ProtoInstance154.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('textString') <> nil) then (ProtoInstance154.Field('textString') as TMFString).Send(['b=']);
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('parameterScale') <> nil) then (ProtoInstance154.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('parameterName') <> nil) then (ProtoInstance154.Field('parameterName') as TSFString).Value := 'b';
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('petNames') <> nil) then (ProtoInstance154.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if (ProtoInstance154 <> nil) and (ProtoInstance154.Field('shaderNode') <> nil) then (ProtoInstance154.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance154Inst := nil;
if ProtoInstance154 <> nil then
  try
    ProtoInstance154Inst := ProtoInstance154.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance154);
      ProtoInstance154Inst := nil;
    end;
  end;
if ProtoInstance154Inst <> nil then LayoutLayer95.FdChildren.Add(ProtoInstance154Inst);
ProtoInstance164 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance164.X3DName := 'cPI';
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('sliderTranslation') <> nil) then (ProtoInstance164.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('transformTranslation') <> nil) then (ProtoInstance164.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('sensorTranslation') <> nil) then (ProtoInstance164.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('textString') <> nil) then (ProtoInstance164.Field('textString') as TMFString).Send(['c=']);
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('parameterScale') <> nil) then (ProtoInstance164.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('parameterName') <> nil) then (ProtoInstance164.Field('parameterName') as TSFString).Value := 'c';
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('petNames') <> nil) then (ProtoInstance164.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if (ProtoInstance164 <> nil) and (ProtoInstance164.Field('shaderNode') <> nil) then (ProtoInstance164.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance164Inst := nil;
if ProtoInstance164 <> nil then
  try
    ProtoInstance164Inst := ProtoInstance164.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance164);
      ProtoInstance164Inst := nil;
    end;
  end;
end;

procedure Initbumpyx_iteslidersPart11;
begin
if ProtoInstance164Inst <> nil then LayoutLayer95.FdChildren.Add(ProtoInstance164Inst);
ProtoInstance174 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance174.X3DName := 'dPI';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('sliderTranslation') <> nil) then (ProtoInstance174.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('transformTranslation') <> nil) then (ProtoInstance174.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('sensorTranslation') <> nil) then (ProtoInstance174.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('textString') <> nil) then (ProtoInstance174.Field('textString') as TMFString).Send(['d=']);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('parameterScale') <> nil) then (ProtoInstance174.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('parameterName') <> nil) then (ProtoInstance174.Field('parameterName') as TSFString).Value := 'd';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('petNames') <> nil) then (ProtoInstance174.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('shaderNode') <> nil) then (ProtoInstance174.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance174Inst := nil;
if ProtoInstance174 <> nil then
  try
    ProtoInstance174Inst := ProtoInstance174.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance174);
      ProtoInstance174Inst := nil;
    end;
  end;
if ProtoInstance174Inst <> nil then LayoutLayer95.FdChildren.Add(ProtoInstance174Inst);
ProtoInstance184 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance184.X3DName := 'tdeltaPI';
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('sliderTranslation') <> nil) then (ProtoInstance184.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('transformTranslation') <> nil) then (ProtoInstance184.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('sensorTranslation') <> nil) then (ProtoInstance184.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('textString') <> nil) then (ProtoInstance184.Field('textString') as TMFString).Send(['tdelta=']);
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('parameterScale') <> nil) then (ProtoInstance184.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('parameterName') <> nil) then (ProtoInstance184.Field('parameterName') as TSFString).Value := 'tdelta';
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('petNames') <> nil) then (ProtoInstance184.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if (ProtoInstance184 <> nil) and (ProtoInstance184.Field('shaderNode') <> nil) then (ProtoInstance184.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance184Inst := nil;
if ProtoInstance184 <> nil then
  try
    ProtoInstance184Inst := ProtoInstance184.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance184);
      ProtoInstance184Inst := nil;
    end;
  end;
if ProtoInstance184Inst <> nil then LayoutLayer95.FdChildren.Add(ProtoInstance184Inst);
ProtoInstance194 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance194.X3DName := 'pdeltaPI';
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('sliderTranslation') <> nil) then (ProtoInstance194.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('transformTranslation') <> nil) then (ProtoInstance194.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('sensorTranslation') <> nil) then (ProtoInstance194.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('textString') <> nil) then (ProtoInstance194.Field('textString') as TMFString).Send(['pdelta=']);
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('parameterScale') <> nil) then (ProtoInstance194.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('parameterName') <> nil) then (ProtoInstance194.Field('parameterName') as TSFString).Value := 'pdelta';
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('petNames') <> nil) then (ProtoInstance194.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if (ProtoInstance194 <> nil) and (ProtoInstance194.Field('shaderNode') <> nil) then (ProtoInstance194.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance194Inst := nil;
if ProtoInstance194 <> nil then
  try
    ProtoInstance194Inst := ProtoInstance194.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance194);
      ProtoInstance194Inst := nil;
    end;
  end;
if ProtoInstance194Inst <> nil then LayoutLayer95.FdChildren.Add(ProtoInstance194Inst);
LayerSet17.FdLayers.Add(LayoutLayer95);
Layer204 := TLayerNode.Create;
Layer204.Pickable := True;
end;

procedure Initbumpyx_iteslidersPart12;
begin
Layer204.SetObjectType(['ALL']);
Viewpoint205 := TViewpointNode.Create;
Viewpoint205.Description := 'My Humanoids';
Viewpoint205.FieldOfView := 1.570796;
Viewpoint205.Position := Vector3(0, 1.75, 80);
Layer204.FdChildren.Add(Viewpoint205);
Script206 := TScriptNode.Create;
Script206.X3DName := 'HumanoidScript';
Script206.DirectOutput := True;
Script206.MustEvaluate := True;
Script206.SetUrl(['compiled:' + LineEnding +
  '']);
Layer204.FdChildren.Add(Script206);
Group207 := TGroupNode.Create;
Group207.X3DName := 'humanoidGroup';
Group208 := TGroupNode.Create;
Group207.FdChildren.Add(Group208);
Layer204.FdChildren.Add(Group207);
LayerSet17.FdLayers.Add(Layer204);
Layer18.FdChildren.Add(Background55);
X3D0.FdChildren.Add(LayerSet17);
end;

function Createbumpyx_itesliders: TX3DRootNode;
var
  Binder: Tbumpyx_iteslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript84List) do
    FreeAndNil(CompiledScript84List[_i]);
  SetLength(CompiledScript84List, 0);
  for _i := 0 to High(CompiledScript133List) do
    FreeAndNil(CompiledScript133List[_i]);
  SetLength(CompiledScript133List, 0);
  for _i := 0 to High(CompiledScript206List) do
    FreeAndNil(CompiledScript206List[_i]);
  SetLength(CompiledScript206List, 0);
  Initbumpyx_iteslidersPart0;
  Initbumpyx_iteslidersPart1;
  Initbumpyx_iteslidersPart2;
  Initbumpyx_iteslidersPart3;
  Initbumpyx_iteslidersPart4;
  Initbumpyx_iteslidersPart5;
  Initbumpyx_iteslidersPart6;
  Initbumpyx_iteslidersPart7;
  Initbumpyx_iteslidersPart8;
  Initbumpyx_iteslidersPart9;
  Initbumpyx_iteslidersPart10;
  Initbumpyx_iteslidersPart11;
  Initbumpyx_iteslidersPart12;
  Binder := Tbumpyx_iteslidersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerbumpyx_iteslidersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript84List) do
  begin
    CompiledScript84List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript84List[_i].Initialized) then
      CompiledScript84List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript133List) do
  begin
    CompiledScript133List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript133List[_i].Initialized) then
      CompiledScript133List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript206List) do
  begin
    CompiledScript206List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachbumpyx_iteslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript84List) do
  begin
    CompiledScript84List[_i].Detach;
    FreeAndNil(CompiledScript84List[_i]);
  end;
  SetLength(CompiledScript84List, 0);
  for _i := 0 to High(CompiledScript133List) do
  begin
    CompiledScript133List[_i].Detach;
    FreeAndNil(CompiledScript133List[_i]);
  end;
  SetLength(CompiledScript133List, 0);
  for _i := 0 to High(CompiledScript206List) do
  begin
    CompiledScript206List[_i].Detach;
    FreeAndNil(CompiledScript206List[_i]);
  end;
  SetLength(CompiledScript206List, 0);
end;

procedure Updatebumpyx_iteslidersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript84List) do
    CompiledScript84List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript133List) do
    CompiledScript133List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript206List) do
    CompiledScript206List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyx_iteslidersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript84List) > 0 do
  begin
    FreeAndNil(CompiledScript84List[High(CompiledScript84List)]);
    SetLength(CompiledScript84List, Length(CompiledScript84List) - 1);
  end;
  while Length(CompiledScript133List) > 0 do
  begin
    FreeAndNil(CompiledScript133List[High(CompiledScript133List)]);
    SetLength(CompiledScript133List, Length(CompiledScript133List) - 1);
  end;
  while Length(CompiledScript206List) > 0 do
  begin
    FreeAndNil(CompiledScript206List[High(CompiledScript206List)]);
    SetLength(CompiledScript206List, Length(CompiledScript206List) - 1);
  end;
end.
