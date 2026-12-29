unit bumpyreducedurl;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbumpyreducedurl: TX3DRootNode;
procedure RegisterbumpyreducedurlScripts(const Scene: TCastleSceneCore);
procedure DetachbumpyreducedurlScripts;
procedure UpdatebumpyreducedurlScripts(const SecondsPassed: Single);
function HandleKeybumpyreducedurlScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript75Script_JsTimerKind = (TScript75Script_tkSayLater, TScript75Script_tkDelayedBeep, TScript75Script_tkGeneric);
  TScript75Script_JsTimer = record
    Id: Integer;
    Kind: TScript75Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript75Script_JsTimerArray = array of TScript75Script_JsTimer;
  TScript75Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript75Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript75Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript75Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript75Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript75Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript75Script_MFVec3Array = array of TVector3;
  TScript75Script_MFInt32Array = array of Int32;
  TScript75Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript75Script_MFVec3Array;
    FEvent_coordinates: TX3DEvent;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript75Script_MFInt32Array;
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
    FLastTime_set_a: TX3DTime;
    FLastTime_set_b: TX3DTime;
    FLastTime_set_c: TX3DTime;
    FLastTime_set_d: TX3DTime;
    FLastTime_set_pdelta: TX3DTime;
    FLastTime_set_tdelta: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript75Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript75Script_JsBeepEvent;
    FOnSpeak: TScript75Script_JsSpeechEvent;
    FOnStopSpeech: TScript75Script_JsStopSpeechEvent;
    FOnSaveText: TScript75Script_JsSaveTextEvent;
    FOnApplyImport: TScript75Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript75Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript75Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript75Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript75Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript75Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript75Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript75Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_a(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_a(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_b(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_b(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_c(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_c(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_d(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_d(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_pdelta(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_pdelta(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_tdelta(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_tdelta(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TScript122Script_JsTimerKind = (TScript122Script_tkSayLater, TScript122Script_tkDelayedBeep, TScript122Script_tkGeneric);
  TScript122Script_JsTimer = record
    Id: Integer;
    Kind: TScript122Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript122Script_JsTimerArray = array of TScript122Script_JsTimer;
  TScript122Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript122Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript122Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript122Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript122Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript122Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript122Script_MFStringArray = array of String;
  TScript122Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FFlushing_protoScale: Boolean;
    FpetNames: TScript122Script_MFStringArray;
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
    FprotoText_changed: TScript122Script_MFStringArray;
    FEvent_protoText_changed: TX3DEvent;
    FBack_protoText_changed: TMFString;
    FDirty_protoText_changed: Boolean;
    FLastTime_set_protoScale: TX3DTime;
    FLastTime_set_protoParameterName: TX3DTime;
    FLastTime_set_shader: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript122Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript122Script_JsBeepEvent;
    FOnSpeak: TScript122Script_JsSpeechEvent;
    FOnStopSpeech: TScript122Script_JsStopSpeechEvent;
    FOnSaveText: TScript122Script_JsSaveTextEvent;
    FOnApplyImport: TScript122Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript122Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function FieldToMFString(const Field: TX3DField): TScript122Script_MFStringArray;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript122Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript122Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript122Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript122Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript122Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript122Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_protoScale(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoScale(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_petNames(Value: TX3DField; const Time: TX3DTime);
    procedure Set_protoParameterName(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoParameterName(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_shader(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_shader(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript195Script_JsTimerKind = (TScript195Script_tkSayLater, TScript195Script_tkDelayedBeep, TScript195Script_tkGeneric);
  TScript195Script_JsTimer = record
    Id: Integer;
    Kind: TScript195Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript195Script_JsTimerArray = array of TScript195Script_JsTimer;
  TScript195Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript195Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript195Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript195Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript195Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript195Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript195Script_MFVec3Array = array of TVector3;
  TScript195Script_MFInt32Array = array of Int32;
  TScript195Script_MFStringArray = array of String;
  TScript195Script_JsObject = class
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
  TScript195Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FMasterGain: Single;
    FTimers: TScript195Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript195Script_JsBeepEvent;
    FOnSpeak: TScript195Script_JsSpeechEvent;
    FOnStopSpeech: TScript195Script_JsStopSpeechEvent;
    FOnSaveText: TScript195Script_JsSaveTextEvent;
    FOnApplyImport: TScript195Script_JsApplyImportEvent;
    FScene: TCastleSceneCore;
    FNamedKeys: array of String;
    FNamedNodes: array of TX3DNode;
    FJsOwned: array of TScript195Script_JsObject;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript195Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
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
    function JsSplit(const S, Sep: String): TScript195Script_MFStringArray;
    function JsParseFloat(const S: String): Single;
    function FieldToMFString(const Field: TX3DField): TScript195Script_MFStringArray;
    function NewJsObject: TScript195Script_JsObject;
    function FindObjectBy_id(const A: array of TScript195Script_JsObject; const V: String): TScript195Script_JsObject;
  public
    constructor Create(const AHandlerPrefix: String);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript195Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript195Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript195Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript195Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript195Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript195Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function AddHAnimJoint(const node: TScript195Script_JsObject; const Time: TX3DTime): TX3DNode;
    procedure UpdateJointPosition(const node: TScript195Script_JsObject; const hAnimJoint: TX3DNode; const Time: TX3DTime);
    procedure UpdateJointSphere(const node: TScript195Script_JsObject; const hAnimSegment: TX3DNode; const Time: TX3DTime);
    function AddHAnimSegment(const link: String; const sourceNode: TScript195Script_JsObject; const targetNode: TScript195Script_JsObject; const Time: TX3DTime): TX3DNode;
    procedure AddChild(const node: TX3DNode; const value: TX3DNode; const Time: TX3DTime);
    function EnsureHumanoidExists(const nick: String; const humanoidGroup: TX3DNode; const Time: TX3DTime): TX3DNode;
    function X3d_serveravatar(const usernumber: Integer; const dml: TScript195Script_MFStringArray; const allowedToken: TX3DNode; const Time: TX3DTime): Boolean;
    procedure AvatarData(Value: TX3DField; const Time: TX3DTime);
  end;

  TbumpyreducedurlScriptBinder = class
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
  ComposedShader62: TComposedShaderNode;
  FieldVal63: TX3DEvent;
  FieldVal64: TX3DEvent;
  FieldVal65: TX3DEvent;
  FieldVal66: TX3DEvent;
  FieldVal67: TSFFloat;
  FieldVal68: TSFFloat;
  FieldVal69: TSFFloat;
  FieldVal70: TSFFloat;
  FieldVal71: TSFFloat;
  FieldVal72: TSFFloat;
  ShaderPart73: TShaderPartNode;
  ShaderPart74: TShaderPartNode;
  Script75: TScriptNode;
  FieldVal76: TX3DEvent;
  FieldVal77: TX3DEvent;
  FieldVal78: TSFFloat;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  FieldVal81: TSFFloat;
  FieldVal82: TSFFloat;
  FieldVal83: TSFFloat;
  CompiledScript75List: array of TScript75Script;
  LayoutLayer86: TLayoutLayerNode;
  Layout87: TLayoutNode;
  Viewport88: TViewportNode;
  Transform89: TTransformNode;
  Shape90: TShapeNode;
  Appearance91: TAppearanceNode;
  Material92: TMaterialNode;
  Box93: TBoxNode;
  Transform94: TTransformNode;
  Transform95: TTransformNode;
  Shape96: TShapeNode;
  Text97: TTextNode;
  FontStyle98: TFontStyleNode;
  Appearance99: TAppearanceNode;
  Material100: TMaterialNode;
  ProtoDeclare101: TX3DPrototype;
  FieldDecl103: TX3DInterfaceDeclaration;
  FieldVal103: TSFVec3f;
  FieldDecl104: TX3DInterfaceDeclaration;
  FieldVal104: TSFVec3f;
  FieldDecl105: TX3DInterfaceDeclaration;
  FieldVal105: TSFVec3f;
  FieldDecl106: TX3DInterfaceDeclaration;
  FieldVal106: TMFString;
  FieldDecl107: TX3DInterfaceDeclaration;
  FieldVal107: TSFFloat;
  FieldDecl108: TX3DInterfaceDeclaration;
  FieldVal108: TSFString;
  FieldDecl109: TX3DInterfaceDeclaration;
  FieldVal109: TMFString;
  FieldDecl110: TX3DInterfaceDeclaration;
  FieldVal110: TSFNode;
  Group112: TGroupNode;
  Transform113: TTransformNode;
  Transform114: TTransformNode;
  PlaneSensor115: TPlaneSensorNode;
  Transform116: TTransformNode;
  Shape117: TShapeNode;
  Text118: TTextNode;
  FontStyle119: TFontStyleNode;
  Appearance120: TAppearanceNode;
  Material121: TMaterialNode;
  Script122: TScriptNode;
  FieldVal123: TSFFloat;
  FieldVal124: TMFString;
  FieldVal125: TSFString;
  FieldVal126: TSFNode;
  FieldVal127: TX3DEvent;
  FieldVal128: TX3DEvent;
  FieldVal129: TX3DEvent;
  CompiledScript122List: array of TScript122Script;
  ProtoInstance133: TX3DPrototypeNode;
  ProtoInstance133Inst: TX3DNode;
  ProtoInstance143: TX3DPrototypeNode;
  ProtoInstance143Inst: TX3DNode;
  ProtoInstance153: TX3DPrototypeNode;
  ProtoInstance153Inst: TX3DNode;
  ProtoInstance163: TX3DPrototypeNode;
  ProtoInstance163Inst: TX3DNode;
  ProtoInstance173: TX3DPrototypeNode;
  ProtoInstance173Inst: TX3DNode;
  ProtoInstance183: TX3DPrototypeNode;
  ProtoInstance183Inst: TX3DNode;
  Layer193: TLayerNode;
  Viewpoint194: TViewpointNode;
  Script195: TScriptNode;
  FieldVal196: TX3DEvent;
  CompiledScript195List: array of TScript195Script;
  Group197: TGroupNode;

constructor TScript75Script.Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fcoordinates := nil;
  FEvent_coordinates := nil;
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
  FLastTime_set_a := TX3DTime.Oldest;
  FLastTime_set_b := TX3DTime.Oldest;
  FLastTime_set_c := TX3DTime.Oldest;
  FLastTime_set_d := TX3DTime.Oldest;
  FLastTime_set_pdelta := TX3DTime.Oldest;
  FLastTime_set_tdelta := TX3DTime.Oldest;
  FEvent_coordinates := AEvent_coordinates;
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
  if FField_a <> nil then
    FField_a.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_a);
  if FField_b <> nil then
    FField_b.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_b);
  if FField_c <> nil then
    FField_c.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_c);
  if FField_d <> nil then
    FField_d.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_d);
  if FField_pdelta <> nil then
    FField_pdelta.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_pdelta);
  if FField_tdelta <> nil then
    FField_tdelta.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_tdelta);
end;

class function TScript75Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript75Script;
begin
  Result := TScript75Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('coordinates'), AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript75Script.Destroy;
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

procedure TScript75Script.Detach;
begin
  FScriptNode := nil;
  if FField_a <> nil then
  begin
    FField_a.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_a);
    FField_a := nil;
  end;
  if FField_b <> nil then
  begin
    FField_b.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_b);
    FField_b := nil;
  end;
  if FField_c <> nil then
  begin
    FField_c.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_c);
    FField_c := nil;
  end;
  if FField_d <> nil then
  begin
    FField_d.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_d);
    FField_d := nil;
  end;
  if FField_pdelta <> nil then
  begin
    FField_pdelta.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_pdelta);
    FField_pdelta := nil;
  end;
  if FField_tdelta <> nil then
  begin
    FField_tdelta.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_tdelta);
    FField_tdelta := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript75Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_coordinates then
  begin
    FDirty_coordinates := False;
    if FEvent_coordinates <> nil then
    begin
      FBack_coordinates.Items.Clear;
      for _i := 0 to High(Fcoordinates) do FBack_coordinates.Items.Add(Fcoordinates[_i]);
      FEvent_coordinates.Send(FBack_coordinates, Time);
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

function TScript75Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript75Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript75Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript75Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript75Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript75Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript75Script.JsSpeechCancel;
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

function TScript75Script.JsSetTimeout(const AKind: TScript75Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript75Script.JsClearTimeout(const AId: Integer);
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

function TScript75Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript75Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript75Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript75Script.Consume(const E: String);
begin
end;

procedure TScript75Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript75Script_JsTimer;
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
      TScript75Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript75Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript75Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_a', {$ifdef FPC}@{$endif}Set_a);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'a', {$ifdef FPC}@{$endif}Set_a);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_b', {$ifdef FPC}@{$endif}Set_b);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'b', {$ifdef FPC}@{$endif}Set_b);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_c', {$ifdef FPC}@{$endif}Set_c);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'c', {$ifdef FPC}@{$endif}Set_c);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_d', {$ifdef FPC}@{$endif}Set_d);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'd', {$ifdef FPC}@{$endif}Set_d);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_pdelta', {$ifdef FPC}@{$endif}Set_pdelta);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'pdelta', {$ifdef FPC}@{$endif}Set_pdelta);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_tdelta', {$ifdef FPC}@{$endif}Set_tdelta);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'tdelta', {$ifdef FPC}@{$endif}Set_tdelta);
end;

procedure TScript75Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  theta: Single;
  phi: Single;
  delta: Single;
  crds: TScript75Script_MFVec3Array;
  i: Integer;
  j: Integer;
  rho: Single;
  cis: TScript75Script_MFInt32Array;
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

procedure TScript75Script.OnNotif_set_a(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_a(Value, Time);
end;

procedure TScript75Script.Set_a(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_a then Exit;
  if (Time.Seconds = FLastTime_set_a.Seconds) and (Time.PlusTicks = FLastTime_set_a.PlusTicks) then Exit;
  FLastTime_set_a := Time;
  if not (Value is TSFFloat) then Exit;
  Fa := (TSFFloat(Value)).Value;
  FDirty_a := True;
  FlushOutputs(Time);
end;

procedure TScript75Script.OnNotif_set_b(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_b(Value, Time);
end;

procedure TScript75Script.Set_b(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_b then Exit;
  if (Time.Seconds = FLastTime_set_b.Seconds) and (Time.PlusTicks = FLastTime_set_b.PlusTicks) then Exit;
  FLastTime_set_b := Time;
  if not (Value is TSFFloat) then Exit;
  Fb := (TSFFloat(Value)).Value;
  FDirty_b := True;
  FlushOutputs(Time);
end;

procedure TScript75Script.OnNotif_set_c(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_c(Value, Time);
end;

procedure TScript75Script.Set_c(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_c then Exit;
  if (Time.Seconds = FLastTime_set_c.Seconds) and (Time.PlusTicks = FLastTime_set_c.PlusTicks) then Exit;
  FLastTime_set_c := Time;
  if not (Value is TSFFloat) then Exit;
  Fc := (TSFFloat(Value)).Value;
  FDirty_c := True;
  FlushOutputs(Time);
end;

procedure TScript75Script.OnNotif_set_d(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_d(Value, Time);
end;

procedure TScript75Script.Set_d(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_d then Exit;
  if (Time.Seconds = FLastTime_set_d.Seconds) and (Time.PlusTicks = FLastTime_set_d.PlusTicks) then Exit;
  FLastTime_set_d := Time;
  if not (Value is TSFFloat) then Exit;
  Fd := (TSFFloat(Value)).Value;
  FDirty_d := True;
  FlushOutputs(Time);
end;

procedure TScript75Script.OnNotif_set_pdelta(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_pdelta(Value, Time);
end;

procedure TScript75Script.Set_pdelta(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_pdelta then Exit;
  if (Time.Seconds = FLastTime_set_pdelta.Seconds) and (Time.PlusTicks = FLastTime_set_pdelta.PlusTicks) then Exit;
  FLastTime_set_pdelta := Time;
  if not (Value is TSFFloat) then Exit;
  Fpdelta := (TSFFloat(Value)).Value;
  FDirty_pdelta := True;
  FlushOutputs(Time);
end;

procedure TScript75Script.OnNotif_set_tdelta(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_tdelta(Value, Time);
end;

procedure TScript75Script.Set_tdelta(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_tdelta then Exit;
  if (Time.Seconds = FLastTime_set_tdelta.Seconds) and (Time.PlusTicks = FLastTime_set_tdelta.PlusTicks) then Exit;
  FLastTime_set_tdelta := Time;
  if not (Value is TSFFloat) then Exit;
  Ftdelta := (TSFFloat(Value)).Value;
  FDirty_tdelta := True;
  FlushOutputs(Time);
end;

constructor TScript122Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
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
  FFlushing_protoScale := False;
  FpetNames := nil;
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
  FLastTime_set_protoScale := TX3DTime.Oldest;
  FLastTime_set_protoParameterName := TX3DTime.Oldest;
  FLastTime_set_shader := TX3DTime.Oldest;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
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
  if FField_protoScale <> nil then
    FField_protoScale.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoScale);
  if FField_protoParameterName <> nil then
    FField_protoParameterName.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoParameterName);
  if FField_shader <> nil then
    FField_shader.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_shader);
end;

class function TScript122Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript122Script;
begin
  Result := TScript122Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('petNames') as TMFString, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.AnyEvent('protoValue_changed'), AScriptNode.AnyEvent('protoText_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript122Script.Destroy;
begin
  FreeAndNil(FBack_protoScale);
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

procedure TScript122Script.Detach;
begin
  FScriptNode := nil;
  if FField_protoScale <> nil then
  begin
    FField_protoScale.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_protoScale);
    FField_protoScale := nil;
  end;
  if FField_protoParameterName <> nil then
  begin
    FField_protoParameterName.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_protoParameterName);
    FField_protoParameterName := nil;
  end;
  if FField_shader <> nil then
  begin
    FField_shader.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_shader);
    FField_shader := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript122Script.FlushOutputs(const Time: TX3DTime);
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

function TScript122Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript122Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript122Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript122Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript122Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript122Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript122Script.JsSpeechCancel;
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

function TScript122Script.JsSetTimeout(const AKind: TScript122Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript122Script.JsClearTimeout(const AId: Integer);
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

function TScript122Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript122Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript122Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript122Script.Consume(const E: String);
begin
end;

procedure TScript122Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript122Script_JsTimer;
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
      TScript122Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript122Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript122Script.FieldToMFString(const Field: TX3DField): TScript122Script_MFStringArray;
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

procedure TScript122Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

function TScript122Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript122Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoScale', {$ifdef FPC}@{$endif}Set_protoScale);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoScale', {$ifdef FPC}@{$endif}Set_protoScale);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_petNames', {$ifdef FPC}@{$endif}Set_petNames);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoParameterName', {$ifdef FPC}@{$endif}Set_protoParameterName);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoParameterName', {$ifdef FPC}@{$endif}Set_protoParameterName);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_shader', {$ifdef FPC}@{$endif}Set_shader);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'shader', {$ifdef FPC}@{$endif}Set_shader);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript122Script.OnNotif_set_protoScale(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoScale(Value, Time);
end;

procedure TScript122Script.Set_protoScale(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_protoScale then Exit;
  if (Time.Seconds = FLastTime_set_protoScale.Seconds) and (Time.PlusTicks = FLastTime_set_protoScale.PlusTicks) then Exit;
  FLastTime_set_protoScale := Time;
  if not (Value is TSFFloat) then Exit;
  FprotoScale := (TSFFloat(Value)).Value;
  FDirty_protoScale := True;
  FlushOutputs(Time);
end;

procedure TScript122Script.Set_petNames(Value: TX3DField; const Time: TX3DTime);
var
  _arg_value: TScript122Script_MFStringArray;
begin
  _arg_value := FieldToMFString(Value);
  FpetNames := _arg_value;
  FlushOutputs(Time);
end;

procedure TScript122Script.OnNotif_set_protoParameterName(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoParameterName(Value, Time);
end;

procedure TScript122Script.Set_protoParameterName(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_protoParameterName then Exit;
  if (Time.Seconds = FLastTime_set_protoParameterName.Seconds) and (Time.PlusTicks = FLastTime_set_protoParameterName.PlusTicks) then Exit;
  FLastTime_set_protoParameterName := Time;
  if not (Value is TSFString) then Exit;
  FprotoParameterName := (TSFString(Value)).Value;
  FDirty_protoParameterName := True;
  FlushOutputs(Time);
end;

procedure TScript122Script.OnNotif_set_shader(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_shader(Value, Time);
end;

procedure TScript122Script.Set_shader(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_shader then Exit;
  if (Time.Seconds = FLastTime_set_shader.Seconds) and (Time.PlusTicks = FLastTime_set_shader.PlusTicks) then Exit;
  FLastTime_set_shader := Time;
  if not (Value is TSFNode) then Exit;
  Fshader := (TSFNode(Value)).Value;
  FDirty_shader := True;
  FlushOutputs(Time);
end;

procedure TScript122Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  scaled: Single;
  _mf0: TScript122Script_MFStringArray;
begin
  if not (Value is TSFVec3f) then Exit;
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

constructor TScript195Script.Create(const AHandlerPrefix: String);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FScene := nil;
end;

class function TScript195Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript195Script;
begin
  Result := TScript195Script.Create(AHandlerPrefix);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript195Script.Destroy;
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

procedure TScript195Script.Detach;
begin
  FScriptNode := nil;
  FScene := nil;
    SetLength(FTimers, 0);
end;

procedure TScript195Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript195Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript195Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript195Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript195Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript195Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript195Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript195Script.JsSpeechCancel;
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

function TScript195Script.JsSetTimeout(const AKind: TScript195Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript195Script.JsClearTimeout(const AId: Integer);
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

function TScript195Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript195Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript195Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript195Script.Consume(const E: String);
begin
end;

procedure TScript195Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript195Script_JsTimer;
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
      TScript195Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript195Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript195Script.X3DCreateNode(const AName: String): TX3DNode;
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

procedure TScript195Script.X3DAddNamedNode(const AName: String; const ANode: TX3DNode);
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

procedure TScript195Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

function TScript195Script.GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFNode) and (Idx >= 0) and (Idx < TMFNode(FOE).Count) then
    Result := TMFNode(FOE)[Idx];
end;

function TScript195Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript195Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

procedure TScript195Script.SendNodeSFNode(const Node: TX3DNode; const EventName: String; const Val: TX3DNode; const Time: TX3DTime);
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

procedure TScript195Script.SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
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

procedure TScript195Script.SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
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

procedure TScript195Script.X3DPushNode(const Parent: TX3DNode; const FieldName: String; const Child: TX3DNode);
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

function TScript195Script.X3DGetNamedNode(const AName: String): TX3DNode;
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

function TScript195Script.JsSplit(const S, Sep: String): TScript195Script_MFStringArray;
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

function TScript195Script.JsParseFloat(const S: String): Single;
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

function TScript195Script.FieldToMFString(const Field: TX3DField): TScript195Script_MFStringArray;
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

function TScript195Script.NewJsObject: TScript195Script_JsObject;
begin
  Result := TScript195Script_JsObject.Create;
  SetLength(FJsOwned, Length(FJsOwned) + 1);
  FJsOwned[High(FJsOwned)] := Result;
end;

function TScript195Script.FindObjectBy_id(const A: array of TScript195Script_JsObject; const V: String): TScript195Script_JsObject;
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

procedure TScript195Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  FScene := Scene;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'avatarData', {$ifdef FPC}@{$endif}AvatarData);
end;

function TScript195Script.AddHAnimJoint(const node: TScript195Script_JsObject; const Time: TX3DTime): TX3DNode;
var
  hAnimJoint: TX3DNode;
begin
  hAnimJoint := X3DCreateNode('HAnimJoint');
  X3DAddNamedNode(node.id, hAnimJoint);
  UpdateJointPosition(node, hAnimJoint, Time);
  Result := hAnimJoint;
  Exit;
end;

procedure TScript195Script.UpdateJointPosition(const node: TScript195Script_JsObject; const hAnimJoint: TX3DNode; const Time: TX3DTime);
begin
  SendNodeVec3(hAnimJoint, 'center', Vector3(node.X, node.Y, node.Z), Time);
  SendNodeVec3(hAnimJoint, 'translation', Vector3(node.offsetx, node.offsety, node.offsetz), Time);
end;

procedure TScript195Script.UpdateJointSphere(const node: TScript195Script_JsObject; const hAnimSegment: TX3DNode; const Time: TX3DTime);
begin
  SendNodeVec3(GetNodeSFNode(GetNodeSFNode(GetNodeMFNodeItem(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'children', 0), 'appearance'), 'material'), 'diffuseColor', Vector3(node.red, node.green, node.blue), Time);
  SendNodeVec3(GetNodeSFNode(GetNodeSFNode(GetNodeMFNodeItem(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'children', 0), 'appearance'), 'material'), 'emissiveColor', Vector3(node.red, node.green, node.blue), Time);
  SendNodeVec3(GetNodeMFNodeItem(hAnimSegment, 'children', 0), 'translation', Vector3(node.X + node.offsetx, node.Y + node.offsety, node.Z + node.offsetz), Time);
end;

function TScript195Script.AddHAnimSegment(const link: String; const sourceNode: TScript195Script_JsObject; const targetNode: TScript195Script_JsObject; const Time: TX3DTime): TX3DNode;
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
  _mf0: TScript195Script_MFVec3Array;
  _mf1: TScript195Script_MFInt32Array;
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

procedure TScript195Script.AddChild(const node: TX3DNode; const value: TX3DNode; const Time: TX3DTime);
begin
  X3DPushNode(node, 'children', value);
end;

function TScript195Script.EnsureHumanoidExists(const nick: String; const humanoidGroup: TX3DNode; const Time: TX3DTime): TX3DNode;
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

function TScript195Script.X3d_serveravatar(const usernumber: Integer; const dml: TScript195Script_MFStringArray; const allowedToken: TX3DNode; const Time: TX3DTime): Boolean;
var
  header: TScript195Script_MFStringArray;
  command: TScript195Script_MFStringArray;
  _fe_i_0: Integer;
  line: String;
  index: Integer;
  header_command: TScript195Script_MFStringArray;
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
  node: TScript195Script_JsObject;
  humanoidGroup: TX3DNode;
  hAnimHumanoid: TX3DNode;
  hAnimJoint: TX3DNode;
  sourceNode: TScript195Script_JsObject;
  targetNode: TScript195Script_JsObject;
  sql_2: String;
  link: String;
  hAnimSegment: TX3DNode;
  coordinate: TX3DNode;
  _mf2: TScript195Script_MFVec3Array;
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
    header_command := JsSplit(line, ',');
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
      node := FindObjectBy_id(nodes, nick_2 + command[ID]);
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
      if not (((hAnimJoints[System.Trunc(node.id)]) <> 0)) then
      begin
        if hAnimHumanoid <> nil then
        begin
          X3DPushNode(hAnimHumanoid, 'skeleton', hAnimJoint);
        end
        else
        begin
          WriteLn('FATAL JOINT', node.id);
        end;
        if (System.Trunc(node.id)) >= Length(hAnimJoints) then SetLength(hAnimJoints, (System.Trunc(node.id)) + 1);
        hAnimJoints[System.Trunc(node.id)] := hAnimJoint;
        SetLength(nodes, Length(nodes) + 1);
        nodes[High(nodes)] := node;
      end
      else
      begin
        if (System.Trunc(node.id)) >= Length(hAnimJoints) then SetLength(hAnimJoints, (System.Trunc(node.id)) + 1);
        hAnimJoints[System.Trunc(node.id)] := hAnimJoint;
      end;
    end
    else if command[GEOMETRY] = 'S' then
    begin
      sourceNode := FindObjectBy_id(nodes, nick_2 + command[SOURCE]);
      targetNode := FindObjectBy_id(nodes, nick_2 + command[TARGET]);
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
          if (hAnimSegment <> nil) and (not (((linksShapes[System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)]) <> 0))) then
          begin
            if (System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)) >= Length(linksShapes) then SetLength(linksShapes, (System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)) + 1);
            linksShapes[System.Trunc('' + sourceNode.id + '-' + targetNode.id + '-' + link)] := hAnimSegment;
            AddChild(hAnimJoints[System.Trunc(sourceNode.id)], hAnimSegment, Time);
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

procedure TScript195Script.AvatarData(Value: TX3DField; const Time: TX3DTime);
var
  _arg_value: TScript195Script_MFStringArray;
begin
  _arg_value := FieldToMFString(Value);
  X3d_serveravatar(0, _arg_value, nil, Time);
end;

procedure TbumpyreducedurlScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script75_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript75List);
    Prefix := 'Script75_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_a=' + Prefix + 'set_a' + LineEnding +
      'a=' + Prefix + 'a' + LineEnding +
      'set_b=' + Prefix + 'set_b' + LineEnding +
      'b=' + Prefix + 'b' + LineEnding +
      'set_c=' + Prefix + 'set_c' + LineEnding +
      'c=' + Prefix + 'c' + LineEnding +
      'set_d=' + Prefix + 'set_d' + LineEnding +
      'd=' + Prefix + 'd' + LineEnding +
      'set_pdelta=' + Prefix + 'set_pdelta' + LineEnding +
      'pdelta=' + Prefix + 'pdelta' + LineEnding +
      'set_tdelta=' + Prefix + 'set_tdelta' + LineEnding +
      'tdelta=' + Prefix + 'tdelta']);
    SetLength(CompiledScript75List, Idx + 1);
    CompiledScript75List[Idx] := TScript75Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script122_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript122List);
    Prefix := 'Script122_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_protoScale=' + Prefix + 'set_protoScale' + LineEnding +
      'protoScale=' + Prefix + 'protoScale' + LineEnding +
      'set_petNames=' + Prefix + 'set_petNames' + LineEnding +
      'set_protoParameterName=' + Prefix + 'set_protoParameterName' + LineEnding +
      'protoParameterName=' + Prefix + 'protoParameterName' + LineEnding +
      'set_shader=' + Prefix + 'set_shader' + LineEnding +
      'shader=' + Prefix + 'shader' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript122List, Idx + 1);
    CompiledScript122List[Idx] := TScript122Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script195_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript195List);
    Prefix := 'Script195_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'avatarData=' + Prefix + 'avatarData']);
    SetLength(CompiledScript195List, Idx + 1);
    CompiledScript195List[Idx] := TScript195Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbumpyreducedurlPart0;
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
X3D0.Meta['title'] := 'bumpyreducedurl.x3d';
X3D0.Meta['description'] := 'Bumpy flower with prototype sliders*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['generator'] := 'NeoVim';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/bumpyreducedurl.x3d';
X3D0.Meta['license'] := 'license.html';
{ LayerSet with three layers, navigation happens in layer 1 }
LayerSet17 := TLayerSetNode.Create;
LayerSet17.ActiveLayer := 1;
LayerSet17.SetOrder([1, 2, 3]);
{ the first Layer contains the main scenery - "The Review of the Flower" }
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
DirectionalLight21 := TDirectionalLightNode.Create;
DirectionalLight21.AmbientIntensity := 0.2;
DirectionalLight21.Direction := Vector3(-1, -0.1, -1);
Layer18.FdChildren.Add(DirectionalLight21);
Viewpoint22 := TViewpointNode.Create;
end;

procedure InitbumpyreducedurlPart1;
begin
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
Appearance32.Material := Material28;
Shape30.Appearance := Appearance32;
Transform29.FdChildren.Add(Shape30);
Group23.FdChildren.Add(Transform29);
{ Arrow Y }
end;

procedure InitbumpyreducedurlPart2;
begin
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
Transform44.FdChildren.Add(Shape45);
Group23.FdChildren.Add(Transform44);
Transform49 := TTransformNode.Create;
Transform49.Translation := Vector3(0, 0, 50);
Transform49.Rotation := Vector4(1, 0, 0, 1.57);
end;

procedure InitbumpyreducedurlPart3;
begin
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
Background55 := TBackgroundNode.Create;
Background55.SetGroundColor([Vector3(0, 1, 0)]);
Background55.SetSkyColor([Vector3(0, 0, 1)]);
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
{ Shader for flower shape }
ComposedShader62 := TComposedShaderNode.Create;
ComposedShader62.X3DName := 'x_iteShader';
ComposedShader62.Language := slGLSL;
FieldVal63 := TSFVec3f.CreateEvent(ComposedShader62, 'chromaticDispersion', True);
ComposedShader62.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TSFFloat.CreateEvent(ComposedShader62, 'bias', True);
ComposedShader62.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TSFFloat.CreateEvent(ComposedShader62, 'scale', True);
ComposedShader62.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TSFFloat.CreateEvent(ComposedShader62, 'power', True);
end;

procedure InitbumpyreducedurlPart4;
begin
ComposedShader62.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TSFFloat.Create(ComposedShader62, True, 'a', 15);
ComposedShader62.AddCustomFieldOrEvent(FieldVal67);
FieldVal68 := TSFFloat.Create(ComposedShader62, True, 'b', 5);
ComposedShader62.AddCustomFieldOrEvent(FieldVal68);
FieldVal69 := TSFFloat.Create(ComposedShader62, True, 'c', 5);
ComposedShader62.AddCustomFieldOrEvent(FieldVal69);
FieldVal70 := TSFFloat.Create(ComposedShader62, True, 'd', 5);
ComposedShader62.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFFloat.Create(ComposedShader62, True, 'tdelta', 0);
ComposedShader62.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TSFFloat.Create(ComposedShader62, True, 'pdelta', 0);
ComposedShader62.AddCustomFieldOrEvent(FieldVal72);
ShaderPart73 := TShaderPartNode.Create;
ShaderPart73.SetUrl(['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ShaderPart73.ShaderType := stVertex;
ComposedShader62.FdParts.Add(ShaderPart73);
ShaderPart74 := TShaderPartNode.Create;
ShaderPart74.SetUrl(['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ShaderPart74.ShaderType := stFragment;
ComposedShader62.FdParts.Add(ShaderPart74);
{ TO CONVERT TO A SPHERE }
{ <ShaderPart url='"../shaders/x_ite.vs" "https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs"' type="VERTEX" containerField='parts'></ShaderPart> }
{ <ShaderPart url='"../shaders/x_itebubbles.fs" "https://coderextreme.net/X3DJSONLD/src/main/shaders/xite_bubbles.fs"' containerField='parts' type='FRAGMENT'></ShaderPart> }
Appearance60.FdShaders.Add(ComposedShader62);
Shape57.Appearance := Appearance60;
Transform56.FdChildren.Add(Shape57);
Transform54.FdChildren.Add(Transform56);
Layer18.FdChildren.Add(Transform54);
Script75 := TScriptNode.Create;
Script75.X3DName := 'OrbitScript';
FieldVal76 := TMFVec3f.CreateEvent(Script75, 'coordinates', False);
Script75.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TMFInt32.CreateEvent(Script75, 'coordIndexes', False);
Script75.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFFloat.Create(Script75, True, 'a', 10);
Script75.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.Create(Script75, True, 'b', 10);
Script75.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(Script75, True, 'c', 2);
end;

procedure InitbumpyreducedurlPart5;
begin
Script75.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFFloat.Create(Script75, True, 'd', 2);
Script75.AddCustomFieldOrEvent(FieldVal81);
FieldVal82 := TSFFloat.Create(Script75, True, 'pdelta', 0);
Script75.AddCustomFieldOrEvent(FieldVal82);
FieldVal83 := TSFFloat.Create(Script75, True, 'tdelta', 0);
Script75.AddCustomFieldOrEvent(FieldVal83);
Script75.SetUrl(['compiled:' + LineEnding +
  'initialize=Script75_initialize' + LineEnding +
  'set_a=Script75_set_a' + LineEnding +
  'a=Script75_a' + LineEnding +
  'set_b=Script75_set_b' + LineEnding +
  'b=Script75_b' + LineEnding +
  'set_c=Script75_set_c' + LineEnding +
  'c=Script75_c' + LineEnding +
  'set_d=Script75_set_d' + LineEnding +
  'd=Script75_d' + LineEnding +
  'set_pdelta=Script75_set_pdelta' + LineEnding +
  'pdelta=Script75_pdelta' + LineEnding +
  'set_tdelta=Script75_set_tdelta' + LineEnding +
  'tdelta=Script75_tdelta']);
Layer18.FdChildren.Add(Script75);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
SafeAddRoute(Layer18, FieldVal77, IndexedFaceSet58.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
SafeAddRoute(Layer18, FieldVal76, Coordinate59.AnyEvent('set_point', False));
LayerSet17.FdLayers.Add(Layer18);
LayoutLayer86 := TLayoutLayerNode.Create;
LayoutLayer86.Pickable := True;
LayoutLayer86.SetObjectType(['ALL']);
Layout87 := TLayoutNode.Create;
Layout87.SetAlign(['LEFT', 'BOTTOM']);
Layout87.SetOffset([-0.2, 0.19]);
Layout87.SetSize([0.4, 0.6]);
LayoutLayer86.Layout := Layout87;
Viewport88 := TViewportNode.Create;
Viewport88.SetClipBoundary([0, 1, 0, 1]);
LayoutLayer86.FdViewport.Value := Viewport88;
Transform89 := TTransformNode.Create;
Transform89.Translation := Vector3(0, 0, -3);
Shape90 := TShapeNode.Create;
Appearance91 := TAppearanceNode.Create;
Material92 := TMaterialNode.Create;
Material92.DiffuseColor := Vector3(0, 0, 0);
Material92.Transparency := 0.7;
Appearance91.Material := Material92;
Shape90.Appearance := Appearance91;
Box93 := TBoxNode.Create;
Box93.Size := Vector3(100, 100, 0.02);
Shape90.Geometry := Box93;
Transform89.FdChildren.Add(Shape90);
LayoutLayer86.FdChildren.Add(Transform89);
Transform94 := TTransformNode.Create;
end;

procedure InitbumpyreducedurlPart6;
begin
Transform94.X3DName := 'equationTransform';
Transform95 := TTransformNode.Create;
Transform95.Translation := Vector3(0, 0, -20);
Shape96 := TShapeNode.Create;
Text97 := TTextNode.Create;
Text97.X3DName := 'equation';
Text97.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle98 := TFontStyleNode.Create;
FontStyle98.Size := 0.09;
Text97.FontStyle := FontStyle98;
Shape96.Geometry := Text97;
Appearance99 := TAppearanceNode.Create;
Material100 := TMaterialNode.Create;
Material100.DiffuseColor := Vector3(1, 1, 0);
Appearance99.Material := Material100;
Shape96.Appearance := Appearance99;
Transform95.FdChildren.Add(Shape96);
Transform94.FdChildren.Add(Transform95);
LayoutLayer86.FdChildren.Add(Transform94);
ProtoDeclare101 := CreateEmptyPrototype('SliderProto');
ProtoDeclare101.X3DName := 'SliderProto';
FieldVal103 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl103 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl103.FieldOrEvent := FieldVal103;
FieldVal103.ParentInterfaceDeclaration := FieldDecl103;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl103);
FieldVal104 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl104 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl104.FieldOrEvent := FieldVal104;
FieldVal104.ParentInterfaceDeclaration := FieldDecl104;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl104);
FieldVal105 := TSFVec3f.Create(nil, True, 'sensorTranslation', Vector3(0, 0, 0));
FieldDecl105 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl105.FieldOrEvent := FieldVal105;
FieldVal105.ParentInterfaceDeclaration := FieldDecl105;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl105);
FieldVal106 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl106 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl106.FieldOrEvent := FieldVal106;
FieldVal106.ParentInterfaceDeclaration := FieldDecl106;
end;

procedure InitbumpyreducedurlPart7;
begin
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl106);
FieldVal107 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl107 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl107.FieldOrEvent := FieldVal107;
FieldVal107.ParentInterfaceDeclaration := FieldDecl107;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl107);
FieldVal108 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl108 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl108.FieldOrEvent := FieldVal108;
FieldVal108.ParentInterfaceDeclaration := FieldDecl108;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl108);
FieldVal109 := TMFString.CreateUndefined(nil, False, 'petNames');
FieldDecl109 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl109.FieldOrEvent := FieldVal109;
FieldVal109.ParentInterfaceDeclaration := FieldDecl109;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl109);
FieldVal110 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl110 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl110.FieldOrEvent := FieldVal110;
FieldVal110.ParentInterfaceDeclaration := FieldDecl110;
ProtoDeclare101.InterfaceDeclarations.Add(FieldDecl110);
Group112 := TGroupNode.Create;
Transform113 := TTransformNode.Create;
Transform113.X3DName := 'protoSlider';
Transform113.Translation := Vector3(0, 0.7, 0);
Transform113.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform114 := TTransformNode.Create;
Transform114.X3DName := 'protoTransform';
Transform114.Translation := Vector3(0, 0, 0.1);
Transform114.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
PlaneSensor115 := TPlaneSensorNode.Create;
PlaneSensor115.X3DName := 'protoSensor';
PlaneSensor115.Description := 'Grab with mouse to adjust slider';
PlaneSensor115.MaxPosition := Vector2(1, 0);
Transform114.FdChildren.Add(PlaneSensor115);
Transform116 := TTransformNode.Create;
Shape117 := TShapeNode.Create;
Text118 := TTextNode.Create;
Text118.X3DName := 'protoText';
Text118.SetText(['a=']);
end;

procedure InitbumpyreducedurlPart8;
begin
Text118.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
FontStyle119 := TFontStyleNode.Create;
FontStyle119.Size := 0.23;
Text118.FontStyle := FontStyle119;
Shape117.Geometry := Text118;
Appearance120 := TAppearanceNode.Create;
Material121 := TMaterialNode.Create;
Appearance120.Material := Material121;
Shape117.Appearance := Appearance120;
Transform116.FdChildren.Add(Shape117);
Transform114.FdChildren.Add(Transform116);
Transform113.FdChildren.Add(Transform114);
Group112.FdChildren.Add(Transform113);
Script122 := TScriptNode.Create;
Script122.X3DName := 'protoValueTransformerScript';
Script122.DirectOutput := True;
Script122.MustEvaluate := True;
FieldVal123 := TSFFloat.CreateUndefined(Script122, True, 'protoScale');
Script122.AddCustomFieldOrEvent(FieldVal123);
FieldVal124 := TMFString.CreateUndefined(Script122, False, 'petNames');
Script122.AddCustomFieldOrEvent(FieldVal124);
FieldVal125 := TSFString.CreateUndefined(Script122, True, 'protoParameterName');
Script122.AddCustomFieldOrEvent(FieldVal125);
FieldVal126 := TSFNode.CreateUndefined(Script122, True, 'shader');
Script122.AddCustomFieldOrEvent(FieldVal126);
FieldVal127 := TSFVec3f.CreateEvent(Script122, 'newTranslation', True);
Script122.AddCustomFieldOrEvent(FieldVal127);
FieldVal128 := TSFFloat.CreateEvent(Script122, 'protoValue_changed', False);
Script122.AddCustomFieldOrEvent(FieldVal128);
FieldVal129 := TMFString.CreateEvent(Script122, 'protoText_changed', False);
Script122.AddCustomFieldOrEvent(FieldVal129);
Script122.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script122.FieldOrEvent('petNames', True).IsClauseNamesAdd('petNames');
Script122.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script122.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script122.SetUrl(['compiled:' + LineEnding +
  'set_protoScale=Script122_set_protoScale' + LineEnding +
  'protoScale=Script122_protoScale' + LineEnding +
  'set_petNames=Script122_set_petNames' + LineEnding +
  'set_protoParameterName=Script122_set_protoParameterName' + LineEnding +
  'protoParameterName=Script122_protoParameterName' + LineEnding +
  'set_shader=Script122_set_shader' + LineEnding +
  'shader=Script122_shader' + LineEnding +
  'newTranslation=Script122_newTranslation']);
Group112.FdChildren.Add(Script122);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
SafeAddRoute(Group112, PlaneSensor115.AnyEvent('translation_changed', False), Transform114.AnyEvent('set_translation', False));
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
end;

procedure InitbumpyreducedurlPart9;
begin
SafeAddRoute(Group112, PlaneSensor115.AnyEvent('translation_changed', False), FieldVal127);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.string }
SafeAddRoute(Group112, FieldVal129, Text118.FdString.EventIn);
ProtoDeclare101.Node.FdChildren.Add(Group112);
X3D0.AddPrototype(ProtoDeclare101);
ProtoInstance133 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare101);
ProtoInstance133.X3DName := 'aPI';
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('sliderTranslation') <> nil) then (ProtoInstance133.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('transformTranslation') <> nil) then (ProtoInstance133.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('sensorTranslation') <> nil) then (ProtoInstance133.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('textString') <> nil) then (ProtoInstance133.Field('textString') as TMFString).Send(['a=']);
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('parameterScale') <> nil) then (ProtoInstance133.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('parameterName') <> nil) then (ProtoInstance133.Field('parameterName') as TSFString).Value := 'a';
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('petNames') <> nil) then (ProtoInstance133.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if (ProtoInstance133 <> nil) and (ProtoInstance133.Field('shaderNode') <> nil) then (ProtoInstance133.Field('shaderNode') as TSFNode).Value := ComposedShader62;
ProtoInstance133Inst := nil;
if ProtoInstance133 <> nil then
  try
    ProtoInstance133Inst := ProtoInstance133.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance133);
      ProtoInstance133Inst := nil;
    end;
  end;
if ProtoInstance133Inst <> nil then LayoutLayer86.FdChildren.Add(ProtoInstance133Inst);
ProtoInstance143 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare101);
ProtoInstance143.X3DName := 'bPI';
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('sliderTranslation') <> nil) then (ProtoInstance143.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('transformTranslation') <> nil) then (ProtoInstance143.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('sensorTranslation') <> nil) then (ProtoInstance143.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('textString') <> nil) then (ProtoInstance143.Field('textString') as TMFString).Send(['b=']);
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('parameterScale') <> nil) then (ProtoInstance143.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('parameterName') <> nil) then (ProtoInstance143.Field('parameterName') as TSFString).Value := 'b';
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('petNames') <> nil) then (ProtoInstance143.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if (ProtoInstance143 <> nil) and (ProtoInstance143.Field('shaderNode') <> nil) then (ProtoInstance143.Field('shaderNode') as TSFNode).Value := ComposedShader62;
ProtoInstance143Inst := nil;
if ProtoInstance143 <> nil then
  try
    ProtoInstance143Inst := ProtoInstance143.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance143);
      ProtoInstance143Inst := nil;
    end;
  end;
if ProtoInstance143Inst <> nil then LayoutLayer86.FdChildren.Add(ProtoInstance143Inst);
ProtoInstance153 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare101);
ProtoInstance153.X3DName := 'cPI';
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('sliderTranslation') <> nil) then (ProtoInstance153.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('transformTranslation') <> nil) then (ProtoInstance153.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('sensorTranslation') <> nil) then (ProtoInstance153.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('textString') <> nil) then (ProtoInstance153.Field('textString') as TMFString).Send(['c=']);
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('parameterScale') <> nil) then (ProtoInstance153.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('parameterName') <> nil) then (ProtoInstance153.Field('parameterName') as TSFString).Value := 'c';
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('petNames') <> nil) then (ProtoInstance153.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if (ProtoInstance153 <> nil) and (ProtoInstance153.Field('shaderNode') <> nil) then (ProtoInstance153.Field('shaderNode') as TSFNode).Value := ComposedShader62;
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
end;

procedure InitbumpyreducedurlPart10;
begin
if ProtoInstance153Inst <> nil then LayoutLayer86.FdChildren.Add(ProtoInstance153Inst);
ProtoInstance163 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare101);
ProtoInstance163.X3DName := 'dPI';
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('sliderTranslation') <> nil) then (ProtoInstance163.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('transformTranslation') <> nil) then (ProtoInstance163.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('sensorTranslation') <> nil) then (ProtoInstance163.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('textString') <> nil) then (ProtoInstance163.Field('textString') as TMFString).Send(['d=']);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('parameterScale') <> nil) then (ProtoInstance163.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('parameterName') <> nil) then (ProtoInstance163.Field('parameterName') as TSFString).Value := 'd';
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('petNames') <> nil) then (ProtoInstance163.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('shaderNode') <> nil) then (ProtoInstance163.Field('shaderNode') as TSFNode).Value := ComposedShader62;
ProtoInstance163Inst := nil;
if ProtoInstance163 <> nil then
  try
    ProtoInstance163Inst := ProtoInstance163.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance163);
      ProtoInstance163Inst := nil;
    end;
  end;
if ProtoInstance163Inst <> nil then LayoutLayer86.FdChildren.Add(ProtoInstance163Inst);
ProtoInstance173 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare101);
ProtoInstance173.X3DName := 'tdeltaPI';
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('sliderTranslation') <> nil) then (ProtoInstance173.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('transformTranslation') <> nil) then (ProtoInstance173.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('sensorTranslation') <> nil) then (ProtoInstance173.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('textString') <> nil) then (ProtoInstance173.Field('textString') as TMFString).Send(['tdelta=']);
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('parameterScale') <> nil) then (ProtoInstance173.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('parameterName') <> nil) then (ProtoInstance173.Field('parameterName') as TSFString).Value := 'tdelta';
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('petNames') <> nil) then (ProtoInstance173.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if (ProtoInstance173 <> nil) and (ProtoInstance173.Field('shaderNode') <> nil) then (ProtoInstance173.Field('shaderNode') as TSFNode).Value := ComposedShader62;
ProtoInstance173Inst := nil;
if ProtoInstance173 <> nil then
  try
    ProtoInstance173Inst := ProtoInstance173.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance173);
      ProtoInstance173Inst := nil;
    end;
  end;
if ProtoInstance173Inst <> nil then LayoutLayer86.FdChildren.Add(ProtoInstance173Inst);
ProtoInstance183 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare101);
ProtoInstance183.X3DName := 'pdeltaPI';
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('sliderTranslation') <> nil) then (ProtoInstance183.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('transformTranslation') <> nil) then (ProtoInstance183.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('sensorTranslation') <> nil) then (ProtoInstance183.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('textString') <> nil) then (ProtoInstance183.Field('textString') as TMFString).Send(['pdelta=']);
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('parameterScale') <> nil) then (ProtoInstance183.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('parameterName') <> nil) then (ProtoInstance183.Field('parameterName') as TSFString).Value := 'pdelta';
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('petNames') <> nil) then (ProtoInstance183.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if (ProtoInstance183 <> nil) and (ProtoInstance183.Field('shaderNode') <> nil) then (ProtoInstance183.Field('shaderNode') as TSFNode).Value := ComposedShader62;
ProtoInstance183Inst := nil;
if ProtoInstance183 <> nil then
  try
    ProtoInstance183Inst := ProtoInstance183.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance183);
      ProtoInstance183Inst := nil;
    end;
  end;
if ProtoInstance183Inst <> nil then LayoutLayer86.FdChildren.Add(ProtoInstance183Inst);
LayerSet17.FdLayers.Add(LayoutLayer86);
Layer193 := TLayerNode.Create;
Layer193.Pickable := True;
end;

procedure InitbumpyreducedurlPart11;
begin
Layer193.SetObjectType(['ALL']);
Viewpoint194 := TViewpointNode.Create;
Viewpoint194.Description := 'My Humanoids';
Viewpoint194.FieldOfView := 1.570796;
Viewpoint194.Position := Vector3(0, 1.75, 80);
Layer193.FdChildren.Add(Viewpoint194);
Script195 := TScriptNode.Create;
Script195.X3DName := 'HumanoidScript';
Script195.DirectOutput := True;
Script195.MustEvaluate := True;
FieldVal196 := TMFString.CreateEvent(Script195, 'avatarData', True);
Script195.AddCustomFieldOrEvent(FieldVal196);
Script195.SetUrl(['compiled:' + LineEnding +
  'avatarData=Script195_avatarData']);
Layer193.FdChildren.Add(Script195);
Group197 := TGroupNode.Create;
Group197.X3DName := 'humanoidGroup';
Layer193.FdChildren.Add(Group197);
LayerSet17.FdLayers.Add(Layer193);
Layer18.FdChildren.Add(Background55);
X3D0.FdChildren.Add(LayerSet17);
end;

function Createbumpyreducedurl: TX3DRootNode;
var
  Binder: TbumpyreducedurlScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript75List) do
    FreeAndNil(CompiledScript75List[_i]);
  SetLength(CompiledScript75List, 0);
  for _i := 0 to High(CompiledScript122List) do
    FreeAndNil(CompiledScript122List[_i]);
  SetLength(CompiledScript122List, 0);
  for _i := 0 to High(CompiledScript195List) do
    FreeAndNil(CompiledScript195List[_i]);
  SetLength(CompiledScript195List, 0);
  InitbumpyreducedurlPart0;
  InitbumpyreducedurlPart1;
  InitbumpyreducedurlPart2;
  InitbumpyreducedurlPart3;
  InitbumpyreducedurlPart4;
  InitbumpyreducedurlPart5;
  InitbumpyreducedurlPart6;
  InitbumpyreducedurlPart7;
  InitbumpyreducedurlPart8;
  InitbumpyreducedurlPart9;
  InitbumpyreducedurlPart10;
  InitbumpyreducedurlPart11;
  Binder := TbumpyreducedurlScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbumpyreducedurlScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript75List) do
  begin
    CompiledScript75List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript75List[_i].Initialized) then
      CompiledScript75List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript122List) do
  begin
    CompiledScript122List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript195List) do
  begin
    CompiledScript195List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachbumpyreducedurlScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript75List) do
  begin
    CompiledScript75List[_i].Detach;
    FreeAndNil(CompiledScript75List[_i]);
  end;
  SetLength(CompiledScript75List, 0);
  for _i := 0 to High(CompiledScript122List) do
  begin
    CompiledScript122List[_i].Detach;
    FreeAndNil(CompiledScript122List[_i]);
  end;
  SetLength(CompiledScript122List, 0);
  for _i := 0 to High(CompiledScript195List) do
  begin
    CompiledScript195List[_i].Detach;
    FreeAndNil(CompiledScript195List[_i]);
  end;
  SetLength(CompiledScript195List, 0);
end;

procedure UpdatebumpyreducedurlScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript75List) do
    CompiledScript75List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript122List) do
    CompiledScript122List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript195List) do
    CompiledScript195List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyreducedurlScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript75List) > 0 do
  begin
    FreeAndNil(CompiledScript75List[High(CompiledScript75List)]);
    SetLength(CompiledScript75List, Length(CompiledScript75List) - 1);
  end;
  while Length(CompiledScript122List) > 0 do
  begin
    FreeAndNil(CompiledScript122List[High(CompiledScript122List)]);
    SetLength(CompiledScript122List, Length(CompiledScript122List) - 1);
  end;
  while Length(CompiledScript195List) > 0 do
  begin
    FreeAndNil(CompiledScript195List[High(CompiledScript195List)]);
    SetLength(CompiledScript195List, Length(CompiledScript195List) - 1);
  end;
end.
