unit Trebuchet;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateTrebuchet: TX3DRootNode;
procedure RegisterTrebuchetScripts(const Scene: TCastleSceneCore);
procedure DetachTrebuchetScripts;
procedure UpdateTrebuchetScripts(const SecondsPassed: Single);
function HandleKeyTrebuchetScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

type
  TScript331Script_JsTimerKind = (TScript331Script_tkSayLater, TScript331Script_tkDelayedBeep, TScript331Script_tkGeneric);
  TScript331Script_JsTimer = record
    Id: Integer;
    Kind: TScript331Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript331Script_JsTimerArray = array of TScript331Script_JsTimer;
  TScript331Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript331Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript331Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript331Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript331Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript331Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript331Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fwhichchoice: Int32;
    FEvent_whichchoice: TX3DEvent;
    FBack_whichchoice: TSFInt32;
    FDirty_whichchoice: Boolean;
    FCounterWeight: Single;
    FEvent_CounterWeight: TX3DEvent;
    FBack_CounterWeight: TSFFloat;
    FDirty_CounterWeight: Boolean;
    FMasterGain: Single;
    FTimers: TScript331Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript331Script_JsBeepEvent;
    FOnSpeak: TScript331Script_JsSpeechEvent;
    FOnStopSpeech: TScript331Script_JsStopSpeechEvent;
    FOnSaveText: TScript331Script_JsSaveTextEvent;
    FOnApplyImport: TScript331Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript331Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_whichchoice: TX3DEvent = nil; const AEvent_CounterWeight: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript331Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript331Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript331Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript331Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript331Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript331Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_boolean(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript335Script_JsTimerKind = (TScript335Script_tkSayLater, TScript335Script_tkDelayedBeep, TScript335Script_tkGeneric);
  TScript335Script_JsTimer = record
    Id: Integer;
    Kind: TScript335Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript335Script_JsTimerArray = array of TScript335Script_JsTimer;
  TScript335Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript335Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript335Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript335Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript335Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript335Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript335Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fwhichchoice: Int32;
    FEvent_whichchoice: TX3DEvent;
    FBack_whichchoice: TSFInt32;
    FDirty_whichchoice: Boolean;
    FProjectileWeight: Single;
    FEvent_ProjectileWeight: TX3DEvent;
    FBack_ProjectileWeight: TSFFloat;
    FDirty_ProjectileWeight: Boolean;
    FMasterGain: Single;
    FTimers: TScript335Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript335Script_JsBeepEvent;
    FOnSpeak: TScript335Script_JsSpeechEvent;
    FOnStopSpeech: TScript335Script_JsStopSpeechEvent;
    FOnSaveText: TScript335Script_JsSaveTextEvent;
    FOnApplyImport: TScript335Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript335Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_whichchoice: TX3DEvent = nil; const AEvent_ProjectileWeight: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript335Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript335Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript335Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript335Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript335Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript335Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_boolean(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript339Script_JsTimerKind = (TScript339Script_tkSayLater, TScript339Script_tkDelayedBeep, TScript339Script_tkGeneric);
  TScript339Script_JsTimer = record
    Id: Integer;
    Kind: TScript339Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript339Script_JsTimerArray = array of TScript339Script_JsTimer;
  TScript339Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript339Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript339Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript339Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript339Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript339Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript339Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fwhichchoice: Int32;
    FEvent_whichchoice: TX3DEvent;
    FBack_whichchoice: TSFInt32;
    FDirty_whichchoice: Boolean;
    FMasterGain: Single;
    FTimers: TScript339Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript339Script_JsBeepEvent;
    FOnSpeak: TScript339Script_JsSpeechEvent;
    FOnStopSpeech: TScript339Script_JsStopSpeechEvent;
    FOnSaveText: TScript339Script_JsSaveTextEvent;
    FOnApplyImport: TScript339Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript339Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_whichchoice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript339Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript339Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript339Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript339Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript339Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript339Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_boolean(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript342Script_JsTimerKind = (TScript342Script_tkSayLater, TScript342Script_tkDelayedBeep, TScript342Script_tkGeneric);
  TScript342Script_JsTimer = record
    Id: Integer;
    Kind: TScript342Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript342Script_JsTimerArray = array of TScript342Script_JsTimer;
  TScript342Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript342Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript342Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript342Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript342Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript342Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript342Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FMassCounterWeight: Single;
    FMassProjectileWeight: Single;
    Ftransparent: TVector3;
    FEvent_transparent: TX3DEvent;
    FBack_transparent: TSFVec3f;
    FDirty_transparent: Boolean;
    Fvalue_changed: TVector3;
    FEvent_value_changed: TX3DEvent;
    FBack_value_changed: TSFVec3f;
    FDirty_value_changed: Boolean;
    FMasterGain: Single;
    FTimers: TScript342Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript342Script_JsBeepEvent;
    FOnSpeak: TScript342Script_JsSpeechEvent;
    FOnStopSpeech: TScript342Script_JsStopSpeechEvent;
    FOnSaveText: TScript342Script_JsSaveTextEvent;
    FOnApplyImport: TScript342Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript342Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_MassCounterWeight: TSFFloat = nil; const AField_MassProjectileWeight: TSFFloat = nil; const AEvent_transparent: TX3DEvent = nil; const AEvent_value_changed: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript342Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript342Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript342Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript342Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript342Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript342Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_MassProjectileWeight(Value: TX3DField; const Time: TX3DTime);
    procedure Set_MassCounterWeight(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TTrebuchetScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  WorldInfo16: TWorldInfoNode;
  Background17: TBackgroundNode;
  Sound18: TSoundNode;
  AudioClip19: TAudioClipNode;
  Shape20: TShapeNode;
  Appearance21: TAppearanceNode;
  ImageTexture22: TImageTextureNode;
  Box23: TBoxNode;
  Transform24: TTransformNode;
  Shape25: TShapeNode;
  Appearance26: TAppearanceNode;
  Material27: TMaterialNode;
  Text28: TTextNode;
  FontStyle29: TFontStyleNode;
  Transform30: TTransformNode;
  Switch31: TSwitchNode;
  Group32: TGroupNode;
  Shape33: TShapeNode;
  Text35: TTextNode;
  Group36: TGroupNode;
  Shape37: TShapeNode;
  Text39: TTextNode;
  Group40: TGroupNode;
  Shape41: TShapeNode;
  Text43: TTextNode;
  Group44: TGroupNode;
  Shape45: TShapeNode;
  Text47: TTextNode;
  TouchSensor48: TTouchSensorNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Appearance51: TAppearanceNode;
  Material52: TMaterialNode;
  Box53: TBoxNode;
  Transform54: TTransformNode;
  Transform55: TTransformNode;
  Billboard56: TBillboardNode;
  Shape57: TShapeNode;
  Appearance58: TAppearanceNode;
  Material59: TMaterialNode;
  Text60: TTextNode;
  FontStyle61: TFontStyleNode;
  Transform62: TTransformNode;
  Shape63: TShapeNode;
  Appearance64: TAppearanceNode;
  Material65: TMaterialNode;
  Box66: TBoxNode;
  Switch67: TSwitchNode;
  Group68: TGroupNode;
  Sound69: TSoundNode;
  AudioClip70: TAudioClipNode;
  Group71: TGroupNode;
  Sound72: TSoundNode;
  AudioClip73: TAudioClipNode;
  TouchSensor74: TTouchSensorNode;
  Transform75: TTransformNode;
  Switch76: TSwitchNode;
  Group77: TGroupNode;
  Shape78: TShapeNode;
  Text80: TTextNode;
  FontStyle81: TFontStyleNode;
  Sound82: TSoundNode;
  AudioClip83: TAudioClipNode;
  Group84: TGroupNode;
  Shape85: TShapeNode;
  Text87: TTextNode;
  FontStyle88: TFontStyleNode;
  Sound89: TSoundNode;
  AudioClip90: TAudioClipNode;
  Group91: TGroupNode;
  Shape92: TShapeNode;
  Text94: TTextNode;
  FontStyle95: TFontStyleNode;
  Sound96: TSoundNode;
  AudioClip97: TAudioClipNode;
  Transform98: TTransformNode;
  Transform99: TTransformNode;
  Transform100: TTransformNode;
  Transform102: TTransformNode;
  Shape103: TShapeNode;
  Appearance104: TAppearanceNode;
  ImageTexture105: TImageTextureNode;
  Box106: TBoxNode;
  Transform107: TTransformNode;
  Transform109: TTransformNode;
  Transform111: TTransformNode;
  Transform113: TTransformNode;
  Transform115: TTransformNode;
  Transform116: TTransformNode;
  Transform118: TTransformNode;
  Shape119: TShapeNode;
  Box121: TBoxNode;
  Transform122: TTransformNode;
  Transform123: TTransformNode;
  Shape124: TShapeNode;
  Extrusion126: TExtrusionNode;
  Transform127: TTransformNode;
  Transform128: TTransformNode;
  Shape129: TShapeNode;
  Box131: TBoxNode;
  Transform132: TTransformNode;
  Shape133: TShapeNode;
  Box135: TBoxNode;
  Transform136: TTransformNode;
  Shape137: TShapeNode;
  Appearance138: TAppearanceNode;
  Material139: TMaterialNode;
  Extrusion140: TExtrusionNode;
  Transform141: TTransformNode;
  Shape142: TShapeNode;
  Appearance143: TAppearanceNode;
  Sphere145: TSphereNode;
  Transform146: TTransformNode;
  Shape147: TShapeNode;
  Appearance148: TAppearanceNode;
  Material149: TMaterialNode;
  Cylinder150: TCylinderNode;
  Transform151: TTransformNode;
  Transform153: TTransformNode;
  Shape154: TShapeNode;
  Sphere156: TSphereNode;
  Transform157: TTransformNode;
  Transform158: TTransformNode;
  Shape159: TShapeNode;
  Extrusion161: TExtrusionNode;
  Transform162: TTransformNode;
  Transform163: TTransformNode;
  Transform165: TTransformNode;
  Shape166: TShapeNode;
  Sphere168: TSphereNode;
  Transform169: TTransformNode;
  Transform170: TTransformNode;
  Transform171: TTransformNode;
  Shape172: TShapeNode;
  Extrusion174: TExtrusionNode;
  Shape175: TShapeNode;
  Extrusion177: TExtrusionNode;
  Transform178: TTransformNode;
  Transform179: TTransformNode;
  Transform180: TTransformNode;
  Transform181: TTransformNode;
  Transform182: TTransformNode;
  Shape183: TShapeNode;
  Appearance184: TAppearanceNode;
  Material185: TMaterialNode;
  Extrusion186: TExtrusionNode;
  Transform187: TTransformNode;
  Transform189: TTransformNode;
  Shape190: TShapeNode;
  Sphere192: TSphereNode;
  Transform193: TTransformNode;
  Transform195: TTransformNode;
  Transform197: TTransformNode;
  Shape198: TShapeNode;
  Sphere200: TSphereNode;
  Transform201: TTransformNode;
  Shape202: TShapeNode;
  Extrusion204: TExtrusionNode;
  TouchSensor205: TTouchSensorNode;
  Transform206: TTransformNode;
  Switch207: TSwitchNode;
  Group208: TGroupNode;
  Transform209: TTransformNode;
  Shape210: TShapeNode;
  Appearance211: TAppearanceNode;
  Material212: TMaterialNode;
  Sphere213: TSphereNode;
  Group214: TGroupNode;
  Transform215: TTransformNode;
  Inline216: TInlineNode;
  Group217: TGroupNode;
  Transform218: TTransformNode;
  Inline219: TInlineNode;
  Transform220: TTransformNode;
  Shape221: TShapeNode;
  Appearance222: TAppearanceNode;
  Material223: TMaterialNode;
  Cylinder224: TCylinderNode;
  Transform225: TTransformNode;
  Transform226: TTransformNode;
  Shape227: TShapeNode;
  Box229: TBoxNode;
  Transform230: TTransformNode;
  Shape231: TShapeNode;
  Box233: TBoxNode;
  Transform234: TTransformNode;
  Shape235: TShapeNode;
  Appearance236: TAppearanceNode;
  Material237: TMaterialNode;
  Cylinder238: TCylinderNode;
  Transform239: TTransformNode;
  Shape240: TShapeNode;
  Appearance241: TAppearanceNode;
  Material242: TMaterialNode;
  Cylinder243: TCylinderNode;
  Transform244: TTransformNode;
  Transform245: TTransformNode;
  Transform247: TTransformNode;
  Shape248: TShapeNode;
  Appearance249: TAppearanceNode;
  Material250: TMaterialNode;
  Cylinder251: TCylinderNode;
  Transform252: TTransformNode;
  Transform254: TTransformNode;
  Transform256: TTransformNode;
  Transform262: TTransformNode;
  Transform264: TTransformNode;
  Transform265: TTransformNode;
  Transform267: TTransformNode;
  Transform269: TTransformNode;
  Shape270: TShapeNode;
  Box272: TBoxNode;
  Transform273: TTransformNode;
  Shape274: TShapeNode;
  Cylinder276: TCylinderNode;
  Shape277: TShapeNode;
  Sphere279: TSphereNode;
  Transform280: TTransformNode;
  Shape281: TShapeNode;
  Sphere283: TSphereNode;
  Transform284: TTransformNode;
  Transform287: TTransformNode;
  Transform289: TTransformNode;
  Transform291: TTransformNode;
  Transform294: TTransformNode;
  Transform296: TTransformNode;
  Transform299: TTransformNode;
  Transform301: TTransformNode;
  Transform302: TTransformNode;
  Viewpoint303: TViewpointNode;
  Transform305: TTransformNode;
  Transform308: TTransformNode;
  Shape309: TShapeNode;
  Appearance310: TAppearanceNode;
  Material311: TMaterialNode;
  Box312: TBoxNode;
  Transform313: TTransformNode;
  Transform316: TTransformNode;
  Shape317: TShapeNode;
  Appearance318: TAppearanceNode;
  Material319: TMaterialNode;
  Box320: TBoxNode;
  Transform321: TTransformNode;
  Transform323: TTransformNode;
  Viewpoint324: TViewpointNode;
  Transform325: TTransformNode;
  Transform326: TTransformNode;
  Viewpoint327: TViewpointNode;
  Transform328: TTransformNode;
  Transform329: TTransformNode;
  Viewpoint330: TViewpointNode;
  Script331: TScriptNode;
  FieldVal332: TX3DEvent;
  FieldVal333: TX3DEvent;
  FieldVal334: TX3DEvent;
  CompiledScript331List: array of TScript331Script;
  Script335: TScriptNode;
  FieldVal336: TX3DEvent;
  FieldVal337: TX3DEvent;
  FieldVal338: TX3DEvent;
  CompiledScript335List: array of TScript335Script;
  Script339: TScriptNode;
  FieldVal340: TX3DEvent;
  FieldVal341: TX3DEvent;
  CompiledScript339List: array of TScript339Script;
  Script342: TScriptNode;
  FieldVal343: TX3DEvent;
  FieldVal344: TX3DEvent;
  FieldVal345: TX3DEvent;
  FieldVal346: TSFFloat;
  FieldVal347: TSFFloat;
  FieldVal348: TX3DEvent;
  FieldVal349: TX3DEvent;
  CompiledScript342List: array of TScript342Script;
  TimeSensor350: TTimeSensorNode;
  PositionInterpolator351: TPositionInterpolatorNode;
  OrientationInterpolator352: TOrientationInterpolatorNode;
  PositionInterpolator353: TPositionInterpolatorNode;
  OrientationInterpolator354: TOrientationInterpolatorNode;
  PositionInterpolator355: TPositionInterpolatorNode;

constructor TScript331Script.Create(const AHandlerPrefix: String; const AEvent_whichchoice: TX3DEvent = nil; const AEvent_CounterWeight: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fwhichchoice := 0;
  FEvent_whichchoice := nil;
  FBack_whichchoice := TSFInt32.Create(nil, False, 'whichchoice', 0);
  FDirty_whichchoice := False;
  FCounterWeight := 0.0;
  FEvent_CounterWeight := nil;
  FBack_CounterWeight := TSFFloat.Create(nil, False, 'CounterWeight', 0.0);
  FDirty_CounterWeight := False;
  FEvent_whichchoice := AEvent_whichchoice;
  FEvent_CounterWeight := AEvent_CounterWeight;
end;

class function TScript331Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript331Script;
begin
  Result := TScript331Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('whichchoice'), AScriptNode.AnyEvent('CounterWeight'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript331Script.Destroy;
begin
  FreeAndNil(FBack_whichchoice);
  FreeAndNil(FBack_CounterWeight);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript331Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript331Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_whichchoice then
  begin
    FDirty_whichchoice := False;
    if FEvent_whichchoice <> nil then
    begin
      FBack_whichchoice.Value := Fwhichchoice;
      FEvent_whichchoice.Send(FBack_whichchoice, Time);
    end;
  end;
  if FDirty_CounterWeight then
  begin
    FDirty_CounterWeight := False;
    if FEvent_CounterWeight <> nil then
    begin
      FBack_CounterWeight.Value := FCounterWeight;
      FEvent_CounterWeight.Send(FBack_CounterWeight, Time);
    end;
  end;
end;

function TScript331Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript331Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript331Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript331Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript331Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript331Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript331Script.JsSpeechCancel;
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

function TScript331Script.JsSetTimeout(const AKind: TScript331Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript331Script.JsClearTimeout(const AId: Integer);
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

function TScript331Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript331Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript331Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript331Script.Consume(const E: String);
begin
end;

procedure TScript331Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript331Script_JsTimer;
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
      TScript331Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript331Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript331Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript331Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_boolean', {$ifdef FPC}@{$endif}Set_boolean);
end;

procedure TScript331Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Fwhichchoice := 0;
  FDirty_whichchoice := True;
  FCounterWeight := 100;
  FDirty_CounterWeight := True;
  FlushOutputs(Time);
end;

procedure TScript331Script.Set_boolean(Value: TX3DField; const Time: TX3DTime);
begin
  if (TSFBool(Value)).Value = False then
  begin
    Exit;
  end;
  Fwhichchoice := Fwhichchoice + 1;
  FDirty_whichchoice := True;
  if Fwhichchoice = 0 then
  begin
    FCounterWeight := 50.00;
    FDirty_CounterWeight := True;
  end;
  if Fwhichchoice = 1 then
  begin
    FCounterWeight := 500.00;
    FDirty_CounterWeight := True;
  end;
  if Fwhichchoice = 2 then
  begin
    FCounterWeight := 1000.00;
    FDirty_CounterWeight := True;
  end;
  if Fwhichchoice = 3 then
  begin
    FCounterWeight := 10000.00;
    FDirty_CounterWeight := True;
  end;
  if Fwhichchoice = 4 then
  begin
    Fwhichchoice := 0;
    FDirty_whichchoice := True;
    FCounterWeight := 50;
    FDirty_CounterWeight := True;
  end;
  WriteLn('CounterWeight =' + FloatToStr(FCounterWeight));
  FlushOutputs(Time);
end;

constructor TScript335Script.Create(const AHandlerPrefix: String; const AEvent_whichchoice: TX3DEvent = nil; const AEvent_ProjectileWeight: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fwhichchoice := 0;
  FEvent_whichchoice := nil;
  FBack_whichchoice := TSFInt32.Create(nil, False, 'whichchoice', 0);
  FDirty_whichchoice := False;
  FProjectileWeight := 0.0;
  FEvent_ProjectileWeight := nil;
  FBack_ProjectileWeight := TSFFloat.Create(nil, False, 'ProjectileWeight', 0.0);
  FDirty_ProjectileWeight := False;
  FEvent_whichchoice := AEvent_whichchoice;
  FEvent_ProjectileWeight := AEvent_ProjectileWeight;
end;

class function TScript335Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript335Script;
begin
  Result := TScript335Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('whichchoice'), AScriptNode.AnyEvent('ProjectileWeight'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript335Script.Destroy;
begin
  FreeAndNil(FBack_whichchoice);
  FreeAndNil(FBack_ProjectileWeight);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript335Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript335Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_whichchoice then
  begin
    FDirty_whichchoice := False;
    if FEvent_whichchoice <> nil then
    begin
      FBack_whichchoice.Value := Fwhichchoice;
      FEvent_whichchoice.Send(FBack_whichchoice, Time);
    end;
  end;
  if FDirty_ProjectileWeight then
  begin
    FDirty_ProjectileWeight := False;
    if FEvent_ProjectileWeight <> nil then
    begin
      FBack_ProjectileWeight.Value := FProjectileWeight;
      FEvent_ProjectileWeight.Send(FBack_ProjectileWeight, Time);
    end;
  end;
end;

function TScript335Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript335Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript335Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript335Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript335Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript335Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript335Script.JsSpeechCancel;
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

function TScript335Script.JsSetTimeout(const AKind: TScript335Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript335Script.JsClearTimeout(const AId: Integer);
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

function TScript335Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript335Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript335Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript335Script.Consume(const E: String);
begin
end;

procedure TScript335Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript335Script_JsTimer;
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
      TScript335Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript335Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript335Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript335Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_boolean', {$ifdef FPC}@{$endif}Set_boolean);
end;

procedure TScript335Script.Set_boolean(Value: TX3DField; const Time: TX3DTime);
begin
  if (TSFBool(Value)).Value = False then
  begin
    Exit;
  end;
  Fwhichchoice := Fwhichchoice + 1;
  FDirty_whichchoice := True;
  if Fwhichchoice = 0 then
  begin
    FProjectileWeight := 10.00;
    FDirty_ProjectileWeight := True;
  end;
  if Fwhichchoice = 1 then
  begin
    FProjectileWeight := 1000.00;
    FDirty_ProjectileWeight := True;
  end;
  if Fwhichchoice = 2 then
  begin
    FProjectileWeight := 5;
    FDirty_ProjectileWeight := True;
  end;
  if Fwhichchoice = 3 then
  begin
    Fwhichchoice := 0;
    FDirty_whichchoice := True;
    FProjectileWeight := 10.00;
    FDirty_ProjectileWeight := True;
  end;
  WriteLn('Projectile Weight' + FloatToStr(FProjectileWeight));
  FlushOutputs(Time);
end;

constructor TScript339Script.Create(const AHandlerPrefix: String; const AEvent_whichchoice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fwhichchoice := 0;
  FEvent_whichchoice := nil;
  FBack_whichchoice := TSFInt32.Create(nil, False, 'whichchoice', 0);
  FDirty_whichchoice := False;
  FEvent_whichchoice := AEvent_whichchoice;
end;

class function TScript339Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript339Script;
begin
  Result := TScript339Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('whichchoice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript339Script.Destroy;
begin
  FreeAndNil(FBack_whichchoice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript339Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript339Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_whichchoice then
  begin
    FDirty_whichchoice := False;
    if FEvent_whichchoice <> nil then
    begin
      FBack_whichchoice.Value := Fwhichchoice;
      FEvent_whichchoice.Send(FBack_whichchoice, Time);
    end;
  end;
end;

function TScript339Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript339Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript339Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript339Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript339Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript339Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript339Script.JsSpeechCancel;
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

function TScript339Script.JsSetTimeout(const AKind: TScript339Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript339Script.JsClearTimeout(const AId: Integer);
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

function TScript339Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript339Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript339Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript339Script.Consume(const E: String);
begin
end;

procedure TScript339Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript339Script_JsTimer;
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
      TScript339Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript339Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript339Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_boolean', {$ifdef FPC}@{$endif}Set_boolean);
end;

procedure TScript339Script.Set_boolean(Value: TX3DField; const Time: TX3DTime);
begin
  if (TSFBool(Value)).Value = False then
  begin
    Exit;
  end;
  Fwhichchoice := Fwhichchoice + 1;
  FDirty_whichchoice := True;
  if Fwhichchoice = 2 then
  begin
    Fwhichchoice := 0;
    FDirty_whichchoice := True;
  end;
  FlushOutputs(Time);
end;

constructor TScript342Script.Create(const AHandlerPrefix: String; const AField_MassCounterWeight: TSFFloat = nil; const AField_MassProjectileWeight: TSFFloat = nil; const AEvent_transparent: TX3DEvent = nil; const AEvent_value_changed: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FMassCounterWeight := 0.0;
  FMassProjectileWeight := 0.0;
  Ftransparent := Vector3(0, 0, 0);
  FEvent_transparent := nil;
  FBack_transparent := TSFVec3f.Create(nil, False, 'transparent', Vector3(0, 0, 0));
  FDirty_transparent := False;
  Fvalue_changed := Vector3(0, 0, 0);
  FEvent_value_changed := nil;
  FBack_value_changed := TSFVec3f.Create(nil, False, 'value_changed', Vector3(0, 0, 0));
  FDirty_value_changed := False;
  if AField_MassCounterWeight <> nil then FMassCounterWeight := AField_MassCounterWeight.Value;
  if AField_MassProjectileWeight <> nil then FMassProjectileWeight := AField_MassProjectileWeight.Value;
  FEvent_transparent := AEvent_transparent;
  FEvent_value_changed := AEvent_value_changed;
end;

class function TScript342Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript342Script;
begin
  Result := TScript342Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('MassCounterWeight') as TSFFloat, AScriptNode.FieldOrEvent('MassProjectileWeight') as TSFFloat, AScriptNode.AnyEvent('transparent'), AScriptNode.AnyEvent('value_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript342Script.Destroy;
begin
  FreeAndNil(FBack_transparent);
  FreeAndNil(FBack_value_changed);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript342Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript342Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_transparent then
  begin
    FDirty_transparent := False;
    if FEvent_transparent <> nil then
    begin
      FBack_transparent.Value := Ftransparent;
      FEvent_transparent.Send(FBack_transparent, Time);
    end;
  end;
  if FDirty_value_changed then
  begin
    FDirty_value_changed := False;
    if FEvent_value_changed <> nil then
    begin
      FBack_value_changed.Value := Fvalue_changed;
      FEvent_value_changed.Send(FBack_value_changed, Time);
    end;
  end;
end;

function TScript342Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript342Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript342Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript342Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript342Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript342Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript342Script.JsSpeechCancel;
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

function TScript342Script.JsSetTimeout(const AKind: TScript342Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript342Script.JsClearTimeout(const AId: Integer);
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

function TScript342Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript342Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript342Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript342Script.Consume(const E: String);
begin
end;

procedure TScript342Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript342Script_JsTimer;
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
      TScript342Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript342Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript342Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript342Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_MassProjectileWeight', {$ifdef FPC}@{$endif}Set_MassProjectileWeight);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_MassCounterWeight', {$ifdef FPC}@{$endif}Set_MassCounterWeight);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript342Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FMassCounterWeight := 100;
  FMassProjectileWeight := 10;
  WriteLn('MassCounterWeight =' + FloatToStr(FMassCounterWeight));
  WriteLn('MassProjectileWeight =' + FloatToStr(FMassProjectileWeight));
  FlushOutputs(Time);
end;

procedure TScript342Script.Set_MassProjectileWeight(Value: TX3DField; const Time: TX3DTime);
begin
  FMassProjectileWeight := (TSFFloat(Value)).Value;
  WriteLn('new MassProjectileWeight =' + FloatToStr(FMassProjectileWeight));
  FlushOutputs(Time);
end;

procedure TScript342Script.Set_MassCounterWeight(Value: TX3DField; const Time: TX3DTime);
begin
  FMassCounterWeight := (TSFFloat(Value)).Value;
  WriteLn('new MassCounterWeight =' + FloatToStr(FMassCounterWeight));
  FlushOutputs(Time);
end;

procedure TScript342Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  TrebuchetHeight: Integer;
  Height: Integer;
  x: Single;
  y: Single;
  z: Integer;
begin
  TrebuchetHeight := 45;
  Height := 25;
  x := 2 * FMassCounterWeight / FMassProjectileWeight * Height * (TSFFloat(Value)).Value - 0.5 * TrebuchetHeight;
  y := FMassCounterWeight / FMassProjectileWeight * Height * Sin((TSFFloat(Value)).Value * 3.14);
  z := 0;
  Ftransparent := Vector3(1, 1, 1);
  FDirty_transparent := True;
  if y < 1.5 * TrebuchetHeight then
  begin
    if x < TrebuchetHeight then
    begin
      x := x - 10;
      y := y + 1;
      Ftransparent := Vector3(0.01, 0.01, 0.01);
      FDirty_transparent := True;
    end;
  end;
  Fvalue_changed := Vector3(x, y, z);
  FDirty_value_changed := True;
  WriteLn('x=' + FloatToStr(Fvalue_changed.X) + ' y=' + FloatToStr(Fvalue_changed.Y) + ' z=' + FloatToStr(Fvalue_changed.Z));
  FlushOutputs(Time);
end;

procedure TTrebuchetScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script331_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript331List);
    Prefix := 'Script331_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_boolean=' + Prefix + 'set_boolean']);
    SetLength(CompiledScript331List, Idx + 1);
    CompiledScript331List[Idx] := TScript331Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script335_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript335List);
    Prefix := 'Script335_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_boolean=' + Prefix + 'set_boolean']);
    SetLength(CompiledScript335List, Idx + 1);
    CompiledScript335List[Idx] := TScript335Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script339_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript339List);
    Prefix := 'Script339_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_boolean=' + Prefix + 'set_boolean']);
    SetLength(CompiledScript339List, Idx + 1);
    CompiledScript339List[Idx] := TScript339Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script342_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript342List);
    Prefix := 'Script342_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_MassProjectileWeight=' + Prefix + 'set_MassProjectileWeight' + LineEnding +
      'set_MassCounterWeight=' + Prefix + 'set_MassCounterWeight' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript342List, Idx + 1);
    CompiledScript342List[Idx] := TScript342Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitTrebuchetPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'Trebuchet.x3d';
X3D0.Meta['description'] := 'Working model of a 14th century Trebuchet Catapult.';
X3D0.Meta['creator'] := 'LT Joe Roth';
X3D0.Meta['created'] := '20 June 2001';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:10:39 GMT';
X3D0.Meta['version'] := '7.8';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/StudentProjects/Trebuchet.x3d';
X3D0.Meta['reference'] := 'http://trebuchet.com';
X3D0.Meta['reference'] := 'http://members.home.net/dimona';
X3D0.Meta['subject'] := 'trebuchet catapult Monty Python';
X3D0.Meta['reference'] := 'Permission granted for use of the VRML chicken I own a copy of Monty Python and the Holy Grail I have requested permission to use for non profit use. No response received. I will use the sound clips under "Fair Use" clause of the DMCA';
X3D0.Meta['reference'] := 'https://www.web3d.org/WorkingGroups/media/textures/nature/leaves_5.jpg.htm';
X3D0.Meta['reference'] := 'http://www.revemonde.net/UniversalMedia/textures/nature/leaves_5.jpg.htm';
Group15 := TGroupNode.Create;
WorldInfo16 := TWorldInfoNode.Create;
WorldInfo16.Title := 'Trebuchet.x3d';
Group15.FdChildren.Add(WorldInfo16);
Background17 := TBackgroundNode.Create;
Background17.SetFrontUrl(['https://www.web3d.org/WorkingGroups/media/textures/panoramas/meadow_2_front.jpg']);
Background17.SetBackUrl(['https://www.web3d.org/WorkingGroups/media/textures/panoramas/meadow_2_back.jpg']);
Background17.SetLeftUrl(['https://www.web3d.org/WorkingGroups/media/textures/panoramas/meadow_2_left.jpg']);
Background17.SetRightUrl(['https://www.web3d.org/WorkingGroups/media/textures/panoramas/meadow_2_right.jpg']);
Background17.SetTopUrl(['https://www.web3d.org/WorkingGroups/media/textures/panoramas/meadow_2_top.jpg']);
Background17.SetBottomUrl(['https://www.web3d.org/WorkingGroups/media/textures/panoramas/meadow_2_bottom.jpg']);
Background17.SetSkyAngle([1.309, 1.57079]);
Background17.SetSkyColor([Vector3(0, 0.2, 0.7), Vector3(0, 0.5, 1), Vector3(1, 1, 1)]);
Background17.SetGroundAngle([1.309, 1.570796]);
Background17.SetGroundColor([Vector3(0.1, 0.1, 0), Vector3(0.4, 0.25, 0.2), Vector3(0.6, 0.6, 0.6)]);
Group15.FdChildren.Add(Background17);
Sound18 := TSoundNode.Create;
Sound18.MaxBack := 1000;
Sound18.MaxFront := 1000;
AudioClip19 := TAudioClipNode.Create;
AudioClip19.X3DName := 'HolyGrail';
AudioClip19.Description := 'HolyGrail';
AudioClip19.SetUrl(['holygral.mp3', 'http://www.nps.navy.mil/code32/vrml/holygral.mp3']);
end;

procedure InitTrebuchetPart1;
begin
AudioClip19.Loop := True;
Sound18.Source := AudioClip19;
Group15.FdChildren.Add(Sound18);
Shape20 := TShapeNode.Create;
Appearance21 := TAppearanceNode.Create;
ImageTexture22 := TImageTextureNode.Create;
ImageTexture22.SetUrl(['grass.jpg', 'https://www.web3d.org/x3d/content/examples/Basic/StudentProjects/grass.jpg']);
Appearance21.Texture := ImageTexture22;
Shape20.Appearance := Appearance21;
Box23 := TBoxNode.Create;
Box23.Size := Vector3(10000, 1, 10000);
Shape20.Geometry := Box23;
Group15.FdChildren.Add(Shape20);
Transform24 := TTransformNode.Create;
Transform24.Translation := Vector3(10.5, 6.5, 4.5);
Transform24.Rotation := Vector4(0, 1, 0, 1.57);
Transform24.Scale := Vector3(0.5, 0.5, 0.5);
Shape25 := TShapeNode.Create;
Appearance26 := TAppearanceNode.Create;
Appearance26.X3DName := 'TextAppearance';
Material27 := TMaterialNode.Create;
Material27.DiffuseColor := Vector3(1, 0, 0);
Material27.EmissiveColor := Vector3(1, 1, 0);
Appearance26.Material := Material27;
Shape25.Appearance := Appearance26;
Text28 := TTextNode.Create;
Text28.SetText(['Click Sling to Select Projectile']);
FontStyle29 := TFontStyleNode.Create;
Text28.FontStyle := FontStyle29;
Shape25.Geometry := Text28;
Transform24.FdChildren.Add(Shape25);
Group15.FdChildren.Add(Transform24);
Transform30 := TTransformNode.Create;
Transform30.Translation := Vector3(11, 5.5, 6);
Transform30.Rotation := Vector4(0, 1, 0, 1.57);
Transform30.Scale := Vector3(0.5, 0.5, 0.5);
Switch31 := TSwitchNode.Create;
Switch31.X3DName := 'Weight';
Switch31.WhichChoice := 0;
Group32 := TGroupNode.Create;
end;

procedure InitTrebuchetPart2;
begin
Shape33 := TShapeNode.Create;
Shape33.Appearance := Appearance26;
Text35 := TTextNode.Create;
Text35.SetText(['Click Here to Change Counter Weight (50 lbs)']);
Shape33.Geometry := Text35;
Group32.FdChildren.Add(Shape33);
Switch31.FdChildren.Add(Group32);
Group36 := TGroupNode.Create;
Shape37 := TShapeNode.Create;
Shape37.Appearance := Appearance26;
Text39 := TTextNode.Create;
Text39.SetText(['Click Here to Change Counter Weight (500 lbs)']);
Shape37.Geometry := Text39;
Group36.FdChildren.Add(Shape37);
Switch31.FdChildren.Add(Group36);
Group40 := TGroupNode.Create;
Shape41 := TShapeNode.Create;
Shape41.Appearance := Appearance26;
Text43 := TTextNode.Create;
Text43.SetText(['Click Here to Change Counter Weight (1000 lbs)']);
Shape41.Geometry := Text43;
Group40.FdChildren.Add(Shape41);
Switch31.FdChildren.Add(Group40);
Group44 := TGroupNode.Create;
Shape45 := TShapeNode.Create;
Shape45.Appearance := Appearance26;
Text47 := TTextNode.Create;
Text47.SetText(['Click Here to Change Counter Weight (10000 lbs)']);
Shape45.Geometry := Text47;
Group44.FdChildren.Add(Shape45);
Switch31.FdChildren.Add(Group44);
Transform30.FdChildren.Add(Switch31);
TouchSensor48 := TTouchSensorNode.Create;
TouchSensor48.X3DName := 'weightselector';
TouchSensor48.Description := 'weight selector';
Transform30.FdChildren.Add(TouchSensor48);
Transform49 := TTransformNode.Create;
Transform49.Translation := Vector3(8, 0, 0);
Shape50 := TShapeNode.Create;
Appearance51 := TAppearanceNode.Create;
end;

procedure InitTrebuchetPart3;
begin
Material52 := TMaterialNode.Create;
Material52.Transparency := 1;
Appearance51.Material := Material52;
Shape50.Appearance := Appearance51;
Box53 := TBoxNode.Create;
Box53.Size := Vector3(20, 1, 1);
Shape50.Geometry := Box53;
Transform49.FdChildren.Add(Shape50);
Transform30.FdChildren.Add(Transform49);
Group15.FdChildren.Add(Transform30);
Transform54 := TTransformNode.Create;
Transform54.Translation := Vector3(10, 0.5, 4.5);
Transform54.Rotation := Vector4(0, 1, 0, 1.57);
Transform55 := TTransformNode.Create;
Transform55.X3DName := 'launch';
Transform55.Translation := Vector3(0, 2, 5);
Billboard56 := TBillboardNode.Create;
Shape57 := TShapeNode.Create;
Appearance58 := TAppearanceNode.Create;
Material59 := TMaterialNode.Create;
Material59.DiffuseColor := Vector3(1, 0, 0);
Appearance58.Material := Material59;
Shape57.Appearance := Appearance58;
Text60 := TTextNode.Create;
Text60.SetText(['LAUNCH']);
FontStyle61 := TFontStyleNode.Create;
Text60.FontStyle := FontStyle61;
Shape57.Geometry := Text60;
Billboard56.FdChildren.Add(Shape57);
Transform62 := TTransformNode.Create;
Transform62.Translation := Vector3(2, 0.3, 0);
Shape63 := TShapeNode.Create;
Appearance64 := TAppearanceNode.Create;
Material65 := TMaterialNode.Create;
Material65.Transparency := 1;
Appearance64.Material := Material65;
Shape63.Appearance := Appearance64;
Box66 := TBoxNode.Create;
Box66.Size := Vector3(5, 1, 1);
Shape63.Geometry := Box66;
end;

procedure InitTrebuchetPart4;
begin
Transform62.FdChildren.Add(Shape63);
Billboard56.FdChildren.Add(Transform62);
Switch67 := TSwitchNode.Create;
Switch67.X3DName := 'PigdogMonk';
Group68 := TGroupNode.Create;
Sound69 := TSoundNode.Create;
Sound69.MaxBack := 1000;
Sound69.MaxFront := 1000;
AudioClip70 := TAudioClipNode.Create;
AudioClip70.X3DName := 'PigDogSound';
AudioClip70.Description := 'PigDogSound';
AudioClip70.SetUrl(['pigdog.wav', 'http://www.nps.navy.mil/code32/vrml/pigdog.wav']);
Sound69.Source := AudioClip70;
Group68.FdChildren.Add(Sound69);
Switch67.FdChildren.Add(Group68);
Group71 := TGroupNode.Create;
Sound72 := TSoundNode.Create;
Sound72.MaxBack := 1000;
Sound72.MaxFront := 1000;
AudioClip73 := TAudioClipNode.Create;
AudioClip73.X3DName := 'MonkSound';
AudioClip73.Description := 'MonkSound';
AudioClip73.SetUrl(['monks.wav', 'http://www.nps.navy.mil/code32/vrml/monks.wav']);
Sound72.Source := AudioClip73;
Group71.FdChildren.Add(Sound72);
Switch67.FdChildren.Add(Group71);
Billboard56.FdChildren.Add(Switch67);
Transform55.FdChildren.Add(Billboard56);
TouchSensor74 := TTouchSensorNode.Create;
TouchSensor74.X3DName := 'Launch';
TouchSensor74.Description := 'launch!';
Transform55.FdChildren.Add(TouchSensor74);
Transform54.FdChildren.Add(Transform55);
Transform75 := TTransformNode.Create;
Switch76 := TSwitchNode.Create;
Switch76.X3DName := 'projectilename';
Switch76.WhichChoice := 0;
Group77 := TGroupNode.Create;
Shape78 := TShapeNode.Create;
Shape78.Appearance := Appearance26;
end;

procedure InitTrebuchetPart5;
begin
Text80 := TTextNode.Create;
Text80.SetText(['Bowling Ball (10 lbs)']);
FontStyle81 := TFontStyleNode.Create;
FontStyle81.Size := 0.5;
Text80.FontStyle := FontStyle81;
Shape78.Geometry := Text80;
Group77.FdChildren.Add(Shape78);
Sound82 := TSoundNode.Create;
Sound82.MaxBack := 1000;
Sound82.MaxFront := 1000;
Sound82.Priority := 1;
AudioClip83 := TAudioClipNode.Create;
AudioClip83.X3DName := 'HolyHandGrenadeSound';
AudioClip83.Description := 'HolyHandGrenadeSound';
AudioClip83.SetUrl(['grenade.wav', 'http://www.nps.navy.mil/code32/vrml/grenade.wav']);
Sound82.Source := AudioClip83;
Group77.FdChildren.Add(Sound82);
Switch76.FdChildren.Add(Group77);
Group84 := TGroupNode.Create;
Shape85 := TShapeNode.Create;
Shape85.Appearance := Appearance26;
Text87 := TTextNode.Create;
Text87.SetText(['Cow (1000 lbs)']);
FontStyle88 := TFontStyleNode.Create;
FontStyle88.Size := 0.5;
Text87.FontStyle := FontStyle88;
Shape85.Geometry := Text87;
Group84.FdChildren.Add(Shape85);
Sound89 := TSoundNode.Create;
Sound89.MaxBack := 1000;
Sound89.MaxFront := 1000;
AudioClip90 := TAudioClipNode.Create;
AudioClip90.X3DName := 'CowSound';
AudioClip90.Description := 'CowSound';
AudioClip90.SetUrl(['lavache.wav', 'http://www.nps.navy.mil/code32/vrml/lavache.wav']);
Sound89.Source := AudioClip90;
Group84.FdChildren.Add(Sound89);
Switch76.FdChildren.Add(Group84);
Group91 := TGroupNode.Create;
Shape92 := TShapeNode.Create;
end;

procedure InitTrebuchetPart6;
begin
Shape92.Appearance := Appearance26;
Text94 := TTextNode.Create;
Text94.SetText(['Chicken (5 lbs)']);
FontStyle95 := TFontStyleNode.Create;
FontStyle95.Size := 0.5;
Text94.FontStyle := FontStyle95;
Shape92.Geometry := Text94;
Group91.FdChildren.Add(Shape92);
Sound96 := TSoundNode.Create;
Sound96.MaxBack := 1000;
Sound96.MaxFront := 1000;
Sound96.Priority := 1;
AudioClip97 := TAudioClipNode.Create;
AudioClip97.X3DName := 'HamsterSound';
AudioClip97.Description := 'HamsterSound';
AudioClip97.SetUrl(['hamster.wav', 'http://www.nps.navy.mil/code32/vrml/hamster.wav']);
Sound96.Source := AudioClip97;
Group91.FdChildren.Add(Sound96);
Switch76.FdChildren.Add(Group91);
Transform75.FdChildren.Add(Switch76);
Transform54.FdChildren.Add(Transform75);
Group15.FdChildren.Add(Transform54);
Transform98 := TTransformNode.Create;
Transform98.Rotation := Vector4(0, 1, 0, -1.67);
Transform99 := TTransformNode.Create;
Transform99.X3DName := 'aft';
Transform99.Translation := Vector3(5, 5, 15);
Transform100 := TTransformNode.Create;
Transform100.Translation := Vector3(-2.5, -4.5, -2);
Transform100.FdChildren.Add(Transform55);
Transform99.FdChildren.Add(Transform100);
Transform98.FdChildren.Add(Transform99);
Group15.FdChildren.Add(Transform98);
Transform102 := TTransformNode.Create;
Transform102.Translation := Vector3(0, 3, 0);
Shape103 := TShapeNode.Create;
Shape103.X3DName := 'plank';
Appearance104 := TAppearanceNode.Create;
Appearance104.X3DName := 'wood';
ImageTexture105 := TImageTextureNode.Create;
end;

procedure InitTrebuchetPart7;
begin
ImageTexture105.X3DName := 'woodTexture';
ImageTexture105.SetUrl(['wood.gif', 'https://www.web3d.org/x3d/content/examples/Basic/StudentProjects/wood.gif']);
Appearance104.Texture := ImageTexture105;
Shape103.Appearance := Appearance104;
Box106 := TBoxNode.Create;
Box106.Size := Vector3(25, 1, 1);
Shape103.Geometry := Box106;
Transform102.FdChildren.Add(Shape103);
Transform107 := TTransformNode.Create;
Transform107.X3DName := 'angledsupport';
Transform107.Translation := Vector3(-5, 10, 0);
Transform107.Rotation := Vector4(0, 0, 1, 1);
Transform107.FdChildren.Add(Shape103);
Transform102.FdChildren.Add(Transform107);
Transform109 := TTransformNode.Create;
Transform109.X3DName := 'angledsupport2';
Transform109.Translation := Vector3(5, 10, 0);
Transform109.Rotation := Vector4(0, 0, 1, -1);
Transform109.FdChildren.Add(Shape103);
Transform102.FdChildren.Add(Transform109);
Transform111 := TTransformNode.Create;
Transform111.X3DName := 'verticalsupport';
Transform111.Translation := Vector3(0, 11, 0);
Transform111.Rotation := Vector4(0, 0, 1, 1.57);
Transform111.Scale := Vector3(0.9, 1, 1);
Transform111.FdChildren.Add(Shape103);
Transform102.FdChildren.Add(Transform111);
Transform113 := TTransformNode.Create;
Transform113.X3DName := 'horizontalsupport';
Transform113.Translation := Vector3(0, 10, 0);
Transform113.Scale := Vector3(0.4, 1, 1);
Transform113.FdChildren.Add(Shape103);
Transform102.FdChildren.Add(Transform113);
Transform115 := TTransformNode.Create;
Transform115.Translation := Vector3(0, 5, 10);
Transform115.Rotation := Vector4(0, 0, 1, 1.57);
Transform115.Scale := Vector3(0.6, 1, 1);
Transform116 := TTransformNode.Create;
Transform116.Rotation := Vector4(0, 1, 0, 0.4);
Transform116.FdChildren.Add(Shape103);
end;

procedure InitTrebuchetPart8;
begin
Transform115.FdChildren.Add(Transform116);
Transform102.FdChildren.Add(Transform115);
Transform118 := TTransformNode.Create;
Transform118.X3DName := 'panel';
Transform118.Translation := Vector3(0, 18.2, -0.3);
Shape119 := TShapeNode.Create;
Shape119.Appearance := Appearance104;
Box121 := TBoxNode.Create;
Box121.Size := Vector3(5, 5, 0.5);
Shape119.Geometry := Box121;
Transform118.FdChildren.Add(Shape119);
Transform102.FdChildren.Add(Transform118);
Transform122 := TTransformNode.Create;
Transform122.Translation := Vector3(0, 0.6, 2.5);
Transform122.Rotation := Vector4(1, 0, 0, -1.57);
Transform123 := TTransformNode.Create;
Transform123.Rotation := Vector4(0, 0, 1, 1.57);
Shape124 := TShapeNode.Create;
Shape124.Appearance := Appearance104;
Extrusion126 := TExtrusionNode.Create;
Extrusion126.BeginCap := False;
Extrusion126.EndCap := False;
Extrusion126.Solid := False;
Extrusion126.SetCrossSection([Vector2(1, -0.38), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, -0.38), Vector2(-1, -1.1), Vector2(1, -1.1), Vector2(1, -0.38)]);
Extrusion126.SetSpine([Vector3(0, 6, 0), Vector3(0, -11, 0)]);
Shape124.Geometry := Extrusion126;
Transform123.FdChildren.Add(Shape124);
Transform122.FdChildren.Add(Transform123);
Transform102.FdChildren.Add(Transform122);
Transform127 := TTransformNode.Create;
Transform127.X3DName := 'flinger';
Transform127.Translation := Vector3(-7, 18, 2.5);
Transform127.Rotation := Vector4(0, 0, 1, 0.82);
Transform127.Scale := Vector3(0.9, 1, 1);
Transform127.Center := Vector3(7, 0, 0);
Transform128 := TTransformNode.Create;
Shape129 := TShapeNode.Create;
Shape129.Appearance := Appearance104;
Box131 := TBoxNode.Create;
Box131.Size := Vector3(35, 1, 1);
end;

procedure InitTrebuchetPart9;
begin
Shape129.Geometry := Box131;
Transform128.FdChildren.Add(Shape129);
Transform132 := TTransformNode.Create;
Transform132.Translation := Vector3(7, 0, 0);
Shape133 := TShapeNode.Create;
Shape133.Appearance := Appearance104;
Box135 := TBoxNode.Create;
Box135.Size := Vector3(8, 2, 2);
Shape133.Geometry := Box135;
Transform132.FdChildren.Add(Shape133);
Transform128.FdChildren.Add(Transform132);
Transform127.FdChildren.Add(Transform128);
Transform136 := TTransformNode.Create;
Transform136.Translation := Vector3(-15, -1, 0);
Transform136.Rotation := Vector4(1, 0, 0, 1.57);
Transform136.Scale := Vector3(0.2, 0.2, 0.2);
Shape137 := TShapeNode.Create;
Shape137.X3DName := 'Torus';
Appearance138 := TAppearanceNode.Create;
Material139 := TMaterialNode.Create;
Material139.SpecularColor := Vector3(1, 1, 1);
Appearance138.Material := Material139;
Shape137.Appearance := Appearance138;
Extrusion140 := TExtrusionNode.Create;
Extrusion140.BeginCap := False;
Extrusion140.EndCap := False;
Extrusion140.Convex := False;
Extrusion140.CreaseAngle := 1.57;
Extrusion140.SetCrossSection([Vector2(0.9, 0), Vector2(0.81, -0.34), Vector2(0.63, -0.63), Vector2(0.34, -0.83), Vector2(0, -0.9), Vector2(-0.34, -0.81), Vector2(-0.63, -0.63), Vector2(-0.81, -0.34), Vector2(-0.9, 0), Vector2(-0.81, 0.34), Vector2(-0.63, 0.63), Vector2(-0.34, 0.81), Vector2(0, 0.9), Vector2(0.38, 0.81), Vector2(0.63, 0.63), Vector2(0.81, 0.34), Vector2(0.9, 0)]);
Extrusion140.SetSpine([Vector3(2, 0, 0), Vector3(1.85, 0, 0.77), Vector3(1.41, 0, 1.41), Vector3(0.77, 0, 1.85), Vector3(0, 0, 2), Vector3(-0.77, 0, 1.85), Vector3(-1.41, 0, 1.41), Vector3(-1.85, 0, 0.77), Vector3(-2, 0, 0), Vector3(-1.85, 0, -0.77), Vector3(-1.41, 0, -1.41), Vector3(-0.77, 0, -1.85), Vector3(0, 0, -2), Vector3(0.77, 0, -1.85), Vector3(1.41, 0, -1.41), Vector3(1.85, 0, -0.77), Vector3(2, 0, 0)]);
Shape137.Geometry := Extrusion140;
Transform136.FdChildren.Add(Shape137);
Transform141 := TTransformNode.Create;
Transform141.Translation := Vector3(1, 0, 2);
Shape142 := TShapeNode.Create;
Appearance143 := TAppearanceNode.Create;
Appearance143.X3DName := 'rope';
Appearance143.Texture := ImageTexture105;
Shape142.Appearance := Appearance143;
Sphere145 := TSphereNode.Create;
end;

procedure InitTrebuchetPart10;
begin
Sphere145.Radius := 1.5;
Shape142.Geometry := Sphere145;
Transform141.FdChildren.Add(Shape142);
Transform136.FdChildren.Add(Transform141);
Transform127.FdChildren.Add(Transform136);
Transform146 := TTransformNode.Create;
Transform146.Translation := Vector3(-18.3, 0.3, 0);
Transform146.Rotation := Vector4(0, 0, 1, 1.2);
Transform146.Scale := Vector3(0.2, 0.2, 0.2);
Shape147 := TShapeNode.Create;
Appearance148 := TAppearanceNode.Create;
Material149 := TMaterialNode.Create;
Material149.SpecularColor := Vector3(1, 1, 1);
Appearance148.Material := Material149;
Shape147.Appearance := Appearance148;
Cylinder150 := TCylinderNode.Create;
Cylinder150.Height := 10;
Shape147.Geometry := Cylinder150;
Transform146.FdChildren.Add(Shape147);
Transform151 := TTransformNode.Create;
Transform151.Translation := Vector3(0, -2.5, 0);
Transform151.FdChildren.Add(Shape137);
Transform153 := TTransformNode.Create;
Transform153.Translation := Vector3(-2, 0, 0);
Shape154 := TShapeNode.Create;
Shape154.Appearance := Appearance143;
Sphere156 := TSphereNode.Create;
Sphere156.Radius := 1.5;
Shape154.Geometry := Sphere156;
Transform153.FdChildren.Add(Shape154);
Transform151.FdChildren.Add(Transform153);
Transform146.FdChildren.Add(Transform151);
Transform157 := TTransformNode.Create;
Transform157.Translation := Vector3(15, 55, -11);
Transform157.Rotation := Vector4(0, 0, 1, 1.2);
Transform158 := TTransformNode.Create;
Transform158.Scale := Vector3(5, 5, 5);
Shape159 := TShapeNode.Create;
Shape159.Appearance := Appearance143;
Extrusion161 := TExtrusionNode.Create;
end;

procedure InitTrebuchetPart11;
begin
Extrusion161.BeginCap := False;
Extrusion161.EndCap := False;
Extrusion161.Solid := False;
Extrusion161.CreaseAngle := 0.76;
Extrusion161.SetCrossSection([Vector2(0.1, 0), Vector2(0.092, -0.038), Vector2(0.071, -0.071), Vector2(0.038, -0.092), Vector2(0, -0.1), Vector2(-0.038, -0.092), Vector2(-0.071, -0.071), Vector2(-0.092, -0.038), Vector2(-0.1, 0), Vector2(-0.092, 0.038), Vector2(-0.071, 0.071), Vector2(-0.038, 0.092), Vector2(0, 0.1), Vector2(0.038, 0.092), Vector2(0.071, 0.071), Vector2(0.092, 0.038), Vector2(0.1, 0)]);
Extrusion161.SetSpine([Vector3(-15.2, 1.4, 2.2), Vector3(-12, -0.8, 2.2)]);
Shape159.Geometry := Extrusion161;
Transform158.FdChildren.Add(Shape159);
Transform157.FdChildren.Add(Transform158);
Transform146.FdChildren.Add(Transform157);
Transform127.FdChildren.Add(Transform146);
Transform162 := TTransformNode.Create;
Transform162.Translation := Vector3(-17, -4.5, 0);
Transform162.Rotation := Vector4(1, 0, 0, -1.7);
Transform163 := TTransformNode.Create;
Transform163.Scale := Vector3(0.2, 0.2, 0.2);
Transform163.FdChildren.Add(Shape137);
Transform165 := TTransformNode.Create;
Transform165.Translation := Vector3(-1, 0, 1.7);
Shape166 := TShapeNode.Create;
Shape166.Appearance := Appearance143;
Sphere168 := TSphereNode.Create;
Sphere168.Radius := 1.5;
Shape166.Geometry := Sphere168;
Transform165.FdChildren.Add(Shape166);
Transform163.FdChildren.Add(Transform165);
Transform162.FdChildren.Add(Transform163);
Transform127.FdChildren.Add(Transform162);
Transform169 := TTransformNode.Create;
Transform169.X3DName := 'RnS';
Transform170 := TTransformNode.Create;
Transform170.X3DName := 'ropes';
Transform171 := TTransformNode.Create;
Transform171.Translation := Vector3(7, -26, -2.5);
Transform171.Rotation := Vector4(0, 0, 1, -0.82);
Shape172 := TShapeNode.Create;
Shape172.Appearance := Appearance143;
Extrusion174 := TExtrusionNode.Create;
Extrusion174.BeginCap := False;
Extrusion174.EndCap := False;
end;

procedure InitTrebuchetPart12;
begin
Extrusion174.Solid := False;
Extrusion174.CreaseAngle := 0.76;
Extrusion174.SetCrossSection([Vector2(0.1, 0), Vector2(0.092, -0.038), Vector2(0.071, -0.071), Vector2(0.038, -0.092), Vector2(0, -0.1), Vector2(-0.038, -0.092), Vector2(-0.071, -0.071), Vector2(-0.092, -0.038), Vector2(-0.1, 0), Vector2(-0.092, 0.038), Vector2(-0.071, 0.071), Vector2(-0.038, 0.092), Vector2(0, 0.1), Vector2(0.038, 0.092), Vector2(0.071, 0.071), Vector2(0.092, 0.038), Vector2(0.1, 0)]);
Extrusion174.SetSpine([Vector3(-33, 0.9, 2.5), Vector3(-18.5, 1.9, 2.55)]);
Shape172.Geometry := Extrusion174;
Transform171.FdChildren.Add(Shape172);
Shape175 := TShapeNode.Create;
Shape175.Appearance := Appearance143;
Extrusion177 := TExtrusionNode.Create;
Extrusion177.BeginCap := False;
Extrusion177.EndCap := False;
Extrusion177.Solid := False;
Extrusion177.CreaseAngle := 0.76;
Extrusion177.SetCrossSection([Vector2(0.1, 0), Vector2(0.092, -0.038), Vector2(0.071, -0.071), Vector2(0.038, -0.092), Vector2(0, -0.1), Vector2(-0.038, -0.092), Vector2(-0.071, -0.071), Vector2(-0.092, -0.038), Vector2(-0.1, 0), Vector2(-0.092, 0.038), Vector2(-0.071, 0.071), Vector2(-0.038, 0.092), Vector2(0, 0.1), Vector2(0.038, 0.092), Vector2(0.071, 0.071), Vector2(0.092, 0.038), Vector2(0.1, 0)]);
Extrusion177.SetSpine([Vector3(-35.7, -0.8, 2.5), Vector3(-18.8, -0.8, 2.55)]);
Shape175.Geometry := Extrusion177;
Transform171.FdChildren.Add(Shape175);
Transform170.FdChildren.Add(Transform171);
Transform169.FdChildren.Add(Transform170);
Transform178 := TTransformNode.Create;
Transform178.X3DName := 'sling';
Transform178.Translation := Vector3(-4, -15.3, 0);
Transform178.Rotation := Vector4(0, 0, 1, -0.82);
Transform179 := TTransformNode.Create;
Transform180 := TTransformNode.Create;
Transform180.Translation := Vector3(0.5, 0, -1);
Transform180.Rotation := Vector4(0, 1, 0, -1.57);
Transform180.Scale := Vector3(1, 1.3, 1);
Transform181 := TTransformNode.Create;
Transform181.Rotation := Vector4(0, 0, 1, 1.57);
Transform182 := TTransformNode.Create;
Transform182.Scale := Vector3(0.3, 0.3, 0.3);
Shape183 := TShapeNode.Create;
Shape183.X3DName := 'halfsling';
Appearance184 := TAppearanceNode.Create;
Appearance184.X3DName := 'clear';
Material185 := TMaterialNode.Create;
Material185.Transparency := 0.5;
Appearance184.Material := Material185;
Shape183.Appearance := Appearance184;
end;

procedure InitTrebuchetPart13;
begin
Extrusion186 := TExtrusionNode.Create;
Extrusion186.SetCrossSection([Vector2(0, 0), Vector2(0, 5), Vector2(0.5, 7), Vector2(1, 8), Vector2(2, 9), Vector2(3, 11), Vector2(3.5, 11.2), Vector2(4, 11), Vector2(5, 9), Vector2(6, 8), Vector2(6.5, 7), Vector2(6.7, 5), Vector2(6.7, 0), Vector2(0, 0)]);
Extrusion186.SetSpine([Vector3(0, 0, 0), Vector3(0.1, 0, 0)]);
Shape183.Geometry := Extrusion186;
Transform182.FdChildren.Add(Shape183);
Transform187 := TTransformNode.Create;
Transform187.Translation := Vector3(0, -3.5, 11.5);
Transform187.Scale := Vector3(0.3, 0.3, 0.3);
Transform187.FdChildren.Add(Shape137);
Transform189 := TTransformNode.Create;
Transform189.Translation := Vector3(0, 0, 2);
Shape190 := TShapeNode.Create;
Shape190.Appearance := Appearance143;
Sphere192 := TSphereNode.Create;
Sphere192.Radius := 1.5;
Shape190.Geometry := Sphere192;
Transform189.FdChildren.Add(Shape190);
Transform187.FdChildren.Add(Transform189);
Transform182.FdChildren.Add(Transform187);
Transform181.FdChildren.Add(Transform182);
Transform193 := TTransformNode.Create;
Transform193.Translation := Vector3(2, 0, 0);
Transform193.Scale := Vector3(0.3, 0.3, 0.3);
Transform193.FdChildren.Add(Shape183);
Transform195 := TTransformNode.Create;
Transform195.Translation := Vector3(0, -3.5, 11.3);
Transform195.Scale := Vector3(0.3, 0.3, 0.3);
Transform195.FdChildren.Add(Shape137);
Transform197 := TTransformNode.Create;
Transform197.Translation := Vector3(0, 0, 2);
Shape198 := TShapeNode.Create;
Shape198.Appearance := Appearance143;
Sphere200 := TSphereNode.Create;
Sphere200.Radius := 1.5;
Shape198.Geometry := Sphere200;
Transform197.FdChildren.Add(Shape198);
Transform195.FdChildren.Add(Transform197);
Transform193.FdChildren.Add(Transform195);
Transform181.FdChildren.Add(Transform193);
Transform201 := TTransformNode.Create;
end;

procedure InitTrebuchetPart14;
begin
Transform201.Translation := Vector3(1, -1, 0);
Shape202 := TShapeNode.Create;
Shape202.Appearance := Appearance184;
Extrusion204 := TExtrusionNode.Create;
Extrusion204.BeginCap := False;
Extrusion204.EndCap := False;
Extrusion204.Solid := False;
Extrusion204.CreaseAngle := 0.785;
Extrusion204.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0)]);
Extrusion204.SetSpine([Vector3(0, -1, 0), Vector3(0, 1, 0)]);
Shape202.Geometry := Extrusion204;
Transform201.FdChildren.Add(Shape202);
Transform181.FdChildren.Add(Transform201);
Transform180.FdChildren.Add(Transform181);
TouchSensor205 := TTouchSensorNode.Create;
TouchSensor205.X3DName := 'LauncheeChoice';
TouchSensor205.Description := 'launcher choice';
Transform180.FdChildren.Add(TouchSensor205);
Transform179.FdChildren.Add(Transform180);
Transform206 := TTransformNode.Create;
Transform206.X3DName := 'projectiletransform';
Transform206.Scale := Vector3(0.01, 0.01, 0.01);
Switch207 := TSwitchNode.Create;
Switch207.X3DName := 'projectile';
Switch207.WhichChoice := 0;
Group208 := TGroupNode.Create;
Transform209 := TTransformNode.Create;
Transform209.Translation := Vector3(0, 0.7, 0);
Shape210 := TShapeNode.Create;
Appearance211 := TAppearanceNode.Create;
Appearance211.X3DName := 'black';
Material212 := TMaterialNode.Create;
Material212.DiffuseColor := Vector3(0, 0, 0);
Material212.SpecularColor := Vector3(1, 1, 1);
Appearance211.Material := Material212;
Shape210.Appearance := Appearance211;
Sphere213 := TSphereNode.Create;
Sphere213.Radius := 0.7;
Shape210.Geometry := Sphere213;
Transform209.FdChildren.Add(Shape210);
end;

procedure InitTrebuchetPart15;
begin
Group208.FdChildren.Add(Transform209);
Switch207.FdChildren.Add(Group208);
Group214 := TGroupNode.Create;
Transform215 := TTransformNode.Create;
Inline216 := TInlineNode.Create;
Inline216.SetUrl(['cow.wrl', 'http://www.uoguelph.ca/~dchiu/cow.wrl']);
Transform215.FdChildren.Add(Inline216);
Group214.FdChildren.Add(Transform215);
Switch207.FdChildren.Add(Group214);
Group217 := TGroupNode.Create;
Transform218 := TTransformNode.Create;
Transform218.Translation := Vector3(0, 0.7, 0);
Transform218.Rotation := Vector4(0, 1, 0, 1.57);
Transform218.Scale := Vector3(0.4, 0.4, 0.4);
Inline219 := TInlineNode.Create;
Inline219.SetUrl(['vrml_ginger.wrl', 'http://home.inreach.com/ntamura/vrml/vrml_ginger.wrl']);
Transform218.FdChildren.Add(Inline219);
Group217.FdChildren.Add(Transform218);
Switch207.FdChildren.Add(Group217);
Transform206.FdChildren.Add(Switch207);
Transform179.FdChildren.Add(Transform206);
Transform178.FdChildren.Add(Transform179);
Transform169.FdChildren.Add(Transform178);
Transform127.FdChildren.Add(Transform169);
Transform102.FdChildren.Add(Transform127);
Transform220 := TTransformNode.Create;
Transform220.Translation := Vector3(0, 18, 2.5);
Transform220.Rotation := Vector4(1, 0, 0, 1.57);
Shape221 := TShapeNode.Create;
Appearance222 := TAppearanceNode.Create;
Material223 := TMaterialNode.Create;
Material223.DiffuseColor := Vector3(0, 0, 0);
Material223.SpecularColor := Vector3(1, 1, 1);
Appearance222.Material := Material223;
Shape221.Appearance := Appearance222;
Cylinder224 := TCylinderNode.Create;
Cylinder224.Height := 8;
Cylinder224.Radius := 0.4;
Shape221.Geometry := Cylinder224;
Transform220.FdChildren.Add(Shape221);
end;

procedure InitTrebuchetPart16;
begin
Transform102.FdChildren.Add(Transform220);
Transform225 := TTransformNode.Create;
Transform225.X3DName := 'verticalweight';
Transform226 := TTransformNode.Create;
Transform226.Translation := Vector3(4, 18, 1.8);
Shape227 := TShapeNode.Create;
Shape227.Appearance := Appearance104;
Box229 := TBoxNode.Create;
Box229.Size := Vector3(1, 10, 0.5);
Shape227.Geometry := Box229;
Transform226.FdChildren.Add(Shape227);
Transform225.FdChildren.Add(Transform226);
Transform230 := TTransformNode.Create;
Transform230.Translation := Vector3(4, 18, 3.2);
Shape231 := TShapeNode.Create;
Shape231.Appearance := Appearance104;
Box233 := TBoxNode.Create;
Box233.Size := Vector3(1, 10, 0.5);
Shape231.Geometry := Box233;
Transform230.FdChildren.Add(Shape231);
Transform225.FdChildren.Add(Transform230);
Transform234 := TTransformNode.Create;
Transform234.Translation := Vector3(4, 14, 2.5);
Shape235 := TShapeNode.Create;
Appearance236 := TAppearanceNode.Create;
Material237 := TMaterialNode.Create;
Material237.DiffuseColor := Vector3(0, 0, 0);
Material237.SpecularColor := Vector3(1, 1, 1);
Appearance236.Material := Material237;
Shape235.Appearance := Appearance236;
Cylinder238 := TCylinderNode.Create;
Cylinder238.Height := 4;
Cylinder238.Radius := 1.5;
Shape235.Geometry := Cylinder238;
Transform234.FdChildren.Add(Shape235);
Transform225.FdChildren.Add(Transform234);
Transform239 := TTransformNode.Create;
Transform239.Translation := Vector3(4, 22, 2.5);
Transform239.Rotation := Vector4(1, 0, 0, 1.57);
Shape240 := TShapeNode.Create;
end;

procedure InitTrebuchetPart17;
begin
Appearance241 := TAppearanceNode.Create;
Material242 := TMaterialNode.Create;
Material242.DiffuseColor := Vector3(0, 0, 0);
Material242.SpecularColor := Vector3(1, 1, 1);
Appearance241.Material := Material242;
Shape240.Appearance := Appearance241;
Cylinder243 := TCylinderNode.Create;
Cylinder243.Height := 2.5;
Cylinder243.Radius := 0.3;
Shape240.Geometry := Cylinder243;
Transform239.FdChildren.Add(Shape240);
Transform225.FdChildren.Add(Transform239);
Transform102.FdChildren.Add(Transform225);
Transform244 := TTransformNode.Create;
Transform244.Translation := Vector3(-11.5, -1, 2);
Transform244.Rotation := Vector4(0, 0, 1, 1.57);
Transform244.Scale := Vector3(0.2, 0.2, 0.2);
Transform245 := TTransformNode.Create;
Transform245.X3DName := 'screw';
Transform245.Rotation := Vector4(1, 0, 0, 1.57);
Transform245.FdChildren.Add(Shape137);
Transform247 := TTransformNode.Create;
Transform247.Translation := Vector3(0, 0, 7);
Transform247.Rotation := Vector4(1, 0, 0, -1.57);
Shape248 := TShapeNode.Create;
Appearance249 := TAppearanceNode.Create;
Material250 := TMaterialNode.Create;
Material250.SpecularColor := Vector3(1, 1, 1);
Appearance249.Material := Material250;
Shape248.Appearance := Appearance249;
Cylinder251 := TCylinderNode.Create;
Cylinder251.Height := 10;
Cylinder251.Radius := 0.7;
Shape248.Geometry := Cylinder251;
Transform247.FdChildren.Add(Shape248);
Transform245.FdChildren.Add(Transform247);
Transform244.FdChildren.Add(Transform245);
Transform252 := TTransformNode.Create;
Transform252.Translation := Vector3(0, 0, 7);
Transform252.FdChildren.Add(Transform245);
end;

procedure InitTrebuchetPart18;
begin
Transform244.FdChildren.Add(Transform252);
Transform254 := TTransformNode.Create;
Transform254.X3DName := 'Pin';
Transform254.Translation := Vector3(0, 0, -3);
Transform254.Rotation := Vector4(1, 0, 0, -1.57);
Transform254.FdChildren.Add(Transform245);
Transform244.FdChildren.Add(Transform254);
Transform102.FdChildren.Add(Transform244);
Transform256 := TTransformNode.Create;
Transform256.Translation := Vector3(0, 0, 5);
Transform256.FdChildren.Add(Shape103);
Transform256.FdChildren.Add(Transform107);
Transform256.FdChildren.Add(Transform109);
Transform256.FdChildren.Add(Transform111);
Transform256.FdChildren.Add(Transform113);
Transform262 := TTransformNode.Create;
Transform262.Translation := Vector3(0, -11, -2.5);
Transform262.Rotation := Vector4(0, 1, 0, 1.57);
Transform262.Scale := Vector3(0.6, 1, 1);
Transform262.FdChildren.Add(Transform113);
Transform256.FdChildren.Add(Transform262);
Transform264 := TTransformNode.Create;
Transform264.Translation := Vector3(0, 5, -10);
Transform264.Rotation := Vector4(0, 0, 1, -1.57);
Transform264.Scale := Vector3(0.6, 1, 1);
Transform265 := TTransformNode.Create;
Transform265.Rotation := Vector4(0, 1, 0, 0.4);
Transform265.FdChildren.Add(Shape103);
Transform264.FdChildren.Add(Transform265);
Transform256.FdChildren.Add(Transform264);
Transform267 := TTransformNode.Create;
Transform267.Translation := Vector3(0, 0, 0.6);
Transform267.FdChildren.Add(Transform118);
Transform256.FdChildren.Add(Transform267);
Transform102.FdChildren.Add(Transform256);
Transform269 := TTransformNode.Create;
Transform269.Translation := Vector3(10, -1, 2.5);
Shape270 := TShapeNode.Create;
Shape270.X3DName := 'Axle';
Shape270.Appearance := Appearance104;
end;

procedure InitTrebuchetPart19;
begin
Box272 := TBoxNode.Create;
Box272.Size := Vector3(1, 1, 8);
Shape270.Geometry := Box272;
Transform269.FdChildren.Add(Shape270);
Transform273 := TTransformNode.Create;
Transform273.Translation := Vector3(0, 0, 4.5);
Transform273.Rotation := Vector4(1, 0, 0, 1.57);
Shape274 := TShapeNode.Create;
Shape274.X3DName := 'wheel';
Shape274.Appearance := Appearance104;
Cylinder276 := TCylinderNode.Create;
Cylinder276.Radius := 2;
Shape274.Geometry := Cylinder276;
Transform273.FdChildren.Add(Shape274);
Shape277 := TShapeNode.Create;
Shape277.X3DName := 'tracks';
Shape277.Appearance := Appearance211;
Sphere279 := TSphereNode.Create;
Sphere279.Radius := 1.5;
Shape277.Geometry := Sphere279;
Transform273.FdChildren.Add(Shape277);
Transform280 := TTransformNode.Create;
Transform280.Translation := Vector3(0, 0.55, 0);
Shape281 := TShapeNode.Create;
Shape281.X3DName := 'hub';
Shape281.Appearance := Appearance211;
Sphere283 := TSphereNode.Create;
Sphere283.Radius := 1.5;
Shape281.Geometry := Sphere283;
Transform280.FdChildren.Add(Shape281);
Transform273.FdChildren.Add(Transform280);
Transform269.FdChildren.Add(Transform273);
Transform284 := TTransformNode.Create;
Transform284.Translation := Vector3(0, 0, -4.5);
Transform284.Rotation := Vector4(1, 0, 0, 1.57);
Transform284.FdChildren.Add(Shape274);
Transform284.FdChildren.Add(Shape277);
Transform287 := TTransformNode.Create;
Transform287.Translation := Vector3(0, -0.55, 0);
Transform287.FdChildren.Add(Shape281);
end;

procedure InitTrebuchetPart20;
begin
Transform284.FdChildren.Add(Transform287);
Transform269.FdChildren.Add(Transform284);
Transform102.FdChildren.Add(Transform269);
Transform289 := TTransformNode.Create;
Transform289.Translation := Vector3(-10, -1, 2.5);
Transform289.FdChildren.Add(Shape270);
Transform291 := TTransformNode.Create;
Transform291.Translation := Vector3(0, 0, 4.5);
Transform291.Rotation := Vector4(1, 0, 0, 1.57);
Transform291.FdChildren.Add(Shape274);
Transform291.FdChildren.Add(Shape277);
Transform294 := TTransformNode.Create;
Transform294.Translation := Vector3(0, 0.55, 0);
Transform294.FdChildren.Add(Shape281);
Transform291.FdChildren.Add(Transform294);
Transform289.FdChildren.Add(Transform291);
Transform296 := TTransformNode.Create;
Transform296.Translation := Vector3(0, 0, -4.5);
Transform296.Rotation := Vector4(1, 0, 0, 1.57);
Transform296.FdChildren.Add(Shape274);
Transform296.FdChildren.Add(Shape277);
Transform299 := TTransformNode.Create;
Transform299.Translation := Vector3(0, -0.55, 0);
Transform299.FdChildren.Add(Shape281);
Transform296.FdChildren.Add(Transform299);
Transform289.FdChildren.Add(Transform296);
Transform301 := TTransformNode.Create;
Transform301.Translation := Vector3(0, 100, 400);
Transform301.Rotation := Vector4(0, 1, 0, -0.6);
Transform302 := TTransformNode.Create;
Transform302.Translation := Vector3(1, 3, 0);
Viewpoint303 := TViewpointNode.Create;
Viewpoint303.Description := 'Side';
Transform302.FdChildren.Add(Viewpoint303);
Transform301.FdChildren.Add(Transform302);
Transform301.FdChildren.Add(Transform55);
Transform305 := TTransformNode.Create;
Transform305.FdChildren.Add(TouchSensor205);
Transform305.FdChildren.Add(Switch76);
Transform308 := TTransformNode.Create;
end;

procedure InitTrebuchetPart21;
begin
Transform308.Translation := Vector3(2.5, 0, 0);
Shape309 := TShapeNode.Create;
Appearance310 := TAppearanceNode.Create;
Material311 := TMaterialNode.Create;
Material311.Transparency := 1;
Appearance310.Material := Material311;
Shape309.Appearance := Appearance310;
Box312 := TBoxNode.Create;
Box312.Size := Vector3(5, 0.5, 0.5);
Shape309.Geometry := Box312;
Transform308.FdChildren.Add(Shape309);
Transform305.FdChildren.Add(Transform308);
Transform301.FdChildren.Add(Transform305);
Transform313 := TTransformNode.Create;
Transform313.Translation := Vector3(0, -1, 0);
Transform313.Scale := Vector3(0.5, 0.5, 0.5);
Transform313.FdChildren.Add(TouchSensor48);
Transform313.FdChildren.Add(Switch31);
Transform316 := TTransformNode.Create;
Transform316.Translation := Vector3(8, 0, 0);
Shape317 := TShapeNode.Create;
Appearance318 := TAppearanceNode.Create;
Material319 := TMaterialNode.Create;
Material319.Transparency := 1;
Appearance318.Material := Material319;
Shape317.Appearance := Appearance318;
Box320 := TBoxNode.Create;
Box320.Size := Vector3(17, 1, 0.5);
Shape317.Geometry := Box320;
Transform316.FdChildren.Add(Shape317);
Transform313.FdChildren.Add(Transform316);
Transform301.FdChildren.Add(Transform313);
Transform289.FdChildren.Add(Transform301);
Transform321 := TTransformNode.Create;
Transform321.X3DName := 'ProjectileTransform';
Transform321.Translation := Vector3(14.25, 1.25, 0);
Transform321.FdChildren.Add(Switch207);
Transform323 := TTransformNode.Create;
Transform323.Translation := Vector3(0, 1, 0);
Transform323.Rotation := Vector4(0, 1, 0, 1.57);
end;

procedure InitTrebuchetPart22;
begin
Viewpoint324 := TViewpointNode.Create;
Viewpoint324.Description := 'Projectile Cam';
Viewpoint324.Position := Vector3(0, 0, 15);
Transform323.FdChildren.Add(Viewpoint324);
Transform321.FdChildren.Add(Transform323);
Transform289.FdChildren.Add(Transform321);
Transform325 := TTransformNode.Create;
Transform325.Translation := Vector3(20, 2, 0);
Transform326 := TTransformNode.Create;
Transform326.X3DName := 'Front';
Transform326.Rotation := Vector4(0, 1, 0, 1.57);
Viewpoint327 := TViewpointNode.Create;
Viewpoint327.Description := 'Fore';
Transform326.FdChildren.Add(Viewpoint327);
Transform325.FdChildren.Add(Transform326);
Transform289.FdChildren.Add(Transform325);
Transform328 := TTransformNode.Create;
Transform328.Translation := Vector3(-8, 4, 0);
Transform329 := TTransformNode.Create;
Transform329.Rotation := Vector4(0, 1, 0, -1.57);
Viewpoint330 := TViewpointNode.Create;
Viewpoint330.Description := 'Aft';
Transform329.FdChildren.Add(Viewpoint330);
Transform328.FdChildren.Add(Transform329);
Transform289.FdChildren.Add(Transform328);
Script331 := TScriptNode.Create;
Script331.X3DName := 'WeightScript';
FieldVal332 := TSFBool.CreateEvent(Script331, 'set_boolean', True);
Script331.AddCustomFieldOrEvent(FieldVal332);
FieldVal333 := TSFInt32.CreateEvent(Script331, 'whichchoice', False);
Script331.AddCustomFieldOrEvent(FieldVal333);
FieldVal334 := TSFFloat.CreateEvent(Script331, 'CounterWeight', False);
Script331.AddCustomFieldOrEvent(FieldVal334);
Script331.SetUrl(['compiled:' + LineEnding +
  'initialize=Script331_initialize' + LineEnding +
  'set_boolean=Script331_set_boolean']);
Transform289.FdChildren.Add(Script331);
Script335 := TScriptNode.Create;
Script335.X3DName := 'LauncheeScript';
FieldVal336 := TSFBool.CreateEvent(Script335, 'set_boolean', True);
Script335.AddCustomFieldOrEvent(FieldVal336);
FieldVal337 := TSFInt32.CreateEvent(Script335, 'whichchoice', False);
end;

procedure InitTrebuchetPart23;
begin
Script335.AddCustomFieldOrEvent(FieldVal337);
FieldVal338 := TSFFloat.CreateEvent(Script335, 'ProjectileWeight', False);
Script335.AddCustomFieldOrEvent(FieldVal338);
Script335.SetUrl(['compiled:' + LineEnding +
  'set_boolean=Script335_set_boolean']);
Transform289.FdChildren.Add(Script335);
Script339 := TScriptNode.Create;
Script339.X3DName := 'PigdogMonkScript';
FieldVal340 := TSFBool.CreateEvent(Script339, 'set_boolean', True);
Script339.AddCustomFieldOrEvent(FieldVal340);
FieldVal341 := TSFInt32.CreateEvent(Script339, 'whichchoice', False);
Script339.AddCustomFieldOrEvent(FieldVal341);
Script339.SetUrl(['compiled:' + LineEnding +
  'set_boolean=Script339_set_boolean']);
Transform289.FdChildren.Add(Script339);
Script342 := TScriptNode.Create;
Script342.X3DName := 'Mover';
FieldVal343 := TSFFloat.CreateEvent(Script342, 'set_fraction', True);
Script342.AddCustomFieldOrEvent(FieldVal343);
FieldVal344 := TSFFloat.CreateEvent(Script342, 'set_MassCounterWeight', True);
Script342.AddCustomFieldOrEvent(FieldVal344);
FieldVal345 := TSFFloat.CreateEvent(Script342, 'set_MassProjectileWeight', True);
Script342.AddCustomFieldOrEvent(FieldVal345);
FieldVal346 := TSFFloat.Create(Script342, False, 'MassCounterWeight', 1);
Script342.AddCustomFieldOrEvent(FieldVal346);
FieldVal347 := TSFFloat.Create(Script342, False, 'MassProjectileWeight', 1);
Script342.AddCustomFieldOrEvent(FieldVal347);
FieldVal348 := TSFVec3f.CreateEvent(Script342, 'transparent', False);
Script342.AddCustomFieldOrEvent(FieldVal348);
FieldVal349 := TSFVec3f.CreateEvent(Script342, 'value_changed', False);
Script342.AddCustomFieldOrEvent(FieldVal349);
Script342.SetUrl(['compiled:' + LineEnding +
  'initialize=Script342_initialize' + LineEnding +
  'set_MassProjectileWeight=Script342_set_MassProjectileWeight' + LineEnding +
  'set_MassCounterWeight=Script342_set_MassCounterWeight' + LineEnding +
  'set_fraction=Script342_set_fraction']);
Transform289.FdChildren.Add(Script342);
Transform102.FdChildren.Add(Transform289);
Group15.FdChildren.Add(Transform102);
TimeSensor350 := TTimeSensorNode.Create;
TimeSensor350.X3DName := 'clock';
TimeSensor350.CycleInterval := 10;
Group15.FdChildren.Add(TimeSensor350);
PositionInterpolator351 := TPositionInterpolatorNode.Create;
PositionInterpolator351.X3DName := 'verticalweightpath';
PositionInterpolator351.SetKey([0, 0.1, 0.2, 0.2, 0.3, 0.9]);
end;

procedure InitTrebuchetPart24;
begin
PositionInterpolator351.SetKeyValue([Vector3(1.4, 1.6, 0), Vector3(1, -8, 0), Vector3(-3.5, -12, 0), Vector3(-3.5, -12, 0), Vector3(1.2, -8, 0), Vector3(1.4, 1.6, 0)]);
Group15.FdChildren.Add(PositionInterpolator351);
OrientationInterpolator352 := TOrientationInterpolatorNode.Create;
OrientationInterpolator352.X3DName := 'flingerangles';
OrientationInterpolator352.SetKey([0, 0.1, 0.2, 0.2, 0.3, 0.9]);
OrientationInterpolator352.SetKeyValue([Vector4(0, 0, 1, 0.82), Vector4(0, 0, 1, -0.77), Vector4(0, 0, 1, -1.57), Vector4(0, 0, 1, -1.57), Vector4(0, 0, 1, -0.77), Vector4(0, 0, 1, 0.82)]);
Group15.FdChildren.Add(OrientationInterpolator352);
PositionInterpolator353 := TPositionInterpolatorNode.Create;
PositionInterpolator353.X3DName := 'pinpath';
PositionInterpolator353.SetKey([0, 0.01, 0.95, 1]);
PositionInterpolator353.SetKeyValue([Vector3(0, 0, -3), Vector3(0, 0, -10), Vector3(0, 0, -10), Vector3(0, 0, -3)]);
Group15.FdChildren.Add(PositionInterpolator353);
OrientationInterpolator354 := TOrientationInterpolatorNode.Create;
OrientationInterpolator354.X3DName := 'RnSAngels';
OrientationInterpolator354.SetKey([0, 0.7, 1]);
OrientationInterpolator354.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, -3.14), Vector4(0, 0, 1, 0)]);
Group15.FdChildren.Add(OrientationInterpolator354);
PositionInterpolator355 := TPositionInterpolatorNode.Create;
PositionInterpolator355.X3DName := 'invisiable';
PositionInterpolator355.SetKey([0, 0.2, 0.98, 0.99]);
PositionInterpolator355.SetKeyValue([Vector3(1, 1, 1), Vector3(0.01, 0.01, 0.01), Vector3(0.01, 0.01, 0.01), Vector3(1, 1, 1)]);
Group15.FdChildren.Add(PositionInterpolator355);
{ ROUTE clock.fraction_changed TO invisiable.set_fraction }
Group15.AddRoute(TimeSensor350.AnyEvent('fraction_changed', True), PositionInterpolator355.EventSet_fraction);
{ ROUTE invisiable.value_changed TO projectiletransform.set_scale }
Group15.AddRoute(PositionInterpolator355.AnyEvent('value_changed', True), Transform206.FdScale.EventIn);
{ ROUTE WeightScript.CounterWeight TO Mover.set_MassCounterWeight }
Group15.AddRoute(FieldVal334, FieldVal344);
{ ROUTE LauncheeScript.ProjectileWeight TO Mover.set_MassProjectileWeight }
Group15.AddRoute(FieldVal338, FieldVal345);
{ ROUTE clock.fraction_changed TO Mover.set_fraction }
Group15.AddRoute(TimeSensor350.AnyEvent('fraction_changed', True), FieldVal343);
{ ROUTE Mover.value_changed TO ProjectileTransform.set_translation }
Group15.AddRoute(FieldVal349, Transform321.FdTranslation.EventIn);
{ ROUTE Mover.transparent TO ProjectileTransform.set_scale }
Group15.AddRoute(FieldVal348, Transform321.FdScale.EventIn);
{ ROUTE Launch.touchTime TO clock.set_startTime }
Group15.AddRoute(TouchSensor74.EventTouchTime, TimeSensor350.FdStartTime.EventIn);
{ ROUTE Launch.isActive TO PigdogMonkScript.set_boolean }
Group15.AddRoute(TouchSensor74.EventIsActive, FieldVal340);
end;

procedure InitTrebuchetPart25;
begin
{ ROUTE Launch.touchTime TO PigDogSound.set_startTime }
Group15.AddRoute(TouchSensor74.EventTouchTime, AudioClip70.FdStartTime.EventIn);
{ ROUTE Launch.touchTime TO MonkSound.set_startTime }
Group15.AddRoute(TouchSensor74.EventTouchTime, AudioClip73.FdStartTime.EventIn);
{ ROUTE PigdogMonkScript.whichchoice TO PigdogMonk.set_whichChoice }
Group15.AddRoute(FieldVal341, Switch67.FdWhichChoice.EventIn);
{ ROUTE LauncheeChoice.touchTime TO HolyHandGrenadeSound.set_startTime }
Group15.AddRoute(TouchSensor205.EventTouchTime, AudioClip83.FdStartTime.EventIn);
{ ROUTE LauncheeChoice.touchTime TO CowSound.set_startTime }
Group15.AddRoute(TouchSensor205.EventTouchTime, AudioClip90.FdStartTime.EventIn);
{ ROUTE LauncheeChoice.touchTime TO HamsterSound.set_startTime }
Group15.AddRoute(TouchSensor205.EventTouchTime, AudioClip97.FdStartTime.EventIn);
{ ROUTE LauncheeChoice.isActive TO LauncheeScript.set_boolean }
Group15.AddRoute(TouchSensor205.EventIsActive, FieldVal336);
{ ROUTE LauncheeScript.whichchoice TO projectile.set_whichChoice }
Group15.AddRoute(FieldVal337, Switch207.FdWhichChoice.EventIn);
{ ROUTE LauncheeScript.whichchoice TO projectilename.set_whichChoice }
Group15.AddRoute(FieldVal337, Switch76.FdWhichChoice.EventIn);
{ ROUTE weightselector.isActive TO WeightScript.set_boolean }
Group15.AddRoute(TouchSensor48.EventIsActive, FieldVal332);
{ ROUTE WeightScript.whichchoice TO Weight.set_whichChoice }
Group15.AddRoute(FieldVal333, Switch31.FdWhichChoice.EventIn);
{ ROUTE clock.fraction_changed TO flingerangles.set_fraction }
Group15.AddRoute(TimeSensor350.AnyEvent('fraction_changed', True), OrientationInterpolator352.EventSet_fraction);
{ ROUTE flingerangles.value_changed TO flinger.set_rotation }
Group15.AddRoute(OrientationInterpolator352.AnyEvent('value_changed', True), Transform127.FdRotation.EventIn);
{ ROUTE clock.fraction_changed TO verticalweightpath.set_fraction }
Group15.AddRoute(TimeSensor350.AnyEvent('fraction_changed', True), PositionInterpolator351.EventSet_fraction);
{ ROUTE verticalweightpath.value_changed TO verticalweight.set_translation }
Group15.AddRoute(PositionInterpolator351.AnyEvent('value_changed', True), Transform225.FdTranslation.EventIn);
{ ROUTE clock.fraction_changed TO pinpath.set_fraction }
Group15.AddRoute(TimeSensor350.AnyEvent('fraction_changed', True), PositionInterpolator353.EventSet_fraction);
{ ROUTE pinpath.value_changed TO Pin.set_translation }
Group15.AddRoute(PositionInterpolator353.AnyEvent('value_changed', True), Transform254.FdTranslation.EventIn);
X3D0.AddChildren([Group15]);
end;

function CreateTrebuchet: TX3DRootNode;
var
  Binder: TTrebuchetScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript331List) do
    FreeAndNil(CompiledScript331List[_i]);
  SetLength(CompiledScript331List, 0);
  for _i := 0 to High(CompiledScript335List) do
    FreeAndNil(CompiledScript335List[_i]);
  SetLength(CompiledScript335List, 0);
  for _i := 0 to High(CompiledScript339List) do
    FreeAndNil(CompiledScript339List[_i]);
  SetLength(CompiledScript339List, 0);
  for _i := 0 to High(CompiledScript342List) do
    FreeAndNil(CompiledScript342List[_i]);
  SetLength(CompiledScript342List, 0);
  InitTrebuchetPart0;
  InitTrebuchetPart1;
  InitTrebuchetPart2;
  InitTrebuchetPart3;
  InitTrebuchetPart4;
  InitTrebuchetPart5;
  InitTrebuchetPart6;
  InitTrebuchetPart7;
  InitTrebuchetPart8;
  InitTrebuchetPart9;
  InitTrebuchetPart10;
  InitTrebuchetPart11;
  InitTrebuchetPart12;
  InitTrebuchetPart13;
  InitTrebuchetPart14;
  InitTrebuchetPart15;
  InitTrebuchetPart16;
  InitTrebuchetPart17;
  InitTrebuchetPart18;
  InitTrebuchetPart19;
  InitTrebuchetPart20;
  InitTrebuchetPart21;
  InitTrebuchetPart22;
  InitTrebuchetPart23;
  InitTrebuchetPart24;
  InitTrebuchetPart25;
  Binder := TTrebuchetScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterTrebuchetScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript331List) do
  begin
    CompiledScript331List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript331List[_i].Initialized) then
      CompiledScript331List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript335List) do
  begin
    CompiledScript335List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript339List) do
  begin
    CompiledScript339List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript342List) do
  begin
    CompiledScript342List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript342List[_i].Initialized) then
      CompiledScript342List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachTrebuchetScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript331List) do
  begin
    CompiledScript331List[_i].Detach;
    FreeAndNil(CompiledScript331List[_i]);
  end;
  SetLength(CompiledScript331List, 0);
  for _i := 0 to High(CompiledScript335List) do
  begin
    CompiledScript335List[_i].Detach;
    FreeAndNil(CompiledScript335List[_i]);
  end;
  SetLength(CompiledScript335List, 0);
  for _i := 0 to High(CompiledScript339List) do
  begin
    CompiledScript339List[_i].Detach;
    FreeAndNil(CompiledScript339List[_i]);
  end;
  SetLength(CompiledScript339List, 0);
  for _i := 0 to High(CompiledScript342List) do
  begin
    CompiledScript342List[_i].Detach;
    FreeAndNil(CompiledScript342List[_i]);
  end;
  SetLength(CompiledScript342List, 0);
end;

procedure UpdateTrebuchetScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript331List) do
    CompiledScript331List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript335List) do
    CompiledScript335List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript339List) do
    CompiledScript339List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript342List) do
    CompiledScript342List[_i].Update(SecondsPassed);
end;

function HandleKeyTrebuchetScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript331List) > 0 do
  begin
    FreeAndNil(CompiledScript331List[High(CompiledScript331List)]);
    SetLength(CompiledScript331List, Length(CompiledScript331List) - 1);
  end;
  while Length(CompiledScript335List) > 0 do
  begin
    FreeAndNil(CompiledScript335List[High(CompiledScript335List)]);
    SetLength(CompiledScript335List, Length(CompiledScript335List) - 1);
  end;
  while Length(CompiledScript339List) > 0 do
  begin
    FreeAndNil(CompiledScript339List[High(CompiledScript339List)]);
    SetLength(CompiledScript339List, Length(CompiledScript339List) - 1);
  end;
  while Length(CompiledScript342List) > 0 do
  begin
    FreeAndNil(CompiledScript342List[High(CompiledScript342List)]);
    SetLength(CompiledScript342List, Length(CompiledScript342List) - 1);
  end;
end.
