unit Connectors;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function CreateConnectors: TX3DRootNode;
procedure RegisterConnectorsScripts(const Scene: TCastleSceneCore);
procedure DetachConnectorsScripts;
procedure UpdateConnectorsScripts(const SecondsPassed: Single);
function HandleKeyConnectorsScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript16Script_JsTimerKind = (TScript16Script_tkSayLater, TScript16Script_tkDelayedBeep, TScript16Script_tkGeneric);
  TScript16Script_JsTimer = record
    Id: Integer;
    Kind: TScript16Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript16Script_JsTimerArray = array of TScript16Script_JsTimer;
  TScript16Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript16Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript16Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript16Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript16Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript16Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript16Script_MFVec3Array = array of TVector3;
  TScript16Script_MFInt32Array = array of Int32;
  TScript16Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FcornerDimension: Single;
    FcornerRadius: Single;
    Fsize: TVector2;
    Fgeometry: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript16Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript16Script_JsBeepEvent;
    FOnSpeak: TScript16Script_JsSpeechEvent;
    FOnStopSpeech: TScript16Script_JsStopSpeechEvent;
    FOnSaveText: TScript16Script_JsSaveTextEvent;
    FOnApplyImport: TScript16Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript16Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
    function SlerpRotation(const R1, R2: TVector4; const T: Single): TVector4;
    function RotateVec3(const R: TVector4; const V: TVector3): TVector3;
    function GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
    procedure SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_cornerDimension: TSFFloat = nil; const AField_cornerRadius: TSFFloat = nil; const AField_size: TSFVec2f = nil; const AField_geometry: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript16Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript16Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript16Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript16Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript16Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript16Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript60Script_JsTimerKind = (TScript60Script_tkSayLater, TScript60Script_tkDelayedBeep, TScript60Script_tkGeneric);
  TScript60Script_JsTimer = record
    Id: Integer;
    Kind: TScript60Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript60Script_JsTimerArray = array of TScript60Script_JsTimer;
  TScript60Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript60Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript60Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript60Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript60Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript60Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript60Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fsensor: TX3DNode;
    Ftransform: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript60Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript60Script_JsBeepEvent;
    FOnSpeak: TScript60Script_JsSpeechEvent;
    FOnStopSpeech: TScript60Script_JsStopSpeechEvent;
    FOnSaveText: TScript60Script_JsSaveTextEvent;
    FOnApplyImport: TScript60Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript60Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_sensor: TSFNode = nil; const AField_transform: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript60Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript60Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript60Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript60Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript60Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript60Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript80Script_JsTimerKind = (TScript80Script_tkSayLater, TScript80Script_tkDelayedBeep, TScript80Script_tkGeneric);
  TScript80Script_JsTimer = record
    Id: Integer;
    Kind: TScript80Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript80Script_JsTimerArray = array of TScript80Script_JsTimer;
  TScript80Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript80Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript80Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript80Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript80Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript80Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript80Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FrouteDimension: Int32;
    Foutput: TX3DNode;
    Finput: TX3DNode;
    Fgeometry: TX3DNode;
    Fself: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript80Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript80Script_JsBeepEvent;
    FOnSpeak: TScript80Script_JsSpeechEvent;
    FOnStopSpeech: TScript80Script_JsStopSpeechEvent;
    FOnSaveText: TScript80Script_JsSaveTextEvent;
    FOnApplyImport: TScript80Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript80Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SetNodeMFInt32Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: Int32; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
    procedure SetNodeMFVec3Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: TVector3; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_routeDimension: TSFInt32 = nil; const AField_output: TSFNode = nil; const AField_input: TSFNode = nil; const AField_geometry: TSFNode = nil; const AField_self: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript80Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript80Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript80Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript80Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript80Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript80Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_translation(Value: TX3DField; const Time: TX3DTime);
  end;

  TConnectorsScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group7: TGroupNode;
  ProtoDeclare8: TX3DPrototype;
  FieldDecl10: TX3DInterfaceDeclaration;
  FieldVal10: TSFFloat;
  FieldDecl11: TX3DInterfaceDeclaration;
  FieldVal11: TSFVec2f;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFBool;
  IndexedFaceSet14: TIndexedFaceSetNode;
  Coordinate15: TCoordinateNode;
  Script16: TScriptNode;
  FieldVal17: TSFFloat;
  FieldVal18: TSFFloat;
  FieldVal19: TSFVec2f;
  FieldVal20: TSFNode;
  CompiledScript16List: array of TScript16Script;
  ProtoDeclare22: TX3DPrototype;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFColor;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFColor;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFFloat;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TSFNode;
  Transform29: TTransformNode;
  Shape30: TShapeNode;
  Appearance31: TAppearanceNode;
  Material32: TMaterialNode;
  Shape33: TShapeNode;
  Appearance34: TAppearanceNode;
  LineProperties35: TLinePropertiesNode;
  FillProperties36: TFillPropertiesNode;
  Material37: TMaterialNode;
  ProtoDeclare38: TX3DPrototype;
  FieldDecl40: TX3DInterfaceDeclaration;
  FieldVal40: TSFVec3f;
  Group42: TGroupNode;
  PlaneSensor43: TPlaneSensorNode;
  Transform44: TTransformNode;
  ProtoInstance45: TX3DPrototypeNode;
  ProtoInstance47: TX3DPrototypeNode;
  ProtoInstance47Inst: TX3DNode;
  ProtoInstance45Inst: TX3DNode;
  Transform50: TTransformNode;
  ProtoInstance51: TX3DPrototypeNode;
  Disk2D54: TDisk2DNode;
  ProtoInstance51Inst: TX3DNode;
  Transform55: TTransformNode;
  ProtoInstance56: TX3DPrototypeNode;
  ProtoInstance56Inst: TX3DNode;
  Script60: TScriptNode;
  FieldVal61: TSFVec3f;
  FieldVal62: TSFNode;
  FieldVal64: TSFNode;
  CompiledScript60List: array of TScript60Script;
  ProtoDeclare67: TX3DPrototype;
  FieldDecl69: TX3DInterfaceDeclaration;
  FieldVal69: TSFColor;
  FieldDecl70: TX3DInterfaceDeclaration;
  FieldVal70: TSFFloat;
  FieldDecl71: TX3DInterfaceDeclaration;
  FieldVal71: TSFNode;
  FieldDecl72: TX3DInterfaceDeclaration;
  FieldVal72: TSFNode;
  Shape74: TShapeNode;
  Appearance75: TAppearanceNode;
  LineProperties76: TLinePropertiesNode;
  Material77: TMaterialNode;
  LineSet78: TLineSetNode;
  Coordinate79: TCoordinateNode;
  Script80: TScriptNode;
  FieldVal81: TX3DEvent;
  FieldVal82: TSFInt32;
  FieldVal83: TSFNode;
  FieldVal84: TSFNode;
  FieldVal85: TSFNode;
  FieldVal87: TSFNode;
  CompiledScript80List: array of TScript80Script;
  NavigationInfo89: TNavigationInfoNode;
  Background90: TBackgroundNode;
  OrthoViewpoint91: TOrthoViewpointNode;
  Viewpoint92: TViewpointNode;
  Transform93: TTransformNode;
  ProtoInstance94: TX3DPrototypeNode;
  ProtoInstance96: TX3DPrototypeNode;
  ProtoInstance96Inst: TX3DNode;
  ProtoInstance99: TX3DPrototypeNode;
  ProtoInstance99Inst: TX3DNode;
  ProtoInstance94Inst: TX3DNode;
  ProtoInstance101: TX3DPrototypeNode;
  ProtoInstance105: TX3DPrototypeNode;
  ProtoInstance105Inst: TX3DNode;
  ProtoInstance101Inst: TX3DNode;
  ProtoInstance107: TX3DPrototypeNode;
  ProtoInstance111: TX3DPrototypeNode;
  ProtoInstance111Inst: TX3DNode;
  ProtoInstance107Inst: TX3DNode;
  ProtoInstance113: TX3DPrototypeNode;
  ProtoInstance117: TX3DPrototypeNode;
  ProtoInstance117Inst: TX3DNode;
  ProtoInstance113Inst: TX3DNode;
  ProtoInstance119: TX3DPrototypeNode;
  ProtoInstance123: TX3DPrototypeNode;
  ProtoInstance123Inst: TX3DNode;
  ProtoInstance119Inst: TX3DNode;
  ProtoInstance125: TX3DPrototypeNode;
  ProtoInstance125Inst: TX3DNode;
  ProtoInstance130: TX3DPrototypeNode;
  ProtoInstance134: TX3DPrototypeNode;
  ProtoInstance134Inst: TX3DNode;
  ProtoInstance130Inst: TX3DNode;
  ProtoInstance136: TX3DPrototypeNode;
  ProtoInstance136Inst: TX3DNode;
  ProtoInstance141: TX3DPrototypeNode;
  ProtoInstance145: TX3DPrototypeNode;
  ProtoInstance145Inst: TX3DNode;
  ProtoInstance141Inst: TX3DNode;
  ProtoInstance147: TX3DPrototypeNode;
  ProtoInstance147Inst: TX3DNode;

constructor TScript16Script.Create(const AHandlerPrefix: String; const AField_cornerDimension: TSFFloat = nil; const AField_cornerRadius: TSFFloat = nil; const AField_size: TSFVec2f = nil; const AField_geometry: TSFNode = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FcornerDimension := 0.0;
  FcornerRadius := 0.0;
  Fsize := Vector2(0, 0);
  Fgeometry := nil;
  if AField_cornerDimension <> nil then FcornerDimension := AField_cornerDimension.Value;
  if AField_cornerRadius <> nil then FcornerRadius := AField_cornerRadius.Value;
  if AField_size <> nil then Fsize := AField_size.Value;
  if AField_geometry <> nil then Fgeometry := AField_geometry.Value;
end;

class function TScript16Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript16Script;
begin
  Result := TScript16Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('cornerDimension') as TSFFloat, AScriptNode.FieldOrEvent('cornerRadius') as TSFFloat, AScriptNode.FieldOrEvent('size') as TSFVec2f, AScriptNode.FieldOrEvent('geometry') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript16Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript16Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript16Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript16Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript16Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript16Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript16Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript16Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript16Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript16Script.JsSpeechCancel;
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

function TScript16Script.JsSetTimeout(const AKind: TScript16Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript16Script.JsClearTimeout(const AId: Integer);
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

function TScript16Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript16Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript16Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript16Script.Consume(const E: String);
begin
end;

procedure TScript16Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript16Script_JsTimer;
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
      TScript16Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript16Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript16Script.SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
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

function TScript16Script.SlerpRotation(const R1, R2: TVector4; const T: Single): TVector4;
var
  A1, A2: TVector3;
  S1, C1, S2, C2: Single;
  Q1X, Q1Y, Q1Z, Q1W, Q2X, Q2Y, Q2Z, Q2W: Single;
  Dot, HalfTheta, SinHalf, RA, RB: Single;
  RX, RY, RZ, RW, Len, Den: Single;
begin
  A1 := Vector3(R1.X, R1.Y, R1.Z);
  if A1.IsZero then A1 := Vector3(0, 0, 1) else A1 := A1.Normalize;
  S1 := Sin(R1.W * 0.5); C1 := Cos(R1.W * 0.5);
  Q1X := A1.X * S1; Q1Y := A1.Y * S1; Q1Z := A1.Z * S1; Q1W := C1;
  A2 := Vector3(R2.X, R2.Y, R2.Z);
  if A2.IsZero then A2 := Vector3(0, 0, 1) else A2 := A2.Normalize;
  S2 := Sin(R2.W * 0.5); C2 := Cos(R2.W * 0.5);
  Q2X := A2.X * S2; Q2Y := A2.Y * S2; Q2Z := A2.Z * S2; Q2W := C2;
  Dot := Q1X * Q2X + Q1Y * Q2Y + Q1Z * Q2Z + Q1W * Q2W;
  if Dot < 0 then
  begin
    Q2X := -Q2X; Q2Y := -Q2Y; Q2Z := -Q2Z; Q2W := -Q2W;
    Dot := -Dot;
  end;
  if Dot > 0.9995 then
  begin
    RX := Q1X + T * (Q2X - Q1X);
    RY := Q1Y + T * (Q2Y - Q1Y);
    RZ := Q1Z + T * (Q2Z - Q1Z);
    RW := Q1W + T * (Q2W - Q1W);
  end
  else
  begin
    HalfTheta := ArcCos(Min(1.0, Max(-1.0, Dot)));
    SinHalf := Sqrt(Max(0.0, 1.0 - Dot * Dot));
    if SinHalf < 0.0001 then
    begin
      RA := 0.5; RB := 0.5;
    end
    else
    begin
      RA := Sin((1.0 - T) * HalfTheta) / SinHalf;
      RB := Sin(T * HalfTheta) / SinHalf;
    end;
    RX := Q1X * RA + Q2X * RB;
    RY := Q1Y * RA + Q2Y * RB;
    RZ := Q1Z * RA + Q2Z * RB;
    RW := Q1W * RA + Q2W * RB;
  end;
  Len := Sqrt(RX * RX + RY * RY + RZ * RZ + RW * RW);
  if Len > 0 then begin RX := RX / Len; RY := RY / Len; RZ := RZ / Len; RW := RW / Len; end;
  Den := Sqrt(Max(0.0, 1.0 - RW * RW));
  if Den < 0.0001 then
    Result := Vector4(0, 0, 1, 0)
  else
    Result := Vector4(RX / Den, RY / Den, RZ / Den, 2.0 * ArcCos(Min(1.0, Max(-1.0, RW))));
end;

function TScript16Script.RotateVec3(const R: TVector4; const V: TVector3): TVector3;
var
  Axis: TVector3;
  C, S: Single;
begin
  Axis := Vector3(R.X, R.Y, R.Z);
  if Axis.IsZero or (R.W = 0) then
  begin
    Result := V;
    Exit;
  end;
  Axis := Axis.Normalize;
  C := Cos(R.W);
  S := Sin(R.W);
  Result := V * C + TVector3.CrossProduct(Axis, V) * S + Axis * (TVector3.DotProduct(Axis, V) * (1.0 - C));
end;

function TScript16Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript16Script.SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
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

procedure TScript16Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript16Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  point: TVector3;
  startRotation: TVector4;
  endRotation: TVector4;
  corner: TScript16Script_MFVec3Array;
  coordIndex: TScript16Script_MFInt32Array;
  points: TScript16Script_MFVec3Array;
  i: Integer;
  translation: TVector3;
  rotation: TVector4;
begin
  FScriptInitialized := True;
  point := Vector3(FcornerRadius, 0, 0);
  startRotation := Vector4(0, 0, 1, 0);
  endRotation := Vector4(0, 0, 1, Pi / 2);
  corner := nil;
  coordIndex := nil;
  points := nil;
  for i := 0 to (System.Trunc(FcornerDimension * 4)) - 1 do
  begin
    SetLength(coordIndex, Length(coordIndex) + 1);
    coordIndex[High(coordIndex)] := i;
  end;
  SendNodeMFInt32(Fgeometry, 'coordIndex', coordIndex, Time);
  for i := 0 to (System.Trunc(FcornerDimension)) - 1 do
  begin
    if (i) >= Length(corner) then SetLength(corner, (i) + 1);
    corner[i] := RotateVec3(SlerpRotation(startRotation, endRotation, i / (FcornerDimension - 1)), point);
  end;
  translation := Vector3(Fsize.X / 2 - FcornerRadius, Fsize.Y / 2 - FcornerRadius, 0);
  for i := 0 to (System.Trunc(FcornerDimension)) - 1 do
  begin
    SetLength(points, Length(points) + 1);
    points[High(points)] := (corner[i] + translation);
  end;
  translation := Vector3(-Fsize.X / 2 + FcornerRadius, Fsize.Y / 2 - FcornerRadius, 0);
  rotation := Vector4(0, 0, 1, Pi * 0.5);
  for i := 0 to (System.Trunc(FcornerDimension)) - 1 do
  begin
    SetLength(points, Length(points) + 1);
    points[High(points)] := (RotateVec3(rotation, corner[i]) + translation);
  end;
  translation := Vector3(-Fsize.X / 2 + FcornerRadius, -Fsize.Y / 2 + FcornerRadius, 0);
  rotation := Vector4(0, 0, 1, Pi);
  for i := 0 to (System.Trunc(FcornerDimension)) - 1 do
  begin
    SetLength(points, Length(points) + 1);
    points[High(points)] := (RotateVec3(rotation, corner[i]) + translation);
  end;
  translation := Vector3(Fsize.X / 2 - FcornerRadius, -Fsize.Y / 2 + FcornerRadius, 0);
  rotation := Vector4(0, 0, 1, Pi * 1.5);
  for i := 0 to (System.Trunc(FcornerDimension)) - 1 do
  begin
    SetLength(points, Length(points) + 1);
    points[High(points)] := (RotateVec3(rotation, corner[i]) + translation);
  end;
  SendNodeMFVec3(GetNodeSFNode(Fgeometry, 'coord'), 'point', points, Time);
end;

constructor TScript60Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_sensor: TSFNode = nil; const AField_transform: TSFNode = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fsensor := nil;
  Ftransform := nil;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  if AField_sensor <> nil then Fsensor := AField_sensor.Value;
  if AField_transform <> nil then Ftransform := AField_transform.Value;
end;

class function TScript60Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript60Script;
begin
  Result := TScript60Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('sensor') as TSFNode, AScriptNode.FieldOrEvent('transform') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript60Script.Destroy;
begin
  FreeAndNil(FBack_translation);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript60Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript60Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_translation then
  begin
    FDirty_translation := False;
    if FField_translation <> nil then
    begin
      FField_translation.Value := Ftranslation;
      FBack_translation.Value := Ftranslation;
      if (FField_translation.ParentNode is TX3DNode) and (TX3DNode(FField_translation.ParentNode).Scene <> nil) then
        FField_translation.EventOut.Send(FBack_translation, TX3DNode(FField_translation.ParentNode).Scene.NextEventTime)
      else
        FField_translation.EventOut.Send(FBack_translation, Time);
    end;
  end;
end;

function TScript60Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript60Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript60Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript60Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript60Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript60Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript60Script.JsSpeechCancel;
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

function TScript60Script.JsSetTimeout(const AKind: TScript60Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript60Script.JsClearTimeout(const AId: Integer);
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

function TScript60Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript60Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript60Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript60Script.Consume(const E: String);
begin
end;

procedure TScript60Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript60Script_JsTimer;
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
      TScript60Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript60Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript60Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript60Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript60Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  SendNodeVec3(Fsensor, 'offset', Ftranslation, Time);
  FlushOutputs(Time);
end;

constructor TScript80Script.Create(const AHandlerPrefix: String; const AField_routeDimension: TSFInt32 = nil; const AField_output: TSFNode = nil; const AField_input: TSFNode = nil; const AField_geometry: TSFNode = nil; const AField_self: TSFNode = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FrouteDimension := 0;
  Foutput := nil;
  Finput := nil;
  Fgeometry := nil;
  Fself := nil;
  if AField_routeDimension <> nil then FrouteDimension := AField_routeDimension.Value;
  if AField_output <> nil then Foutput := AField_output.Value;
  if AField_input <> nil then Finput := AField_input.Value;
  if AField_geometry <> nil then Fgeometry := AField_geometry.Value;
  if AField_self <> nil then Fself := AField_self.Value;
end;

class function TScript80Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript80Script;
begin
  Result := TScript80Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('routeDimension') as TSFInt32, AScriptNode.FieldOrEvent('output') as TSFNode, AScriptNode.FieldOrEvent('input') as TSFNode, AScriptNode.FieldOrEvent('geometry') as TSFNode, AScriptNode.FieldOrEvent('self') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript80Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript80Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript80Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript80Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript80Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript80Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript80Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript80Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript80Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript80Script.JsSpeechCancel;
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

function TScript80Script.JsSetTimeout(const AKind: TScript80Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript80Script.JsClearTimeout(const AId: Integer);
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

function TScript80Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript80Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript80Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript80Script.Consume(const E: String);
begin
end;

procedure TScript80Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript80Script_JsTimer;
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
      TScript80Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript80Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript80Script.SetNodeMFInt32Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: Int32; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  F, Tmp: TMFInt32;
  _i: Integer;
begin
  if (Node = nil) or (Idx < 0) then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if not (FOE is TMFInt32) then Exit;
  F := TMFInt32(FOE);
  while F.Items.Count <= Idx do F.Items.Add(0);
  F.Items[Idx] := Val;
  if F.Exposed and (Node.Scene <> nil) then
  begin
    Tmp := TMFInt32.CreateUndefined(nil, False, FieldName);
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

function TScript80Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript80Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript80Script.SetNodeMFVec3Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: TVector3; const Time: TX3DTime);
var
  FOE: TX3DFieldOrEvent;
  F, Tmp: TMFVec3f;
  _i: Integer;
begin
  if (Node = nil) or (Idx < 0) then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if not (FOE is TMFVec3f) then Exit;
  F := TMFVec3f(FOE);
  while F.Items.Count <= Idx do F.Items.Add(Vector3(0, 0, 0));
  F.Items[Idx] := Val;
  if F.Exposed and (Node.Scene <> nil) then
  begin
    Tmp := TMFVec3f.CreateUndefined(nil, False, FieldName);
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

procedure TScript80Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_translation', {$ifdef FPC}@{$endif}Set_translation);
end;

procedure TScript80Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  { Browser/DOM statement omitted }
  { Browser/DOM statement omitted }
  Set_translation(nil, Time);
end;

procedure TScript80Script.Set_translation(Value: TX3DField; const Time: TX3DTime);
var
  outPoint: TVector3;
  inPoint: TVector3;
  w: Single;
  h: Single;
  i: Integer;
  t: Single;
  y: Single;
begin
  SetNodeMFInt32Item(Fgeometry, 'vertexCount', 0, FrouteDimension, Time);
  outPoint := (GetNodeVec3(Foutput, 'translation') + Vector3(1, 0, 0));
  inPoint := (GetNodeVec3(Finput, 'translation') + Vector3(-1, 0, 0));
  w := inPoint.X - outPoint.X;
  h := outPoint.Y - inPoint.Y;
  for i := 0 to (FrouteDimension) - 1 do
  begin
    t := i / (FrouteDimension - 1);
    y := h / 2 * (Cos(t * Pi) - 1);
    SetNodeMFVec3Item(GetNodeSFNode(Fgeometry, 'coord'), 'point', i, (outPoint + Vector3(t * w, y, 0)), Time);
  end;
end;

procedure TConnectorsScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script16_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript16List);
    Prefix := 'Script16_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript16List, Idx + 1);
    CompiledScript16List[Idx] := TScript16Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script60_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript60List);
    Prefix := 'Script60_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript60List, Idx + 1);
    CompiledScript60List[Idx] := TScript60Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script80_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript80List);
    Prefix := 'Script80_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_translation=' + Prefix + 'set_translation']);
    SetLength(CompiledScript80List, Idx + 1);
    CompiledScript80List[Idx] := TScript80Script.CreateForNode(S, Prefix);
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

procedure InitConnectorsPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['comment'] := 'World of Titania';
X3D0.Meta['created'] := 'Fri, 04 Sep 2015 10:19:01 GMT';
X3D0.Meta['creator'] := 'Holger Seelig';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'Titania V3.0.4, https://titania.create3000.de';
Group7 := TGroupNode.Create;
ProtoDeclare8 := CreateEmptyPrototype('RoundedRectangle2D');
ProtoDeclare8.X3DName := 'RoundedRectangle2D';
FieldVal10 := TSFFloat.Create(nil, False, 'cornerRadius', 1);
FieldDecl10 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl10.FieldOrEvent := FieldVal10;
FieldVal10.ParentInterfaceDeclaration := FieldDecl10;
ProtoDeclare8.InterfaceDeclarations.Add(FieldDecl10);
FieldVal11 := TSFVec2f.Create(nil, False, 'size', Vector2(2, 2));
FieldDecl11 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl11.FieldOrEvent := FieldVal11;
FieldVal11.ParentInterfaceDeclaration := FieldDecl11;
ProtoDeclare8.InterfaceDeclarations.Add(FieldDecl11);
FieldVal12 := TSFBool.Create(nil, False, 'solid', True);
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare8.InterfaceDeclarations.Add(FieldDecl12);
IndexedFaceSet14 := TIndexedFaceSetNode.Create;
IndexedFaceSet14.X3DName := 'Geometry';
Coordinate15 := TCoordinateNode.Create;
IndexedFaceSet14.Coord := Coordinate15;
IndexedFaceSet14.FieldOrEvent('solid', True).IsClauseNamesAdd('solid');
ProtoDeclare8.Node.FdChildren.Add(IndexedFaceSet14);
Script16 := TScriptNode.Create;
Script16.X3DName := 'RoundedRectangle2D';
Script16.DirectOutput := True;
FieldVal17 := TSFFloat.Create(Script16, False, 'cornerDimension', 10);
Script16.AddCustomFieldOrEvent(FieldVal17);
FieldVal18 := TSFFloat.CreateUndefined(Script16, False, 'cornerRadius');
Script16.AddCustomFieldOrEvent(FieldVal18);
end;

procedure InitConnectorsPart1;
begin
FieldVal19 := TSFVec2f.CreateUndefined(Script16, False, 'size');
Script16.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TSFNode.CreateUndefined(Script16, False, 'geometry');
Script16.AddCustomFieldOrEvent(FieldVal20);
FieldVal20.Value := IndexedFaceSet14;
Script16.FieldOrEvent('cornerRadius', True).IsClauseNamesAdd('cornerRadius');
Script16.FieldOrEvent('size', True).IsClauseNamesAdd('size');
Script16.SetUrl(['compiled:' + LineEnding +
  'initialize=Script16_initialize']);
ProtoDeclare8.Node.FdChildren.Add(Script16);
X3D0.AddPrototype(ProtoDeclare8);
ProtoDeclare22 := CreateEmptyPrototype('Widget');
ProtoDeclare22.X3DName := 'Widget';
FieldVal24 := TSFColor.Create(nil, True, 'fillColor', Vector3(0.1, 0.1, 0.1));
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare22.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFColor.Create(nil, True, 'lineColor', Vector3(0.4, 0.4, 0.4));
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare22.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFFloat.Create(nil, True, 'linewidthScaleFactor', 1);
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare22.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFNode.CreateUndefined(nil, True, 'geometry');
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare22.InterfaceDeclarations.Add(FieldDecl27);
Transform29 := TTransformNode.Create;
Transform29.X3DName := 'Shape';
Shape30 := TShapeNode.Create;
Appearance31 := TAppearanceNode.Create;
Material32 := TMaterialNode.Create;
Material32.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('fillColor');
Appearance31.Material := Material32;
Shape30.Appearance := Appearance31;
end;

procedure InitConnectorsPart2;
begin
Shape30.FieldOrEvent('geometry', True).IsClauseNamesAdd('geometry');
Transform29.FdChildren.Add(Shape30);
Shape33 := TShapeNode.Create;
Appearance34 := TAppearanceNode.Create;
LineProperties35 := TLinePropertiesNode.Create;
LineProperties35.FieldOrEvent('linewidthScaleFactor', True).IsClauseNamesAdd('linewidthScaleFactor');
Appearance34.FdLineProperties.Value := LineProperties35;
FillProperties36 := TFillPropertiesNode.Create;
FillProperties36.Filled := False;
FillProperties36.Hatched := False;
Appearance34.FillProperties := FillProperties36;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(0, 0, 0);
Material37.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('lineColor');
Appearance34.Material := Material37;
Shape33.Appearance := Appearance34;
Shape33.FieldOrEvent('geometry', True).IsClauseNamesAdd('geometry');
Transform29.FdChildren.Add(Shape33);
ProtoDeclare22.Node.FdChildren.Add(Transform29);
X3D0.AddPrototype(ProtoDeclare22);
ProtoDeclare38 := CreateEmptyPrototype('Node');
ProtoDeclare38.X3DName := 'Node';
FieldVal40 := TSFVec3f.CreateUndefined(nil, True, 'translation');
FieldDecl40 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl40.FieldOrEvent := FieldVal40;
FieldVal40.ParentInterfaceDeclaration := FieldDecl40;
ProtoDeclare38.InterfaceDeclarations.Add(FieldDecl40);
Group42 := TGroupNode.Create;
PlaneSensor43 := TPlaneSensorNode.Create;
PlaneSensor43.X3DName := 'PlaneSensor';
Group42.FdChildren.Add(PlaneSensor43);
Transform44 := TTransformNode.Create;
Transform44.X3DName := 'Node';
ProtoInstance45 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance47 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare8);
if ProtoInstance47.Field('cornerRadius') <> nil then (ProtoInstance47.Field('cornerRadius') as TSFFloat).Value := 0.12;
if ProtoInstance47.Field('size') <> nil then (ProtoInstance47.Field('size') as TSFVec2f).Value := Vector2(2, 1);
ProtoInstance47Inst := ProtoInstance47.Instantiate;
if ProtoInstance45.Field('geometry') <> nil then (ProtoInstance45.Field('geometry') as TSFNode).Value := ProtoInstance47Inst;
ProtoInstance45Inst := ProtoInstance45.Instantiate;
end;

procedure InitConnectorsPart3;
begin
Transform44.FdChildren.Add(ProtoInstance45Inst);
Transform50 := TTransformNode.Create;
Transform50.X3DName := 'Input';
Transform50.Translation := Vector3(-1, 0, 0);
ProtoInstance51 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
if ProtoInstance51.Field('lineColor') <> nil then (ProtoInstance51.Field('lineColor') as TSFColor).Value := Vector3(0.72, 0.14, 0.23);
Disk2D54 := TDisk2DNode.Create;
Disk2D54.X3DName := 'Connector';
Disk2D54.OuterRadius := 0.2;
if ProtoInstance51.Field('geometry') <> nil then (ProtoInstance51.Field('geometry') as TSFNode).Value := Disk2D54;
ProtoInstance51Inst := ProtoInstance51.Instantiate;
Transform50.FdChildren.Add(ProtoInstance51Inst);
Transform44.FdChildren.Add(Transform50);
Transform55 := TTransformNode.Create;
Transform55.X3DName := 'Output';
Transform55.Translation := Vector3(1, 0, 0);
ProtoInstance56 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
if ProtoInstance56.Field('lineColor') <> nil then (ProtoInstance56.Field('lineColor') as TSFColor).Value := Vector3(0.44, 0.5, 0.72);
if ProtoInstance56.Field('geometry') <> nil then (ProtoInstance56.Field('geometry') as TSFNode).Value := Disk2D54;
ProtoInstance56Inst := ProtoInstance56.Instantiate;
Transform55.FdChildren.Add(ProtoInstance56Inst);
Transform44.FdChildren.Add(Transform55);
Transform44.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Group42.FdChildren.Add(Transform44);
ProtoDeclare38.Node.FdChildren.Add(Group42);
Script60 := TScriptNode.Create;
Script60.DirectOutput := True;
FieldVal61 := TSFVec3f.CreateUndefined(Script60, True, 'translation');
Script60.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TSFNode.CreateUndefined(Script60, False, 'sensor');
Script60.AddCustomFieldOrEvent(FieldVal62);
FieldVal62.Value := PlaneSensor43;
FieldVal64 := TSFNode.CreateUndefined(Script60, False, 'transform');
Script60.AddCustomFieldOrEvent(FieldVal64);
FieldVal64.Value := Transform44;
Script60.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Script60.SetUrl(['compiled:' + LineEnding +
  'initialize=Script60_initialize']);
ProtoDeclare38.Node.FdChildren.Add(Script60);
{ ROUTE PlaneSensor.translation_changed TO Node.set_translation }
ProtoDeclare38.Node.AddRoute(PlaneSensor43.AnyEvent('translation_changed', True), Transform44.FdTranslation.EventIn);
end;

procedure InitConnectorsPart4;
begin
X3D0.AddPrototype(ProtoDeclare38);
ProtoDeclare67 := CreateEmptyPrototype('Route');
ProtoDeclare67.X3DName := 'Route';
FieldVal69 := TSFColor.Create(nil, True, 'lineColor', Vector3(0.43, 0.43, 0.98));
FieldDecl69 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl69.FieldOrEvent := FieldVal69;
FieldVal69.ParentInterfaceDeclaration := FieldDecl69;
ProtoDeclare67.InterfaceDeclarations.Add(FieldDecl69);
FieldVal70 := TSFFloat.Create(nil, True, 'linewidthScaleFactor', 2);
FieldDecl70 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl70.FieldOrEvent := FieldVal70;
FieldVal70.ParentInterfaceDeclaration := FieldDecl70;
ProtoDeclare67.InterfaceDeclarations.Add(FieldDecl70);
FieldVal71 := TSFNode.CreateUndefined(nil, False, 'output');
FieldDecl71 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl71.FieldOrEvent := FieldVal71;
FieldVal71.ParentInterfaceDeclaration := FieldDecl71;
ProtoDeclare67.InterfaceDeclarations.Add(FieldDecl71);
FieldVal72 := TSFNode.CreateUndefined(nil, False, 'input');
FieldDecl72 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl72.FieldOrEvent := FieldVal72;
FieldVal72.ParentInterfaceDeclaration := FieldDecl72;
ProtoDeclare67.InterfaceDeclarations.Add(FieldDecl72);
Shape74 := TShapeNode.Create;
Appearance75 := TAppearanceNode.Create;
LineProperties76 := TLinePropertiesNode.Create;
LineProperties76.FieldOrEvent('linewidthScaleFactor', True).IsClauseNamesAdd('linewidthScaleFactor');
Appearance75.FdLineProperties.Value := LineProperties76;
Material77 := TMaterialNode.Create;
Material77.DiffuseColor := Vector3(0, 0, 0);
Material77.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('lineColor');
Appearance75.Material := Material77;
Shape74.Appearance := Appearance75;
LineSet78 := TLineSetNode.Create;
LineSet78.X3DName := 'Geometry_1';
LineSet78.SetVertexCount([2]);
Coordinate79 := TCoordinateNode.Create;
Coordinate79.SetPoint([Vector3(-1, 0, 0), Vector3(1, 0, 0)]);
LineSet78.Coord := Coordinate79;
AddLinePickGeometry(ProtoBody73, LineSet78);
end;

procedure InitConnectorsPart5;
begin
Shape74.Geometry := LineSet78;
ProtoDeclare67.Node.FdChildren.Add(Shape74);
Script80 := TScriptNode.Create;
Script80.X3DName := 'Route';
Script80.DirectOutput := True;
FieldVal81 := TSFVec3f.CreateEvent(Script80, 'set_translation', True);
Script80.AddCustomFieldOrEvent(FieldVal81);
FieldVal82 := TSFInt32.Create(Script80, False, 'routeDimension', 21);
Script80.AddCustomFieldOrEvent(FieldVal82);
FieldVal83 := TSFNode.CreateUndefined(Script80, False, 'output');
Script80.AddCustomFieldOrEvent(FieldVal83);
FieldVal84 := TSFNode.CreateUndefined(Script80, False, 'input');
Script80.AddCustomFieldOrEvent(FieldVal84);
FieldVal85 := TSFNode.CreateUndefined(Script80, False, 'geometry');
Script80.AddCustomFieldOrEvent(FieldVal85);
FieldVal85.Value := LineSet78;
FieldVal87 := TSFNode.CreateUndefined(Script80, False, 'self');
Script80.AddCustomFieldOrEvent(FieldVal87);
FieldVal87.WeakLink := True;
FieldVal87.Value := Script80;
Script80.FieldOrEvent('output', True).IsClauseNamesAdd('output');
Script80.FieldOrEvent('input', True).IsClauseNamesAdd('input');
Script80.SetUrl(['compiled:' + LineEnding +
  'initialize=Script80_initialize' + LineEnding +
  'set_translation=Script80_set_translation']);
ProtoDeclare67.Node.FdChildren.Add(Script80);
X3D0.AddPrototype(ProtoDeclare67);
NavigationInfo89 := TNavigationInfoNode.Create;
NavigationInfo89.SetType(['FLY', 'ANY']);
Group7.FdChildren.Add(NavigationInfo89);
Background90 := TBackgroundNode.Create;
Background90.SetSkyColor([Vector3(0.2, 0.2, 0.2)]);
Group7.FdChildren.Add(Background90);
OrthoViewpoint91 := TOrthoViewpointNode.Create;
OrthoViewpoint91.Description := 'OthoViewpoint';
OrthoViewpoint91.Position := Vector3(-3.13496, -4.19776, 10);
OrthoViewpoint91.CenterOfRotation := Vector3(-3.13496, -4.19776, 0);
OrthoViewpoint91.SetFieldOfView([0, 0, 10, 10]);
Group7.FdChildren.Add(OrthoViewpoint91);
Viewpoint92 := TViewpointNode.Create;
Viewpoint92.Description := 'Viewpoint';
Group7.FdChildren.Add(Viewpoint92);
end;

procedure InitConnectorsPart6;
begin
Transform93 := TTransformNode.Create;
Transform93.X3DName := 'Connectors';
ProtoInstance94 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
ProtoInstance96 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance96.X3DName := 'N1';
if ProtoInstance96.Field('translation') <> nil then (ProtoInstance96.Field('translation') as TSFVec3f).Value := Vector3(-3.98323, 2.88948, 0);
ProtoInstance96Inst := ProtoInstance96.Instantiate;
if ProtoInstance94.Field('output') <> nil then (ProtoInstance94.Field('output') as TSFNode).Value := ProtoInstance96Inst;
ProtoInstance99 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance99.X3DName := 'N2';
if ProtoInstance99.Field('translation') <> nil then (ProtoInstance99.Field('translation') as TSFVec3f).Value := Vector3(-0.0890862, 2.96049, 0);
ProtoInstance99Inst := ProtoInstance99.Instantiate;
if ProtoInstance94.Field('input') <> nil then (ProtoInstance94.Field('input') as TSFNode).Value := ProtoInstance99Inst;
ProtoInstance94Inst := ProtoInstance94.Instantiate;
Transform93.FdChildren.Add(ProtoInstance94Inst);
ProtoInstance101 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance101.Field('output') <> nil then (ProtoInstance101.Field('output') as TSFNode).Value := ProtoInstance96Inst;
ProtoInstance105 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance105.X3DName := 'N3';
if ProtoInstance105.Field('translation') <> nil then (ProtoInstance105.Field('translation') as TSFVec3f).Value := Vector3(-0.104169, 1.16371, 0);
ProtoInstance105Inst := ProtoInstance105.Instantiate;
if ProtoInstance101.Field('input') <> nil then (ProtoInstance101.Field('input') as TSFNode).Value := ProtoInstance105Inst;
ProtoInstance101Inst := ProtoInstance101.Instantiate;
Transform93.FdChildren.Add(ProtoInstance101Inst);
ProtoInstance107 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance107.Field('output') <> nil then (ProtoInstance107.Field('output') as TSFNode).Value := ProtoInstance96Inst;
ProtoInstance111 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance111.X3DName := 'N4';
if ProtoInstance111.Field('translation') <> nil then (ProtoInstance111.Field('translation') as TSFVec3f).Value := Vector3(-0.0998688, -0.40172, 0);
ProtoInstance111Inst := ProtoInstance111.Instantiate;
if ProtoInstance107.Field('input') <> nil then (ProtoInstance107.Field('input') as TSFNode).Value := ProtoInstance111Inst;
ProtoInstance107Inst := ProtoInstance107.Instantiate;
Transform93.FdChildren.Add(ProtoInstance107Inst);
ProtoInstance113 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance113.Field('output') <> nil then (ProtoInstance113.Field('output') as TSFNode).Value := ProtoInstance96Inst;
ProtoInstance117 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance117.X3DName := 'N5';
if ProtoInstance117.Field('translation') <> nil then (ProtoInstance117.Field('translation') as TSFVec3f).Value := Vector3(-0.0998687, -2.14742, 0);
ProtoInstance117Inst := ProtoInstance117.Instantiate;
if ProtoInstance113.Field('input') <> nil then (ProtoInstance113.Field('input') as TSFNode).Value := ProtoInstance117Inst;
end;

procedure InitConnectorsPart7;
begin
ProtoInstance113Inst := ProtoInstance113.Instantiate;
Transform93.FdChildren.Add(ProtoInstance113Inst);
ProtoInstance119 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance119.Field('output') <> nil then (ProtoInstance119.Field('output') as TSFNode).Value := ProtoInstance99Inst;
ProtoInstance123 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance123.X3DName := 'N6';
if ProtoInstance123.Field('translation') <> nil then (ProtoInstance123.Field('translation') as TSFVec3f).Value := Vector3(3.55694, 2.4116, 0);
ProtoInstance123Inst := ProtoInstance123.Instantiate;
if ProtoInstance119.Field('input') <> nil then (ProtoInstance119.Field('input') as TSFNode).Value := ProtoInstance123Inst;
ProtoInstance119Inst := ProtoInstance119.Instantiate;
Transform93.FdChildren.Add(ProtoInstance119Inst);
ProtoInstance125 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance125.Field('output') <> nil then (ProtoInstance125.Field('output') as TSFNode).Value := ProtoInstance105Inst;
if ProtoInstance125.Field('input') <> nil then (ProtoInstance125.Field('input') as TSFNode).Value := ProtoInstance123Inst;
ProtoInstance125Inst := ProtoInstance125.Instantiate;
Transform93.FdChildren.Add(ProtoInstance125Inst);
ProtoInstance130 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance130.Field('output') <> nil then (ProtoInstance130.Field('output') as TSFNode).Value := ProtoInstance111Inst;
ProtoInstance134 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance134.X3DName := 'N7';
if ProtoInstance134.Field('translation') <> nil then (ProtoInstance134.Field('translation') as TSFVec3f).Value := Vector3(3.75106, -0.0794556, 0);
ProtoInstance134Inst := ProtoInstance134.Instantiate;
if ProtoInstance130.Field('input') <> nil then (ProtoInstance130.Field('input') as TSFNode).Value := ProtoInstance134Inst;
ProtoInstance130Inst := ProtoInstance130.Instantiate;
Transform93.FdChildren.Add(ProtoInstance130Inst);
ProtoInstance136 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance136.Field('output') <> nil then (ProtoInstance136.Field('output') as TSFNode).Value := ProtoInstance117Inst;
if ProtoInstance136.Field('input') <> nil then (ProtoInstance136.Field('input') as TSFNode).Value := ProtoInstance134Inst;
ProtoInstance136Inst := ProtoInstance136.Instantiate;
Transform93.FdChildren.Add(ProtoInstance136Inst);
ProtoInstance141 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
if ProtoInstance141.Field('output') <> nil then (ProtoInstance141.Field('output') as TSFNode).Value := ProtoInstance123Inst;
ProtoInstance145 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare38);
ProtoInstance145.X3DName := 'N8';
if ProtoInstance145.Field('translation') <> nil then (ProtoInstance145.Field('translation') as TSFVec3f).Value := Vector3(7.68077, 1.21228, 0);
ProtoInstance145Inst := ProtoInstance145.Instantiate;
if ProtoInstance141.Field('input') <> nil then (ProtoInstance141.Field('input') as TSFNode).Value := ProtoInstance145Inst;
ProtoInstance141Inst := ProtoInstance141.Instantiate;
Transform93.FdChildren.Add(ProtoInstance141Inst);
ProtoInstance147 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare67);
end;

procedure InitConnectorsPart8;
begin
if ProtoInstance147.Field('output') <> nil then (ProtoInstance147.Field('output') as TSFNode).Value := ProtoInstance134Inst;
if ProtoInstance147.Field('input') <> nil then (ProtoInstance147.Field('input') as TSFNode).Value := ProtoInstance145Inst;
ProtoInstance147Inst := ProtoInstance147.Instantiate;
Transform93.FdChildren.Add(ProtoInstance147Inst);
Transform93.FdChildren.Add(ProtoInstance96Inst);
Transform93.FdChildren.Add(ProtoInstance99Inst);
Transform93.FdChildren.Add(ProtoInstance105Inst);
Transform93.FdChildren.Add(ProtoInstance111Inst);
Transform93.FdChildren.Add(ProtoInstance117Inst);
Transform93.FdChildren.Add(ProtoInstance123Inst);
Transform93.FdChildren.Add(ProtoInstance134Inst);
Transform93.FdChildren.Add(ProtoInstance145Inst);
Group7.FdChildren.Add(Transform93);
X3D0.AddChildren([Group7]);
end;

function CreateConnectors: TX3DRootNode;
var
  Binder: TConnectorsScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript16List) do
    FreeAndNil(CompiledScript16List[_i]);
  SetLength(CompiledScript16List, 0);
  for _i := 0 to High(CompiledScript60List) do
    FreeAndNil(CompiledScript60List[_i]);
  SetLength(CompiledScript60List, 0);
  for _i := 0 to High(CompiledScript80List) do
    FreeAndNil(CompiledScript80List[_i]);
  SetLength(CompiledScript80List, 0);
  InitConnectorsPart0;
  InitConnectorsPart1;
  InitConnectorsPart2;
  InitConnectorsPart3;
  InitConnectorsPart4;
  InitConnectorsPart5;
  InitConnectorsPart6;
  InitConnectorsPart7;
  InitConnectorsPart8;
  Binder := TConnectorsScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterConnectorsScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript16List) do
  begin
    CompiledScript16List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript16List[_i].Initialized) then
      CompiledScript16List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript60List) do
  begin
    CompiledScript60List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript60List[_i].Initialized) then
      CompiledScript60List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript80List) do
  begin
    CompiledScript80List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript80List[_i].Initialized) then
      CompiledScript80List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachConnectorsScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript16List) do
  begin
    CompiledScript16List[_i].Detach;
    FreeAndNil(CompiledScript16List[_i]);
  end;
  SetLength(CompiledScript16List, 0);
  for _i := 0 to High(CompiledScript60List) do
  begin
    CompiledScript60List[_i].Detach;
    FreeAndNil(CompiledScript60List[_i]);
  end;
  SetLength(CompiledScript60List, 0);
  for _i := 0 to High(CompiledScript80List) do
  begin
    CompiledScript80List[_i].Detach;
    FreeAndNil(CompiledScript80List[_i]);
  end;
  SetLength(CompiledScript80List, 0);
end;

procedure UpdateConnectorsScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript16List) do
    CompiledScript16List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript60List) do
    CompiledScript60List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript80List) do
    CompiledScript80List[_i].Update(SecondsPassed);
end;

function HandleKeyConnectorsScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript16List) > 0 do
  begin
    FreeAndNil(CompiledScript16List[High(CompiledScript16List)]);
    SetLength(CompiledScript16List, Length(CompiledScript16List) - 1);
  end;
  while Length(CompiledScript60List) > 0 do
  begin
    FreeAndNil(CompiledScript60List[High(CompiledScript60List)]);
    SetLength(CompiledScript60List, Length(CompiledScript60List) - 1);
  end;
  while Length(CompiledScript80List) > 0 do
  begin
    FreeAndNil(CompiledScript80List[High(CompiledScript80List)]);
    SetLength(CompiledScript80List, Length(CompiledScript80List) - 1);
  end;
end.
