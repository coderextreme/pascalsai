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

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleLog;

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
  TScript18Script_JsTimerKind = (TScript18Script_tkSayLater, TScript18Script_tkDelayedBeep, TScript18Script_tkGeneric);
  TScript18Script_JsTimer = record
    Id: Integer;
    Kind: TScript18Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript18Script_JsTimerArray = array of TScript18Script_JsTimer;
  TScript18Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript18Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript18Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript18Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript18Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript18Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript18Script_MFVec3Array = array of TVector3;
  TScript18Script_MFInt32Array = array of Int32;
  TScript18Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FcornerDimension: Single;
    FcornerRadius: Single;
    Fsize: TVector2;
    Fgeometry: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript18Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript18Script_JsBeepEvent;
    FOnSpeak: TScript18Script_JsSpeechEvent;
    FOnStopSpeech: TScript18Script_JsStopSpeechEvent;
    FOnSaveText: TScript18Script_JsSaveTextEvent;
    FOnApplyImport: TScript18Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript18Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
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
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript18Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript18Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript18Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript18Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript18Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript18Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript62Script_JsTimerKind = (TScript62Script_tkSayLater, TScript62Script_tkDelayedBeep, TScript62Script_tkGeneric);
  TScript62Script_JsTimer = record
    Id: Integer;
    Kind: TScript62Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript62Script_JsTimerArray = array of TScript62Script_JsTimer;
  TScript62Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript62Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript62Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript62Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript62Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript62Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript62Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    FFlushing_translation: Boolean;
    Fsensor: TX3DNode;
    Ftransform: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript62Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript62Script_JsBeepEvent;
    FOnSpeak: TScript62Script_JsSpeechEvent;
    FOnStopSpeech: TScript62Script_JsStopSpeechEvent;
    FOnSaveText: TScript62Script_JsSaveTextEvent;
    FOnApplyImport: TScript62Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript62Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_sensor: TSFNode = nil; const AField_transform: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript62Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript62Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript62Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript62Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript62Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript62Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript82Script_JsTimerKind = (TScript82Script_tkSayLater, TScript82Script_tkDelayedBeep, TScript82Script_tkGeneric);
  TScript82Script_JsTimer = record
    Id: Integer;
    Kind: TScript82Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript82Script_JsTimerArray = array of TScript82Script_JsTimer;
  TScript82Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript82Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript82Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript82Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript82Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript82Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript82Script = class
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
    FTimers: TScript82Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript82Script_JsBeepEvent;
    FOnSpeak: TScript82Script_JsSpeechEvent;
    FOnStopSpeech: TScript82Script_JsStopSpeechEvent;
    FOnSaveText: TScript82Script_JsSaveTextEvent;
    FOnApplyImport: TScript82Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript82Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    procedure SetNodeMFInt32Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: Int32; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
    procedure SetNodeMFVec3Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: TVector3; const Time: TX3DTime);
    procedure X3DAddRoute(const AFrom: TX3DNode; const AFromName: String; const ATo: TX3DNode; const AToName: String);
    procedure X3DDeleteRoute(const AFrom: TX3DNode; const AFromName: String; const ATo: TX3DNode; const AToName: String);
  public
    constructor Create(const AHandlerPrefix: String; const AField_routeDimension: TSFInt32 = nil; const AField_output: TSFNode = nil; const AField_input: TSFNode = nil; const AField_geometry: TSFNode = nil; const AField_self: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript82Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript82Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript82Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript82Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript82Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript82Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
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
  Group9: TGroupNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFFloat;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TSFVec2f;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TSFBool;
  IndexedFaceSet16: TIndexedFaceSetNode;
  Coordinate17: TCoordinateNode;
  Script18: TScriptNode;
  FieldVal19: TSFFloat;
  FieldVal20: TSFFloat;
  FieldVal21: TSFVec2f;
  FieldVal22: TSFNode;
  CompiledScript18List: array of TScript18Script;
  ProtoDeclare24: TX3DPrototype;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFColor;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TSFColor;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TSFFloat;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TSFNode;
  Transform31: TTransformNode;
  Shape32: TShapeNode;
  Appearance33: TAppearanceNode;
  Material34: TMaterialNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  FillProperties37: TFillPropertiesNode;
  LineProperties38: TLinePropertiesNode;
  Material39: TMaterialNode;
  ProtoDeclare40: TX3DPrototype;
  FieldDecl42: TX3DInterfaceDeclaration;
  FieldVal42: TSFVec3f;
  Group44: TGroupNode;
  PlaneSensor45: TPlaneSensorNode;
  Transform46: TTransformNode;
  ProtoInstance47: TX3DPrototypeNode;
  ProtoInstance49: TX3DPrototypeNode;
  ProtoInstance49Inst: TX3DNode;
  ProtoInstance47Inst: TX3DNode;
  Transform52: TTransformNode;
  ProtoInstance53: TX3DPrototypeNode;
  Disk2D56: TDisk2DNode;
  ProtoInstance53Inst: TX3DNode;
  Transform57: TTransformNode;
  ProtoInstance58: TX3DPrototypeNode;
  ProtoInstance58Inst: TX3DNode;
  Script62: TScriptNode;
  FieldVal63: TSFVec3f;
  FieldVal64: TSFNode;
  FieldVal66: TSFNode;
  CompiledScript62List: array of TScript62Script;
  ProtoDeclare69: TX3DPrototype;
  FieldDecl71: TX3DInterfaceDeclaration;
  FieldVal71: TSFColor;
  FieldDecl72: TX3DInterfaceDeclaration;
  FieldVal72: TSFFloat;
  FieldDecl73: TX3DInterfaceDeclaration;
  FieldVal73: TSFNode;
  FieldDecl74: TX3DInterfaceDeclaration;
  FieldVal74: TSFNode;
  Shape76: TShapeNode;
  Appearance77: TAppearanceNode;
  LineProperties78: TLinePropertiesNode;
  Material79: TMaterialNode;
  LineSet80: TLineSetNode;
  Coordinate81: TCoordinateNode;
  Script82: TScriptNode;
  FieldVal83: TX3DEvent;
  FieldVal84: TSFInt32;
  FieldVal85: TSFNode;
  FieldVal86: TSFNode;
  FieldVal87: TSFNode;
  FieldVal89: TSFNode;
  CompiledScript82List: array of TScript82Script;
  NavigationInfo91: TNavigationInfoNode;
  Background92: TBackgroundNode;
  OrthoViewpoint93: TOrthoViewpointNode;
  Viewpoint94: TViewpointNode;
  Transform95: TTransformNode;
  ProtoInstance96: TX3DPrototypeNode;
  ProtoInstance98: TX3DPrototypeNode;
  ProtoInstance98Inst: TX3DNode;
  ProtoInstance101: TX3DPrototypeNode;
  ProtoInstance101Inst: TX3DNode;
  ProtoInstance96Inst: TX3DNode;
  ProtoInstance103: TX3DPrototypeNode;
  ProtoInstance107: TX3DPrototypeNode;
  ProtoInstance107Inst: TX3DNode;
  ProtoInstance103Inst: TX3DNode;
  ProtoInstance109: TX3DPrototypeNode;
  ProtoInstance113: TX3DPrototypeNode;
  ProtoInstance113Inst: TX3DNode;
  ProtoInstance109Inst: TX3DNode;
  ProtoInstance115: TX3DPrototypeNode;
  ProtoInstance119: TX3DPrototypeNode;
  ProtoInstance119Inst: TX3DNode;
  ProtoInstance115Inst: TX3DNode;
  ProtoInstance121: TX3DPrototypeNode;
  ProtoInstance125: TX3DPrototypeNode;
  ProtoInstance125Inst: TX3DNode;
  ProtoInstance121Inst: TX3DNode;
  ProtoInstance127: TX3DPrototypeNode;
  ProtoInstance127Inst: TX3DNode;
  ProtoInstance132: TX3DPrototypeNode;
  ProtoInstance136: TX3DPrototypeNode;
  ProtoInstance136Inst: TX3DNode;
  ProtoInstance132Inst: TX3DNode;
  ProtoInstance138: TX3DPrototypeNode;
  ProtoInstance138Inst: TX3DNode;
  ProtoInstance143: TX3DPrototypeNode;
  ProtoInstance147: TX3DPrototypeNode;
  ProtoInstance147Inst: TX3DNode;
  ProtoInstance143Inst: TX3DNode;
  ProtoInstance149: TX3DPrototypeNode;
  ProtoInstance149Inst: TX3DNode;

constructor TScript18Script.Create(const AHandlerPrefix: String; const AField_cornerDimension: TSFFloat = nil; const AField_cornerRadius: TSFFloat = nil; const AField_size: TSFVec2f = nil; const AField_geometry: TSFNode = nil);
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

class function TScript18Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript18Script;
begin
  Result := TScript18Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('cornerDimension') as TSFFloat, AScriptNode.FieldOrEvent('cornerRadius') as TSFFloat, AScriptNode.FieldOrEvent('size') as TSFVec2f, AScriptNode.FieldOrEvent('geometry') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript18Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript18Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript18Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript18Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript18Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript18Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript18Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript18Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript18Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript18Script.JsSpeechCancel;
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

function TScript18Script.JsSetTimeout(const AKind: TScript18Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript18Script.JsClearTimeout(const AId: Integer);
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

function TScript18Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript18Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript18Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript18Script.Consume(const E: String);
begin
end;

procedure TScript18Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript18Script_JsTimer;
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
      TScript18Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript18Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript18Script.SendNodeMFInt32(const Node: TX3DNode; const EventName: String; const Val: array of Int32; const Time: TX3DTime);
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

function TScript18Script.SlerpRotation(const R1, R2: TVector4; const T: Single): TVector4;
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

function TScript18Script.RotateVec3(const R: TVector4; const V: TVector3): TVector3;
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

function TScript18Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript18Script.SendNodeMFVec3(const Node: TX3DNode; const EventName: String; const Val: array of TVector3; const Time: TX3DTime);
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

procedure TScript18Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript18Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  point: TVector3;
  startRotation: TVector4;
  endRotation: TVector4;
  corner: TScript18Script_MFVec3Array;
  coordIndex: TScript18Script_MFInt32Array;
  points: TScript18Script_MFVec3Array;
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

constructor TScript62Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_sensor: TSFNode = nil; const AField_transform: TSFNode = nil);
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
  FFlushing_translation := False;
  Fsensor := nil;
  Ftransform := nil;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  if AField_sensor <> nil then Fsensor := AField_sensor.Value;
  if AField_transform <> nil then Ftransform := AField_transform.Value;
end;

class function TScript62Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript62Script;
begin
  Result := TScript62Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('sensor') as TSFNode, AScriptNode.FieldOrEvent('transform') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript62Script.Destroy;
begin
  FreeAndNil(FBack_translation);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript62Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript62Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_translation then
  begin
    FDirty_translation := False;
    if FField_translation <> nil then
    begin
      FField_translation.Value := Ftranslation;
      FBack_translation.Value := Ftranslation;
      FFlushing_translation := True;
      try
        if (FField_translation.ParentNode is TX3DNode) and (TX3DNode(FField_translation.ParentNode).Scene <> nil) then
          FField_translation.EventOut.Send(FBack_translation, TX3DNode(FField_translation.ParentNode).Scene.NextEventTime)
        else
          FField_translation.EventOut.Send(FBack_translation, Time);
      finally
        FFlushing_translation := False;
      end;
    end;
  end;
end;

function TScript62Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript62Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript62Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript62Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript62Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript62Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript62Script.JsSpeechCancel;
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

function TScript62Script.JsSetTimeout(const AKind: TScript62Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript62Script.JsClearTimeout(const AId: Integer);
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

function TScript62Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript62Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript62Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript62Script.Consume(const E: String);
begin
end;

procedure TScript62Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript62Script_JsTimer;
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
      TScript62Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript62Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript62Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript62Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript62Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  SendNodeVec3(Fsensor, 'offset', Ftranslation, Time);
  FlushOutputs(Time);
end;

constructor TScript82Script.Create(const AHandlerPrefix: String; const AField_routeDimension: TSFInt32 = nil; const AField_output: TSFNode = nil; const AField_input: TSFNode = nil; const AField_geometry: TSFNode = nil; const AField_self: TSFNode = nil);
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

class function TScript82Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript82Script;
begin
  Result := TScript82Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('routeDimension') as TSFInt32, AScriptNode.FieldOrEvent('output') as TSFNode, AScriptNode.FieldOrEvent('input') as TSFNode, AScriptNode.FieldOrEvent('geometry') as TSFNode, AScriptNode.FieldOrEvent('self') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript82Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript82Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript82Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript82Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript82Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript82Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript82Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript82Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript82Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript82Script.JsSpeechCancel;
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

function TScript82Script.JsSetTimeout(const AKind: TScript82Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript82Script.JsClearTimeout(const AId: Integer);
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

function TScript82Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript82Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript82Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript82Script.Consume(const E: String);
begin
end;

procedure TScript82Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript82Script_JsTimer;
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
      TScript82Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript82Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript82Script.SetNodeMFInt32Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: Int32; const Time: TX3DTime);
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

function TScript82Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript82Script.GetNodeSFNode(const Node: TX3DNode; const FieldName: String): TX3DNode;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := nil;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFNode then Result := TSFNode(FOE).Value;
end;

procedure TScript82Script.SetNodeMFVec3Item(const Node: TX3DNode; const FieldName: String; const Idx: Integer; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript82Script.X3DAddRoute(const AFrom: TX3DNode; const AFromName: String; const ATo: TX3DNode; const AToName: String);
begin
  X3DDeleteRoute(AFrom, AFromName, ATo, AToName);
  AFrom.AddRoute(AFrom.AnyEvent(AFromName), ATo.AnyEvent(AToName));
end;

procedure TScript82Script.X3DDeleteRoute(const AFrom: TX3DNode; const AFromName: String; const ATo: TX3DNode; const AToName: String);
var
  _i: Integer;
begin
  for _i := AFrom.RoutesCount - 1 downto 0 do
    if (AFrom.Routes[_i].SourceEvent = AFrom.AnyEvent(AFromName)) and
       (AFrom.Routes[_i].DestinationEvent = ATo.AnyEvent(AToName)) then
      AFrom.RemoveRoute(_i);
end;

procedure TScript82Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_translation', {$ifdef FPC}@{$endif}Set_translation);
end;

procedure TScript82Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  X3DAddRoute(Foutput, 'translation_changed', Fself, 'set_translation');
  X3DAddRoute(Finput, 'translation_changed', Fself, 'set_translation');
  Set_translation(nil, Time);
end;

procedure TScript82Script.Set_translation(Value: TX3DField; const Time: TX3DTime);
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
  if Pos('=Script18_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript18List);
    Prefix := 'Script18_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript18List, Idx + 1);
    CompiledScript18List[Idx] := TScript18Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script62_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript62List);
    Prefix := 'Script62_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript62List, Idx + 1);
    CompiledScript62List[Idx] := TScript62Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script82_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript82List);
    Prefix := 'Script82_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_translation=' + Prefix + 'set_translation']);
    SetLength(CompiledScript82List, Idx + 1);
    CompiledScript82List[Idx] := TScript82Script.CreateForNode(S, Prefix);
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
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['comment'] := 'World of Titania';
X3D0.Meta['created'] := 'Fri, 04 Sep 2015 10:19:01 GMT';
X3D0.Meta['creator'] := 'Holger Seelig';
X3D0.Meta['generator'] := 'Titania V3.0.4, https://titania.create3000.de';
X3D0.Meta['identifier'] := 'file:///home/holger/Projekte/Cobweb/excite/tests/Components/Shape/Connectors.x3d';
X3D0.Meta['modified'] := 'Tue, 25 Jul 2017 09:42:17 GMT';
X3D0.Meta['title'] := 'Connectors';
Group9 := TGroupNode.Create;
ProtoDeclare10 := CreateEmptyPrototype('RoundedRectangle2D');
ProtoDeclare10.X3DName := 'RoundedRectangle2D';
FieldVal12 := TSFFloat.Create(nil, False, 'cornerRadius', 1);
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
FieldVal13 := TSFVec2f.Create(nil, False, 'size', Vector2(2, 2));
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl13);
FieldVal14 := TSFBool.Create(nil, False, 'solid', True);
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl14);
IndexedFaceSet16 := TIndexedFaceSetNode.Create;
IndexedFaceSet16.X3DName := 'Geometry';
IndexedFaceSet16.FieldOrEvent('solid', True).IsClauseNamesAdd('solid');
Coordinate17 := TCoordinateNode.Create;
IndexedFaceSet16.Coord := Coordinate17;
ProtoDeclare10.Node.FdChildren.Add(IndexedFaceSet16);
Script18 := TScriptNode.Create;
Script18.X3DName := 'RoundedRectangle2D';
Script18.DirectOutput := True;
FieldVal19 := TSFFloat.Create(Script18, False, 'cornerDimension', 10);
Script18.AddCustomFieldOrEvent(FieldVal19);
end;

procedure InitConnectorsPart1;
begin
FieldVal20 := TSFFloat.CreateUndefined(Script18, False, 'cornerRadius');
Script18.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TSFVec2f.CreateUndefined(Script18, False, 'size');
Script18.AddCustomFieldOrEvent(FieldVal21);
FieldVal22 := TSFNode.CreateUndefined(Script18, False, 'geometry');
Script18.AddCustomFieldOrEvent(FieldVal22);
FieldVal22.Value := IndexedFaceSet16;
Script18.FieldOrEvent('cornerRadius', True).IsClauseNamesAdd('cornerRadius');
Script18.FieldOrEvent('size', True).IsClauseNamesAdd('size');
Script18.SetUrl(['compiled:' + LineEnding +
  'initialize=Script18_initialize']);
ProtoDeclare10.Node.FdChildren.Add(Script18);
X3D0.AddPrototype(ProtoDeclare10);
ProtoDeclare24 := CreateEmptyPrototype('Widget');
ProtoDeclare24.X3DName := 'Widget';
FieldVal26 := TSFColor.Create(nil, True, 'fillColor', Vector3(0.1, 0.1, 0.1));
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare24.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFColor.Create(nil, True, 'lineColor', Vector3(0.4, 0.4, 0.4));
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare24.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFFloat.Create(nil, True, 'linewidthScaleFactor', 1);
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare24.InterfaceDeclarations.Add(FieldDecl28);
FieldVal29 := TSFNode.CreateUndefined(nil, True, 'geometry');
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare24.InterfaceDeclarations.Add(FieldDecl29);
Transform31 := TTransformNode.Create;
Transform31.X3DName := 'Shape';
Shape32 := TShapeNode.Create;
Shape32.FieldOrEvent('geometry', True).IsClauseNamesAdd('geometry');
Appearance33 := TAppearanceNode.Create;
Material34 := TMaterialNode.Create;
end;

procedure InitConnectorsPart2;
begin
Material34.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('fillColor');
Appearance33.Material := Material34;
Shape32.Appearance := Appearance33;
Transform31.FdChildren.Add(Shape32);
Shape35 := TShapeNode.Create;
Shape35.FieldOrEvent('geometry', True).IsClauseNamesAdd('geometry');
Appearance36 := TAppearanceNode.Create;
FillProperties37 := TFillPropertiesNode.Create;
FillProperties37.Filled := False;
FillProperties37.Hatched := False;
Appearance36.FillProperties := FillProperties37;
LineProperties38 := TLinePropertiesNode.Create;
LineProperties38.FieldOrEvent('linewidthScaleFactor', True).IsClauseNamesAdd('linewidthScaleFactor');
Appearance36.FdLineProperties.Value := LineProperties38;
Material39 := TMaterialNode.Create;
Material39.DiffuseColor := Vector3(0, 0, 0);
Material39.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('lineColor');
Appearance36.Material := Material39;
Shape35.Appearance := Appearance36;
Transform31.FdChildren.Add(Shape35);
ProtoDeclare24.Node.FdChildren.Add(Transform31);
X3D0.AddPrototype(ProtoDeclare24);
ProtoDeclare40 := CreateEmptyPrototype('Node');
ProtoDeclare40.X3DName := 'Node';
FieldVal42 := TSFVec3f.CreateUndefined(nil, True, 'translation');
FieldDecl42 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl42.FieldOrEvent := FieldVal42;
FieldVal42.ParentInterfaceDeclaration := FieldDecl42;
ProtoDeclare40.InterfaceDeclarations.Add(FieldDecl42);
Group44 := TGroupNode.Create;
PlaneSensor45 := TPlaneSensorNode.Create;
PlaneSensor45.X3DName := 'PlaneSensor';
Group44.FdChildren.Add(PlaneSensor45);
Transform46 := TTransformNode.Create;
Transform46.X3DName := 'Node';
Transform46.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
ProtoInstance47 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
ProtoInstance49 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance49 <> nil) and (ProtoInstance49.Field('cornerRadius') <> nil) then (ProtoInstance49.Field('cornerRadius') as TSFFloat).Value := 0.12;
if (ProtoInstance49 <> nil) and (ProtoInstance49.Field('size') <> nil) then (ProtoInstance49.Field('size') as TSFVec2f).Value := Vector2(2, 1);
end;

procedure InitConnectorsPart3;
begin
ProtoInstance49Inst := nil;
if ProtoInstance49 <> nil then
  try
    ProtoInstance49Inst := ProtoInstance49.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance49);
      ProtoInstance49Inst := nil;
    end;
  end;
if (ProtoInstance49Inst <> nil) and (ProtoInstance47 <> nil) and (ProtoInstance47.Field('geometry') <> nil) then (ProtoInstance47.Field('geometry') as TSFNode).Value := ProtoInstance49Inst;
ProtoInstance47Inst := nil;
if ProtoInstance47 <> nil then
  try
    ProtoInstance47Inst := ProtoInstance47.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance47);
      ProtoInstance47Inst := nil;
    end;
  end;
if ProtoInstance47Inst <> nil then Transform46.FdChildren.Add(ProtoInstance47Inst);
Transform52 := TTransformNode.Create;
Transform52.X3DName := 'Input';
Transform52.Translation := Vector3(-1, 0, 0);
ProtoInstance53 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
if (ProtoInstance53 <> nil) and (ProtoInstance53.Field('lineColor') <> nil) then (ProtoInstance53.Field('lineColor') as TSFColor).Value := Vector3(0.72, 0.14, 0.23);
Disk2D56 := TDisk2DNode.Create;
Disk2D56.X3DName := 'Connector';
Disk2D56.OuterRadius := 0.2;
if (ProtoInstance53 <> nil) and (ProtoInstance53.Field('geometry') <> nil) then (ProtoInstance53.Field('geometry') as TSFNode).Value := Disk2D56;
ProtoInstance53Inst := nil;
if ProtoInstance53 <> nil then
  try
    ProtoInstance53Inst := ProtoInstance53.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance53);
      ProtoInstance53Inst := nil;
    end;
  end;
if ProtoInstance53Inst <> nil then Transform52.FdChildren.Add(ProtoInstance53Inst);
Transform46.FdChildren.Add(Transform52);
Transform57 := TTransformNode.Create;
Transform57.X3DName := 'Output';
Transform57.Translation := Vector3(1, 0, 0);
ProtoInstance58 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare24);
if (ProtoInstance58 <> nil) and (ProtoInstance58.Field('lineColor') <> nil) then (ProtoInstance58.Field('lineColor') as TSFColor).Value := Vector3(0.44, 0.5, 0.72);
if (ProtoInstance58 <> nil) and (ProtoInstance58.Field('geometry') <> nil) then (ProtoInstance58.Field('geometry') as TSFNode).Value := Disk2D56;
ProtoInstance58Inst := nil;
if ProtoInstance58 <> nil then
  try
    ProtoInstance58Inst := ProtoInstance58.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance58);
      ProtoInstance58Inst := nil;
    end;
  end;
if ProtoInstance58Inst <> nil then Transform57.FdChildren.Add(ProtoInstance58Inst);
Transform46.FdChildren.Add(Transform57);
Group44.FdChildren.Add(Transform46);
ProtoDeclare40.Node.FdChildren.Add(Group44);
Script62 := TScriptNode.Create;
Script62.DirectOutput := True;
FieldVal63 := TSFVec3f.CreateUndefined(Script62, True, 'translation');
Script62.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TSFNode.CreateUndefined(Script62, False, 'sensor');
Script62.AddCustomFieldOrEvent(FieldVal64);
FieldVal64.Value := PlaneSensor45;
FieldVal66 := TSFNode.CreateUndefined(Script62, False, 'transform');
Script62.AddCustomFieldOrEvent(FieldVal66);
FieldVal66.Value := Transform46;
Script62.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Script62.SetUrl(['compiled:' + LineEnding +
  'initialize=Script62_initialize']);
ProtoDeclare40.Node.FdChildren.Add(Script62);
end;

procedure InitConnectorsPart4;
begin
{ ROUTE PlaneSensor.translation_changed TO Node.set_translation }
SafeAddRoute(ProtoDeclare40.Node, PlaneSensor45.AnyEvent('translation_changed', False), Transform46.AnyEvent('set_translation', False));
X3D0.AddPrototype(ProtoDeclare40);
ProtoDeclare69 := CreateEmptyPrototype('Route');
ProtoDeclare69.X3DName := 'Route';
FieldVal71 := TSFColor.Create(nil, True, 'lineColor', Vector3(0.43, 0.43, 0.98));
FieldDecl71 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl71.FieldOrEvent := FieldVal71;
FieldVal71.ParentInterfaceDeclaration := FieldDecl71;
ProtoDeclare69.InterfaceDeclarations.Add(FieldDecl71);
FieldVal72 := TSFFloat.Create(nil, True, 'linewidthScaleFactor', 2);
FieldDecl72 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl72.FieldOrEvent := FieldVal72;
FieldVal72.ParentInterfaceDeclaration := FieldDecl72;
ProtoDeclare69.InterfaceDeclarations.Add(FieldDecl72);
FieldVal73 := TSFNode.CreateUndefined(nil, False, 'output');
FieldDecl73 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl73.FieldOrEvent := FieldVal73;
FieldVal73.ParentInterfaceDeclaration := FieldDecl73;
ProtoDeclare69.InterfaceDeclarations.Add(FieldDecl73);
FieldVal74 := TSFNode.CreateUndefined(nil, False, 'input');
FieldDecl74 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl74.FieldOrEvent := FieldVal74;
FieldVal74.ParentInterfaceDeclaration := FieldDecl74;
ProtoDeclare69.InterfaceDeclarations.Add(FieldDecl74);
Shape76 := TShapeNode.Create;
Appearance77 := TAppearanceNode.Create;
LineProperties78 := TLinePropertiesNode.Create;
LineProperties78.FieldOrEvent('linewidthScaleFactor', True).IsClauseNamesAdd('linewidthScaleFactor');
Appearance77.FdLineProperties.Value := LineProperties78;
Material79 := TMaterialNode.Create;
Material79.DiffuseColor := Vector3(0, 0, 0);
Material79.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('lineColor');
Appearance77.Material := Material79;
Shape76.Appearance := Appearance77;
LineSet80 := TLineSetNode.Create;
LineSet80.X3DName := 'Geometry_1';
LineSet80.SetVertexCount([2]);
Coordinate81 := TCoordinateNode.Create;
Coordinate81.SetPoint([Vector3(-1, 0, 0), Vector3(1, 0, 0)]);
end;

procedure InitConnectorsPart5;
begin
LineSet80.Coord := Coordinate81;
AddLinePickGeometry(ProtoBody75, LineSet80);
Shape76.Geometry := LineSet80;
ProtoDeclare69.Node.FdChildren.Add(Shape76);
Script82 := TScriptNode.Create;
Script82.X3DName := 'Route';
Script82.DirectOutput := True;
FieldVal83 := TSFVec3f.CreateEvent(Script82, 'set_translation', True);
Script82.AddCustomFieldOrEvent(FieldVal83);
FieldVal84 := TSFInt32.Create(Script82, False, 'routeDimension', 21);
Script82.AddCustomFieldOrEvent(FieldVal84);
FieldVal85 := TSFNode.CreateUndefined(Script82, False, 'output');
Script82.AddCustomFieldOrEvent(FieldVal85);
FieldVal86 := TSFNode.CreateUndefined(Script82, False, 'input');
Script82.AddCustomFieldOrEvent(FieldVal86);
FieldVal87 := TSFNode.CreateUndefined(Script82, False, 'geometry');
Script82.AddCustomFieldOrEvent(FieldVal87);
FieldVal87.Value := LineSet80;
FieldVal89 := TSFNode.CreateUndefined(Script82, False, 'self');
Script82.AddCustomFieldOrEvent(FieldVal89);
FieldVal89.WeakLink := True;
FieldVal89.Value := Script82;
Script82.FieldOrEvent('output', True).IsClauseNamesAdd('output');
Script82.FieldOrEvent('input', True).IsClauseNamesAdd('input');
Script82.SetUrl(['compiled:' + LineEnding +
  'initialize=Script82_initialize' + LineEnding +
  'set_translation=Script82_set_translation']);
ProtoDeclare69.Node.FdChildren.Add(Script82);
X3D0.AddPrototype(ProtoDeclare69);
NavigationInfo91 := TNavigationInfoNode.Create;
NavigationInfo91.SetType(['FLY', 'ANY']);
Group9.FdChildren.Add(NavigationInfo91);
Background92 := TBackgroundNode.Create;
Background92.SetSkyColor([Vector3(0.2, 0.2, 0.2)]);
Group9.FdChildren.Add(Background92);
OrthoViewpoint93 := TOrthoViewpointNode.Create;
OrthoViewpoint93.Description := 'OthoViewpoint';
OrthoViewpoint93.Position := Vector3(-3.13496, -4.19776, 10);
OrthoViewpoint93.CenterOfRotation := Vector3(-3.13496, -4.19776, 0);
OrthoViewpoint93.SetFieldOfView([0, 0, 10, 10]);
Group9.FdChildren.Add(OrthoViewpoint93);
Viewpoint94 := TViewpointNode.Create;
end;

procedure InitConnectorsPart6;
begin
Viewpoint94.Description := 'Viewpoint';
Group9.FdChildren.Add(Viewpoint94);
Transform95 := TTransformNode.Create;
Transform95.X3DName := 'Connectors';
ProtoInstance96 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
ProtoInstance98 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance98.X3DName := 'N1';
if (ProtoInstance98 <> nil) and (ProtoInstance98.Field('translation') <> nil) then (ProtoInstance98.Field('translation') as TSFVec3f).Value := Vector3(-3.98323, 2.88948, 0);
ProtoInstance98Inst := nil;
if ProtoInstance98 <> nil then
  try
    ProtoInstance98Inst := ProtoInstance98.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance98);
      ProtoInstance98Inst := nil;
    end;
  end;
if (ProtoInstance98Inst <> nil) and (ProtoInstance96 <> nil) and (ProtoInstance96.Field('output') <> nil) then (ProtoInstance96.Field('output') as TSFNode).Value := ProtoInstance98Inst;
ProtoInstance101 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance101.X3DName := 'N2';
if (ProtoInstance101 <> nil) and (ProtoInstance101.Field('translation') <> nil) then (ProtoInstance101.Field('translation') as TSFVec3f).Value := Vector3(-0.0890862, 2.96049, 0);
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
if (ProtoInstance101Inst <> nil) and (ProtoInstance96 <> nil) and (ProtoInstance96.Field('input') <> nil) then (ProtoInstance96.Field('input') as TSFNode).Value := ProtoInstance101Inst;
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
if ProtoInstance96Inst <> nil then Transform95.FdChildren.Add(ProtoInstance96Inst);
ProtoInstance103 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance98Inst <> nil) and (ProtoInstance103 <> nil) and (ProtoInstance103.Field('output') <> nil) then (ProtoInstance103.Field('output') as TSFNode).Value := ProtoInstance98Inst;
ProtoInstance107 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance107.X3DName := 'N3';
if (ProtoInstance107 <> nil) and (ProtoInstance107.Field('translation') <> nil) then (ProtoInstance107.Field('translation') as TSFVec3f).Value := Vector3(-0.104169, 1.16371, 0);
ProtoInstance107Inst := nil;
if ProtoInstance107 <> nil then
  try
    ProtoInstance107Inst := ProtoInstance107.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance107);
      ProtoInstance107Inst := nil;
    end;
  end;
if (ProtoInstance107Inst <> nil) and (ProtoInstance103 <> nil) and (ProtoInstance103.Field('input') <> nil) then (ProtoInstance103.Field('input') as TSFNode).Value := ProtoInstance107Inst;
ProtoInstance103Inst := nil;
if ProtoInstance103 <> nil then
  try
    ProtoInstance103Inst := ProtoInstance103.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance103);
      ProtoInstance103Inst := nil;
    end;
  end;
if ProtoInstance103Inst <> nil then Transform95.FdChildren.Add(ProtoInstance103Inst);
ProtoInstance109 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance98Inst <> nil) and (ProtoInstance109 <> nil) and (ProtoInstance109.Field('output') <> nil) then (ProtoInstance109.Field('output') as TSFNode).Value := ProtoInstance98Inst;
ProtoInstance113 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance113.X3DName := 'N4';
if (ProtoInstance113 <> nil) and (ProtoInstance113.Field('translation') <> nil) then (ProtoInstance113.Field('translation') as TSFVec3f).Value := Vector3(-0.0998688, -0.40172, 0);
ProtoInstance113Inst := nil;
if ProtoInstance113 <> nil then
  try
    ProtoInstance113Inst := ProtoInstance113.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance113);
      ProtoInstance113Inst := nil;
    end;
  end;
if (ProtoInstance113Inst <> nil) and (ProtoInstance109 <> nil) and (ProtoInstance109.Field('input') <> nil) then (ProtoInstance109.Field('input') as TSFNode).Value := ProtoInstance113Inst;
ProtoInstance109Inst := nil;
if ProtoInstance109 <> nil then
  try
    ProtoInstance109Inst := ProtoInstance109.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance109);
      ProtoInstance109Inst := nil;
    end;
  end;
if ProtoInstance109Inst <> nil then Transform95.FdChildren.Add(ProtoInstance109Inst);
ProtoInstance115 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance98Inst <> nil) and (ProtoInstance115 <> nil) and (ProtoInstance115.Field('output') <> nil) then (ProtoInstance115.Field('output') as TSFNode).Value := ProtoInstance98Inst;
ProtoInstance119 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance119.X3DName := 'N5';
if (ProtoInstance119 <> nil) and (ProtoInstance119.Field('translation') <> nil) then (ProtoInstance119.Field('translation') as TSFVec3f).Value := Vector3(-0.0998687, -2.14742, 0);
end;

procedure InitConnectorsPart7;
begin
ProtoInstance119Inst := nil;
if ProtoInstance119 <> nil then
  try
    ProtoInstance119Inst := ProtoInstance119.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance119);
      ProtoInstance119Inst := nil;
    end;
  end;
if (ProtoInstance119Inst <> nil) and (ProtoInstance115 <> nil) and (ProtoInstance115.Field('input') <> nil) then (ProtoInstance115.Field('input') as TSFNode).Value := ProtoInstance119Inst;
ProtoInstance115Inst := nil;
if ProtoInstance115 <> nil then
  try
    ProtoInstance115Inst := ProtoInstance115.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance115);
      ProtoInstance115Inst := nil;
    end;
  end;
if ProtoInstance115Inst <> nil then Transform95.FdChildren.Add(ProtoInstance115Inst);
ProtoInstance121 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance101Inst <> nil) and (ProtoInstance121 <> nil) and (ProtoInstance121.Field('output') <> nil) then (ProtoInstance121.Field('output') as TSFNode).Value := ProtoInstance101Inst;
ProtoInstance125 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance125.X3DName := 'N6';
if (ProtoInstance125 <> nil) and (ProtoInstance125.Field('translation') <> nil) then (ProtoInstance125.Field('translation') as TSFVec3f).Value := Vector3(3.55694, 2.4116, 0);
ProtoInstance125Inst := nil;
if ProtoInstance125 <> nil then
  try
    ProtoInstance125Inst := ProtoInstance125.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance125);
      ProtoInstance125Inst := nil;
    end;
  end;
if (ProtoInstance125Inst <> nil) and (ProtoInstance121 <> nil) and (ProtoInstance121.Field('input') <> nil) then (ProtoInstance121.Field('input') as TSFNode).Value := ProtoInstance125Inst;
ProtoInstance121Inst := nil;
if ProtoInstance121 <> nil then
  try
    ProtoInstance121Inst := ProtoInstance121.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance121);
      ProtoInstance121Inst := nil;
    end;
  end;
if ProtoInstance121Inst <> nil then Transform95.FdChildren.Add(ProtoInstance121Inst);
ProtoInstance127 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance107Inst <> nil) and (ProtoInstance127 <> nil) and (ProtoInstance127.Field('output') <> nil) then (ProtoInstance127.Field('output') as TSFNode).Value := ProtoInstance107Inst;
if (ProtoInstance125Inst <> nil) and (ProtoInstance127 <> nil) and (ProtoInstance127.Field('input') <> nil) then (ProtoInstance127.Field('input') as TSFNode).Value := ProtoInstance125Inst;
ProtoInstance127Inst := nil;
if ProtoInstance127 <> nil then
  try
    ProtoInstance127Inst := ProtoInstance127.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance127);
      ProtoInstance127Inst := nil;
    end;
  end;
if ProtoInstance127Inst <> nil then Transform95.FdChildren.Add(ProtoInstance127Inst);
ProtoInstance132 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance113Inst <> nil) and (ProtoInstance132 <> nil) and (ProtoInstance132.Field('output') <> nil) then (ProtoInstance132.Field('output') as TSFNode).Value := ProtoInstance113Inst;
ProtoInstance136 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance136.X3DName := 'N7';
if (ProtoInstance136 <> nil) and (ProtoInstance136.Field('translation') <> nil) then (ProtoInstance136.Field('translation') as TSFVec3f).Value := Vector3(3.75106, -0.0794556, 0);
ProtoInstance136Inst := nil;
if ProtoInstance136 <> nil then
  try
    ProtoInstance136Inst := ProtoInstance136.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance136);
      ProtoInstance136Inst := nil;
    end;
  end;
if (ProtoInstance136Inst <> nil) and (ProtoInstance132 <> nil) and (ProtoInstance132.Field('input') <> nil) then (ProtoInstance132.Field('input') as TSFNode).Value := ProtoInstance136Inst;
ProtoInstance132Inst := nil;
if ProtoInstance132 <> nil then
  try
    ProtoInstance132Inst := ProtoInstance132.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance132);
      ProtoInstance132Inst := nil;
    end;
  end;
if ProtoInstance132Inst <> nil then Transform95.FdChildren.Add(ProtoInstance132Inst);
ProtoInstance138 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance119Inst <> nil) and (ProtoInstance138 <> nil) and (ProtoInstance138.Field('output') <> nil) then (ProtoInstance138.Field('output') as TSFNode).Value := ProtoInstance119Inst;
if (ProtoInstance136Inst <> nil) and (ProtoInstance138 <> nil) and (ProtoInstance138.Field('input') <> nil) then (ProtoInstance138.Field('input') as TSFNode).Value := ProtoInstance136Inst;
ProtoInstance138Inst := nil;
if ProtoInstance138 <> nil then
  try
    ProtoInstance138Inst := ProtoInstance138.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance138);
      ProtoInstance138Inst := nil;
    end;
  end;
if ProtoInstance138Inst <> nil then Transform95.FdChildren.Add(ProtoInstance138Inst);
ProtoInstance143 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance125Inst <> nil) and (ProtoInstance143 <> nil) and (ProtoInstance143.Field('output') <> nil) then (ProtoInstance143.Field('output') as TSFNode).Value := ProtoInstance125Inst;
ProtoInstance147 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare40);
ProtoInstance147.X3DName := 'N8';
if (ProtoInstance147 <> nil) and (ProtoInstance147.Field('translation') <> nil) then (ProtoInstance147.Field('translation') as TSFVec3f).Value := Vector3(7.68077, 1.21228, 0);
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
if (ProtoInstance147Inst <> nil) and (ProtoInstance143 <> nil) and (ProtoInstance143.Field('input') <> nil) then (ProtoInstance143.Field('input') as TSFNode).Value := ProtoInstance147Inst;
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
end;

procedure InitConnectorsPart8;
begin
if ProtoInstance143Inst <> nil then Transform95.FdChildren.Add(ProtoInstance143Inst);
ProtoInstance149 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare69);
if (ProtoInstance136Inst <> nil) and (ProtoInstance149 <> nil) and (ProtoInstance149.Field('output') <> nil) then (ProtoInstance149.Field('output') as TSFNode).Value := ProtoInstance136Inst;
if (ProtoInstance147Inst <> nil) and (ProtoInstance149 <> nil) and (ProtoInstance149.Field('input') <> nil) then (ProtoInstance149.Field('input') as TSFNode).Value := ProtoInstance147Inst;
ProtoInstance149Inst := nil;
if ProtoInstance149 <> nil then
  try
    ProtoInstance149Inst := ProtoInstance149.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance149);
      ProtoInstance149Inst := nil;
    end;
  end;
if ProtoInstance149Inst <> nil then Transform95.FdChildren.Add(ProtoInstance149Inst);
if ProtoInstance98Inst <> nil then Transform95.FdChildren.Add(ProtoInstance98Inst);
if ProtoInstance101Inst <> nil then Transform95.FdChildren.Add(ProtoInstance101Inst);
if ProtoInstance107Inst <> nil then Transform95.FdChildren.Add(ProtoInstance107Inst);
if ProtoInstance113Inst <> nil then Transform95.FdChildren.Add(ProtoInstance113Inst);
if ProtoInstance119Inst <> nil then Transform95.FdChildren.Add(ProtoInstance119Inst);
if ProtoInstance125Inst <> nil then Transform95.FdChildren.Add(ProtoInstance125Inst);
if ProtoInstance136Inst <> nil then Transform95.FdChildren.Add(ProtoInstance136Inst);
if ProtoInstance147Inst <> nil then Transform95.FdChildren.Add(ProtoInstance147Inst);
Group9.FdChildren.Add(Transform95);
X3D0.AddChildren([Group9]);
end;

function CreateConnectors: TX3DRootNode;
var
  Binder: TConnectorsScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
    FreeAndNil(CompiledScript18List[_i]);
  SetLength(CompiledScript18List, 0);
  for _i := 0 to High(CompiledScript62List) do
    FreeAndNil(CompiledScript62List[_i]);
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript82List) do
    FreeAndNil(CompiledScript82List[_i]);
  SetLength(CompiledScript82List, 0);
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
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript18List) do
  begin
    CompiledScript18List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript18List[_i].Initialized) then
      CompiledScript18List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript62List[_i].Initialized) then
      CompiledScript62List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript82List) do
  begin
    CompiledScript82List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript82List[_i].Initialized) then
      CompiledScript82List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachConnectorsScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
  begin
    CompiledScript18List[_i].Detach;
    FreeAndNil(CompiledScript18List[_i]);
  end;
  SetLength(CompiledScript18List, 0);
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].Detach;
    FreeAndNil(CompiledScript62List[_i]);
  end;
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript82List) do
  begin
    CompiledScript82List[_i].Detach;
    FreeAndNil(CompiledScript82List[_i]);
  end;
  SetLength(CompiledScript82List, 0);
end;

procedure UpdateConnectorsScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
    CompiledScript18List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript62List) do
    CompiledScript62List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript82List) do
    CompiledScript82List[_i].Update(SecondsPassed);
end;

function HandleKeyConnectorsScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript18List) > 0 do
  begin
    FreeAndNil(CompiledScript18List[High(CompiledScript18List)]);
    SetLength(CompiledScript18List, Length(CompiledScript18List) - 1);
  end;
  while Length(CompiledScript62List) > 0 do
  begin
    FreeAndNil(CompiledScript62List[High(CompiledScript62List)]);
    SetLength(CompiledScript62List, Length(CompiledScript62List) - 1);
  end;
  while Length(CompiledScript82List) > 0 do
  begin
    FreeAndNil(CompiledScript82List[High(CompiledScript82List)]);
    SetLength(CompiledScript82List, Length(CompiledScript82List) - 1);
  end;
end.
