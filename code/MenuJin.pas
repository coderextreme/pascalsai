unit MenuJin;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateMenuJin: TX3DRootNode;
procedure RegisterMenuJinScripts(const Scene: TCastleSceneCore);
procedure DetachMenuJinScripts;
procedure UpdateMenuJinScripts(const SecondsPassed: Single);
function HandleKeyMenuJinScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

type
  TScript9Script_JsTimerKind = (TScript9Script_tkSayLater, TScript9Script_tkDelayedBeep, TScript9Script_tkGeneric);
  TScript9Script_JsTimer = record
    Id: Integer;
    Kind: TScript9Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript9Script_JsTimerArray = array of TScript9Script_JsTimer;
  TScript9Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript9Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript9Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript9Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript9Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript9Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript9Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript9Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript9Script_JsBeepEvent;
    FOnSpeak: TScript9Script_JsSpeechEvent;
    FOnStopSpeech: TScript9Script_JsStopSpeechEvent;
    FOnSaveText: TScript9Script_JsSaveTextEvent;
    FOnApplyImport: TScript9Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript9Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript9Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript9Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript9Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript9Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript9Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript9Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript14Script_JsTimerKind = (TScript14Script_tkSayLater, TScript14Script_tkDelayedBeep, TScript14Script_tkGeneric);
  TScript14Script_JsTimer = record
    Id: Integer;
    Kind: TScript14Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript14Script_JsTimerArray = array of TScript14Script_JsTimer;
  TScript14Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript14Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript14Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript14Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript14Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript14Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript14Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript14Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript14Script_JsBeepEvent;
    FOnSpeak: TScript14Script_JsSpeechEvent;
    FOnStopSpeech: TScript14Script_JsStopSpeechEvent;
    FOnSaveText: TScript14Script_JsSaveTextEvent;
    FOnApplyImport: TScript14Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript14Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript14Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript14Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript14Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript14Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript14Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript14Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript19Script_JsTimerKind = (TScript19Script_tkSayLater, TScript19Script_tkDelayedBeep, TScript19Script_tkGeneric);
  TScript19Script_JsTimer = record
    Id: Integer;
    Kind: TScript19Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript19Script_JsTimerArray = array of TScript19Script_JsTimer;
  TScript19Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript19Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript19Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript19Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript19Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript19Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript19Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript19Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript19Script_JsBeepEvent;
    FOnSpeak: TScript19Script_JsSpeechEvent;
    FOnStopSpeech: TScript19Script_JsStopSpeechEvent;
    FOnSaveText: TScript19Script_JsSaveTextEvent;
    FOnApplyImport: TScript19Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript19Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript19Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript19Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript19Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript19Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript19Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript19Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript24Script_JsTimerKind = (TScript24Script_tkSayLater, TScript24Script_tkDelayedBeep, TScript24Script_tkGeneric);
  TScript24Script_JsTimer = record
    Id: Integer;
    Kind: TScript24Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript24Script_JsTimerArray = array of TScript24Script_JsTimer;
  TScript24Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript24Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript24Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript24Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript24Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript24Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript24Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript24Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript24Script_JsBeepEvent;
    FOnSpeak: TScript24Script_JsSpeechEvent;
    FOnStopSpeech: TScript24Script_JsStopSpeechEvent;
    FOnSaveText: TScript24Script_JsSaveTextEvent;
    FOnApplyImport: TScript24Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript24Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript24Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript24Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript24Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript24Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript24Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript24Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript29Script_JsTimerKind = (TScript29Script_tkSayLater, TScript29Script_tkDelayedBeep, TScript29Script_tkGeneric);
  TScript29Script_JsTimer = record
    Id: Integer;
    Kind: TScript29Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript29Script_JsTimerArray = array of TScript29Script_JsTimer;
  TScript29Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript29Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript29Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript29Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript29Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript29Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript29Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript29Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript29Script_JsBeepEvent;
    FOnSpeak: TScript29Script_JsSpeechEvent;
    FOnStopSpeech: TScript29Script_JsStopSpeechEvent;
    FOnSaveText: TScript29Script_JsSaveTextEvent;
    FOnApplyImport: TScript29Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript29Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript29Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript29Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript29Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript29Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript29Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript29Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript34Script_JsTimerKind = (TScript34Script_tkSayLater, TScript34Script_tkDelayedBeep, TScript34Script_tkGeneric);
  TScript34Script_JsTimer = record
    Id: Integer;
    Kind: TScript34Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript34Script_JsTimerArray = array of TScript34Script_JsTimer;
  TScript34Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript34Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript34Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript34Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript34Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript34Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript34Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript34Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript34Script_JsBeepEvent;
    FOnSpeak: TScript34Script_JsSpeechEvent;
    FOnStopSpeech: TScript34Script_JsStopSpeechEvent;
    FOnSaveText: TScript34Script_JsSaveTextEvent;
    FOnApplyImport: TScript34Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript34Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript34Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript34Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript34Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript34Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript34Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript34Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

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
  TScript39Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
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
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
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
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript44Script_JsTimerKind = (TScript44Script_tkSayLater, TScript44Script_tkDelayedBeep, TScript44Script_tkGeneric);
  TScript44Script_JsTimer = record
    Id: Integer;
    Kind: TScript44Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript44Script_JsTimerArray = array of TScript44Script_JsTimer;
  TScript44Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript44Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript44Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript44Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript44Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript44Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript44Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript44Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript44Script_JsBeepEvent;
    FOnSpeak: TScript44Script_JsSpeechEvent;
    FOnStopSpeech: TScript44Script_JsStopSpeechEvent;
    FOnSaveText: TScript44Script_JsSaveTextEvent;
    FOnApplyImport: TScript44Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript44Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript44Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript44Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript44Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript44Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript44Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript44Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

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
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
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
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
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
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript54Script_JsTimerKind = (TScript54Script_tkSayLater, TScript54Script_tkDelayedBeep, TScript54Script_tkGeneric);
  TScript54Script_JsTimer = record
    Id: Integer;
    Kind: TScript54Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript54Script_JsTimerArray = array of TScript54Script_JsTimer;
  TScript54Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript54Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript54Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript54Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript54Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript54Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript54Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript54Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript54Script_JsBeepEvent;
    FOnSpeak: TScript54Script_JsSpeechEvent;
    FOnStopSpeech: TScript54Script_JsStopSpeechEvent;
    FOnSaveText: TScript54Script_JsSaveTextEvent;
    FOnApplyImport: TScript54Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript54Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript54Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript54Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript54Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript54Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript54Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript54Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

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
  TScript59Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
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
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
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
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript64Script_JsTimerKind = (TScript64Script_tkSayLater, TScript64Script_tkDelayedBeep, TScript64Script_tkGeneric);
  TScript64Script_JsTimer = record
    Id: Integer;
    Kind: TScript64Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript64Script_JsTimerArray = array of TScript64Script_JsTimer;
  TScript64Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript64Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript64Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript64Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript64Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript64Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript64Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript64Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript64Script_JsBeepEvent;
    FOnSpeak: TScript64Script_JsSpeechEvent;
    FOnStopSpeech: TScript64Script_JsStopSpeechEvent;
    FOnSaveText: TScript64Script_JsSaveTextEvent;
    FOnApplyImport: TScript64Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript64Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript64Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript64Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript64Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript64Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript64Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript64Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript69Script_JsTimerKind = (TScript69Script_tkSayLater, TScript69Script_tkDelayedBeep, TScript69Script_tkGeneric);
  TScript69Script_JsTimer = record
    Id: Integer;
    Kind: TScript69Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript69Script_JsTimerArray = array of TScript69Script_JsTimer;
  TScript69Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript69Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript69Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript69Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript69Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript69Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript69Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript69Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript69Script_JsBeepEvent;
    FOnSpeak: TScript69Script_JsSpeechEvent;
    FOnStopSpeech: TScript69Script_JsStopSpeechEvent;
    FOnSaveText: TScript69Script_JsSaveTextEvent;
    FOnApplyImport: TScript69Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript69Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript69Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript69Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript69Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript69Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript69Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript69Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript74Script_JsTimerKind = (TScript74Script_tkSayLater, TScript74Script_tkDelayedBeep, TScript74Script_tkGeneric);
  TScript74Script_JsTimer = record
    Id: Integer;
    Kind: TScript74Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript74Script_JsTimerArray = array of TScript74Script_JsTimer;
  TScript74Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript74Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript74Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript74Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript74Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript74Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript74Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript74Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript74Script_JsBeepEvent;
    FOnSpeak: TScript74Script_JsSpeechEvent;
    FOnStopSpeech: TScript74Script_JsStopSpeechEvent;
    FOnSaveText: TScript74Script_JsSaveTextEvent;
    FOnApplyImport: TScript74Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript74Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript74Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript74Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript74Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript74Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript74Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript74Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript79Script_JsTimerKind = (TScript79Script_tkSayLater, TScript79Script_tkDelayedBeep, TScript79Script_tkGeneric);
  TScript79Script_JsTimer = record
    Id: Integer;
    Kind: TScript79Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript79Script_JsTimerArray = array of TScript79Script_JsTimer;
  TScript79Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript79Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript79Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript79Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript79Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript79Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript79Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript79Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript79Script_JsBeepEvent;
    FOnSpeak: TScript79Script_JsSpeechEvent;
    FOnStopSpeech: TScript79Script_JsStopSpeechEvent;
    FOnSaveText: TScript79Script_JsSaveTextEvent;
    FOnApplyImport: TScript79Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript79Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript79Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript79Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript79Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript79Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript79Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript79Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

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
  TScript84Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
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
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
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
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript89Script_JsTimerKind = (TScript89Script_tkSayLater, TScript89Script_tkDelayedBeep, TScript89Script_tkGeneric);
  TScript89Script_JsTimer = record
    Id: Integer;
    Kind: TScript89Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript89Script_JsTimerArray = array of TScript89Script_JsTimer;
  TScript89Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript89Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript89Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript89Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript89Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript89Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript89Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript89Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript89Script_JsBeepEvent;
    FOnSpeak: TScript89Script_JsSpeechEvent;
    FOnStopSpeech: TScript89Script_JsStopSpeechEvent;
    FOnSaveText: TScript89Script_JsSaveTextEvent;
    FOnApplyImport: TScript89Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript89Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript89Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript89Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript89Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript89Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript89Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript89Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript94Script_JsTimerKind = (TScript94Script_tkSayLater, TScript94Script_tkDelayedBeep, TScript94Script_tkGeneric);
  TScript94Script_JsTimer = record
    Id: Integer;
    Kind: TScript94Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript94Script_JsTimerArray = array of TScript94Script_JsTimer;
  TScript94Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript94Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript94Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript94Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript94Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript94Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript94Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript94Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript94Script_JsBeepEvent;
    FOnSpeak: TScript94Script_JsSpeechEvent;
    FOnStopSpeech: TScript94Script_JsStopSpeechEvent;
    FOnSaveText: TScript94Script_JsSaveTextEvent;
    FOnApplyImport: TScript94Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript94Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript94Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript94Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript94Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript94Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript94Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript94Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript99Script_JsTimerKind = (TScript99Script_tkSayLater, TScript99Script_tkDelayedBeep, TScript99Script_tkGeneric);
  TScript99Script_JsTimer = record
    Id: Integer;
    Kind: TScript99Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript99Script_JsTimerArray = array of TScript99Script_JsTimer;
  TScript99Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript99Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript99Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript99Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript99Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript99Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript99Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript99Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript99Script_JsBeepEvent;
    FOnSpeak: TScript99Script_JsSpeechEvent;
    FOnStopSpeech: TScript99Script_JsStopSpeechEvent;
    FOnSaveText: TScript99Script_JsSaveTextEvent;
    FOnApplyImport: TScript99Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript99Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript99Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript99Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript99Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript99Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript99Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript99Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript104Script_JsTimerKind = (TScript104Script_tkSayLater, TScript104Script_tkDelayedBeep, TScript104Script_tkGeneric);
  TScript104Script_JsTimer = record
    Id: Integer;
    Kind: TScript104Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript104Script_JsTimerArray = array of TScript104Script_JsTimer;
  TScript104Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript104Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript104Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript104Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript104Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript104Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript104Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript104Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript104Script_JsBeepEvent;
    FOnSpeak: TScript104Script_JsSpeechEvent;
    FOnStopSpeech: TScript104Script_JsStopSpeechEvent;
    FOnSaveText: TScript104Script_JsSaveTextEvent;
    FOnApplyImport: TScript104Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript104Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript104Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript104Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript104Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript104Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript104Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript104Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript109Script_JsTimerKind = (TScript109Script_tkSayLater, TScript109Script_tkDelayedBeep, TScript109Script_tkGeneric);
  TScript109Script_JsTimer = record
    Id: Integer;
    Kind: TScript109Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript109Script_JsTimerArray = array of TScript109Script_JsTimer;
  TScript109Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript109Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript109Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript109Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript109Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript109Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript109Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript109Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript109Script_JsBeepEvent;
    FOnSpeak: TScript109Script_JsSpeechEvent;
    FOnStopSpeech: TScript109Script_JsStopSpeechEvent;
    FOnSaveText: TScript109Script_JsSaveTextEvent;
    FOnApplyImport: TScript109Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript109Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript109Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript109Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript109Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript109Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript109Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript109Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript114Script_JsTimerKind = (TScript114Script_tkSayLater, TScript114Script_tkDelayedBeep, TScript114Script_tkGeneric);
  TScript114Script_JsTimer = record
    Id: Integer;
    Kind: TScript114Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript114Script_JsTimerArray = array of TScript114Script_JsTimer;
  TScript114Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript114Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript114Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript114Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript114Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript114Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript114Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript114Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript114Script_JsBeepEvent;
    FOnSpeak: TScript114Script_JsSpeechEvent;
    FOnStopSpeech: TScript114Script_JsStopSpeechEvent;
    FOnSaveText: TScript114Script_JsSaveTextEvent;
    FOnApplyImport: TScript114Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript114Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript114Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript114Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript114Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript114Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript114Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript114Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript119Script_JsTimerKind = (TScript119Script_tkSayLater, TScript119Script_tkDelayedBeep, TScript119Script_tkGeneric);
  TScript119Script_JsTimer = record
    Id: Integer;
    Kind: TScript119Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript119Script_JsTimerArray = array of TScript119Script_JsTimer;
  TScript119Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript119Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript119Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript119Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript119Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript119Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript119Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript119Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript119Script_JsBeepEvent;
    FOnSpeak: TScript119Script_JsSpeechEvent;
    FOnStopSpeech: TScript119Script_JsStopSpeechEvent;
    FOnSaveText: TScript119Script_JsSaveTextEvent;
    FOnApplyImport: TScript119Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript119Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript119Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript119Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript119Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript119Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript119Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript119Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript124Script_JsTimerKind = (TScript124Script_tkSayLater, TScript124Script_tkDelayedBeep, TScript124Script_tkGeneric);
  TScript124Script_JsTimer = record
    Id: Integer;
    Kind: TScript124Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript124Script_JsTimerArray = array of TScript124Script_JsTimer;
  TScript124Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript124Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript124Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript124Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript124Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript124Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript124Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript124Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript124Script_JsBeepEvent;
    FOnSpeak: TScript124Script_JsSpeechEvent;
    FOnStopSpeech: TScript124Script_JsStopSpeechEvent;
    FOnSaveText: TScript124Script_JsSaveTextEvent;
    FOnApplyImport: TScript124Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript124Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript124Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript124Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript124Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript124Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript124Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript124Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript129Script_JsTimerKind = (TScript129Script_tkSayLater, TScript129Script_tkDelayedBeep, TScript129Script_tkGeneric);
  TScript129Script_JsTimer = record
    Id: Integer;
    Kind: TScript129Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript129Script_JsTimerArray = array of TScript129Script_JsTimer;
  TScript129Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript129Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript129Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript129Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript129Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript129Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript129Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript129Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript129Script_JsBeepEvent;
    FOnSpeak: TScript129Script_JsSpeechEvent;
    FOnStopSpeech: TScript129Script_JsStopSpeechEvent;
    FOnSaveText: TScript129Script_JsSaveTextEvent;
    FOnApplyImport: TScript129Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript129Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript129Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript129Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript129Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript129Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript129Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript129Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript134Script_JsTimerKind = (TScript134Script_tkSayLater, TScript134Script_tkDelayedBeep, TScript134Script_tkGeneric);
  TScript134Script_JsTimer = record
    Id: Integer;
    Kind: TScript134Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript134Script_JsTimerArray = array of TScript134Script_JsTimer;
  TScript134Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript134Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript134Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript134Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript134Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript134Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript134Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript134Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript134Script_JsBeepEvent;
    FOnSpeak: TScript134Script_JsSpeechEvent;
    FOnStopSpeech: TScript134Script_JsStopSpeechEvent;
    FOnSaveText: TScript134Script_JsSaveTextEvent;
    FOnApplyImport: TScript134Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript134Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript134Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript134Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript134Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript134Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript134Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript134Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript139Script_JsTimerKind = (TScript139Script_tkSayLater, TScript139Script_tkDelayedBeep, TScript139Script_tkGeneric);
  TScript139Script_JsTimer = record
    Id: Integer;
    Kind: TScript139Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript139Script_JsTimerArray = array of TScript139Script_JsTimer;
  TScript139Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript139Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript139Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript139Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript139Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript139Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript139Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript139Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript139Script_JsBeepEvent;
    FOnSpeak: TScript139Script_JsSpeechEvent;
    FOnStopSpeech: TScript139Script_JsStopSpeechEvent;
    FOnSaveText: TScript139Script_JsSaveTextEvent;
    FOnApplyImport: TScript139Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript139Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript139Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript139Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript139Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript139Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript139Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript139Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript144Script_JsTimerKind = (TScript144Script_tkSayLater, TScript144Script_tkDelayedBeep, TScript144Script_tkGeneric);
  TScript144Script_JsTimer = record
    Id: Integer;
    Kind: TScript144Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript144Script_JsTimerArray = array of TScript144Script_JsTimer;
  TScript144Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript144Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript144Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript144Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript144Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript144Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript144Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript144Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript144Script_JsBeepEvent;
    FOnSpeak: TScript144Script_JsSpeechEvent;
    FOnStopSpeech: TScript144Script_JsStopSpeechEvent;
    FOnSaveText: TScript144Script_JsSaveTextEvent;
    FOnApplyImport: TScript144Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript144Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript144Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript144Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript144Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript144Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript144Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript144Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript149Script_JsTimerKind = (TScript149Script_tkSayLater, TScript149Script_tkDelayedBeep, TScript149Script_tkGeneric);
  TScript149Script_JsTimer = record
    Id: Integer;
    Kind: TScript149Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript149Script_JsTimerArray = array of TScript149Script_JsTimer;
  TScript149Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript149Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript149Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript149Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript149Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript149Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript149Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript149Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript149Script_JsBeepEvent;
    FOnSpeak: TScript149Script_JsSpeechEvent;
    FOnStopSpeech: TScript149Script_JsStopSpeechEvent;
    FOnSaveText: TScript149Script_JsSaveTextEvent;
    FOnApplyImport: TScript149Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript149Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript149Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript149Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript149Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript149Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript149Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript149Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript154Script_JsTimerKind = (TScript154Script_tkSayLater, TScript154Script_tkDelayedBeep, TScript154Script_tkGeneric);
  TScript154Script_JsTimer = record
    Id: Integer;
    Kind: TScript154Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript154Script_JsTimerArray = array of TScript154Script_JsTimer;
  TScript154Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript154Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript154Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript154Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript154Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript154Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript154Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fchoice: Int32;
    FEvent_choice: TX3DEvent;
    FBack_choice: TSFInt32;
    FDirty_choice: Boolean;
    FMasterGain: Single;
    FTimers: TScript154Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript154Script_JsBeepEvent;
    FOnSpeak: TScript154Script_JsSpeechEvent;
    FOnStopSpeech: TScript154Script_JsStopSpeechEvent;
    FOnSaveText: TScript154Script_JsSaveTextEvent;
    FOnApplyImport: TScript154Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript154Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript154Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript154Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript154Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript154Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript154Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript154Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_touchTime(Value: TX3DField; const Time: TX3DTime);
    procedure TouchTime(Value: TX3DField; const Time: TX3DTime);
  end;

  TMenuJinScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group4: TGroupNode;
  Viewpoint5: TViewpointNode;
  Group6: TGroupNode;
  Switch7: TSwitchNode;
  Group8: TGroupNode;
  Script9: TScriptNode;
  FieldVal10: TX3DEvent;
  FieldVal11: TX3DEvent;
  CompiledScript9List: array of TScript9Script;
  Inline12: TInlineNode;
  Group13: TGroupNode;
  Script14: TScriptNode;
  FieldVal15: TX3DEvent;
  FieldVal16: TX3DEvent;
  CompiledScript14List: array of TScript14Script;
  Inline17: TInlineNode;
  Group18: TGroupNode;
  Script19: TScriptNode;
  FieldVal20: TX3DEvent;
  FieldVal21: TX3DEvent;
  CompiledScript19List: array of TScript19Script;
  Inline22: TInlineNode;
  Group23: TGroupNode;
  Script24: TScriptNode;
  FieldVal25: TX3DEvent;
  FieldVal26: TX3DEvent;
  CompiledScript24List: array of TScript24Script;
  Inline27: TInlineNode;
  Group28: TGroupNode;
  Script29: TScriptNode;
  FieldVal30: TX3DEvent;
  FieldVal31: TX3DEvent;
  CompiledScript29List: array of TScript29Script;
  Inline32: TInlineNode;
  Group33: TGroupNode;
  Script34: TScriptNode;
  FieldVal35: TX3DEvent;
  FieldVal36: TX3DEvent;
  CompiledScript34List: array of TScript34Script;
  Inline37: TInlineNode;
  Group38: TGroupNode;
  Script39: TScriptNode;
  FieldVal40: TX3DEvent;
  FieldVal41: TX3DEvent;
  CompiledScript39List: array of TScript39Script;
  Inline42: TInlineNode;
  Group43: TGroupNode;
  Script44: TScriptNode;
  FieldVal45: TX3DEvent;
  FieldVal46: TX3DEvent;
  CompiledScript44List: array of TScript44Script;
  Inline47: TInlineNode;
  Group48: TGroupNode;
  Script49: TScriptNode;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  CompiledScript49List: array of TScript49Script;
  Inline52: TInlineNode;
  Group53: TGroupNode;
  Script54: TScriptNode;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  CompiledScript54List: array of TScript54Script;
  Inline57: TInlineNode;
  Group58: TGroupNode;
  Script59: TScriptNode;
  FieldVal60: TX3DEvent;
  FieldVal61: TX3DEvent;
  CompiledScript59List: array of TScript59Script;
  Inline62: TInlineNode;
  Group63: TGroupNode;
  Script64: TScriptNode;
  FieldVal65: TX3DEvent;
  FieldVal66: TX3DEvent;
  CompiledScript64List: array of TScript64Script;
  Inline67: TInlineNode;
  Group68: TGroupNode;
  Script69: TScriptNode;
  FieldVal70: TX3DEvent;
  FieldVal71: TX3DEvent;
  CompiledScript69List: array of TScript69Script;
  Inline72: TInlineNode;
  Group73: TGroupNode;
  Script74: TScriptNode;
  FieldVal75: TX3DEvent;
  FieldVal76: TX3DEvent;
  CompiledScript74List: array of TScript74Script;
  Inline77: TInlineNode;
  Group78: TGroupNode;
  Script79: TScriptNode;
  FieldVal80: TX3DEvent;
  FieldVal81: TX3DEvent;
  CompiledScript79List: array of TScript79Script;
  Inline82: TInlineNode;
  Group83: TGroupNode;
  Script84: TScriptNode;
  FieldVal85: TX3DEvent;
  FieldVal86: TX3DEvent;
  CompiledScript84List: array of TScript84Script;
  Inline87: TInlineNode;
  Group88: TGroupNode;
  Script89: TScriptNode;
  FieldVal90: TX3DEvent;
  FieldVal91: TX3DEvent;
  CompiledScript89List: array of TScript89Script;
  Inline92: TInlineNode;
  Group93: TGroupNode;
  Script94: TScriptNode;
  FieldVal95: TX3DEvent;
  FieldVal96: TX3DEvent;
  CompiledScript94List: array of TScript94Script;
  Inline97: TInlineNode;
  Group98: TGroupNode;
  Script99: TScriptNode;
  FieldVal100: TX3DEvent;
  FieldVal101: TX3DEvent;
  CompiledScript99List: array of TScript99Script;
  Inline102: TInlineNode;
  Group103: TGroupNode;
  Script104: TScriptNode;
  FieldVal105: TX3DEvent;
  FieldVal106: TX3DEvent;
  CompiledScript104List: array of TScript104Script;
  Inline107: TInlineNode;
  Group108: TGroupNode;
  Script109: TScriptNode;
  FieldVal110: TX3DEvent;
  FieldVal111: TX3DEvent;
  CompiledScript109List: array of TScript109Script;
  Inline112: TInlineNode;
  Group113: TGroupNode;
  Script114: TScriptNode;
  FieldVal115: TX3DEvent;
  FieldVal116: TX3DEvent;
  CompiledScript114List: array of TScript114Script;
  Inline117: TInlineNode;
  Group118: TGroupNode;
  Script119: TScriptNode;
  FieldVal120: TX3DEvent;
  FieldVal121: TX3DEvent;
  CompiledScript119List: array of TScript119Script;
  Inline122: TInlineNode;
  Group123: TGroupNode;
  Script124: TScriptNode;
  FieldVal125: TX3DEvent;
  FieldVal126: TX3DEvent;
  CompiledScript124List: array of TScript124Script;
  Inline127: TInlineNode;
  Group128: TGroupNode;
  Script129: TScriptNode;
  FieldVal130: TX3DEvent;
  FieldVal131: TX3DEvent;
  CompiledScript129List: array of TScript129Script;
  Inline132: TInlineNode;
  Group133: TGroupNode;
  Script134: TScriptNode;
  FieldVal135: TX3DEvent;
  FieldVal136: TX3DEvent;
  CompiledScript134List: array of TScript134Script;
  Inline137: TInlineNode;
  Group138: TGroupNode;
  Script139: TScriptNode;
  FieldVal140: TX3DEvent;
  FieldVal141: TX3DEvent;
  CompiledScript139List: array of TScript139Script;
  Inline142: TInlineNode;
  Group143: TGroupNode;
  Script144: TScriptNode;
  FieldVal145: TX3DEvent;
  FieldVal146: TX3DEvent;
  CompiledScript144List: array of TScript144Script;
  Inline147: TInlineNode;
  Group148: TGroupNode;
  Script149: TScriptNode;
  FieldVal150: TX3DEvent;
  FieldVal151: TX3DEvent;
  CompiledScript149List: array of TScript149Script;
  Inline152: TInlineNode;
  Group153: TGroupNode;
  Script154: TScriptNode;
  FieldVal155: TX3DEvent;
  FieldVal156: TX3DEvent;
  CompiledScript154List: array of TScript154Script;
  Inline157: TInlineNode;
  Transform158: TTransformNode;
  TouchSensor159: TTouchSensorNode;
  Shape160: TShapeNode;
  Appearance161: TAppearanceNode;
  Material162: TMaterialNode;
  Text163: TTextNode;
  FontStyle164: TFontStyleNode;
  Shape165: TShapeNode;
  Appearance166: TAppearanceNode;
  Material167: TMaterialNode;
  IndexedFaceSet168: TIndexedFaceSetNode;
  Coordinate169: TCoordinateNode;
  Transform170: TTransformNode;
  TouchSensor171: TTouchSensorNode;
  Shape172: TShapeNode;
  Appearance173: TAppearanceNode;
  Material174: TMaterialNode;
  Text175: TTextNode;
  FontStyle176: TFontStyleNode;
  Shape177: TShapeNode;
  Appearance178: TAppearanceNode;
  Material179: TMaterialNode;
  IndexedFaceSet180: TIndexedFaceSetNode;
  Coordinate181: TCoordinateNode;
  Transform182: TTransformNode;
  TouchSensor183: TTouchSensorNode;
  Shape184: TShapeNode;
  Appearance185: TAppearanceNode;
  Material186: TMaterialNode;
  Text187: TTextNode;
  FontStyle188: TFontStyleNode;
  Shape189: TShapeNode;
  Appearance190: TAppearanceNode;
  Material191: TMaterialNode;
  IndexedFaceSet192: TIndexedFaceSetNode;
  Coordinate193: TCoordinateNode;
  Transform194: TTransformNode;
  TouchSensor195: TTouchSensorNode;
  Shape196: TShapeNode;
  Appearance197: TAppearanceNode;
  Material198: TMaterialNode;
  Text199: TTextNode;
  FontStyle200: TFontStyleNode;
  Shape201: TShapeNode;
  Appearance202: TAppearanceNode;
  Material203: TMaterialNode;
  IndexedFaceSet204: TIndexedFaceSetNode;
  Coordinate205: TCoordinateNode;
  Transform206: TTransformNode;
  TouchSensor207: TTouchSensorNode;
  Shape208: TShapeNode;
  Appearance209: TAppearanceNode;
  Material210: TMaterialNode;
  Text211: TTextNode;
  FontStyle212: TFontStyleNode;
  Shape213: TShapeNode;
  Appearance214: TAppearanceNode;
  Material215: TMaterialNode;
  IndexedFaceSet216: TIndexedFaceSetNode;
  Coordinate217: TCoordinateNode;
  Transform218: TTransformNode;
  TouchSensor219: TTouchSensorNode;
  Shape220: TShapeNode;
  Appearance221: TAppearanceNode;
  Material222: TMaterialNode;
  Text223: TTextNode;
  FontStyle224: TFontStyleNode;
  Shape225: TShapeNode;
  Appearance226: TAppearanceNode;
  Material227: TMaterialNode;
  IndexedFaceSet228: TIndexedFaceSetNode;
  Coordinate229: TCoordinateNode;
  Transform230: TTransformNode;
  TouchSensor231: TTouchSensorNode;
  Shape232: TShapeNode;
  Appearance233: TAppearanceNode;
  Material234: TMaterialNode;
  Text235: TTextNode;
  FontStyle236: TFontStyleNode;
  Shape237: TShapeNode;
  Appearance238: TAppearanceNode;
  Material239: TMaterialNode;
  IndexedFaceSet240: TIndexedFaceSetNode;
  Coordinate241: TCoordinateNode;
  Transform242: TTransformNode;
  TouchSensor243: TTouchSensorNode;
  Shape244: TShapeNode;
  Appearance245: TAppearanceNode;
  Material246: TMaterialNode;
  Text247: TTextNode;
  FontStyle248: TFontStyleNode;
  Shape249: TShapeNode;
  Appearance250: TAppearanceNode;
  Material251: TMaterialNode;
  IndexedFaceSet252: TIndexedFaceSetNode;
  Coordinate253: TCoordinateNode;
  Transform254: TTransformNode;
  TouchSensor255: TTouchSensorNode;
  Shape256: TShapeNode;
  Appearance257: TAppearanceNode;
  Material258: TMaterialNode;
  Text259: TTextNode;
  FontStyle260: TFontStyleNode;
  Shape261: TShapeNode;
  Appearance262: TAppearanceNode;
  Material263: TMaterialNode;
  IndexedFaceSet264: TIndexedFaceSetNode;
  Coordinate265: TCoordinateNode;
  Transform266: TTransformNode;
  TouchSensor267: TTouchSensorNode;
  Shape268: TShapeNode;
  Appearance269: TAppearanceNode;
  Material270: TMaterialNode;
  Text271: TTextNode;
  FontStyle272: TFontStyleNode;
  Shape273: TShapeNode;
  Appearance274: TAppearanceNode;
  Material275: TMaterialNode;
  IndexedFaceSet276: TIndexedFaceSetNode;
  Coordinate277: TCoordinateNode;
  Transform278: TTransformNode;
  TouchSensor279: TTouchSensorNode;
  Shape280: TShapeNode;
  Appearance281: TAppearanceNode;
  Material282: TMaterialNode;
  Text283: TTextNode;
  FontStyle284: TFontStyleNode;
  Shape285: TShapeNode;
  Appearance286: TAppearanceNode;
  Material287: TMaterialNode;
  IndexedFaceSet288: TIndexedFaceSetNode;
  Coordinate289: TCoordinateNode;
  Transform290: TTransformNode;
  TouchSensor291: TTouchSensorNode;
  Shape292: TShapeNode;
  Appearance293: TAppearanceNode;
  Material294: TMaterialNode;
  Text295: TTextNode;
  FontStyle296: TFontStyleNode;
  Shape297: TShapeNode;
  Appearance298: TAppearanceNode;
  Material299: TMaterialNode;
  IndexedFaceSet300: TIndexedFaceSetNode;
  Coordinate301: TCoordinateNode;
  Transform302: TTransformNode;
  TouchSensor303: TTouchSensorNode;
  Shape304: TShapeNode;
  Appearance305: TAppearanceNode;
  Material306: TMaterialNode;
  Text307: TTextNode;
  FontStyle308: TFontStyleNode;
  Shape309: TShapeNode;
  Appearance310: TAppearanceNode;
  Material311: TMaterialNode;
  IndexedFaceSet312: TIndexedFaceSetNode;
  Coordinate313: TCoordinateNode;
  Transform314: TTransformNode;
  TouchSensor315: TTouchSensorNode;
  Shape316: TShapeNode;
  Appearance317: TAppearanceNode;
  Material318: TMaterialNode;
  Text319: TTextNode;
  FontStyle320: TFontStyleNode;
  Shape321: TShapeNode;
  Appearance322: TAppearanceNode;
  Material323: TMaterialNode;
  IndexedFaceSet324: TIndexedFaceSetNode;
  Coordinate325: TCoordinateNode;
  Transform326: TTransformNode;
  TouchSensor327: TTouchSensorNode;
  Shape328: TShapeNode;
  Appearance329: TAppearanceNode;
  Material330: TMaterialNode;
  Text331: TTextNode;
  FontStyle332: TFontStyleNode;
  Shape333: TShapeNode;
  Appearance334: TAppearanceNode;
  Material335: TMaterialNode;
  IndexedFaceSet336: TIndexedFaceSetNode;
  Coordinate337: TCoordinateNode;
  Transform338: TTransformNode;
  TouchSensor339: TTouchSensorNode;
  Shape340: TShapeNode;
  Appearance341: TAppearanceNode;
  Material342: TMaterialNode;
  Text343: TTextNode;
  FontStyle344: TFontStyleNode;
  Shape345: TShapeNode;
  Appearance346: TAppearanceNode;
  Material347: TMaterialNode;
  IndexedFaceSet348: TIndexedFaceSetNode;
  Coordinate349: TCoordinateNode;
  Transform350: TTransformNode;
  TouchSensor351: TTouchSensorNode;
  Shape352: TShapeNode;
  Appearance353: TAppearanceNode;
  Material354: TMaterialNode;
  Text355: TTextNode;
  FontStyle356: TFontStyleNode;
  Shape357: TShapeNode;
  Appearance358: TAppearanceNode;
  Material359: TMaterialNode;
  IndexedFaceSet360: TIndexedFaceSetNode;
  Coordinate361: TCoordinateNode;
  Transform362: TTransformNode;
  TouchSensor363: TTouchSensorNode;
  Shape364: TShapeNode;
  Appearance365: TAppearanceNode;
  Material366: TMaterialNode;
  Text367: TTextNode;
  FontStyle368: TFontStyleNode;
  Shape369: TShapeNode;
  Appearance370: TAppearanceNode;
  Material371: TMaterialNode;
  IndexedFaceSet372: TIndexedFaceSetNode;
  Coordinate373: TCoordinateNode;
  Transform374: TTransformNode;
  TouchSensor375: TTouchSensorNode;
  Shape376: TShapeNode;
  Appearance377: TAppearanceNode;
  Material378: TMaterialNode;
  Text379: TTextNode;
  FontStyle380: TFontStyleNode;
  Shape381: TShapeNode;
  Appearance382: TAppearanceNode;
  Material383: TMaterialNode;
  IndexedFaceSet384: TIndexedFaceSetNode;
  Coordinate385: TCoordinateNode;
  Transform386: TTransformNode;
  TouchSensor387: TTouchSensorNode;
  Shape388: TShapeNode;
  Appearance389: TAppearanceNode;
  Material390: TMaterialNode;
  Text391: TTextNode;
  FontStyle392: TFontStyleNode;
  Shape393: TShapeNode;
  Appearance394: TAppearanceNode;
  Material395: TMaterialNode;
  IndexedFaceSet396: TIndexedFaceSetNode;
  Coordinate397: TCoordinateNode;
  Transform398: TTransformNode;
  TouchSensor399: TTouchSensorNode;
  Shape400: TShapeNode;
  Appearance401: TAppearanceNode;
  Material402: TMaterialNode;
  Text403: TTextNode;
  FontStyle404: TFontStyleNode;
  Shape405: TShapeNode;
  Appearance406: TAppearanceNode;
  Material407: TMaterialNode;
  IndexedFaceSet408: TIndexedFaceSetNode;
  Coordinate409: TCoordinateNode;
  Transform410: TTransformNode;
  TouchSensor411: TTouchSensorNode;
  Shape412: TShapeNode;
  Appearance413: TAppearanceNode;
  Material414: TMaterialNode;
  Text415: TTextNode;
  FontStyle416: TFontStyleNode;
  Shape417: TShapeNode;
  Appearance418: TAppearanceNode;
  Material419: TMaterialNode;
  IndexedFaceSet420: TIndexedFaceSetNode;
  Coordinate421: TCoordinateNode;
  Transform422: TTransformNode;
  TouchSensor423: TTouchSensorNode;
  Shape424: TShapeNode;
  Appearance425: TAppearanceNode;
  Material426: TMaterialNode;
  Text427: TTextNode;
  FontStyle428: TFontStyleNode;
  Shape429: TShapeNode;
  Appearance430: TAppearanceNode;
  Material431: TMaterialNode;
  IndexedFaceSet432: TIndexedFaceSetNode;
  Coordinate433: TCoordinateNode;
  Transform434: TTransformNode;
  TouchSensor435: TTouchSensorNode;
  Shape436: TShapeNode;
  Appearance437: TAppearanceNode;
  Material438: TMaterialNode;
  Text439: TTextNode;
  FontStyle440: TFontStyleNode;
  Shape441: TShapeNode;
  Appearance442: TAppearanceNode;
  Material443: TMaterialNode;
  IndexedFaceSet444: TIndexedFaceSetNode;
  Coordinate445: TCoordinateNode;
  Transform446: TTransformNode;
  TouchSensor447: TTouchSensorNode;
  Shape448: TShapeNode;
  Appearance449: TAppearanceNode;
  Material450: TMaterialNode;
  Text451: TTextNode;
  FontStyle452: TFontStyleNode;
  Shape453: TShapeNode;
  Appearance454: TAppearanceNode;
  Material455: TMaterialNode;
  IndexedFaceSet456: TIndexedFaceSetNode;
  Coordinate457: TCoordinateNode;
  Transform458: TTransformNode;
  TouchSensor459: TTouchSensorNode;
  Shape460: TShapeNode;
  Appearance461: TAppearanceNode;
  Material462: TMaterialNode;
  Text463: TTextNode;
  FontStyle464: TFontStyleNode;
  Shape465: TShapeNode;
  Appearance466: TAppearanceNode;
  Material467: TMaterialNode;
  IndexedFaceSet468: TIndexedFaceSetNode;
  Coordinate469: TCoordinateNode;
  Transform470: TTransformNode;
  TouchSensor471: TTouchSensorNode;
  Shape472: TShapeNode;
  Appearance473: TAppearanceNode;
  Material474: TMaterialNode;
  Text475: TTextNode;
  FontStyle476: TFontStyleNode;
  Shape477: TShapeNode;
  Appearance478: TAppearanceNode;
  Material479: TMaterialNode;
  IndexedFaceSet480: TIndexedFaceSetNode;
  Coordinate481: TCoordinateNode;
  Transform482: TTransformNode;
  TouchSensor483: TTouchSensorNode;
  Shape484: TShapeNode;
  Appearance485: TAppearanceNode;
  Material486: TMaterialNode;
  Text487: TTextNode;
  FontStyle488: TFontStyleNode;
  Shape489: TShapeNode;
  Appearance490: TAppearanceNode;
  Material491: TMaterialNode;
  IndexedFaceSet492: TIndexedFaceSetNode;
  Coordinate493: TCoordinateNode;
  Transform494: TTransformNode;
  TouchSensor495: TTouchSensorNode;
  Shape496: TShapeNode;
  Appearance497: TAppearanceNode;
  Material498: TMaterialNode;
  Text499: TTextNode;
  FontStyle500: TFontStyleNode;
  Shape501: TShapeNode;
  Appearance502: TAppearanceNode;
  Material503: TMaterialNode;
  IndexedFaceSet504: TIndexedFaceSetNode;
  Coordinate505: TCoordinateNode;
  Transform506: TTransformNode;
  TouchSensor507: TTouchSensorNode;
  Shape508: TShapeNode;
  Appearance509: TAppearanceNode;
  Material510: TMaterialNode;
  Text511: TTextNode;
  FontStyle512: TFontStyleNode;
  Shape513: TShapeNode;
  Appearance514: TAppearanceNode;
  Material515: TMaterialNode;
  IndexedFaceSet516: TIndexedFaceSetNode;
  Coordinate517: TCoordinateNode;

constructor TScript9Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript9Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript9Script;
begin
  Result := TScript9Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript9Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript9Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript9Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript9Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript9Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript9Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript9Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript9Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript9Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript9Script.JsSpeechCancel;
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

function TScript9Script.JsSetTimeout(const AKind: TScript9Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript9Script.JsClearTimeout(const AId: Integer);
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

function TScript9Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript9Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript9Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript9Script.Consume(const E: String);
begin
end;

procedure TScript9Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript9Script_JsTimer;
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
      TScript9Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript9Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript9Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript9Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 0;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript9Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 0;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript14Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript14Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript14Script;
begin
  Result := TScript14Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript14Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript14Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript14Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript14Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript14Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript14Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript14Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript14Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript14Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript14Script.JsSpeechCancel;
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

function TScript14Script.JsSetTimeout(const AKind: TScript14Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript14Script.JsClearTimeout(const AId: Integer);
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

function TScript14Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript14Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript14Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript14Script.Consume(const E: String);
begin
end;

procedure TScript14Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript14Script_JsTimer;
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
      TScript14Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript14Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript14Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript14Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 1;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript14Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 1;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript19Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript19Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript19Script;
begin
  Result := TScript19Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript19Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript19Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript19Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript19Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript19Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript19Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript19Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript19Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript19Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript19Script.JsSpeechCancel;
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

function TScript19Script.JsSetTimeout(const AKind: TScript19Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript19Script.JsClearTimeout(const AId: Integer);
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

function TScript19Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript19Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript19Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript19Script.Consume(const E: String);
begin
end;

procedure TScript19Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript19Script_JsTimer;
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
      TScript19Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript19Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript19Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript19Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 2;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript19Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 2;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript24Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript24Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript24Script;
begin
  Result := TScript24Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript24Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript24Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript24Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript24Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript24Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript24Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript24Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript24Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript24Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript24Script.JsSpeechCancel;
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

function TScript24Script.JsSetTimeout(const AKind: TScript24Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript24Script.JsClearTimeout(const AId: Integer);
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

function TScript24Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript24Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript24Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript24Script.Consume(const E: String);
begin
end;

procedure TScript24Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript24Script_JsTimer;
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
      TScript24Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript24Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript24Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript24Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 3;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript24Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 3;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript29Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript29Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript29Script;
begin
  Result := TScript29Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript29Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript29Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript29Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript29Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript29Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript29Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript29Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript29Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript29Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript29Script.JsSpeechCancel;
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

function TScript29Script.JsSetTimeout(const AKind: TScript29Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript29Script.JsClearTimeout(const AId: Integer);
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

function TScript29Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript29Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript29Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript29Script.Consume(const E: String);
begin
end;

procedure TScript29Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript29Script_JsTimer;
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
      TScript29Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript29Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript29Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript29Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 4;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript29Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 4;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript34Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript34Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript34Script;
begin
  Result := TScript34Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript34Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript34Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript34Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript34Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript34Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript34Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript34Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript34Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript34Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript34Script.JsSpeechCancel;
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

function TScript34Script.JsSetTimeout(const AKind: TScript34Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript34Script.JsClearTimeout(const AId: Integer);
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

function TScript34Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript34Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript34Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript34Script.Consume(const E: String);
begin
end;

procedure TScript34Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript34Script_JsTimer;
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
      TScript34Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript34Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript34Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript34Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 5;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript34Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 5;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript39Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript39Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript39Script;
begin
  Result := TScript39Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript39Script.Destroy;
begin
  FreeAndNil(FBack_choice);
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
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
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
procedure TScript39Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript39Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 6;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript39Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 6;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript44Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript44Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript44Script;
begin
  Result := TScript44Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript44Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript44Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript44Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript44Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript44Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript44Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript44Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript44Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript44Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript44Script.JsSpeechCancel;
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

function TScript44Script.JsSetTimeout(const AKind: TScript44Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript44Script.JsClearTimeout(const AId: Integer);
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

function TScript44Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript44Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript44Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript44Script.Consume(const E: String);
begin
end;

procedure TScript44Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript44Script_JsTimer;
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
      TScript44Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript44Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript44Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript44Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 7;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript44Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 7;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript49Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript49Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript49Script;
begin
  Result := TScript49Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript49Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript49Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript49Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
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
procedure TScript49Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript49Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 8;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript49Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 8;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript54Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript54Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript54Script;
begin
  Result := TScript54Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript54Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript54Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript54Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript54Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript54Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript54Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript54Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript54Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript54Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript54Script.JsSpeechCancel;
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

function TScript54Script.JsSetTimeout(const AKind: TScript54Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript54Script.JsClearTimeout(const AId: Integer);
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

function TScript54Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript54Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript54Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript54Script.Consume(const E: String);
begin
end;

procedure TScript54Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript54Script_JsTimer;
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
      TScript54Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript54Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript54Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript54Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 9;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript54Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 9;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript59Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript59Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript59Script;
begin
  Result := TScript59Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript59Script.Destroy;
begin
  FreeAndNil(FBack_choice);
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
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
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
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript59Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 10;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript59Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 10;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript64Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript64Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript64Script;
begin
  Result := TScript64Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript64Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript64Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript64Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript64Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript64Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript64Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript64Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript64Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript64Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript64Script.JsSpeechCancel;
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

function TScript64Script.JsSetTimeout(const AKind: TScript64Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript64Script.JsClearTimeout(const AId: Integer);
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

function TScript64Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript64Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript64Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript64Script.Consume(const E: String);
begin
end;

procedure TScript64Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript64Script_JsTimer;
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
      TScript64Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript64Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript64Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript64Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 11;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript64Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 11;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript69Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript69Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript69Script;
begin
  Result := TScript69Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript69Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript69Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript69Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript69Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript69Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript69Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript69Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript69Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript69Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript69Script.JsSpeechCancel;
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

function TScript69Script.JsSetTimeout(const AKind: TScript69Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript69Script.JsClearTimeout(const AId: Integer);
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

function TScript69Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript69Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript69Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript69Script.Consume(const E: String);
begin
end;

procedure TScript69Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript69Script_JsTimer;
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
      TScript69Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript69Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript69Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript69Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 12;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript69Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 12;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript74Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript74Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript74Script;
begin
  Result := TScript74Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript74Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript74Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript74Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript74Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript74Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript74Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript74Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript74Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript74Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript74Script.JsSpeechCancel;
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

function TScript74Script.JsSetTimeout(const AKind: TScript74Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript74Script.JsClearTimeout(const AId: Integer);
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

function TScript74Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript74Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript74Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript74Script.Consume(const E: String);
begin
end;

procedure TScript74Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript74Script_JsTimer;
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
      TScript74Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript74Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript74Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript74Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 13;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript74Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 13;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript79Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript79Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript79Script;
begin
  Result := TScript79Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript79Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript79Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript79Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript79Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript79Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript79Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript79Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript79Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript79Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript79Script.JsSpeechCancel;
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

function TScript79Script.JsSetTimeout(const AKind: TScript79Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript79Script.JsClearTimeout(const AId: Integer);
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

function TScript79Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript79Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript79Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript79Script.Consume(const E: String);
begin
end;

procedure TScript79Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript79Script_JsTimer;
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
      TScript79Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript79Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript79Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript79Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 14;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript79Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 14;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript84Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript84Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript84Script;
begin
  Result := TScript84Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript84Script.Destroy;
begin
  FreeAndNil(FBack_choice);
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
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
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
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript84Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 15;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript84Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 15;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript89Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript89Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript89Script;
begin
  Result := TScript89Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript89Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript89Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript89Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript89Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript89Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript89Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript89Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript89Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript89Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript89Script.JsSpeechCancel;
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

function TScript89Script.JsSetTimeout(const AKind: TScript89Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript89Script.JsClearTimeout(const AId: Integer);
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

function TScript89Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript89Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript89Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript89Script.Consume(const E: String);
begin
end;

procedure TScript89Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript89Script_JsTimer;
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
      TScript89Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript89Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript89Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript89Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 16;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript89Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 16;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript94Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript94Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript94Script;
begin
  Result := TScript94Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript94Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript94Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript94Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript94Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript94Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript94Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript94Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript94Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript94Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript94Script.JsSpeechCancel;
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

function TScript94Script.JsSetTimeout(const AKind: TScript94Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript94Script.JsClearTimeout(const AId: Integer);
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

function TScript94Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript94Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript94Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript94Script.Consume(const E: String);
begin
end;

procedure TScript94Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript94Script_JsTimer;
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
      TScript94Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript94Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript94Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript94Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 17;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript94Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 17;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript99Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript99Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript99Script;
begin
  Result := TScript99Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript99Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript99Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript99Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript99Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript99Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript99Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript99Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript99Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript99Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript99Script.JsSpeechCancel;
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

function TScript99Script.JsSetTimeout(const AKind: TScript99Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript99Script.JsClearTimeout(const AId: Integer);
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

function TScript99Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript99Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript99Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript99Script.Consume(const E: String);
begin
end;

procedure TScript99Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript99Script_JsTimer;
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
      TScript99Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript99Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript99Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript99Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 18;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript99Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 18;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript104Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript104Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript104Script;
begin
  Result := TScript104Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript104Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript104Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript104Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript104Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript104Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript104Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript104Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript104Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript104Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript104Script.JsSpeechCancel;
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

function TScript104Script.JsSetTimeout(const AKind: TScript104Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript104Script.JsClearTimeout(const AId: Integer);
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

function TScript104Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript104Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript104Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript104Script.Consume(const E: String);
begin
end;

procedure TScript104Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript104Script_JsTimer;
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
      TScript104Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript104Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript104Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript104Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 19;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript104Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 19;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript109Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript109Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript109Script;
begin
  Result := TScript109Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript109Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript109Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript109Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript109Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript109Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript109Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript109Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript109Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript109Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript109Script.JsSpeechCancel;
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

function TScript109Script.JsSetTimeout(const AKind: TScript109Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript109Script.JsClearTimeout(const AId: Integer);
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

function TScript109Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript109Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript109Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript109Script.Consume(const E: String);
begin
end;

procedure TScript109Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript109Script_JsTimer;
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
      TScript109Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript109Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript109Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript109Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 20;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript109Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 20;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript114Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript114Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript114Script;
begin
  Result := TScript114Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript114Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript114Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript114Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript114Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript114Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript114Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript114Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript114Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript114Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript114Script.JsSpeechCancel;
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

function TScript114Script.JsSetTimeout(const AKind: TScript114Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript114Script.JsClearTimeout(const AId: Integer);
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

function TScript114Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript114Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript114Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript114Script.Consume(const E: String);
begin
end;

procedure TScript114Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript114Script_JsTimer;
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
      TScript114Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript114Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript114Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript114Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 21;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript114Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 21;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript119Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript119Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript119Script;
begin
  Result := TScript119Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript119Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript119Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript119Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript119Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript119Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript119Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript119Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript119Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript119Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript119Script.JsSpeechCancel;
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

function TScript119Script.JsSetTimeout(const AKind: TScript119Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript119Script.JsClearTimeout(const AId: Integer);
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

function TScript119Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript119Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript119Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript119Script.Consume(const E: String);
begin
end;

procedure TScript119Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript119Script_JsTimer;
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
      TScript119Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript119Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript119Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript119Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 22;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript119Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 22;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript124Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript124Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript124Script;
begin
  Result := TScript124Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript124Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript124Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript124Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript124Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript124Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript124Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript124Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript124Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript124Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript124Script.JsSpeechCancel;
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

function TScript124Script.JsSetTimeout(const AKind: TScript124Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript124Script.JsClearTimeout(const AId: Integer);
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

function TScript124Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript124Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript124Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript124Script.Consume(const E: String);
begin
end;

procedure TScript124Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript124Script_JsTimer;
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
      TScript124Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript124Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript124Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript124Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 23;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript124Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 23;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript129Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript129Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript129Script;
begin
  Result := TScript129Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript129Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript129Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript129Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript129Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript129Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript129Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript129Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript129Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript129Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript129Script.JsSpeechCancel;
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

function TScript129Script.JsSetTimeout(const AKind: TScript129Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript129Script.JsClearTimeout(const AId: Integer);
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

function TScript129Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript129Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript129Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript129Script.Consume(const E: String);
begin
end;

procedure TScript129Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript129Script_JsTimer;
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
      TScript129Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript129Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript129Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript129Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 24;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript129Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 24;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript134Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript134Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript134Script;
begin
  Result := TScript134Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript134Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript134Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript134Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript134Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript134Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript134Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript134Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript134Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript134Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript134Script.JsSpeechCancel;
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

function TScript134Script.JsSetTimeout(const AKind: TScript134Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript134Script.JsClearTimeout(const AId: Integer);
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

function TScript134Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript134Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript134Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript134Script.Consume(const E: String);
begin
end;

procedure TScript134Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript134Script_JsTimer;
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
      TScript134Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript134Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript134Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript134Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 25;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript134Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 25;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript139Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript139Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript139Script;
begin
  Result := TScript139Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript139Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript139Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript139Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript139Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript139Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript139Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript139Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript139Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript139Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript139Script.JsSpeechCancel;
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

function TScript139Script.JsSetTimeout(const AKind: TScript139Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript139Script.JsClearTimeout(const AId: Integer);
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

function TScript139Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript139Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript139Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript139Script.Consume(const E: String);
begin
end;

procedure TScript139Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript139Script_JsTimer;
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
      TScript139Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript139Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript139Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript139Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 26;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript139Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 26;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript144Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript144Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript144Script;
begin
  Result := TScript144Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript144Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript144Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript144Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript144Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript144Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript144Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript144Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript144Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript144Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript144Script.JsSpeechCancel;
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

function TScript144Script.JsSetTimeout(const AKind: TScript144Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript144Script.JsClearTimeout(const AId: Integer);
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

function TScript144Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript144Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript144Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript144Script.Consume(const E: String);
begin
end;

procedure TScript144Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript144Script_JsTimer;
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
      TScript144Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript144Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript144Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript144Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 27;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript144Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 27;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript149Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript149Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript149Script;
begin
  Result := TScript149Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript149Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript149Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript149Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript149Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript149Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript149Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript149Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript149Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript149Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript149Script.JsSpeechCancel;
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

function TScript149Script.JsSetTimeout(const AKind: TScript149Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript149Script.JsClearTimeout(const AId: Integer);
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

function TScript149Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript149Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript149Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript149Script.Consume(const E: String);
begin
end;

procedure TScript149Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript149Script_JsTimer;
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
      TScript149Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript149Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript149Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript149Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 28;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript149Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 28;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

constructor TScript154Script.Create(const AHandlerPrefix: String; const AEvent_choice: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fchoice := 0;
  FEvent_choice := nil;
  FBack_choice := TSFInt32.Create(nil, False, 'choice', 0);
  FDirty_choice := False;
  FEvent_choice := AEvent_choice;
end;

class function TScript154Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript154Script;
begin
  Result := TScript154Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('choice'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript154Script.Destroy;
begin
  FreeAndNil(FBack_choice);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript154Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript154Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_choice then
  begin
    FDirty_choice := False;
    if FEvent_choice <> nil then
    begin
      FBack_choice.Value := Fchoice;
      FEvent_choice.Send(FBack_choice, Time);
    end;
  end;
end;

function TScript154Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript154Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript154Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript154Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript154Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript154Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript154Script.JsSpeechCancel;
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

function TScript154Script.JsSetTimeout(const AKind: TScript154Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript154Script.JsClearTimeout(const AId: Integer);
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

function TScript154Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript154Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript154Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript154Script.Consume(const E: String);
begin
end;

procedure TScript154Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript154Script_JsTimer;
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
      TScript154Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript154Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript154Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_touchTime', {$ifdef FPC}@{$endif}Set_touchTime);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'touchTime', {$ifdef FPC}@{$endif}TouchTime);
end;

procedure TScript154Script.Set_touchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 29;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TScript154Script.TouchTime(Value: TX3DField; const Time: TX3DTime);
begin
  Fchoice := 29;
  FDirty_choice := True;
  FlushOutputs(Time);
end;

procedure TMenuJinScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script9_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript9List);
    Prefix := 'Script9_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript9List, Idx + 1);
    CompiledScript9List[Idx] := TScript9Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script14_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript14List);
    Prefix := 'Script14_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript14List, Idx + 1);
    CompiledScript14List[Idx] := TScript14Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script19_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript19List);
    Prefix := 'Script19_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript19List, Idx + 1);
    CompiledScript19List[Idx] := TScript19Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script24_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript24List);
    Prefix := 'Script24_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript24List, Idx + 1);
    CompiledScript24List[Idx] := TScript24Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script29_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript29List);
    Prefix := 'Script29_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript29List, Idx + 1);
    CompiledScript29List[Idx] := TScript29Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script34_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript34List);
    Prefix := 'Script34_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript34List, Idx + 1);
    CompiledScript34List[Idx] := TScript34Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script39_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript39List);
    Prefix := 'Script39_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript39List, Idx + 1);
    CompiledScript39List[Idx] := TScript39Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script44_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript44List);
    Prefix := 'Script44_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript44List, Idx + 1);
    CompiledScript44List[Idx] := TScript44Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script49_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript49List);
    Prefix := 'Script49_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript49List, Idx + 1);
    CompiledScript49List[Idx] := TScript49Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script54_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript54List);
    Prefix := 'Script54_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript54List, Idx + 1);
    CompiledScript54List[Idx] := TScript54Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script59_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript59List);
    Prefix := 'Script59_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript59List, Idx + 1);
    CompiledScript59List[Idx] := TScript59Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script64_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript64List);
    Prefix := 'Script64_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript64List, Idx + 1);
    CompiledScript64List[Idx] := TScript64Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script69_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript69List);
    Prefix := 'Script69_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript69List, Idx + 1);
    CompiledScript69List[Idx] := TScript69Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script74_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript74List);
    Prefix := 'Script74_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript74List, Idx + 1);
    CompiledScript74List[Idx] := TScript74Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script79_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript79List);
    Prefix := 'Script79_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript79List, Idx + 1);
    CompiledScript79List[Idx] := TScript79Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script84_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript84List);
    Prefix := 'Script84_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript84List, Idx + 1);
    CompiledScript84List[Idx] := TScript84Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script89_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript89List);
    Prefix := 'Script89_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript89List, Idx + 1);
    CompiledScript89List[Idx] := TScript89Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script94_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript94List);
    Prefix := 'Script94_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript94List, Idx + 1);
    CompiledScript94List[Idx] := TScript94Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script99_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript99List);
    Prefix := 'Script99_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript99List, Idx + 1);
    CompiledScript99List[Idx] := TScript99Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script104_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript104List);
    Prefix := 'Script104_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript104List, Idx + 1);
    CompiledScript104List[Idx] := TScript104Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script109_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript109List);
    Prefix := 'Script109_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript109List, Idx + 1);
    CompiledScript109List[Idx] := TScript109Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script114_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript114List);
    Prefix := 'Script114_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript114List, Idx + 1);
    CompiledScript114List[Idx] := TScript114Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script119_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript119List);
    Prefix := 'Script119_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript119List, Idx + 1);
    CompiledScript119List[Idx] := TScript119Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script124_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript124List);
    Prefix := 'Script124_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript124List, Idx + 1);
    CompiledScript124List[Idx] := TScript124Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script129_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript129List);
    Prefix := 'Script129_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript129List, Idx + 1);
    CompiledScript129List[Idx] := TScript129Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script134_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript134List);
    Prefix := 'Script134_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript134List, Idx + 1);
    CompiledScript134List[Idx] := TScript134Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script139_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript139List);
    Prefix := 'Script139_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript139List, Idx + 1);
    CompiledScript139List[Idx] := TScript139Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script144_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript144List);
    Prefix := 'Script144_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript144List, Idx + 1);
    CompiledScript144List[Idx] := TScript144Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script149_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript149List);
    Prefix := 'Script149_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript149List, Idx + 1);
    CompiledScript149List[Idx] := TScript149Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script154_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript154List);
    Prefix := 'Script154_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_touchTime=' + Prefix + 'set_touchTime' + LineEnding +
      'touchTime=' + Prefix + 'touchTime']);
    SetLength(CompiledScript154List, Idx + 1);
    CompiledScript154List[Idx] := TScript154Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitMenuJinPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'Menu.x3d';
X3D0.Meta['creator'] := 'John Carlson';
Group4 := TGroupNode.Create;
Viewpoint5 := TViewpointNode.Create;
Viewpoint5.Position := Vector3(0, 20, 110);
Group4.FdChildren.Add(Viewpoint5);
Group6 := TGroupNode.Create;
Switch7 := TSwitchNode.Create;
Switch7.X3DName := 'SceneSwitcher';
Switch7.WhichChoice := 0;
Group8 := TGroupNode.Create;
Script9 := TScriptNode.Create;
Script9.X3DName := 'Choice0';
FieldVal10 := TSFTime.CreateEvent(Script9, 'touchTime', True);
Script9.AddCustomFieldOrEvent(FieldVal10);
FieldVal11 := TSFInt32.CreateEvent(Script9, 'choice', False);
Script9.AddCustomFieldOrEvent(FieldVal11);
Script9.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script9_set_touchTime' + LineEnding +
  'touchTime=Script9_touchTime']);
Group8.FdChildren.Add(Script9);
Inline12 := TInlineNode.Create;
Inline12.X3DName := 'JinBlink';
Inline12.SetUrl(['../resources/JinBlink.x3d', 'JinBlink.x3d']);
Group8.FdChildren.Add(Inline12);
Switch7.FdChildren.Add(Group8);
Group13 := TGroupNode.Create;
Script14 := TScriptNode.Create;
Script14.X3DName := 'Choice1';
FieldVal15 := TSFTime.CreateEvent(Script14, 'touchTime', True);
Script14.AddCustomFieldOrEvent(FieldVal15);
FieldVal16 := TSFInt32.CreateEvent(Script14, 'choice', False);
Script14.AddCustomFieldOrEvent(FieldVal16);
Script14.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script14_set_touchTime' + LineEnding +
  'touchTime=Script14_touchTime']);
Group13.FdChildren.Add(Script14);
Inline17 := TInlineNode.Create;
Inline17.X3DName := 'JinBrowLowerer';
Inline17.SetUrl(['../resources/JinBrowLowerer.x3d', 'JinBrowLowerer.x3d']);
end;

procedure InitMenuJinPart1;
begin
Group13.FdChildren.Add(Inline17);
Switch7.FdChildren.Add(Group13);
Group18 := TGroupNode.Create;
Script19 := TScriptNode.Create;
Script19.X3DName := 'Choice2';
FieldVal20 := TSFTime.CreateEvent(Script19, 'touchTime', True);
Script19.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TSFInt32.CreateEvent(Script19, 'choice', False);
Script19.AddCustomFieldOrEvent(FieldVal21);
Script19.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script19_set_touchTime' + LineEnding +
  'touchTime=Script19_touchTime']);
Group18.FdChildren.Add(Script19);
Inline22 := TInlineNode.Create;
Inline22.X3DName := 'JinCheekPuffer';
Inline22.SetUrl(['../resources/JinCheekPuffer.x3d', 'JinCheekPuffer.x3d']);
Group18.FdChildren.Add(Inline22);
Switch7.FdChildren.Add(Group18);
Group23 := TGroupNode.Create;
Script24 := TScriptNode.Create;
Script24.X3DName := 'Choice3';
FieldVal25 := TSFTime.CreateEvent(Script24, 'touchTime', True);
Script24.AddCustomFieldOrEvent(FieldVal25);
FieldVal26 := TSFInt32.CreateEvent(Script24, 'choice', False);
Script24.AddCustomFieldOrEvent(FieldVal26);
Script24.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script24_set_touchTime' + LineEnding +
  'touchTime=Script24_touchTime']);
Group23.FdChildren.Add(Script24);
Inline27 := TInlineNode.Create;
Inline27.X3DName := 'JinCheekRaiser';
Inline27.SetUrl(['../resources/JinCheekRaiser.x3d', 'JinCheekRaiser.x3d']);
Group23.FdChildren.Add(Inline27);
Switch7.FdChildren.Add(Group23);
Group28 := TGroupNode.Create;
Script29 := TScriptNode.Create;
Script29.X3DName := 'Choice4';
FieldVal30 := TSFTime.CreateEvent(Script29, 'touchTime', True);
Script29.AddCustomFieldOrEvent(FieldVal30);
FieldVal31 := TSFInt32.CreateEvent(Script29, 'choice', False);
Script29.AddCustomFieldOrEvent(FieldVal31);
Script29.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script29_set_touchTime' + LineEnding +
  'touchTime=Script29_touchTime']);
Group28.FdChildren.Add(Script29);
Inline32 := TInlineNode.Create;
end;

procedure InitMenuJinPart2;
begin
Inline32.X3DName := 'JinChinRaiser';
Inline32.SetUrl(['../resources/JinChinRaiser.x3d', 'JinChinRaiser.x3d']);
Group28.FdChildren.Add(Inline32);
Switch7.FdChildren.Add(Group28);
Group33 := TGroupNode.Create;
Script34 := TScriptNode.Create;
Script34.X3DName := 'Choice5';
FieldVal35 := TSFTime.CreateEvent(Script34, 'touchTime', True);
Script34.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFInt32.CreateEvent(Script34, 'choice', False);
Script34.AddCustomFieldOrEvent(FieldVal36);
Script34.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script34_set_touchTime' + LineEnding +
  'touchTime=Script34_touchTime']);
Group33.FdChildren.Add(Script34);
Inline37 := TInlineNode.Create;
Inline37.X3DName := 'JinDimpler';
Inline37.SetUrl(['../resources/JinDimpler.x3d', 'JinDimpler.x3d']);
Group33.FdChildren.Add(Inline37);
Switch7.FdChildren.Add(Group33);
Group38 := TGroupNode.Create;
Script39 := TScriptNode.Create;
Script39.X3DName := 'Choice6';
FieldVal40 := TSFTime.CreateEvent(Script39, 'touchTime', True);
Script39.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFInt32.CreateEvent(Script39, 'choice', False);
Script39.AddCustomFieldOrEvent(FieldVal41);
Script39.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script39_set_touchTime' + LineEnding +
  'touchTime=Script39_touchTime']);
Group38.FdChildren.Add(Script39);
Inline42 := TInlineNode.Create;
Inline42.X3DName := 'JinEyesClosed';
Inline42.SetUrl(['../resources/JinEyesClosed.x3d', 'JinEyesClosed.x3d']);
Group38.FdChildren.Add(Inline42);
Switch7.FdChildren.Add(Group38);
Group43 := TGroupNode.Create;
Script44 := TScriptNode.Create;
Script44.X3DName := 'Choice7';
FieldVal45 := TSFTime.CreateEvent(Script44, 'touchTime', True);
Script44.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFInt32.CreateEvent(Script44, 'choice', False);
Script44.AddCustomFieldOrEvent(FieldVal46);
Script44.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script44_set_touchTime' + LineEnding +
  'touchTime=Script44_touchTime']);
end;

procedure InitMenuJinPart3;
begin
Group43.FdChildren.Add(Script44);
Inline47 := TInlineNode.Create;
Inline47.X3DName := 'JinInnerBrowRaiser';
Inline47.SetUrl(['../resources/JinInnerBrowRaiser.x3d', 'JinInnerBrowRaiser.x3d']);
Group43.FdChildren.Add(Inline47);
Switch7.FdChildren.Add(Group43);
Group48 := TGroupNode.Create;
Script49 := TScriptNode.Create;
Script49.X3DName := 'Choice8';
FieldVal50 := TSFTime.CreateEvent(Script49, 'touchTime', True);
Script49.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFInt32.CreateEvent(Script49, 'choice', False);
Script49.AddCustomFieldOrEvent(FieldVal51);
Script49.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script49_set_touchTime' + LineEnding +
  'touchTime=Script49_touchTime']);
Group48.FdChildren.Add(Script49);
Inline52 := TInlineNode.Create;
Inline52.X3DName := 'JinJawDrop';
Inline52.SetUrl(['../resources/JinJawDrop.x3d', 'JinJawDrop.x3d']);
Group48.FdChildren.Add(Inline52);
Switch7.FdChildren.Add(Group48);
Group53 := TGroupNode.Create;
Script54 := TScriptNode.Create;
Script54.X3DName := 'Choice9';
FieldVal55 := TSFTime.CreateEvent(Script54, 'touchTime', True);
Script54.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFInt32.CreateEvent(Script54, 'choice', False);
Script54.AddCustomFieldOrEvent(FieldVal56);
Script54.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script54_set_touchTime' + LineEnding +
  'touchTime=Script54_touchTime']);
Group53.FdChildren.Add(Script54);
Inline57 := TInlineNode.Create;
Inline57.X3DName := 'JinLidDroop';
Inline57.SetUrl(['../resources/JinLidDroop.x3d', 'JinLidDroop.x3d']);
Group53.FdChildren.Add(Inline57);
Switch7.FdChildren.Add(Group53);
Group58 := TGroupNode.Create;
Script59 := TScriptNode.Create;
Script59.X3DName := 'Choice10';
FieldVal60 := TSFTime.CreateEvent(Script59, 'touchTime', True);
Script59.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TSFInt32.CreateEvent(Script59, 'choice', False);
end;

procedure InitMenuJinPart4;
begin
Script59.AddCustomFieldOrEvent(FieldVal61);
Script59.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script59_set_touchTime' + LineEnding +
  'touchTime=Script59_touchTime']);
Group58.FdChildren.Add(Script59);
Inline62 := TInlineNode.Create;
Inline62.X3DName := 'JinLidTightener';
Inline62.SetUrl(['../resources/JinLidTightener.x3d', 'JinLidTightener.x3d']);
Group58.FdChildren.Add(Inline62);
Switch7.FdChildren.Add(Group58);
Group63 := TGroupNode.Create;
Script64 := TScriptNode.Create;
Script64.X3DName := 'Choice11';
FieldVal65 := TSFTime.CreateEvent(Script64, 'touchTime', True);
Script64.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TSFInt32.CreateEvent(Script64, 'choice', False);
Script64.AddCustomFieldOrEvent(FieldVal66);
Script64.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script64_set_touchTime' + LineEnding +
  'touchTime=Script64_touchTime']);
Group63.FdChildren.Add(Script64);
Inline67 := TInlineNode.Create;
Inline67.X3DName := 'JinLipCornerDepressor';
Inline67.SetUrl(['../resources/JinLipCornerDepressor.x3d', 'JinLipCornerDepressor.x3d']);
Group63.FdChildren.Add(Inline67);
Switch7.FdChildren.Add(Group63);
Group68 := TGroupNode.Create;
Script69 := TScriptNode.Create;
Script69.X3DName := 'Choice12';
FieldVal70 := TSFTime.CreateEvent(Script69, 'touchTime', True);
Script69.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFInt32.CreateEvent(Script69, 'choice', False);
Script69.AddCustomFieldOrEvent(FieldVal71);
Script69.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script69_set_touchTime' + LineEnding +
  'touchTime=Script69_touchTime']);
Group68.FdChildren.Add(Script69);
Inline72 := TInlineNode.Create;
Inline72.X3DName := 'JinLipCornerPuller';
Inline72.SetUrl(['../resources/JinLipCornerPuller.x3d', 'JinLipCornerPuller.x3d']);
Group68.FdChildren.Add(Inline72);
Switch7.FdChildren.Add(Group68);
Group73 := TGroupNode.Create;
Script74 := TScriptNode.Create;
Script74.X3DName := 'Choice13';
FieldVal75 := TSFTime.CreateEvent(Script74, 'touchTime', True);
end;

procedure InitMenuJinPart5;
begin
Script74.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFInt32.CreateEvent(Script74, 'choice', False);
Script74.AddCustomFieldOrEvent(FieldVal76);
Script74.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script74_set_touchTime' + LineEnding +
  'touchTime=Script74_touchTime']);
Group73.FdChildren.Add(Script74);
Inline77 := TInlineNode.Create;
Inline77.X3DName := 'JinLipFunneler';
Inline77.SetUrl(['../resources/JinLipFunneler.x3d', 'JinLipFunneler.x3d']);
Group73.FdChildren.Add(Inline77);
Switch7.FdChildren.Add(Group73);
Group78 := TGroupNode.Create;
Script79 := TScriptNode.Create;
Script79.X3DName := 'Choice14';
FieldVal80 := TSFTime.CreateEvent(Script79, 'touchTime', True);
Script79.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFInt32.CreateEvent(Script79, 'choice', False);
Script79.AddCustomFieldOrEvent(FieldVal81);
Script79.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script79_set_touchTime' + LineEnding +
  'touchTime=Script79_touchTime']);
Group78.FdChildren.Add(Script79);
Inline82 := TInlineNode.Create;
Inline82.X3DName := 'JinLipPressor';
Inline82.SetUrl(['../resources/JinLipPressor.x3d', 'JinLipPressor.x3d']);
Group78.FdChildren.Add(Inline82);
Switch7.FdChildren.Add(Group78);
Group83 := TGroupNode.Create;
Script84 := TScriptNode.Create;
Script84.X3DName := 'Choice15';
FieldVal85 := TSFTime.CreateEvent(Script84, 'touchTime', True);
Script84.AddCustomFieldOrEvent(FieldVal85);
FieldVal86 := TSFInt32.CreateEvent(Script84, 'choice', False);
Script84.AddCustomFieldOrEvent(FieldVal86);
Script84.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script84_set_touchTime' + LineEnding +
  'touchTime=Script84_touchTime']);
Group83.FdChildren.Add(Script84);
Inline87 := TInlineNode.Create;
Inline87.X3DName := 'JinLipPuckerer';
Inline87.SetUrl(['../resources/JinLipPuckerer.x3d', 'JinLipPuckerer.x3d']);
Group83.FdChildren.Add(Inline87);
Switch7.FdChildren.Add(Group83);
Group88 := TGroupNode.Create;
Script89 := TScriptNode.Create;
end;

procedure InitMenuJinPart6;
begin
Script89.X3DName := 'Choice16';
FieldVal90 := TSFTime.CreateEvent(Script89, 'touchTime', True);
Script89.AddCustomFieldOrEvent(FieldVal90);
FieldVal91 := TSFInt32.CreateEvent(Script89, 'choice', False);
Script89.AddCustomFieldOrEvent(FieldVal91);
Script89.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script89_set_touchTime' + LineEnding +
  'touchTime=Script89_touchTime']);
Group88.FdChildren.Add(Script89);
Inline92 := TInlineNode.Create;
Inline92.X3DName := 'JinLipsPart';
Inline92.SetUrl(['../resources/JinLipsPart.x3d', 'JinLipsPart.x3d']);
Group88.FdChildren.Add(Inline92);
Switch7.FdChildren.Add(Group88);
Group93 := TGroupNode.Create;
Script94 := TScriptNode.Create;
Script94.X3DName := 'Choice17';
FieldVal95 := TSFTime.CreateEvent(Script94, 'touchTime', True);
Script94.AddCustomFieldOrEvent(FieldVal95);
FieldVal96 := TSFInt32.CreateEvent(Script94, 'choice', False);
Script94.AddCustomFieldOrEvent(FieldVal96);
Script94.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script94_set_touchTime' + LineEnding +
  'touchTime=Script94_touchTime']);
Group93.FdChildren.Add(Script94);
Inline97 := TInlineNode.Create;
Inline97.X3DName := 'JinLipStretcher';
Inline97.SetUrl(['../resources/JinLipStretcher.x3d', 'JinLipStretcher.x3d']);
Group93.FdChildren.Add(Inline97);
Switch7.FdChildren.Add(Group93);
Group98 := TGroupNode.Create;
Script99 := TScriptNode.Create;
Script99.X3DName := 'Choice18';
FieldVal100 := TSFTime.CreateEvent(Script99, 'touchTime', True);
Script99.AddCustomFieldOrEvent(FieldVal100);
FieldVal101 := TSFInt32.CreateEvent(Script99, 'choice', False);
Script99.AddCustomFieldOrEvent(FieldVal101);
Script99.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script99_set_touchTime' + LineEnding +
  'touchTime=Script99_touchTime']);
Group98.FdChildren.Add(Script99);
Inline102 := TInlineNode.Create;
Inline102.X3DName := 'JinLipSuck';
Inline102.SetUrl(['../resources/JinLipSuck.x3d', 'JinLipSuck.x3d']);
Group98.FdChildren.Add(Inline102);
Switch7.FdChildren.Add(Group98);
end;

procedure InitMenuJinPart7;
begin
Group103 := TGroupNode.Create;
Script104 := TScriptNode.Create;
Script104.X3DName := 'Choice19';
FieldVal105 := TSFTime.CreateEvent(Script104, 'touchTime', True);
Script104.AddCustomFieldOrEvent(FieldVal105);
FieldVal106 := TSFInt32.CreateEvent(Script104, 'choice', False);
Script104.AddCustomFieldOrEvent(FieldVal106);
Script104.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script104_set_touchTime' + LineEnding +
  'touchTime=Script104_touchTime']);
Group103.FdChildren.Add(Script104);
Inline107 := TInlineNode.Create;
Inline107.X3DName := 'JinLipTightener';
Inline107.SetUrl(['../resources/JinLipTightener.x3d', 'JinLipTightener.x3d']);
Group103.FdChildren.Add(Inline107);
Switch7.FdChildren.Add(Group103);
Group108 := TGroupNode.Create;
Script109 := TScriptNode.Create;
Script109.X3DName := 'Choice20';
FieldVal110 := TSFTime.CreateEvent(Script109, 'touchTime', True);
Script109.AddCustomFieldOrEvent(FieldVal110);
FieldVal111 := TSFInt32.CreateEvent(Script109, 'choice', False);
Script109.AddCustomFieldOrEvent(FieldVal111);
Script109.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script109_set_touchTime' + LineEnding +
  'touchTime=Script109_touchTime']);
Group108.FdChildren.Add(Script109);
Inline112 := TInlineNode.Create;
Inline112.X3DName := 'JinLowerLipDepressor';
Inline112.SetUrl(['../resources/JinLowerLipDepressor.x3d', 'JinLowerLipDepressor.x3d']);
Group108.FdChildren.Add(Inline112);
Switch7.FdChildren.Add(Group108);
Group113 := TGroupNode.Create;
Script114 := TScriptNode.Create;
Script114.X3DName := 'Choice21';
FieldVal115 := TSFTime.CreateEvent(Script114, 'touchTime', True);
Script114.AddCustomFieldOrEvent(FieldVal115);
FieldVal116 := TSFInt32.CreateEvent(Script114, 'choice', False);
Script114.AddCustomFieldOrEvent(FieldVal116);
Script114.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script114_set_touchTime' + LineEnding +
  'touchTime=Script114_touchTime']);
Group113.FdChildren.Add(Script114);
Inline117 := TInlineNode.Create;
Inline117.X3DName := 'JinMouthStretch';
Inline117.SetUrl(['../resources/JinMouthStretch.x3d', 'JinMouthStretch.x3d']);
end;

procedure InitMenuJinPart8;
begin
Group113.FdChildren.Add(Inline117);
Switch7.FdChildren.Add(Group113);
Group118 := TGroupNode.Create;
Script119 := TScriptNode.Create;
Script119.X3DName := 'Choice22';
FieldVal120 := TSFTime.CreateEvent(Script119, 'touchTime', True);
Script119.AddCustomFieldOrEvent(FieldVal120);
FieldVal121 := TSFInt32.CreateEvent(Script119, 'choice', False);
Script119.AddCustomFieldOrEvent(FieldVal121);
Script119.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script119_set_touchTime' + LineEnding +
  'touchTime=Script119_touchTime']);
Group118.FdChildren.Add(Script119);
Inline122 := TInlineNode.Create;
Inline122.X3DName := 'JinNasolabialDeepener';
Inline122.SetUrl(['../resources/JinNasolabialDeepener.x3d', 'JinNasolabialDeepener.x3d']);
Group118.FdChildren.Add(Inline122);
Switch7.FdChildren.Add(Group118);
Group123 := TGroupNode.Create;
Script124 := TScriptNode.Create;
Script124.X3DName := 'Choice23';
FieldVal125 := TSFTime.CreateEvent(Script124, 'touchTime', True);
Script124.AddCustomFieldOrEvent(FieldVal125);
FieldVal126 := TSFInt32.CreateEvent(Script124, 'choice', False);
Script124.AddCustomFieldOrEvent(FieldVal126);
Script124.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script124_set_touchTime' + LineEnding +
  'touchTime=Script124_touchTime']);
Group123.FdChildren.Add(Script124);
Inline127 := TInlineNode.Create;
Inline127.X3DName := 'JinNoseWrinkler';
Inline127.SetUrl(['../resources/JinNoseWrinkler.x3d', 'JinNoseWrinkler.x3d']);
Group123.FdChildren.Add(Inline127);
Switch7.FdChildren.Add(Group123);
Group128 := TGroupNode.Create;
Script129 := TScriptNode.Create;
Script129.X3DName := 'Choice24';
FieldVal130 := TSFTime.CreateEvent(Script129, 'touchTime', True);
Script129.AddCustomFieldOrEvent(FieldVal130);
FieldVal131 := TSFInt32.CreateEvent(Script129, 'choice', False);
Script129.AddCustomFieldOrEvent(FieldVal131);
Script129.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script129_set_touchTime' + LineEnding +
  'touchTime=Script129_touchTime']);
Group128.FdChildren.Add(Script129);
Inline132 := TInlineNode.Create;
end;

procedure InitMenuJinPart9;
begin
Inline132.X3DName := 'JinOuterBrowRaiser';
Inline132.SetUrl(['../resources/JinOuterBrowRaiser.x3d', 'JinOuterBrowRaiser.x3d']);
Group128.FdChildren.Add(Inline132);
Switch7.FdChildren.Add(Group128);
Group133 := TGroupNode.Create;
Script134 := TScriptNode.Create;
Script134.X3DName := 'Choice25';
FieldVal135 := TSFTime.CreateEvent(Script134, 'touchTime', True);
Script134.AddCustomFieldOrEvent(FieldVal135);
FieldVal136 := TSFInt32.CreateEvent(Script134, 'choice', False);
Script134.AddCustomFieldOrEvent(FieldVal136);
Script134.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script134_set_touchTime' + LineEnding +
  'touchTime=Script134_touchTime']);
Group133.FdChildren.Add(Script134);
Inline137 := TInlineNode.Create;
Inline137.X3DName := 'JinSlit';
Inline137.SetUrl(['../resources/JinSlit.x3d', 'JinSlit.x3d']);
Group133.FdChildren.Add(Inline137);
Switch7.FdChildren.Add(Group133);
Group138 := TGroupNode.Create;
Script139 := TScriptNode.Create;
Script139.X3DName := 'Choice26';
FieldVal140 := TSFTime.CreateEvent(Script139, 'touchTime', True);
Script139.AddCustomFieldOrEvent(FieldVal140);
FieldVal141 := TSFInt32.CreateEvent(Script139, 'choice', False);
Script139.AddCustomFieldOrEvent(FieldVal141);
Script139.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script139_set_touchTime' + LineEnding +
  'touchTime=Script139_touchTime']);
Group138.FdChildren.Add(Script139);
Inline142 := TInlineNode.Create;
Inline142.X3DName := 'JinSquint';
Inline142.SetUrl(['../resources/JinSquint.x3d', 'JinSquint.x3d']);
Group138.FdChildren.Add(Inline142);
Switch7.FdChildren.Add(Group138);
Group143 := TGroupNode.Create;
Script144 := TScriptNode.Create;
Script144.X3DName := 'Choice27';
FieldVal145 := TSFTime.CreateEvent(Script144, 'touchTime', True);
Script144.AddCustomFieldOrEvent(FieldVal145);
FieldVal146 := TSFInt32.CreateEvent(Script144, 'choice', False);
Script144.AddCustomFieldOrEvent(FieldVal146);
Script144.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script144_set_touchTime' + LineEnding +
  'touchTime=Script144_touchTime']);
end;

procedure InitMenuJinPart10;
begin
Group143.FdChildren.Add(Script144);
Inline147 := TInlineNode.Create;
Inline147.X3DName := 'JinUpperLidRaiser';
Inline147.SetUrl(['../resources/JinUpperLidRaiser.x3d', 'JinUpperLidRaiser.x3d']);
Group143.FdChildren.Add(Inline147);
Switch7.FdChildren.Add(Group143);
Group148 := TGroupNode.Create;
Script149 := TScriptNode.Create;
Script149.X3DName := 'Choice28';
FieldVal150 := TSFTime.CreateEvent(Script149, 'touchTime', True);
Script149.AddCustomFieldOrEvent(FieldVal150);
FieldVal151 := TSFInt32.CreateEvent(Script149, 'choice', False);
Script149.AddCustomFieldOrEvent(FieldVal151);
Script149.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script149_set_touchTime' + LineEnding +
  'touchTime=Script149_touchTime']);
Group148.FdChildren.Add(Script149);
Inline152 := TInlineNode.Create;
Inline152.X3DName := 'JinUpperLipRaiser';
Inline152.SetUrl(['../resources/JinUpperLipRaiser.x3d', 'JinUpperLipRaiser.x3d']);
Group148.FdChildren.Add(Inline152);
Switch7.FdChildren.Add(Group148);
Group153 := TGroupNode.Create;
Script154 := TScriptNode.Create;
Script154.X3DName := 'Choice29';
FieldVal155 := TSFTime.CreateEvent(Script154, 'touchTime', True);
Script154.AddCustomFieldOrEvent(FieldVal155);
FieldVal156 := TSFInt32.CreateEvent(Script154, 'choice', False);
Script154.AddCustomFieldOrEvent(FieldVal156);
Script154.SetUrl(['compiled:' + LineEnding +
  'set_touchTime=Script154_set_touchTime' + LineEnding +
  'touchTime=Script154_touchTime']);
Group153.FdChildren.Add(Script154);
Inline157 := TInlineNode.Create;
Inline157.X3DName := 'JinWink';
Inline157.SetUrl(['../resources/JinWink.x3d', 'JinWink.x3d']);
Group153.FdChildren.Add(Inline157);
Switch7.FdChildren.Add(Group153);
Group6.FdChildren.Add(Switch7);
Transform158 := TTransformNode.Create;
Transform158.Translation := Vector3(48, 63.4, 0);
TouchSensor159 := TTouchSensorNode.Create;
TouchSensor159.X3DName := 'JinBlink_Sensor';
TouchSensor159.Description := 'TSJinBlink';
end;

procedure InitMenuJinPart11;
begin
Transform158.FdChildren.Add(TouchSensor159);
Shape160 := TShapeNode.Create;
Appearance161 := TAppearanceNode.Create;
Material162 := TMaterialNode.Create;
Material162.DiffuseColor := Vector3(1, 1, 1);
Appearance161.Material := Material162;
Shape160.Appearance := Appearance161;
Text163 := TTextNode.Create;
Text163.SetText(['JinBlink']);
FontStyle164 := TFontStyleNode.Create;
FontStyle164.Size := 2.4;
FontStyle164.Spacing := 1.2;
FontStyle164.Justify := fjMiddle;
FontStyle164.JustifyMinor := fjMiddle;
Text163.FontStyle := FontStyle164;
Shape160.Geometry := Text163;
Transform158.FdChildren.Add(Shape160);
Shape165 := TShapeNode.Create;
Appearance166 := TAppearanceNode.Create;
Material167 := TMaterialNode.Create;
Material167.DiffuseColor := Vector3(0, 0, 1);
Appearance166.Material := Material167;
Shape165.Appearance := Appearance166;
IndexedFaceSet168 := TIndexedFaceSetNode.Create;
IndexedFaceSet168.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate169 := TCoordinateNode.Create;
Coordinate169.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet168.Coord := Coordinate169;
Shape165.Geometry := IndexedFaceSet168;
Transform158.FdChildren.Add(Shape165);
Group6.FdChildren.Add(Transform158);
Transform170 := TTransformNode.Create;
Transform170.Translation := Vector3(48, 60.4, 0);
TouchSensor171 := TTouchSensorNode.Create;
TouchSensor171.X3DName := 'JinBrowLowerer_Sensor';
TouchSensor171.Description := 'TSJinBrowLowerer';
Transform170.FdChildren.Add(TouchSensor171);
Shape172 := TShapeNode.Create;
Appearance173 := TAppearanceNode.Create;
Material174 := TMaterialNode.Create;
end;

procedure InitMenuJinPart12;
begin
Material174.DiffuseColor := Vector3(1, 1, 1);
Appearance173.Material := Material174;
Shape172.Appearance := Appearance173;
Text175 := TTextNode.Create;
Text175.SetText(['JinBrowLowerer']);
FontStyle176 := TFontStyleNode.Create;
FontStyle176.Size := 2.4;
FontStyle176.Spacing := 1.2;
FontStyle176.Justify := fjMiddle;
FontStyle176.JustifyMinor := fjMiddle;
Text175.FontStyle := FontStyle176;
Shape172.Geometry := Text175;
Transform170.FdChildren.Add(Shape172);
Shape177 := TShapeNode.Create;
Appearance178 := TAppearanceNode.Create;
Material179 := TMaterialNode.Create;
Material179.DiffuseColor := Vector3(0, 0, 1);
Appearance178.Material := Material179;
Shape177.Appearance := Appearance178;
IndexedFaceSet180 := TIndexedFaceSetNode.Create;
IndexedFaceSet180.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate181 := TCoordinateNode.Create;
Coordinate181.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet180.Coord := Coordinate181;
Shape177.Geometry := IndexedFaceSet180;
Transform170.FdChildren.Add(Shape177);
Group6.FdChildren.Add(Transform170);
Transform182 := TTransformNode.Create;
Transform182.Translation := Vector3(48, 57.4, 0);
TouchSensor183 := TTouchSensorNode.Create;
TouchSensor183.X3DName := 'JinCheekPuffer_Sensor';
TouchSensor183.Description := 'TSJinCheekPuffer';
Transform182.FdChildren.Add(TouchSensor183);
Shape184 := TShapeNode.Create;
Appearance185 := TAppearanceNode.Create;
Material186 := TMaterialNode.Create;
Material186.DiffuseColor := Vector3(1, 1, 1);
Appearance185.Material := Material186;
Shape184.Appearance := Appearance185;
Text187 := TTextNode.Create;
end;

procedure InitMenuJinPart13;
begin
Text187.SetText(['JinCheekPuffer']);
FontStyle188 := TFontStyleNode.Create;
FontStyle188.Size := 2.4;
FontStyle188.Spacing := 1.2;
FontStyle188.Justify := fjMiddle;
FontStyle188.JustifyMinor := fjMiddle;
Text187.FontStyle := FontStyle188;
Shape184.Geometry := Text187;
Transform182.FdChildren.Add(Shape184);
Shape189 := TShapeNode.Create;
Appearance190 := TAppearanceNode.Create;
Material191 := TMaterialNode.Create;
Material191.DiffuseColor := Vector3(0, 0, 1);
Appearance190.Material := Material191;
Shape189.Appearance := Appearance190;
IndexedFaceSet192 := TIndexedFaceSetNode.Create;
IndexedFaceSet192.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate193 := TCoordinateNode.Create;
Coordinate193.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet192.Coord := Coordinate193;
Shape189.Geometry := IndexedFaceSet192;
Transform182.FdChildren.Add(Shape189);
Group6.FdChildren.Add(Transform182);
Transform194 := TTransformNode.Create;
Transform194.Translation := Vector3(48, 54.4, 0);
TouchSensor195 := TTouchSensorNode.Create;
TouchSensor195.X3DName := 'JinCheekRaiser_Sensor';
TouchSensor195.Description := 'TSJinCheekRaiser';
Transform194.FdChildren.Add(TouchSensor195);
Shape196 := TShapeNode.Create;
Appearance197 := TAppearanceNode.Create;
Material198 := TMaterialNode.Create;
Material198.DiffuseColor := Vector3(1, 1, 1);
Appearance197.Material := Material198;
Shape196.Appearance := Appearance197;
Text199 := TTextNode.Create;
Text199.SetText(['JinCheekRaiser']);
FontStyle200 := TFontStyleNode.Create;
FontStyle200.Size := 2.4;
FontStyle200.Spacing := 1.2;
end;

procedure InitMenuJinPart14;
begin
FontStyle200.Justify := fjMiddle;
FontStyle200.JustifyMinor := fjMiddle;
Text199.FontStyle := FontStyle200;
Shape196.Geometry := Text199;
Transform194.FdChildren.Add(Shape196);
Shape201 := TShapeNode.Create;
Appearance202 := TAppearanceNode.Create;
Material203 := TMaterialNode.Create;
Material203.DiffuseColor := Vector3(0, 0, 1);
Appearance202.Material := Material203;
Shape201.Appearance := Appearance202;
IndexedFaceSet204 := TIndexedFaceSetNode.Create;
IndexedFaceSet204.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate205 := TCoordinateNode.Create;
Coordinate205.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet204.Coord := Coordinate205;
Shape201.Geometry := IndexedFaceSet204;
Transform194.FdChildren.Add(Shape201);
Group6.FdChildren.Add(Transform194);
Transform206 := TTransformNode.Create;
Transform206.Translation := Vector3(48, 51.4, 0);
TouchSensor207 := TTouchSensorNode.Create;
TouchSensor207.X3DName := 'JinChinRaiser_Sensor';
TouchSensor207.Description := 'TSJinChinRaiser';
Transform206.FdChildren.Add(TouchSensor207);
Shape208 := TShapeNode.Create;
Appearance209 := TAppearanceNode.Create;
Material210 := TMaterialNode.Create;
Material210.DiffuseColor := Vector3(1, 1, 1);
Appearance209.Material := Material210;
Shape208.Appearance := Appearance209;
Text211 := TTextNode.Create;
Text211.SetText(['JinChinRaiser']);
FontStyle212 := TFontStyleNode.Create;
FontStyle212.Size := 2.4;
FontStyle212.Spacing := 1.2;
FontStyle212.Justify := fjMiddle;
FontStyle212.JustifyMinor := fjMiddle;
Text211.FontStyle := FontStyle212;
Shape208.Geometry := Text211;
end;

procedure InitMenuJinPart15;
begin
Transform206.FdChildren.Add(Shape208);
Shape213 := TShapeNode.Create;
Appearance214 := TAppearanceNode.Create;
Material215 := TMaterialNode.Create;
Material215.DiffuseColor := Vector3(0, 0, 1);
Appearance214.Material := Material215;
Shape213.Appearance := Appearance214;
IndexedFaceSet216 := TIndexedFaceSetNode.Create;
IndexedFaceSet216.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate217 := TCoordinateNode.Create;
Coordinate217.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet216.Coord := Coordinate217;
Shape213.Geometry := IndexedFaceSet216;
Transform206.FdChildren.Add(Shape213);
Group6.FdChildren.Add(Transform206);
Transform218 := TTransformNode.Create;
Transform218.Translation := Vector3(48, 48.4, 0);
TouchSensor219 := TTouchSensorNode.Create;
TouchSensor219.X3DName := 'JinDimpler_Sensor';
TouchSensor219.Description := 'TSJinDimpler';
Transform218.FdChildren.Add(TouchSensor219);
Shape220 := TShapeNode.Create;
Appearance221 := TAppearanceNode.Create;
Material222 := TMaterialNode.Create;
Material222.DiffuseColor := Vector3(1, 1, 1);
Appearance221.Material := Material222;
Shape220.Appearance := Appearance221;
Text223 := TTextNode.Create;
Text223.SetText(['JinDimpler']);
FontStyle224 := TFontStyleNode.Create;
FontStyle224.Size := 2.4;
FontStyle224.Spacing := 1.2;
FontStyle224.Justify := fjMiddle;
FontStyle224.JustifyMinor := fjMiddle;
Text223.FontStyle := FontStyle224;
Shape220.Geometry := Text223;
Transform218.FdChildren.Add(Shape220);
Shape225 := TShapeNode.Create;
Appearance226 := TAppearanceNode.Create;
Material227 := TMaterialNode.Create;
end;

procedure InitMenuJinPart16;
begin
Material227.DiffuseColor := Vector3(0, 0, 1);
Appearance226.Material := Material227;
Shape225.Appearance := Appearance226;
IndexedFaceSet228 := TIndexedFaceSetNode.Create;
IndexedFaceSet228.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate229 := TCoordinateNode.Create;
Coordinate229.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet228.Coord := Coordinate229;
Shape225.Geometry := IndexedFaceSet228;
Transform218.FdChildren.Add(Shape225);
Group6.FdChildren.Add(Transform218);
Transform230 := TTransformNode.Create;
Transform230.Translation := Vector3(48, 45.4, 0);
TouchSensor231 := TTouchSensorNode.Create;
TouchSensor231.X3DName := 'JinEyesClosed_Sensor';
TouchSensor231.Description := 'TSJinEyesClosed';
Transform230.FdChildren.Add(TouchSensor231);
Shape232 := TShapeNode.Create;
Appearance233 := TAppearanceNode.Create;
Material234 := TMaterialNode.Create;
Material234.DiffuseColor := Vector3(1, 1, 1);
Appearance233.Material := Material234;
Shape232.Appearance := Appearance233;
Text235 := TTextNode.Create;
Text235.SetText(['JinEyesClosed']);
FontStyle236 := TFontStyleNode.Create;
FontStyle236.Size := 2.4;
FontStyle236.Spacing := 1.2;
FontStyle236.Justify := fjMiddle;
FontStyle236.JustifyMinor := fjMiddle;
Text235.FontStyle := FontStyle236;
Shape232.Geometry := Text235;
Transform230.FdChildren.Add(Shape232);
Shape237 := TShapeNode.Create;
Appearance238 := TAppearanceNode.Create;
Material239 := TMaterialNode.Create;
Material239.DiffuseColor := Vector3(0, 0, 1);
Appearance238.Material := Material239;
Shape237.Appearance := Appearance238;
IndexedFaceSet240 := TIndexedFaceSetNode.Create;
end;

procedure InitMenuJinPart17;
begin
IndexedFaceSet240.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate241 := TCoordinateNode.Create;
Coordinate241.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet240.Coord := Coordinate241;
Shape237.Geometry := IndexedFaceSet240;
Transform230.FdChildren.Add(Shape237);
Group6.FdChildren.Add(Transform230);
Transform242 := TTransformNode.Create;
Transform242.Translation := Vector3(48, 42.4, 0);
TouchSensor243 := TTouchSensorNode.Create;
TouchSensor243.X3DName := 'JinInnerBrowRaiser_Sensor';
TouchSensor243.Description := 'TSJinInnerBrowRaiser';
Transform242.FdChildren.Add(TouchSensor243);
Shape244 := TShapeNode.Create;
Appearance245 := TAppearanceNode.Create;
Material246 := TMaterialNode.Create;
Material246.DiffuseColor := Vector3(1, 1, 1);
Appearance245.Material := Material246;
Shape244.Appearance := Appearance245;
Text247 := TTextNode.Create;
Text247.SetText(['JinInnerBrowRaiser']);
FontStyle248 := TFontStyleNode.Create;
FontStyle248.Size := 2.4;
FontStyle248.Spacing := 1.2;
FontStyle248.Justify := fjMiddle;
FontStyle248.JustifyMinor := fjMiddle;
Text247.FontStyle := FontStyle248;
Shape244.Geometry := Text247;
Transform242.FdChildren.Add(Shape244);
Shape249 := TShapeNode.Create;
Appearance250 := TAppearanceNode.Create;
Material251 := TMaterialNode.Create;
Material251.DiffuseColor := Vector3(0, 0, 1);
Appearance250.Material := Material251;
Shape249.Appearance := Appearance250;
IndexedFaceSet252 := TIndexedFaceSetNode.Create;
IndexedFaceSet252.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate253 := TCoordinateNode.Create;
Coordinate253.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet252.Coord := Coordinate253;
end;

procedure InitMenuJinPart18;
begin
Shape249.Geometry := IndexedFaceSet252;
Transform242.FdChildren.Add(Shape249);
Group6.FdChildren.Add(Transform242);
Transform254 := TTransformNode.Create;
Transform254.Translation := Vector3(48, 39.4, 0);
TouchSensor255 := TTouchSensorNode.Create;
TouchSensor255.X3DName := 'JinJawDrop_Sensor';
TouchSensor255.Description := 'TSJinJawDrop';
Transform254.FdChildren.Add(TouchSensor255);
Shape256 := TShapeNode.Create;
Appearance257 := TAppearanceNode.Create;
Material258 := TMaterialNode.Create;
Material258.DiffuseColor := Vector3(1, 1, 1);
Appearance257.Material := Material258;
Shape256.Appearance := Appearance257;
Text259 := TTextNode.Create;
Text259.SetText(['JinJawDrop']);
FontStyle260 := TFontStyleNode.Create;
FontStyle260.Size := 2.4;
FontStyle260.Spacing := 1.2;
FontStyle260.Justify := fjMiddle;
FontStyle260.JustifyMinor := fjMiddle;
Text259.FontStyle := FontStyle260;
Shape256.Geometry := Text259;
Transform254.FdChildren.Add(Shape256);
Shape261 := TShapeNode.Create;
Appearance262 := TAppearanceNode.Create;
Material263 := TMaterialNode.Create;
Material263.DiffuseColor := Vector3(0, 0, 1);
Appearance262.Material := Material263;
Shape261.Appearance := Appearance262;
IndexedFaceSet264 := TIndexedFaceSetNode.Create;
IndexedFaceSet264.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate265 := TCoordinateNode.Create;
Coordinate265.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet264.Coord := Coordinate265;
Shape261.Geometry := IndexedFaceSet264;
Transform254.FdChildren.Add(Shape261);
Group6.FdChildren.Add(Transform254);
Transform266 := TTransformNode.Create;
end;

procedure InitMenuJinPart19;
begin
Transform266.Translation := Vector3(48, 36.4, 0);
TouchSensor267 := TTouchSensorNode.Create;
TouchSensor267.X3DName := 'JinLidDroop_Sensor';
TouchSensor267.Description := 'TSJinLidDroop';
Transform266.FdChildren.Add(TouchSensor267);
Shape268 := TShapeNode.Create;
Appearance269 := TAppearanceNode.Create;
Material270 := TMaterialNode.Create;
Material270.DiffuseColor := Vector3(1, 1, 1);
Appearance269.Material := Material270;
Shape268.Appearance := Appearance269;
Text271 := TTextNode.Create;
Text271.SetText(['JinLidDroop']);
FontStyle272 := TFontStyleNode.Create;
FontStyle272.Size := 2.4;
FontStyle272.Spacing := 1.2;
FontStyle272.Justify := fjMiddle;
FontStyle272.JustifyMinor := fjMiddle;
Text271.FontStyle := FontStyle272;
Shape268.Geometry := Text271;
Transform266.FdChildren.Add(Shape268);
Shape273 := TShapeNode.Create;
Appearance274 := TAppearanceNode.Create;
Material275 := TMaterialNode.Create;
Material275.DiffuseColor := Vector3(0, 0, 1);
Appearance274.Material := Material275;
Shape273.Appearance := Appearance274;
IndexedFaceSet276 := TIndexedFaceSetNode.Create;
IndexedFaceSet276.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate277 := TCoordinateNode.Create;
Coordinate277.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet276.Coord := Coordinate277;
Shape273.Geometry := IndexedFaceSet276;
Transform266.FdChildren.Add(Shape273);
Group6.FdChildren.Add(Transform266);
Transform278 := TTransformNode.Create;
Transform278.Translation := Vector3(48, 33.4, 0);
TouchSensor279 := TTouchSensorNode.Create;
TouchSensor279.X3DName := 'JinLidTightener_Sensor';
TouchSensor279.Description := 'TSJinLidTightener';
end;

procedure InitMenuJinPart20;
begin
Transform278.FdChildren.Add(TouchSensor279);
Shape280 := TShapeNode.Create;
Appearance281 := TAppearanceNode.Create;
Material282 := TMaterialNode.Create;
Material282.DiffuseColor := Vector3(1, 1, 1);
Appearance281.Material := Material282;
Shape280.Appearance := Appearance281;
Text283 := TTextNode.Create;
Text283.SetText(['JinLidTightener']);
FontStyle284 := TFontStyleNode.Create;
FontStyle284.Size := 2.4;
FontStyle284.Spacing := 1.2;
FontStyle284.Justify := fjMiddle;
FontStyle284.JustifyMinor := fjMiddle;
Text283.FontStyle := FontStyle284;
Shape280.Geometry := Text283;
Transform278.FdChildren.Add(Shape280);
Shape285 := TShapeNode.Create;
Appearance286 := TAppearanceNode.Create;
Material287 := TMaterialNode.Create;
Material287.DiffuseColor := Vector3(0, 0, 1);
Appearance286.Material := Material287;
Shape285.Appearance := Appearance286;
IndexedFaceSet288 := TIndexedFaceSetNode.Create;
IndexedFaceSet288.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate289 := TCoordinateNode.Create;
Coordinate289.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet288.Coord := Coordinate289;
Shape285.Geometry := IndexedFaceSet288;
Transform278.FdChildren.Add(Shape285);
Group6.FdChildren.Add(Transform278);
Transform290 := TTransformNode.Create;
Transform290.Translation := Vector3(48, 30.4, 0);
TouchSensor291 := TTouchSensorNode.Create;
TouchSensor291.X3DName := 'JinLipCornerDepressor_Sensor';
TouchSensor291.Description := 'TSJinLipCornerDepressor';
Transform290.FdChildren.Add(TouchSensor291);
Shape292 := TShapeNode.Create;
Appearance293 := TAppearanceNode.Create;
Material294 := TMaterialNode.Create;
end;

procedure InitMenuJinPart21;
begin
Material294.DiffuseColor := Vector3(1, 1, 1);
Appearance293.Material := Material294;
Shape292.Appearance := Appearance293;
Text295 := TTextNode.Create;
Text295.SetText(['JinLipCornerDepressor']);
FontStyle296 := TFontStyleNode.Create;
FontStyle296.Size := 2.4;
FontStyle296.Spacing := 1.2;
FontStyle296.Justify := fjMiddle;
FontStyle296.JustifyMinor := fjMiddle;
Text295.FontStyle := FontStyle296;
Shape292.Geometry := Text295;
Transform290.FdChildren.Add(Shape292);
Shape297 := TShapeNode.Create;
Appearance298 := TAppearanceNode.Create;
Material299 := TMaterialNode.Create;
Material299.DiffuseColor := Vector3(0, 0, 1);
Appearance298.Material := Material299;
Shape297.Appearance := Appearance298;
IndexedFaceSet300 := TIndexedFaceSetNode.Create;
IndexedFaceSet300.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate301 := TCoordinateNode.Create;
Coordinate301.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet300.Coord := Coordinate301;
Shape297.Geometry := IndexedFaceSet300;
Transform290.FdChildren.Add(Shape297);
Group6.FdChildren.Add(Transform290);
Transform302 := TTransformNode.Create;
Transform302.Translation := Vector3(48, 27.4, 0);
TouchSensor303 := TTouchSensorNode.Create;
TouchSensor303.X3DName := 'JinLipCornerPuller_Sensor';
TouchSensor303.Description := 'TSJinLipCornerPuller';
Transform302.FdChildren.Add(TouchSensor303);
Shape304 := TShapeNode.Create;
Appearance305 := TAppearanceNode.Create;
Material306 := TMaterialNode.Create;
Material306.DiffuseColor := Vector3(1, 1, 1);
Appearance305.Material := Material306;
Shape304.Appearance := Appearance305;
Text307 := TTextNode.Create;
end;

procedure InitMenuJinPart22;
begin
Text307.SetText(['JinLipCornerPuller']);
FontStyle308 := TFontStyleNode.Create;
FontStyle308.Size := 2.4;
FontStyle308.Spacing := 1.2;
FontStyle308.Justify := fjMiddle;
FontStyle308.JustifyMinor := fjMiddle;
Text307.FontStyle := FontStyle308;
Shape304.Geometry := Text307;
Transform302.FdChildren.Add(Shape304);
Shape309 := TShapeNode.Create;
Appearance310 := TAppearanceNode.Create;
Material311 := TMaterialNode.Create;
Material311.DiffuseColor := Vector3(0, 0, 1);
Appearance310.Material := Material311;
Shape309.Appearance := Appearance310;
IndexedFaceSet312 := TIndexedFaceSetNode.Create;
IndexedFaceSet312.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate313 := TCoordinateNode.Create;
Coordinate313.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet312.Coord := Coordinate313;
Shape309.Geometry := IndexedFaceSet312;
Transform302.FdChildren.Add(Shape309);
Group6.FdChildren.Add(Transform302);
Transform314 := TTransformNode.Create;
Transform314.Translation := Vector3(48, 24.4, 0);
TouchSensor315 := TTouchSensorNode.Create;
TouchSensor315.X3DName := 'JinLipFunneler_Sensor';
TouchSensor315.Description := 'TSJinLipFunneler';
Transform314.FdChildren.Add(TouchSensor315);
Shape316 := TShapeNode.Create;
Appearance317 := TAppearanceNode.Create;
Material318 := TMaterialNode.Create;
Material318.DiffuseColor := Vector3(1, 1, 1);
Appearance317.Material := Material318;
Shape316.Appearance := Appearance317;
Text319 := TTextNode.Create;
Text319.SetText(['JinLipFunneler']);
FontStyle320 := TFontStyleNode.Create;
FontStyle320.Size := 2.4;
FontStyle320.Spacing := 1.2;
end;

procedure InitMenuJinPart23;
begin
FontStyle320.Justify := fjMiddle;
FontStyle320.JustifyMinor := fjMiddle;
Text319.FontStyle := FontStyle320;
Shape316.Geometry := Text319;
Transform314.FdChildren.Add(Shape316);
Shape321 := TShapeNode.Create;
Appearance322 := TAppearanceNode.Create;
Material323 := TMaterialNode.Create;
Material323.DiffuseColor := Vector3(0, 0, 1);
Appearance322.Material := Material323;
Shape321.Appearance := Appearance322;
IndexedFaceSet324 := TIndexedFaceSetNode.Create;
IndexedFaceSet324.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate325 := TCoordinateNode.Create;
Coordinate325.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet324.Coord := Coordinate325;
Shape321.Geometry := IndexedFaceSet324;
Transform314.FdChildren.Add(Shape321);
Group6.FdChildren.Add(Transform314);
Transform326 := TTransformNode.Create;
Transform326.Translation := Vector3(48, 21.4, 0);
TouchSensor327 := TTouchSensorNode.Create;
TouchSensor327.X3DName := 'JinLipPressor_Sensor';
TouchSensor327.Description := 'TSJinLipPressor';
Transform326.FdChildren.Add(TouchSensor327);
Shape328 := TShapeNode.Create;
Appearance329 := TAppearanceNode.Create;
Material330 := TMaterialNode.Create;
Material330.DiffuseColor := Vector3(1, 1, 1);
Appearance329.Material := Material330;
Shape328.Appearance := Appearance329;
Text331 := TTextNode.Create;
Text331.SetText(['JinLipPressor']);
FontStyle332 := TFontStyleNode.Create;
FontStyle332.Size := 2.4;
FontStyle332.Spacing := 1.2;
FontStyle332.Justify := fjMiddle;
FontStyle332.JustifyMinor := fjMiddle;
Text331.FontStyle := FontStyle332;
Shape328.Geometry := Text331;
end;

procedure InitMenuJinPart24;
begin
Transform326.FdChildren.Add(Shape328);
Shape333 := TShapeNode.Create;
Appearance334 := TAppearanceNode.Create;
Material335 := TMaterialNode.Create;
Material335.DiffuseColor := Vector3(0, 0, 1);
Appearance334.Material := Material335;
Shape333.Appearance := Appearance334;
IndexedFaceSet336 := TIndexedFaceSetNode.Create;
IndexedFaceSet336.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate337 := TCoordinateNode.Create;
Coordinate337.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet336.Coord := Coordinate337;
Shape333.Geometry := IndexedFaceSet336;
Transform326.FdChildren.Add(Shape333);
Group6.FdChildren.Add(Transform326);
Transform338 := TTransformNode.Create;
Transform338.Translation := Vector3(48, 18.4, 0);
TouchSensor339 := TTouchSensorNode.Create;
TouchSensor339.X3DName := 'JinLipPuckerer_Sensor';
TouchSensor339.Description := 'TSJinLipPuckerer';
Transform338.FdChildren.Add(TouchSensor339);
Shape340 := TShapeNode.Create;
Appearance341 := TAppearanceNode.Create;
Material342 := TMaterialNode.Create;
Material342.DiffuseColor := Vector3(1, 1, 1);
Appearance341.Material := Material342;
Shape340.Appearance := Appearance341;
Text343 := TTextNode.Create;
Text343.SetText(['JinLipPuckerer']);
FontStyle344 := TFontStyleNode.Create;
FontStyle344.Size := 2.4;
FontStyle344.Spacing := 1.2;
FontStyle344.Justify := fjMiddle;
FontStyle344.JustifyMinor := fjMiddle;
Text343.FontStyle := FontStyle344;
Shape340.Geometry := Text343;
Transform338.FdChildren.Add(Shape340);
Shape345 := TShapeNode.Create;
Appearance346 := TAppearanceNode.Create;
Material347 := TMaterialNode.Create;
end;

procedure InitMenuJinPart25;
begin
Material347.DiffuseColor := Vector3(0, 0, 1);
Appearance346.Material := Material347;
Shape345.Appearance := Appearance346;
IndexedFaceSet348 := TIndexedFaceSetNode.Create;
IndexedFaceSet348.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate349 := TCoordinateNode.Create;
Coordinate349.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet348.Coord := Coordinate349;
Shape345.Geometry := IndexedFaceSet348;
Transform338.FdChildren.Add(Shape345);
Group6.FdChildren.Add(Transform338);
Transform350 := TTransformNode.Create;
Transform350.Translation := Vector3(48, 15.4, 0);
TouchSensor351 := TTouchSensorNode.Create;
TouchSensor351.X3DName := 'JinLipsPart_Sensor';
TouchSensor351.Description := 'TSJinLipsPart';
Transform350.FdChildren.Add(TouchSensor351);
Shape352 := TShapeNode.Create;
Appearance353 := TAppearanceNode.Create;
Material354 := TMaterialNode.Create;
Material354.DiffuseColor := Vector3(1, 1, 1);
Appearance353.Material := Material354;
Shape352.Appearance := Appearance353;
Text355 := TTextNode.Create;
Text355.SetText(['JinLipsPart']);
FontStyle356 := TFontStyleNode.Create;
FontStyle356.Size := 2.4;
FontStyle356.Spacing := 1.2;
FontStyle356.Justify := fjMiddle;
FontStyle356.JustifyMinor := fjMiddle;
Text355.FontStyle := FontStyle356;
Shape352.Geometry := Text355;
Transform350.FdChildren.Add(Shape352);
Shape357 := TShapeNode.Create;
Appearance358 := TAppearanceNode.Create;
Material359 := TMaterialNode.Create;
Material359.DiffuseColor := Vector3(0, 0, 1);
Appearance358.Material := Material359;
Shape357.Appearance := Appearance358;
IndexedFaceSet360 := TIndexedFaceSetNode.Create;
end;

procedure InitMenuJinPart26;
begin
IndexedFaceSet360.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate361 := TCoordinateNode.Create;
Coordinate361.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet360.Coord := Coordinate361;
Shape357.Geometry := IndexedFaceSet360;
Transform350.FdChildren.Add(Shape357);
Group6.FdChildren.Add(Transform350);
Transform362 := TTransformNode.Create;
Transform362.Translation := Vector3(48, 12.4, 0);
TouchSensor363 := TTouchSensorNode.Create;
TouchSensor363.X3DName := 'JinLipStretcher_Sensor';
TouchSensor363.Description := 'TSJinLipStretcher';
Transform362.FdChildren.Add(TouchSensor363);
Shape364 := TShapeNode.Create;
Appearance365 := TAppearanceNode.Create;
Material366 := TMaterialNode.Create;
Material366.DiffuseColor := Vector3(1, 1, 1);
Appearance365.Material := Material366;
Shape364.Appearance := Appearance365;
Text367 := TTextNode.Create;
Text367.SetText(['JinLipStretcher']);
FontStyle368 := TFontStyleNode.Create;
FontStyle368.Size := 2.4;
FontStyle368.Spacing := 1.2;
FontStyle368.Justify := fjMiddle;
FontStyle368.JustifyMinor := fjMiddle;
Text367.FontStyle := FontStyle368;
Shape364.Geometry := Text367;
Transform362.FdChildren.Add(Shape364);
Shape369 := TShapeNode.Create;
Appearance370 := TAppearanceNode.Create;
Material371 := TMaterialNode.Create;
Material371.DiffuseColor := Vector3(0, 0, 1);
Appearance370.Material := Material371;
Shape369.Appearance := Appearance370;
IndexedFaceSet372 := TIndexedFaceSetNode.Create;
IndexedFaceSet372.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate373 := TCoordinateNode.Create;
Coordinate373.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet372.Coord := Coordinate373;
end;

procedure InitMenuJinPart27;
begin
Shape369.Geometry := IndexedFaceSet372;
Transform362.FdChildren.Add(Shape369);
Group6.FdChildren.Add(Transform362);
Transform374 := TTransformNode.Create;
Transform374.Translation := Vector3(48, 9.4, 0);
TouchSensor375 := TTouchSensorNode.Create;
TouchSensor375.X3DName := 'JinLipSuck_Sensor';
TouchSensor375.Description := 'TSJinLipSuck';
Transform374.FdChildren.Add(TouchSensor375);
Shape376 := TShapeNode.Create;
Appearance377 := TAppearanceNode.Create;
Material378 := TMaterialNode.Create;
Material378.DiffuseColor := Vector3(1, 1, 1);
Appearance377.Material := Material378;
Shape376.Appearance := Appearance377;
Text379 := TTextNode.Create;
Text379.SetText(['JinLipSuck']);
FontStyle380 := TFontStyleNode.Create;
FontStyle380.Size := 2.4;
FontStyle380.Spacing := 1.2;
FontStyle380.Justify := fjMiddle;
FontStyle380.JustifyMinor := fjMiddle;
Text379.FontStyle := FontStyle380;
Shape376.Geometry := Text379;
Transform374.FdChildren.Add(Shape376);
Shape381 := TShapeNode.Create;
Appearance382 := TAppearanceNode.Create;
Material383 := TMaterialNode.Create;
Material383.DiffuseColor := Vector3(0, 0, 1);
Appearance382.Material := Material383;
Shape381.Appearance := Appearance382;
IndexedFaceSet384 := TIndexedFaceSetNode.Create;
IndexedFaceSet384.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate385 := TCoordinateNode.Create;
Coordinate385.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet384.Coord := Coordinate385;
Shape381.Geometry := IndexedFaceSet384;
Transform374.FdChildren.Add(Shape381);
Group6.FdChildren.Add(Transform374);
Transform386 := TTransformNode.Create;
end;

procedure InitMenuJinPart28;
begin
Transform386.Translation := Vector3(48, 6.4, 0);
TouchSensor387 := TTouchSensorNode.Create;
TouchSensor387.X3DName := 'JinLipTightener_Sensor';
TouchSensor387.Description := 'TSJinLipTightener';
Transform386.FdChildren.Add(TouchSensor387);
Shape388 := TShapeNode.Create;
Appearance389 := TAppearanceNode.Create;
Material390 := TMaterialNode.Create;
Material390.DiffuseColor := Vector3(1, 1, 1);
Appearance389.Material := Material390;
Shape388.Appearance := Appearance389;
Text391 := TTextNode.Create;
Text391.SetText(['JinLipTightener']);
FontStyle392 := TFontStyleNode.Create;
FontStyle392.Size := 2.4;
FontStyle392.Spacing := 1.2;
FontStyle392.Justify := fjMiddle;
FontStyle392.JustifyMinor := fjMiddle;
Text391.FontStyle := FontStyle392;
Shape388.Geometry := Text391;
Transform386.FdChildren.Add(Shape388);
Shape393 := TShapeNode.Create;
Appearance394 := TAppearanceNode.Create;
Material395 := TMaterialNode.Create;
Material395.DiffuseColor := Vector3(0, 0, 1);
Appearance394.Material := Material395;
Shape393.Appearance := Appearance394;
IndexedFaceSet396 := TIndexedFaceSetNode.Create;
IndexedFaceSet396.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate397 := TCoordinateNode.Create;
Coordinate397.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet396.Coord := Coordinate397;
Shape393.Geometry := IndexedFaceSet396;
Transform386.FdChildren.Add(Shape393);
Group6.FdChildren.Add(Transform386);
Transform398 := TTransformNode.Create;
Transform398.Translation := Vector3(48, 3.4, 0);
TouchSensor399 := TTouchSensorNode.Create;
TouchSensor399.X3DName := 'JinLowerLipDepressor_Sensor';
TouchSensor399.Description := 'TSJinLowerLipDepressor';
end;

procedure InitMenuJinPart29;
begin
Transform398.FdChildren.Add(TouchSensor399);
Shape400 := TShapeNode.Create;
Appearance401 := TAppearanceNode.Create;
Material402 := TMaterialNode.Create;
Material402.DiffuseColor := Vector3(1, 1, 1);
Appearance401.Material := Material402;
Shape400.Appearance := Appearance401;
Text403 := TTextNode.Create;
Text403.SetText(['JinLowerLipDepressor']);
FontStyle404 := TFontStyleNode.Create;
FontStyle404.Size := 2.4;
FontStyle404.Spacing := 1.2;
FontStyle404.Justify := fjMiddle;
FontStyle404.JustifyMinor := fjMiddle;
Text403.FontStyle := FontStyle404;
Shape400.Geometry := Text403;
Transform398.FdChildren.Add(Shape400);
Shape405 := TShapeNode.Create;
Appearance406 := TAppearanceNode.Create;
Material407 := TMaterialNode.Create;
Material407.DiffuseColor := Vector3(0, 0, 1);
Appearance406.Material := Material407;
Shape405.Appearance := Appearance406;
IndexedFaceSet408 := TIndexedFaceSetNode.Create;
IndexedFaceSet408.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate409 := TCoordinateNode.Create;
Coordinate409.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet408.Coord := Coordinate409;
Shape405.Geometry := IndexedFaceSet408;
Transform398.FdChildren.Add(Shape405);
Group6.FdChildren.Add(Transform398);
Transform410 := TTransformNode.Create;
Transform410.Translation := Vector3(48, 0.4, 0);
TouchSensor411 := TTouchSensorNode.Create;
TouchSensor411.X3DName := 'JinMouthStretch_Sensor';
TouchSensor411.Description := 'TSJinMouthStretch';
Transform410.FdChildren.Add(TouchSensor411);
Shape412 := TShapeNode.Create;
Appearance413 := TAppearanceNode.Create;
Material414 := TMaterialNode.Create;
end;

procedure InitMenuJinPart30;
begin
Material414.DiffuseColor := Vector3(1, 1, 1);
Appearance413.Material := Material414;
Shape412.Appearance := Appearance413;
Text415 := TTextNode.Create;
Text415.SetText(['JinMouthStretch']);
FontStyle416 := TFontStyleNode.Create;
FontStyle416.Size := 2.4;
FontStyle416.Spacing := 1.2;
FontStyle416.Justify := fjMiddle;
FontStyle416.JustifyMinor := fjMiddle;
Text415.FontStyle := FontStyle416;
Shape412.Geometry := Text415;
Transform410.FdChildren.Add(Shape412);
Shape417 := TShapeNode.Create;
Appearance418 := TAppearanceNode.Create;
Material419 := TMaterialNode.Create;
Material419.DiffuseColor := Vector3(0, 0, 1);
Appearance418.Material := Material419;
Shape417.Appearance := Appearance418;
IndexedFaceSet420 := TIndexedFaceSetNode.Create;
IndexedFaceSet420.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate421 := TCoordinateNode.Create;
Coordinate421.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet420.Coord := Coordinate421;
Shape417.Geometry := IndexedFaceSet420;
Transform410.FdChildren.Add(Shape417);
Group6.FdChildren.Add(Transform410);
Transform422 := TTransformNode.Create;
Transform422.Translation := Vector3(48, -2.6, 0);
TouchSensor423 := TTouchSensorNode.Create;
TouchSensor423.X3DName := 'JinNasolabialDeepener_Sensor';
TouchSensor423.Description := 'TSJinNasolabialDeepener';
Transform422.FdChildren.Add(TouchSensor423);
Shape424 := TShapeNode.Create;
Appearance425 := TAppearanceNode.Create;
Material426 := TMaterialNode.Create;
Material426.DiffuseColor := Vector3(1, 1, 1);
Appearance425.Material := Material426;
Shape424.Appearance := Appearance425;
Text427 := TTextNode.Create;
end;

procedure InitMenuJinPart31;
begin
Text427.SetText(['JinNasolabialDeepener']);
FontStyle428 := TFontStyleNode.Create;
FontStyle428.Size := 2.4;
FontStyle428.Spacing := 1.2;
FontStyle428.Justify := fjMiddle;
FontStyle428.JustifyMinor := fjMiddle;
Text427.FontStyle := FontStyle428;
Shape424.Geometry := Text427;
Transform422.FdChildren.Add(Shape424);
Shape429 := TShapeNode.Create;
Appearance430 := TAppearanceNode.Create;
Material431 := TMaterialNode.Create;
Material431.DiffuseColor := Vector3(0, 0, 1);
Appearance430.Material := Material431;
Shape429.Appearance := Appearance430;
IndexedFaceSet432 := TIndexedFaceSetNode.Create;
IndexedFaceSet432.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate433 := TCoordinateNode.Create;
Coordinate433.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet432.Coord := Coordinate433;
Shape429.Geometry := IndexedFaceSet432;
Transform422.FdChildren.Add(Shape429);
Group6.FdChildren.Add(Transform422);
Transform434 := TTransformNode.Create;
Transform434.Translation := Vector3(48, -5.6, 0);
TouchSensor435 := TTouchSensorNode.Create;
TouchSensor435.X3DName := 'JinNoseWrinkler_Sensor';
TouchSensor435.Description := 'TSJinNoseWrinkler';
Transform434.FdChildren.Add(TouchSensor435);
Shape436 := TShapeNode.Create;
Appearance437 := TAppearanceNode.Create;
Material438 := TMaterialNode.Create;
Material438.DiffuseColor := Vector3(1, 1, 1);
Appearance437.Material := Material438;
Shape436.Appearance := Appearance437;
Text439 := TTextNode.Create;
Text439.SetText(['JinNoseWrinkler']);
FontStyle440 := TFontStyleNode.Create;
FontStyle440.Size := 2.4;
FontStyle440.Spacing := 1.2;
end;

procedure InitMenuJinPart32;
begin
FontStyle440.Justify := fjMiddle;
FontStyle440.JustifyMinor := fjMiddle;
Text439.FontStyle := FontStyle440;
Shape436.Geometry := Text439;
Transform434.FdChildren.Add(Shape436);
Shape441 := TShapeNode.Create;
Appearance442 := TAppearanceNode.Create;
Material443 := TMaterialNode.Create;
Material443.DiffuseColor := Vector3(0, 0, 1);
Appearance442.Material := Material443;
Shape441.Appearance := Appearance442;
IndexedFaceSet444 := TIndexedFaceSetNode.Create;
IndexedFaceSet444.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate445 := TCoordinateNode.Create;
Coordinate445.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet444.Coord := Coordinate445;
Shape441.Geometry := IndexedFaceSet444;
Transform434.FdChildren.Add(Shape441);
Group6.FdChildren.Add(Transform434);
Transform446 := TTransformNode.Create;
Transform446.Translation := Vector3(48, -8.6, 0);
TouchSensor447 := TTouchSensorNode.Create;
TouchSensor447.X3DName := 'JinOuterBrowRaiser_Sensor';
TouchSensor447.Description := 'TSJinOuterBrowRaiser';
Transform446.FdChildren.Add(TouchSensor447);
Shape448 := TShapeNode.Create;
Appearance449 := TAppearanceNode.Create;
Material450 := TMaterialNode.Create;
Material450.DiffuseColor := Vector3(1, 1, 1);
Appearance449.Material := Material450;
Shape448.Appearance := Appearance449;
Text451 := TTextNode.Create;
Text451.SetText(['JinOuterBrowRaiser']);
FontStyle452 := TFontStyleNode.Create;
FontStyle452.Size := 2.4;
FontStyle452.Spacing := 1.2;
FontStyle452.Justify := fjMiddle;
FontStyle452.JustifyMinor := fjMiddle;
Text451.FontStyle := FontStyle452;
Shape448.Geometry := Text451;
end;

procedure InitMenuJinPart33;
begin
Transform446.FdChildren.Add(Shape448);
Shape453 := TShapeNode.Create;
Appearance454 := TAppearanceNode.Create;
Material455 := TMaterialNode.Create;
Material455.DiffuseColor := Vector3(0, 0, 1);
Appearance454.Material := Material455;
Shape453.Appearance := Appearance454;
IndexedFaceSet456 := TIndexedFaceSetNode.Create;
IndexedFaceSet456.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate457 := TCoordinateNode.Create;
Coordinate457.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet456.Coord := Coordinate457;
Shape453.Geometry := IndexedFaceSet456;
Transform446.FdChildren.Add(Shape453);
Group6.FdChildren.Add(Transform446);
Transform458 := TTransformNode.Create;
Transform458.Translation := Vector3(48, -11.6, 0);
TouchSensor459 := TTouchSensorNode.Create;
TouchSensor459.X3DName := 'JinSlit_Sensor';
TouchSensor459.Description := 'TSJinSlit';
Transform458.FdChildren.Add(TouchSensor459);
Shape460 := TShapeNode.Create;
Appearance461 := TAppearanceNode.Create;
Material462 := TMaterialNode.Create;
Material462.DiffuseColor := Vector3(1, 1, 1);
Appearance461.Material := Material462;
Shape460.Appearance := Appearance461;
Text463 := TTextNode.Create;
Text463.SetText(['JinSlit']);
FontStyle464 := TFontStyleNode.Create;
FontStyle464.Size := 2.4;
FontStyle464.Spacing := 1.2;
FontStyle464.Justify := fjMiddle;
FontStyle464.JustifyMinor := fjMiddle;
Text463.FontStyle := FontStyle464;
Shape460.Geometry := Text463;
Transform458.FdChildren.Add(Shape460);
Shape465 := TShapeNode.Create;
Appearance466 := TAppearanceNode.Create;
Material467 := TMaterialNode.Create;
end;

procedure InitMenuJinPart34;
begin
Material467.DiffuseColor := Vector3(0, 0, 1);
Appearance466.Material := Material467;
Shape465.Appearance := Appearance466;
IndexedFaceSet468 := TIndexedFaceSetNode.Create;
IndexedFaceSet468.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate469 := TCoordinateNode.Create;
Coordinate469.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet468.Coord := Coordinate469;
Shape465.Geometry := IndexedFaceSet468;
Transform458.FdChildren.Add(Shape465);
Group6.FdChildren.Add(Transform458);
Transform470 := TTransformNode.Create;
Transform470.Translation := Vector3(48, -14.6, 0);
TouchSensor471 := TTouchSensorNode.Create;
TouchSensor471.X3DName := 'JinSquint_Sensor';
TouchSensor471.Description := 'TSJinSquint';
Transform470.FdChildren.Add(TouchSensor471);
Shape472 := TShapeNode.Create;
Appearance473 := TAppearanceNode.Create;
Material474 := TMaterialNode.Create;
Material474.DiffuseColor := Vector3(1, 1, 1);
Appearance473.Material := Material474;
Shape472.Appearance := Appearance473;
Text475 := TTextNode.Create;
Text475.SetText(['JinSquint']);
FontStyle476 := TFontStyleNode.Create;
FontStyle476.Size := 2.4;
FontStyle476.Spacing := 1.2;
FontStyle476.Justify := fjMiddle;
FontStyle476.JustifyMinor := fjMiddle;
Text475.FontStyle := FontStyle476;
Shape472.Geometry := Text475;
Transform470.FdChildren.Add(Shape472);
Shape477 := TShapeNode.Create;
Appearance478 := TAppearanceNode.Create;
Material479 := TMaterialNode.Create;
Material479.DiffuseColor := Vector3(0, 0, 1);
Appearance478.Material := Material479;
Shape477.Appearance := Appearance478;
IndexedFaceSet480 := TIndexedFaceSetNode.Create;
end;

procedure InitMenuJinPart35;
begin
IndexedFaceSet480.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate481 := TCoordinateNode.Create;
Coordinate481.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet480.Coord := Coordinate481;
Shape477.Geometry := IndexedFaceSet480;
Transform470.FdChildren.Add(Shape477);
Group6.FdChildren.Add(Transform470);
Transform482 := TTransformNode.Create;
Transform482.Translation := Vector3(48, -17.6, 0);
TouchSensor483 := TTouchSensorNode.Create;
TouchSensor483.X3DName := 'JinUpperLidRaiser_Sensor';
TouchSensor483.Description := 'TSJinUpperLidRaiser';
Transform482.FdChildren.Add(TouchSensor483);
Shape484 := TShapeNode.Create;
Appearance485 := TAppearanceNode.Create;
Material486 := TMaterialNode.Create;
Material486.DiffuseColor := Vector3(1, 1, 1);
Appearance485.Material := Material486;
Shape484.Appearance := Appearance485;
Text487 := TTextNode.Create;
Text487.SetText(['JinUpperLidRaiser']);
FontStyle488 := TFontStyleNode.Create;
FontStyle488.Size := 2.4;
FontStyle488.Spacing := 1.2;
FontStyle488.Justify := fjMiddle;
FontStyle488.JustifyMinor := fjMiddle;
Text487.FontStyle := FontStyle488;
Shape484.Geometry := Text487;
Transform482.FdChildren.Add(Shape484);
Shape489 := TShapeNode.Create;
Appearance490 := TAppearanceNode.Create;
Material491 := TMaterialNode.Create;
Material491.DiffuseColor := Vector3(0, 0, 1);
Appearance490.Material := Material491;
Shape489.Appearance := Appearance490;
IndexedFaceSet492 := TIndexedFaceSetNode.Create;
IndexedFaceSet492.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate493 := TCoordinateNode.Create;
Coordinate493.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet492.Coord := Coordinate493;
end;

procedure InitMenuJinPart36;
begin
Shape489.Geometry := IndexedFaceSet492;
Transform482.FdChildren.Add(Shape489);
Group6.FdChildren.Add(Transform482);
Transform494 := TTransformNode.Create;
Transform494.Translation := Vector3(48, -20.6, 0);
TouchSensor495 := TTouchSensorNode.Create;
TouchSensor495.X3DName := 'JinUpperLipRaiser_Sensor';
TouchSensor495.Description := 'TSJinUpperLipRaiser';
Transform494.FdChildren.Add(TouchSensor495);
Shape496 := TShapeNode.Create;
Appearance497 := TAppearanceNode.Create;
Material498 := TMaterialNode.Create;
Material498.DiffuseColor := Vector3(1, 1, 1);
Appearance497.Material := Material498;
Shape496.Appearance := Appearance497;
Text499 := TTextNode.Create;
Text499.SetText(['JinUpperLipRaiser']);
FontStyle500 := TFontStyleNode.Create;
FontStyle500.Size := 2.4;
FontStyle500.Spacing := 1.2;
FontStyle500.Justify := fjMiddle;
FontStyle500.JustifyMinor := fjMiddle;
Text499.FontStyle := FontStyle500;
Shape496.Geometry := Text499;
Transform494.FdChildren.Add(Shape496);
Shape501 := TShapeNode.Create;
Appearance502 := TAppearanceNode.Create;
Material503 := TMaterialNode.Create;
Material503.DiffuseColor := Vector3(0, 0, 1);
Appearance502.Material := Material503;
Shape501.Appearance := Appearance502;
IndexedFaceSet504 := TIndexedFaceSetNode.Create;
IndexedFaceSet504.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate505 := TCoordinateNode.Create;
Coordinate505.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet504.Coord := Coordinate505;
Shape501.Geometry := IndexedFaceSet504;
Transform494.FdChildren.Add(Shape501);
Group6.FdChildren.Add(Transform494);
Transform506 := TTransformNode.Create;
end;

procedure InitMenuJinPart37;
begin
Transform506.Translation := Vector3(48, -23.6, 0);
TouchSensor507 := TTouchSensorNode.Create;
TouchSensor507.X3DName := 'JinWink_Sensor';
TouchSensor507.Description := 'TSJinWink';
Transform506.FdChildren.Add(TouchSensor507);
Shape508 := TShapeNode.Create;
Appearance509 := TAppearanceNode.Create;
Material510 := TMaterialNode.Create;
Material510.DiffuseColor := Vector3(1, 1, 1);
Appearance509.Material := Material510;
Shape508.Appearance := Appearance509;
Text511 := TTextNode.Create;
Text511.SetText(['JinWink']);
FontStyle512 := TFontStyleNode.Create;
FontStyle512.Size := 2.4;
FontStyle512.Spacing := 1.2;
FontStyle512.Justify := fjMiddle;
FontStyle512.JustifyMinor := fjMiddle;
Text511.FontStyle := FontStyle512;
Shape508.Geometry := Text511;
Transform506.FdChildren.Add(Shape508);
Shape513 := TShapeNode.Create;
Appearance514 := TAppearanceNode.Create;
Material515 := TMaterialNode.Create;
Material515.DiffuseColor := Vector3(0, 0, 1);
Appearance514.Material := Material515;
Shape513.Appearance := Appearance514;
IndexedFaceSet516 := TIndexedFaceSetNode.Create;
IndexedFaceSet516.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate517 := TCoordinateNode.Create;
Coordinate517.SetPoint([Vector3(20, 1.383333, -0.1), Vector3(-20, 1.383333, -0.1), Vector3(-20, -1.616667, -0.1), Vector3(20, -1.616667, -0.1)]);
IndexedFaceSet516.Coord := Coordinate517;
Shape513.Geometry := IndexedFaceSet516;
Transform506.FdChildren.Add(Shape513);
Group6.FdChildren.Add(Transform506);
Group4.FdChildren.Add(Group6);
{ ROUTE JinBlink_Sensor.touchTime TO Choice0.touchTime }
Group4.AddRoute(TouchSensor159.EventTouchTime, FieldVal10);
{ ROUTE Choice0.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal11, Switch7.FdWhichChoice.EventIn);
end;

procedure InitMenuJinPart38;
begin
{ ROUTE JinBrowLowerer_Sensor.touchTime TO Choice1.touchTime }
Group4.AddRoute(TouchSensor171.EventTouchTime, FieldVal15);
{ ROUTE Choice1.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal16, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinCheekPuffer_Sensor.touchTime TO Choice2.touchTime }
Group4.AddRoute(TouchSensor183.EventTouchTime, FieldVal20);
{ ROUTE Choice2.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal21, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinCheekRaiser_Sensor.touchTime TO Choice3.touchTime }
Group4.AddRoute(TouchSensor195.EventTouchTime, FieldVal25);
{ ROUTE Choice3.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal26, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinChinRaiser_Sensor.touchTime TO Choice4.touchTime }
Group4.AddRoute(TouchSensor207.EventTouchTime, FieldVal30);
{ ROUTE Choice4.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal31, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinDimpler_Sensor.touchTime TO Choice5.touchTime }
Group4.AddRoute(TouchSensor219.EventTouchTime, FieldVal35);
{ ROUTE Choice5.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal36, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinEyesClosed_Sensor.touchTime TO Choice6.touchTime }
Group4.AddRoute(TouchSensor231.EventTouchTime, FieldVal40);
{ ROUTE Choice6.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal41, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinInnerBrowRaiser_Sensor.touchTime TO Choice7.touchTime }
Group4.AddRoute(TouchSensor243.EventTouchTime, FieldVal45);
{ ROUTE Choice7.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal46, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinJawDrop_Sensor.touchTime TO Choice8.touchTime }
Group4.AddRoute(TouchSensor255.EventTouchTime, FieldVal50);
{ ROUTE Choice8.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal51, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLidDroop_Sensor.touchTime TO Choice9.touchTime }
Group4.AddRoute(TouchSensor267.EventTouchTime, FieldVal55);
{ ROUTE Choice9.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal56, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLidTightener_Sensor.touchTime TO Choice10.touchTime }
Group4.AddRoute(TouchSensor279.EventTouchTime, FieldVal60);
{ ROUTE Choice10.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal61, Switch7.FdWhichChoice.EventIn);
end;

procedure InitMenuJinPart39;
begin
{ ROUTE JinLipCornerDepressor_Sensor.touchTime TO Choice11.touchTime }
Group4.AddRoute(TouchSensor291.EventTouchTime, FieldVal65);
{ ROUTE Choice11.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal66, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipCornerPuller_Sensor.touchTime TO Choice12.touchTime }
Group4.AddRoute(TouchSensor303.EventTouchTime, FieldVal70);
{ ROUTE Choice12.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal71, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipFunneler_Sensor.touchTime TO Choice13.touchTime }
Group4.AddRoute(TouchSensor315.EventTouchTime, FieldVal75);
{ ROUTE Choice13.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal76, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipPressor_Sensor.touchTime TO Choice14.touchTime }
Group4.AddRoute(TouchSensor327.EventTouchTime, FieldVal80);
{ ROUTE Choice14.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal81, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipPuckerer_Sensor.touchTime TO Choice15.touchTime }
Group4.AddRoute(TouchSensor339.EventTouchTime, FieldVal85);
{ ROUTE Choice15.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal86, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipsPart_Sensor.touchTime TO Choice16.touchTime }
Group4.AddRoute(TouchSensor351.EventTouchTime, FieldVal90);
{ ROUTE Choice16.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal91, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipStretcher_Sensor.touchTime TO Choice17.touchTime }
Group4.AddRoute(TouchSensor363.EventTouchTime, FieldVal95);
{ ROUTE Choice17.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal96, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipSuck_Sensor.touchTime TO Choice18.touchTime }
Group4.AddRoute(TouchSensor375.EventTouchTime, FieldVal100);
{ ROUTE Choice18.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal101, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLipTightener_Sensor.touchTime TO Choice19.touchTime }
Group4.AddRoute(TouchSensor387.EventTouchTime, FieldVal105);
{ ROUTE Choice19.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal106, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinLowerLipDepressor_Sensor.touchTime TO Choice20.touchTime }
Group4.AddRoute(TouchSensor399.EventTouchTime, FieldVal110);
{ ROUTE Choice20.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal111, Switch7.FdWhichChoice.EventIn);
end;

procedure InitMenuJinPart40;
begin
{ ROUTE JinMouthStretch_Sensor.touchTime TO Choice21.touchTime }
Group4.AddRoute(TouchSensor411.EventTouchTime, FieldVal115);
{ ROUTE Choice21.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal116, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinNasolabialDeepener_Sensor.touchTime TO Choice22.touchTime }
Group4.AddRoute(TouchSensor423.EventTouchTime, FieldVal120);
{ ROUTE Choice22.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal121, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinNoseWrinkler_Sensor.touchTime TO Choice23.touchTime }
Group4.AddRoute(TouchSensor435.EventTouchTime, FieldVal125);
{ ROUTE Choice23.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal126, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinOuterBrowRaiser_Sensor.touchTime TO Choice24.touchTime }
Group4.AddRoute(TouchSensor447.EventTouchTime, FieldVal130);
{ ROUTE Choice24.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal131, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinSlit_Sensor.touchTime TO Choice25.touchTime }
Group4.AddRoute(TouchSensor459.EventTouchTime, FieldVal135);
{ ROUTE Choice25.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal136, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinSquint_Sensor.touchTime TO Choice26.touchTime }
Group4.AddRoute(TouchSensor471.EventTouchTime, FieldVal140);
{ ROUTE Choice26.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal141, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinUpperLidRaiser_Sensor.touchTime TO Choice27.touchTime }
Group4.AddRoute(TouchSensor483.EventTouchTime, FieldVal145);
{ ROUTE Choice27.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal146, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinUpperLipRaiser_Sensor.touchTime TO Choice28.touchTime }
Group4.AddRoute(TouchSensor495.EventTouchTime, FieldVal150);
{ ROUTE Choice28.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal151, Switch7.FdWhichChoice.EventIn);
{ ROUTE JinWink_Sensor.touchTime TO Choice29.touchTime }
Group4.AddRoute(TouchSensor507.EventTouchTime, FieldVal155);
{ ROUTE Choice29.choice TO SceneSwitcher.set_whichChoice }
Group4.AddRoute(FieldVal156, Switch7.FdWhichChoice.EventIn);
X3D0.AddChildren([Group4]);
end;

procedure InitMenuJinGroup0;
begin
  InitMenuJinPart0;
  InitMenuJinPart1;
  InitMenuJinPart2;
  InitMenuJinPart3;
  InitMenuJinPart4;
  InitMenuJinPart5;
  InitMenuJinPart6;
  InitMenuJinPart7;
  InitMenuJinPart8;
  InitMenuJinPart9;
  InitMenuJinPart10;
  InitMenuJinPart11;
  InitMenuJinPart12;
  InitMenuJinPart13;
  InitMenuJinPart14;
  InitMenuJinPart15;
  InitMenuJinPart16;
  InitMenuJinPart17;
  InitMenuJinPart18;
  InitMenuJinPart19;
  InitMenuJinPart20;
  InitMenuJinPart21;
  InitMenuJinPart22;
  InitMenuJinPart23;
  InitMenuJinPart24;
  InitMenuJinPart25;
  InitMenuJinPart26;
  InitMenuJinPart27;
  InitMenuJinPart28;
  InitMenuJinPart29;
  InitMenuJinPart30;
  InitMenuJinPart31;
  InitMenuJinPart32;
  InitMenuJinPart33;
  InitMenuJinPart34;
  InitMenuJinPart35;
  InitMenuJinPart36;
  InitMenuJinPart37;
  InitMenuJinPart38;
  InitMenuJinPart39;
end;

procedure InitMenuJinGroup1;
begin
  InitMenuJinPart40;
end;

function CreateMenuJin: TX3DRootNode;
var
  Binder: TMenuJinScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript9List) do
    FreeAndNil(CompiledScript9List[_i]);
  SetLength(CompiledScript9List, 0);
  for _i := 0 to High(CompiledScript14List) do
    FreeAndNil(CompiledScript14List[_i]);
  SetLength(CompiledScript14List, 0);
  for _i := 0 to High(CompiledScript19List) do
    FreeAndNil(CompiledScript19List[_i]);
  SetLength(CompiledScript19List, 0);
  for _i := 0 to High(CompiledScript24List) do
    FreeAndNil(CompiledScript24List[_i]);
  SetLength(CompiledScript24List, 0);
  for _i := 0 to High(CompiledScript29List) do
    FreeAndNil(CompiledScript29List[_i]);
  SetLength(CompiledScript29List, 0);
  for _i := 0 to High(CompiledScript34List) do
    FreeAndNil(CompiledScript34List[_i]);
  SetLength(CompiledScript34List, 0);
  for _i := 0 to High(CompiledScript39List) do
    FreeAndNil(CompiledScript39List[_i]);
  SetLength(CompiledScript39List, 0);
  for _i := 0 to High(CompiledScript44List) do
    FreeAndNil(CompiledScript44List[_i]);
  SetLength(CompiledScript44List, 0);
  for _i := 0 to High(CompiledScript49List) do
    FreeAndNil(CompiledScript49List[_i]);
  SetLength(CompiledScript49List, 0);
  for _i := 0 to High(CompiledScript54List) do
    FreeAndNil(CompiledScript54List[_i]);
  SetLength(CompiledScript54List, 0);
  for _i := 0 to High(CompiledScript59List) do
    FreeAndNil(CompiledScript59List[_i]);
  SetLength(CompiledScript59List, 0);
  for _i := 0 to High(CompiledScript64List) do
    FreeAndNil(CompiledScript64List[_i]);
  SetLength(CompiledScript64List, 0);
  for _i := 0 to High(CompiledScript69List) do
    FreeAndNil(CompiledScript69List[_i]);
  SetLength(CompiledScript69List, 0);
  for _i := 0 to High(CompiledScript74List) do
    FreeAndNil(CompiledScript74List[_i]);
  SetLength(CompiledScript74List, 0);
  for _i := 0 to High(CompiledScript79List) do
    FreeAndNil(CompiledScript79List[_i]);
  SetLength(CompiledScript79List, 0);
  for _i := 0 to High(CompiledScript84List) do
    FreeAndNil(CompiledScript84List[_i]);
  SetLength(CompiledScript84List, 0);
  for _i := 0 to High(CompiledScript89List) do
    FreeAndNil(CompiledScript89List[_i]);
  SetLength(CompiledScript89List, 0);
  for _i := 0 to High(CompiledScript94List) do
    FreeAndNil(CompiledScript94List[_i]);
  SetLength(CompiledScript94List, 0);
  for _i := 0 to High(CompiledScript99List) do
    FreeAndNil(CompiledScript99List[_i]);
  SetLength(CompiledScript99List, 0);
  for _i := 0 to High(CompiledScript104List) do
    FreeAndNil(CompiledScript104List[_i]);
  SetLength(CompiledScript104List, 0);
  for _i := 0 to High(CompiledScript109List) do
    FreeAndNil(CompiledScript109List[_i]);
  SetLength(CompiledScript109List, 0);
  for _i := 0 to High(CompiledScript114List) do
    FreeAndNil(CompiledScript114List[_i]);
  SetLength(CompiledScript114List, 0);
  for _i := 0 to High(CompiledScript119List) do
    FreeAndNil(CompiledScript119List[_i]);
  SetLength(CompiledScript119List, 0);
  for _i := 0 to High(CompiledScript124List) do
    FreeAndNil(CompiledScript124List[_i]);
  SetLength(CompiledScript124List, 0);
  for _i := 0 to High(CompiledScript129List) do
    FreeAndNil(CompiledScript129List[_i]);
  SetLength(CompiledScript129List, 0);
  for _i := 0 to High(CompiledScript134List) do
    FreeAndNil(CompiledScript134List[_i]);
  SetLength(CompiledScript134List, 0);
  for _i := 0 to High(CompiledScript139List) do
    FreeAndNil(CompiledScript139List[_i]);
  SetLength(CompiledScript139List, 0);
  for _i := 0 to High(CompiledScript144List) do
    FreeAndNil(CompiledScript144List[_i]);
  SetLength(CompiledScript144List, 0);
  for _i := 0 to High(CompiledScript149List) do
    FreeAndNil(CompiledScript149List[_i]);
  SetLength(CompiledScript149List, 0);
  for _i := 0 to High(CompiledScript154List) do
    FreeAndNil(CompiledScript154List[_i]);
  SetLength(CompiledScript154List, 0);
  InitMenuJinGroup0;
  InitMenuJinGroup1;
  Binder := TMenuJinScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterMenuJinScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript9List) do
  begin
    CompiledScript9List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript14List) do
  begin
    CompiledScript14List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript19List) do
  begin
    CompiledScript19List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript24List) do
  begin
    CompiledScript24List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript29List) do
  begin
    CompiledScript29List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript34List) do
  begin
    CompiledScript34List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript39List) do
  begin
    CompiledScript39List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript44List) do
  begin
    CompiledScript44List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript49List) do
  begin
    CompiledScript49List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript54List) do
  begin
    CompiledScript54List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript59List) do
  begin
    CompiledScript59List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript64List) do
  begin
    CompiledScript64List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript69List) do
  begin
    CompiledScript69List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript74List) do
  begin
    CompiledScript74List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript79List) do
  begin
    CompiledScript79List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript84List) do
  begin
    CompiledScript84List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript89List) do
  begin
    CompiledScript89List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript94List) do
  begin
    CompiledScript94List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript99List) do
  begin
    CompiledScript99List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript104List) do
  begin
    CompiledScript104List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript109List) do
  begin
    CompiledScript109List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript114List) do
  begin
    CompiledScript114List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript119List) do
  begin
    CompiledScript119List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript124List) do
  begin
    CompiledScript124List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript129List) do
  begin
    CompiledScript129List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript134List) do
  begin
    CompiledScript134List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript139List) do
  begin
    CompiledScript139List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript144List) do
  begin
    CompiledScript144List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript149List) do
  begin
    CompiledScript149List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript154List) do
  begin
    CompiledScript154List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachMenuJinScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript9List) do
  begin
    CompiledScript9List[_i].Detach;
    FreeAndNil(CompiledScript9List[_i]);
  end;
  SetLength(CompiledScript9List, 0);
  for _i := 0 to High(CompiledScript14List) do
  begin
    CompiledScript14List[_i].Detach;
    FreeAndNil(CompiledScript14List[_i]);
  end;
  SetLength(CompiledScript14List, 0);
  for _i := 0 to High(CompiledScript19List) do
  begin
    CompiledScript19List[_i].Detach;
    FreeAndNil(CompiledScript19List[_i]);
  end;
  SetLength(CompiledScript19List, 0);
  for _i := 0 to High(CompiledScript24List) do
  begin
    CompiledScript24List[_i].Detach;
    FreeAndNil(CompiledScript24List[_i]);
  end;
  SetLength(CompiledScript24List, 0);
  for _i := 0 to High(CompiledScript29List) do
  begin
    CompiledScript29List[_i].Detach;
    FreeAndNil(CompiledScript29List[_i]);
  end;
  SetLength(CompiledScript29List, 0);
  for _i := 0 to High(CompiledScript34List) do
  begin
    CompiledScript34List[_i].Detach;
    FreeAndNil(CompiledScript34List[_i]);
  end;
  SetLength(CompiledScript34List, 0);
  for _i := 0 to High(CompiledScript39List) do
  begin
    CompiledScript39List[_i].Detach;
    FreeAndNil(CompiledScript39List[_i]);
  end;
  SetLength(CompiledScript39List, 0);
  for _i := 0 to High(CompiledScript44List) do
  begin
    CompiledScript44List[_i].Detach;
    FreeAndNil(CompiledScript44List[_i]);
  end;
  SetLength(CompiledScript44List, 0);
  for _i := 0 to High(CompiledScript49List) do
  begin
    CompiledScript49List[_i].Detach;
    FreeAndNil(CompiledScript49List[_i]);
  end;
  SetLength(CompiledScript49List, 0);
  for _i := 0 to High(CompiledScript54List) do
  begin
    CompiledScript54List[_i].Detach;
    FreeAndNil(CompiledScript54List[_i]);
  end;
  SetLength(CompiledScript54List, 0);
  for _i := 0 to High(CompiledScript59List) do
  begin
    CompiledScript59List[_i].Detach;
    FreeAndNil(CompiledScript59List[_i]);
  end;
  SetLength(CompiledScript59List, 0);
  for _i := 0 to High(CompiledScript64List) do
  begin
    CompiledScript64List[_i].Detach;
    FreeAndNil(CompiledScript64List[_i]);
  end;
  SetLength(CompiledScript64List, 0);
  for _i := 0 to High(CompiledScript69List) do
  begin
    CompiledScript69List[_i].Detach;
    FreeAndNil(CompiledScript69List[_i]);
  end;
  SetLength(CompiledScript69List, 0);
  for _i := 0 to High(CompiledScript74List) do
  begin
    CompiledScript74List[_i].Detach;
    FreeAndNil(CompiledScript74List[_i]);
  end;
  SetLength(CompiledScript74List, 0);
  for _i := 0 to High(CompiledScript79List) do
  begin
    CompiledScript79List[_i].Detach;
    FreeAndNil(CompiledScript79List[_i]);
  end;
  SetLength(CompiledScript79List, 0);
  for _i := 0 to High(CompiledScript84List) do
  begin
    CompiledScript84List[_i].Detach;
    FreeAndNil(CompiledScript84List[_i]);
  end;
  SetLength(CompiledScript84List, 0);
  for _i := 0 to High(CompiledScript89List) do
  begin
    CompiledScript89List[_i].Detach;
    FreeAndNil(CompiledScript89List[_i]);
  end;
  SetLength(CompiledScript89List, 0);
  for _i := 0 to High(CompiledScript94List) do
  begin
    CompiledScript94List[_i].Detach;
    FreeAndNil(CompiledScript94List[_i]);
  end;
  SetLength(CompiledScript94List, 0);
  for _i := 0 to High(CompiledScript99List) do
  begin
    CompiledScript99List[_i].Detach;
    FreeAndNil(CompiledScript99List[_i]);
  end;
  SetLength(CompiledScript99List, 0);
  for _i := 0 to High(CompiledScript104List) do
  begin
    CompiledScript104List[_i].Detach;
    FreeAndNil(CompiledScript104List[_i]);
  end;
  SetLength(CompiledScript104List, 0);
  for _i := 0 to High(CompiledScript109List) do
  begin
    CompiledScript109List[_i].Detach;
    FreeAndNil(CompiledScript109List[_i]);
  end;
  SetLength(CompiledScript109List, 0);
  for _i := 0 to High(CompiledScript114List) do
  begin
    CompiledScript114List[_i].Detach;
    FreeAndNil(CompiledScript114List[_i]);
  end;
  SetLength(CompiledScript114List, 0);
  for _i := 0 to High(CompiledScript119List) do
  begin
    CompiledScript119List[_i].Detach;
    FreeAndNil(CompiledScript119List[_i]);
  end;
  SetLength(CompiledScript119List, 0);
  for _i := 0 to High(CompiledScript124List) do
  begin
    CompiledScript124List[_i].Detach;
    FreeAndNil(CompiledScript124List[_i]);
  end;
  SetLength(CompiledScript124List, 0);
  for _i := 0 to High(CompiledScript129List) do
  begin
    CompiledScript129List[_i].Detach;
    FreeAndNil(CompiledScript129List[_i]);
  end;
  SetLength(CompiledScript129List, 0);
  for _i := 0 to High(CompiledScript134List) do
  begin
    CompiledScript134List[_i].Detach;
    FreeAndNil(CompiledScript134List[_i]);
  end;
  SetLength(CompiledScript134List, 0);
  for _i := 0 to High(CompiledScript139List) do
  begin
    CompiledScript139List[_i].Detach;
    FreeAndNil(CompiledScript139List[_i]);
  end;
  SetLength(CompiledScript139List, 0);
  for _i := 0 to High(CompiledScript144List) do
  begin
    CompiledScript144List[_i].Detach;
    FreeAndNil(CompiledScript144List[_i]);
  end;
  SetLength(CompiledScript144List, 0);
  for _i := 0 to High(CompiledScript149List) do
  begin
    CompiledScript149List[_i].Detach;
    FreeAndNil(CompiledScript149List[_i]);
  end;
  SetLength(CompiledScript149List, 0);
  for _i := 0 to High(CompiledScript154List) do
  begin
    CompiledScript154List[_i].Detach;
    FreeAndNil(CompiledScript154List[_i]);
  end;
  SetLength(CompiledScript154List, 0);
end;

procedure UpdateMenuJinScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript9List) do
    CompiledScript9List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript14List) do
    CompiledScript14List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript19List) do
    CompiledScript19List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript24List) do
    CompiledScript24List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript29List) do
    CompiledScript29List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript34List) do
    CompiledScript34List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript39List) do
    CompiledScript39List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript44List) do
    CompiledScript44List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript49List) do
    CompiledScript49List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript54List) do
    CompiledScript54List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript59List) do
    CompiledScript59List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript64List) do
    CompiledScript64List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript69List) do
    CompiledScript69List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript74List) do
    CompiledScript74List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript79List) do
    CompiledScript79List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript84List) do
    CompiledScript84List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript89List) do
    CompiledScript89List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript94List) do
    CompiledScript94List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript99List) do
    CompiledScript99List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript104List) do
    CompiledScript104List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript109List) do
    CompiledScript109List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript114List) do
    CompiledScript114List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript119List) do
    CompiledScript119List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript124List) do
    CompiledScript124List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript129List) do
    CompiledScript129List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript134List) do
    CompiledScript134List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript139List) do
    CompiledScript139List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript144List) do
    CompiledScript144List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript149List) do
    CompiledScript149List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript154List) do
    CompiledScript154List[_i].Update(SecondsPassed);
end;

function HandleKeyMenuJinScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript9List) > 0 do
  begin
    FreeAndNil(CompiledScript9List[High(CompiledScript9List)]);
    SetLength(CompiledScript9List, Length(CompiledScript9List) - 1);
  end;
  while Length(CompiledScript14List) > 0 do
  begin
    FreeAndNil(CompiledScript14List[High(CompiledScript14List)]);
    SetLength(CompiledScript14List, Length(CompiledScript14List) - 1);
  end;
  while Length(CompiledScript19List) > 0 do
  begin
    FreeAndNil(CompiledScript19List[High(CompiledScript19List)]);
    SetLength(CompiledScript19List, Length(CompiledScript19List) - 1);
  end;
  while Length(CompiledScript24List) > 0 do
  begin
    FreeAndNil(CompiledScript24List[High(CompiledScript24List)]);
    SetLength(CompiledScript24List, Length(CompiledScript24List) - 1);
  end;
  while Length(CompiledScript29List) > 0 do
  begin
    FreeAndNil(CompiledScript29List[High(CompiledScript29List)]);
    SetLength(CompiledScript29List, Length(CompiledScript29List) - 1);
  end;
  while Length(CompiledScript34List) > 0 do
  begin
    FreeAndNil(CompiledScript34List[High(CompiledScript34List)]);
    SetLength(CompiledScript34List, Length(CompiledScript34List) - 1);
  end;
  while Length(CompiledScript39List) > 0 do
  begin
    FreeAndNil(CompiledScript39List[High(CompiledScript39List)]);
    SetLength(CompiledScript39List, Length(CompiledScript39List) - 1);
  end;
  while Length(CompiledScript44List) > 0 do
  begin
    FreeAndNil(CompiledScript44List[High(CompiledScript44List)]);
    SetLength(CompiledScript44List, Length(CompiledScript44List) - 1);
  end;
  while Length(CompiledScript49List) > 0 do
  begin
    FreeAndNil(CompiledScript49List[High(CompiledScript49List)]);
    SetLength(CompiledScript49List, Length(CompiledScript49List) - 1);
  end;
  while Length(CompiledScript54List) > 0 do
  begin
    FreeAndNil(CompiledScript54List[High(CompiledScript54List)]);
    SetLength(CompiledScript54List, Length(CompiledScript54List) - 1);
  end;
  while Length(CompiledScript59List) > 0 do
  begin
    FreeAndNil(CompiledScript59List[High(CompiledScript59List)]);
    SetLength(CompiledScript59List, Length(CompiledScript59List) - 1);
  end;
  while Length(CompiledScript64List) > 0 do
  begin
    FreeAndNil(CompiledScript64List[High(CompiledScript64List)]);
    SetLength(CompiledScript64List, Length(CompiledScript64List) - 1);
  end;
  while Length(CompiledScript69List) > 0 do
  begin
    FreeAndNil(CompiledScript69List[High(CompiledScript69List)]);
    SetLength(CompiledScript69List, Length(CompiledScript69List) - 1);
  end;
  while Length(CompiledScript74List) > 0 do
  begin
    FreeAndNil(CompiledScript74List[High(CompiledScript74List)]);
    SetLength(CompiledScript74List, Length(CompiledScript74List) - 1);
  end;
  while Length(CompiledScript79List) > 0 do
  begin
    FreeAndNil(CompiledScript79List[High(CompiledScript79List)]);
    SetLength(CompiledScript79List, Length(CompiledScript79List) - 1);
  end;
  while Length(CompiledScript84List) > 0 do
  begin
    FreeAndNil(CompiledScript84List[High(CompiledScript84List)]);
    SetLength(CompiledScript84List, Length(CompiledScript84List) - 1);
  end;
  while Length(CompiledScript89List) > 0 do
  begin
    FreeAndNil(CompiledScript89List[High(CompiledScript89List)]);
    SetLength(CompiledScript89List, Length(CompiledScript89List) - 1);
  end;
  while Length(CompiledScript94List) > 0 do
  begin
    FreeAndNil(CompiledScript94List[High(CompiledScript94List)]);
    SetLength(CompiledScript94List, Length(CompiledScript94List) - 1);
  end;
  while Length(CompiledScript99List) > 0 do
  begin
    FreeAndNil(CompiledScript99List[High(CompiledScript99List)]);
    SetLength(CompiledScript99List, Length(CompiledScript99List) - 1);
  end;
  while Length(CompiledScript104List) > 0 do
  begin
    FreeAndNil(CompiledScript104List[High(CompiledScript104List)]);
    SetLength(CompiledScript104List, Length(CompiledScript104List) - 1);
  end;
  while Length(CompiledScript109List) > 0 do
  begin
    FreeAndNil(CompiledScript109List[High(CompiledScript109List)]);
    SetLength(CompiledScript109List, Length(CompiledScript109List) - 1);
  end;
  while Length(CompiledScript114List) > 0 do
  begin
    FreeAndNil(CompiledScript114List[High(CompiledScript114List)]);
    SetLength(CompiledScript114List, Length(CompiledScript114List) - 1);
  end;
  while Length(CompiledScript119List) > 0 do
  begin
    FreeAndNil(CompiledScript119List[High(CompiledScript119List)]);
    SetLength(CompiledScript119List, Length(CompiledScript119List) - 1);
  end;
  while Length(CompiledScript124List) > 0 do
  begin
    FreeAndNil(CompiledScript124List[High(CompiledScript124List)]);
    SetLength(CompiledScript124List, Length(CompiledScript124List) - 1);
  end;
  while Length(CompiledScript129List) > 0 do
  begin
    FreeAndNil(CompiledScript129List[High(CompiledScript129List)]);
    SetLength(CompiledScript129List, Length(CompiledScript129List) - 1);
  end;
  while Length(CompiledScript134List) > 0 do
  begin
    FreeAndNil(CompiledScript134List[High(CompiledScript134List)]);
    SetLength(CompiledScript134List, Length(CompiledScript134List) - 1);
  end;
  while Length(CompiledScript139List) > 0 do
  begin
    FreeAndNil(CompiledScript139List[High(CompiledScript139List)]);
    SetLength(CompiledScript139List, Length(CompiledScript139List) - 1);
  end;
  while Length(CompiledScript144List) > 0 do
  begin
    FreeAndNil(CompiledScript144List[High(CompiledScript144List)]);
    SetLength(CompiledScript144List, Length(CompiledScript144List) - 1);
  end;
  while Length(CompiledScript149List) > 0 do
  begin
    FreeAndNil(CompiledScript149List[High(CompiledScript149List)]);
    SetLength(CompiledScript149List, Length(CompiledScript149List) - 1);
  end;
  while Length(CompiledScript154List) > 0 do
  begin
    FreeAndNil(CompiledScript154List[High(CompiledScript154List)]);
    SetLength(CompiledScript154List, Length(CompiledScript154List) - 1);
  end;
end.
