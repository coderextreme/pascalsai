unit sliders;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createsliders: TX3DRootNode;
procedure RegisterslidersScripts(const Scene: TCastleSceneCore);
procedure DetachslidersScripts;
procedure UpdateslidersScripts(const SecondsPassed: Single);
function HandleKeyslidersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript35Script_JsTimerKind = (TScript35Script_tkSayLater, TScript35Script_tkDelayedBeep, TScript35Script_tkGeneric);
  TScript35Script_JsTimer = record
    Id: Integer;
    Kind: TScript35Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript35Script_JsTimerArray = array of TScript35Script_JsTimer;
  TScript35Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript35Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript35Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript35Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript35Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript35Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript35Script_MFStringArray = array of String;
  TScript35Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    FprotoScript: TX3DNode;
    FField_protoScript: TSFNode;
    FBack_protoScript: TSFNode;
    FDirty_protoScript: Boolean;
    FprotoValue: Single;
    FField_protoValue: TSFFloat;
    FBack_protoValue: TSFFloat;
    FDirty_protoValue: Boolean;
    FprotoText: TScript35Script_MFStringArray;
    FField_protoText: TMFString;
    FBack_protoText: TMFString;
    FDirty_protoText: Boolean;
    FLastTime_set_protoScale: TX3DTime;
    FLastTime_set_protoParameterName: TX3DTime;
    FLastTime_set_protoScript: TX3DTime;
    FLastTime_set_protoValue: TX3DTime;
    FLastTime_set_protoText: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript35Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript35Script_JsBeepEvent;
    FOnSpeak: TScript35Script_JsSpeechEvent;
    FOnStopSpeech: TScript35Script_JsStopSpeechEvent;
    FOnSaveText: TScript35Script_JsSaveTextEvent;
    FOnApplyImport: TScript35Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript35Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function FieldToMFString(const Field: TX3DField): TScript35Script_MFStringArray;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_protoParameterName: TSFString = nil; const AField_protoScript: TSFNode = nil; const AField_protoValue: TSFFloat = nil; const AField_protoText: TMFString = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript35Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript35Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript35Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript35Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript35Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript35Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_protoScale(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoScale(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_protoParameterName(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoParameterName(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_protoScript(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoScript(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_protoValue(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoValue(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_protoText(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_protoText(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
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
  TScript89Script_MFVec3Array = array of TVector3;
  TScript89Script_MFInt32Array = array of Int32;
  TScript89Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript89Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript89Script_MFInt32Array;
    FField_coordIndexes: TMFInt32;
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
    Fresolution: Int32;
    FField_resolution: TSFInt32;
    FBack_resolution: TSFInt32;
    FDirty_resolution: Boolean;
    FLastTime_set_a: TX3DTime;
    FLastTime_set_b: TX3DTime;
    FLastTime_set_c: TX3DTime;
    FLastTime_set_d: TX3DTime;
    FLastTime_set_pdelta: TX3DTime;
    FLastTime_set_tdelta: TX3DTime;
    FLastTime_resolution: TX3DTime;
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
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AField_coordIndexes: TMFInt32 = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_resolution: TSFInt32 = nil);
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
    procedure Resolution(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_resolution(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure GenerateCoordinates(const Time: TX3DTime);
  end;

  TslidersScriptBinder = class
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
  FieldVal17: TSFVec3f;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TMFString;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFFloat;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFString;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFNode;
  Group23: TGroupNode;
  Transform24: TTransformNode;
  Transform25: TTransformNode;
  PlaneSensor26: TPlaneSensorNode;
  Transform27: TTransformNode;
  TouchSensor28: TTouchSensorNode;
  Transform29: TTransformNode;
  Shape30: TShapeNode;
  Appearance31: TAppearanceNode;
  Material32: TMaterialNode;
  Text33: TTextNode;
  FontStyle34: TFontStyleNode;
  Script35: TScriptNode;
  FieldVal36: TSFFloat;
  FieldVal37: TSFString;
  FieldVal38: TX3DEvent;
  FieldVal39: TSFNode;
  FieldVal40: TSFFloat;
  FieldVal41: TMFString;
  CompiledScript35List: array of TScript35Script;
  LayerSet45: TLayerSetNode;
  Layer46: TLayerNode;
  NavigationInfo47: TNavigationInfoNode;
  DirectionalLight48: TDirectionalLightNode;
  DirectionalLight49: TDirectionalLightNode;
  Viewpoint50: TViewpointNode;
  Group51: TGroupNode;
  Transform52: TTransformNode;
  Shape53: TShapeNode;
  Appearance54: TAppearanceNode;
  Material55: TMaterialNode;
  Cylinder56: TCylinderNode;
  Transform57: TTransformNode;
  Shape58: TShapeNode;
  Appearance59: TAppearanceNode;
  Cone61: TConeNode;
  Transform62: TTransformNode;
  Shape63: TShapeNode;
  Appearance64: TAppearanceNode;
  Material65: TMaterialNode;
  Transform67: TTransformNode;
  Shape68: TShapeNode;
  Appearance69: TAppearanceNode;
  Transform72: TTransformNode;
  Shape73: TShapeNode;
  Appearance74: TAppearanceNode;
  Material75: TMaterialNode;
  Transform77: TTransformNode;
  Shape78: TShapeNode;
  Appearance79: TAppearanceNode;
  Transform82: TTransformNode;
  Transform83: TTransformNode;
  Shape84: TShapeNode;
  Appearance85: TAppearanceNode;
  Material86: TMaterialNode;
  IndexedFaceSet87: TIndexedFaceSetNode;
  Coordinate88: TCoordinateNode;
  Script89: TScriptNode;
  FieldVal90: TMFVec3f;
  FieldVal91: TMFInt32;
  FieldVal92: TSFFloat;
  FieldVal93: TSFFloat;
  FieldVal94: TSFFloat;
  FieldVal95: TSFFloat;
  FieldVal96: TSFFloat;
  FieldVal97: TSFFloat;
  FieldVal98: TSFInt32;
  CompiledScript89List: array of TScript89Script;
  LayoutLayer99: TLayoutLayerNode;
  Layout100: TLayoutNode;
  Viewport101: TViewportNode;
  Transform102: TTransformNode;
  Shape103: TShapeNode;
  Appearance104: TAppearanceNode;
  Material105: TMaterialNode;
  Box106: TBoxNode;
  Transform107: TTransformNode;
  Transform108: TTransformNode;
  Shape109: TShapeNode;
  Appearance110: TAppearanceNode;
  Material111: TMaterialNode;
  Text112: TTextNode;
  FontStyle113: TFontStyleNode;
  ProtoInstance114: TX3DPrototypeNode;
  ProtoInstance114Inst: TX3DNode;
  ProtoInstance121: TX3DPrototypeNode;
  ProtoInstance121Inst: TX3DNode;
  ProtoInstance128: TX3DPrototypeNode;
  ProtoInstance128Inst: TX3DNode;
  ProtoInstance135: TX3DPrototypeNode;
  ProtoInstance135Inst: TX3DNode;
  ProtoInstance142: TX3DPrototypeNode;
  ProtoInstance142Inst: TX3DNode;
  ProtoInstance149: TX3DPrototypeNode;
  ProtoInstance149Inst: TX3DNode;
  Layer156: TLayerNode;
  Viewpoint157: TViewpointNode;

constructor TScript35Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_protoParameterName: TSFString = nil; const AField_protoScript: TSFNode = nil; const AField_protoValue: TSFFloat = nil; const AField_protoText: TMFString = nil);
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
  FprotoParameterName := '';
  FField_protoParameterName := nil;
  FBack_protoParameterName := TSFString.Create(nil, False, 'protoParameterName', '');
  FDirty_protoParameterName := False;
  FprotoScript := nil;
  FField_protoScript := nil;
  FBack_protoScript := TSFNode.CreateUndefined(nil, False, 'protoScript');
  FDirty_protoScript := False;
  FprotoValue := 0.0;
  FField_protoValue := nil;
  FBack_protoValue := TSFFloat.Create(nil, False, 'protoValue', 0.0);
  FDirty_protoValue := False;
  FprotoText := nil;
  FField_protoText := nil;
  FBack_protoText := TMFString.CreateUndefined(nil, False, 'protoText');
  FDirty_protoText := False;
  FLastTime_set_protoScale := TX3DTime.Oldest;
  FLastTime_set_protoParameterName := TX3DTime.Oldest;
  FLastTime_set_protoScript := TX3DTime.Oldest;
  FLastTime_set_protoValue := TX3DTime.Oldest;
  FLastTime_set_protoText := TX3DTime.Oldest;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
  FField_protoParameterName := AField_protoParameterName;
  if AField_protoParameterName <> nil then FprotoParameterName := AField_protoParameterName.Value;
  FField_protoScript := AField_protoScript;
  if AField_protoScript <> nil then FprotoScript := AField_protoScript.Value;
  FField_protoValue := AField_protoValue;
  if AField_protoValue <> nil then FprotoValue := AField_protoValue.Value;
  FField_protoText := AField_protoText;
  if AField_protoText <> nil then
  begin
    SetLength(FprotoText, AField_protoText.Items.Count);
    for _i := 0 to AField_protoText.Items.Count - 1 do
      FprotoText[_i] := AField_protoText.Items[_i];
  end;
  if FField_protoScale <> nil then
    FField_protoScale.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoScale);
  if FField_protoParameterName <> nil then
    FField_protoParameterName.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoParameterName);
  if FField_protoScript <> nil then
    FField_protoScript.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoScript);
  if FField_protoValue <> nil then
    FField_protoValue.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoValue);
  if FField_protoText <> nil then
    FField_protoText.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_protoText);
end;

class function TScript35Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript35Script;
begin
  Result := TScript35Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('protoScript') as TSFNode, AScriptNode.FieldOrEvent('protoValue') as TSFFloat, AScriptNode.FieldOrEvent('protoText') as TMFString);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript35Script.Destroy;
begin
  FreeAndNil(FBack_protoScale);
  FreeAndNil(FBack_protoParameterName);
  FreeAndNil(FBack_protoScript);
  FreeAndNil(FBack_protoValue);
  FreeAndNil(FBack_protoText);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript35Script.Detach;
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
  if FField_protoScript <> nil then
  begin
    FField_protoScript.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_protoScript);
    FField_protoScript := nil;
  end;
  if FField_protoValue <> nil then
  begin
    FField_protoValue.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_protoValue);
    FField_protoValue := nil;
  end;
  if FField_protoText <> nil then
  begin
    FField_protoText.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_protoText);
    FField_protoText := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript35Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_protoScript then
  begin
    FDirty_protoScript := False;
    if FField_protoScript <> nil then
    begin
      FField_protoScript.Value := FprotoScript;
      FBack_protoScript.Value := FprotoScript;
      if (FField_protoScript.ParentNode is TX3DNode) and (TX3DNode(FField_protoScript.ParentNode).Scene <> nil) then
        FField_protoScript.EventOut.Send(FBack_protoScript, TX3DNode(FField_protoScript.ParentNode).Scene.NextEventTime)
      else
        FField_protoScript.EventOut.Send(FBack_protoScript, Time);
    end;
  end;
  if FDirty_protoValue then
  begin
    FDirty_protoValue := False;
    if FField_protoValue <> nil then
    begin
      FField_protoValue.Value := FprotoValue;
      FBack_protoValue.Value := FprotoValue;
      if (FField_protoValue.ParentNode is TX3DNode) and (TX3DNode(FField_protoValue.ParentNode).Scene <> nil) then
        FField_protoValue.EventOut.Send(FBack_protoValue, TX3DNode(FField_protoValue.ParentNode).Scene.NextEventTime)
      else
        FField_protoValue.EventOut.Send(FBack_protoValue, Time);
    end;
  end;
  if FDirty_protoText then
  begin
    FDirty_protoText := False;
    if FField_protoText <> nil then
    begin
      FField_protoText.Items.Clear;
      FBack_protoText.Items.Clear;
      for _i := 0 to High(FprotoText) do
      begin
        FField_protoText.Items.Add(FprotoText[_i]);
        FBack_protoText.Items.Add(FprotoText[_i]);
      end;
      if (FField_protoText.ParentNode is TX3DNode) and (TX3DNode(FField_protoText.ParentNode).Scene <> nil) then
        FField_protoText.EventOut.Send(FBack_protoText, TX3DNode(FField_protoText.ParentNode).Scene.NextEventTime)
      else
        FField_protoText.EventOut.Send(FBack_protoText, Time);
    end;
  end;
end;

function TScript35Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript35Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript35Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript35Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript35Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript35Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript35Script.JsSpeechCancel;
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

function TScript35Script.JsSetTimeout(const AKind: TScript35Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript35Script.JsClearTimeout(const AId: Integer);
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

function TScript35Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript35Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript35Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript35Script.Consume(const E: String);
begin
end;

procedure TScript35Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript35Script_JsTimer;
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
      TScript35Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript35Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript35Script.FieldToMFString(const Field: TX3DField): TScript35Script_MFStringArray;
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

function TScript35Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript35Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

procedure TScript35Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoScale', {$ifdef FPC}@{$endif}Set_protoScale);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoScale', {$ifdef FPC}@{$endif}Set_protoScale);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoParameterName', {$ifdef FPC}@{$endif}Set_protoParameterName);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoParameterName', {$ifdef FPC}@{$endif}Set_protoParameterName);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoScript', {$ifdef FPC}@{$endif}Set_protoScript);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoScript', {$ifdef FPC}@{$endif}Set_protoScript);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoValue', {$ifdef FPC}@{$endif}Set_protoValue);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoValue', {$ifdef FPC}@{$endif}Set_protoValue);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_protoText', {$ifdef FPC}@{$endif}Set_protoText);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'protoText', {$ifdef FPC}@{$endif}Set_protoText);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript35Script.OnNotif_set_protoScale(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoScale(Value, Time);
end;

procedure TScript35Script.Set_protoScale(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_protoScale.Seconds) and (Time.PlusTicks = FLastTime_set_protoScale.PlusTicks) then Exit;
  FLastTime_set_protoScale := Time;
  FprotoScale := (TSFFloat(Value)).Value;
  FDirty_protoScale := True;
  FlushOutputs(Time);
end;

procedure TScript35Script.OnNotif_set_protoParameterName(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoParameterName(Value, Time);
end;

procedure TScript35Script.Set_protoParameterName(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_protoParameterName.Seconds) and (Time.PlusTicks = FLastTime_set_protoParameterName.PlusTicks) then Exit;
  FLastTime_set_protoParameterName := Time;
  FprotoParameterName := (TSFString(Value)).Value;
  FDirty_protoParameterName := True;
  FlushOutputs(Time);
end;

procedure TScript35Script.OnNotif_set_protoScript(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoScript(Value, Time);
end;

procedure TScript35Script.Set_protoScript(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_protoScript.Seconds) and (Time.PlusTicks = FLastTime_set_protoScript.PlusTicks) then Exit;
  FLastTime_set_protoScript := Time;
  FprotoScript := (TSFNode(Value)).Value;
  FDirty_protoScript := True;
  FlushOutputs(Time);
end;

procedure TScript35Script.OnNotif_set_protoValue(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoValue(Value, Time);
end;

procedure TScript35Script.Set_protoValue(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_protoValue.Seconds) and (Time.PlusTicks = FLastTime_set_protoValue.PlusTicks) then Exit;
  FLastTime_set_protoValue := Time;
  FprotoValue := (TSFFloat(Value)).Value;
  FDirty_protoValue := True;
  FlushOutputs(Time);
end;

procedure TScript35Script.OnNotif_set_protoText(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_protoText(Value, Time);
end;

procedure TScript35Script.Set_protoText(Value: TX3DField; const Time: TX3DTime);
var
  _arg_value: TScript35Script_MFStringArray;
begin
  if (Time.Seconds = FLastTime_set_protoText.Seconds) and (Time.PlusTicks = FLastTime_set_protoText.PlusTicks) then Exit;
  FLastTime_set_protoText := Time;
  _arg_value := FieldToMFString(Value);
  FprotoText := _arg_value;
  FDirty_protoText := True;
  FlushOutputs(Time);
end;

procedure TScript35Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  _mf0: TScript35Script_MFStringArray;
begin
  Set_protoValue(nil, Time);
  SetLength(_mf0, 1);
  _mf0[0] := FprotoParameterName + '=' + JsToFixed(FprotoValue, 2);
  Set_protoText(nil, Time);
  SendNodeFloat(FprotoScript, FprotoParameterName, FprotoValue, Time);
  FlushOutputs(Time);
end;

constructor TScript89Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AField_coordIndexes: TMFInt32 = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_resolution: TSFInt32 = nil);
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
  FField_coordIndexes := nil;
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
  Fresolution := 0;
  FField_resolution := nil;
  FBack_resolution := TSFInt32.Create(nil, False, 'resolution', 0);
  FDirty_resolution := False;
  FLastTime_set_a := TX3DTime.Oldest;
  FLastTime_set_b := TX3DTime.Oldest;
  FLastTime_set_c := TX3DTime.Oldest;
  FLastTime_set_d := TX3DTime.Oldest;
  FLastTime_set_pdelta := TX3DTime.Oldest;
  FLastTime_set_tdelta := TX3DTime.Oldest;
  FLastTime_resolution := TX3DTime.Oldest;
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
  FField_coordIndexes := AField_coordIndexes;
  if AField_coordIndexes <> nil then
  begin
    SetLength(FcoordIndexes, AField_coordIndexes.Items.Count);
    for _i := 0 to AField_coordIndexes.Items.Count - 1 do
      FcoordIndexes[_i] := AField_coordIndexes.Items[_i];
  end;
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
  FField_resolution := AField_resolution;
  if AField_resolution <> nil then Fresolution := AField_resolution.Value;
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
  if FField_resolution <> nil then
    FField_resolution.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_resolution);
end;

class function TScript89Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript89Script;
begin
  Result := TScript89Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.FieldOrEvent('coordIndexes') as TMFInt32, AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat, AScriptNode.FieldOrEvent('resolution') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript89Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_a);
  FreeAndNil(FBack_b);
  FreeAndNil(FBack_c);
  FreeAndNil(FBack_d);
  FreeAndNil(FBack_pdelta);
  FreeAndNil(FBack_tdelta);
  FreeAndNil(FBack_resolution);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript89Script.Detach;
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
  if FField_resolution <> nil then
  begin
    FField_resolution.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_resolution);
    FField_resolution := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript89Script.FlushOutputs(const Time: TX3DTime);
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
    if FField_coordIndexes <> nil then
    begin
      FField_coordIndexes.Items.Clear;
      FBack_coordIndexes.Items.Clear;
      for _i := 0 to High(FcoordIndexes) do
      begin
        FField_coordIndexes.Items.Add(FcoordIndexes[_i]);
        FBack_coordIndexes.Items.Add(FcoordIndexes[_i]);
      end;
      if (FField_coordIndexes.ParentNode is TX3DNode) and (TX3DNode(FField_coordIndexes.ParentNode).Scene <> nil) then
        FField_coordIndexes.EventOut.Send(FBack_coordIndexes, TX3DNode(FField_coordIndexes.ParentNode).Scene.NextEventTime)
      else
        FField_coordIndexes.EventOut.Send(FBack_coordIndexes, Time);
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
  if FDirty_resolution then
  begin
    FDirty_resolution := False;
    if FField_resolution <> nil then
    begin
      FField_resolution.Value := Fresolution;
      FBack_resolution.Value := Fresolution;
      if (FField_resolution.ParentNode is TX3DNode) and (TX3DNode(FField_resolution.ParentNode).Scene <> nil) then
        FField_resolution.EventOut.Send(FBack_resolution, TX3DNode(FField_resolution.ParentNode).Scene.NextEventTime)
      else
        FField_resolution.EventOut.Send(FBack_resolution, Time);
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
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'resolution', {$ifdef FPC}@{$endif}Resolution);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_resolution', {$ifdef FPC}@{$endif}Resolution);
end;

procedure TScript89Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  arrIndex: Integer;
  i: Integer;
  j: Integer;
begin
  FScriptInitialized := True;
  GenerateCoordinates(Time);
  arrIndex := 0;
  for i := 0 to (Fresolution - 1) - 1 do
  begin
    for j := 0 to (Fresolution - 1) - 1 do
    begin
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := i * Fresolution + j;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := i * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := (i + 1) * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := (i + 1) * Fresolution + j;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := -1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
    end;
  end;
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_set_a(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_a(Value, Time);
end;

procedure TScript89Script.Set_a(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_a.Seconds) and (Time.PlusTicks = FLastTime_set_a.PlusTicks) then Exit;
  FLastTime_set_a := Time;
  Fa := (TSFFloat(Value)).Value;
  FDirty_a := True;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_set_b(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_b(Value, Time);
end;

procedure TScript89Script.Set_b(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_b.Seconds) and (Time.PlusTicks = FLastTime_set_b.PlusTicks) then Exit;
  FLastTime_set_b := Time;
  Fb := (TSFFloat(Value)).Value;
  FDirty_b := True;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_set_c(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_c(Value, Time);
end;

procedure TScript89Script.Set_c(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_c.Seconds) and (Time.PlusTicks = FLastTime_set_c.PlusTicks) then Exit;
  FLastTime_set_c := Time;
  Fc := (TSFFloat(Value)).Value;
  FDirty_c := True;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_set_d(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_d(Value, Time);
end;

procedure TScript89Script.Set_d(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_d.Seconds) and (Time.PlusTicks = FLastTime_set_d.PlusTicks) then Exit;
  FLastTime_set_d := Time;
  Fd := (TSFFloat(Value)).Value;
  FDirty_d := True;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_set_pdelta(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_pdelta(Value, Time);
end;

procedure TScript89Script.Set_pdelta(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_pdelta.Seconds) and (Time.PlusTicks = FLastTime_set_pdelta.PlusTicks) then Exit;
  FLastTime_set_pdelta := Time;
  Fpdelta := (TSFFloat(Value)).Value;
  FDirty_pdelta := True;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_set_tdelta(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_tdelta(Value, Time);
end;

procedure TScript89Script.Set_tdelta(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_tdelta.Seconds) and (Time.PlusTicks = FLastTime_set_tdelta.PlusTicks) then Exit;
  FLastTime_set_tdelta := Time;
  Ftdelta := (TSFFloat(Value)).Value;
  FDirty_tdelta := True;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.OnNotif_resolution(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Resolution(Value, Time);
end;

procedure TScript89Script.Resolution(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_resolution.Seconds) and (Time.PlusTicks = FLastTime_resolution.PlusTicks) then Exit;
  FLastTime_resolution := Time;
  Fresolution := (TSFInt32(Value)).Value;
  FDirty_resolution := True;
  Initialize(nil, Time);
  FlushOutputs(Time);
end;

procedure TScript89Script.GenerateCoordinates(const Time: TX3DTime);
var
  theta: Single;
  phi: Single;
  delta: Single;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
  rho: Single;
begin
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (Fresolution - 1);
  arrIndex := 0;
  for i := 0 to (Fresolution) - 1 do
  begin
    for j := 0 to (Fresolution) - 1 do
    begin
      rho := Fa + Fb * Cos(Fc * theta + Ftdelta) * Cos(Fd * phi + Fpdelta);
      if (System.Trunc(arrIndex)) >= Length(Fcoordinates) then SetLength(Fcoordinates, (System.Trunc(arrIndex)) + 1);
      Fcoordinates[System.Trunc(arrIndex)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      arrIndex := arrIndex + 1;
      FDirty_coordinates := True;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
end;

procedure TslidersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script35_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript35List);
    Prefix := 'Script35_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_protoScale=' + Prefix + 'set_protoScale' + LineEnding +
      'protoScale=' + Prefix + 'protoScale' + LineEnding +
      'set_protoParameterName=' + Prefix + 'set_protoParameterName' + LineEnding +
      'protoParameterName=' + Prefix + 'protoParameterName' + LineEnding +
      'set_protoScript=' + Prefix + 'set_protoScript' + LineEnding +
      'protoScript=' + Prefix + 'protoScript' + LineEnding +
      'set_protoValue=' + Prefix + 'set_protoValue' + LineEnding +
      'protoValue=' + Prefix + 'protoValue' + LineEnding +
      'set_protoText=' + Prefix + 'set_protoText' + LineEnding +
      'protoText=' + Prefix + 'protoText' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript35List, Idx + 1);
    CompiledScript35List[Idx] := TScript35Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script89_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript89List);
    Prefix := 'Script89_' + IntToStr(Idx) + '_';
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
      'tdelta=' + Prefix + 'tdelta' + LineEnding +
      'resolution=' + Prefix + 'resolution' + LineEnding +
      'set_resolution=' + Prefix + 'set_resolution']);
    SetLength(CompiledScript89List, Idx + 1);
    CompiledScript89List[Idx] := TScript89Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitslidersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'sliders.x3d';
X3D0.Meta['created'] := '8 August 2025';
X3D0.Meta['description'] := '*Bumpy flower with prototype sliders*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https://www.coderextreme.net/X3DJSONLD/src/main/data/sliders.x3d';
X3D0.Meta['license'] := 'license.html';
Group14 := TGroupNode.Create;
ProtoDeclare15 := CreateEmptyPrototype('SliderProto');
ProtoDeclare15.X3DName := 'SliderProto';
FieldVal17 := TSFVec3f.CreateUndefined(nil, True, 'sliderTranslation');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TMFString.Create(nil, True, 'textString', ['x=']);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFFloat.Create(nil, True, 'parameterScale', 15);
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFString.Create(nil, True, 'parameterName', 'x');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFNode.CreateUndefined(nil, True, 'orbScript');
end;

procedure InitslidersPart1;
begin
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl21);
Group23 := TGroupNode.Create;
Transform24 := TTransformNode.Create;
Transform24.X3DName := 'protoSlider';
Transform25 := TTransformNode.Create;
Transform25.X3DName := 'protoTransform';
Transform25.Translation := Vector3(0, 0, 0.1);
PlaneSensor26 := TPlaneSensorNode.Create;
PlaneSensor26.X3DName := 'protoSensor';
PlaneSensor26.Description := 'Grab with mouse to adjust slider';
PlaneSensor26.MaxPosition := Vector2(1, 0);
Transform25.FdChildren.Add(PlaneSensor26);
Transform27 := TTransformNode.Create;
TouchSensor28 := TTouchSensorNode.Create;
TouchSensor28.X3DName := 'protoTS';
TouchSensor28.Description := 'Maybe start dragging this?';
Transform27.FdChildren.Add(TouchSensor28);
Transform25.FdChildren.Add(Transform27);
Transform29 := TTransformNode.Create;
Shape30 := TShapeNode.Create;
Appearance31 := TAppearanceNode.Create;
Material32 := TMaterialNode.Create;
Appearance31.Material := Material32;
Shape30.Appearance := Appearance31;
Text33 := TTextNode.Create;
Text33.X3DName := 'protoText';
FontStyle34 := TFontStyleNode.Create;
FontStyle34.Style := fsBold;
FontStyle34.Size := 0.23;
Text33.FontStyle := FontStyle34;
Text33.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
Shape30.Geometry := Text33;
Transform29.FdChildren.Add(Shape30);
Transform25.FdChildren.Add(Transform29);
Transform24.FdChildren.Add(Transform25);
Transform24.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Group23.FdChildren.Add(Transform24);
end;

procedure InitslidersPart2;
begin
Script35 := TScriptNode.Create;
Script35.X3DName := 'protoValueTransformerScript';
FieldVal36 := TSFFloat.CreateUndefined(Script35, True, 'protoScale');
Script35.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFString.CreateUndefined(Script35, True, 'protoParameterName');
Script35.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFVec3f.CreateEvent(Script35, 'newTranslation', True);
Script35.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFNode.CreateUndefined(Script35, True, 'protoScript');
Script35.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.Create(Script35, True, 'protoValue', 1);
Script35.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TMFString.Create(Script35, True, 'protoText', ['1.0']);
Script35.AddCustomFieldOrEvent(FieldVal41);
Script35.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script35.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script35.FieldOrEvent('protoScript', True).IsClauseNamesAdd('orbScript');
Script35.SetUrl(['compiled:' + LineEnding +
  'set_protoScale=Script35_set_protoScale' + LineEnding +
  'protoScale=Script35_protoScale' + LineEnding +
  'set_protoParameterName=Script35_set_protoParameterName' + LineEnding +
  'protoParameterName=Script35_protoParameterName' + LineEnding +
  'set_protoScript=Script35_set_protoScript' + LineEnding +
  'protoScript=Script35_protoScript' + LineEnding +
  'set_protoValue=Script35_set_protoValue' + LineEnding +
  'protoValue=Script35_protoValue' + LineEnding +
  'set_protoText=Script35_set_protoText' + LineEnding +
  'protoText=Script35_protoText' + LineEnding +
  'newTranslation=Script35_newTranslation']);
Group23.FdChildren.Add(Script35);
ProtoDeclare15.Node.FdChildren.Add(Group23);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
ProtoDeclare15.Node.AddRoute(PlaneSensor26.AnyEvent('translation_changed', True), Transform25.FdTranslation.EventIn);
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
ProtoDeclare15.Node.AddRoute(PlaneSensor26.AnyEvent('translation_changed', True), FieldVal38);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.set_string }
ProtoDeclare15.Node.AddRoute(FieldVal41.EventOut, Text33.FdString.EventIn);
X3D0.AddPrototype(ProtoDeclare15);
LayerSet45 := TLayerSetNode.Create;
LayerSet45.ActiveLayer := 1;
LayerSet45.SetOrder([1, 2, 3]);
Layer46 := TLayerNode.Create;
NavigationInfo47 := TNavigationInfoNode.Create;
NavigationInfo47.SetType(['EXAMINE']);
NavigationInfo47.SetAvatarSize([0.25, 1.75, 0.75]);
Layer46.FdChildren.Add(NavigationInfo47);
DirectionalLight48 := TDirectionalLightNode.Create;
DirectionalLight48.AmbientIntensity := 0.2;
DirectionalLight48.Direction := Vector3(0, -1, 0);
Layer46.FdChildren.Add(DirectionalLight48);
DirectionalLight49 := TDirectionalLightNode.Create;
end;

procedure InitslidersPart3;
begin
DirectionalLight49.AmbientIntensity := 0.2;
DirectionalLight49.Direction := Vector3(-1, -0.1, -1);
Layer46.FdChildren.Add(DirectionalLight49);
Viewpoint50 := TViewpointNode.Create;
Viewpoint50.Description := 'My Overview';
Viewpoint50.Position := Vector3(0, 1.75, 60);
Viewpoint50.FieldOfView := 1.570796;
Layer46.FdChildren.Add(Viewpoint50);
Group51 := TGroupNode.Create;
Transform52 := TTransformNode.Create;
Transform52.Translation := Vector3(25, 0, 0);
Transform52.Rotation := Vector4(0, 0, -1, 1.57);
Shape53 := TShapeNode.Create;
Appearance54 := TAppearanceNode.Create;
Material55 := TMaterialNode.Create;
Material55.X3DName := 'RED';
Material55.DiffuseColor := Vector3(1, 0, 0);
Material55.EmissiveColor := Vector3(1, 0, 0);
Appearance54.Material := Material55;
Shape53.Appearance := Appearance54;
Cylinder56 := TCylinderNode.Create;
Cylinder56.X3DName := 'Shaft';
Cylinder56.Height := 50;
Cylinder56.Radius := 0.35;
Shape53.Geometry := Cylinder56;
Transform52.FdChildren.Add(Shape53);
Group51.FdChildren.Add(Transform52);
Transform57 := TTransformNode.Create;
Transform57.Translation := Vector3(50, 0, 0);
Transform57.Rotation := Vector4(0, 0, -1, 1.57);
Shape58 := TShapeNode.Create;
Appearance59 := TAppearanceNode.Create;
Appearance59.Material := Material55;
Shape58.Appearance := Appearance59;
Cone61 := TConeNode.Create;
Cone61.X3DName := 'Tip';
Cone61.Height := 3;
Cone61.BottomRadius := 0.8;
Shape58.Geometry := Cone61;
Transform57.FdChildren.Add(Shape58);
end;

procedure InitslidersPart4;
begin
Group51.FdChildren.Add(Transform57);
Transform62 := TTransformNode.Create;
Transform62.Translation := Vector3(0, 25, 0);
Shape63 := TShapeNode.Create;
Appearance64 := TAppearanceNode.Create;
Material65 := TMaterialNode.Create;
Material65.X3DName := 'GREEN';
Material65.DiffuseColor := Vector3(0, 1, 0);
Material65.EmissiveColor := Vector3(0, 1, 0);
Appearance64.Material := Material65;
Shape63.Appearance := Appearance64;
Shape63.Geometry := Cylinder56;
Transform62.FdChildren.Add(Shape63);
Group51.FdChildren.Add(Transform62);
Transform67 := TTransformNode.Create;
Transform67.Translation := Vector3(0, 50, 0);
Shape68 := TShapeNode.Create;
Appearance69 := TAppearanceNode.Create;
Appearance69.Material := Material65;
Shape68.Appearance := Appearance69;
Shape68.Geometry := Cone61;
Transform67.FdChildren.Add(Shape68);
Group51.FdChildren.Add(Transform67);
Transform72 := TTransformNode.Create;
Transform72.Translation := Vector3(0, 0, 25);
Transform72.Rotation := Vector4(1, 0, 0, 1.57);
Shape73 := TShapeNode.Create;
Appearance74 := TAppearanceNode.Create;
Material75 := TMaterialNode.Create;
Material75.X3DName := 'BLUE';
Material75.DiffuseColor := Vector3(0, 0, 1);
Material75.EmissiveColor := Vector3(0, 0, 1);
Appearance74.Material := Material75;
Shape73.Appearance := Appearance74;
Shape73.Geometry := Cylinder56;
Transform72.FdChildren.Add(Shape73);
Group51.FdChildren.Add(Transform72);
Transform77 := TTransformNode.Create;
Transform77.Translation := Vector3(0, 0, 50);
Transform77.Rotation := Vector4(1, 0, 0, 1.57);
end;

procedure InitslidersPart5;
begin
Shape78 := TShapeNode.Create;
Appearance79 := TAppearanceNode.Create;
Appearance79.Material := Material75;
Shape78.Appearance := Appearance79;
Shape78.Geometry := Cone61;
Transform77.FdChildren.Add(Shape78);
Group51.FdChildren.Add(Transform77);
Layer46.FdChildren.Add(Group51);
Transform82 := TTransformNode.Create;
Transform82.X3DName := 'FlowerTransform';
Transform83 := TTransformNode.Create;
Shape84 := TShapeNode.Create;
Appearance85 := TAppearanceNode.Create;
Material86 := TMaterialNode.Create;
Material86.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material86.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance85.Material := Material86;
Shape84.Appearance := Appearance85;
IndexedFaceSet87 := TIndexedFaceSetNode.Create;
IndexedFaceSet87.X3DName := 'Orbit';
IndexedFaceSet87.Convex := False;
Coordinate88 := TCoordinateNode.Create;
Coordinate88.X3DName := 'OrbitCoordinates';
IndexedFaceSet87.Coord := Coordinate88;
Shape84.Geometry := IndexedFaceSet87;
Transform83.FdChildren.Add(Shape84);
Transform82.FdChildren.Add(Transform83);
Layer46.FdChildren.Add(Transform82);
Script89 := TScriptNode.Create;
Script89.X3DName := 'OrbitScript';
FieldVal90 := TMFVec3f.CreateUndefined(Script89, True, 'coordinates');
Script89.AddCustomFieldOrEvent(FieldVal90);
FieldVal91 := TMFInt32.CreateUndefined(Script89, True, 'coordIndexes');
Script89.AddCustomFieldOrEvent(FieldVal91);
FieldVal92 := TSFFloat.Create(Script89, True, 'a', 5);
Script89.AddCustomFieldOrEvent(FieldVal92);
FieldVal93 := TSFFloat.Create(Script89, True, 'b', 5);
Script89.AddCustomFieldOrEvent(FieldVal93);
FieldVal94 := TSFFloat.Create(Script89, True, 'c', 5);
Script89.AddCustomFieldOrEvent(FieldVal94);
end;

procedure InitslidersPart6;
begin
FieldVal95 := TSFFloat.Create(Script89, True, 'd', 5);
Script89.AddCustomFieldOrEvent(FieldVal95);
FieldVal96 := TSFFloat.CreateUndefined(Script89, True, 'pdelta');
Script89.AddCustomFieldOrEvent(FieldVal96);
FieldVal97 := TSFFloat.CreateUndefined(Script89, True, 'tdelta');
Script89.AddCustomFieldOrEvent(FieldVal97);
FieldVal98 := TSFInt32.Create(Script89, True, 'resolution', 50);
Script89.AddCustomFieldOrEvent(FieldVal98);
Script89.SetUrl(['compiled:' + LineEnding +
  'initialize=Script89_initialize' + LineEnding +
  'set_a=Script89_set_a' + LineEnding +
  'a=Script89_a' + LineEnding +
  'set_b=Script89_set_b' + LineEnding +
  'b=Script89_b' + LineEnding +
  'set_c=Script89_set_c' + LineEnding +
  'c=Script89_c' + LineEnding +
  'set_d=Script89_set_d' + LineEnding +
  'd=Script89_d' + LineEnding +
  'set_pdelta=Script89_set_pdelta' + LineEnding +
  'pdelta=Script89_pdelta' + LineEnding +
  'set_tdelta=Script89_set_tdelta' + LineEnding +
  'tdelta=Script89_tdelta' + LineEnding +
  'resolution=Script89_resolution' + LineEnding +
  'set_resolution=Script89_set_resolution']);
Layer46.FdChildren.Add(Script89);
LayerSet45.FdLayers.Add(Layer46);
LayoutLayer99 := TLayoutLayerNode.Create;
Layout100 := TLayoutNode.Create;
Layout100.SetAlign(['LEFT', 'BOTTOM']);
Layout100.SetOffset([-0.2, 0.19]);
Layout100.SetSize([0.4, 0.6]);
LayoutLayer99.Layout := Layout100;
Viewport101 := TViewportNode.Create;
LayoutLayer99.FdViewport.Value := Viewport101;
Transform102 := TTransformNode.Create;
Transform102.Translation := Vector3(0, 0, -3);
Shape103 := TShapeNode.Create;
Appearance104 := TAppearanceNode.Create;
Material105 := TMaterialNode.Create;
Material105.DiffuseColor := Vector3(0, 0, 0);
Material105.Transparency := 0.7;
Appearance104.Material := Material105;
Shape103.Appearance := Appearance104;
Box106 := TBoxNode.Create;
Box106.Size := Vector3(100, 100, 0.02);
Shape103.Geometry := Box106;
Transform102.FdChildren.Add(Shape103);
LayoutLayer99.FdChildren.Add(Transform102);
Transform107 := TTransformNode.Create;
Transform107.X3DName := 'equationTransform';
Transform108 := TTransformNode.Create;
Transform108.Translation := Vector3(0, 0, -20);
Shape109 := TShapeNode.Create;
Appearance110 := TAppearanceNode.Create;
Material111 := TMaterialNode.Create;
end;

procedure InitslidersPart7;
begin
Material111.DiffuseColor := Vector3(1, 1, 0);
Appearance110.Material := Material111;
Shape109.Appearance := Appearance110;
Text112 := TTextNode.Create;
Text112.X3DName := 'equation';
Text112.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle113 := TFontStyleNode.Create;
FontStyle113.Size := 0.09;
Text112.FontStyle := FontStyle113;
Shape109.Geometry := Text112;
Transform108.FdChildren.Add(Shape109);
Transform107.FdChildren.Add(Transform108);
LayoutLayer99.FdChildren.Add(Transform107);
ProtoInstance114 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance114.X3DName := 'aPI';
if ProtoInstance114.Field('sliderTranslation') <> nil then (ProtoInstance114.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if ProtoInstance114.Field('textString') <> nil then (ProtoInstance114.Field('textString') as TMFString).Send(['a=']);
if ProtoInstance114.Field('parameterScale') <> nil then (ProtoInstance114.Field('parameterScale') as TSFFloat).Value := 30;
if ProtoInstance114.Field('parameterName') <> nil then (ProtoInstance114.Field('parameterName') as TSFString).Value := 'a';
if ProtoInstance114.Field('orbScript') <> nil then (ProtoInstance114.Field('orbScript') as TSFNode).Value := Script89;
ProtoInstance114Inst := ProtoInstance114.Instantiate;
LayoutLayer99.FdChildren.Add(ProtoInstance114Inst);
ProtoInstance121 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance121.X3DName := 'bPI';
if ProtoInstance121.Field('sliderTranslation') <> nil then (ProtoInstance121.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if ProtoInstance121.Field('textString') <> nil then (ProtoInstance121.Field('textString') as TMFString).Send(['b=']);
if ProtoInstance121.Field('parameterScale') <> nil then (ProtoInstance121.Field('parameterScale') as TSFFloat).Value := 30;
if ProtoInstance121.Field('parameterName') <> nil then (ProtoInstance121.Field('parameterName') as TSFString).Value := 'b';
if ProtoInstance121.Field('orbScript') <> nil then (ProtoInstance121.Field('orbScript') as TSFNode).Value := Script89;
ProtoInstance121Inst := ProtoInstance121.Instantiate;
LayoutLayer99.FdChildren.Add(ProtoInstance121Inst);
ProtoInstance128 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance128.X3DName := 'cPI';
if ProtoInstance128.Field('sliderTranslation') <> nil then (ProtoInstance128.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if ProtoInstance128.Field('textString') <> nil then (ProtoInstance128.Field('textString') as TMFString).Send(['c=']);
if ProtoInstance128.Field('parameterScale') <> nil then (ProtoInstance128.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance128.Field('parameterName') <> nil then (ProtoInstance128.Field('parameterName') as TSFString).Value := 'c';
if ProtoInstance128.Field('orbScript') <> nil then (ProtoInstance128.Field('orbScript') as TSFNode).Value := Script89;
ProtoInstance128Inst := ProtoInstance128.Instantiate;
LayoutLayer99.FdChildren.Add(ProtoInstance128Inst);
end;

procedure InitslidersPart8;
begin
ProtoInstance135 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance135.X3DName := 'dPI';
if ProtoInstance135.Field('sliderTranslation') <> nil then (ProtoInstance135.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if ProtoInstance135.Field('textString') <> nil then (ProtoInstance135.Field('textString') as TMFString).Send(['d=']);
if ProtoInstance135.Field('parameterScale') <> nil then (ProtoInstance135.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance135.Field('parameterName') <> nil then (ProtoInstance135.Field('parameterName') as TSFString).Value := 'd';
if ProtoInstance135.Field('orbScript') <> nil then (ProtoInstance135.Field('orbScript') as TSFNode).Value := Script89;
ProtoInstance135Inst := ProtoInstance135.Instantiate;
LayoutLayer99.FdChildren.Add(ProtoInstance135Inst);
ProtoInstance142 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance142.X3DName := 'tdeltaPI';
if ProtoInstance142.Field('sliderTranslation') <> nil then (ProtoInstance142.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if ProtoInstance142.Field('textString') <> nil then (ProtoInstance142.Field('textString') as TMFString).Send(['tdelta=']);
if ProtoInstance142.Field('parameterScale') <> nil then (ProtoInstance142.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance142.Field('parameterName') <> nil then (ProtoInstance142.Field('parameterName') as TSFString).Value := 'tdelta';
if ProtoInstance142.Field('orbScript') <> nil then (ProtoInstance142.Field('orbScript') as TSFNode).Value := Script89;
ProtoInstance142Inst := ProtoInstance142.Instantiate;
LayoutLayer99.FdChildren.Add(ProtoInstance142Inst);
ProtoInstance149 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance149.X3DName := 'pdeltaPI';
if ProtoInstance149.Field('sliderTranslation') <> nil then (ProtoInstance149.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if ProtoInstance149.Field('textString') <> nil then (ProtoInstance149.Field('textString') as TMFString).Send(['pdelta=']);
if ProtoInstance149.Field('parameterScale') <> nil then (ProtoInstance149.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance149.Field('parameterName') <> nil then (ProtoInstance149.Field('parameterName') as TSFString).Value := 'pdelta';
if ProtoInstance149.Field('orbScript') <> nil then (ProtoInstance149.Field('orbScript') as TSFNode).Value := Script89;
ProtoInstance149Inst := ProtoInstance149.Instantiate;
LayoutLayer99.FdChildren.Add(ProtoInstance149Inst);
LayerSet45.FdLayers.Add(LayoutLayer99);
Layer156 := TLayerNode.Create;
Viewpoint157 := TViewpointNode.Create;
Viewpoint157.Description := 'My Humanoids';
Viewpoint157.Position := Vector3(0, 1.75, 80);
Viewpoint157.FieldOfView := 1.570796;
Layer156.FdChildren.Add(Viewpoint157);
LayerSet45.FdLayers.Add(Layer156);
Group14.FdChildren.Add(LayerSet45);
{ ROUTE OrbitScript.coordIndexes_changed TO Orbit.set_coordIndex }
Group14.AddRoute(FieldVal91.EventOut, IndexedFaceSet87.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates_changed TO OrbitCoordinates.set_point }
Group14.AddRoute(FieldVal90.EventOut, Coordinate88.FdPoint.EventIn);
end;

procedure InitslidersPart9;
begin
X3D0.AddChildren([Group14]);
end;

function Createsliders: TX3DRootNode;
var
  Binder: TslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript35List) do
    FreeAndNil(CompiledScript35List[_i]);
  SetLength(CompiledScript35List, 0);
  for _i := 0 to High(CompiledScript89List) do
    FreeAndNil(CompiledScript89List[_i]);
  SetLength(CompiledScript89List, 0);
  InitslidersPart0;
  InitslidersPart1;
  InitslidersPart2;
  InitslidersPart3;
  InitslidersPart4;
  InitslidersPart5;
  InitslidersPart6;
  InitslidersPart7;
  InitslidersPart8;
  InitslidersPart9;
  Binder := TslidersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterslidersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript35List) do
  begin
    CompiledScript35List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript89List) do
  begin
    CompiledScript89List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript89List[_i].Initialized) then
      CompiledScript89List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript35List) do
  begin
    CompiledScript35List[_i].Detach;
    FreeAndNil(CompiledScript35List[_i]);
  end;
  SetLength(CompiledScript35List, 0);
  for _i := 0 to High(CompiledScript89List) do
  begin
    CompiledScript89List[_i].Detach;
    FreeAndNil(CompiledScript89List[_i]);
  end;
  SetLength(CompiledScript89List, 0);
end;

procedure UpdateslidersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript35List) do
    CompiledScript35List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript89List) do
    CompiledScript89List[_i].Update(SecondsPassed);
end;

function HandleKeyslidersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript35List) > 0 do
  begin
    FreeAndNil(CompiledScript35List[High(CompiledScript35List)]);
    SetLength(CompiledScript35List, Length(CompiledScript35List) - 1);
  end;
  while Length(CompiledScript89List) > 0 do
  begin
    FreeAndNil(CompiledScript89List[High(CompiledScript89List)]);
    SetLength(CompiledScript89List, Length(CompiledScript89List) - 1);
  end;
end.
