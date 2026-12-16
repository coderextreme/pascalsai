unit arc3;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createarc3: TX3DRootNode;
procedure Registerarc3Scripts(const Scene: TCastleSceneCore);
procedure Detacharc3Scripts;
procedure Updatearc3Scripts(const SecondsPassed: Single);
function HandleKeyarc3Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif};

type
  TScript15Script_JsTimerKind = (TScript15Script_tkSayLater, TScript15Script_tkDelayedBeep, TScript15Script_tkGeneric);
  TScript15Script_JsTimer = record
    Id: Integer;
    Kind: TScript15Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript15Script_JsTimerArray = array of TScript15Script_JsTimer;
  TScript15Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript15Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript15Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript15Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript15Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript15Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript15Script_MFVec3Array = array of TVector3;
  TScript15Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fold: TVector3;
    FField_old: TSFVec3f;
    FBack_old: TSFVec3f;
    FDirty_old: Boolean;
    Fset_location: Double;
    FField_set_location: TSFTime;
    FBack_set_location: TSFTime;
    FDirty_set_location: Boolean;
    FkeyValue: TScript15Script_MFVec3Array;
    FField_keyValue: TMFVec3f;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FLastTime_set_location: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript15Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript15Script_JsBeepEvent;
    FOnSpeak: TScript15Script_JsSpeechEvent;
    FOnStopSpeech: TScript15Script_JsStopSpeechEvent;
    FOnSaveText: TScript15Script_JsSaveTextEvent;
    FOnApplyImport: TScript15Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript15Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript15Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript15Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript15Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript15Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript15Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript15Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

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
    Fold: TVector3;
    FField_old: TSFVec3f;
    FBack_old: TSFVec3f;
    FDirty_old: Boolean;
    Fset_location: Double;
    FField_set_location: TSFTime;
    FBack_set_location: TSFTime;
    FDirty_set_location: Boolean;
    FkeyValue: TScript27Script_MFVec3Array;
    FField_keyValue: TMFVec3f;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FLastTime_set_location: TX3DTime;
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
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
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
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TScript40Script_JsTimerKind = (TScript40Script_tkSayLater, TScript40Script_tkDelayedBeep, TScript40Script_tkGeneric);
  TScript40Script_JsTimer = record
    Id: Integer;
    Kind: TScript40Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript40Script_JsTimerArray = array of TScript40Script_JsTimer;
  TScript40Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript40Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript40Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript40Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript40Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript40Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript40Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript40Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fstartnode: TX3DNode;
    FField_startnode: TSFNode;
    FBack_startnode: TSFNode;
    FDirty_startnode: Boolean;
    Fendnode: TX3DNode;
    FField_endnode: TSFNode;
    FBack_endnode: TSFNode;
    FDirty_endnode: Boolean;
    Fposition: TX3DNode;
    FField_position: TSFNode;
    FBack_position: TSFNode;
    FDirty_position: Boolean;
    Frotscale: TX3DNode;
    FField_rotscale: TSFNode;
    FBack_rotscale: TSFNode;
    FDirty_rotscale: Boolean;
    Fset_startpoint: TVector3;
    FField_set_startpoint: TSFVec3f;
    FBack_set_startpoint: TSFVec3f;
    FDirty_set_startpoint: Boolean;
    Fset_endpoint: TVector3;
    FField_set_endpoint: TSFVec3f;
    FBack_set_endpoint: TSFVec3f;
    FDirty_set_endpoint: Boolean;
    FLastTime_set_startpoint: TX3DTime;
    FLastTime_set_endpoint: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript40Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript40Script_JsBeepEvent;
    FOnSpeak: TScript40Script_JsSpeechEvent;
    FOnStopSpeech: TScript40Script_JsStopSpeechEvent;
    FOnSaveText: TScript40Script_JsSaveTextEvent;
    FOnApplyImport: TScript40Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript40Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript40Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_position: TSFNode = nil; const AField_rotscale: TSFNode = nil; const AField_set_startpoint: TSFVec3f = nil; const AField_set_endpoint: TSFVec3f = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript40Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript40Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript40Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript40Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript40Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript40Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript40Script_Rec0;
    procedure Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_startpoint(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_startpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_endpoint(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_endpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  Tarc3ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  Viewpoint7: TViewpointNode;
  Background8: TBackgroundNode;
  Transform9: TTransformNode;
  Shape10: TShapeNode;
  Appearance11: TAppearanceNode;
  Material12: TMaterialNode;
  Sphere13: TSphereNode;
  PositionInterpolator14: TPositionInterpolatorNode;
  Script15: TScriptNode;
  FieldVal16: TSFVec3f;
  FieldVal17: TSFVec3f;
  FieldVal18: TSFTime;
  FieldVal19: TMFVec3f;
  CompiledScript15List: array of TScript15Script;
  TimeSensor20: TTimeSensorNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  Sphere25: TSphereNode;
  PositionInterpolator26: TPositionInterpolatorNode;
  Script27: TScriptNode;
  FieldVal28: TSFVec3f;
  FieldVal29: TSFVec3f;
  FieldVal30: TSFTime;
  FieldVal31: TMFVec3f;
  CompiledScript27List: array of TScript27Script;
  TimeSensor32: TTimeSensorNode;
  Group33: TGroupNode;
  Transform34: TTransformNode;
  Transform35: TTransformNode;
  Shape36: TShapeNode;
  Appearance37: TAppearanceNode;
  Material38: TMaterialNode;
  Cylinder39: TCylinderNode;
  Script40: TScriptNode;
  FieldVal41: TSFNode;
  FieldVal43: TSFNode;
  FieldVal45: TSFNode;
  FieldVal47: TSFNode;
  FieldVal49: TSFVec3f;
  FieldVal50: TSFVec3f;
  CompiledScript40List: array of TScript40Script;

constructor TScript15Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
var
  _i: Integer;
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
  Fold := Vector3(0, 0, 0);
  FField_old := nil;
  FBack_old := TSFVec3f.Create(nil, False, 'old', Vector3(0, 0, 0));
  FDirty_old := False;
  Fset_location := 0.0;
  FField_set_location := nil;
  FBack_set_location := TSFTime.Create(nil, False, 'set_location', 0.0);
  FDirty_set_location := False;
  FkeyValue := nil;
  FField_keyValue := nil;
  FBack_keyValue := TMFVec3f.CreateUndefined(nil, False, 'keyValue');
  FDirty_keyValue := False;
  FLastTime_set_location := TX3DTime.Oldest;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
  FField_set_location := AField_set_location;
  if AField_set_location <> nil then Fset_location := AField_set_location.Value;
  FField_keyValue := AField_keyValue;
  if AField_keyValue <> nil then
  begin
    SetLength(FkeyValue, AField_keyValue.Items.Count);
    for _i := 0 to AField_keyValue.Items.Count - 1 do
      FkeyValue[_i] := AField_keyValue.Items[_i];
  end;
  if FField_set_location <> nil then
    FField_set_location.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_location);
end;

class function TScript15Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript15Script;
begin
  Result := TScript15Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.FieldOrEvent('set_location') as TSFTime, AScriptNode.FieldOrEvent('keyValue') as TMFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript15Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_old);
  FreeAndNil(FBack_set_location);
  FreeAndNil(FBack_keyValue);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript15Script.Detach;
begin
  FScriptNode := nil;
  if FField_set_location <> nil then
  begin
    FField_set_location.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_location);
    FField_set_location := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript15Script.FlushOutputs(const Time: TX3DTime);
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
      if (FField_translation.ParentNode is TX3DNode) and (TX3DNode(FField_translation.ParentNode).Scene <> nil) then
        FField_translation.EventOut.Send(FBack_translation, TX3DNode(FField_translation.ParentNode).Scene.NextEventTime)
      else
        FField_translation.EventOut.Send(FBack_translation, Time);
    end;
  end;
  if FDirty_old then
  begin
    FDirty_old := False;
    if FField_old <> nil then
    begin
      FField_old.Value := Fold;
      FBack_old.Value := Fold;
      if (FField_old.ParentNode is TX3DNode) and (TX3DNode(FField_old.ParentNode).Scene <> nil) then
        FField_old.EventOut.Send(FBack_old, TX3DNode(FField_old.ParentNode).Scene.NextEventTime)
      else
        FField_old.EventOut.Send(FBack_old, Time);
    end;
  end;
  if FDirty_set_location then
  begin
    FDirty_set_location := False;
    if FField_set_location <> nil then
    begin
      FField_set_location.Value := Fset_location;
      FBack_set_location.Value := Fset_location;
      if (FField_set_location.ParentNode is TX3DNode) and (TX3DNode(FField_set_location.ParentNode).Scene <> nil) then
        FField_set_location.EventOut.Send(FBack_set_location, TX3DNode(FField_set_location.ParentNode).Scene.NextEventTime)
      else
        FField_set_location.EventOut.Send(FBack_set_location, Time);
    end;
  end;
  if FDirty_keyValue then
  begin
    FDirty_keyValue := False;
    if FField_keyValue <> nil then
    begin
      FField_keyValue.Items.Clear;
      FBack_keyValue.Items.Clear;
      for _i := 0 to High(FkeyValue) do
      begin
        FField_keyValue.Items.Add(FkeyValue[_i]);
        FBack_keyValue.Items.Add(FkeyValue[_i]);
      end;
      if (FField_keyValue.ParentNode is TX3DNode) and (TX3DNode(FField_keyValue.ParentNode).Scene <> nil) then
        FField_keyValue.EventOut.Send(FBack_keyValue, TX3DNode(FField_keyValue.ParentNode).Scene.NextEventTime)
      else
        FField_keyValue.EventOut.Send(FBack_keyValue, Time);
    end;
  end;
end;

function TScript15Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript15Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript15Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript15Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript15Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript15Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript15Script.JsSpeechCancel;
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

function TScript15Script.JsSetTimeout(const AKind: TScript15Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript15Script.JsClearTimeout(const AId: Integer);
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

function TScript15Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript15Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript15Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript15Script.Consume(const E: String);
begin
end;

procedure TScript15Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript15Script_JsTimer;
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
      TScript15Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript15Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript15Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript15Script.OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_location(Value, Time);
end;

procedure TScript15Script.Set_location(Value: TX3DField; const Time: TX3DTime);
var
  _arr0: TScript15Script_MFVec3Array;
begin
  if (Time.Seconds = FLastTime_set_location.Seconds) and (Time.PlusTicks = FLastTime_set_location.PlusTicks) then Exit;
  FLastTime_set_location := Time;
  Fold := Ftranslation;
  FDirty_old := True;
  Ftranslation := Vector3(Random * 10 - 5, Random * 10 - 5, Random * 10 - 5);
  FDirty_translation := True;
  SetLength(_arr0, 2);
  _arr0[0] := Fold;
  _arr0[1] := Ftranslation;
  FkeyValue := _arr0;
  FDirty_keyValue := True;
  FlushOutputs(Time);
end;

constructor TScript27Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
var
  _i: Integer;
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
  Fold := Vector3(0, 0, 0);
  FField_old := nil;
  FBack_old := TSFVec3f.Create(nil, False, 'old', Vector3(0, 0, 0));
  FDirty_old := False;
  Fset_location := 0.0;
  FField_set_location := nil;
  FBack_set_location := TSFTime.Create(nil, False, 'set_location', 0.0);
  FDirty_set_location := False;
  FkeyValue := nil;
  FField_keyValue := nil;
  FBack_keyValue := TMFVec3f.CreateUndefined(nil, False, 'keyValue');
  FDirty_keyValue := False;
  FLastTime_set_location := TX3DTime.Oldest;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
  FField_set_location := AField_set_location;
  if AField_set_location <> nil then Fset_location := AField_set_location.Value;
  FField_keyValue := AField_keyValue;
  if AField_keyValue <> nil then
  begin
    SetLength(FkeyValue, AField_keyValue.Items.Count);
    for _i := 0 to AField_keyValue.Items.Count - 1 do
      FkeyValue[_i] := AField_keyValue.Items[_i];
  end;
  if FField_set_location <> nil then
    FField_set_location.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_location);
end;

class function TScript27Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript27Script;
begin
  Result := TScript27Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.FieldOrEvent('set_location') as TSFTime, AScriptNode.FieldOrEvent('keyValue') as TMFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript27Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_old);
  FreeAndNil(FBack_set_location);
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
  if FField_set_location <> nil then
  begin
    FField_set_location.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_location);
    FField_set_location := nil;
  end;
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
      if (FField_translation.ParentNode is TX3DNode) and (TX3DNode(FField_translation.ParentNode).Scene <> nil) then
        FField_translation.EventOut.Send(FBack_translation, TX3DNode(FField_translation.ParentNode).Scene.NextEventTime)
      else
        FField_translation.EventOut.Send(FBack_translation, Time);
    end;
  end;
  if FDirty_old then
  begin
    FDirty_old := False;
    if FField_old <> nil then
    begin
      FField_old.Value := Fold;
      FBack_old.Value := Fold;
      if (FField_old.ParentNode is TX3DNode) and (TX3DNode(FField_old.ParentNode).Scene <> nil) then
        FField_old.EventOut.Send(FBack_old, TX3DNode(FField_old.ParentNode).Scene.NextEventTime)
      else
        FField_old.EventOut.Send(FBack_old, Time);
    end;
  end;
  if FDirty_set_location then
  begin
    FDirty_set_location := False;
    if FField_set_location <> nil then
    begin
      FField_set_location.Value := Fset_location;
      FBack_set_location.Value := Fset_location;
      if (FField_set_location.ParentNode is TX3DNode) and (TX3DNode(FField_set_location.ParentNode).Scene <> nil) then
        FField_set_location.EventOut.Send(FBack_set_location, TX3DNode(FField_set_location.ParentNode).Scene.NextEventTime)
      else
        FField_set_location.EventOut.Send(FBack_set_location, Time);
    end;
  end;
  if FDirty_keyValue then
  begin
    FDirty_keyValue := False;
    if FField_keyValue <> nil then
    begin
      FField_keyValue.Items.Clear;
      FBack_keyValue.Items.Clear;
      for _i := 0 to High(FkeyValue) do
      begin
        FField_keyValue.Items.Add(FkeyValue[_i]);
        FBack_keyValue.Items.Add(FkeyValue[_i]);
      end;
      if (FField_keyValue.ParentNode is TX3DNode) and (TX3DNode(FField_keyValue.ParentNode).Scene <> nil) then
        FField_keyValue.EventOut.Send(FBack_keyValue, TX3DNode(FField_keyValue.ParentNode).Scene.NextEventTime)
      else
        FField_keyValue.EventOut.Send(FBack_keyValue, Time);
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
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript27Script.OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_location(Value, Time);
end;

procedure TScript27Script.Set_location(Value: TX3DField; const Time: TX3DTime);
var
  _arr0: TScript27Script_MFVec3Array;
begin
  if (Time.Seconds = FLastTime_set_location.Seconds) and (Time.PlusTicks = FLastTime_set_location.PlusTicks) then Exit;
  FLastTime_set_location := Time;
  Fold := Ftranslation;
  FDirty_old := True;
  Ftranslation := Vector3(Random * 10 - 5, Random * 10 - 5, Random * 10 - 5);
  FDirty_translation := True;
  SetLength(_arr0, 2);
  _arr0[0] := Fold;
  _arr0[1] := Ftranslation;
  FkeyValue := _arr0;
  FDirty_keyValue := True;
  FlushOutputs(Time);
end;

constructor TScript40Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_position: TSFNode = nil; const AField_rotscale: TSFNode = nil; const AField_set_startpoint: TSFVec3f = nil; const AField_set_endpoint: TSFVec3f = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fstartnode := nil;
  FField_startnode := nil;
  FBack_startnode := TSFNode.CreateUndefined(nil, False, 'startnode');
  FDirty_startnode := False;
  Fendnode := nil;
  FField_endnode := nil;
  FBack_endnode := TSFNode.CreateUndefined(nil, False, 'endnode');
  FDirty_endnode := False;
  Fposition := nil;
  FField_position := nil;
  FBack_position := TSFNode.CreateUndefined(nil, False, 'position');
  FDirty_position := False;
  Frotscale := nil;
  FField_rotscale := nil;
  FBack_rotscale := TSFNode.CreateUndefined(nil, False, 'rotscale');
  FDirty_rotscale := False;
  Fset_startpoint := Vector3(0, 0, 0);
  FField_set_startpoint := nil;
  FBack_set_startpoint := TSFVec3f.Create(nil, False, 'set_startpoint', Vector3(0, 0, 0));
  FDirty_set_startpoint := False;
  Fset_endpoint := Vector3(0, 0, 0);
  FField_set_endpoint := nil;
  FBack_set_endpoint := TSFVec3f.Create(nil, False, 'set_endpoint', Vector3(0, 0, 0));
  FDirty_set_endpoint := False;
  FLastTime_set_startpoint := TX3DTime.Oldest;
  FLastTime_set_endpoint := TX3DTime.Oldest;
  FField_startnode := AField_startnode;
  if AField_startnode <> nil then Fstartnode := AField_startnode.Value;
  FField_endnode := AField_endnode;
  if AField_endnode <> nil then Fendnode := AField_endnode.Value;
  FField_position := AField_position;
  if AField_position <> nil then Fposition := AField_position.Value;
  FField_rotscale := AField_rotscale;
  if AField_rotscale <> nil then Frotscale := AField_rotscale.Value;
  FField_set_startpoint := AField_set_startpoint;
  if AField_set_startpoint <> nil then Fset_startpoint := AField_set_startpoint.Value;
  FField_set_endpoint := AField_set_endpoint;
  if AField_set_endpoint <> nil then Fset_endpoint := AField_set_endpoint.Value;
  if FField_set_startpoint <> nil then
    FField_set_startpoint.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_startpoint);
  if FField_set_endpoint <> nil then
    FField_set_endpoint.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_endpoint);
end;

class function TScript40Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript40Script;
begin
  Result := TScript40Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('position') as TSFNode, AScriptNode.FieldOrEvent('rotscale') as TSFNode, AScriptNode.FieldOrEvent('set_startpoint') as TSFVec3f, AScriptNode.FieldOrEvent('set_endpoint') as TSFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript40Script.Destroy;
begin
  FreeAndNil(FBack_startnode);
  FreeAndNil(FBack_endnode);
  FreeAndNil(FBack_position);
  FreeAndNil(FBack_rotscale);
  FreeAndNil(FBack_set_startpoint);
  FreeAndNil(FBack_set_endpoint);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript40Script.Detach;
begin
  FScriptNode := nil;
  if FField_set_startpoint <> nil then
  begin
    FField_set_startpoint.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_startpoint);
    FField_set_startpoint := nil;
  end;
  if FField_set_endpoint <> nil then
  begin
    FField_set_endpoint.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_endpoint);
    FField_set_endpoint := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript40Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_startnode then
  begin
    FDirty_startnode := False;
    if FField_startnode <> nil then
    begin
      FField_startnode.Value := Fstartnode;
      FBack_startnode.Value := Fstartnode;
      if (FField_startnode.ParentNode is TX3DNode) and (TX3DNode(FField_startnode.ParentNode).Scene <> nil) then
        FField_startnode.EventOut.Send(FBack_startnode, TX3DNode(FField_startnode.ParentNode).Scene.NextEventTime)
      else
        FField_startnode.EventOut.Send(FBack_startnode, Time);
    end;
  end;
  if FDirty_endnode then
  begin
    FDirty_endnode := False;
    if FField_endnode <> nil then
    begin
      FField_endnode.Value := Fendnode;
      FBack_endnode.Value := Fendnode;
      if (FField_endnode.ParentNode is TX3DNode) and (TX3DNode(FField_endnode.ParentNode).Scene <> nil) then
        FField_endnode.EventOut.Send(FBack_endnode, TX3DNode(FField_endnode.ParentNode).Scene.NextEventTime)
      else
        FField_endnode.EventOut.Send(FBack_endnode, Time);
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
  if FDirty_rotscale then
  begin
    FDirty_rotscale := False;
    if FField_rotscale <> nil then
    begin
      FField_rotscale.Value := Frotscale;
      FBack_rotscale.Value := Frotscale;
      if (FField_rotscale.ParentNode is TX3DNode) and (TX3DNode(FField_rotscale.ParentNode).Scene <> nil) then
        FField_rotscale.EventOut.Send(FBack_rotscale, TX3DNode(FField_rotscale.ParentNode).Scene.NextEventTime)
      else
        FField_rotscale.EventOut.Send(FBack_rotscale, Time);
    end;
  end;
  if FDirty_set_startpoint then
  begin
    FDirty_set_startpoint := False;
    if FField_set_startpoint <> nil then
    begin
      FField_set_startpoint.Value := Fset_startpoint;
      FBack_set_startpoint.Value := Fset_startpoint;
      if (FField_set_startpoint.ParentNode is TX3DNode) and (TX3DNode(FField_set_startpoint.ParentNode).Scene <> nil) then
        FField_set_startpoint.EventOut.Send(FBack_set_startpoint, TX3DNode(FField_set_startpoint.ParentNode).Scene.NextEventTime)
      else
        FField_set_startpoint.EventOut.Send(FBack_set_startpoint, Time);
    end;
  end;
  if FDirty_set_endpoint then
  begin
    FDirty_set_endpoint := False;
    if FField_set_endpoint <> nil then
    begin
      FField_set_endpoint.Value := Fset_endpoint;
      FBack_set_endpoint.Value := Fset_endpoint;
      if (FField_set_endpoint.ParentNode is TX3DNode) and (TX3DNode(FField_set_endpoint.ParentNode).Scene <> nil) then
        FField_set_endpoint.EventOut.Send(FBack_set_endpoint, TX3DNode(FField_set_endpoint.ParentNode).Scene.NextEventTime)
      else
        FField_set_endpoint.EventOut.Send(FBack_set_endpoint, Time);
    end;
  end;
end;

function TScript40Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript40Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript40Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript40Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript40Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript40Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript40Script.JsSpeechCancel;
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

function TScript40Script.JsSetTimeout(const AKind: TScript40Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript40Script.JsClearTimeout(const AId: Integer);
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

function TScript40Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript40Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript40Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript40Script.Consume(const E: String);
begin
end;

procedure TScript40Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript40Script_JsTimer;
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
      TScript40Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript40Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript40Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript40Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript40Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript40Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript40Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript40Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript40Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript40Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript40Script_Rec0;
var
  dif: TVector3;
  dist: Single;
  dif2: TVector3;
  norm: TVector3;
  transl: TVector3;
begin
  dif := (endpoint - startpoint);
  dist := dif.Length * 0.5;
  dif2 := (dif * 0.5);
  norm := dif.Normalize;
  transl := (startpoint + dif2);
  Result := MakeRec0(Vector3(1.0, dist, 1.0), transl, RotationBetweenVectors(Vector3(0.0, 1.0, 0.0), norm));
  Exit;
end;

procedure TScript40Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript40Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Fposition, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscale, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscale, 'scale', trafo.scale, Time);
end;

procedure TScript40Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript40Script.OnNotif_set_startpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_startpoint(Value, Time);
end;

procedure TScript40Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_startpoint.Seconds) and (Time.PlusTicks = FLastTime_set_startpoint.PlusTicks) then Exit;
  FLastTime_set_startpoint := Time;
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript40Script.OnNotif_set_endpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_endpoint(Value, Time);
end;

procedure TScript40Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_endpoint.Seconds) and (Time.PlusTicks = FLastTime_set_endpoint.PlusTicks) then Exit;
  FLastTime_set_endpoint := Time;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), (TSFVec3f(Value)).Value, Time);
  FlushOutputs(Time);
end;

procedure Tarc3ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script15_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript15List);
    Prefix := 'Script15_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location' + LineEnding +
      'set_set_location=' + Prefix + 'set_set_location']);
    SetLength(CompiledScript15List, Idx + 1);
    CompiledScript15List[Idx] := TScript15Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script27_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript27List);
    Prefix := 'Script27_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location' + LineEnding +
      'set_set_location=' + Prefix + 'set_set_location']);
    SetLength(CompiledScript27List, Idx + 1);
    CompiledScript27List[Idx] := TScript27Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script40_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript40List);
    Prefix := 'Script40_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_set_startpoint=' + Prefix + 'set_set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint' + LineEnding +
      'set_set_endpoint=' + Prefix + 'set_set_endpoint']);
    SetLength(CompiledScript40List, Idx + 1);
    CompiledScript40List[Idx] := TScript40Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initarc3Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'arc3.x3d';
X3D0.Meta['creator'] := 'Lost, Doug Sanden I think';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
Viewpoint7 := TViewpointNode.Create;
Viewpoint7.Description := 'Only Viewpoint';
Viewpoint7.Position := Vector3(0, 0, 5);
Group6.FdChildren.Add(Viewpoint7);
Background8 := TBackgroundNode.Create;
Background8.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group6.FdChildren.Add(Background8);
Transform9 := TTransformNode.Create;
Transform9.X3DName := 'DECLpoint_G1_node';
Transform9.Translation := Vector3(0, 3.171667, 0);
Shape10 := TShapeNode.Create;
Appearance11 := TAppearanceNode.Create;
Material12 := TMaterialNode.Create;
Material12.DiffuseColor := Vector3(1, 0, 0);
Appearance11.Material := Material12;
Shape10.Appearance := Appearance11;
Sphere13 := TSphereNode.Create;
Sphere13.Radius := 0.1;
Shape10.Geometry := Sphere13;
Transform9.FdChildren.Add(Shape10);
PositionInterpolator14 := TPositionInterpolatorNode.Create;
PositionInterpolator14.X3DName := 'DECLpoint_G1_PI1';
PositionInterpolator14.SetKey([0, 1]);
PositionInterpolator14.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform9.FdChildren.Add(PositionInterpolator14);
Script15 := TScriptNode.Create;
Script15.X3DName := 'DECLpoint_G1_MB1';
FieldVal16 := TSFVec3f.CreateUndefined(Script15, True, 'translation');
Script15.AddCustomFieldOrEvent(FieldVal16);
FieldVal17 := TSFVec3f.CreateUndefined(Script15, True, 'old');
Script15.AddCustomFieldOrEvent(FieldVal17);
end;

procedure Initarc3Part1;
begin
FieldVal18 := TSFTime.Create(Script15, True, 'set_location', 1797344122.903);
Script15.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TMFVec3f.Create(Script15, True, 'keyValue', [Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Script15.AddCustomFieldOrEvent(FieldVal19);
Script15.SetUrl(['compiled:' + LineEnding +
  'set_location=Script15_set_location' + LineEnding +
  'set_set_location=Script15_set_set_location']);
Transform9.FdChildren.Add(Script15);
TimeSensor20 := TTimeSensorNode.Create;
TimeSensor20.X3DName := 'DECLpoint_G1_CL1';
TimeSensor20.CycleInterval := 3;
TimeSensor20.Loop := True;
Transform9.FdChildren.Add(TimeSensor20);
Group6.FdChildren.Add(Transform9);
Transform21 := TTransformNode.Create;
Transform21.X3DName := 'DECLpoint_G2_node';
Transform21.Translation := Vector3(0, 3.171667, 0);
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Material24.DiffuseColor := Vector3(1, 0, 0);
Appearance23.Material := Material24;
Shape22.Appearance := Appearance23;
Sphere25 := TSphereNode.Create;
Sphere25.Radius := 0.1;
Shape22.Geometry := Sphere25;
Transform21.FdChildren.Add(Shape22);
PositionInterpolator26 := TPositionInterpolatorNode.Create;
PositionInterpolator26.X3DName := 'DECLpoint_G2_PI1';
PositionInterpolator26.SetKey([0, 1]);
PositionInterpolator26.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform21.FdChildren.Add(PositionInterpolator26);
Script27 := TScriptNode.Create;
Script27.X3DName := 'DECLpoint_G2_MB1';
FieldVal28 := TSFVec3f.CreateUndefined(Script27, True, 'translation');
Script27.AddCustomFieldOrEvent(FieldVal28);
FieldVal29 := TSFVec3f.CreateUndefined(Script27, True, 'old');
Script27.AddCustomFieldOrEvent(FieldVal29);
FieldVal30 := TSFTime.Create(Script27, True, 'set_location', 1797344122.903);
Script27.AddCustomFieldOrEvent(FieldVal30);
FieldVal31 := TMFVec3f.Create(Script27, True, 'keyValue', [Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Script27.AddCustomFieldOrEvent(FieldVal31);
end;

procedure Initarc3Part2;
begin
Script27.SetUrl(['compiled:' + LineEnding +
  'set_location=Script27_set_location' + LineEnding +
  'set_set_location=Script27_set_set_location']);
Transform21.FdChildren.Add(Script27);
TimeSensor32 := TTimeSensorNode.Create;
TimeSensor32.X3DName := 'DECLpoint_G2_CL1';
TimeSensor32.CycleInterval := 3;
TimeSensor32.Loop := True;
Transform21.FdChildren.Add(TimeSensor32);
Group6.FdChildren.Add(Transform21);
Group33 := TGroupNode.Create;
Transform34 := TTransformNode.Create;
Transform34.X3DName := 'DECLx3dconnector_connector1_trans';
Transform35 := TTransformNode.Create;
Transform35.X3DName := 'DECLx3dconnector_connector1_rotscale';
Shape36 := TShapeNode.Create;
Appearance37 := TAppearanceNode.Create;
Material38 := TMaterialNode.Create;
Material38.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material38.Transparency := 0.5;
Appearance37.Material := Material38;
Shape36.Appearance := Appearance37;
Cylinder39 := TCylinderNode.Create;
Cylinder39.Radius := 0.05;
Shape36.Geometry := Cylinder39;
Transform35.FdChildren.Add(Shape36);
Transform34.FdChildren.Add(Transform35);
Group33.FdChildren.Add(Transform34);
Script40 := TScriptNode.Create;
Script40.X3DName := 'DECLx3dconnector_connector1_S1';
FieldVal41 := TSFNode.CreateUndefined(Script40, True, 'startnode');
Script40.AddCustomFieldOrEvent(FieldVal41);
FieldVal41.Value := Transform9;
FieldVal43 := TSFNode.CreateUndefined(Script40, True, 'endnode');
Script40.AddCustomFieldOrEvent(FieldVal43);
FieldVal43.Value := Transform21;
FieldVal45 := TSFNode.CreateUndefined(Script40, True, 'position');
Script40.AddCustomFieldOrEvent(FieldVal45);
FieldVal45.Value := Transform34;
FieldVal47 := TSFNode.CreateUndefined(Script40, True, 'rotscale');
Script40.AddCustomFieldOrEvent(FieldVal47);
FieldVal47.Value := Transform35;
end;

procedure Initarc3Part3;
begin
FieldVal49 := TSFVec3f.Create(Script40, True, 'set_startpoint', Vector3(0, 3.171667, 0));
Script40.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFVec3f.Create(Script40, True, 'set_endpoint', Vector3(0, 3.171667, 0));
Script40.AddCustomFieldOrEvent(FieldVal50);
Script40.SetUrl(['compiled:' + LineEnding +
  'initialize=Script40_initialize' + LineEnding +
  'set_startpoint=Script40_set_startpoint' + LineEnding +
  'set_set_startpoint=Script40_set_set_startpoint' + LineEnding +
  'set_endpoint=Script40_set_endpoint' + LineEnding +
  'set_set_endpoint=Script40_set_set_endpoint']);
Group33.FdChildren.Add(Script40);
Group6.FdChildren.Add(Group33);
{ ROUTE DECLpoint_G1_CL1.cycleTime TO DECLpoint_G1_MB1.set_set_location }
Group6.AddRoute(TimeSensor20.EventCycleTime, FieldVal18.EventIn);
{ ROUTE DECLpoint_G1_CL1.fraction_changed TO DECLpoint_G1_PI1.set_fraction }
Group6.AddRoute(TimeSensor20.AnyEvent('fraction_changed', True), PositionInterpolator14.EventSet_fraction);
{ ROUTE DECLpoint_G1_MB1.keyValue_changed TO DECLpoint_G1_PI1.set_keyValue }
Group6.AddRoute(FieldVal19.EventOut, PositionInterpolator14.FdKeyValue.EventIn);
{ ROUTE DECLpoint_G1_PI1.value_changed TO DECLpoint_G1_node.set_translation }
Group6.AddRoute(PositionInterpolator14.AnyEvent('value_changed', True), Transform9.FdTranslation.EventIn);
{ ROUTE DECLpoint_G2_CL1.cycleTime TO DECLpoint_G2_MB1.set_set_location }
Group6.AddRoute(TimeSensor32.EventCycleTime, FieldVal30.EventIn);
{ ROUTE DECLpoint_G2_CL1.fraction_changed TO DECLpoint_G2_PI1.set_fraction }
Group6.AddRoute(TimeSensor32.AnyEvent('fraction_changed', True), PositionInterpolator26.EventSet_fraction);
{ ROUTE DECLpoint_G2_MB1.keyValue_changed TO DECLpoint_G2_PI1.set_keyValue }
Group6.AddRoute(FieldVal31.EventOut, PositionInterpolator26.FdKeyValue.EventIn);
{ ROUTE DECLpoint_G2_PI1.value_changed TO DECLpoint_G2_node.set_translation }
Group6.AddRoute(PositionInterpolator26.AnyEvent('value_changed', True), Transform21.FdTranslation.EventIn);
{ ROUTE DECLpoint_G1_node.translation_changed TO DECLx3dconnector_connector1_S1.set_set_startpoint }
Group6.AddRoute(Transform9.AnyEvent('translation_changed', True), FieldVal49.EventIn);
{ ROUTE DECLpoint_G2_node.translation_changed TO DECLx3dconnector_connector1_S1.set_set_endpoint }
Group6.AddRoute(Transform21.AnyEvent('translation_changed', True), FieldVal50.EventIn);
X3D0.AddChildren([Group6]);
end;

function Createarc3: TX3DRootNode;
var
  Binder: Tarc3ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript15List) do
    FreeAndNil(CompiledScript15List[_i]);
  SetLength(CompiledScript15List, 0);
  for _i := 0 to High(CompiledScript27List) do
    FreeAndNil(CompiledScript27List[_i]);
  SetLength(CompiledScript27List, 0);
  for _i := 0 to High(CompiledScript40List) do
    FreeAndNil(CompiledScript40List[_i]);
  SetLength(CompiledScript40List, 0);
  Initarc3Part0;
  Initarc3Part1;
  Initarc3Part2;
  Initarc3Part3;
  Binder := Tarc3ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerarc3Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript15List) do
  begin
    CompiledScript15List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript27List) do
  begin
    CompiledScript27List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript40List) do
  begin
    CompiledScript40List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript40List[_i].Initialized) then
      CompiledScript40List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detacharc3Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript15List) do
  begin
    CompiledScript15List[_i].Detach;
    FreeAndNil(CompiledScript15List[_i]);
  end;
  SetLength(CompiledScript15List, 0);
  for _i := 0 to High(CompiledScript27List) do
  begin
    CompiledScript27List[_i].Detach;
    FreeAndNil(CompiledScript27List[_i]);
  end;
  SetLength(CompiledScript27List, 0);
  for _i := 0 to High(CompiledScript40List) do
  begin
    CompiledScript40List[_i].Detach;
    FreeAndNil(CompiledScript40List[_i]);
  end;
  SetLength(CompiledScript40List, 0);
end;

procedure Updatearc3Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript15List) do
    CompiledScript15List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript27List) do
    CompiledScript27List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript40List) do
    CompiledScript40List[_i].Update(SecondsPassed);
end;

function HandleKeyarc3Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript15List) > 0 do
  begin
    FreeAndNil(CompiledScript15List[High(CompiledScript15List)]);
    SetLength(CompiledScript15List, Length(CompiledScript15List) - 1);
  end;
  while Length(CompiledScript27List) > 0 do
  begin
    FreeAndNil(CompiledScript27List[High(CompiledScript27List)]);
    SetLength(CompiledScript27List, Length(CompiledScript27List) - 1);
  end;
  while Length(CompiledScript40List) > 0 do
  begin
    FreeAndNil(CompiledScript40List[High(CompiledScript40List)]);
    SetLength(CompiledScript40List, Length(CompiledScript40List) - 1);
  end;
end.
