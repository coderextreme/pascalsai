unit forcenode;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createforcenode: TX3DRootNode;
procedure RegisterforcenodeScripts(const Scene: TCastleSceneCore);
procedure DetachforcenodeScripts;
procedure UpdateforcenodeScripts(const SecondsPassed: Single);
function HandleKeyforcenodeScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript27Script_JsTimerKind = (TScript27Script_tkSayLater, TScript27Script_tkDelayedBeep, TScript27Script_tkGeneric);
  TScript27Script_JsTimer = record
    Id: Integer;
    Kind: TScript27Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript27Script_JsTimerArray = array of TScript27Script_JsTimer;
  TScript27Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript27Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript27Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript27Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript27Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript27Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript27Script_MFVec3Array = array of TVector3;
  TScript27Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    FFlushing_translation: Boolean;
    Fold: TVector3;
    FField_old: TSFVec3f;
    FBack_old: TSFVec3f;
    FDirty_old: Boolean;
    FFlushing_old: Boolean;
    FkeyValue: TScript27Script_MFVec3Array;
    FEvent_keyValue: TX3DEvent;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FMasterGain: Single;
    FTimers: TScript27Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript27Script_JsBeepEvent;
    FOnSpeak: TScript27Script_JsSpeechEvent;
    FOnStopSpeech: TScript27Script_JsStopSpeechEvent;
    FOnSaveText: TScript27Script_JsSaveTextEvent;
    FOnApplyImport: TScript27Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript27Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AEvent_keyValue: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript27Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript27Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript27Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript27Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript27Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript27Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_cycle(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript47Script_JsTimerKind = (TScript47Script_tkSayLater, TScript47Script_tkDelayedBeep, TScript47Script_tkGeneric);
  TScript47Script_JsTimer = record
    Id: Integer;
    Kind: TScript47Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript47Script_JsTimerArray = array of TScript47Script_JsTimer;
  TScript47Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript47Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript47Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript47Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript47Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript47Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript47Script_MFVec3Array = array of TVector3;
  TScript47Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fspine: TScript47Script_MFVec3Array;
    FField_spine: TMFVec3f;
    FBack_spine: TMFVec3f;
    FDirty_spine: Boolean;
    FFlushing_spine: Boolean;
    FendA: TVector3;
    FField_endA: TSFVec3f;
    FBack_endA: TSFVec3f;
    FDirty_endA: Boolean;
    FFlushing_endA: Boolean;
    FendB: TVector3;
    FField_endB: TSFVec3f;
    FBack_endB: TSFVec3f;
    FDirty_endB: Boolean;
    FFlushing_endB: Boolean;
    FLastTime_set_endA: TX3DTime;
    FLastTime_set_endB: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript47Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript47Script_JsBeepEvent;
    FOnSpeak: TScript47Script_JsSpeechEvent;
    FOnStopSpeech: TScript47Script_JsStopSpeechEvent;
    FOnSaveText: TScript47Script_JsSaveTextEvent;
    FOnApplyImport: TScript47Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript47Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_spine: TMFVec3f = nil; const AField_endA: TSFVec3f = nil; const AField_endB: TSFVec3f = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript47Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript47Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript47Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript47Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript47Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript47Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_endA(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_endA(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_endB(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_endB(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TScript65Script_JsTimerKind = (TScript65Script_tkSayLater, TScript65Script_tkDelayedBeep, TScript65Script_tkGeneric);
  TScript65Script_JsTimer = record
    Id: Integer;
    Kind: TScript65Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript65Script_JsTimerArray = array of TScript65Script_JsTimer;
  TScript65Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript65Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript65Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript65Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript65Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript65Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript65Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcounter: Int32;
    FField_counter: TSFInt32;
    FBack_counter: TSFInt32;
    FDirty_counter: Boolean;
    FFlushing_counter: Boolean;
    Fnode_changed: TX3DNode;
    FEvent_node_changed: TX3DEvent;
    FBack_node_changed: TSFNode;
    FDirty_node_changed: Boolean;
    FMasterGain: Single;
    FTimers: TScript65Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript65Script_JsBeepEvent;
    FOnSpeak: TScript65Script_JsSpeechEvent;
    FOnStopSpeech: TScript65Script_JsStopSpeechEvent;
    FOnSaveText: TScript65Script_JsSaveTextEvent;
    FOnApplyImport: TScript65Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript65Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_counter: TSFInt32 = nil; const AEvent_node_changed: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript65Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript65Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript65Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript65Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript65Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript65Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Add_node(Value: TX3DField; const Time: TX3DTime);
  end;

  TforcenodeScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

  TforcenodeExtrusionHelper = class
  public
    procedure BindNode(Node: TX3DNode);
    procedure SpineReceive(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

var
  X3D0: TX3DRootNode;
  Group9: TGroupNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFVec3f;
  Group14: TGroupNode;
  Transform15: TTransformNode;
  Shape16: TShapeNode;
  Sphere17: TSphereNode;
  Appearance18: TAppearanceNode;
  Material19: TMaterialNode;
  Transform20: TTransformNode;
  Shape21: TShapeNode;
  Text22: TTextNode;
  FontStyle23: TFontStyleNode;
  Appearance24: TAppearanceNode;
  Material25: TMaterialNode;
  PositionInterpolator26: TPositionInterpolatorNode;
  Script27: TScriptNode;
  FieldVal28: TSFVec3f;
  FieldVal29: TSFVec3f;
  FieldVal30: TX3DEvent;
  FieldVal31: TX3DEvent;
  CompiledScript27List: array of TScript27Script;
  TimeSensor32: TTimeSensorNode;
  ProtoDeclare37: TX3DPrototype;
  FieldDecl39: TX3DInterfaceDeclaration;
  FieldVal39: TSFVec3f;
  FieldDecl40: TX3DInterfaceDeclaration;
  FieldVal40: TSFVec3f;
  Group42: TGroupNode;
  Shape43: TShapeNode;
  Extrusion44: TExtrusionNode;
  Appearance45: TAppearanceNode;
  Material46: TMaterialNode;
  Script47: TScriptNode;
  FieldVal48: TMFVec3f;
  FieldVal49: TSFVec3f;
  FieldVal50: TSFVec3f;
  CompiledScript47List: array of TScript47Script;
  Transform52: TTransformNode;
  PlaneSensor53: TPlaneSensorNode;
  ProtoInstance54: TX3DPrototypeNode;
  ProtoInstance54Inst: TX3DNode;
  ProtoInstance56: TX3DPrototypeNode;
  ProtoInstance56Inst: TX3DNode;
  ProtoInstance58: TX3DPrototypeNode;
  ProtoInstance58Inst: TX3DNode;
  ProtoInstance60: TX3DPrototypeNode;
  ProtoInstance60Inst: TX3DNode;
  ProtoInstance62: TX3DPrototypeNode;
  ProtoInstance62Inst: TX3DNode;
  ProtoInstance63: TX3DPrototypeNode;
  ProtoInstance63Inst: TX3DNode;
  ProtoInstance64: TX3DPrototypeNode;
  ProtoInstance64Inst: TX3DNode;
  Script65: TScriptNode;
  FieldVal66: TSFInt32;
  FieldVal67: TX3DEvent;
  FieldVal68: TX3DEvent;
  CompiledScript65List: array of TScript65Script;
  CompiledforcenodeExtrusionHelper: TforcenodeExtrusionHelper;

constructor TScript27Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AEvent_keyValue: TX3DEvent = nil);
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
  Fold := Vector3(0, 0, 0);
  FField_old := nil;
  FBack_old := TSFVec3f.Create(nil, False, 'old', Vector3(0, 0, 0));
  FDirty_old := False;
  FFlushing_old := False;
  FkeyValue := nil;
  FEvent_keyValue := nil;
  FBack_keyValue := TMFVec3f.CreateUndefined(nil, False, 'keyValue');
  FDirty_keyValue := False;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
  FEvent_keyValue := AEvent_keyValue;
end;

class function TScript27Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript27Script;
begin
  Result := TScript27Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.AnyEvent('keyValue'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript27Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_old);
  FreeAndNil(FBack_keyValue);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript27Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript27Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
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
  if FDirty_old then
  begin
    FDirty_old := False;
    if FField_old <> nil then
    begin
      FField_old.Value := Fold;
      FBack_old.Value := Fold;
      FFlushing_old := True;
      try
        if (FField_old.ParentNode is TX3DNode) and (TX3DNode(FField_old.ParentNode).Scene <> nil) then
          FField_old.EventOut.Send(FBack_old, TX3DNode(FField_old.ParentNode).Scene.NextEventTime)
        else
          FField_old.EventOut.Send(FBack_old, Time);
      finally
        FFlushing_old := False;
      end;
    end;
  end;
  if FDirty_keyValue then
  begin
    FDirty_keyValue := False;
    if FEvent_keyValue <> nil then
    begin
      FBack_keyValue.Items.Clear;
      for _i := 0 to High(FkeyValue) do FBack_keyValue.Items.Add(FkeyValue[_i]);
      FEvent_keyValue.Send(FBack_keyValue, Time);
    end;
  end;
end;

function TScript27Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript27Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript27Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript27Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript27Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript27Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript27Script.JsSpeechCancel;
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

function TScript27Script.JsSetTimeout(const AKind: TScript27Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript27Script.JsClearTimeout(const AId: Integer);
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

function TScript27Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript27Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript27Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript27Script.Consume(const E: String);
begin
end;

procedure TScript27Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript27Script_JsTimer;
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
      TScript27Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript27Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript27Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_cycle', {$ifdef FPC}@{$endif}Set_cycle);
end;

procedure TScript27Script.Set_cycle(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript27Script_MFVec3Array;
begin
  Fold := Ftranslation;
  FDirty_old := True;
  Ftranslation := Vector3(Random * 100 - 50, Random * 100 - 50, Random * 100 - 50);
  FDirty_translation := True;
  SetLength(_mf0, 2);
  _mf0[0] := Fold;
  _mf0[1] := Ftranslation;
  FkeyValue := _mf0;
  FDirty_keyValue := True;
  FlushOutputs(Time);
end;

constructor TScript47Script.Create(const AHandlerPrefix: String; const AField_spine: TMFVec3f = nil; const AField_endA: TSFVec3f = nil; const AField_endB: TSFVec3f = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fspine := nil;
  FField_spine := nil;
  FBack_spine := TMFVec3f.CreateUndefined(nil, False, 'spine');
  FDirty_spine := False;
  FFlushing_spine := False;
  FendA := Vector3(0, 0, 0);
  FField_endA := nil;
  FBack_endA := TSFVec3f.Create(nil, False, 'endA', Vector3(0, 0, 0));
  FDirty_endA := False;
  FFlushing_endA := False;
  FendB := Vector3(0, 0, 0);
  FField_endB := nil;
  FBack_endB := TSFVec3f.Create(nil, False, 'endB', Vector3(0, 0, 0));
  FDirty_endB := False;
  FFlushing_endB := False;
  FLastTime_set_endA := TX3DTime.Oldest;
  FLastTime_set_endB := TX3DTime.Oldest;
  FField_spine := AField_spine;
  if AField_spine <> nil then
  begin
    SetLength(Fspine, AField_spine.Items.Count);
    for _i := 0 to AField_spine.Items.Count - 1 do
      Fspine[_i] := AField_spine.Items[_i];
  end;
  FField_endA := AField_endA;
  if AField_endA <> nil then FendA := AField_endA.Value;
  FField_endB := AField_endB;
  if AField_endB <> nil then FendB := AField_endB.Value;
  if FField_endA <> nil then
    FField_endA.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_endA);
  if FField_endB <> nil then
    FField_endB.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_endB);
end;

class function TScript47Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript47Script;
begin
  Result := TScript47Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('spine') as TMFVec3f, AScriptNode.FieldOrEvent('endA') as TSFVec3f, AScriptNode.FieldOrEvent('endB') as TSFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript47Script.Destroy;
begin
  FreeAndNil(FBack_spine);
  FreeAndNil(FBack_endA);
  FreeAndNil(FBack_endB);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript47Script.Detach;
begin
  FScriptNode := nil;
  if FField_endA <> nil then
  begin
    FField_endA.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_endA);
    FField_endA := nil;
  end;
  if FField_endB <> nil then
  begin
    FField_endB.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_endB);
    FField_endB := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript47Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_spine then
  begin
    FDirty_spine := False;
    if FField_spine <> nil then
    begin
      FField_spine.Items.Clear;
      FBack_spine.Items.Clear;
      for _i := 0 to High(Fspine) do
      begin
        FField_spine.Items.Add(Fspine[_i]);
        FBack_spine.Items.Add(Fspine[_i]);
      end;
      FFlushing_spine := True;
      try
        if (FField_spine.ParentNode is TX3DNode) and (TX3DNode(FField_spine.ParentNode).Scene <> nil) then
          FField_spine.EventOut.Send(FBack_spine, TX3DNode(FField_spine.ParentNode).Scene.NextEventTime)
        else
          FField_spine.EventOut.Send(FBack_spine, Time);
      finally
        FFlushing_spine := False;
      end;
    end;
  end;
  if FDirty_endA then
  begin
    FDirty_endA := False;
    if FField_endA <> nil then
    begin
      FField_endA.Value := FendA;
      FBack_endA.Value := FendA;
      FFlushing_endA := True;
      try
        if (FField_endA.ParentNode is TX3DNode) and (TX3DNode(FField_endA.ParentNode).Scene <> nil) then
          FField_endA.EventOut.Send(FBack_endA, TX3DNode(FField_endA.ParentNode).Scene.NextEventTime)
        else
          FField_endA.EventOut.Send(FBack_endA, Time);
      finally
        FFlushing_endA := False;
      end;
    end;
  end;
  if FDirty_endB then
  begin
    FDirty_endB := False;
    if FField_endB <> nil then
    begin
      FField_endB.Value := FendB;
      FBack_endB.Value := FendB;
      FFlushing_endB := True;
      try
        if (FField_endB.ParentNode is TX3DNode) and (TX3DNode(FField_endB.ParentNode).Scene <> nil) then
          FField_endB.EventOut.Send(FBack_endB, TX3DNode(FField_endB.ParentNode).Scene.NextEventTime)
        else
          FField_endB.EventOut.Send(FBack_endB, Time);
      finally
        FFlushing_endB := False;
      end;
    end;
  end;
end;

function TScript47Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript47Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript47Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript47Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript47Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript47Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript47Script.JsSpeechCancel;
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

function TScript47Script.JsSetTimeout(const AKind: TScript47Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript47Script.JsClearTimeout(const AId: Integer);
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

function TScript47Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript47Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript47Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript47Script.Consume(const E: String);
begin
end;

procedure TScript47Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript47Script_JsTimer;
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
      TScript47Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript47Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript47Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endA', {$ifdef FPC}@{$endif}Set_endA);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'endA', {$ifdef FPC}@{$endif}Set_endA);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endB', {$ifdef FPC}@{$endif}Set_endB);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'endB', {$ifdef FPC}@{$endif}Set_endB);
end;

procedure TScript47Script.OnNotif_set_endA(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_endA(Value, Time);
end;

procedure TScript47Script.Set_endA(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript47Script_MFVec3Array;
begin
  if FFlushing_endA then Exit;
  if (Time.Seconds = FLastTime_set_endA.Seconds) and (Time.PlusTicks = FLastTime_set_endA.PlusTicks) then Exit;
  FLastTime_set_endA := Time;
  if not (Value is TSFVec3f) then Exit;
  SetLength(_mf0, 2);
  _mf0[0] := (TSFVec3f(Value)).Value;
  _mf0[1] := Fspine[1];
  Fspine := _mf0;
  FDirty_spine := True;
  FlushOutputs(Time);
end;

procedure TScript47Script.OnNotif_set_endB(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_endB(Value, Time);
end;

procedure TScript47Script.Set_endB(Value: TX3DField; const Time: TX3DTime);
var
  _mf1: TScript47Script_MFVec3Array;
begin
  if FFlushing_endB then Exit;
  if (Time.Seconds = FLastTime_set_endB.Seconds) and (Time.PlusTicks = FLastTime_set_endB.PlusTicks) then Exit;
  FLastTime_set_endB := Time;
  if not (Value is TSFVec3f) then Exit;
  SetLength(_mf1, 2);
  _mf1[0] := Fspine[0];
  _mf1[1] := (TSFVec3f(Value)).Value;
  Fspine := _mf1;
  FDirty_spine := True;
  FlushOutputs(Time);
end;

constructor TScript65Script.Create(const AHandlerPrefix: String; const AField_counter: TSFInt32 = nil; const AEvent_node_changed: TX3DEvent = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fcounter := 0;
  FField_counter := nil;
  FBack_counter := TSFInt32.Create(nil, False, 'counter', 0);
  FDirty_counter := False;
  FFlushing_counter := False;
  Fnode_changed := nil;
  FEvent_node_changed := nil;
  FBack_node_changed := TSFNode.CreateUndefined(nil, False, 'node_changed');
  FDirty_node_changed := False;
  FField_counter := AField_counter;
  if AField_counter <> nil then Fcounter := AField_counter.Value;
  FEvent_node_changed := AEvent_node_changed;
end;

class function TScript65Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript65Script;
begin
  Result := TScript65Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('counter') as TSFInt32, AScriptNode.AnyEvent('node_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript65Script.Destroy;
begin
  FreeAndNil(FBack_counter);
  FreeAndNil(FBack_node_changed);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript65Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript65Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_counter then
  begin
    FDirty_counter := False;
    if FField_counter <> nil then
    begin
      FField_counter.Value := Fcounter;
      FBack_counter.Value := Fcounter;
      FFlushing_counter := True;
      try
        if (FField_counter.ParentNode is TX3DNode) and (TX3DNode(FField_counter.ParentNode).Scene <> nil) then
          FField_counter.EventOut.Send(FBack_counter, TX3DNode(FField_counter.ParentNode).Scene.NextEventTime)
        else
          FField_counter.EventOut.Send(FBack_counter, Time);
      finally
        FFlushing_counter := False;
      end;
    end;
  end;
  if FDirty_node_changed then
  begin
    FDirty_node_changed := False;
    if FEvent_node_changed <> nil then
    begin
      FBack_node_changed.Value := Fnode_changed;
      FEvent_node_changed.Send(FBack_node_changed, Time);
    end;
  end;
end;

function TScript65Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript65Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript65Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript65Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript65Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript65Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript65Script.JsSpeechCancel;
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

function TScript65Script.JsSetTimeout(const AKind: TScript65Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript65Script.JsClearTimeout(const AId: Integer);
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

function TScript65Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript65Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript65Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript65Script.Consume(const E: String);
begin
end;

procedure TScript65Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript65Script_JsTimer;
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
      TScript65Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript65Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript65Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'add_node', {$ifdef FPC}@{$endif}Add_node);
end;

procedure TScript65Script.Add_node(Value: TX3DField; const Time: TX3DTime);
begin
  Fcounter := Fcounter;
  Fcounter := Fcounter + 1;
  FDirty_counter := True;
  FDirty_counter := True;
  { Browser/DOM statement omitted }
  FlushOutputs(Time);
end;

procedure TforcenodeScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script27_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript27List);
    Prefix := 'Script27_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_cycle=' + Prefix + 'set_cycle']);
    SetLength(CompiledScript27List, Idx + 1);
    CompiledScript27List[Idx] := TScript27Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script47_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript47List);
    Prefix := 'Script47_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_endA=' + Prefix + 'set_endA' + LineEnding +
      'endA=' + Prefix + 'endA' + LineEnding +
      'set_endB=' + Prefix + 'set_endB' + LineEnding +
      'endB=' + Prefix + 'endB']);
    SetLength(CompiledScript47List, Idx + 1);
    CompiledScript47List[Idx] := TScript47Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script65_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript65List);
    Prefix := 'Script65_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'add_node=' + Prefix + 'add_node']);
    SetLength(CompiledScript65List, Idx + 1);
    CompiledScript65List[Idx] := TScript65Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure TforcenodeExtrusionHelper.BindNode(Node: TX3DNode);
begin
  (Node as TExtrusionNode).EventSet_spine.AddNotification({$ifdef FPC}@{$endif}SpineReceive);
end;

procedure TforcenodeExtrusionHelper.SpineReceive(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
var
  Ext: TExtrusionNode;
  NewSpine: TMFVec3f;
begin
  Ext := Event.ParentNode as TExtrusionNode;
  NewSpine := Value as TMFVec3f;
  if not Ext.FdSpine.Equals(NewSpine) then
  begin
    Ext.FdSpine.AssignValue(NewSpine);
    Ext.FdSpine.Changed;
  end;
end;

procedure InitforcenodePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['creator'] := 'John W Carlson';
X3D0.Meta['created'] := 'December 13 2015';
X3D0.Meta['modified'] := 'July 14 2025';
X3D0.Meta['title'] := 'forcenode.x3d';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/force.x3d';
X3D0.Meta['description'] := 'beginnings of a force directed graph in 3D';
X3D0.Meta['generator'] := 'Vim, X3D-Edit, https://savage.nps.edu/X3D-Edit';
Group9 := TGroupNode.Create;
ProtoDeclare10 := CreateEmptyPrototype('node');
ProtoDeclare10.X3DName := 'node';
FieldVal12 := TSFVec3f.Create(nil, True, 'position', Vector3(0, 0, 0));
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
Group14 := TGroupNode.Create;
Transform15 := TTransformNode.Create;
Transform15.X3DName := 'transform';
Transform15.FieldOrEvent('translation', True).IsClauseNamesAdd('position');
Shape16 := TShapeNode.Create;
Sphere17 := TSphereNode.Create;
Shape16.Geometry := Sphere17;
Appearance18 := TAppearanceNode.Create;
Material19 := TMaterialNode.Create;
Material19.DiffuseColor := Vector3(1, 0, 0);
Appearance18.Material := Material19;
Shape16.Appearance := Appearance18;
Transform15.FdChildren.Add(Shape16);
Transform20 := TTransformNode.Create;
Transform20.Translation := Vector3(1, 0, 1);
Shape21 := TShapeNode.Create;
Text22 := TTextNode.Create;
Text22.SetText(['Node']);
FontStyle23 := TFontStyleNode.Create;
FontStyle23.Justify := fjMiddle;
FontStyle23.JustifyMinor := fjMiddle;
end;

procedure InitforcenodePart1;
begin
FontStyle23.Size := 5;
Text22.FontStyle := FontStyle23;
Shape21.Geometry := Text22;
Appearance24 := TAppearanceNode.Create;
Material25 := TMaterialNode.Create;
Material25.DiffuseColor := Vector3(0, 0, 1);
Appearance24.Material := Material25;
Shape21.Appearance := Appearance24;
Transform20.FdChildren.Add(Shape21);
Transform15.FdChildren.Add(Transform20);
Group14.FdChildren.Add(Transform15);
PositionInterpolator26 := TPositionInterpolatorNode.Create;
PositionInterpolator26.X3DName := 'NodePosition';
PositionInterpolator26.SetKey([0, 1]);
PositionInterpolator26.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Group14.FdChildren.Add(PositionInterpolator26);
Script27 := TScriptNode.Create;
Script27.X3DName := 'MoveBall';
FieldVal28 := TSFVec3f.Create(Script27, True, 'translation', Vector3(50, 50, 0));
Script27.AddCustomFieldOrEvent(FieldVal28);
FieldVal29 := TSFVec3f.Create(Script27, True, 'old', Vector3(0, 0, 0));
Script27.AddCustomFieldOrEvent(FieldVal29);
FieldVal30 := TSFTime.CreateEvent(Script27, 'set_cycle', True);
Script27.AddCustomFieldOrEvent(FieldVal30);
FieldVal31 := TMFVec3f.CreateEvent(Script27, 'keyValue', False);
Script27.AddCustomFieldOrEvent(FieldVal31);
Script27.SetUrl(['compiled:' + LineEnding +
  'set_cycle=Script27_set_cycle']);
Group14.FdChildren.Add(Script27);
TimeSensor32 := TTimeSensorNode.Create;
TimeSensor32.X3DName := 'nodeClock';
TimeSensor32.CycleInterval := 3;
TimeSensor32.Loop := True;
Group14.FdChildren.Add(TimeSensor32);
{ ROUTE nodeClock.cycleTime TO MoveBall.set_cycle }
SafeAddRoute(Group14, TimeSensor32.EventCycleTime, FieldVal30);
{ ROUTE nodeClock.fraction_changed TO NodePosition.set_fraction }
SafeAddRoute(Group14, TimeSensor32.AnyEvent('fraction_changed', False), PositionInterpolator26.EventSet_fraction);
{ ROUTE MoveBall.keyValue TO NodePosition.keyValue }
SafeAddRoute(Group14, FieldVal31, PositionInterpolator26.FdKeyValue.EventIn);
{ ROUTE NodePosition.value_changed TO transform.set_translation }
end;

procedure InitforcenodePart2;
begin
SafeAddRoute(Group14, PositionInterpolator26.AnyEvent('value_changed', False), Transform15.AnyEvent('set_translation', False));
ProtoDeclare10.Node.FdChildren.Add(Group14);
X3D0.AddPrototype(ProtoDeclare10);
ProtoDeclare37 := CreateEmptyPrototype('cyl');
ProtoDeclare37.X3DName := 'cyl';
FieldVal39 := TSFVec3f.CreateUndefined(nil, True, 'set_positionA');
FieldDecl39 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl39.FieldOrEvent := FieldVal39;
FieldVal39.ParentInterfaceDeclaration := FieldDecl39;
ProtoDeclare37.InterfaceDeclarations.Add(FieldDecl39);
FieldVal40 := TSFVec3f.CreateUndefined(nil, True, 'set_positionB');
FieldDecl40 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl40.FieldOrEvent := FieldVal40;
FieldVal40.ParentInterfaceDeclaration := FieldDecl40;
ProtoDeclare37.InterfaceDeclarations.Add(FieldDecl40);
Group42 := TGroupNode.Create;
Shape43 := TShapeNode.Create;
Extrusion44 := TExtrusionNode.Create;
Extrusion44.X3DName := 'extrusion';
Extrusion44.CreaseAngle := 0.785;
Extrusion44.SetCrossSection([Vector2(1, 0), Vector2(0.92, -0.38), Vector2(0.71, -0.71), Vector2(0.38, -0.92), Vector2(0, -1), Vector2(-0.38, -0.92), Vector2(-0.71, -0.71), Vector2(-0.92, -0.38), Vector2(-1, 0), Vector2(-0.92, 0.38), Vector2(-0.71, 0.71), Vector2(-0.38, 0.92), Vector2(0, 1), Vector2(0.38, 0.92), Vector2(0.71, 0.71), Vector2(0.92, 0.38), Vector2(1, 0)]);
Extrusion44.SetSpine([Vector3(0, -50, 0), Vector3(0, 0, 0), Vector3(0, 50, 0)]);
Shape43.Geometry := Extrusion44;
Appearance45 := TAppearanceNode.Create;
Material46 := TMaterialNode.Create;
Material46.DiffuseColor := Vector3(0, 1, 0);
Appearance45.Material := Material46;
Shape43.Appearance := Appearance45;
Group42.FdChildren.Add(Shape43);
Script47 := TScriptNode.Create;
Script47.X3DName := 'MoveCylinder';
FieldVal48 := TMFVec3f.Create(Script47, True, 'spine', [Vector3(0, -50, 0), Vector3(0, 0, 0), Vector3(0, 50, 0)]);
Script47.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFVec3f.CreateUndefined(Script47, True, 'endA');
Script47.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFVec3f.CreateUndefined(Script47, True, 'endB');
Script47.AddCustomFieldOrEvent(FieldVal50);
Script47.FieldOrEvent('endA', True).IsClauseNamesAdd('set_positionA');
Script47.FieldOrEvent('endB', True).IsClauseNamesAdd('set_positionB');
Script47.SetUrl(['compiled:' + LineEnding +
  'set_endA=Script47_set_endA' + LineEnding +
  'endA=Script47_endA' + LineEnding +
  'set_endB=Script47_set_endB' + LineEnding +
  'endB=Script47_endB']);
end;

procedure InitforcenodePart3;
begin
Group42.FdChildren.Add(Script47);
{ ROUTE MoveCylinder.spine TO extrusion.set_spine }
SafeAddRoute(Group42, FieldVal48.EventOut, Extrusion44.EventSet_spine);
ProtoDeclare37.Node.FdChildren.Add(Group42);
X3D0.AddPrototype(ProtoDeclare37);
Transform52 := TTransformNode.Create;
Transform52.X3DName := 'HoldsContent';
Transform52.Scale := Vector3(0.1, 0.1, 0.1);
PlaneSensor53 := TPlaneSensorNode.Create;
PlaneSensor53.X3DName := 'clickGenerator';
PlaneSensor53.MinPosition := Vector2(-50, -50);
PlaneSensor53.MaxPosition := Vector2(50, 50);
PlaneSensor53.Description := 'click on background to add nodes, click on nodes to add links';
Transform52.FdChildren.Add(PlaneSensor53);
ProtoInstance54 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance54.X3DName := 'nodeA';
if (ProtoInstance54 <> nil) and (ProtoInstance54.Field('position') <> nil) then (ProtoInstance54.Field('position') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance54Inst := nil;
if ProtoInstance54 <> nil then
  try
    ProtoInstance54Inst := ProtoInstance54.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance54);
      ProtoInstance54Inst := nil;
    end;
  end;
if ProtoInstance54Inst <> nil then Transform52.FdChildren.Add(ProtoInstance54Inst);
ProtoInstance56 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance56.X3DName := 'nodeB';
if (ProtoInstance56 <> nil) and (ProtoInstance56.Field('position') <> nil) then (ProtoInstance56.Field('position') as TSFVec3f).Value := Vector3(50, 50, 50);
ProtoInstance56Inst := nil;
if ProtoInstance56 <> nil then
  try
    ProtoInstance56Inst := ProtoInstance56.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance56);
      ProtoInstance56Inst := nil;
    end;
  end;
if ProtoInstance56Inst <> nil then Transform52.FdChildren.Add(ProtoInstance56Inst);
ProtoInstance58 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance58.X3DName := 'nodeC';
if (ProtoInstance58 <> nil) and (ProtoInstance58.Field('position') <> nil) then (ProtoInstance58.Field('position') as TSFVec3f).Value := Vector3(-50, -50, -50);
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
if ProtoInstance58Inst <> nil then Transform52.FdChildren.Add(ProtoInstance58Inst);
ProtoInstance60 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance60.X3DName := 'nodeD';
if (ProtoInstance60 <> nil) and (ProtoInstance60.Field('position') <> nil) then (ProtoInstance60.Field('position') as TSFVec3f).Value := Vector3(50, 50, -50);
ProtoInstance60Inst := nil;
if ProtoInstance60 <> nil then
  try
    ProtoInstance60Inst := ProtoInstance60.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance60);
      ProtoInstance60Inst := nil;
    end;
  end;
if ProtoInstance60Inst <> nil then Transform52.FdChildren.Add(ProtoInstance60Inst);
ProtoInstance62 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare37);
ProtoInstance62.X3DName := 'linkA';
ProtoInstance62Inst := nil;
if ProtoInstance62 <> nil then
  try
    ProtoInstance62Inst := ProtoInstance62.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance62);
      ProtoInstance62Inst := nil;
    end;
  end;
if ProtoInstance62Inst <> nil then Transform52.FdChildren.Add(ProtoInstance62Inst);
ProtoInstance63 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare37);
ProtoInstance63.X3DName := 'linkB';
end;

procedure InitforcenodePart4;
begin
ProtoInstance63Inst := nil;
if ProtoInstance63 <> nil then
  try
    ProtoInstance63Inst := ProtoInstance63.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance63);
      ProtoInstance63Inst := nil;
    end;
  end;
if ProtoInstance63Inst <> nil then Transform52.FdChildren.Add(ProtoInstance63Inst);
ProtoInstance64 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare37);
ProtoInstance64.X3DName := 'linkC';
ProtoInstance64Inst := nil;
if ProtoInstance64 <> nil then
  try
    ProtoInstance64Inst := ProtoInstance64.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance64);
      ProtoInstance64Inst := nil;
    end;
  end;
if ProtoInstance64Inst <> nil then Transform52.FdChildren.Add(ProtoInstance64Inst);
Group9.FdChildren.Add(Transform52);
Script65 := TScriptNode.Create;
Script65.X3DName := 'clickHandler';
FieldVal66 := TSFInt32.Create(Script65, True, 'counter', 0);
Script65.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TSFNode.CreateEvent(Script65, 'node_changed', False);
Script65.AddCustomFieldOrEvent(FieldVal67);
FieldVal68 := TSFBool.CreateEvent(Script65, 'add_node', True);
Script65.AddCustomFieldOrEvent(FieldVal68);
{ <field name="ModifiableNode" type="SFNode" accessType="inputOutput"> }
{ <Transform USE="HoldsContent"/> }
{ </field> }
Script65.SetUrl(['compiled:' + LineEnding +
  'add_node=Script65_add_node']);
Group9.FdChildren.Add(Script65);
{ ROUTE clickGenerator.isActive TO clickHandler.add_node }
SafeAddRoute(Group9, PlaneSensor53.EventIsActive, FieldVal68);
{ ROUTE nodeA.position TO linkA.set_positionA }
if (ProtoInstance54 <> nil) and (ProtoInstance62 <> nil) then SafeAddRoute(Group9, ProtoInstance54.FieldOrEvent('position'), ProtoInstance62.FieldOrEvent('set_positionA'));
{ ROUTE nodeB.position TO linkA.set_positionB }
if (ProtoInstance56 <> nil) and (ProtoInstance62 <> nil) then SafeAddRoute(Group9, ProtoInstance56.FieldOrEvent('position'), ProtoInstance62.FieldOrEvent('set_positionB'));
{ ROUTE nodeA.position TO linkB.set_positionA }
if (ProtoInstance54 <> nil) and (ProtoInstance63 <> nil) then SafeAddRoute(Group9, ProtoInstance54.FieldOrEvent('position'), ProtoInstance63.FieldOrEvent('set_positionA'));
{ ROUTE nodeC.position TO linkB.set_positionB }
if (ProtoInstance58 <> nil) and (ProtoInstance63 <> nil) then SafeAddRoute(Group9, ProtoInstance58.FieldOrEvent('position'), ProtoInstance63.FieldOrEvent('set_positionB'));
{ ROUTE nodeA.position TO linkC.set_positionA }
if (ProtoInstance54 <> nil) and (ProtoInstance64 <> nil) then SafeAddRoute(Group9, ProtoInstance54.FieldOrEvent('position'), ProtoInstance64.FieldOrEvent('set_positionA'));
{ ROUTE nodeD.position TO linkC.set_positionB }
if (ProtoInstance60 <> nil) and (ProtoInstance64 <> nil) then SafeAddRoute(Group9, ProtoInstance60.FieldOrEvent('position'), ProtoInstance64.FieldOrEvent('set_positionB'));
X3D0.AddChildren([Group9]);
end;

function Createforcenode: TX3DRootNode;
var
  Binder: TforcenodeScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript27List) do
    FreeAndNil(CompiledScript27List[_i]);
  SetLength(CompiledScript27List, 0);
  for _i := 0 to High(CompiledScript47List) do
    FreeAndNil(CompiledScript47List[_i]);
  SetLength(CompiledScript47List, 0);
  for _i := 0 to High(CompiledScript65List) do
    FreeAndNil(CompiledScript65List[_i]);
  SetLength(CompiledScript65List, 0);
  InitforcenodePart0;
  InitforcenodePart1;
  InitforcenodePart2;
  InitforcenodePart3;
  InitforcenodePart4;
  Binder := TforcenodeScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  FreeAndNil(CompiledforcenodeExtrusionHelper);
  CompiledforcenodeExtrusionHelper := TforcenodeExtrusionHelper.Create;
  X3D0.EnumerateNodes(TExtrusionNode, {$ifdef FPC}@{$endif}CompiledforcenodeExtrusionHelper.BindNode, False);
  Result := X3D0;
end;

procedure RegisterforcenodeScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript27List) do
  begin
    CompiledScript27List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript47List) do
  begin
    CompiledScript47List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript65List) do
  begin
    CompiledScript65List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachforcenodeScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript27List) do
  begin
    CompiledScript27List[_i].Detach;
    FreeAndNil(CompiledScript27List[_i]);
  end;
  SetLength(CompiledScript27List, 0);
  for _i := 0 to High(CompiledScript47List) do
  begin
    CompiledScript47List[_i].Detach;
    FreeAndNil(CompiledScript47List[_i]);
  end;
  SetLength(CompiledScript47List, 0);
  for _i := 0 to High(CompiledScript65List) do
  begin
    CompiledScript65List[_i].Detach;
    FreeAndNil(CompiledScript65List[_i]);
  end;
  SetLength(CompiledScript65List, 0);
end;

procedure UpdateforcenodeScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript27List) do
    CompiledScript27List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript47List) do
    CompiledScript47List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript65List) do
    CompiledScript65List[_i].Update(SecondsPassed);
end;

function HandleKeyforcenodeScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript27List) > 0 do
  begin
    FreeAndNil(CompiledScript27List[High(CompiledScript27List)]);
    SetLength(CompiledScript27List, Length(CompiledScript27List) - 1);
  end;
  while Length(CompiledScript47List) > 0 do
  begin
    FreeAndNil(CompiledScript47List[High(CompiledScript47List)]);
    SetLength(CompiledScript47List, Length(CompiledScript47List) - 1);
  end;
  while Length(CompiledScript65List) > 0 do
  begin
    FreeAndNil(CompiledScript65List[High(CompiledScript65List)]);
    SetLength(CompiledScript65List, Length(CompiledScript65List) - 1);
  end;
  FreeAndNil(CompiledforcenodeExtrusionHelper);
end.
