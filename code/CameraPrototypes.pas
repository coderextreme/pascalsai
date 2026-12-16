unit CameraPrototypes;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateCameraPrototypes: TX3DRootNode;
procedure RegisterCameraPrototypesScripts(const Scene: TCastleSceneCore);
procedure DetachCameraPrototypesScripts;
procedure UpdateCameraPrototypesScripts(const SecondsPassed: Single);
function HandleKeyCameraPrototypesScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript46Script_JsTimerKind = (TScript46Script_tkSayLater, TScript46Script_tkDelayedBeep, TScript46Script_tkGeneric);
  TScript46Script_JsTimer = record
    Id: Integer;
    Kind: TScript46Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript46Script_JsTimerArray = array of TScript46Script_JsTimer;
  TScript46Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript46Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript46Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript46Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript46Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript46Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript46Script_MFNodeArray = array of TX3DNode;
  TScript46Script_MFFloatArray = array of Single;
  TScript46Script_MFVec3Array = array of TVector3;
  TScript46Script_MFVec4Array = array of TVector4;
  TScript46Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fdescription: String;
    FField_description: TSFString;
    FBack_description: TSFString;
    FDirty_description: Boolean;
    Fposition: TVector3;
    FField_position: TSFVec3f;
    FBack_position: TSFVec3f;
    FDirty_position: Boolean;
    Forientation: TVector4;
    FField_orientation: TSFRotation;
    FBack_orientation: TSFRotation;
    FDirty_orientation: Boolean;
    FfieldOfView: Single;
    FField_fieldOfView: TSFFloat;
    FBack_fieldOfView: TSFFloat;
    FDirty_fieldOfView: Boolean;
    FnearClipPlane: Single;
    FField_nearClipPlane: TSFFloat;
    FBack_nearClipPlane: TSFFloat;
    FDirty_nearClipPlane: Boolean;
    FfarClipPlane: Single;
    FField_farClipPlane: TSFFloat;
    FBack_farClipPlane: TSFFloat;
    FDirty_farClipPlane: Boolean;
    Fshots: TScript46Script_MFNodeArray;
    FField_shots: TMFNode;
    FBack_shots: TMFNode;
    FDirty_shots: Boolean;
    FfilterColor: TVector3;
    FField_filterColor: TSFColor;
    FBack_filterColor: TSFColor;
    FDirty_filterColor: Boolean;
    FfilterTransparency: Single;
    FField_filterTransparency: TSFFloat;
    FBack_filterTransparency: TSFFloat;
    FDirty_filterTransparency: Boolean;
    FupVector: TVector3;
    FField_upVector: TSFVec3f;
    FBack_upVector: TSFVec3f;
    FDirty_upVector: Boolean;
    FfStop: Single;
    FField_fStop: TSFFloat;
    FBack_fStop: TSFFloat;
    FDirty_fStop: Boolean;
    FfocusDistance: Single;
    FField_focusDistance: TSFFloat;
    FBack_focusDistance: TSFFloat;
    FDirty_focusDistance: Boolean;
    FisActive: Boolean;
    FEvent_isActive: TX3DEvent;
    FBack_isActive: TSFBool;
    FDirty_isActive: Boolean;
    FtotalDuration: Double;
    FEvent_totalDuration: TX3DEvent;
    FBack_totalDuration: TSFTime;
    FDirty_totalDuration: Boolean;
    FofflineRender: TX3DNode;
    FField_offlineRender: TSFNode;
    FBack_offlineRender: TSFNode;
    FDirty_offlineRender: Boolean;
    FViewpointNode: TX3DNode;
    FNavInfoNode: TX3DNode;
    FCameraPI: TX3DNode;
    FCameraOI: TX3DNode;
    Fkey: TScript46Script_MFFloatArray;
    FField_key: TMFFloat;
    FBack_key: TMFFloat;
    FDirty_key: Boolean;
    FkeyValuePosition: TScript46Script_MFVec3Array;
    FField_keyValuePosition: TMFVec3f;
    FBack_keyValuePosition: TMFVec3f;
    FDirty_keyValuePosition: Boolean;
    FkeyValueOrientation: TScript46Script_MFVec4Array;
    FField_keyValueOrientation: TMFRotation;
    FBack_keyValueOrientation: TMFRotation;
    FDirty_keyValueOrientation: Boolean;
    Fanimated: Boolean;
    FField_animated: TSFBool;
    FBack_animated: TSFBool;
    FDirty_animated: Boolean;
    Finitialized: Boolean;
    FshotCount: Int32;
    FmovesCount: Int32;
    FframeCount: Single;
    FstartTime: Double;
    FpriorTraceTime: Double;
    FtraceEnabled: Boolean;
    FLastTime_set_description: TX3DTime;
    FLastTime_set_position: TX3DTime;
    FLastTime_set_orientation: TX3DTime;
    FLastTime_set_fieldOfView: TX3DTime;
    FLastTime_set_nearClipPlane: TX3DTime;
    FLastTime_set_farClipPlane: TX3DTime;
    FLastTime_set_shots: TX3DTime;
    FLastTime_set_filterColor: TX3DTime;
    FLastTime_set_filterTransparency: TX3DTime;
    FLastTime_set_upVector: TX3DTime;
    FLastTime_set_fStop: TX3DTime;
    FLastTime_set_focusDistance: TX3DTime;
    FLastTime_set_offlineRender: TX3DTime;
    FLastTime_set_key: TX3DTime;
    FLastTime_set_keyValuePosition: TX3DTime;
    FLastTime_set_keyValueOrientation: TX3DTime;
    FLastTime_set_animated: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript46Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript46Script_JsBeepEvent;
    FOnSpeak: TScript46Script_JsSpeechEvent;
    FOnStopSpeech: TScript46Script_JsStopSpeechEvent;
    FOnSaveText: TScript46Script_JsSaveTextEvent;
    FOnApplyImport: TScript46Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript46Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: Single; const Time: TX3DTime);
    function GetNodeFieldCount(const Node: TX3DNode; const FieldName: String): Integer;
    function GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
    function GetNodeString(const Node: TX3DNode; const FieldName: String): String;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function GetNodeVec4(const Node: TX3DNode; const FieldName: String): TVector4;
    function GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeBool(const Node: TX3DNode; const FieldName: String): Boolean;
    procedure SendNodeMFFloat(const Node: TX3DNode; const EventName: String; const Val: array of Single; const Time: TX3DTime);
    procedure SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
    procedure SendNodeMFVec4(const Node: TX3DNode; const EventName: String; const Val: array of TVector4; const Time: TX3DTime);
    function GetNodeMFFloat(const Node: TX3DNode; const FieldName: String): TScript46Script_MFFloatArray;
    function GetNodeMFVec3(const Node: TX3DNode; const FieldName: String): TScript46Script_MFVec3Array;
    function GetNodeMFVec4(const Node: TX3DNode; const FieldName: String): TScript46Script_MFVec4Array;
    function FieldToMFNode(const Field: TX3DField): TScript46Script_MFNodeArray;
    function FieldToMFFloat(const Field: TX3DField): TScript46Script_MFFloatArray;
    function FieldToMFVec3(const Field: TX3DField): TScript46Script_MFVec3Array;
    function FieldToMFVec4(const Field: TX3DField): TScript46Script_MFVec4Array;
  public
    constructor Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_position: TSFVec3f = nil; const AField_orientation: TSFRotation = nil; const AField_fieldOfView: TSFFloat = nil; const AField_nearClipPlane: TSFFloat = nil; const AField_farClipPlane: TSFFloat = nil; const AField_shots: TMFNode = nil; const AField_filterColor: TSFColor = nil; const AField_filterTransparency: TSFFloat = nil; const AField_upVector: TSFVec3f = nil; const AField_fStop: TSFFloat = nil; const AField_focusDistance: TSFFloat = nil; const AEvent_isActive: TX3DEvent = nil; const AEvent_totalDuration: TX3DEvent = nil; const AField_offlineRender: TSFNode = nil; const AField_ViewpointNode: TSFNode = nil; const AField_NavInfoNode: TSFNode = nil; const AField_CameraPI: TSFNode = nil; const AField_CameraOI: TSFNode = nil; const AField_key: TMFFloat = nil; const AField_keyValuePosition: TMFVec3f = nil; const AField_keyValueOrientation: TMFRotation = nil; const AField_animated: TSFBool = nil; const AField_initialized: TSFBool = nil; const AField_shotCount: TSFInt32 = nil; const AField_movesCount: TSFInt32 = nil; const AField_frameCount: TSFFloat = nil; const AField_startTime: TSFTime = nil; const AField_priorTraceTime: TSFTime = nil; const AField_traceEnabled: TSFBool = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript46Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript46Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript46Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript46Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript46Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript46Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure CheckShots(const eventValue: Boolean; const Time: TX3DTime);
    function StripBrackets(const fieldArray: TScript46Script_MFFloatArray; const Time: TX3DTime): String;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
    procedure Set_bind(Value: TX3DField; const Time: TX3DTime);
    procedure Set_description(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_position(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_position(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_orientation(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_orientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_fieldOfView(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_fieldOfView(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_nearClipPlane(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_nearClipPlane(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_farClipPlane(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_farClipPlane(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_shots(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_shots(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_filterColor(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_filterColor(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_filterTransparency(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_filterTransparency(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_upVector(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_upVector(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_fStop(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_fStop(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_focusDistance(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_focusDistance(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_offlineRender(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_offlineRender(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_key(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_key(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_keyValuePosition(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_keyValuePosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_keyValueOrientation(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_keyValueOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_animated(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_animated(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure TracePrint(const outputValue: String; const Time: TX3DTime);
    procedure AlwaysPrint(const outputValue: String; const Time: TX3DTime);
  end;

  TScript105Script_JsTimerKind = (TScript105Script_tkSayLater, TScript105Script_tkDelayedBeep, TScript105Script_tkGeneric);
  TScript105Script_JsTimer = record
    Id: Integer;
    Kind: TScript105Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript105Script_JsTimerArray = array of TScript105Script_JsTimer;
  TScript105Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript105Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript105Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript105Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript105Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript105Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript105Script_MFNodeArray = array of TX3DNode;
  TScript105Script_MFFloatArray = array of Single;
  TScript105Script_MFVec3Array = array of TVector3;
  TScript105Script_MFVec4Array = array of TVector4;
  TScript105Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fdescription: String;
    FField_description: TSFString;
    FBack_description: TSFString;
    FDirty_description: Boolean;
    Fenabled: Boolean;
    FField_enabled: TSFBool;
    FBack_enabled: TSFBool;
    FDirty_enabled: Boolean;
    Fmoves: TScript105Script_MFNodeArray;
    FField_moves: TMFNode;
    FBack_moves: TMFNode;
    FDirty_moves: Boolean;
    FinitialPosition: TVector3;
    FField_initialPosition: TSFVec3f;
    FBack_initialPosition: TSFVec3f;
    FDirty_initialPosition: Boolean;
    FinitialOrientation: TVector4;
    FField_initialOrientation: TSFRotation;
    FBack_initialOrientation: TSFRotation;
    FDirty_initialOrientation: Boolean;
    FinitialAimPoint: TVector3;
    FField_initialAimPoint: TSFVec3f;
    FBack_initialAimPoint: TSFVec3f;
    FDirty_initialAimPoint: Boolean;
    FinitialFieldOfView: Single;
    FField_initialFieldOfView: TSFFloat;
    FBack_initialFieldOfView: TSFFloat;
    FDirty_initialFieldOfView: Boolean;
    FinitialFStop: Single;
    FField_initialFStop: TSFFloat;
    FBack_initialFStop: TSFFloat;
    FDirty_initialFStop: Boolean;
    FinitialFocusDistance: Single;
    FField_initialFocusDistance: TSFFloat;
    FBack_initialFocusDistance: TSFFloat;
    FDirty_initialFocusDistance: Boolean;
    FshotDuration: Double;
    FEvent_shotDuration: TX3DEvent;
    FBack_shotDuration: TSFTime;
    FDirty_shotDuration: Boolean;
    FisActive: Boolean;
    FEvent_isActive: TX3DEvent;
    FBack_isActive: TSFBool;
    FDirty_isActive: Boolean;
    FtraceEnabled: Boolean;
    Fkey: TScript105Script_MFFloatArray;
    FField_key: TMFFloat;
    FBack_key: TMFFloat;
    FDirty_key: Boolean;
    FkeyValuePosition: TScript105Script_MFVec3Array;
    FField_keyValuePosition: TMFVec3f;
    FBack_keyValuePosition: TMFVec3f;
    FDirty_keyValuePosition: Boolean;
    FkeyValueOrientation: TScript105Script_MFVec4Array;
    FField_keyValueOrientation: TMFRotation;
    FBack_keyValueOrientation: TMFRotation;
    FDirty_keyValueOrientation: Boolean;
    FLastTime_set_description: TX3DTime;
    FLastTime_set_enabled: TX3DTime;
    FLastTime_set_moves: TX3DTime;
    FLastTime_set_initialPosition: TX3DTime;
    FLastTime_set_initialOrientation: TX3DTime;
    FLastTime_set_initialAimPoint: TX3DTime;
    FLastTime_set_initialFieldOfView: TX3DTime;
    FLastTime_set_initialFStop: TX3DTime;
    FLastTime_set_initialFocusDistance: TX3DTime;
    FLastTime_set_key: TX3DTime;
    FLastTime_set_keyValuePosition: TX3DTime;
    FLastTime_set_keyValueOrientation: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript105Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript105Script_JsBeepEvent;
    FOnSpeak: TScript105Script_JsSpeechEvent;
    FOnStopSpeech: TScript105Script_JsStopSpeechEvent;
    FOnSaveText: TScript105Script_JsSaveTextEvent;
    FOnApplyImport: TScript105Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript105Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    function FieldToMFNode(const Field: TX3DField): TScript105Script_MFNodeArray;
    function FieldToMFFloat(const Field: TX3DField): TScript105Script_MFFloatArray;
    function FieldToMFVec3(const Field: TX3DField): TScript105Script_MFVec3Array;
    function FieldToMFVec4(const Field: TX3DField): TScript105Script_MFVec4Array;
  public
    constructor Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_enabled: TSFBool = nil; const AField_moves: TMFNode = nil; const AField_initialPosition: TSFVec3f = nil; const AField_initialOrientation: TSFRotation = nil; const AField_initialAimPoint: TSFVec3f = nil; const AField_initialFieldOfView: TSFFloat = nil; const AField_initialFStop: TSFFloat = nil; const AField_initialFocusDistance: TSFFloat = nil; const AEvent_shotDuration: TX3DEvent = nil; const AEvent_isActive: TX3DEvent = nil; const AField_traceEnabled: TSFBool = nil; const AField_key: TMFFloat = nil; const AField_keyValuePosition: TMFVec3f = nil; const AField_keyValueOrientation: TMFRotation = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript105Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript105Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript105Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript105Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript105Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript105Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_description(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_moves(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_moves(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_initialPosition(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_initialPosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_initialOrientation(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_initialOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_initialAimPoint(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_initialAimPoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_initialFieldOfView(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_initialFieldOfView(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_initialFStop(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_initialFStop(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_initialFocusDistance(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_initialFocusDistance(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_key(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_key(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_keyValuePosition(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_keyValuePosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_keyValueOrientation(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_keyValueOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure TracePrint(const outputValue: Single; const Time: TX3DTime);
    procedure AlwaysPrint(const outputValue: String; const Time: TX3DTime);
  end;

  TScript136Script_JsTimerKind = (TScript136Script_tkSayLater, TScript136Script_tkDelayedBeep, TScript136Script_tkGeneric);
  TScript136Script_JsTimer = record
    Id: Integer;
    Kind: TScript136Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript136Script_JsTimerArray = array of TScript136Script_JsTimer;
  TScript136Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript136Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript136Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript136Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript136Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript136Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript136Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fdescription: String;
    FField_description: TSFString;
    FBack_description: TSFString;
    FDirty_description: Boolean;
    Fenabled: Boolean;
    FField_enabled: TSFBool;
    FBack_enabled: TSFBool;
    FDirty_enabled: Boolean;
    Fduration: Single;
    FField_duration: TSFFloat;
    FBack_duration: TSFFloat;
    FDirty_duration: Boolean;
    FgoalPosition: TVector3;
    FField_goalPosition: TSFVec3f;
    FBack_goalPosition: TSFVec3f;
    FDirty_goalPosition: Boolean;
    FgoalOrientation: TVector4;
    FField_goalOrientation: TSFRotation;
    FBack_goalOrientation: TSFRotation;
    FDirty_goalOrientation: Boolean;
    Ftracking: Boolean;
    FField_tracking: TSFBool;
    FBack_tracking: TSFBool;
    FDirty_tracking: Boolean;
    FgoalAimPoint: TVector3;
    FField_goalAimPoint: TSFVec3f;
    FBack_goalAimPoint: TSFVec3f;
    FDirty_goalAimPoint: Boolean;
    FgoalFieldOfView: Single;
    FField_goalFieldOfView: TSFFloat;
    FBack_goalFieldOfView: TSFFloat;
    FDirty_goalFieldOfView: Boolean;
    FgoalFStop: Single;
    FField_goalFStop: TSFFloat;
    FBack_goalFStop: TSFFloat;
    FDirty_goalFStop: Boolean;
    FgoalFocusDistance: Single;
    FField_goalFocusDistance: TSFFloat;
    FBack_goalFocusDistance: TSFFloat;
    FDirty_goalFocusDistance: Boolean;
    FisActive: Boolean;
    FEvent_isActive: TX3DEvent;
    FBack_isActive: TSFBool;
    FDirty_isActive: Boolean;
    FtraceEnabled: Boolean;
    FLastTime_set_goalAimPoint: TX3DTime;
    FLastTime_set_description: TX3DTime;
    FLastTime_set_enabled: TX3DTime;
    FLastTime_set_duration: TX3DTime;
    FLastTime_set_goalPosition: TX3DTime;
    FLastTime_set_goalOrientation: TX3DTime;
    FLastTime_set_tracking: TX3DTime;
    FLastTime_set_goalFieldOfView: TX3DTime;
    FLastTime_set_goalFStop: TX3DTime;
    FLastTime_set_goalFocusDistance: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript136Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript136Script_JsBeepEvent;
    FOnSpeak: TScript136Script_JsSpeechEvent;
    FOnStopSpeech: TScript136Script_JsStopSpeechEvent;
    FOnSaveText: TScript136Script_JsSaveTextEvent;
    FOnApplyImport: TScript136Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript136Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_enabled: TSFBool = nil; const AField_duration: TSFFloat = nil; const AField_goalPosition: TSFVec3f = nil; const AField_goalOrientation: TSFRotation = nil; const AField_tracking: TSFBool = nil; const AField_goalAimPoint: TSFVec3f = nil; const AField_goalFieldOfView: TSFFloat = nil; const AField_goalFStop: TSFFloat = nil; const AField_goalFocusDistance: TSFFloat = nil; const AEvent_isActive: TX3DEvent = nil; const AField_traceEnabled: TSFBool = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript136Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript136Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript136Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript136Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript136Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript136Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_goalAimPoint(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_goalAimPoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_description(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_duration(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_duration(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_goalPosition(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_goalPosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_goalOrientation(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_goalOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_tracking(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_tracking(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_goalFieldOfView(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_goalFieldOfView(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_goalFStop(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_goalFStop(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_goalFocusDistance(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_goalFocusDistance(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure TracePrint(const outputValue: String; const Time: TX3DTime);
    procedure AlwaysPrint(const outputValue: String; const Time: TX3DTime);
  end;

  TScript163Script_JsTimerKind = (TScript163Script_tkSayLater, TScript163Script_tkDelayedBeep, TScript163Script_tkGeneric);
  TScript163Script_JsTimer = record
    Id: Integer;
    Kind: TScript163Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript163Script_JsTimerArray = array of TScript163Script_JsTimer;
  TScript163Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript163Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript163Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript163Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript163Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript163Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript163Script_MFStringArray = array of String;
  TScript163Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fdescription: String;
    FField_description: TSFString;
    FBack_description: TSFString;
    FDirty_description: Boolean;
    Fenabled: Boolean;
    FField_enabled: TSFBool;
    FBack_enabled: TSFBool;
    FDirty_enabled: Boolean;
    FframeRate: Single;
    FField_frameRate: TSFFloat;
    FBack_frameRate: TSFFloat;
    FDirty_frameRate: Boolean;
    FframeSize: TVector2;
    FField_frameSize: TSFVec2f;
    FBack_frameSize: TSFVec2f;
    FDirty_frameSize: Boolean;
    FpixelAspectRatio: Single;
    FField_pixelAspectRatio: TSFFloat;
    FBack_pixelAspectRatio: TSFFloat;
    FDirty_pixelAspectRatio: Boolean;
    Fprogress: Single;
    FEvent_progress: TX3DEvent;
    FBack_progress: TSFFloat;
    FDirty_progress: Boolean;
    FrenderCompleteTime: Double;
    FEvent_renderCompleteTime: TX3DEvent;
    FBack_renderCompleteTime: TSFTime;
    FDirty_renderCompleteTime: Boolean;
    FmovieFormat: TScript163Script_MFStringArray;
    FimageFormat: TScript163Script_MFStringArray;
    FtraceEnabled: Boolean;
    FLastTime_set_description: TX3DTime;
    FLastTime_set_enabled: TX3DTime;
    FLastTime_set_frameRate: TX3DTime;
    FLastTime_set_frameSize: TX3DTime;
    FLastTime_set_pixelAspectRatio: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript163Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript163Script_JsBeepEvent;
    FOnSpeak: TScript163Script_JsSpeechEvent;
    FOnStopSpeech: TScript163Script_JsStopSpeechEvent;
    FOnSaveText: TScript163Script_JsSaveTextEvent;
    FOnApplyImport: TScript163Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript163Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_enabled: TSFBool = nil; const AField_frameRate: TSFFloat = nil; const AField_frameSize: TSFVec2f = nil; const AField_pixelAspectRatio: TSFFloat = nil; const AEvent_progress: TX3DEvent = nil; const AEvent_renderCompleteTime: TX3DEvent = nil; const AField_movieFormat: TMFString = nil; const AField_imageFormat: TMFString = nil; const AField_traceEnabled: TSFBool = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript163Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript163Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript163Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript163Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript163Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript163Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_description(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_frameRate(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_frameRate(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_frameSize(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_frameSize(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_pixelAspectRatio(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_pixelAspectRatio(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_startTime(Value: TX3DField; const Time: TX3DTime);
    procedure TracePrint(const outputValue: String; const Time: TX3DTime);
    procedure AlwaysPrint(const outputValue: String; const Time: TX3DTime);
  end;

  TCameraPrototypesScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  ProtoDeclare15: TX3DPrototype;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TSFString;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFVec3f;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFRotation;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFFloat;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TX3DEvent;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TX3DEvent;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TX3DEvent;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TX3DEvent;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFFloat;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFFloat;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TMFNode;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TSFBool;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TSFColor;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFFloat;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TSFColor;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFFloat;
  FieldDecl33: TX3DInterfaceDeclaration;
  FieldVal33: TSFVec3f;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TSFFloat;
  FieldDecl35: TX3DInterfaceDeclaration;
  FieldVal35: TSFFloat;
  FieldDecl36: TX3DInterfaceDeclaration;
  FieldVal36: TX3DEvent;
  FieldDecl37: TX3DInterfaceDeclaration;
  FieldVal37: TX3DEvent;
  FieldDecl38: TX3DInterfaceDeclaration;
  FieldVal38: TSFNode;
  FieldDecl39: TX3DInterfaceDeclaration;
  FieldVal39: TSFBool;
  Viewpoint41: TViewpointNode;
  NavigationInfo42: TNavigationInfoNode;
  DirectionalLight43: TDirectionalLightNode;
  PositionInterpolator44: TPositionInterpolatorNode;
  OrientationInterpolator45: TOrientationInterpolatorNode;
  Script46: TScriptNode;
  FieldVal47: TSFString;
  FieldVal48: TSFVec3f;
  FieldVal49: TSFRotation;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TSFFloat;
  FieldVal53: TSFFloat;
  FieldVal54: TSFFloat;
  FieldVal55: TMFNode;
  FieldVal56: TSFColor;
  FieldVal57: TSFFloat;
  FieldVal58: TSFVec3f;
  FieldVal59: TSFFloat;
  FieldVal60: TSFFloat;
  FieldVal61: TX3DEvent;
  FieldVal62: TX3DEvent;
  FieldVal63: TSFNode;
  FieldVal64: TSFNode;
  FieldVal66: TSFNode;
  FieldVal68: TSFNode;
  FieldVal70: TSFNode;
  FieldVal72: TMFFloat;
  FieldVal73: TMFVec3f;
  FieldVal74: TMFRotation;
  FieldVal75: TSFBool;
  FieldVal76: TSFBool;
  FieldVal77: TSFInt32;
  FieldVal78: TSFInt32;
  FieldVal79: TSFFloat;
  FieldVal80: TSFTime;
  FieldVal81: TSFTime;
  FieldVal82: TSFBool;
  CompiledScript46List: array of TScript46Script;
  ProtoDeclare90: TX3DPrototype;
  FieldDecl92: TX3DInterfaceDeclaration;
  FieldVal92: TSFString;
  FieldDecl93: TX3DInterfaceDeclaration;
  FieldVal93: TSFBool;
  FieldDecl94: TX3DInterfaceDeclaration;
  FieldVal94: TMFNode;
  FieldDecl95: TX3DInterfaceDeclaration;
  FieldVal95: TSFVec3f;
  FieldDecl96: TX3DInterfaceDeclaration;
  FieldVal96: TSFRotation;
  FieldDecl97: TX3DInterfaceDeclaration;
  FieldVal97: TSFVec3f;
  FieldDecl98: TX3DInterfaceDeclaration;
  FieldVal98: TSFFloat;
  FieldDecl99: TX3DInterfaceDeclaration;
  FieldVal99: TSFFloat;
  FieldDecl100: TX3DInterfaceDeclaration;
  FieldVal100: TSFFloat;
  FieldDecl101: TX3DInterfaceDeclaration;
  FieldVal101: TX3DEvent;
  FieldDecl102: TX3DInterfaceDeclaration;
  FieldVal102: TX3DEvent;
  FieldDecl103: TX3DInterfaceDeclaration;
  FieldVal103: TSFBool;
  Script105: TScriptNode;
  FieldVal106: TSFString;
  FieldVal107: TSFBool;
  FieldVal108: TMFNode;
  FieldVal109: TSFVec3f;
  FieldVal110: TSFRotation;
  FieldVal111: TSFVec3f;
  FieldVal112: TSFFloat;
  FieldVal113: TSFFloat;
  FieldVal114: TSFFloat;
  FieldVal115: TX3DEvent;
  FieldVal116: TX3DEvent;
  FieldVal117: TSFBool;
  FieldVal118: TMFFloat;
  FieldVal119: TMFVec3f;
  FieldVal120: TMFRotation;
  CompiledScript105List: array of TScript105Script;
  ProtoDeclare121: TX3DPrototype;
  FieldDecl123: TX3DInterfaceDeclaration;
  FieldVal123: TSFString;
  FieldDecl124: TX3DInterfaceDeclaration;
  FieldVal124: TSFBool;
  FieldDecl125: TX3DInterfaceDeclaration;
  FieldVal125: TSFFloat;
  FieldDecl126: TX3DInterfaceDeclaration;
  FieldVal126: TSFVec3f;
  FieldDecl127: TX3DInterfaceDeclaration;
  FieldVal127: TSFRotation;
  FieldDecl128: TX3DInterfaceDeclaration;
  FieldVal128: TSFBool;
  FieldDecl129: TX3DInterfaceDeclaration;
  FieldVal129: TSFVec3f;
  FieldDecl130: TX3DInterfaceDeclaration;
  FieldVal130: TSFFloat;
  FieldDecl131: TX3DInterfaceDeclaration;
  FieldVal131: TSFFloat;
  FieldDecl132: TX3DInterfaceDeclaration;
  FieldVal132: TSFFloat;
  FieldDecl133: TX3DInterfaceDeclaration;
  FieldVal133: TX3DEvent;
  FieldDecl134: TX3DInterfaceDeclaration;
  FieldVal134: TSFBool;
  Script136: TScriptNode;
  FieldVal137: TSFString;
  FieldVal138: TSFBool;
  FieldVal139: TSFFloat;
  FieldVal140: TSFVec3f;
  FieldVal141: TSFRotation;
  FieldVal142: TSFBool;
  FieldVal143: TSFVec3f;
  FieldVal144: TSFFloat;
  FieldVal145: TSFFloat;
  FieldVal146: TSFFloat;
  FieldVal147: TX3DEvent;
  FieldVal148: TSFBool;
  CompiledScript136List: array of TScript136Script;
  ProtoDeclare149: TX3DPrototype;
  FieldDecl151: TX3DInterfaceDeclaration;
  FieldVal151: TSFString;
  FieldDecl152: TX3DInterfaceDeclaration;
  FieldVal152: TSFBool;
  FieldDecl153: TX3DInterfaceDeclaration;
  FieldVal153: TSFFloat;
  FieldDecl154: TX3DInterfaceDeclaration;
  FieldVal154: TSFVec2f;
  FieldDecl155: TX3DInterfaceDeclaration;
  FieldVal155: TSFFloat;
  FieldDecl156: TX3DInterfaceDeclaration;
  FieldVal156: TX3DEvent;
  FieldDecl157: TX3DInterfaceDeclaration;
  FieldVal157: TX3DEvent;
  FieldDecl158: TX3DInterfaceDeclaration;
  FieldVal158: TX3DEvent;
  FieldDecl159: TX3DInterfaceDeclaration;
  FieldVal159: TMFString;
  FieldDecl160: TX3DInterfaceDeclaration;
  FieldVal160: TMFString;
  FieldDecl161: TX3DInterfaceDeclaration;
  FieldVal161: TSFBool;
  Script163: TScriptNode;
  FieldVal164: TSFString;
  FieldVal165: TSFBool;
  FieldVal166: TSFFloat;
  FieldVal167: TSFVec2f;
  FieldVal168: TSFFloat;
  FieldVal169: TX3DEvent;
  FieldVal170: TX3DEvent;
  FieldVal171: TX3DEvent;
  FieldVal172: TMFString;
  FieldVal173: TMFString;
  FieldVal174: TSFBool;
  CompiledScript163List: array of TScript163Script;
  Background175: TBackgroundNode;
  Anchor176: TAnchorNode;
  Transform177: TTransformNode;
  Shape178: TShapeNode;
  Appearance179: TAppearanceNode;
  Material180: TMaterialNode;
  Text181: TTextNode;
  FontStyle182: TFontStyleNode;

constructor TScript46Script.Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_position: TSFVec3f = nil; const AField_orientation: TSFRotation = nil; const AField_fieldOfView: TSFFloat = nil; const AField_nearClipPlane: TSFFloat = nil; const AField_farClipPlane: TSFFloat = nil; const AField_shots: TMFNode = nil; const AField_filterColor: TSFColor = nil; const AField_filterTransparency: TSFFloat = nil; const AField_upVector: TSFVec3f = nil; const AField_fStop: TSFFloat = nil; const AField_focusDistance: TSFFloat = nil; const AEvent_isActive: TX3DEvent = nil; const AEvent_totalDuration: TX3DEvent = nil; const AField_offlineRender: TSFNode = nil; const AField_ViewpointNode: TSFNode = nil; const AField_NavInfoNode: TSFNode = nil; const AField_CameraPI: TSFNode = nil; const AField_CameraOI: TSFNode = nil; const AField_key: TMFFloat = nil; const AField_keyValuePosition: TMFVec3f = nil; const AField_keyValueOrientation: TMFRotation = nil; const AField_animated: TSFBool = nil; const AField_initialized: TSFBool = nil; const AField_shotCount: TSFInt32 = nil; const AField_movesCount: TSFInt32 = nil; const AField_frameCount: TSFFloat = nil; const AField_startTime: TSFTime = nil; const AField_priorTraceTime: TSFTime = nil; const AField_traceEnabled: TSFBool = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fdescription := '';
  FField_description := nil;
  FBack_description := TSFString.Create(nil, False, 'description', '');
  FDirty_description := False;
  Fposition := Vector3(0, 0, 0);
  FField_position := nil;
  FBack_position := TSFVec3f.Create(nil, False, 'position', Vector3(0, 0, 0));
  FDirty_position := False;
  Forientation := Vector4(0, 0, 1, 0);
  FField_orientation := nil;
  FBack_orientation := TSFRotation.Create(nil, False, 'orientation', Vector4(0, 0, 1, 0));
  FDirty_orientation := False;
  FfieldOfView := 0.0;
  FField_fieldOfView := nil;
  FBack_fieldOfView := TSFFloat.Create(nil, False, 'fieldOfView', 0.0);
  FDirty_fieldOfView := False;
  FnearClipPlane := 0.0;
  FField_nearClipPlane := nil;
  FBack_nearClipPlane := TSFFloat.Create(nil, False, 'nearClipPlane', 0.0);
  FDirty_nearClipPlane := False;
  FfarClipPlane := 0.0;
  FField_farClipPlane := nil;
  FBack_farClipPlane := TSFFloat.Create(nil, False, 'farClipPlane', 0.0);
  FDirty_farClipPlane := False;
  Fshots := nil;
  FField_shots := nil;
  FBack_shots := TMFNode.CreateUndefined(nil, False, 'shots');
  FDirty_shots := False;
  FfilterColor := Vector3(0, 0, 0);
  FField_filterColor := nil;
  FBack_filterColor := TSFColor.Create(nil, False, 'filterColor', Vector3(0, 0, 0));
  FDirty_filterColor := False;
  FfilterTransparency := 0.0;
  FField_filterTransparency := nil;
  FBack_filterTransparency := TSFFloat.Create(nil, False, 'filterTransparency', 0.0);
  FDirty_filterTransparency := False;
  FupVector := Vector3(0, 0, 0);
  FField_upVector := nil;
  FBack_upVector := TSFVec3f.Create(nil, False, 'upVector', Vector3(0, 0, 0));
  FDirty_upVector := False;
  FfStop := 0.0;
  FField_fStop := nil;
  FBack_fStop := TSFFloat.Create(nil, False, 'fStop', 0.0);
  FDirty_fStop := False;
  FfocusDistance := 0.0;
  FField_focusDistance := nil;
  FBack_focusDistance := TSFFloat.Create(nil, False, 'focusDistance', 0.0);
  FDirty_focusDistance := False;
  FisActive := False;
  FEvent_isActive := nil;
  FBack_isActive := TSFBool.Create(nil, False, 'isActive', False);
  FDirty_isActive := False;
  FtotalDuration := 0.0;
  FEvent_totalDuration := nil;
  FBack_totalDuration := TSFTime.Create(nil, False, 'totalDuration', 0.0);
  FDirty_totalDuration := False;
  FofflineRender := nil;
  FField_offlineRender := nil;
  FBack_offlineRender := TSFNode.CreateUndefined(nil, False, 'offlineRender');
  FDirty_offlineRender := False;
  FViewpointNode := nil;
  FNavInfoNode := nil;
  FCameraPI := nil;
  FCameraOI := nil;
  Fkey := nil;
  FField_key := nil;
  FBack_key := TMFFloat.CreateUndefined(nil, False, 'key');
  FDirty_key := False;
  FkeyValuePosition := nil;
  FField_keyValuePosition := nil;
  FBack_keyValuePosition := TMFVec3f.CreateUndefined(nil, False, 'keyValuePosition');
  FDirty_keyValuePosition := False;
  FkeyValueOrientation := nil;
  FField_keyValueOrientation := nil;
  FBack_keyValueOrientation := TMFRotation.CreateUndefined(nil, False, 'keyValueOrientation');
  FDirty_keyValueOrientation := False;
  Fanimated := False;
  FField_animated := nil;
  FBack_animated := TSFBool.Create(nil, False, 'animated', False);
  FDirty_animated := False;
  Finitialized := False;
  FshotCount := 0;
  FmovesCount := 0;
  FframeCount := 0.0;
  FstartTime := 0.0;
  FpriorTraceTime := 0.0;
  FtraceEnabled := False;
  FLastTime_set_description := TX3DTime.Oldest;
  FLastTime_set_position := TX3DTime.Oldest;
  FLastTime_set_orientation := TX3DTime.Oldest;
  FLastTime_set_fieldOfView := TX3DTime.Oldest;
  FLastTime_set_nearClipPlane := TX3DTime.Oldest;
  FLastTime_set_farClipPlane := TX3DTime.Oldest;
  FLastTime_set_shots := TX3DTime.Oldest;
  FLastTime_set_filterColor := TX3DTime.Oldest;
  FLastTime_set_filterTransparency := TX3DTime.Oldest;
  FLastTime_set_upVector := TX3DTime.Oldest;
  FLastTime_set_fStop := TX3DTime.Oldest;
  FLastTime_set_focusDistance := TX3DTime.Oldest;
  FLastTime_set_offlineRender := TX3DTime.Oldest;
  FLastTime_set_key := TX3DTime.Oldest;
  FLastTime_set_keyValuePosition := TX3DTime.Oldest;
  FLastTime_set_keyValueOrientation := TX3DTime.Oldest;
  FLastTime_set_animated := TX3DTime.Oldest;
  FField_description := AField_description;
  if AField_description <> nil then Fdescription := AField_description.Value;
  FField_position := AField_position;
  if AField_position <> nil then Fposition := AField_position.Value;
  FField_orientation := AField_orientation;
  if AField_orientation <> nil then Forientation := AField_orientation.Value;
  FField_fieldOfView := AField_fieldOfView;
  if AField_fieldOfView <> nil then FfieldOfView := AField_fieldOfView.Value;
  FField_nearClipPlane := AField_nearClipPlane;
  if AField_nearClipPlane <> nil then FnearClipPlane := AField_nearClipPlane.Value;
  FField_farClipPlane := AField_farClipPlane;
  if AField_farClipPlane <> nil then FfarClipPlane := AField_farClipPlane.Value;
  FField_shots := AField_shots;
  if AField_shots <> nil then
  begin
    SetLength(Fshots, AField_shots.Count);
    for _i := 0 to AField_shots.Count - 1 do
      Fshots[_i] := AField_shots[_i];
  end;
  FField_filterColor := AField_filterColor;
  if AField_filterColor <> nil then FfilterColor := AField_filterColor.Value;
  FField_filterTransparency := AField_filterTransparency;
  if AField_filterTransparency <> nil then FfilterTransparency := AField_filterTransparency.Value;
  FField_upVector := AField_upVector;
  if AField_upVector <> nil then FupVector := AField_upVector.Value;
  FField_fStop := AField_fStop;
  if AField_fStop <> nil then FfStop := AField_fStop.Value;
  FField_focusDistance := AField_focusDistance;
  if AField_focusDistance <> nil then FfocusDistance := AField_focusDistance.Value;
  FEvent_isActive := AEvent_isActive;
  FEvent_totalDuration := AEvent_totalDuration;
  FField_offlineRender := AField_offlineRender;
  if AField_offlineRender <> nil then FofflineRender := AField_offlineRender.Value;
  if AField_ViewpointNode <> nil then FViewpointNode := AField_ViewpointNode.Value;
  if AField_NavInfoNode <> nil then FNavInfoNode := AField_NavInfoNode.Value;
  if AField_CameraPI <> nil then FCameraPI := AField_CameraPI.Value;
  if AField_CameraOI <> nil then FCameraOI := AField_CameraOI.Value;
  FField_key := AField_key;
  if AField_key <> nil then
  begin
    SetLength(Fkey, AField_key.Items.Count);
    for _i := 0 to AField_key.Items.Count - 1 do
      Fkey[_i] := AField_key.Items[_i];
  end;
  FField_keyValuePosition := AField_keyValuePosition;
  if AField_keyValuePosition <> nil then
  begin
    SetLength(FkeyValuePosition, AField_keyValuePosition.Items.Count);
    for _i := 0 to AField_keyValuePosition.Items.Count - 1 do
      FkeyValuePosition[_i] := AField_keyValuePosition.Items[_i];
  end;
  FField_keyValueOrientation := AField_keyValueOrientation;
  if AField_keyValueOrientation <> nil then
  begin
    SetLength(FkeyValueOrientation, AField_keyValueOrientation.Items.Count);
    for _i := 0 to AField_keyValueOrientation.Items.Count - 1 do
      FkeyValueOrientation[_i] := AField_keyValueOrientation.Items[_i];
  end;
  FField_animated := AField_animated;
  if AField_animated <> nil then Fanimated := AField_animated.Value;
  if AField_initialized <> nil then Finitialized := AField_initialized.Value;
  if AField_shotCount <> nil then FshotCount := AField_shotCount.Value;
  if AField_movesCount <> nil then FmovesCount := AField_movesCount.Value;
  if AField_frameCount <> nil then FframeCount := AField_frameCount.Value;
  if AField_startTime <> nil then FstartTime := AField_startTime.Value;
  if AField_priorTraceTime <> nil then FpriorTraceTime := AField_priorTraceTime.Value;
  if AField_traceEnabled <> nil then FtraceEnabled := AField_traceEnabled.Value;
  if FField_description <> nil then
    FField_description.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
  if FField_position <> nil then
    FField_position.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_position);
  if FField_orientation <> nil then
    FField_orientation.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_orientation);
  if FField_fieldOfView <> nil then
    FField_fieldOfView.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_fieldOfView);
  if FField_nearClipPlane <> nil then
    FField_nearClipPlane.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_nearClipPlane);
  if FField_farClipPlane <> nil then
    FField_farClipPlane.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_farClipPlane);
  if FField_shots <> nil then
    FField_shots.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_shots);
  if FField_filterColor <> nil then
    FField_filterColor.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_filterColor);
  if FField_filterTransparency <> nil then
    FField_filterTransparency.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_filterTransparency);
  if FField_upVector <> nil then
    FField_upVector.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_upVector);
  if FField_fStop <> nil then
    FField_fStop.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_fStop);
  if FField_focusDistance <> nil then
    FField_focusDistance.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_focusDistance);
  if FField_offlineRender <> nil then
    FField_offlineRender.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_offlineRender);
  if FField_key <> nil then
    FField_key.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_key);
  if FField_keyValuePosition <> nil then
    FField_keyValuePosition.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValuePosition);
  if FField_keyValueOrientation <> nil then
    FField_keyValueOrientation.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValueOrientation);
  if FField_animated <> nil then
    FField_animated.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_animated);
end;

class function TScript46Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript46Script;
begin
  Result := TScript46Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('description') as TSFString, AScriptNode.FieldOrEvent('position') as TSFVec3f, AScriptNode.FieldOrEvent('orientation') as TSFRotation, AScriptNode.FieldOrEvent('fieldOfView') as TSFFloat, AScriptNode.FieldOrEvent('nearClipPlane') as TSFFloat, AScriptNode.FieldOrEvent('farClipPlane') as TSFFloat, AScriptNode.FieldOrEvent('shots') as TMFNode, AScriptNode.FieldOrEvent('filterColor') as TSFColor, AScriptNode.FieldOrEvent('filterTransparency') as TSFFloat, AScriptNode.FieldOrEvent('upVector') as TSFVec3f, AScriptNode.FieldOrEvent('fStop') as TSFFloat, AScriptNode.FieldOrEvent('focusDistance') as TSFFloat, AScriptNode.AnyEvent('isActive'), AScriptNode.AnyEvent('totalDuration'), AScriptNode.FieldOrEvent('offlineRender') as TSFNode, AScriptNode.FieldOrEvent('ViewpointNode') as TSFNode, AScriptNode.FieldOrEvent('NavInfoNode') as TSFNode, AScriptNode.FieldOrEvent('CameraPI') as TSFNode, AScriptNode.FieldOrEvent('CameraOI') as TSFNode, AScriptNode.FieldOrEvent('key') as TMFFloat, AScriptNode.FieldOrEvent('keyValuePosition') as TMFVec3f, AScriptNode.FieldOrEvent('keyValueOrientation') as TMFRotation, AScriptNode.FieldOrEvent('animated') as TSFBool, AScriptNode.FieldOrEvent('initialized') as TSFBool, AScriptNode.FieldOrEvent('shotCount') as TSFInt32, AScriptNode.FieldOrEvent('movesCount') as TSFInt32, AScriptNode.FieldOrEvent('frameCount') as TSFFloat, AScriptNode.FieldOrEvent('startTime') as TSFTime, AScriptNode.FieldOrEvent('priorTraceTime') as TSFTime, AScriptNode.FieldOrEvent('traceEnabled') as TSFBool);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript46Script.Destroy;
begin
  FreeAndNil(FBack_description);
  FreeAndNil(FBack_position);
  FreeAndNil(FBack_orientation);
  FreeAndNil(FBack_fieldOfView);
  FreeAndNil(FBack_nearClipPlane);
  FreeAndNil(FBack_farClipPlane);
  FreeAndNil(FBack_shots);
  FreeAndNil(FBack_filterColor);
  FreeAndNil(FBack_filterTransparency);
  FreeAndNil(FBack_upVector);
  FreeAndNil(FBack_fStop);
  FreeAndNil(FBack_focusDistance);
  FreeAndNil(FBack_isActive);
  FreeAndNil(FBack_totalDuration);
  FreeAndNil(FBack_offlineRender);
  FreeAndNil(FBack_key);
  FreeAndNil(FBack_keyValuePosition);
  FreeAndNil(FBack_keyValueOrientation);
  FreeAndNil(FBack_animated);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript46Script.Detach;
begin
  FScriptNode := nil;
  if FField_description <> nil then
  begin
    FField_description.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
    FField_description := nil;
  end;
  if FField_position <> nil then
  begin
    FField_position.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_position);
    FField_position := nil;
  end;
  if FField_orientation <> nil then
  begin
    FField_orientation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_orientation);
    FField_orientation := nil;
  end;
  if FField_fieldOfView <> nil then
  begin
    FField_fieldOfView.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_fieldOfView);
    FField_fieldOfView := nil;
  end;
  if FField_nearClipPlane <> nil then
  begin
    FField_nearClipPlane.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_nearClipPlane);
    FField_nearClipPlane := nil;
  end;
  if FField_farClipPlane <> nil then
  begin
    FField_farClipPlane.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_farClipPlane);
    FField_farClipPlane := nil;
  end;
  if FField_shots <> nil then
  begin
    FField_shots.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_shots);
    FField_shots := nil;
  end;
  if FField_filterColor <> nil then
  begin
    FField_filterColor.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_filterColor);
    FField_filterColor := nil;
  end;
  if FField_filterTransparency <> nil then
  begin
    FField_filterTransparency.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_filterTransparency);
    FField_filterTransparency := nil;
  end;
  if FField_upVector <> nil then
  begin
    FField_upVector.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_upVector);
    FField_upVector := nil;
  end;
  if FField_fStop <> nil then
  begin
    FField_fStop.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_fStop);
    FField_fStop := nil;
  end;
  if FField_focusDistance <> nil then
  begin
    FField_focusDistance.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_focusDistance);
    FField_focusDistance := nil;
  end;
  if FField_offlineRender <> nil then
  begin
    FField_offlineRender.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_offlineRender);
    FField_offlineRender := nil;
  end;
  if FField_key <> nil then
  begin
    FField_key.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_key);
    FField_key := nil;
  end;
  if FField_keyValuePosition <> nil then
  begin
    FField_keyValuePosition.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValuePosition);
    FField_keyValuePosition := nil;
  end;
  if FField_keyValueOrientation <> nil then
  begin
    FField_keyValueOrientation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValueOrientation);
    FField_keyValueOrientation := nil;
  end;
  if FField_animated <> nil then
  begin
    FField_animated.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_animated);
    FField_animated := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript46Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_description then
  begin
    FDirty_description := False;
    if FField_description <> nil then
    begin
      FField_description.Value := Fdescription;
      FBack_description.Value := Fdescription;
      if (FField_description.ParentNode is TX3DNode) and (TX3DNode(FField_description.ParentNode).Scene <> nil) then
        FField_description.EventOut.Send(FBack_description, TX3DNode(FField_description.ParentNode).Scene.NextEventTime)
      else
        FField_description.EventOut.Send(FBack_description, Time);
    end;
  end;
  if FDirty_position then
  begin
    FDirty_position := False;
    if FField_position <> nil then
    begin
      FField_position.Value := Fposition;
      FBack_position.Value := Fposition;
      if (FField_position.ParentNode is TX3DNode) and (TX3DNode(FField_position.ParentNode).Scene <> nil) then
        FField_position.EventOut.Send(FBack_position, TX3DNode(FField_position.ParentNode).Scene.NextEventTime)
      else
        FField_position.EventOut.Send(FBack_position, Time);
    end;
  end;
  if FDirty_orientation then
  begin
    FDirty_orientation := False;
    if FField_orientation <> nil then
    begin
      FField_orientation.Value := Forientation;
      FBack_orientation.Value := Forientation;
      if (FField_orientation.ParentNode is TX3DNode) and (TX3DNode(FField_orientation.ParentNode).Scene <> nil) then
        FField_orientation.EventOut.Send(FBack_orientation, TX3DNode(FField_orientation.ParentNode).Scene.NextEventTime)
      else
        FField_orientation.EventOut.Send(FBack_orientation, Time);
    end;
  end;
  if FDirty_fieldOfView then
  begin
    FDirty_fieldOfView := False;
    if FField_fieldOfView <> nil then
    begin
      FField_fieldOfView.Value := FfieldOfView;
      FBack_fieldOfView.Value := FfieldOfView;
      if (FField_fieldOfView.ParentNode is TX3DNode) and (TX3DNode(FField_fieldOfView.ParentNode).Scene <> nil) then
        FField_fieldOfView.EventOut.Send(FBack_fieldOfView, TX3DNode(FField_fieldOfView.ParentNode).Scene.NextEventTime)
      else
        FField_fieldOfView.EventOut.Send(FBack_fieldOfView, Time);
    end;
  end;
  if FDirty_nearClipPlane then
  begin
    FDirty_nearClipPlane := False;
    if FField_nearClipPlane <> nil then
    begin
      FField_nearClipPlane.Value := FnearClipPlane;
      FBack_nearClipPlane.Value := FnearClipPlane;
      if (FField_nearClipPlane.ParentNode is TX3DNode) and (TX3DNode(FField_nearClipPlane.ParentNode).Scene <> nil) then
        FField_nearClipPlane.EventOut.Send(FBack_nearClipPlane, TX3DNode(FField_nearClipPlane.ParentNode).Scene.NextEventTime)
      else
        FField_nearClipPlane.EventOut.Send(FBack_nearClipPlane, Time);
    end;
  end;
  if FDirty_farClipPlane then
  begin
    FDirty_farClipPlane := False;
    if FField_farClipPlane <> nil then
    begin
      FField_farClipPlane.Value := FfarClipPlane;
      FBack_farClipPlane.Value := FfarClipPlane;
      if (FField_farClipPlane.ParentNode is TX3DNode) and (TX3DNode(FField_farClipPlane.ParentNode).Scene <> nil) then
        FField_farClipPlane.EventOut.Send(FBack_farClipPlane, TX3DNode(FField_farClipPlane.ParentNode).Scene.NextEventTime)
      else
        FField_farClipPlane.EventOut.Send(FBack_farClipPlane, Time);
    end;
  end;
  if FDirty_shots then
  begin
    FDirty_shots := False;
    if FField_shots <> nil then
    begin
      FField_shots.Clear;
      FBack_shots.Clear;
      for _i := 0 to High(Fshots) do
      begin
        FField_shots.Add(Fshots[_i]);
        FBack_shots.Add(Fshots[_i]);
      end;
      if (FField_shots.ParentNode is TX3DNode) and (TX3DNode(FField_shots.ParentNode).Scene <> nil) then
        FField_shots.EventOut.Send(FBack_shots, TX3DNode(FField_shots.ParentNode).Scene.NextEventTime)
      else
        FField_shots.EventOut.Send(FBack_shots, Time);
    end;
  end;
  if FDirty_filterColor then
  begin
    FDirty_filterColor := False;
    if FField_filterColor <> nil then
    begin
      FField_filterColor.Value := FfilterColor;
      FBack_filterColor.Value := FfilterColor;
      if (FField_filterColor.ParentNode is TX3DNode) and (TX3DNode(FField_filterColor.ParentNode).Scene <> nil) then
        FField_filterColor.EventOut.Send(FBack_filterColor, TX3DNode(FField_filterColor.ParentNode).Scene.NextEventTime)
      else
        FField_filterColor.EventOut.Send(FBack_filterColor, Time);
    end;
  end;
  if FDirty_filterTransparency then
  begin
    FDirty_filterTransparency := False;
    if FField_filterTransparency <> nil then
    begin
      FField_filterTransparency.Value := FfilterTransparency;
      FBack_filterTransparency.Value := FfilterTransparency;
      if (FField_filterTransparency.ParentNode is TX3DNode) and (TX3DNode(FField_filterTransparency.ParentNode).Scene <> nil) then
        FField_filterTransparency.EventOut.Send(FBack_filterTransparency, TX3DNode(FField_filterTransparency.ParentNode).Scene.NextEventTime)
      else
        FField_filterTransparency.EventOut.Send(FBack_filterTransparency, Time);
    end;
  end;
  if FDirty_upVector then
  begin
    FDirty_upVector := False;
    if FField_upVector <> nil then
    begin
      FField_upVector.Value := FupVector;
      FBack_upVector.Value := FupVector;
      if (FField_upVector.ParentNode is TX3DNode) and (TX3DNode(FField_upVector.ParentNode).Scene <> nil) then
        FField_upVector.EventOut.Send(FBack_upVector, TX3DNode(FField_upVector.ParentNode).Scene.NextEventTime)
      else
        FField_upVector.EventOut.Send(FBack_upVector, Time);
    end;
  end;
  if FDirty_fStop then
  begin
    FDirty_fStop := False;
    if FField_fStop <> nil then
    begin
      FField_fStop.Value := FfStop;
      FBack_fStop.Value := FfStop;
      if (FField_fStop.ParentNode is TX3DNode) and (TX3DNode(FField_fStop.ParentNode).Scene <> nil) then
        FField_fStop.EventOut.Send(FBack_fStop, TX3DNode(FField_fStop.ParentNode).Scene.NextEventTime)
      else
        FField_fStop.EventOut.Send(FBack_fStop, Time);
    end;
  end;
  if FDirty_focusDistance then
  begin
    FDirty_focusDistance := False;
    if FField_focusDistance <> nil then
    begin
      FField_focusDistance.Value := FfocusDistance;
      FBack_focusDistance.Value := FfocusDistance;
      if (FField_focusDistance.ParentNode is TX3DNode) and (TX3DNode(FField_focusDistance.ParentNode).Scene <> nil) then
        FField_focusDistance.EventOut.Send(FBack_focusDistance, TX3DNode(FField_focusDistance.ParentNode).Scene.NextEventTime)
      else
        FField_focusDistance.EventOut.Send(FBack_focusDistance, Time);
    end;
  end;
  if FDirty_isActive then
  begin
    FDirty_isActive := False;
    if FEvent_isActive <> nil then
    begin
      FBack_isActive.Value := FisActive;
      FEvent_isActive.Send(FBack_isActive, Time);
    end;
  end;
  if FDirty_totalDuration then
  begin
    FDirty_totalDuration := False;
    if FEvent_totalDuration <> nil then
    begin
      FBack_totalDuration.Value := FtotalDuration;
      FEvent_totalDuration.Send(FBack_totalDuration, Time);
    end;
  end;
  if FDirty_offlineRender then
  begin
    FDirty_offlineRender := False;
    if FField_offlineRender <> nil then
    begin
      FField_offlineRender.Value := FofflineRender;
      FBack_offlineRender.Value := FofflineRender;
      if (FField_offlineRender.ParentNode is TX3DNode) and (TX3DNode(FField_offlineRender.ParentNode).Scene <> nil) then
        FField_offlineRender.EventOut.Send(FBack_offlineRender, TX3DNode(FField_offlineRender.ParentNode).Scene.NextEventTime)
      else
        FField_offlineRender.EventOut.Send(FBack_offlineRender, Time);
    end;
  end;
  if FDirty_key then
  begin
    FDirty_key := False;
    if FField_key <> nil then
    begin
      FField_key.Items.Clear;
      FBack_key.Items.Clear;
      for _i := 0 to High(Fkey) do
      begin
        FField_key.Items.Add(Fkey[_i]);
        FBack_key.Items.Add(Fkey[_i]);
      end;
      if (FField_key.ParentNode is TX3DNode) and (TX3DNode(FField_key.ParentNode).Scene <> nil) then
        FField_key.EventOut.Send(FBack_key, TX3DNode(FField_key.ParentNode).Scene.NextEventTime)
      else
        FField_key.EventOut.Send(FBack_key, Time);
    end;
  end;
  if FDirty_keyValuePosition then
  begin
    FDirty_keyValuePosition := False;
    if FField_keyValuePosition <> nil then
    begin
      FField_keyValuePosition.Items.Clear;
      FBack_keyValuePosition.Items.Clear;
      for _i := 0 to High(FkeyValuePosition) do
      begin
        FField_keyValuePosition.Items.Add(FkeyValuePosition[_i]);
        FBack_keyValuePosition.Items.Add(FkeyValuePosition[_i]);
      end;
      if (FField_keyValuePosition.ParentNode is TX3DNode) and (TX3DNode(FField_keyValuePosition.ParentNode).Scene <> nil) then
        FField_keyValuePosition.EventOut.Send(FBack_keyValuePosition, TX3DNode(FField_keyValuePosition.ParentNode).Scene.NextEventTime)
      else
        FField_keyValuePosition.EventOut.Send(FBack_keyValuePosition, Time);
    end;
  end;
  if FDirty_keyValueOrientation then
  begin
    FDirty_keyValueOrientation := False;
    if FField_keyValueOrientation <> nil then
    begin
      FField_keyValueOrientation.Items.Clear;
      FBack_keyValueOrientation.Items.Clear;
      for _i := 0 to High(FkeyValueOrientation) do
      begin
        FField_keyValueOrientation.Items.Add(FkeyValueOrientation[_i]);
        FBack_keyValueOrientation.Items.Add(FkeyValueOrientation[_i]);
      end;
      if (FField_keyValueOrientation.ParentNode is TX3DNode) and (TX3DNode(FField_keyValueOrientation.ParentNode).Scene <> nil) then
        FField_keyValueOrientation.EventOut.Send(FBack_keyValueOrientation, TX3DNode(FField_keyValueOrientation.ParentNode).Scene.NextEventTime)
      else
        FField_keyValueOrientation.EventOut.Send(FBack_keyValueOrientation, Time);
    end;
  end;
  if FDirty_animated then
  begin
    FDirty_animated := False;
    if FField_animated <> nil then
    begin
      FField_animated.Value := Fanimated;
      FBack_animated.Value := Fanimated;
      if (FField_animated.ParentNode is TX3DNode) and (TX3DNode(FField_animated.ParentNode).Scene <> nil) then
        FField_animated.EventOut.Send(FBack_animated, TX3DNode(FField_animated.ParentNode).Scene.NextEventTime)
      else
        FField_animated.EventOut.Send(FBack_animated, Time);
    end;
  end;
end;

function TScript46Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript46Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript46Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript46Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript46Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript46Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript46Script.JsSpeechCancel;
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

function TScript46Script.JsSetTimeout(const AKind: TScript46Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript46Script.JsClearTimeout(const AId: Integer);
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

function TScript46Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript46Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript46Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript46Script.Consume(const E: String);
begin
end;

procedure TScript46Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript46Script_JsTimer;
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
      TScript46Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript46Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript46Script.SetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: Single; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  F, Tmp: TMFFloat;
  _i: Integer;
begin
  if (Node = nil) or (Idx < 0) then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if not (FOE is TMFFloat) then Exit;
  F := TMFFloat(FOE);
  while F.Items.Count <= Idx do F.Items.Add(0);
  F.Items[Idx] := Val;
  if F.Exposed and (Node.Scene <> nil) then
  begin
    Tmp := TMFFloat.CreateUndefined(nil, False, FieldName);
    try
      for _i := 0 to F.Items.Count - 1 do Tmp.Items.Add(F.Items[_i]);
      F.EventIn.Send(Tmp, Time);
    finally
      FreeAndNil(Tmp);
    end;
  end
  else
    F.Changed;
end;

function TScript46Script.GetNodeFieldCount(const Node: TX3DNode; const FieldName: String): Integer;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := 0;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TMFNode then Result := TMFNode(FOE).Count
  else if FOE is TMFFloat then Result := TMFFloat(FOE).Items.Count
  else if FOE is TMFDouble then Result := TMFDouble(FOE).Items.Count
  else if FOE is TMFInt32 then Result := TMFInt32(FOE).Items.Count
  else if FOE is TMFBool then Result := TMFBool(FOE).Items.Count
  else if FOE is TMFString then Result := TMFString(FOE).Items.Count
  else if FOE is TMFVec2f then Result := TMFVec2f(FOE).Items.Count
  else if FOE is TMFVec3f then Result := TMFVec3f(FOE).Items.Count
  else if FOE is TMFVec4f then Result := TMFVec4f(FOE).Items.Count;
end;

function TScript46Script.GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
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

function TScript46Script.GetNodeString(const Node: TX3DNode; const FieldName: String): String;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := '';
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFString then Result := TSFString(FOE).Value;
end;

function TScript46Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

function TScript46Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript46Script.GetNodeVec4(const Node: TX3DNode; const FieldName: String): TVector4;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector4(0, 0, 1, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec4f then Result := TSFVec4f(FOE).Value
  else if FOE is TSFRotation then Result := TSFRotation(FOE).Value
  else if FOE is TSFColorRGBA then Result := TSFColorRGBA(FOE).Value;
end;

function TScript46Script.GetNodeMFNodeItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFNode) and (Idx >= 0) and (Idx < TMFNode(FOE).Count) then
    Result := TMFNode(FOE)[Idx];
end;

function TScript46Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
var
  N1, N2, Axis: TVector3;
  D, Angle: Single;
begin
  if V1.IsZero or V2.IsZero then
  begin
    Result := Vector4(0, 0, 1, 0);
    Exit;
  end;
  N1 := V1.Normalize;
  N2 := V2.Normalize;
  D := Min(1.0, Max(-1.0, TVector3.DotProduct(N1, N2)));
  Angle := ArcCos(D);
  Axis := TVector3.CrossProduct(N1, N2);
  if Axis.IsZero then
  begin
    if Abs(N1.X) < 0.9 then Axis := TVector3.CrossProduct(N1, Vector3(1, 0, 0))
    else Axis := TVector3.CrossProduct(N1, Vector3(0, 1, 0));
  end;
  Axis := Axis.Normalize;
  Result := Vector4(Axis, Angle);
end;

procedure TScript46Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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
  if E is TSFVec4fEvent then TSFVec4fEvent(E).Send(Val, Time)
  else if E is TSFRotationEvent then TSFRotationEvent(E).Send(Val, Time)
  else if E is TSFColorRGBAEvent then TSFColorRGBAEvent(E).Send(Val, Time);
end;

function TScript46Script.GetNodeBool(const Node: TX3DNode; const FieldName: String): Boolean;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := False;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFBool then Result := TSFBool(FOE).Value;
end;

procedure TScript46Script.SendNodeMFFloat(const Node: TX3DNode; const EventName: String; const Val: array of Single; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
  Tmp: TMFFloat;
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
    if FOE is TMFFloat then
    begin
      TMFFloat(FOE).Items.Clear;
      for _i := 0 to High(Val) do TMFFloat(FOE).Items.Add(Val[_i]);
      TMFFloat(FOE).Changed;
    end;
    Exit;
  end;
  Tmp := TMFFloat.CreateUndefined(nil, False, EventName);
  try
    for _i := 0 to High(Val) do Tmp.Items.Add(Val[_i]);
    E.Send(Tmp, Time);
  finally
    FreeAndNil(Tmp);
  end;
end;

procedure TScript46Script.SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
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

procedure TScript46Script.SendNodeMFVec4(const Node: TX3DNode; const EventName: String; const Val: array of TVector4; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  E: TX3DEvent;
  Tmp: TMFVec4f;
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
    if FOE is TMFVec4f then
    begin
      TMFVec4f(FOE).Items.Clear;
      for _i := 0 to High(Val) do TMFVec4f(FOE).Items.Add(Val[_i]);
      TMFVec4f(FOE).Changed;
    end;
    Exit;
  end;
  Tmp := TMFVec4f.CreateUndefined(nil, False, EventName);
  try
    for _i := 0 to High(Val) do Tmp.Items.Add(Val[_i]);
    E.Send(Tmp, Time);
  finally
    FreeAndNil(Tmp);
  end;
end;

function TScript46Script.GetNodeMFFloat(const Node: TX3DNode; const FieldName: String): TScript46Script_MFFloatArray;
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

function TScript46Script.GetNodeMFVec3(const Node: TX3DNode; const FieldName: String): TScript46Script_MFVec3Array;
var
  FOE: TX3DFieldOrEvent;
  _i: Integer;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TMFVec3f then
  begin
    SetLength(Result, TMFVec3f(FOE).Items.Count);
    for _i := 0 to TMFVec3f(FOE).Items.Count - 1 do
      Result[_i] := TMFVec3f(FOE).Items[_i];
  end;
end;

function TScript46Script.GetNodeMFVec4(const Node: TX3DNode; const FieldName: String): TScript46Script_MFVec4Array;
var
  FOE: TX3DFieldOrEvent;
  _i: Integer;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TMFVec4f then
  begin
    SetLength(Result, TMFVec4f(FOE).Items.Count);
    for _i := 0 to TMFVec4f(FOE).Items.Count - 1 do
      Result[_i] := TMFVec4f(FOE).Items[_i];
  end;
end;

function TScript46Script.FieldToMFNode(const Field: TX3DField): TScript46Script_MFNodeArray;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFNode then
  begin
    SetLength(Result, TMFNode(Field).Count);
    for _i := 0 to TMFNode(Field).Count - 1 do
      Result[_i] := TMFNode(Field)[_i];
  end;
end;

function TScript46Script.FieldToMFFloat(const Field: TX3DField): TScript46Script_MFFloatArray;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFFloat then
  begin
    SetLength(Result, TMFFloat(Field).Items.Count);
    for _i := 0 to TMFFloat(Field).Items.Count - 1 do
      Result[_i] := TMFFloat(Field).Items[_i];
  end;
end;

function TScript46Script.FieldToMFVec3(const Field: TX3DField): TScript46Script_MFVec3Array;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFVec3f then
  begin
    SetLength(Result, TMFVec3f(Field).Items.Count);
    for _i := 0 to TMFVec3f(Field).Items.Count - 1 do
      Result[_i] := TMFVec3f(Field).Items[_i];
  end;
end;

function TScript46Script.FieldToMFVec4(const Field: TX3DField): TScript46Script_MFVec4Array;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFVec4f then
  begin
    SetLength(Result, TMFVec4f(Field).Items.Count);
    for _i := 0 to TMFVec4f(Field).Items.Count - 1 do
      Result[_i] := TMFVec4f(Field).Items[_i];
  end;
end;

procedure TScript46Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_bind', {$ifdef FPC}@{$endif}Set_bind);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_position', {$ifdef FPC}@{$endif}Set_position);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'position', {$ifdef FPC}@{$endif}Set_position);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_orientation', {$ifdef FPC}@{$endif}Set_orientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'orientation', {$ifdef FPC}@{$endif}Set_orientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fieldOfView', {$ifdef FPC}@{$endif}Set_fieldOfView);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'fieldOfView', {$ifdef FPC}@{$endif}Set_fieldOfView);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_nearClipPlane', {$ifdef FPC}@{$endif}Set_nearClipPlane);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'nearClipPlane', {$ifdef FPC}@{$endif}Set_nearClipPlane);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_farClipPlane', {$ifdef FPC}@{$endif}Set_farClipPlane);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'farClipPlane', {$ifdef FPC}@{$endif}Set_farClipPlane);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_shots', {$ifdef FPC}@{$endif}Set_shots);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'shots', {$ifdef FPC}@{$endif}Set_shots);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_filterColor', {$ifdef FPC}@{$endif}Set_filterColor);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'filterColor', {$ifdef FPC}@{$endif}Set_filterColor);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_filterTransparency', {$ifdef FPC}@{$endif}Set_filterTransparency);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'filterTransparency', {$ifdef FPC}@{$endif}Set_filterTransparency);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_upVector', {$ifdef FPC}@{$endif}Set_upVector);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'upVector', {$ifdef FPC}@{$endif}Set_upVector);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fStop', {$ifdef FPC}@{$endif}Set_fStop);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'fStop', {$ifdef FPC}@{$endif}Set_fStop);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_focusDistance', {$ifdef FPC}@{$endif}Set_focusDistance);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'focusDistance', {$ifdef FPC}@{$endif}Set_focusDistance);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_offlineRender', {$ifdef FPC}@{$endif}Set_offlineRender);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'offlineRender', {$ifdef FPC}@{$endif}Set_offlineRender);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_key', {$ifdef FPC}@{$endif}Set_key);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'key', {$ifdef FPC}@{$endif}Set_key);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_keyValuePosition', {$ifdef FPC}@{$endif}Set_keyValuePosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'keyValuePosition', {$ifdef FPC}@{$endif}Set_keyValuePosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_keyValueOrientation', {$ifdef FPC}@{$endif}Set_keyValueOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'keyValueOrientation', {$ifdef FPC}@{$endif}Set_keyValueOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_animated', {$ifdef FPC}@{$endif}Set_animated);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'animated', {$ifdef FPC}@{$endif}Set_animated);
end;

procedure TScript46Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  SetNodeMFFloatItem(FNavInfoNode, 'avatarSize', 0, FnearClipPlane, Time);
  AlwaysPrint('initialize complete', Time);
  FlushOutputs(Time);
end;

procedure TScript46Script.CheckShots(const eventValue: Boolean; const Time: TX3DTime);
var
  i: Integer;
  k: Integer;
  j: Integer;
  durationFloat: Single;
  shotVector: TVector3;
begin
  TracePrint('checkShots() method should only occur after initialize() methods in all other Scripts are complete', Time);
  FtotalDuration := 0;
  FDirty_totalDuration := True;
  FshotCount := Length(Fshots);
  FmovesCount := 0;
  for i := 0 to (FshotCount) - 1 do
  begin
    TracePrint('shots[' + IntToStr(i) + '].moves.length=' + IntToStr(GetNodeFieldCount(Fshots[i], 'moves')), Time);
    FmovesCount := FmovesCount + (GetNodeFieldCount(Fshots[i], 'moves'));
    FtotalDuration := FtotalDuration + GetNodeFloat(Fshots[i], 'shotDuration');
    FDirty_totalDuration := True;
    if GetNodeFieldCount(Fshots[i], 'moves') = 0 then
    begin
      AlwaysPrint('warning: CameraShot[' + IntToStr(i) + '][' + GetNodeString(Fshots[i], 'description') + '] has no contained CameraMove nodes', Time);
    end;
  end;
  if FshotCount = 0 then
  begin
    AlwaysPrint('warning: no CameraShot nodes found for the shots, nothing to do!', Time);
    Exit;
  end
  else if FmovesCount = 0 then
  begin
    AlwaysPrint('warning: no CameraMove nodes found for the shots, nothing to do!', Time);
    Exit;
  end
  else if FtotalDuration = 0 then
  begin
    AlwaysPrint('warning: totalDuration = 0 seconds, nothing to do!', Time);
    Exit;
  end;
  TracePrint('number of contained CameraShot nodes=' + IntToStr(FshotCount), Time);
  TracePrint('number of contained CameraMove nodes=' + IntToStr(FmovesCount), Time);
  TracePrint('totalDuration=' + FloatToStr(FtotalDuration) + ' seconds for all shots and moves', Time);
  k := 0;
  for i := 0 to (FshotCount) - 1 do
  begin
    if i = 0 then
    begin
      if (0) >= Length(Fkey) then SetLength(Fkey, (0) + 1);
      Fkey[0] := 0.0;
      FDirty_key := True;
      if (0) >= Length(FkeyValuePosition) then SetLength(FkeyValuePosition, (0) + 1);
      FkeyValuePosition[0] := GetNodeVec3(Fshots[i], 'initialPosition');
      FDirty_keyValuePosition := True;
      if (0) >= Length(FkeyValueOrientation) then SetLength(FkeyValueOrientation, (0) + 1);
      FkeyValueOrientation[0] := GetNodeVec4(Fshots[i], 'initialOrientation');
      FDirty_keyValueOrientation := True;
    end
    else
    begin
      if (k + 1) >= Length(Fkey) then SetLength(Fkey, (k + 1) + 1);
      Fkey[k + 1] := Fkey[k];
      FDirty_key := True;
      if (k + 1) >= Length(FkeyValuePosition) then SetLength(FkeyValuePosition, (k + 1) + 1);
      FkeyValuePosition[k + 1] := GetNodeVec3(Fshots[i], 'initialPosition');
      FDirty_keyValuePosition := True;
      if (k + 1) >= Length(FkeyValueOrientation) then SetLength(FkeyValueOrientation, (k + 1) + 1);
      FkeyValueOrientation[k + 1] := GetNodeVec4(Fshots[i], 'initialOrientation');
      FDirty_keyValueOrientation := True;
      k := k + 1;
    end;
    TracePrint(GetNodeString(Fshots[i], 'description'), Time);
    TracePrint('shots[i].moves.length=' + IntToStr(GetNodeFieldCount(Fshots[i], 'moves')), Time);
    for j := 0 to (GetNodeFieldCount(Fshots[i], 'moves')) - 1 do
    begin
      durationFloat := GetNodeFloat(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'duration');
      if (k + 1) >= Length(Fkey) then SetLength(Fkey, (k + 1) + 1);
      Fkey[k + 1] := Fkey[k] + durationFloat / FtotalDuration;
      FDirty_key := True;
      if (k + 1) >= Length(FkeyValuePosition) then SetLength(FkeyValuePosition, (k + 1) + 1);
      FkeyValuePosition[k + 1] := GetNodeVec3(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalPosition');
      FDirty_keyValuePosition := True;
      if not (Fanimated) then
      begin
        if (k + 1) >= Length(FkeyValueOrientation) then SetLength(FkeyValueOrientation, (k + 1) + 1);
        FkeyValueOrientation[k + 1] := GetNodeVec4(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalOrientation');
        FDirty_keyValueOrientation := True;
      end
      else
      begin
        shotVector := (GetNodeVec3(FViewpointNode, 'position') - GetNodeVec3(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalAimPoint')).Normalize;
        if shotVector.Length >= 0 then
        begin
          SendNodeVec4(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalOrientation', RotationBetweenVectors(Vector3(0, 0, 1), shotVector), Time);
          if (k + 1) >= Length(FkeyValueOrientation) then SetLength(FkeyValueOrientation, (k + 1) + 1);
          FkeyValueOrientation[k + 1] := GetNodeVec4(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalOrientation');
          FDirty_keyValueOrientation := True;
        end
        else
        begin
          if (k + 1) >= Length(FkeyValueOrientation) then SetLength(FkeyValueOrientation, (k + 1) + 1);
          FkeyValueOrientation[k + 1] := FkeyValueOrientation[k];
          FDirty_keyValueOrientation := True;
        end;
        TracePrint('shots[' + IntToStr(i) + '].moves[' + IntToStr(j) + '].goalAimPoint=' + GetNodeVec3(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalAimPoint').ToString, Time);
        TracePrint('        ViewpointNode.position=' + GetNodeVec3(FViewpointNode, 'position').ToString, Time);
        TracePrint('          shotVector     delta=' + (GetNodeVec3(FViewpointNode, 'position') - GetNodeVec3(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalAimPoint')).ToString, Time);
        TracePrint('          shotVector normalize=' + (GetNodeVec3(FViewpointNode, 'position') - GetNodeVec3(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalAimPoint')).Normalize.ToString, Time);
        TracePrint('               goalOrientation=' + GetNodeVec4(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'goalOrientation').ToString, Time);
        TracePrint('      keyValueOrientation[k+1]=' + FkeyValueOrientation[k + 1].ToString + #10, Time);
      end;
      k := k + 1;
      if not (Fanimated) then
      begin
        Fanimated := GetNodeBool(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'tracking');
        FDirty_animated := True;
      end;
      TracePrint('                key=' + '[' + IntToStr(Length(Fkey)) + ' items]', Time);
      TracePrint('   keyValuePosition=' + '[' + IntToStr(Length(FkeyValuePosition)) + ' items]', Time);
      TracePrint('keyValueOrientation=' + '[' + IntToStr(Length(FkeyValueOrientation)) + ' items]', Time);
      TracePrint('- ' + GetNodeString(GetNodeMFNodeItem(Fshots[i], 'moves', j), 'description'), Time);
    end;
  end;
  TracePrint('                key=' + '[' + IntToStr(Length(Fkey)) + ' items]', Time);
  TracePrint('   keyValuePosition=' + '[' + IntToStr(Length(FkeyValuePosition)) + ' items]', Time);
  TracePrint('keyValueOrientation=' + '[' + IntToStr(Length(FkeyValueOrientation)) + ' items]', Time);
  if Length(Fkey) <> Length(FkeyValuePosition) then
  begin
    AlwaysPrint('warning: internal error during array construction, ' + 'key.length=' + IntToStr(Length(Fkey)) + ' must equal ' + 'keyValuePosition.length=' + IntToStr(Length(FkeyValuePosition)), Time);
  end;
  if Length(Fkey) <> Length(FkeyValueOrientation) then
  begin
    AlwaysPrint('warning: internal error during array construction, ' + 'key.length=' + IntToStr(Length(Fkey)) + ' must equal ' + 'keyValueOrientation.length=' + IntToStr(Length(FkeyValueOrientation)), Time);
  end;
  if Length(Fkey) <> (FshotCount + FmovesCount) then
  begin
    AlwaysPrint('warning: internal error during array construction, ' + 'key.length=' + IntToStr(Length(Fkey)) + ' must equal ' + '(shotCount + movesCount)=' + IntToStr(FshotCount + FmovesCount), Time);
  end;
  TracePrint('           animated=' + BoolToStr(Fanimated, True), Time);
  SendNodeMFFloat(FCameraPI, 'key', Fkey, Time);
  SendNodeMFFloat(FCameraOI, 'key', Fkey, Time);
  SendNodeMFVec3(FCameraPI, 'keyValue', FkeyValuePosition, Time);
  SendNodeMFVec4(FCameraOI, 'keyValue', FkeyValueOrientation, Time);
  if not (Fanimated) then
  begin
    TracePrint('<PositionInterpolator    DEF=''CameraPositionInterpolator''    key=''' + StripBrackets(GetNodeMFFloat(FCameraPI, 'key'), Time) + ''' keyValue=''' + StripBrackets(GetNodeMFVec3(FCameraPI, 'keyValue'), Time) + '''/>', Time);
    TracePrint('<OrientationInterpolator DEF=''CameraOrientationInterpolator'' key=''' + StripBrackets(GetNodeMFFloat(FCameraOI, 'key'), Time) + ''' keyValue=''' + StripBrackets(GetNodeMFVec4(FCameraOI, 'keyValue'), Time) + '''/>', Time);
  end;
  TracePrint('checkShots() complete', Time);
end;

function TScript46Script.StripBrackets(const fieldArray: TScript46Script_MFFloatArray; const Time: TX3DTime): String;
var
  outputString: String;
  i: Integer;
begin
  outputString := '';
  for i := 0 to (Length(fieldArray)) - 1 do
  begin
    outputString := outputString + (FloatToStr(fieldArray[i]));
    if i < Length(fieldArray) - 1 then
      outputString := outputString + (' ');
  end;
  Result := outputString;
  Exit;
end;

procedure TScript46Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
begin
  if Fanimated then
    CheckShots(True, Time);
  if FframeCount = 0 then
  begin
    AlwaysPrint('Animation loop commencing, timestamp=' + FloatToStr(Time.Seconds), Time);
    FstartTime := Time.Seconds;
    FpriorTraceTime := Time.Seconds;
    AlwaysPrint('shotClock=' + FloatToStr(Time.Seconds - FstartTime) + ' seconds, frameCount=' + FloatToStr(FframeCount) + ', fraction=' + FloatToStr((TSFFloat(Value)).Value) + ', position=' + GetNodeVec3(FViewpointNode, 'position').ToString + ', orientation=' + GetNodeVec4(FViewpointNode, 'orientation').ToString, Time);
    if Fanimated then
    begin
      TracePrint('  <PositionInterpolator    DEF=''CameraPositionInterpolator''    key=''' + StripBrackets(GetNodeMFFloat(FCameraPI, 'key'), Time) + ''' keyValue=''' + StripBrackets(GetNodeMFVec3(FCameraPI, 'keyValue'), Time) + '''/>', Time);
      TracePrint('  <OrientationInterpolator DEF=''CameraOrientationInterpolator'' key=''' + StripBrackets(GetNodeMFFloat(FCameraOI, 'key'), Time) + ''' keyValue=''' + StripBrackets(GetNodeMFVec4(FCameraOI, 'keyValue'), Time) + '''/>', Time);
    end;
  end
  else if Time.Seconds - FpriorTraceTime >= 1.0 then
  begin
    AlwaysPrint('shotClock=' + FloatToStr(Time.Seconds - FstartTime) + ' seconds, frameCount=' + FloatToStr(FframeCount) + ', fraction=' + FloatToStr((TSFFloat(Value)).Value) + ', position=' + GetNodeVec3(FViewpointNode, 'position').ToString + ', orientation=' + GetNodeVec4(FViewpointNode, 'orientation').ToString, Time);
    FpriorTraceTime := Time.Seconds;
    if Fanimated then
    begin
      TracePrint('  <PositionInterpolator    DEF=''CameraPositionInterpolator''    key=''' + StripBrackets(GetNodeMFFloat(FCameraPI, 'key'), Time) + ''' keyValue=''' + StripBrackets(GetNodeMFVec3(FCameraPI, 'keyValue'), Time) + '''/>', Time);
      AlwaysPrint('  <OrientationInterpolator DEF=''CameraOrientationInterpolator'' key=''' + StripBrackets(GetNodeMFFloat(FCameraOI, 'key'), Time) + ''' keyValue=''' + StripBrackets(GetNodeMFVec4(FCameraOI, 'keyValue'), Time) + '''/>', Time);
    end;
  end;
  if (TSFFloat(Value)).Value = 0 then
  begin
    FframeCount := FframeCount + 1;
  end
  else if (TSFFloat(Value)).Value = 1 then
  begin
    AlwaysPrint('shotClock=' + FloatToStr(Time.Seconds - FstartTime) + ', frameCount=' + FloatToStr(FframeCount) + ', fraction=' + FloatToStr((TSFFloat(Value)).Value) + ', position=' + GetNodeVec3(FViewpointNode, 'position').ToString + ', orientation=' + GetNodeVec4(FViewpointNode, 'orientation').ToString, Time);
    if Fanimated then
    begin
    end;
    AlwaysPrint('Animation loop complete.', Time);
  end
  else
  begin
    FframeCount := FframeCount + 1;
  end;
  FlushOutputs(Time);
end;

procedure TScript46Script.Set_bind(Value: TX3DField; const Time: TX3DTime);
begin
  if Finitialized = False then
  begin
    CheckShots(True, Time);
    Finitialized := True;
  end;
  if (TSFBool(Value)).Value then
  begin
    TracePrint('Camera has been bound', Time);
  end
  else
  begin
    TracePrint('Camera has been unbound', Time);
  end;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_description(Value, Time);
end;

procedure TScript46Script.Set_description(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_description.Seconds) and (Time.PlusTicks = FLastTime_set_description.PlusTicks) then Exit;
  FLastTime_set_description := Time;
  Fdescription := (TSFString(Value)).Value;
  FDirty_description := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_position(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_position(Value, Time);
end;

procedure TScript46Script.Set_position(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_position.Seconds) and (Time.PlusTicks = FLastTime_set_position.PlusTicks) then Exit;
  FLastTime_set_position := Time;
  Fposition := (TSFVec3f(Value)).Value;
  FDirty_position := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_orientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_orientation(Value, Time);
end;

procedure TScript46Script.Set_orientation(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_orientation.Seconds) and (Time.PlusTicks = FLastTime_set_orientation.PlusTicks) then Exit;
  FLastTime_set_orientation := Time;
  Forientation := (TSFRotation(Value)).Value;
  FDirty_orientation := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_fieldOfView(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_fieldOfView(Value, Time);
end;

procedure TScript46Script.Set_fieldOfView(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_fieldOfView.Seconds) and (Time.PlusTicks = FLastTime_set_fieldOfView.PlusTicks) then Exit;
  FLastTime_set_fieldOfView := Time;
  FfieldOfView := (TSFFloat(Value)).Value;
  FDirty_fieldOfView := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_nearClipPlane(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_nearClipPlane(Value, Time);
end;

procedure TScript46Script.Set_nearClipPlane(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_nearClipPlane.Seconds) and (Time.PlusTicks = FLastTime_set_nearClipPlane.PlusTicks) then Exit;
  FLastTime_set_nearClipPlane := Time;
  FnearClipPlane := (TSFFloat(Value)).Value;
  FDirty_nearClipPlane := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_farClipPlane(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_farClipPlane(Value, Time);
end;

procedure TScript46Script.Set_farClipPlane(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_farClipPlane.Seconds) and (Time.PlusTicks = FLastTime_set_farClipPlane.PlusTicks) then Exit;
  FLastTime_set_farClipPlane := Time;
  FfarClipPlane := (TSFFloat(Value)).Value;
  FDirty_farClipPlane := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_shots(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_shots(Value, Time);
end;

procedure TScript46Script.Set_shots(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript46Script_MFNodeArray;
begin
  if (Time.Seconds = FLastTime_set_shots.Seconds) and (Time.PlusTicks = FLastTime_set_shots.PlusTicks) then Exit;
  FLastTime_set_shots := Time;
  _arg_eventValue := FieldToMFNode(Value);
  Fshots := _arg_eventValue;
  FDirty_shots := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_filterColor(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_filterColor(Value, Time);
end;

procedure TScript46Script.Set_filterColor(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_filterColor.Seconds) and (Time.PlusTicks = FLastTime_set_filterColor.PlusTicks) then Exit;
  FLastTime_set_filterColor := Time;
  FfilterColor := (TSFColor(Value)).Value;
  FDirty_filterColor := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_filterTransparency(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_filterTransparency(Value, Time);
end;

procedure TScript46Script.Set_filterTransparency(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_filterTransparency.Seconds) and (Time.PlusTicks = FLastTime_set_filterTransparency.PlusTicks) then Exit;
  FLastTime_set_filterTransparency := Time;
  FfilterTransparency := (TSFFloat(Value)).Value;
  FDirty_filterTransparency := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_upVector(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_upVector(Value, Time);
end;

procedure TScript46Script.Set_upVector(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_upVector.Seconds) and (Time.PlusTicks = FLastTime_set_upVector.PlusTicks) then Exit;
  FLastTime_set_upVector := Time;
  FupVector := (TSFVec3f(Value)).Value;
  FDirty_upVector := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_fStop(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_fStop(Value, Time);
end;

procedure TScript46Script.Set_fStop(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_fStop.Seconds) and (Time.PlusTicks = FLastTime_set_fStop.PlusTicks) then Exit;
  FLastTime_set_fStop := Time;
  FfStop := (TSFFloat(Value)).Value;
  FDirty_fStop := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_focusDistance(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_focusDistance(Value, Time);
end;

procedure TScript46Script.Set_focusDistance(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_focusDistance.Seconds) and (Time.PlusTicks = FLastTime_set_focusDistance.PlusTicks) then Exit;
  FLastTime_set_focusDistance := Time;
  FfocusDistance := (TSFFloat(Value)).Value;
  FDirty_focusDistance := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_offlineRender(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_offlineRender(Value, Time);
end;

procedure TScript46Script.Set_offlineRender(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_offlineRender.Seconds) and (Time.PlusTicks = FLastTime_set_offlineRender.PlusTicks) then Exit;
  FLastTime_set_offlineRender := Time;
  FofflineRender := (TSFNode(Value)).Value;
  FDirty_offlineRender := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_key(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_key(Value, Time);
end;

procedure TScript46Script.Set_key(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript46Script_MFFloatArray;
begin
  if (Time.Seconds = FLastTime_set_key.Seconds) and (Time.PlusTicks = FLastTime_set_key.PlusTicks) then Exit;
  FLastTime_set_key := Time;
  _arg_eventValue := FieldToMFFloat(Value);
  Fkey := _arg_eventValue;
  FDirty_key := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_keyValuePosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_keyValuePosition(Value, Time);
end;

procedure TScript46Script.Set_keyValuePosition(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript46Script_MFVec3Array;
begin
  if (Time.Seconds = FLastTime_set_keyValuePosition.Seconds) and (Time.PlusTicks = FLastTime_set_keyValuePosition.PlusTicks) then Exit;
  FLastTime_set_keyValuePosition := Time;
  _arg_eventValue := FieldToMFVec3(Value);
  FkeyValuePosition := _arg_eventValue;
  FDirty_keyValuePosition := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_keyValueOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_keyValueOrientation(Value, Time);
end;

procedure TScript46Script.Set_keyValueOrientation(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript46Script_MFVec4Array;
begin
  if (Time.Seconds = FLastTime_set_keyValueOrientation.Seconds) and (Time.PlusTicks = FLastTime_set_keyValueOrientation.PlusTicks) then Exit;
  FLastTime_set_keyValueOrientation := Time;
  _arg_eventValue := FieldToMFVec4(Value);
  FkeyValueOrientation := _arg_eventValue;
  FDirty_keyValueOrientation := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.OnNotif_set_animated(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_animated(Value, Time);
end;

procedure TScript46Script.Set_animated(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_animated.Seconds) and (Time.PlusTicks = FLastTime_set_animated.PlusTicks) then Exit;
  FLastTime_set_animated := Time;
  Fanimated := (TSFBool(Value)).Value;
  FDirty_animated := True;
  FlushOutputs(Time);
end;

procedure TScript46Script.TracePrint(const outputValue: String; const Time: TX3DTime);
begin
  if FtraceEnabled then
    AlwaysPrint(outputValue, Time);
end;

procedure TScript46Script.AlwaysPrint(const outputValue: String; const Time: TX3DTime);
var
  outputString: String;
begin
  outputString := outputValue;
  if Length(Fdescription) > 0 then
  begin
    WriteLn('[Camera: ' + Fdescription + '] ' + outputString + #10);
  end
  else
  begin
    WriteLn('[Camera] ' + outputString + #10);
  end;
end;

constructor TScript105Script.Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_enabled: TSFBool = nil; const AField_moves: TMFNode = nil; const AField_initialPosition: TSFVec3f = nil; const AField_initialOrientation: TSFRotation = nil; const AField_initialAimPoint: TSFVec3f = nil; const AField_initialFieldOfView: TSFFloat = nil; const AField_initialFStop: TSFFloat = nil; const AField_initialFocusDistance: TSFFloat = nil; const AEvent_shotDuration: TX3DEvent = nil; const AEvent_isActive: TX3DEvent = nil; const AField_traceEnabled: TSFBool = nil; const AField_key: TMFFloat = nil; const AField_keyValuePosition: TMFVec3f = nil; const AField_keyValueOrientation: TMFRotation = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fdescription := '';
  FField_description := nil;
  FBack_description := TSFString.Create(nil, False, 'description', '');
  FDirty_description := False;
  Fenabled := False;
  FField_enabled := nil;
  FBack_enabled := TSFBool.Create(nil, False, 'enabled', False);
  FDirty_enabled := False;
  Fmoves := nil;
  FField_moves := nil;
  FBack_moves := TMFNode.CreateUndefined(nil, False, 'moves');
  FDirty_moves := False;
  FinitialPosition := Vector3(0, 0, 0);
  FField_initialPosition := nil;
  FBack_initialPosition := TSFVec3f.Create(nil, False, 'initialPosition', Vector3(0, 0, 0));
  FDirty_initialPosition := False;
  FinitialOrientation := Vector4(0, 0, 1, 0);
  FField_initialOrientation := nil;
  FBack_initialOrientation := TSFRotation.Create(nil, False, 'initialOrientation', Vector4(0, 0, 1, 0));
  FDirty_initialOrientation := False;
  FinitialAimPoint := Vector3(0, 0, 0);
  FField_initialAimPoint := nil;
  FBack_initialAimPoint := TSFVec3f.Create(nil, False, 'initialAimPoint', Vector3(0, 0, 0));
  FDirty_initialAimPoint := False;
  FinitialFieldOfView := 0.0;
  FField_initialFieldOfView := nil;
  FBack_initialFieldOfView := TSFFloat.Create(nil, False, 'initialFieldOfView', 0.0);
  FDirty_initialFieldOfView := False;
  FinitialFStop := 0.0;
  FField_initialFStop := nil;
  FBack_initialFStop := TSFFloat.Create(nil, False, 'initialFStop', 0.0);
  FDirty_initialFStop := False;
  FinitialFocusDistance := 0.0;
  FField_initialFocusDistance := nil;
  FBack_initialFocusDistance := TSFFloat.Create(nil, False, 'initialFocusDistance', 0.0);
  FDirty_initialFocusDistance := False;
  FshotDuration := 0.0;
  FEvent_shotDuration := nil;
  FBack_shotDuration := TSFTime.Create(nil, False, 'shotDuration', 0.0);
  FDirty_shotDuration := False;
  FisActive := False;
  FEvent_isActive := nil;
  FBack_isActive := TSFBool.Create(nil, False, 'isActive', False);
  FDirty_isActive := False;
  FtraceEnabled := False;
  Fkey := nil;
  FField_key := nil;
  FBack_key := TMFFloat.CreateUndefined(nil, False, 'key');
  FDirty_key := False;
  FkeyValuePosition := nil;
  FField_keyValuePosition := nil;
  FBack_keyValuePosition := TMFVec3f.CreateUndefined(nil, False, 'keyValuePosition');
  FDirty_keyValuePosition := False;
  FkeyValueOrientation := nil;
  FField_keyValueOrientation := nil;
  FBack_keyValueOrientation := TMFRotation.CreateUndefined(nil, False, 'keyValueOrientation');
  FDirty_keyValueOrientation := False;
  FLastTime_set_description := TX3DTime.Oldest;
  FLastTime_set_enabled := TX3DTime.Oldest;
  FLastTime_set_moves := TX3DTime.Oldest;
  FLastTime_set_initialPosition := TX3DTime.Oldest;
  FLastTime_set_initialOrientation := TX3DTime.Oldest;
  FLastTime_set_initialAimPoint := TX3DTime.Oldest;
  FLastTime_set_initialFieldOfView := TX3DTime.Oldest;
  FLastTime_set_initialFStop := TX3DTime.Oldest;
  FLastTime_set_initialFocusDistance := TX3DTime.Oldest;
  FLastTime_set_key := TX3DTime.Oldest;
  FLastTime_set_keyValuePosition := TX3DTime.Oldest;
  FLastTime_set_keyValueOrientation := TX3DTime.Oldest;
  FField_description := AField_description;
  if AField_description <> nil then Fdescription := AField_description.Value;
  FField_enabled := AField_enabled;
  if AField_enabled <> nil then Fenabled := AField_enabled.Value;
  FField_moves := AField_moves;
  if AField_moves <> nil then
  begin
    SetLength(Fmoves, AField_moves.Count);
    for _i := 0 to AField_moves.Count - 1 do
      Fmoves[_i] := AField_moves[_i];
  end;
  FField_initialPosition := AField_initialPosition;
  if AField_initialPosition <> nil then FinitialPosition := AField_initialPosition.Value;
  FField_initialOrientation := AField_initialOrientation;
  if AField_initialOrientation <> nil then FinitialOrientation := AField_initialOrientation.Value;
  FField_initialAimPoint := AField_initialAimPoint;
  if AField_initialAimPoint <> nil then FinitialAimPoint := AField_initialAimPoint.Value;
  FField_initialFieldOfView := AField_initialFieldOfView;
  if AField_initialFieldOfView <> nil then FinitialFieldOfView := AField_initialFieldOfView.Value;
  FField_initialFStop := AField_initialFStop;
  if AField_initialFStop <> nil then FinitialFStop := AField_initialFStop.Value;
  FField_initialFocusDistance := AField_initialFocusDistance;
  if AField_initialFocusDistance <> nil then FinitialFocusDistance := AField_initialFocusDistance.Value;
  FEvent_shotDuration := AEvent_shotDuration;
  FEvent_isActive := AEvent_isActive;
  if AField_traceEnabled <> nil then FtraceEnabled := AField_traceEnabled.Value;
  FField_key := AField_key;
  if AField_key <> nil then
  begin
    SetLength(Fkey, AField_key.Items.Count);
    for _i := 0 to AField_key.Items.Count - 1 do
      Fkey[_i] := AField_key.Items[_i];
  end;
  FField_keyValuePosition := AField_keyValuePosition;
  if AField_keyValuePosition <> nil then
  begin
    SetLength(FkeyValuePosition, AField_keyValuePosition.Items.Count);
    for _i := 0 to AField_keyValuePosition.Items.Count - 1 do
      FkeyValuePosition[_i] := AField_keyValuePosition.Items[_i];
  end;
  FField_keyValueOrientation := AField_keyValueOrientation;
  if AField_keyValueOrientation <> nil then
  begin
    SetLength(FkeyValueOrientation, AField_keyValueOrientation.Items.Count);
    for _i := 0 to AField_keyValueOrientation.Items.Count - 1 do
      FkeyValueOrientation[_i] := AField_keyValueOrientation.Items[_i];
  end;
  if FField_description <> nil then
    FField_description.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
  if FField_enabled <> nil then
    FField_enabled.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
  if FField_moves <> nil then
    FField_moves.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_moves);
  if FField_initialPosition <> nil then
    FField_initialPosition.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_initialPosition);
  if FField_initialOrientation <> nil then
    FField_initialOrientation.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_initialOrientation);
  if FField_initialAimPoint <> nil then
    FField_initialAimPoint.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_initialAimPoint);
  if FField_initialFieldOfView <> nil then
    FField_initialFieldOfView.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_initialFieldOfView);
  if FField_initialFStop <> nil then
    FField_initialFStop.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_initialFStop);
  if FField_initialFocusDistance <> nil then
    FField_initialFocusDistance.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_initialFocusDistance);
  if FField_key <> nil then
    FField_key.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_key);
  if FField_keyValuePosition <> nil then
    FField_keyValuePosition.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValuePosition);
  if FField_keyValueOrientation <> nil then
    FField_keyValueOrientation.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValueOrientation);
end;

class function TScript105Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript105Script;
begin
  Result := TScript105Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('description') as TSFString, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('moves') as TMFNode, AScriptNode.FieldOrEvent('initialPosition') as TSFVec3f, AScriptNode.FieldOrEvent('initialOrientation') as TSFRotation, AScriptNode.FieldOrEvent('initialAimPoint') as TSFVec3f, AScriptNode.FieldOrEvent('initialFieldOfView') as TSFFloat, AScriptNode.FieldOrEvent('initialFStop') as TSFFloat, AScriptNode.FieldOrEvent('initialFocusDistance') as TSFFloat, AScriptNode.AnyEvent('shotDuration'), AScriptNode.AnyEvent('isActive'), AScriptNode.FieldOrEvent('traceEnabled') as TSFBool, AScriptNode.FieldOrEvent('key') as TMFFloat, AScriptNode.FieldOrEvent('keyValuePosition') as TMFVec3f, AScriptNode.FieldOrEvent('keyValueOrientation') as TMFRotation);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript105Script.Destroy;
begin
  FreeAndNil(FBack_description);
  FreeAndNil(FBack_enabled);
  FreeAndNil(FBack_moves);
  FreeAndNil(FBack_initialPosition);
  FreeAndNil(FBack_initialOrientation);
  FreeAndNil(FBack_initialAimPoint);
  FreeAndNil(FBack_initialFieldOfView);
  FreeAndNil(FBack_initialFStop);
  FreeAndNil(FBack_initialFocusDistance);
  FreeAndNil(FBack_shotDuration);
  FreeAndNil(FBack_isActive);
  FreeAndNil(FBack_key);
  FreeAndNil(FBack_keyValuePosition);
  FreeAndNil(FBack_keyValueOrientation);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript105Script.Detach;
begin
  FScriptNode := nil;
  if FField_description <> nil then
  begin
    FField_description.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
    FField_description := nil;
  end;
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
  if FField_moves <> nil then
  begin
    FField_moves.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_moves);
    FField_moves := nil;
  end;
  if FField_initialPosition <> nil then
  begin
    FField_initialPosition.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_initialPosition);
    FField_initialPosition := nil;
  end;
  if FField_initialOrientation <> nil then
  begin
    FField_initialOrientation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_initialOrientation);
    FField_initialOrientation := nil;
  end;
  if FField_initialAimPoint <> nil then
  begin
    FField_initialAimPoint.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_initialAimPoint);
    FField_initialAimPoint := nil;
  end;
  if FField_initialFieldOfView <> nil then
  begin
    FField_initialFieldOfView.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_initialFieldOfView);
    FField_initialFieldOfView := nil;
  end;
  if FField_initialFStop <> nil then
  begin
    FField_initialFStop.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_initialFStop);
    FField_initialFStop := nil;
  end;
  if FField_initialFocusDistance <> nil then
  begin
    FField_initialFocusDistance.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_initialFocusDistance);
    FField_initialFocusDistance := nil;
  end;
  if FField_key <> nil then
  begin
    FField_key.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_key);
    FField_key := nil;
  end;
  if FField_keyValuePosition <> nil then
  begin
    FField_keyValuePosition.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValuePosition);
    FField_keyValuePosition := nil;
  end;
  if FField_keyValueOrientation <> nil then
  begin
    FField_keyValueOrientation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_keyValueOrientation);
    FField_keyValueOrientation := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript105Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_description then
  begin
    FDirty_description := False;
    if FField_description <> nil then
    begin
      FField_description.Value := Fdescription;
      FBack_description.Value := Fdescription;
      if (FField_description.ParentNode is TX3DNode) and (TX3DNode(FField_description.ParentNode).Scene <> nil) then
        FField_description.EventOut.Send(FBack_description, TX3DNode(FField_description.ParentNode).Scene.NextEventTime)
      else
        FField_description.EventOut.Send(FBack_description, Time);
    end;
  end;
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
  if FDirty_moves then
  begin
    FDirty_moves := False;
    if FField_moves <> nil then
    begin
      FField_moves.Clear;
      FBack_moves.Clear;
      for _i := 0 to High(Fmoves) do
      begin
        FField_moves.Add(Fmoves[_i]);
        FBack_moves.Add(Fmoves[_i]);
      end;
      if (FField_moves.ParentNode is TX3DNode) and (TX3DNode(FField_moves.ParentNode).Scene <> nil) then
        FField_moves.EventOut.Send(FBack_moves, TX3DNode(FField_moves.ParentNode).Scene.NextEventTime)
      else
        FField_moves.EventOut.Send(FBack_moves, Time);
    end;
  end;
  if FDirty_initialPosition then
  begin
    FDirty_initialPosition := False;
    if FField_initialPosition <> nil then
    begin
      FField_initialPosition.Value := FinitialPosition;
      FBack_initialPosition.Value := FinitialPosition;
      if (FField_initialPosition.ParentNode is TX3DNode) and (TX3DNode(FField_initialPosition.ParentNode).Scene <> nil) then
        FField_initialPosition.EventOut.Send(FBack_initialPosition, TX3DNode(FField_initialPosition.ParentNode).Scene.NextEventTime)
      else
        FField_initialPosition.EventOut.Send(FBack_initialPosition, Time);
    end;
  end;
  if FDirty_initialOrientation then
  begin
    FDirty_initialOrientation := False;
    if FField_initialOrientation <> nil then
    begin
      FField_initialOrientation.Value := FinitialOrientation;
      FBack_initialOrientation.Value := FinitialOrientation;
      if (FField_initialOrientation.ParentNode is TX3DNode) and (TX3DNode(FField_initialOrientation.ParentNode).Scene <> nil) then
        FField_initialOrientation.EventOut.Send(FBack_initialOrientation, TX3DNode(FField_initialOrientation.ParentNode).Scene.NextEventTime)
      else
        FField_initialOrientation.EventOut.Send(FBack_initialOrientation, Time);
    end;
  end;
  if FDirty_initialAimPoint then
  begin
    FDirty_initialAimPoint := False;
    if FField_initialAimPoint <> nil then
    begin
      FField_initialAimPoint.Value := FinitialAimPoint;
      FBack_initialAimPoint.Value := FinitialAimPoint;
      if (FField_initialAimPoint.ParentNode is TX3DNode) and (TX3DNode(FField_initialAimPoint.ParentNode).Scene <> nil) then
        FField_initialAimPoint.EventOut.Send(FBack_initialAimPoint, TX3DNode(FField_initialAimPoint.ParentNode).Scene.NextEventTime)
      else
        FField_initialAimPoint.EventOut.Send(FBack_initialAimPoint, Time);
    end;
  end;
  if FDirty_initialFieldOfView then
  begin
    FDirty_initialFieldOfView := False;
    if FField_initialFieldOfView <> nil then
    begin
      FField_initialFieldOfView.Value := FinitialFieldOfView;
      FBack_initialFieldOfView.Value := FinitialFieldOfView;
      if (FField_initialFieldOfView.ParentNode is TX3DNode) and (TX3DNode(FField_initialFieldOfView.ParentNode).Scene <> nil) then
        FField_initialFieldOfView.EventOut.Send(FBack_initialFieldOfView, TX3DNode(FField_initialFieldOfView.ParentNode).Scene.NextEventTime)
      else
        FField_initialFieldOfView.EventOut.Send(FBack_initialFieldOfView, Time);
    end;
  end;
  if FDirty_initialFStop then
  begin
    FDirty_initialFStop := False;
    if FField_initialFStop <> nil then
    begin
      FField_initialFStop.Value := FinitialFStop;
      FBack_initialFStop.Value := FinitialFStop;
      if (FField_initialFStop.ParentNode is TX3DNode) and (TX3DNode(FField_initialFStop.ParentNode).Scene <> nil) then
        FField_initialFStop.EventOut.Send(FBack_initialFStop, TX3DNode(FField_initialFStop.ParentNode).Scene.NextEventTime)
      else
        FField_initialFStop.EventOut.Send(FBack_initialFStop, Time);
    end;
  end;
  if FDirty_initialFocusDistance then
  begin
    FDirty_initialFocusDistance := False;
    if FField_initialFocusDistance <> nil then
    begin
      FField_initialFocusDistance.Value := FinitialFocusDistance;
      FBack_initialFocusDistance.Value := FinitialFocusDistance;
      if (FField_initialFocusDistance.ParentNode is TX3DNode) and (TX3DNode(FField_initialFocusDistance.ParentNode).Scene <> nil) then
        FField_initialFocusDistance.EventOut.Send(FBack_initialFocusDistance, TX3DNode(FField_initialFocusDistance.ParentNode).Scene.NextEventTime)
      else
        FField_initialFocusDistance.EventOut.Send(FBack_initialFocusDistance, Time);
    end;
  end;
  if FDirty_shotDuration then
  begin
    FDirty_shotDuration := False;
    if FEvent_shotDuration <> nil then
    begin
      FBack_shotDuration.Value := FshotDuration;
      FEvent_shotDuration.Send(FBack_shotDuration, Time);
    end;
  end;
  if FDirty_isActive then
  begin
    FDirty_isActive := False;
    if FEvent_isActive <> nil then
    begin
      FBack_isActive.Value := FisActive;
      FEvent_isActive.Send(FBack_isActive, Time);
    end;
  end;
  if FDirty_key then
  begin
    FDirty_key := False;
    if FField_key <> nil then
    begin
      FField_key.Items.Clear;
      FBack_key.Items.Clear;
      for _i := 0 to High(Fkey) do
      begin
        FField_key.Items.Add(Fkey[_i]);
        FBack_key.Items.Add(Fkey[_i]);
      end;
      if (FField_key.ParentNode is TX3DNode) and (TX3DNode(FField_key.ParentNode).Scene <> nil) then
        FField_key.EventOut.Send(FBack_key, TX3DNode(FField_key.ParentNode).Scene.NextEventTime)
      else
        FField_key.EventOut.Send(FBack_key, Time);
    end;
  end;
  if FDirty_keyValuePosition then
  begin
    FDirty_keyValuePosition := False;
    if FField_keyValuePosition <> nil then
    begin
      FField_keyValuePosition.Items.Clear;
      FBack_keyValuePosition.Items.Clear;
      for _i := 0 to High(FkeyValuePosition) do
      begin
        FField_keyValuePosition.Items.Add(FkeyValuePosition[_i]);
        FBack_keyValuePosition.Items.Add(FkeyValuePosition[_i]);
      end;
      if (FField_keyValuePosition.ParentNode is TX3DNode) and (TX3DNode(FField_keyValuePosition.ParentNode).Scene <> nil) then
        FField_keyValuePosition.EventOut.Send(FBack_keyValuePosition, TX3DNode(FField_keyValuePosition.ParentNode).Scene.NextEventTime)
      else
        FField_keyValuePosition.EventOut.Send(FBack_keyValuePosition, Time);
    end;
  end;
  if FDirty_keyValueOrientation then
  begin
    FDirty_keyValueOrientation := False;
    if FField_keyValueOrientation <> nil then
    begin
      FField_keyValueOrientation.Items.Clear;
      FBack_keyValueOrientation.Items.Clear;
      for _i := 0 to High(FkeyValueOrientation) do
      begin
        FField_keyValueOrientation.Items.Add(FkeyValueOrientation[_i]);
        FBack_keyValueOrientation.Items.Add(FkeyValueOrientation[_i]);
      end;
      if (FField_keyValueOrientation.ParentNode is TX3DNode) and (TX3DNode(FField_keyValueOrientation.ParentNode).Scene <> nil) then
        FField_keyValueOrientation.EventOut.Send(FBack_keyValueOrientation, TX3DNode(FField_keyValueOrientation.ParentNode).Scene.NextEventTime)
      else
        FField_keyValueOrientation.EventOut.Send(FBack_keyValueOrientation, Time);
    end;
  end;
end;

function TScript105Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript105Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript105Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript105Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript105Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript105Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript105Script.JsSpeechCancel;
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

function TScript105Script.JsSetTimeout(const AKind: TScript105Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript105Script.JsClearTimeout(const AId: Integer);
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

function TScript105Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript105Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript105Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript105Script.Consume(const E: String);
begin
end;

procedure TScript105Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript105Script_JsTimer;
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
      TScript105Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript105Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript105Script.GetNodeFloat(const Node: TX3DNode; const FieldName: String): Single;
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

function TScript105Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

function TScript105Script.FieldToMFNode(const Field: TX3DField): TScript105Script_MFNodeArray;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFNode then
  begin
    SetLength(Result, TMFNode(Field).Count);
    for _i := 0 to TMFNode(Field).Count - 1 do
      Result[_i] := TMFNode(Field)[_i];
  end;
end;

function TScript105Script.FieldToMFFloat(const Field: TX3DField): TScript105Script_MFFloatArray;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFFloat then
  begin
    SetLength(Result, TMFFloat(Field).Items.Count);
    for _i := 0 to TMFFloat(Field).Items.Count - 1 do
      Result[_i] := TMFFloat(Field).Items[_i];
  end;
end;

function TScript105Script.FieldToMFVec3(const Field: TX3DField): TScript105Script_MFVec3Array;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFVec3f then
  begin
    SetLength(Result, TMFVec3f(Field).Items.Count);
    for _i := 0 to TMFVec3f(Field).Items.Count - 1 do
      Result[_i] := TMFVec3f(Field).Items[_i];
  end;
end;

function TScript105Script.FieldToMFVec4(const Field: TX3DField): TScript105Script_MFVec4Array;
var
  _i: Integer;
begin
  Result := nil;
  if Field is TMFVec4f then
  begin
    SetLength(Result, TMFVec4f(Field).Items.Count);
    for _i := 0 to TMFVec4f(Field).Items.Count - 1 do
      Result[_i] := TMFVec4f(Field).Items[_i];
  end;
end;

procedure TScript105Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_moves', {$ifdef FPC}@{$endif}Set_moves);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'moves', {$ifdef FPC}@{$endif}Set_moves);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_initialPosition', {$ifdef FPC}@{$endif}Set_initialPosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialPosition', {$ifdef FPC}@{$endif}Set_initialPosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_initialOrientation', {$ifdef FPC}@{$endif}Set_initialOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialOrientation', {$ifdef FPC}@{$endif}Set_initialOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_initialAimPoint', {$ifdef FPC}@{$endif}Set_initialAimPoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialAimPoint', {$ifdef FPC}@{$endif}Set_initialAimPoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_initialFieldOfView', {$ifdef FPC}@{$endif}Set_initialFieldOfView);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialFieldOfView', {$ifdef FPC}@{$endif}Set_initialFieldOfView);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_initialFStop', {$ifdef FPC}@{$endif}Set_initialFStop);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialFStop', {$ifdef FPC}@{$endif}Set_initialFStop);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_initialFocusDistance', {$ifdef FPC}@{$endif}Set_initialFocusDistance);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialFocusDistance', {$ifdef FPC}@{$endif}Set_initialFocusDistance);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_key', {$ifdef FPC}@{$endif}Set_key);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'key', {$ifdef FPC}@{$endif}Set_key);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_keyValuePosition', {$ifdef FPC}@{$endif}Set_keyValuePosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'keyValuePosition', {$ifdef FPC}@{$endif}Set_keyValuePosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_keyValueOrientation', {$ifdef FPC}@{$endif}Set_keyValueOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'keyValueOrientation', {$ifdef FPC}@{$endif}Set_keyValueOrientation);
end;

procedure TScript105Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  i: Integer;
begin
  FScriptInitialized := True;
  FshotDuration := 0;
  FDirty_shotDuration := True;
  for i := 0 to (Length(Fmoves)) - 1 do
  begin
    FshotDuration := FshotDuration + GetNodeFloat(Fmoves[i], 'duration');
    FDirty_shotDuration := True;
  end;
  AlwaysPrint('number of contained CameraMove nodes=' + IntToStr(Length(Fmoves)) + ', shotDuration=' + FloatToStr(FshotDuration) + ' seconds', Time);
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_description(Value, Time);
end;

procedure TScript105Script.Set_description(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_description.Seconds) and (Time.PlusTicks = FLastTime_set_description.PlusTicks) then Exit;
  FLastTime_set_description := Time;
  Fdescription := (TSFString(Value)).Value;
  FDirty_description := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript105Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  Fenabled := (TSFBool(Value)).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_moves(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_moves(Value, Time);
end;

procedure TScript105Script.Set_moves(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript105Script_MFNodeArray;
begin
  if (Time.Seconds = FLastTime_set_moves.Seconds) and (Time.PlusTicks = FLastTime_set_moves.PlusTicks) then Exit;
  FLastTime_set_moves := Time;
  _arg_eventValue := FieldToMFNode(Value);
  Fmoves := _arg_eventValue;
  FDirty_moves := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_initialPosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_initialPosition(Value, Time);
end;

procedure TScript105Script.Set_initialPosition(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_initialPosition.Seconds) and (Time.PlusTicks = FLastTime_set_initialPosition.PlusTicks) then Exit;
  FLastTime_set_initialPosition := Time;
  FinitialPosition := (TSFVec3f(Value)).Value;
  FDirty_initialPosition := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_initialOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_initialOrientation(Value, Time);
end;

procedure TScript105Script.Set_initialOrientation(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_initialOrientation.Seconds) and (Time.PlusTicks = FLastTime_set_initialOrientation.PlusTicks) then Exit;
  FLastTime_set_initialOrientation := Time;
  FinitialOrientation := (TSFRotation(Value)).Value;
  FDirty_initialOrientation := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_initialAimPoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_initialAimPoint(Value, Time);
end;

procedure TScript105Script.Set_initialAimPoint(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_initialAimPoint.Seconds) and (Time.PlusTicks = FLastTime_set_initialAimPoint.PlusTicks) then Exit;
  FLastTime_set_initialAimPoint := Time;
  FinitialAimPoint := (TSFVec3f(Value)).Value;
  FDirty_initialAimPoint := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_initialFieldOfView(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_initialFieldOfView(Value, Time);
end;

procedure TScript105Script.Set_initialFieldOfView(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_initialFieldOfView.Seconds) and (Time.PlusTicks = FLastTime_set_initialFieldOfView.PlusTicks) then Exit;
  FLastTime_set_initialFieldOfView := Time;
  FinitialFieldOfView := (TSFFloat(Value)).Value;
  FDirty_initialFieldOfView := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_initialFStop(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_initialFStop(Value, Time);
end;

procedure TScript105Script.Set_initialFStop(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_initialFStop.Seconds) and (Time.PlusTicks = FLastTime_set_initialFStop.PlusTicks) then Exit;
  FLastTime_set_initialFStop := Time;
  FinitialFStop := (TSFFloat(Value)).Value;
  FDirty_initialFStop := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_initialFocusDistance(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_initialFocusDistance(Value, Time);
end;

procedure TScript105Script.Set_initialFocusDistance(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_initialFocusDistance.Seconds) and (Time.PlusTicks = FLastTime_set_initialFocusDistance.PlusTicks) then Exit;
  FLastTime_set_initialFocusDistance := Time;
  FinitialFocusDistance := (TSFFloat(Value)).Value;
  FDirty_initialFocusDistance := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_key(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_key(Value, Time);
end;

procedure TScript105Script.Set_key(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript105Script_MFFloatArray;
begin
  if (Time.Seconds = FLastTime_set_key.Seconds) and (Time.PlusTicks = FLastTime_set_key.PlusTicks) then Exit;
  FLastTime_set_key := Time;
  _arg_eventValue := FieldToMFFloat(Value);
  Fkey := _arg_eventValue;
  FDirty_key := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_keyValuePosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_keyValuePosition(Value, Time);
end;

procedure TScript105Script.Set_keyValuePosition(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript105Script_MFVec3Array;
begin
  if (Time.Seconds = FLastTime_set_keyValuePosition.Seconds) and (Time.PlusTicks = FLastTime_set_keyValuePosition.PlusTicks) then Exit;
  FLastTime_set_keyValuePosition := Time;
  _arg_eventValue := FieldToMFVec3(Value);
  FkeyValuePosition := _arg_eventValue;
  FDirty_keyValuePosition := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.OnNotif_set_keyValueOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_keyValueOrientation(Value, Time);
end;

procedure TScript105Script.Set_keyValueOrientation(Value: TX3DField; const Time: TX3DTime);
var
  _arg_eventValue: TScript105Script_MFVec4Array;
begin
  if (Time.Seconds = FLastTime_set_keyValueOrientation.Seconds) and (Time.PlusTicks = FLastTime_set_keyValueOrientation.PlusTicks) then Exit;
  FLastTime_set_keyValueOrientation := Time;
  _arg_eventValue := FieldToMFVec4(Value);
  FkeyValueOrientation := _arg_eventValue;
  FDirty_keyValueOrientation := True;
  FlushOutputs(Time);
end;

procedure TScript105Script.TracePrint(const outputValue: Single; const Time: TX3DTime);
begin
  if FtraceEnabled then
    AlwaysPrint(FloatToStr(outputValue), Time);
end;

procedure TScript105Script.AlwaysPrint(const outputValue: String; const Time: TX3DTime);
var
  outputString: String;
begin
  outputString := outputValue;
  if Length(Fdescription) > 0 then
  begin
    WriteLn('[CameraShot: ' + Fdescription + '] ' + outputString + #10);
  end
  else
  begin
    WriteLn('[CameraShot] ' + outputString + #10);
  end;
end;

constructor TScript136Script.Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_enabled: TSFBool = nil; const AField_duration: TSFFloat = nil; const AField_goalPosition: TSFVec3f = nil; const AField_goalOrientation: TSFRotation = nil; const AField_tracking: TSFBool = nil; const AField_goalAimPoint: TSFVec3f = nil; const AField_goalFieldOfView: TSFFloat = nil; const AField_goalFStop: TSFFloat = nil; const AField_goalFocusDistance: TSFFloat = nil; const AEvent_isActive: TX3DEvent = nil; const AField_traceEnabled: TSFBool = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fdescription := '';
  FField_description := nil;
  FBack_description := TSFString.Create(nil, False, 'description', '');
  FDirty_description := False;
  Fenabled := False;
  FField_enabled := nil;
  FBack_enabled := TSFBool.Create(nil, False, 'enabled', False);
  FDirty_enabled := False;
  Fduration := 0.0;
  FField_duration := nil;
  FBack_duration := TSFFloat.Create(nil, False, 'duration', 0.0);
  FDirty_duration := False;
  FgoalPosition := Vector3(0, 0, 0);
  FField_goalPosition := nil;
  FBack_goalPosition := TSFVec3f.Create(nil, False, 'goalPosition', Vector3(0, 0, 0));
  FDirty_goalPosition := False;
  FgoalOrientation := Vector4(0, 0, 1, 0);
  FField_goalOrientation := nil;
  FBack_goalOrientation := TSFRotation.Create(nil, False, 'goalOrientation', Vector4(0, 0, 1, 0));
  FDirty_goalOrientation := False;
  Ftracking := False;
  FField_tracking := nil;
  FBack_tracking := TSFBool.Create(nil, False, 'tracking', False);
  FDirty_tracking := False;
  FgoalAimPoint := Vector3(0, 0, 0);
  FField_goalAimPoint := nil;
  FBack_goalAimPoint := TSFVec3f.Create(nil, False, 'goalAimPoint', Vector3(0, 0, 0));
  FDirty_goalAimPoint := False;
  FgoalFieldOfView := 0.0;
  FField_goalFieldOfView := nil;
  FBack_goalFieldOfView := TSFFloat.Create(nil, False, 'goalFieldOfView', 0.0);
  FDirty_goalFieldOfView := False;
  FgoalFStop := 0.0;
  FField_goalFStop := nil;
  FBack_goalFStop := TSFFloat.Create(nil, False, 'goalFStop', 0.0);
  FDirty_goalFStop := False;
  FgoalFocusDistance := 0.0;
  FField_goalFocusDistance := nil;
  FBack_goalFocusDistance := TSFFloat.Create(nil, False, 'goalFocusDistance', 0.0);
  FDirty_goalFocusDistance := False;
  FisActive := False;
  FEvent_isActive := nil;
  FBack_isActive := TSFBool.Create(nil, False, 'isActive', False);
  FDirty_isActive := False;
  FtraceEnabled := False;
  FLastTime_set_goalAimPoint := TX3DTime.Oldest;
  FLastTime_set_description := TX3DTime.Oldest;
  FLastTime_set_enabled := TX3DTime.Oldest;
  FLastTime_set_duration := TX3DTime.Oldest;
  FLastTime_set_goalPosition := TX3DTime.Oldest;
  FLastTime_set_goalOrientation := TX3DTime.Oldest;
  FLastTime_set_tracking := TX3DTime.Oldest;
  FLastTime_set_goalFieldOfView := TX3DTime.Oldest;
  FLastTime_set_goalFStop := TX3DTime.Oldest;
  FLastTime_set_goalFocusDistance := TX3DTime.Oldest;
  FField_description := AField_description;
  if AField_description <> nil then Fdescription := AField_description.Value;
  FField_enabled := AField_enabled;
  if AField_enabled <> nil then Fenabled := AField_enabled.Value;
  FField_duration := AField_duration;
  if AField_duration <> nil then Fduration := AField_duration.Value;
  FField_goalPosition := AField_goalPosition;
  if AField_goalPosition <> nil then FgoalPosition := AField_goalPosition.Value;
  FField_goalOrientation := AField_goalOrientation;
  if AField_goalOrientation <> nil then FgoalOrientation := AField_goalOrientation.Value;
  FField_tracking := AField_tracking;
  if AField_tracking <> nil then Ftracking := AField_tracking.Value;
  FField_goalAimPoint := AField_goalAimPoint;
  if AField_goalAimPoint <> nil then FgoalAimPoint := AField_goalAimPoint.Value;
  FField_goalFieldOfView := AField_goalFieldOfView;
  if AField_goalFieldOfView <> nil then FgoalFieldOfView := AField_goalFieldOfView.Value;
  FField_goalFStop := AField_goalFStop;
  if AField_goalFStop <> nil then FgoalFStop := AField_goalFStop.Value;
  FField_goalFocusDistance := AField_goalFocusDistance;
  if AField_goalFocusDistance <> nil then FgoalFocusDistance := AField_goalFocusDistance.Value;
  FEvent_isActive := AEvent_isActive;
  if AField_traceEnabled <> nil then FtraceEnabled := AField_traceEnabled.Value;
  if FField_goalAimPoint <> nil then
    FField_goalAimPoint.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_goalAimPoint);
  if FField_description <> nil then
    FField_description.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
  if FField_enabled <> nil then
    FField_enabled.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
  if FField_duration <> nil then
    FField_duration.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_duration);
  if FField_goalPosition <> nil then
    FField_goalPosition.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_goalPosition);
  if FField_goalOrientation <> nil then
    FField_goalOrientation.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_goalOrientation);
  if FField_tracking <> nil then
    FField_tracking.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_tracking);
  if FField_goalFieldOfView <> nil then
    FField_goalFieldOfView.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_goalFieldOfView);
  if FField_goalFStop <> nil then
    FField_goalFStop.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_goalFStop);
  if FField_goalFocusDistance <> nil then
    FField_goalFocusDistance.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_goalFocusDistance);
end;

class function TScript136Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript136Script;
begin
  Result := TScript136Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('description') as TSFString, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('duration') as TSFFloat, AScriptNode.FieldOrEvent('goalPosition') as TSFVec3f, AScriptNode.FieldOrEvent('goalOrientation') as TSFRotation, AScriptNode.FieldOrEvent('tracking') as TSFBool, AScriptNode.FieldOrEvent('goalAimPoint') as TSFVec3f, AScriptNode.FieldOrEvent('goalFieldOfView') as TSFFloat, AScriptNode.FieldOrEvent('goalFStop') as TSFFloat, AScriptNode.FieldOrEvent('goalFocusDistance') as TSFFloat, AScriptNode.AnyEvent('isActive'), AScriptNode.FieldOrEvent('traceEnabled') as TSFBool);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript136Script.Destroy;
begin
  FreeAndNil(FBack_description);
  FreeAndNil(FBack_enabled);
  FreeAndNil(FBack_duration);
  FreeAndNil(FBack_goalPosition);
  FreeAndNil(FBack_goalOrientation);
  FreeAndNil(FBack_tracking);
  FreeAndNil(FBack_goalAimPoint);
  FreeAndNil(FBack_goalFieldOfView);
  FreeAndNil(FBack_goalFStop);
  FreeAndNil(FBack_goalFocusDistance);
  FreeAndNil(FBack_isActive);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript136Script.Detach;
begin
  FScriptNode := nil;
  if FField_goalAimPoint <> nil then
  begin
    FField_goalAimPoint.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_goalAimPoint);
    FField_goalAimPoint := nil;
  end;
  if FField_description <> nil then
  begin
    FField_description.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
    FField_description := nil;
  end;
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
  if FField_duration <> nil then
  begin
    FField_duration.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_duration);
    FField_duration := nil;
  end;
  if FField_goalPosition <> nil then
  begin
    FField_goalPosition.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_goalPosition);
    FField_goalPosition := nil;
  end;
  if FField_goalOrientation <> nil then
  begin
    FField_goalOrientation.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_goalOrientation);
    FField_goalOrientation := nil;
  end;
  if FField_tracking <> nil then
  begin
    FField_tracking.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_tracking);
    FField_tracking := nil;
  end;
  if FField_goalFieldOfView <> nil then
  begin
    FField_goalFieldOfView.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_goalFieldOfView);
    FField_goalFieldOfView := nil;
  end;
  if FField_goalFStop <> nil then
  begin
    FField_goalFStop.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_goalFStop);
    FField_goalFStop := nil;
  end;
  if FField_goalFocusDistance <> nil then
  begin
    FField_goalFocusDistance.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_goalFocusDistance);
    FField_goalFocusDistance := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript136Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_description then
  begin
    FDirty_description := False;
    if FField_description <> nil then
    begin
      FField_description.Value := Fdescription;
      FBack_description.Value := Fdescription;
      if (FField_description.ParentNode is TX3DNode) and (TX3DNode(FField_description.ParentNode).Scene <> nil) then
        FField_description.EventOut.Send(FBack_description, TX3DNode(FField_description.ParentNode).Scene.NextEventTime)
      else
        FField_description.EventOut.Send(FBack_description, Time);
    end;
  end;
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
  if FDirty_duration then
  begin
    FDirty_duration := False;
    if FField_duration <> nil then
    begin
      FField_duration.Value := Fduration;
      FBack_duration.Value := Fduration;
      if (FField_duration.ParentNode is TX3DNode) and (TX3DNode(FField_duration.ParentNode).Scene <> nil) then
        FField_duration.EventOut.Send(FBack_duration, TX3DNode(FField_duration.ParentNode).Scene.NextEventTime)
      else
        FField_duration.EventOut.Send(FBack_duration, Time);
    end;
  end;
  if FDirty_goalPosition then
  begin
    FDirty_goalPosition := False;
    if FField_goalPosition <> nil then
    begin
      FField_goalPosition.Value := FgoalPosition;
      FBack_goalPosition.Value := FgoalPosition;
      if (FField_goalPosition.ParentNode is TX3DNode) and (TX3DNode(FField_goalPosition.ParentNode).Scene <> nil) then
        FField_goalPosition.EventOut.Send(FBack_goalPosition, TX3DNode(FField_goalPosition.ParentNode).Scene.NextEventTime)
      else
        FField_goalPosition.EventOut.Send(FBack_goalPosition, Time);
    end;
  end;
  if FDirty_goalOrientation then
  begin
    FDirty_goalOrientation := False;
    if FField_goalOrientation <> nil then
    begin
      FField_goalOrientation.Value := FgoalOrientation;
      FBack_goalOrientation.Value := FgoalOrientation;
      if (FField_goalOrientation.ParentNode is TX3DNode) and (TX3DNode(FField_goalOrientation.ParentNode).Scene <> nil) then
        FField_goalOrientation.EventOut.Send(FBack_goalOrientation, TX3DNode(FField_goalOrientation.ParentNode).Scene.NextEventTime)
      else
        FField_goalOrientation.EventOut.Send(FBack_goalOrientation, Time);
    end;
  end;
  if FDirty_tracking then
  begin
    FDirty_tracking := False;
    if FField_tracking <> nil then
    begin
      FField_tracking.Value := Ftracking;
      FBack_tracking.Value := Ftracking;
      if (FField_tracking.ParentNode is TX3DNode) and (TX3DNode(FField_tracking.ParentNode).Scene <> nil) then
        FField_tracking.EventOut.Send(FBack_tracking, TX3DNode(FField_tracking.ParentNode).Scene.NextEventTime)
      else
        FField_tracking.EventOut.Send(FBack_tracking, Time);
    end;
  end;
  if FDirty_goalAimPoint then
  begin
    FDirty_goalAimPoint := False;
    if FField_goalAimPoint <> nil then
    begin
      FField_goalAimPoint.Value := FgoalAimPoint;
      FBack_goalAimPoint.Value := FgoalAimPoint;
      if (FField_goalAimPoint.ParentNode is TX3DNode) and (TX3DNode(FField_goalAimPoint.ParentNode).Scene <> nil) then
        FField_goalAimPoint.EventOut.Send(FBack_goalAimPoint, TX3DNode(FField_goalAimPoint.ParentNode).Scene.NextEventTime)
      else
        FField_goalAimPoint.EventOut.Send(FBack_goalAimPoint, Time);
    end;
  end;
  if FDirty_goalFieldOfView then
  begin
    FDirty_goalFieldOfView := False;
    if FField_goalFieldOfView <> nil then
    begin
      FField_goalFieldOfView.Value := FgoalFieldOfView;
      FBack_goalFieldOfView.Value := FgoalFieldOfView;
      if (FField_goalFieldOfView.ParentNode is TX3DNode) and (TX3DNode(FField_goalFieldOfView.ParentNode).Scene <> nil) then
        FField_goalFieldOfView.EventOut.Send(FBack_goalFieldOfView, TX3DNode(FField_goalFieldOfView.ParentNode).Scene.NextEventTime)
      else
        FField_goalFieldOfView.EventOut.Send(FBack_goalFieldOfView, Time);
    end;
  end;
  if FDirty_goalFStop then
  begin
    FDirty_goalFStop := False;
    if FField_goalFStop <> nil then
    begin
      FField_goalFStop.Value := FgoalFStop;
      FBack_goalFStop.Value := FgoalFStop;
      if (FField_goalFStop.ParentNode is TX3DNode) and (TX3DNode(FField_goalFStop.ParentNode).Scene <> nil) then
        FField_goalFStop.EventOut.Send(FBack_goalFStop, TX3DNode(FField_goalFStop.ParentNode).Scene.NextEventTime)
      else
        FField_goalFStop.EventOut.Send(FBack_goalFStop, Time);
    end;
  end;
  if FDirty_goalFocusDistance then
  begin
    FDirty_goalFocusDistance := False;
    if FField_goalFocusDistance <> nil then
    begin
      FField_goalFocusDistance.Value := FgoalFocusDistance;
      FBack_goalFocusDistance.Value := FgoalFocusDistance;
      if (FField_goalFocusDistance.ParentNode is TX3DNode) and (TX3DNode(FField_goalFocusDistance.ParentNode).Scene <> nil) then
        FField_goalFocusDistance.EventOut.Send(FBack_goalFocusDistance, TX3DNode(FField_goalFocusDistance.ParentNode).Scene.NextEventTime)
      else
        FField_goalFocusDistance.EventOut.Send(FBack_goalFocusDistance, Time);
    end;
  end;
  if FDirty_isActive then
  begin
    FDirty_isActive := False;
    if FEvent_isActive <> nil then
    begin
      FBack_isActive.Value := FisActive;
      FEvent_isActive.Send(FBack_isActive, Time);
    end;
  end;
end;

function TScript136Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript136Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript136Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript136Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript136Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript136Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript136Script.JsSpeechCancel;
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

function TScript136Script.JsSetTimeout(const AKind: TScript136Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript136Script.JsClearTimeout(const AId: Integer);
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

function TScript136Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript136Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript136Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript136Script.Consume(const E: String);
begin
end;

procedure TScript136Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript136Script_JsTimer;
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
      TScript136Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript136Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript136Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript136Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_goalAimPoint', {$ifdef FPC}@{$endif}Set_goalAimPoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'goalAimPoint', {$ifdef FPC}@{$endif}Set_goalAimPoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_duration', {$ifdef FPC}@{$endif}Set_duration);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'duration', {$ifdef FPC}@{$endif}Set_duration);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_goalPosition', {$ifdef FPC}@{$endif}Set_goalPosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'goalPosition', {$ifdef FPC}@{$endif}Set_goalPosition);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_goalOrientation', {$ifdef FPC}@{$endif}Set_goalOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'goalOrientation', {$ifdef FPC}@{$endif}Set_goalOrientation);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_tracking', {$ifdef FPC}@{$endif}Set_tracking);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'tracking', {$ifdef FPC}@{$endif}Set_tracking);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_goalFieldOfView', {$ifdef FPC}@{$endif}Set_goalFieldOfView);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'goalFieldOfView', {$ifdef FPC}@{$endif}Set_goalFieldOfView);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_goalFStop', {$ifdef FPC}@{$endif}Set_goalFStop);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'goalFStop', {$ifdef FPC}@{$endif}Set_goalFStop);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_goalFocusDistance', {$ifdef FPC}@{$endif}Set_goalFocusDistance);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'goalFocusDistance', {$ifdef FPC}@{$endif}Set_goalFocusDistance);
end;

procedure TScript136Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  AlwaysPrint('initialize goalPosition=' + FgoalPosition.ToString + ', goalOrientation=' + FgoalOrientation.ToString + ', goalAimPoint=' + FgoalAimPoint.ToString, Time);
  if Fduration < 0 then
  begin
    AlwaysPrint('error: negative duration=' + FloatToStr(Fduration) + ', reset to 0 and ignored', Time);
    Fduration := 0;
    FDirty_duration := True;
  end
  else if Fduration = 0 then
  begin
    AlwaysPrint('warning: duration=0, nothing to do!', Time);
  end;
  TracePrint('... initialize complete', Time);
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_goalAimPoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_goalAimPoint(Value, Time);
end;

procedure TScript136Script.Set_goalAimPoint(Value: TX3DField; const Time: TX3DTime);
var
  goalAimPoint_changed: TVector3;
begin
  if (Time.Seconds = FLastTime_set_goalAimPoint.Seconds) and (Time.PlusTicks = FLastTime_set_goalAimPoint.PlusTicks) then Exit;
  FLastTime_set_goalAimPoint := Time;
  goalAimPoint_changed := (TSFVec3f(Value)).Value;
  TracePrint('goalAimPoint=' + FgoalAimPoint.ToString, Time);
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_description(Value, Time);
end;

procedure TScript136Script.Set_description(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_description.Seconds) and (Time.PlusTicks = FLastTime_set_description.PlusTicks) then Exit;
  FLastTime_set_description := Time;
  Fdescription := (TSFString(Value)).Value;
  FDirty_description := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript136Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  Fenabled := (TSFBool(Value)).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_duration(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_duration(Value, Time);
end;

procedure TScript136Script.Set_duration(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_duration.Seconds) and (Time.PlusTicks = FLastTime_set_duration.PlusTicks) then Exit;
  FLastTime_set_duration := Time;
  Fduration := (TSFFloat(Value)).Value;
  FDirty_duration := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_goalPosition(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_goalPosition(Value, Time);
end;

procedure TScript136Script.Set_goalPosition(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_goalPosition.Seconds) and (Time.PlusTicks = FLastTime_set_goalPosition.PlusTicks) then Exit;
  FLastTime_set_goalPosition := Time;
  FgoalPosition := (TSFVec3f(Value)).Value;
  FDirty_goalPosition := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_goalOrientation(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_goalOrientation(Value, Time);
end;

procedure TScript136Script.Set_goalOrientation(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_goalOrientation.Seconds) and (Time.PlusTicks = FLastTime_set_goalOrientation.PlusTicks) then Exit;
  FLastTime_set_goalOrientation := Time;
  FgoalOrientation := (TSFRotation(Value)).Value;
  FDirty_goalOrientation := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_tracking(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_tracking(Value, Time);
end;

procedure TScript136Script.Set_tracking(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_tracking.Seconds) and (Time.PlusTicks = FLastTime_set_tracking.PlusTicks) then Exit;
  FLastTime_set_tracking := Time;
  Ftracking := (TSFBool(Value)).Value;
  FDirty_tracking := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_goalFieldOfView(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_goalFieldOfView(Value, Time);
end;

procedure TScript136Script.Set_goalFieldOfView(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_goalFieldOfView.Seconds) and (Time.PlusTicks = FLastTime_set_goalFieldOfView.PlusTicks) then Exit;
  FLastTime_set_goalFieldOfView := Time;
  FgoalFieldOfView := (TSFFloat(Value)).Value;
  FDirty_goalFieldOfView := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_goalFStop(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_goalFStop(Value, Time);
end;

procedure TScript136Script.Set_goalFStop(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_goalFStop.Seconds) and (Time.PlusTicks = FLastTime_set_goalFStop.PlusTicks) then Exit;
  FLastTime_set_goalFStop := Time;
  FgoalFStop := (TSFFloat(Value)).Value;
  FDirty_goalFStop := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.OnNotif_set_goalFocusDistance(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_goalFocusDistance(Value, Time);
end;

procedure TScript136Script.Set_goalFocusDistance(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_goalFocusDistance.Seconds) and (Time.PlusTicks = FLastTime_set_goalFocusDistance.PlusTicks) then Exit;
  FLastTime_set_goalFocusDistance := Time;
  FgoalFocusDistance := (TSFFloat(Value)).Value;
  FDirty_goalFocusDistance := True;
  FlushOutputs(Time);
end;

procedure TScript136Script.TracePrint(const outputValue: String; const Time: TX3DTime);
begin
  if FtraceEnabled then
    AlwaysPrint(outputValue, Time);
end;

procedure TScript136Script.AlwaysPrint(const outputValue: String; const Time: TX3DTime);
var
  outputString: String;
begin
  outputString := outputValue;
  if Length(Fdescription) > 0 then
  begin
    WriteLn('[CameraMovement: ' + Fdescription + '] ' + outputString + #10);
  end
  else
  begin
    WriteLn('[CameraMovement] ' + outputString + #10);
  end;
end;

constructor TScript163Script.Create(const AHandlerPrefix: String; const AField_description: TSFString = nil; const AField_enabled: TSFBool = nil; const AField_frameRate: TSFFloat = nil; const AField_frameSize: TSFVec2f = nil; const AField_pixelAspectRatio: TSFFloat = nil; const AEvent_progress: TX3DEvent = nil; const AEvent_renderCompleteTime: TX3DEvent = nil; const AField_movieFormat: TMFString = nil; const AField_imageFormat: TMFString = nil; const AField_traceEnabled: TSFBool = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fdescription := '';
  FField_description := nil;
  FBack_description := TSFString.Create(nil, False, 'description', '');
  FDirty_description := False;
  Fenabled := False;
  FField_enabled := nil;
  FBack_enabled := TSFBool.Create(nil, False, 'enabled', False);
  FDirty_enabled := False;
  FframeRate := 0.0;
  FField_frameRate := nil;
  FBack_frameRate := TSFFloat.Create(nil, False, 'frameRate', 0.0);
  FDirty_frameRate := False;
  FframeSize := Vector2(0, 0);
  FField_frameSize := nil;
  FBack_frameSize := TSFVec2f.Create(nil, False, 'frameSize', Vector2(0, 0));
  FDirty_frameSize := False;
  FpixelAspectRatio := 0.0;
  FField_pixelAspectRatio := nil;
  FBack_pixelAspectRatio := TSFFloat.Create(nil, False, 'pixelAspectRatio', 0.0);
  FDirty_pixelAspectRatio := False;
  Fprogress := 0.0;
  FEvent_progress := nil;
  FBack_progress := TSFFloat.Create(nil, False, 'progress', 0.0);
  FDirty_progress := False;
  FrenderCompleteTime := 0.0;
  FEvent_renderCompleteTime := nil;
  FBack_renderCompleteTime := TSFTime.Create(nil, False, 'renderCompleteTime', 0.0);
  FDirty_renderCompleteTime := False;
  FmovieFormat := nil;
  FimageFormat := nil;
  FtraceEnabled := False;
  FLastTime_set_description := TX3DTime.Oldest;
  FLastTime_set_enabled := TX3DTime.Oldest;
  FLastTime_set_frameRate := TX3DTime.Oldest;
  FLastTime_set_frameSize := TX3DTime.Oldest;
  FLastTime_set_pixelAspectRatio := TX3DTime.Oldest;
  FField_description := AField_description;
  if AField_description <> nil then Fdescription := AField_description.Value;
  FField_enabled := AField_enabled;
  if AField_enabled <> nil then Fenabled := AField_enabled.Value;
  FField_frameRate := AField_frameRate;
  if AField_frameRate <> nil then FframeRate := AField_frameRate.Value;
  FField_frameSize := AField_frameSize;
  if AField_frameSize <> nil then FframeSize := AField_frameSize.Value;
  FField_pixelAspectRatio := AField_pixelAspectRatio;
  if AField_pixelAspectRatio <> nil then FpixelAspectRatio := AField_pixelAspectRatio.Value;
  FEvent_progress := AEvent_progress;
  FEvent_renderCompleteTime := AEvent_renderCompleteTime;
  if AField_movieFormat <> nil then
  begin
    SetLength(FmovieFormat, AField_movieFormat.Items.Count);
    for _i := 0 to AField_movieFormat.Items.Count - 1 do
      FmovieFormat[_i] := AField_movieFormat.Items[_i];
  end;
  if AField_imageFormat <> nil then
  begin
    SetLength(FimageFormat, AField_imageFormat.Items.Count);
    for _i := 0 to AField_imageFormat.Items.Count - 1 do
      FimageFormat[_i] := AField_imageFormat.Items[_i];
  end;
  if AField_traceEnabled <> nil then FtraceEnabled := AField_traceEnabled.Value;
  if FField_description <> nil then
    FField_description.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
  if FField_enabled <> nil then
    FField_enabled.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
  if FField_frameRate <> nil then
    FField_frameRate.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_frameRate);
  if FField_frameSize <> nil then
    FField_frameSize.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_frameSize);
  if FField_pixelAspectRatio <> nil then
    FField_pixelAspectRatio.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_pixelAspectRatio);
end;

class function TScript163Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript163Script;
begin
  Result := TScript163Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('description') as TSFString, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('frameRate') as TSFFloat, AScriptNode.FieldOrEvent('frameSize') as TSFVec2f, AScriptNode.FieldOrEvent('pixelAspectRatio') as TSFFloat, AScriptNode.AnyEvent('progress'), AScriptNode.AnyEvent('renderCompleteTime'), AScriptNode.FieldOrEvent('movieFormat') as TMFString, AScriptNode.FieldOrEvent('imageFormat') as TMFString, AScriptNode.FieldOrEvent('traceEnabled') as TSFBool);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript163Script.Destroy;
begin
  FreeAndNil(FBack_description);
  FreeAndNil(FBack_enabled);
  FreeAndNil(FBack_frameRate);
  FreeAndNil(FBack_frameSize);
  FreeAndNil(FBack_pixelAspectRatio);
  FreeAndNil(FBack_progress);
  FreeAndNil(FBack_renderCompleteTime);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript163Script.Detach;
begin
  FScriptNode := nil;
  if FField_description <> nil then
  begin
    FField_description.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_description);
    FField_description := nil;
  end;
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
  if FField_frameRate <> nil then
  begin
    FField_frameRate.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_frameRate);
    FField_frameRate := nil;
  end;
  if FField_frameSize <> nil then
  begin
    FField_frameSize.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_frameSize);
    FField_frameSize := nil;
  end;
  if FField_pixelAspectRatio <> nil then
  begin
    FField_pixelAspectRatio.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_pixelAspectRatio);
    FField_pixelAspectRatio := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript163Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_description then
  begin
    FDirty_description := False;
    if FField_description <> nil then
    begin
      FField_description.Value := Fdescription;
      FBack_description.Value := Fdescription;
      if (FField_description.ParentNode is TX3DNode) and (TX3DNode(FField_description.ParentNode).Scene <> nil) then
        FField_description.EventOut.Send(FBack_description, TX3DNode(FField_description.ParentNode).Scene.NextEventTime)
      else
        FField_description.EventOut.Send(FBack_description, Time);
    end;
  end;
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
  if FDirty_frameRate then
  begin
    FDirty_frameRate := False;
    if FField_frameRate <> nil then
    begin
      FField_frameRate.Value := FframeRate;
      FBack_frameRate.Value := FframeRate;
      if (FField_frameRate.ParentNode is TX3DNode) and (TX3DNode(FField_frameRate.ParentNode).Scene <> nil) then
        FField_frameRate.EventOut.Send(FBack_frameRate, TX3DNode(FField_frameRate.ParentNode).Scene.NextEventTime)
      else
        FField_frameRate.EventOut.Send(FBack_frameRate, Time);
    end;
  end;
  if FDirty_frameSize then
  begin
    FDirty_frameSize := False;
    if FField_frameSize <> nil then
    begin
      FField_frameSize.Value := FframeSize;
      FBack_frameSize.Value := FframeSize;
      if (FField_frameSize.ParentNode is TX3DNode) and (TX3DNode(FField_frameSize.ParentNode).Scene <> nil) then
        FField_frameSize.EventOut.Send(FBack_frameSize, TX3DNode(FField_frameSize.ParentNode).Scene.NextEventTime)
      else
        FField_frameSize.EventOut.Send(FBack_frameSize, Time);
    end;
  end;
  if FDirty_pixelAspectRatio then
  begin
    FDirty_pixelAspectRatio := False;
    if FField_pixelAspectRatio <> nil then
    begin
      FField_pixelAspectRatio.Value := FpixelAspectRatio;
      FBack_pixelAspectRatio.Value := FpixelAspectRatio;
      if (FField_pixelAspectRatio.ParentNode is TX3DNode) and (TX3DNode(FField_pixelAspectRatio.ParentNode).Scene <> nil) then
        FField_pixelAspectRatio.EventOut.Send(FBack_pixelAspectRatio, TX3DNode(FField_pixelAspectRatio.ParentNode).Scene.NextEventTime)
      else
        FField_pixelAspectRatio.EventOut.Send(FBack_pixelAspectRatio, Time);
    end;
  end;
  if FDirty_progress then
  begin
    FDirty_progress := False;
    if FEvent_progress <> nil then
    begin
      FBack_progress.Value := Fprogress;
      FEvent_progress.Send(FBack_progress, Time);
    end;
  end;
  if FDirty_renderCompleteTime then
  begin
    FDirty_renderCompleteTime := False;
    if FEvent_renderCompleteTime <> nil then
    begin
      FBack_renderCompleteTime.Value := FrenderCompleteTime;
      FEvent_renderCompleteTime.Send(FBack_renderCompleteTime, Time);
    end;
  end;
end;

function TScript163Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript163Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript163Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript163Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript163Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript163Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript163Script.JsSpeechCancel;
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

function TScript163Script.JsSetTimeout(const AKind: TScript163Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript163Script.JsClearTimeout(const AId: Integer);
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

function TScript163Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript163Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript163Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript163Script.Consume(const E: String);
begin
end;

procedure TScript163Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript163Script_JsTimer;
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
      TScript163Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript163Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript163Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'description', {$ifdef FPC}@{$endif}Set_description);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_frameRate', {$ifdef FPC}@{$endif}Set_frameRate);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'frameRate', {$ifdef FPC}@{$endif}Set_frameRate);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_frameSize', {$ifdef FPC}@{$endif}Set_frameSize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'frameSize', {$ifdef FPC}@{$endif}Set_frameSize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_pixelAspectRatio', {$ifdef FPC}@{$endif}Set_pixelAspectRatio);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'pixelAspectRatio', {$ifdef FPC}@{$endif}Set_pixelAspectRatio);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startTime', {$ifdef FPC}@{$endif}Set_startTime);
end;

procedure TScript163Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  TracePrint('... initialize complete', Time);
  FlushOutputs(Time);
end;

procedure TScript163Script.OnNotif_set_description(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_description(Value, Time);
end;

procedure TScript163Script.Set_description(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_description.Seconds) and (Time.PlusTicks = FLastTime_set_description.PlusTicks) then Exit;
  FLastTime_set_description := Time;
  Fdescription := (TSFString(Value)).Value;
  FDirty_description := True;
  FlushOutputs(Time);
end;

procedure TScript163Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript163Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  Fenabled := (TSFBool(Value)).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript163Script.OnNotif_set_frameRate(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_frameRate(Value, Time);
end;

procedure TScript163Script.Set_frameRate(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_frameRate.Seconds) and (Time.PlusTicks = FLastTime_set_frameRate.PlusTicks) then Exit;
  FLastTime_set_frameRate := Time;
  FframeRate := (TSFFloat(Value)).Value;
  FDirty_frameRate := True;
  FlushOutputs(Time);
end;

procedure TScript163Script.OnNotif_set_frameSize(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_frameSize(Value, Time);
end;

procedure TScript163Script.Set_frameSize(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_frameSize.Seconds) and (Time.PlusTicks = FLastTime_set_frameSize.PlusTicks) then Exit;
  FLastTime_set_frameSize := Time;
  FframeSize := (TSFVec2f(Value)).Value;
  FDirty_frameSize := True;
  FlushOutputs(Time);
end;

procedure TScript163Script.OnNotif_set_pixelAspectRatio(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_pixelAspectRatio(Value, Time);
end;

procedure TScript163Script.Set_pixelAspectRatio(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_pixelAspectRatio.Seconds) and (Time.PlusTicks = FLastTime_set_pixelAspectRatio.PlusTicks) then Exit;
  FLastTime_set_pixelAspectRatio := Time;
  FpixelAspectRatio := (TSFFloat(Value)).Value;
  FDirty_pixelAspectRatio := True;
  FlushOutputs(Time);
end;

procedure TScript163Script.Set_startTime(Value: TX3DField; const Time: TX3DTime);
begin
  FlushOutputs(Time);
end;

procedure TScript163Script.TracePrint(const outputValue: String; const Time: TX3DTime);
begin
  if FtraceEnabled then
    AlwaysPrint(outputValue, Time);
end;

procedure TScript163Script.AlwaysPrint(const outputValue: String; const Time: TX3DTime);
var
  outputString: String;
begin
  outputString := outputValue;
  if Length(Fdescription) > 0 then
  begin
    WriteLn('[OfflineRender: ' + Fdescription + '] ' + outputString + #10);
  end
  else
  begin
    WriteLn('[OfflineRender] ' + outputString + #10);
  end;
end;

procedure TCameraPrototypesScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script46_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript46List);
    Prefix := 'Script46_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction' + LineEnding +
      'set_bind=' + Prefix + 'set_bind' + LineEnding +
      'set_description=' + Prefix + 'set_description' + LineEnding +
      'description=' + Prefix + 'description' + LineEnding +
      'set_position=' + Prefix + 'set_position' + LineEnding +
      'position=' + Prefix + 'position' + LineEnding +
      'set_orientation=' + Prefix + 'set_orientation' + LineEnding +
      'orientation=' + Prefix + 'orientation' + LineEnding +
      'set_fieldOfView=' + Prefix + 'set_fieldOfView' + LineEnding +
      'fieldOfView=' + Prefix + 'fieldOfView' + LineEnding +
      'set_nearClipPlane=' + Prefix + 'set_nearClipPlane' + LineEnding +
      'nearClipPlane=' + Prefix + 'nearClipPlane' + LineEnding +
      'set_farClipPlane=' + Prefix + 'set_farClipPlane' + LineEnding +
      'farClipPlane=' + Prefix + 'farClipPlane' + LineEnding +
      'set_shots=' + Prefix + 'set_shots' + LineEnding +
      'shots=' + Prefix + 'shots' + LineEnding +
      'set_filterColor=' + Prefix + 'set_filterColor' + LineEnding +
      'filterColor=' + Prefix + 'filterColor' + LineEnding +
      'set_filterTransparency=' + Prefix + 'set_filterTransparency' + LineEnding +
      'filterTransparency=' + Prefix + 'filterTransparency' + LineEnding +
      'set_upVector=' + Prefix + 'set_upVector' + LineEnding +
      'upVector=' + Prefix + 'upVector' + LineEnding +
      'set_fStop=' + Prefix + 'set_fStop' + LineEnding +
      'fStop=' + Prefix + 'fStop' + LineEnding +
      'set_focusDistance=' + Prefix + 'set_focusDistance' + LineEnding +
      'focusDistance=' + Prefix + 'focusDistance' + LineEnding +
      'set_offlineRender=' + Prefix + 'set_offlineRender' + LineEnding +
      'offlineRender=' + Prefix + 'offlineRender' + LineEnding +
      'set_key=' + Prefix + 'set_key' + LineEnding +
      'key=' + Prefix + 'key' + LineEnding +
      'set_keyValuePosition=' + Prefix + 'set_keyValuePosition' + LineEnding +
      'keyValuePosition=' + Prefix + 'keyValuePosition' + LineEnding +
      'set_keyValueOrientation=' + Prefix + 'set_keyValueOrientation' + LineEnding +
      'keyValueOrientation=' + Prefix + 'keyValueOrientation' + LineEnding +
      'set_animated=' + Prefix + 'set_animated' + LineEnding +
      'animated=' + Prefix + 'animated']);
    SetLength(CompiledScript46List, Idx + 1);
    CompiledScript46List[Idx] := TScript46Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script105_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript105List);
    Prefix := 'Script105_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_description=' + Prefix + 'set_description' + LineEnding +
      'description=' + Prefix + 'description' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'set_moves=' + Prefix + 'set_moves' + LineEnding +
      'moves=' + Prefix + 'moves' + LineEnding +
      'set_initialPosition=' + Prefix + 'set_initialPosition' + LineEnding +
      'initialPosition=' + Prefix + 'initialPosition' + LineEnding +
      'set_initialOrientation=' + Prefix + 'set_initialOrientation' + LineEnding +
      'initialOrientation=' + Prefix + 'initialOrientation' + LineEnding +
      'set_initialAimPoint=' + Prefix + 'set_initialAimPoint' + LineEnding +
      'initialAimPoint=' + Prefix + 'initialAimPoint' + LineEnding +
      'set_initialFieldOfView=' + Prefix + 'set_initialFieldOfView' + LineEnding +
      'initialFieldOfView=' + Prefix + 'initialFieldOfView' + LineEnding +
      'set_initialFStop=' + Prefix + 'set_initialFStop' + LineEnding +
      'initialFStop=' + Prefix + 'initialFStop' + LineEnding +
      'set_initialFocusDistance=' + Prefix + 'set_initialFocusDistance' + LineEnding +
      'initialFocusDistance=' + Prefix + 'initialFocusDistance' + LineEnding +
      'set_key=' + Prefix + 'set_key' + LineEnding +
      'key=' + Prefix + 'key' + LineEnding +
      'set_keyValuePosition=' + Prefix + 'set_keyValuePosition' + LineEnding +
      'keyValuePosition=' + Prefix + 'keyValuePosition' + LineEnding +
      'set_keyValueOrientation=' + Prefix + 'set_keyValueOrientation' + LineEnding +
      'keyValueOrientation=' + Prefix + 'keyValueOrientation']);
    SetLength(CompiledScript105List, Idx + 1);
    CompiledScript105List[Idx] := TScript105Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script136_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript136List);
    Prefix := 'Script136_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_goalAimPoint=' + Prefix + 'set_goalAimPoint' + LineEnding +
      'goalAimPoint=' + Prefix + 'goalAimPoint' + LineEnding +
      'set_description=' + Prefix + 'set_description' + LineEnding +
      'description=' + Prefix + 'description' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'set_duration=' + Prefix + 'set_duration' + LineEnding +
      'duration=' + Prefix + 'duration' + LineEnding +
      'set_goalPosition=' + Prefix + 'set_goalPosition' + LineEnding +
      'goalPosition=' + Prefix + 'goalPosition' + LineEnding +
      'set_goalOrientation=' + Prefix + 'set_goalOrientation' + LineEnding +
      'goalOrientation=' + Prefix + 'goalOrientation' + LineEnding +
      'set_tracking=' + Prefix + 'set_tracking' + LineEnding +
      'tracking=' + Prefix + 'tracking' + LineEnding +
      'set_goalFieldOfView=' + Prefix + 'set_goalFieldOfView' + LineEnding +
      'goalFieldOfView=' + Prefix + 'goalFieldOfView' + LineEnding +
      'set_goalFStop=' + Prefix + 'set_goalFStop' + LineEnding +
      'goalFStop=' + Prefix + 'goalFStop' + LineEnding +
      'set_goalFocusDistance=' + Prefix + 'set_goalFocusDistance' + LineEnding +
      'goalFocusDistance=' + Prefix + 'goalFocusDistance']);
    SetLength(CompiledScript136List, Idx + 1);
    CompiledScript136List[Idx] := TScript136Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script163_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript163List);
    Prefix := 'Script163_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_description=' + Prefix + 'set_description' + LineEnding +
      'description=' + Prefix + 'description' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'set_frameRate=' + Prefix + 'set_frameRate' + LineEnding +
      'frameRate=' + Prefix + 'frameRate' + LineEnding +
      'set_frameSize=' + Prefix + 'set_frameSize' + LineEnding +
      'frameSize=' + Prefix + 'frameSize' + LineEnding +
      'set_pixelAspectRatio=' + Prefix + 'set_pixelAspectRatio' + LineEnding +
      'pixelAspectRatio=' + Prefix + 'pixelAspectRatio' + LineEnding +
      'set_startTime=' + Prefix + 'set_startTime']);
    SetLength(CompiledScript163List, Idx + 1);
    CompiledScript163List[Idx] := TScript163Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitCameraPrototypesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'CameraPrototypes.x3d';
X3D0.Meta['description'] := 'Camera, CameraShot and CameraMovement prototypes that demonstrate storyboard capabilities and precise camera operation. This is a developmental effort for potential X3D Specification improvement.';
X3D0.Meta['creator'] := 'Don Brutzman and Jeff Weekley';
X3D0.Meta['created'] := '16 March 2009';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:15:36 GMT';
X3D0.Meta['TODO'] := 'Schematron rules, backed up by initialize() checks';
X3D0.Meta['reference'] := 'BeyondViewpointCameraNodesWeb3D2009.pdf';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/specifications/ISO-IEC-FDIS-19775-1.2-X3D-AbstractSpecification/Part01/components/navigation.html';
X3D0.Meta['subject'] := 'Camera nodes for Viewpoint navigation control';
X3D0.Meta['reference'] := 'CameraExamples.x3d';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/development/CameraPrototypes.x3d';
X3D0.Meta['reference'] := 'https://sourceforge.net/p/x3d/code/HEAD/tree/www.web3d.org/x3d/content/examples/Basic/development/CameraPrototypes.x3d';
Group14 := TGroupNode.Create;
ProtoDeclare15 := CreateEmptyPrototype('Camera');
ProtoDeclare15.X3DName := 'Camera';
FieldVal17 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFVec3f.Create(nil, True, 'position', Vector3(0, 0, 10));
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFRotation.CreateUndefined(nil, True, 'orientation');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFFloat.Create(nil, True, 'fieldOfView', 0.7854);
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.CreateEvent(nil, 'set_fraction', True);
end;

procedure InitCameraPrototypesPart1;
begin
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFBool.CreateEvent(nil, 'set_bind', True);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFTime.CreateEvent(nil, 'bindTime', False);
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFBool.CreateEvent(nil, 'isBound', False);
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFFloat.Create(nil, True, 'nearClipPlane', 0.25);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFFloat.CreateUndefined(nil, True, 'farClipPlane');
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TMFNode.CreateUndefined(nil, True, 'shots');
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFBool.Create(nil, True, 'headlight', True);
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl28);
FieldVal29 := TSFColor.Create(nil, True, 'headlightColor', Vector3(1, 1, 1));
end;

procedure InitCameraPrototypesPart2;
begin
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl29);
FieldVal30 := TSFFloat.Create(nil, True, 'headlightIntensity', 1);
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl30);
FieldVal31 := TSFColor.Create(nil, True, 'filterColor', Vector3(1, 1, 1));
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFFloat.Create(nil, True, 'filterTransparency', 1);
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl32);
FieldVal33 := TSFVec3f.Create(nil, True, 'upVector', Vector3(0, 1, 0));
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TSFFloat.Create(nil, True, 'fStop', 5.6);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TSFFloat.Create(nil, True, 'focusDistance', 10);
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl35);
FieldVal36 := TSFBool.CreateEvent(nil, 'isActive', False);
FieldDecl36 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl36.FieldOrEvent := FieldVal36;
FieldVal36.ParentInterfaceDeclaration := FieldDecl36;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl36);
FieldVal37 := TSFTime.CreateEvent(nil, 'totalDuration', False);
end;

procedure InitCameraPrototypesPart3;
begin
FieldDecl37 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl37.FieldOrEvent := FieldVal37;
FieldVal37.ParentInterfaceDeclaration := FieldDecl37;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl37);
FieldVal38 := TSFNode.CreateUndefined(nil, True, 'offlineRender');
FieldDecl38 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl38.FieldOrEvent := FieldVal38;
FieldVal38.ParentInterfaceDeclaration := FieldDecl38;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl38);
FieldVal39 := TSFBool.CreateUndefined(nil, False, 'traceEnabled');
FieldDecl39 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl39.FieldOrEvent := FieldVal39;
FieldVal39.ParentInterfaceDeclaration := FieldDecl39;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl39);
Viewpoint41 := TViewpointNode.Create;
Viewpoint41.X3DName := 'CameraViewpoint';
Viewpoint41.FieldOrEvent('set_bind', True).IsClauseNamesAdd('set_bind');
Viewpoint41.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Viewpoint41.FieldOrEvent('position', True).IsClauseNamesAdd('position');
Viewpoint41.FieldOrEvent('orientation', True).IsClauseNamesAdd('orientation');
Viewpoint41.FieldOrEvent('fieldOfView', True).IsClauseNamesAdd('fieldOfView');
Viewpoint41.FieldOrEvent('isBound', True).IsClauseNamesAdd('isBound');
Viewpoint41.FieldOrEvent('bindTime', True).IsClauseNamesAdd('bindTime');
ProtoDeclare15.Node.FdChildren.Add(Viewpoint41);
NavigationInfo42 := TNavigationInfoNode.Create;
NavigationInfo42.X3DName := 'CameraNavInfo';
NavigationInfo42.SetType(['EXAMINE', 'FLY', 'ANY']);
NavigationInfo42.FieldOrEvent('set_bind', True).IsClauseNamesAdd('set_bind');
NavigationInfo42.FieldOrEvent('headlight', True).IsClauseNamesAdd('headlight');
NavigationInfo42.FieldOrEvent('visibilityLimit', True).IsClauseNamesAdd('farClipPlane');
ProtoDeclare15.Node.FdChildren.Add(NavigationInfo42);
DirectionalLight43 := TDirectionalLightNode.Create;
DirectionalLight43.X3DName := 'CameraDirectionalLight';
DirectionalLight43.Global := True;
DirectionalLight43.FieldOrEvent('on', True).IsClauseNamesAdd('headlight');
DirectionalLight43.FieldOrEvent('color', True).IsClauseNamesAdd('headlightColor');
DirectionalLight43.FieldOrEvent('intensity', True).IsClauseNamesAdd('headlightIntensity');
ProtoDeclare15.Node.FdChildren.Add(DirectionalLight43);
PositionInterpolator44 := TPositionInterpolatorNode.Create;
PositionInterpolator44.X3DName := 'CameraPositionInterpolator';
end;

procedure InitCameraPrototypesPart4;
begin
PositionInterpolator44.SetKey([0, 1]);
PositionInterpolator44.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 0, 0)]);
PositionInterpolator44.FieldOrEvent('set_fraction', True).IsClauseNamesAdd('set_fraction');
ProtoDeclare15.Node.FdChildren.Add(PositionInterpolator44);
OrientationInterpolator45 := TOrientationInterpolatorNode.Create;
OrientationInterpolator45.X3DName := 'CameraOrientationInterpolator';
OrientationInterpolator45.SetKey([0, 1]);
OrientationInterpolator45.SetKeyValue([Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0)]);
OrientationInterpolator45.FieldOrEvent('set_fraction', True).IsClauseNamesAdd('set_fraction');
ProtoDeclare15.Node.FdChildren.Add(OrientationInterpolator45);
Script46 := TScriptNode.Create;
Script46.X3DName := 'CameraScript';
Script46.DirectOutput := True;
Script46.MustEvaluate := True;
FieldVal47 := TSFString.CreateUndefined(Script46, True, 'description');
Script46.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFVec3f.CreateUndefined(Script46, True, 'position');
Script46.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFRotation.CreateUndefined(Script46, True, 'orientation');
Script46.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.CreateEvent(Script46, 'set_fraction', True);
Script46.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFBool.CreateEvent(Script46, 'set_bind', True);
Script46.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateUndefined(Script46, True, 'fieldOfView');
Script46.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateUndefined(Script46, True, 'nearClipPlane');
Script46.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateUndefined(Script46, True, 'farClipPlane');
Script46.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TMFNode.CreateUndefined(Script46, True, 'shots');
Script46.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFColor.CreateUndefined(Script46, True, 'filterColor');
Script46.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TSFFloat.CreateUndefined(Script46, True, 'filterTransparency');
Script46.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TSFVec3f.CreateUndefined(Script46, True, 'upVector');
Script46.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFFloat.CreateUndefined(Script46, True, 'fStop');
Script46.AddCustomFieldOrEvent(FieldVal59);
end;

procedure InitCameraPrototypesPart5;
begin
FieldVal60 := TSFFloat.CreateUndefined(Script46, True, 'focusDistance');
Script46.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TSFBool.CreateEvent(Script46, 'isActive', False);
Script46.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TSFTime.CreateEvent(Script46, 'totalDuration', False);
Script46.AddCustomFieldOrEvent(FieldVal62);
FieldVal63 := TSFNode.CreateUndefined(Script46, True, 'offlineRender');
Script46.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TSFNode.CreateUndefined(Script46, False, 'ViewpointNode');
Script46.AddCustomFieldOrEvent(FieldVal64);
FieldVal64.Value := Viewpoint41;
FieldVal66 := TSFNode.CreateUndefined(Script46, False, 'NavInfoNode');
Script46.AddCustomFieldOrEvent(FieldVal66);
FieldVal66.Value := NavigationInfo42;
FieldVal68 := TSFNode.CreateUndefined(Script46, False, 'CameraPI');
Script46.AddCustomFieldOrEvent(FieldVal68);
FieldVal68.Value := PositionInterpolator44;
FieldVal70 := TSFNode.CreateUndefined(Script46, False, 'CameraOI');
Script46.AddCustomFieldOrEvent(FieldVal70);
FieldVal70.Value := OrientationInterpolator45;
FieldVal72 := TMFFloat.CreateUndefined(Script46, True, 'key');
Script46.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TMFVec3f.CreateUndefined(Script46, True, 'keyValuePosition');
Script46.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TMFRotation.CreateUndefined(Script46, True, 'keyValueOrientation');
Script46.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFBool.CreateUndefined(Script46, True, 'animated');
Script46.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFBool.CreateUndefined(Script46, False, 'initialized');
Script46.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFInt32.CreateUndefined(Script46, False, 'shotCount');
Script46.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFInt32.CreateUndefined(Script46, False, 'movesCount');
Script46.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.CreateUndefined(Script46, False, 'frameCount');
Script46.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFTime.Create(Script46, False, 'startTime', 0);
Script46.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFTime.Create(Script46, False, 'priorTraceTime', 0);
Script46.AddCustomFieldOrEvent(FieldVal81);
end;

procedure InitCameraPrototypesPart6;
begin
FieldVal82 := TSFBool.CreateUndefined(Script46, False, 'traceEnabled');
Script46.AddCustomFieldOrEvent(FieldVal82);
Script46.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Script46.FieldOrEvent('position', True).IsClauseNamesAdd('position');
Script46.FieldOrEvent('orientation', True).IsClauseNamesAdd('orientation');
Script46.FieldOrEvent('set_fraction', True).IsClauseNamesAdd('set_fraction');
Script46.FieldOrEvent('set_bind', True).IsClauseNamesAdd('set_bind');
Script46.FieldOrEvent('fieldOfView', True).IsClauseNamesAdd('fieldOfView');
Script46.FieldOrEvent('nearClipPlane', True).IsClauseNamesAdd('nearClipPlane');
Script46.FieldOrEvent('farClipPlane', True).IsClauseNamesAdd('farClipPlane');
Script46.FieldOrEvent('shots', True).IsClauseNamesAdd('shots');
Script46.FieldOrEvent('filterColor', True).IsClauseNamesAdd('filterColor');
Script46.FieldOrEvent('filterTransparency', True).IsClauseNamesAdd('filterTransparency');
Script46.FieldOrEvent('upVector', True).IsClauseNamesAdd('upVector');
Script46.FieldOrEvent('fStop', True).IsClauseNamesAdd('fStop');
Script46.FieldOrEvent('focusDistance', True).IsClauseNamesAdd('focusDistance');
Script46.FieldOrEvent('isActive', True).IsClauseNamesAdd('isActive');
Script46.FieldOrEvent('totalDuration', True).IsClauseNamesAdd('totalDuration');
Script46.FieldOrEvent('offlineRender', True).IsClauseNamesAdd('offlineRender');
Script46.FieldOrEvent('traceEnabled', True).IsClauseNamesAdd('traceEnabled');
Script46.SetUrl(['compiled:' + LineEnding +
  'initialize=Script46_initialize' + LineEnding +
  'set_fraction=Script46_set_fraction' + LineEnding +
  'set_bind=Script46_set_bind' + LineEnding +
  'set_description=Script46_set_description' + LineEnding +
  'description=Script46_description' + LineEnding +
  'set_position=Script46_set_position' + LineEnding +
  'position=Script46_position' + LineEnding +
  'set_orientation=Script46_set_orientation' + LineEnding +
  'orientation=Script46_orientation' + LineEnding +
  'set_fieldOfView=Script46_set_fieldOfView' + LineEnding +
  'fieldOfView=Script46_fieldOfView' + LineEnding +
  'set_nearClipPlane=Script46_set_nearClipPlane' + LineEnding +
  'nearClipPlane=Script46_nearClipPlane' + LineEnding +
  'set_farClipPlane=Script46_set_farClipPlane' + LineEnding +
  'farClipPlane=Script46_farClipPlane' + LineEnding +
  'set_shots=Script46_set_shots' + LineEnding +
  'shots=Script46_shots' + LineEnding +
  'set_filterColor=Script46_set_filterColor' + LineEnding +
  'filterColor=Script46_filterColor' + LineEnding +
  'set_filterTransparency=Script46_set_filterTransparency' + LineEnding +
  'filterTransparency=Script46_filterTransparency' + LineEnding +
  'set_upVector=Script46_set_upVector' + LineEnding +
  'upVector=Script46_upVector' + LineEnding +
  'set_fStop=Script46_set_fStop' + LineEnding +
  'fStop=Script46_fStop' + LineEnding +
  'set_focusDistance=Script46_set_focusDistance' + LineEnding +
  'focusDistance=Script46_focusDistance' + LineEnding +
  'set_offlineRender=Script46_set_offlineRender' + LineEnding +
  'offlineRender=Script46_offlineRender' + LineEnding +
  'set_key=Script46_set_key' + LineEnding +
  'key=Script46_key' + LineEnding +
  'set_keyValuePosition=Script46_set_keyValuePosition' + LineEnding +
  'keyValuePosition=Script46_keyValuePosition' + LineEnding +
  'set_keyValueOrientation=Script46_set_keyValueOrientation' + LineEnding +
  'keyValueOrientation=Script46_keyValueOrientation' + LineEnding +
  'set_animated=Script46_set_animated' + LineEnding +
  'animated=Script46_animated']);
ProtoDeclare15.Node.FdChildren.Add(Script46);
{ ROUTE CameraPositionInterpolator.value_changed TO CameraViewpoint.set_position }
ProtoDeclare15.Node.AddRoute(PositionInterpolator44.AnyEvent('value_changed', True), Viewpoint41.FdPosition.EventIn);
{ ROUTE CameraOrientationInterpolator.value_changed TO CameraViewpoint.set_orientation }
ProtoDeclare15.Node.AddRoute(OrientationInterpolator45.AnyEvent('value_changed', True), Viewpoint41.FdOrientation.EventIn);
{ ROUTE CameraScript.position_changed TO CameraViewpoint.set_position }
ProtoDeclare15.Node.AddRoute(FieldVal48.EventOut, Viewpoint41.FdPosition.EventIn);
{ ROUTE CameraScript.orientation_changed TO CameraViewpoint.set_orientation }
ProtoDeclare15.Node.AddRoute(FieldVal49.EventOut, Viewpoint41.FdOrientation.EventIn);
{ ROUTE CameraScript.isActive TO CameraViewpoint.set_bind }
ProtoDeclare15.Node.AddRoute(FieldVal61, Viewpoint41.EventSet_bind);
{ ROUTE CameraScript.isActive TO CameraNavInfo.set_bind }
ProtoDeclare15.Node.AddRoute(FieldVal61, NavigationInfo42.EventSet_bind);
{ ROUTE CameraScript.isActive TO CameraDirectionalLight.set_on }
ProtoDeclare15.Node.AddRoute(FieldVal61, DirectionalLight43.FdOn.EventIn);
X3D0.AddPrototype(ProtoDeclare15);
ProtoDeclare90 := CreateEmptyPrototype('CameraShot');
ProtoDeclare90.X3DName := 'CameraShot';
FieldVal92 := TSFString.CreateUndefined(nil, True, 'description');
end;

procedure InitCameraPrototypesPart7;
begin
FieldDecl92 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl92.FieldOrEvent := FieldVal92;
FieldVal92.ParentInterfaceDeclaration := FieldDecl92;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl92);
FieldVal93 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl93 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl93.FieldOrEvent := FieldVal93;
FieldVal93.ParentInterfaceDeclaration := FieldDecl93;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl93);
FieldVal94 := TMFNode.CreateUndefined(nil, True, 'moves');
FieldDecl94 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl94.FieldOrEvent := FieldVal94;
FieldVal94.ParentInterfaceDeclaration := FieldDecl94;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl94);
FieldVal95 := TSFVec3f.Create(nil, True, 'initialPosition', Vector3(0, 0, 10));
FieldDecl95 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl95.FieldOrEvent := FieldVal95;
FieldVal95.ParentInterfaceDeclaration := FieldDecl95;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl95);
FieldVal96 := TSFRotation.CreateUndefined(nil, True, 'initialOrientation');
FieldDecl96 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl96.FieldOrEvent := FieldVal96;
FieldVal96.ParentInterfaceDeclaration := FieldDecl96;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl96);
FieldVal97 := TSFVec3f.CreateUndefined(nil, True, 'initialAimPoint');
FieldDecl97 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl97.FieldOrEvent := FieldVal97;
FieldVal97.ParentInterfaceDeclaration := FieldDecl97;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl97);
FieldVal98 := TSFFloat.Create(nil, True, 'initialFieldOfView', 0.7854);
FieldDecl98 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl98.FieldOrEvent := FieldVal98;
FieldVal98.ParentInterfaceDeclaration := FieldDecl98;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl98);
FieldVal99 := TSFFloat.Create(nil, True, 'initialFStop', 5.6);
FieldDecl99 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl99.FieldOrEvent := FieldVal99;
FieldVal99.ParentInterfaceDeclaration := FieldDecl99;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl99);
FieldVal100 := TSFFloat.Create(nil, True, 'initialFocusDistance', 10);
end;

procedure InitCameraPrototypesPart8;
begin
FieldDecl100 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl100.FieldOrEvent := FieldVal100;
FieldVal100.ParentInterfaceDeclaration := FieldDecl100;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl100);
FieldVal101 := TSFTime.CreateEvent(nil, 'shotDuration', False);
FieldDecl101 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl101.FieldOrEvent := FieldVal101;
FieldVal101.ParentInterfaceDeclaration := FieldDecl101;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl101);
FieldVal102 := TSFBool.CreateEvent(nil, 'isActive', False);
FieldDecl102 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl102.FieldOrEvent := FieldVal102;
FieldVal102.ParentInterfaceDeclaration := FieldDecl102;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl102);
FieldVal103 := TSFBool.CreateUndefined(nil, False, 'traceEnabled');
FieldDecl103 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl103.FieldOrEvent := FieldVal103;
FieldVal103.ParentInterfaceDeclaration := FieldDecl103;
ProtoDeclare90.InterfaceDeclarations.Add(FieldDecl103);
Script105 := TScriptNode.Create;
Script105.X3DName := 'CameraShotScript';
Script105.DirectOutput := True;
Script105.MustEvaluate := True;
FieldVal106 := TSFString.CreateUndefined(Script105, True, 'description');
Script105.AddCustomFieldOrEvent(FieldVal106);
FieldVal107 := TSFBool.CreateUndefined(Script105, True, 'enabled');
Script105.AddCustomFieldOrEvent(FieldVal107);
FieldVal108 := TMFNode.CreateUndefined(Script105, True, 'moves');
Script105.AddCustomFieldOrEvent(FieldVal108);
FieldVal109 := TSFVec3f.CreateUndefined(Script105, True, 'initialPosition');
Script105.AddCustomFieldOrEvent(FieldVal109);
FieldVal110 := TSFRotation.CreateUndefined(Script105, True, 'initialOrientation');
Script105.AddCustomFieldOrEvent(FieldVal110);
FieldVal111 := TSFVec3f.CreateUndefined(Script105, True, 'initialAimPoint');
Script105.AddCustomFieldOrEvent(FieldVal111);
FieldVal112 := TSFFloat.CreateUndefined(Script105, True, 'initialFieldOfView');
Script105.AddCustomFieldOrEvent(FieldVal112);
FieldVal113 := TSFFloat.CreateUndefined(Script105, True, 'initialFStop');
Script105.AddCustomFieldOrEvent(FieldVal113);
FieldVal114 := TSFFloat.CreateUndefined(Script105, True, 'initialFocusDistance');
end;

procedure InitCameraPrototypesPart9;
begin
Script105.AddCustomFieldOrEvent(FieldVal114);
FieldVal115 := TSFTime.CreateEvent(Script105, 'shotDuration', False);
Script105.AddCustomFieldOrEvent(FieldVal115);
FieldVal116 := TSFBool.CreateEvent(Script105, 'isActive', False);
Script105.AddCustomFieldOrEvent(FieldVal116);
FieldVal117 := TSFBool.CreateUndefined(Script105, False, 'traceEnabled');
Script105.AddCustomFieldOrEvent(FieldVal117);
FieldVal118 := TMFFloat.CreateUndefined(Script105, True, 'key');
Script105.AddCustomFieldOrEvent(FieldVal118);
FieldVal119 := TMFVec3f.CreateUndefined(Script105, True, 'keyValuePosition');
Script105.AddCustomFieldOrEvent(FieldVal119);
FieldVal120 := TMFRotation.CreateUndefined(Script105, True, 'keyValueOrientation');
Script105.AddCustomFieldOrEvent(FieldVal120);
Script105.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Script105.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
Script105.FieldOrEvent('moves', True).IsClauseNamesAdd('moves');
Script105.FieldOrEvent('initialPosition', True).IsClauseNamesAdd('initialPosition');
Script105.FieldOrEvent('initialOrientation', True).IsClauseNamesAdd('initialOrientation');
Script105.FieldOrEvent('initialAimPoint', True).IsClauseNamesAdd('initialAimPoint');
Script105.FieldOrEvent('initialFieldOfView', True).IsClauseNamesAdd('initialFieldOfView');
Script105.FieldOrEvent('initialFStop', True).IsClauseNamesAdd('initialFStop');
Script105.FieldOrEvent('initialFocusDistance', True).IsClauseNamesAdd('initialFocusDistance');
Script105.FieldOrEvent('shotDuration', True).IsClauseNamesAdd('shotDuration');
Script105.FieldOrEvent('isActive', True).IsClauseNamesAdd('isActive');
Script105.FieldOrEvent('traceEnabled', True).IsClauseNamesAdd('traceEnabled');
Script105.SetUrl(['compiled:' + LineEnding +
  'initialize=Script105_initialize' + LineEnding +
  'set_description=Script105_set_description' + LineEnding +
  'description=Script105_description' + LineEnding +
  'set_enabled=Script105_set_enabled' + LineEnding +
  'enabled=Script105_enabled' + LineEnding +
  'set_moves=Script105_set_moves' + LineEnding +
  'moves=Script105_moves' + LineEnding +
  'set_initialPosition=Script105_set_initialPosition' + LineEnding +
  'initialPosition=Script105_initialPosition' + LineEnding +
  'set_initialOrientation=Script105_set_initialOrientation' + LineEnding +
  'initialOrientation=Script105_initialOrientation' + LineEnding +
  'set_initialAimPoint=Script105_set_initialAimPoint' + LineEnding +
  'initialAimPoint=Script105_initialAimPoint' + LineEnding +
  'set_initialFieldOfView=Script105_set_initialFieldOfView' + LineEnding +
  'initialFieldOfView=Script105_initialFieldOfView' + LineEnding +
  'set_initialFStop=Script105_set_initialFStop' + LineEnding +
  'initialFStop=Script105_initialFStop' + LineEnding +
  'set_initialFocusDistance=Script105_set_initialFocusDistance' + LineEnding +
  'initialFocusDistance=Script105_initialFocusDistance' + LineEnding +
  'set_key=Script105_set_key' + LineEnding +
  'key=Script105_key' + LineEnding +
  'set_keyValuePosition=Script105_set_keyValuePosition' + LineEnding +
  'keyValuePosition=Script105_keyValuePosition' + LineEnding +
  'set_keyValueOrientation=Script105_set_keyValueOrientation' + LineEnding +
  'keyValueOrientation=Script105_keyValueOrientation']);
ProtoDeclare90.Node.FdChildren.Add(Script105);
X3D0.AddPrototype(ProtoDeclare90);
ProtoDeclare121 := CreateEmptyPrototype('CameraMovement');
ProtoDeclare121.X3DName := 'CameraMovement';
FieldVal123 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl123 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl123.FieldOrEvent := FieldVal123;
FieldVal123.ParentInterfaceDeclaration := FieldDecl123;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl123);
FieldVal124 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl124 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl124.FieldOrEvent := FieldVal124;
FieldVal124.ParentInterfaceDeclaration := FieldDecl124;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl124);
end;

procedure InitCameraPrototypesPart10;
begin
FieldVal125 := TSFFloat.CreateUndefined(nil, True, 'duration');
FieldDecl125 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl125.FieldOrEvent := FieldVal125;
FieldVal125.ParentInterfaceDeclaration := FieldDecl125;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl125);
FieldVal126 := TSFVec3f.Create(nil, True, 'goalPosition', Vector3(0, 0, 10));
FieldDecl126 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl126.FieldOrEvent := FieldVal126;
FieldVal126.ParentInterfaceDeclaration := FieldDecl126;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl126);
FieldVal127 := TSFRotation.CreateUndefined(nil, True, 'goalOrientation');
FieldDecl127 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl127.FieldOrEvent := FieldVal127;
FieldVal127.ParentInterfaceDeclaration := FieldDecl127;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl127);
FieldVal128 := TSFBool.CreateUndefined(nil, True, 'tracking');
FieldDecl128 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl128.FieldOrEvent := FieldVal128;
FieldVal128.ParentInterfaceDeclaration := FieldDecl128;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl128);
FieldVal129 := TSFVec3f.CreateUndefined(nil, True, 'goalAimPoint');
FieldDecl129 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl129.FieldOrEvent := FieldVal129;
FieldVal129.ParentInterfaceDeclaration := FieldDecl129;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl129);
FieldVal130 := TSFFloat.Create(nil, True, 'goalFieldOfView', 0.7854);
FieldDecl130 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl130.FieldOrEvent := FieldVal130;
FieldVal130.ParentInterfaceDeclaration := FieldDecl130;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl130);
FieldVal131 := TSFFloat.Create(nil, True, 'goalFStop', 5.6);
FieldDecl131 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl131.FieldOrEvent := FieldVal131;
FieldVal131.ParentInterfaceDeclaration := FieldDecl131;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl131);
FieldVal132 := TSFFloat.Create(nil, True, 'goalFocusDistance', 10);
FieldDecl132 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl132.FieldOrEvent := FieldVal132;
FieldVal132.ParentInterfaceDeclaration := FieldDecl132;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl132);
end;

procedure InitCameraPrototypesPart11;
begin
FieldVal133 := TSFBool.CreateEvent(nil, 'isActive', False);
FieldDecl133 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl133.FieldOrEvent := FieldVal133;
FieldVal133.ParentInterfaceDeclaration := FieldDecl133;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl133);
FieldVal134 := TSFBool.CreateUndefined(nil, False, 'traceEnabled');
FieldDecl134 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl134.FieldOrEvent := FieldVal134;
FieldVal134.ParentInterfaceDeclaration := FieldDecl134;
ProtoDeclare121.InterfaceDeclarations.Add(FieldDecl134);
Script136 := TScriptNode.Create;
Script136.X3DName := 'CameraMovementScript';
Script136.DirectOutput := True;
Script136.MustEvaluate := True;
FieldVal137 := TSFString.CreateUndefined(Script136, True, 'description');
Script136.AddCustomFieldOrEvent(FieldVal137);
FieldVal138 := TSFBool.CreateUndefined(Script136, True, 'enabled');
Script136.AddCustomFieldOrEvent(FieldVal138);
FieldVal139 := TSFFloat.CreateUndefined(Script136, True, 'duration');
Script136.AddCustomFieldOrEvent(FieldVal139);
FieldVal140 := TSFVec3f.CreateUndefined(Script136, True, 'goalPosition');
Script136.AddCustomFieldOrEvent(FieldVal140);
FieldVal141 := TSFRotation.CreateUndefined(Script136, True, 'goalOrientation');
Script136.AddCustomFieldOrEvent(FieldVal141);
FieldVal142 := TSFBool.CreateUndefined(Script136, True, 'tracking');
Script136.AddCustomFieldOrEvent(FieldVal142);
FieldVal143 := TSFVec3f.CreateUndefined(Script136, True, 'goalAimPoint');
Script136.AddCustomFieldOrEvent(FieldVal143);
FieldVal144 := TSFFloat.CreateUndefined(Script136, True, 'goalFieldOfView');
Script136.AddCustomFieldOrEvent(FieldVal144);
FieldVal145 := TSFFloat.CreateUndefined(Script136, True, 'goalFStop');
Script136.AddCustomFieldOrEvent(FieldVal145);
FieldVal146 := TSFFloat.CreateUndefined(Script136, True, 'goalFocusDistance');
Script136.AddCustomFieldOrEvent(FieldVal146);
FieldVal147 := TSFBool.CreateEvent(Script136, 'isActive', False);
Script136.AddCustomFieldOrEvent(FieldVal147);
FieldVal148 := TSFBool.CreateUndefined(Script136, False, 'traceEnabled');
Script136.AddCustomFieldOrEvent(FieldVal148);
Script136.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Script136.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
end;

procedure InitCameraPrototypesPart12;
begin
Script136.FieldOrEvent('duration', True).IsClauseNamesAdd('duration');
Script136.FieldOrEvent('goalPosition', True).IsClauseNamesAdd('goalPosition');
Script136.FieldOrEvent('goalOrientation', True).IsClauseNamesAdd('goalOrientation');
Script136.FieldOrEvent('tracking', True).IsClauseNamesAdd('tracking');
Script136.FieldOrEvent('goalAimPoint', True).IsClauseNamesAdd('goalAimPoint');
Script136.FieldOrEvent('goalFieldOfView', True).IsClauseNamesAdd('goalFieldOfView');
Script136.FieldOrEvent('goalFStop', True).IsClauseNamesAdd('goalFStop');
Script136.FieldOrEvent('goalFocusDistance', True).IsClauseNamesAdd('goalFocusDistance');
Script136.FieldOrEvent('isActive', True).IsClauseNamesAdd('isActive');
Script136.FieldOrEvent('traceEnabled', True).IsClauseNamesAdd('traceEnabled');
Script136.SetUrl(['compiled:' + LineEnding +
  'initialize=Script136_initialize' + LineEnding +
  'set_goalAimPoint=Script136_set_goalAimPoint' + LineEnding +
  'goalAimPoint=Script136_goalAimPoint' + LineEnding +
  'set_description=Script136_set_description' + LineEnding +
  'description=Script136_description' + LineEnding +
  'set_enabled=Script136_set_enabled' + LineEnding +
  'enabled=Script136_enabled' + LineEnding +
  'set_duration=Script136_set_duration' + LineEnding +
  'duration=Script136_duration' + LineEnding +
  'set_goalPosition=Script136_set_goalPosition' + LineEnding +
  'goalPosition=Script136_goalPosition' + LineEnding +
  'set_goalOrientation=Script136_set_goalOrientation' + LineEnding +
  'goalOrientation=Script136_goalOrientation' + LineEnding +
  'set_tracking=Script136_set_tracking' + LineEnding +
  'tracking=Script136_tracking' + LineEnding +
  'set_goalFieldOfView=Script136_set_goalFieldOfView' + LineEnding +
  'goalFieldOfView=Script136_goalFieldOfView' + LineEnding +
  'set_goalFStop=Script136_set_goalFStop' + LineEnding +
  'goalFStop=Script136_goalFStop' + LineEnding +
  'set_goalFocusDistance=Script136_set_goalFocusDistance' + LineEnding +
  'goalFocusDistance=Script136_goalFocusDistance']);
ProtoDeclare121.Node.FdChildren.Add(Script136);
X3D0.AddPrototype(ProtoDeclare121);
ProtoDeclare149 := CreateEmptyPrototype('OfflineRender');
ProtoDeclare149.X3DName := 'OfflineRender';
FieldVal151 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl151 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl151.FieldOrEvent := FieldVal151;
FieldVal151.ParentInterfaceDeclaration := FieldDecl151;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl151);
FieldVal152 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl152 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl152.FieldOrEvent := FieldVal152;
FieldVal152.ParentInterfaceDeclaration := FieldDecl152;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl152);
FieldVal153 := TSFFloat.Create(nil, True, 'frameRate', 30);
FieldDecl153 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl153.FieldOrEvent := FieldVal153;
FieldVal153.ParentInterfaceDeclaration := FieldDecl153;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl153);
FieldVal154 := TSFVec2f.Create(nil, True, 'frameSize', Vector2(640, 480));
FieldDecl154 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl154.FieldOrEvent := FieldVal154;
FieldVal154.ParentInterfaceDeclaration := FieldDecl154;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl154);
FieldVal155 := TSFFloat.Create(nil, True, 'pixelAspectRatio', 1.33);
FieldDecl155 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl155.FieldOrEvent := FieldVal155;
FieldVal155.ParentInterfaceDeclaration := FieldDecl155;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl155);
end;

procedure InitCameraPrototypesPart13;
begin
FieldVal156 := TSFTime.CreateEvent(nil, 'set_startTime', True);
FieldDecl156 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl156.FieldOrEvent := FieldVal156;
FieldVal156.ParentInterfaceDeclaration := FieldDecl156;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl156);
FieldVal157 := TSFFloat.CreateEvent(nil, 'progress', False);
FieldDecl157 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl157.FieldOrEvent := FieldVal157;
FieldVal157.ParentInterfaceDeclaration := FieldDecl157;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl157);
FieldVal158 := TSFTime.CreateEvent(nil, 'renderCompleteTime', False);
FieldDecl158 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl158.FieldOrEvent := FieldVal158;
FieldVal158.ParentInterfaceDeclaration := FieldDecl158;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl158);
FieldVal159 := TMFString.Create(nil, False, 'movieFormat', ['mpeg', 'png']);
FieldDecl159 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl159.FieldOrEvent := FieldVal159;
FieldVal159.ParentInterfaceDeclaration := FieldDecl159;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl159);
FieldVal160 := TMFString.Create(nil, False, 'imageFormat', ['png', 'mpeg']);
FieldDecl160 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl160.FieldOrEvent := FieldVal160;
FieldVal160.ParentInterfaceDeclaration := FieldDecl160;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl160);
FieldVal161 := TSFBool.CreateUndefined(nil, False, 'traceEnabled');
FieldDecl161 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl161.FieldOrEvent := FieldVal161;
FieldVal161.ParentInterfaceDeclaration := FieldDecl161;
ProtoDeclare149.InterfaceDeclarations.Add(FieldDecl161);
Script163 := TScriptNode.Create;
Script163.X3DName := 'OfflineRenderScript';
Script163.MustEvaluate := True;
FieldVal164 := TSFString.CreateUndefined(Script163, True, 'description');
Script163.AddCustomFieldOrEvent(FieldVal164);
FieldVal165 := TSFBool.CreateUndefined(Script163, True, 'enabled');
Script163.AddCustomFieldOrEvent(FieldVal165);
FieldVal166 := TSFFloat.CreateUndefined(Script163, True, 'frameRate');
Script163.AddCustomFieldOrEvent(FieldVal166);
FieldVal167 := TSFVec2f.CreateUndefined(Script163, True, 'frameSize');
end;

procedure InitCameraPrototypesPart14;
begin
Script163.AddCustomFieldOrEvent(FieldVal167);
FieldVal168 := TSFFloat.CreateUndefined(Script163, True, 'pixelAspectRatio');
Script163.AddCustomFieldOrEvent(FieldVal168);
FieldVal169 := TSFTime.CreateEvent(Script163, 'set_startTime', True);
Script163.AddCustomFieldOrEvent(FieldVal169);
FieldVal170 := TSFFloat.CreateEvent(Script163, 'progress', False);
Script163.AddCustomFieldOrEvent(FieldVal170);
FieldVal171 := TSFTime.CreateEvent(Script163, 'renderCompleteTime', False);
Script163.AddCustomFieldOrEvent(FieldVal171);
FieldVal172 := TMFString.CreateUndefined(Script163, False, 'movieFormat');
Script163.AddCustomFieldOrEvent(FieldVal172);
FieldVal173 := TMFString.CreateUndefined(Script163, False, 'imageFormat');
Script163.AddCustomFieldOrEvent(FieldVal173);
FieldVal174 := TSFBool.CreateUndefined(Script163, False, 'traceEnabled');
Script163.AddCustomFieldOrEvent(FieldVal174);
Script163.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Script163.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
Script163.FieldOrEvent('frameRate', True).IsClauseNamesAdd('frameRate');
Script163.FieldOrEvent('frameSize', True).IsClauseNamesAdd('frameSize');
Script163.FieldOrEvent('pixelAspectRatio', True).IsClauseNamesAdd('pixelAspectRatio');
Script163.FieldOrEvent('set_startTime', True).IsClauseNamesAdd('set_startTime');
Script163.FieldOrEvent('progress', True).IsClauseNamesAdd('progress');
Script163.FieldOrEvent('renderCompleteTime', True).IsClauseNamesAdd('renderCompleteTime');
Script163.FieldOrEvent('movieFormat', True).IsClauseNamesAdd('movieFormat');
Script163.FieldOrEvent('imageFormat', True).IsClauseNamesAdd('imageFormat');
Script163.FieldOrEvent('traceEnabled', True).IsClauseNamesAdd('traceEnabled');
Script163.SetUrl(['compiled:' + LineEnding +
  'initialize=Script163_initialize' + LineEnding +
  'set_description=Script163_set_description' + LineEnding +
  'description=Script163_description' + LineEnding +
  'set_enabled=Script163_set_enabled' + LineEnding +
  'enabled=Script163_enabled' + LineEnding +
  'set_frameRate=Script163_set_frameRate' + LineEnding +
  'frameRate=Script163_frameRate' + LineEnding +
  'set_frameSize=Script163_set_frameSize' + LineEnding +
  'frameSize=Script163_frameSize' + LineEnding +
  'set_pixelAspectRatio=Script163_set_pixelAspectRatio' + LineEnding +
  'pixelAspectRatio=Script163_pixelAspectRatio' + LineEnding +
  'set_startTime=Script163_set_startTime']);
ProtoDeclare149.Node.FdChildren.Add(Script163);
X3D0.AddPrototype(ProtoDeclare149);
Background175 := TBackgroundNode.Create;
Background175.SetSkyColor([Vector3(0.282353, 0.380392, 0.470588)]);
Group14.FdChildren.Add(Background175);
Anchor176 := TAnchorNode.Create;
Anchor176.Description := 'launch CameraExample scene';
Anchor176.SetUrl(['CameraExamples.x3d', 'https://www.web3d.org/x3d/content/examples/Basic/development/CameraExamples.x3d', 'CameraExamples.wrl', 'https://www.web3d.org/x3d/content/examples/Basic/development/CameraExamples.wrl']);
Transform177 := TTransformNode.Create;
Shape178 := TShapeNode.Create;
Appearance179 := TAppearanceNode.Create;
Material180 := TMaterialNode.Create;
Material180.DiffuseColor := Vector3(1, 1, 0.2);
end;

procedure InitCameraPrototypesPart15;
begin
Appearance179.Material := Material180;
Shape178.Appearance := Appearance179;
Text181 := TTextNode.Create;
Text181.SetText(['CameraPrototypes.x3d', 'defines multiple prototype nodes', 'Click on this text to see', 'CameraExamples.x3d scene']);
FontStyle182 := TFontStyleNode.Create;
FontStyle182.Justify := fjMiddle;
FontStyle182.JustifyMinor := fjMiddle;
Text181.FontStyle := FontStyle182;
Shape178.Geometry := Text181;
Transform177.FdChildren.Add(Shape178);
Anchor176.FdChildren.Add(Transform177);
Group14.FdChildren.Add(Anchor176);
X3D0.AddChildren([Group14]);
end;

function CreateCameraPrototypes: TX3DRootNode;
var
  Binder: TCameraPrototypesScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript46List) do
    FreeAndNil(CompiledScript46List[_i]);
  SetLength(CompiledScript46List, 0);
  for _i := 0 to High(CompiledScript105List) do
    FreeAndNil(CompiledScript105List[_i]);
  SetLength(CompiledScript105List, 0);
  for _i := 0 to High(CompiledScript136List) do
    FreeAndNil(CompiledScript136List[_i]);
  SetLength(CompiledScript136List, 0);
  for _i := 0 to High(CompiledScript163List) do
    FreeAndNil(CompiledScript163List[_i]);
  SetLength(CompiledScript163List, 0);
  InitCameraPrototypesPart0;
  InitCameraPrototypesPart1;
  InitCameraPrototypesPart2;
  InitCameraPrototypesPart3;
  InitCameraPrototypesPart4;
  InitCameraPrototypesPart5;
  InitCameraPrototypesPart6;
  InitCameraPrototypesPart7;
  InitCameraPrototypesPart8;
  InitCameraPrototypesPart9;
  InitCameraPrototypesPart10;
  InitCameraPrototypesPart11;
  InitCameraPrototypesPart12;
  InitCameraPrototypesPart13;
  InitCameraPrototypesPart14;
  InitCameraPrototypesPart15;
  Binder := TCameraPrototypesScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterCameraPrototypesScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript46List) do
  begin
    CompiledScript46List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript46List[_i].Initialized) then
      CompiledScript46List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript105List) do
  begin
    CompiledScript105List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript105List[_i].Initialized) then
      CompiledScript105List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript136List) do
  begin
    CompiledScript136List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript136List[_i].Initialized) then
      CompiledScript136List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript163List) do
  begin
    CompiledScript163List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript163List[_i].Initialized) then
      CompiledScript163List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachCameraPrototypesScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript46List) do
  begin
    CompiledScript46List[_i].Detach;
    FreeAndNil(CompiledScript46List[_i]);
  end;
  SetLength(CompiledScript46List, 0);
  for _i := 0 to High(CompiledScript105List) do
  begin
    CompiledScript105List[_i].Detach;
    FreeAndNil(CompiledScript105List[_i]);
  end;
  SetLength(CompiledScript105List, 0);
  for _i := 0 to High(CompiledScript136List) do
  begin
    CompiledScript136List[_i].Detach;
    FreeAndNil(CompiledScript136List[_i]);
  end;
  SetLength(CompiledScript136List, 0);
  for _i := 0 to High(CompiledScript163List) do
  begin
    CompiledScript163List[_i].Detach;
    FreeAndNil(CompiledScript163List[_i]);
  end;
  SetLength(CompiledScript163List, 0);
end;

procedure UpdateCameraPrototypesScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript46List) do
    CompiledScript46List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript105List) do
    CompiledScript105List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript136List) do
    CompiledScript136List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript163List) do
    CompiledScript163List[_i].Update(SecondsPassed);
end;

function HandleKeyCameraPrototypesScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript46List) > 0 do
  begin
    FreeAndNil(CompiledScript46List[High(CompiledScript46List)]);
    SetLength(CompiledScript46List, Length(CompiledScript46List) - 1);
  end;
  while Length(CompiledScript105List) > 0 do
  begin
    FreeAndNil(CompiledScript105List[High(CompiledScript105List)]);
    SetLength(CompiledScript105List, Length(CompiledScript105List) - 1);
  end;
  while Length(CompiledScript136List) > 0 do
  begin
    FreeAndNil(CompiledScript136List[High(CompiledScript136List)]);
    SetLength(CompiledScript136List, Length(CompiledScript136List) - 1);
  end;
  while Length(CompiledScript163List) > 0 do
  begin
    FreeAndNil(CompiledScript163List[High(CompiledScript163List)]);
    SetLength(CompiledScript163List, Length(CompiledScript163List) - 1);
  end;
end.
