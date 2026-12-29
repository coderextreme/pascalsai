unit bumpyfreewrlsliders;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbumpyfreewrlsliders: TX3DRootNode;
procedure RegisterbumpyfreewrlslidersScripts(const Scene: TCastleSceneCore);
procedure DetachbumpyfreewrlslidersScripts;
procedure UpdatebumpyfreewrlslidersScripts(const SecondsPassed: Single);
function HandleKeybumpyfreewrlslidersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript135Script_JsTimerKind = (TScript135Script_tkSayLater, TScript135Script_tkDelayedBeep, TScript135Script_tkGeneric);
  TScript135Script_JsTimer = record
    Id: Integer;
    Kind: TScript135Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript135Script_JsTimerArray = array of TScript135Script_JsTimer;
  TScript135Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript135Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript135Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript135Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript135Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript135Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript135Script_MFStringArray = array of String;
  TScript135Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FparameterScale: Single;
    FField_parameterScale: TSFFloat;
    FBack_parameterScale: TSFFloat;
    FDirty_parameterScale: Boolean;
    FFlushing_parameterScale: Boolean;
    FprotoValue_changed: Single;
    FEvent_protoValue_changed: TX3DEvent;
    FBack_protoValue_changed: TSFFloat;
    FDirty_protoValue_changed: Boolean;
    FprotoNumber_changed: TScript135Script_MFStringArray;
    FEvent_protoNumber_changed: TX3DEvent;
    FBack_protoNumber_changed: TMFString;
    FDirty_protoNumber_changed: Boolean;
    FparameterName: String;
    FField_parameterName: TSFString;
    FBack_parameterName: TSFString;
    FDirty_parameterName: Boolean;
    FFlushing_parameterName: Boolean;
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
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    FFlushing_tdelta: Boolean;
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    FFlushing_pdelta: Boolean;
    FMasterGain: Single;
    FTimers: TScript135Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript135Script_JsBeepEvent;
    FOnSpeak: TScript135Script_JsSpeechEvent;
    FOnStopSpeech: TScript135Script_JsStopSpeechEvent;
    FOnSaveText: TScript135Script_JsSaveTextEvent;
    FOnApplyImport: TScript135Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript135Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
  public
    constructor Create(const AHandlerPrefix: String; const AField_parameterScale: TSFFloat = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoNumber_changed: TX3DEvent = nil; const AField_parameterName: TSFString = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript135Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript135Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript135Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript135Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript135Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript135Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TbumpyfreewrlslidersScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  LayerSet18: TLayerSetNode;
  Layer19: TLayerNode;
  NavigationInfo20: TNavigationInfoNode;
  DirectionalLight21: TDirectionalLightNode;
  DirectionalLight22: TDirectionalLightNode;
  Viewpoint23: TViewpointNode;
  Group24: TGroupNode;
  Transform25: TTransformNode;
  Shape26: TShapeNode;
  Cylinder27: TCylinderNode;
  Appearance28: TAppearanceNode;
  Material29: TMaterialNode;
  Transform30: TTransformNode;
  Shape31: TShapeNode;
  Cone32: TConeNode;
  Appearance33: TAppearanceNode;
  Transform35: TTransformNode;
  Shape36: TShapeNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Transform40: TTransformNode;
  Shape41: TShapeNode;
  Appearance43: TAppearanceNode;
  Transform45: TTransformNode;
  Shape46: TShapeNode;
  Appearance48: TAppearanceNode;
  Material49: TMaterialNode;
  Transform50: TTransformNode;
  Shape51: TShapeNode;
  Appearance53: TAppearanceNode;
  Transform55: TTransformNode;
  Background56: TBackgroundNode;
  Transform57: TTransformNode;
  Shape58: TShapeNode;
  Sphere59: TSphereNode;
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
  FieldVal70: TSFVec3f;
  FieldVal71: TSFInt32;
  FieldVal72: TSFFloat;
  FieldVal73: TSFFloat;
  FieldVal74: TSFFloat;
  FieldVal75: TSFFloat;
  FieldVal76: TSFFloat;
  FieldVal77: TSFFloat;
  FieldVal78: TSFFloat;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  ShaderPart81: TShaderPartNode;
  ShaderPart82: TShaderPartNode;
  DISEntityManager83: TDISEntityManagerNode;
  DISEntityTypeMapping84: TDISEntityTypeMappingNode;
  DISEntityTypeMapping85: TDISEntityTypeMappingNode;
  DISEntityTypeMapping86: TDISEntityTypeMappingNode;
  DISEntityTypeMapping87: TDISEntityTypeMappingNode;
  Collision88: TCollisionNode;
  Group89: TGroupNode;
  LayoutLayer92: TLayoutLayerNode;
  Transform93: TTransformNode;
  Shape94: TShapeNode;
  Appearance95: TAppearanceNode;
  Material96: TMaterialNode;
  Box97: TBoxNode;
  Transform98: TTransformNode;
  Transform99: TTransformNode;
  Shape100: TShapeNode;
  Text101: TTextNode;
  FontStyle102: TFontStyleNode;
  Appearance103: TAppearanceNode;
  Material104: TMaterialNode;
  ProtoDeclare105: TX3DPrototype;
  FieldDecl107: TX3DInterfaceDeclaration;
  FieldVal107: TSFVec3f;
  FieldDecl108: TX3DInterfaceDeclaration;
  FieldVal108: TSFVec3f;
  FieldDecl109: TX3DInterfaceDeclaration;
  FieldVal109: TSFVec3f;
  FieldDecl110: TX3DInterfaceDeclaration;
  FieldVal110: TSFVec3f;
  FieldDecl111: TX3DInterfaceDeclaration;
  FieldVal111: TMFString;
  FieldDecl112: TX3DInterfaceDeclaration;
  FieldVal112: TSFString;
  FieldDecl113: TX3DInterfaceDeclaration;
  FieldVal113: TSFFloat;
  FieldDecl114: TX3DInterfaceDeclaration;
  FieldVal114: TX3DEvent;
  Group116: TGroupNode;
  Transform117: TTransformNode;
  Transform118: TTransformNode;
  PlaneSensor119: TPlaneSensorNode;
  Transform120: TTransformNode;
  Transform121: TTransformNode;
  TouchSensor122: TTouchSensorNode;
  Transform123: TTransformNode;
  Shape124: TShapeNode;
  Text125: TTextNode;
  FontStyle126: TFontStyleNode;
  Appearance127: TAppearanceNode;
  Material128: TMaterialNode;
  Transform129: TTransformNode;
  Shape130: TShapeNode;
  Text131: TTextNode;
  FontStyle132: TFontStyleNode;
  Appearance133: TAppearanceNode;
  Material134: TMaterialNode;
  Script135: TScriptNode;
  FieldVal136: TSFFloat;
  FieldVal137: TX3DEvent;
  FieldVal138: TX3DEvent;
  FieldVal139: TX3DEvent;
  FieldVal140: TSFString;
  FieldVal141: TSFFloat;
  FieldVal142: TSFFloat;
  FieldVal143: TSFFloat;
  FieldVal144: TSFFloat;
  FieldVal145: TSFFloat;
  FieldVal146: TSFFloat;
  CompiledScript135List: array of TScript135Script;
  ProtoInstance150: TX3DPrototypeNode;
  ProtoInstance150Inst: TX3DNode;
  ProtoInstance158: TX3DPrototypeNode;
  ProtoInstance158Inst: TX3DNode;
  ProtoInstance166: TX3DPrototypeNode;
  ProtoInstance166Inst: TX3DNode;
  ProtoInstance174: TX3DPrototypeNode;
  ProtoInstance174Inst: TX3DNode;
  ProtoInstance182: TX3DPrototypeNode;
  ProtoInstance182Inst: TX3DNode;
  ProtoInstance190: TX3DPrototypeNode;
  ProtoInstance190Inst: TX3DNode;
  Layout204: TLayoutNode;
  Viewport205: TViewportNode;

constructor TScript135Script.Create(const AHandlerPrefix: String; const AField_parameterScale: TSFFloat = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoNumber_changed: TX3DEvent = nil; const AField_parameterName: TSFString = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FparameterScale := 0.0;
  FField_parameterScale := nil;
  FBack_parameterScale := TSFFloat.Create(nil, False, 'parameterScale', 0.0);
  FDirty_parameterScale := False;
  FFlushing_parameterScale := False;
  FprotoValue_changed := 0.0;
  FEvent_protoValue_changed := nil;
  FBack_protoValue_changed := TSFFloat.Create(nil, False, 'protoValue_changed', 0.0);
  FDirty_protoValue_changed := False;
  FprotoNumber_changed := nil;
  FEvent_protoNumber_changed := nil;
  FBack_protoNumber_changed := TMFString.CreateUndefined(nil, False, 'protoNumber_changed');
  FDirty_protoNumber_changed := False;
  FparameterName := '';
  FField_parameterName := nil;
  FBack_parameterName := TSFString.Create(nil, False, 'parameterName', '');
  FDirty_parameterName := False;
  FFlushing_parameterName := False;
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
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  FFlushing_tdelta := False;
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  FFlushing_pdelta := False;
  FField_parameterScale := AField_parameterScale;
  if AField_parameterScale <> nil then FparameterScale := AField_parameterScale.Value;
  FEvent_protoValue_changed := AEvent_protoValue_changed;
  FEvent_protoNumber_changed := AEvent_protoNumber_changed;
  FField_parameterName := AField_parameterName;
  if AField_parameterName <> nil then FparameterName := AField_parameterName.Value;
  FField_a := AField_a;
  if AField_a <> nil then Fa := AField_a.Value;
  FField_b := AField_b;
  if AField_b <> nil then Fb := AField_b.Value;
  FField_c := AField_c;
  if AField_c <> nil then Fc := AField_c.Value;
  FField_d := AField_d;
  if AField_d <> nil then Fd := AField_d.Value;
  FField_tdelta := AField_tdelta;
  if AField_tdelta <> nil then Ftdelta := AField_tdelta.Value;
  FField_pdelta := AField_pdelta;
  if AField_pdelta <> nil then Fpdelta := AField_pdelta.Value;
end;

class function TScript135Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript135Script;
begin
  Result := TScript135Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('parameterScale') as TSFFloat, AScriptNode.AnyEvent('protoValue_changed'), AScriptNode.AnyEvent('protoNumber_changed'), AScriptNode.FieldOrEvent('parameterName') as TSFString, AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript135Script.Destroy;
begin
  FreeAndNil(FBack_parameterScale);
  FreeAndNil(FBack_protoValue_changed);
  FreeAndNil(FBack_protoNumber_changed);
  FreeAndNil(FBack_parameterName);
  FreeAndNil(FBack_a);
  FreeAndNil(FBack_b);
  FreeAndNil(FBack_c);
  FreeAndNil(FBack_d);
  FreeAndNil(FBack_tdelta);
  FreeAndNil(FBack_pdelta);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript135Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript135Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_parameterScale then
  begin
    FDirty_parameterScale := False;
    if FField_parameterScale <> nil then
    begin
      FField_parameterScale.Value := FparameterScale;
      FBack_parameterScale.Value := FparameterScale;
      FFlushing_parameterScale := True;
      try
        if (FField_parameterScale.ParentNode is TX3DNode) and (TX3DNode(FField_parameterScale.ParentNode).Scene <> nil) then
          FField_parameterScale.EventOut.Send(FBack_parameterScale, TX3DNode(FField_parameterScale.ParentNode).Scene.NextEventTime)
        else
          FField_parameterScale.EventOut.Send(FBack_parameterScale, Time);
      finally
        FFlushing_parameterScale := False;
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
  if FDirty_protoNumber_changed then
  begin
    FDirty_protoNumber_changed := False;
    if FEvent_protoNumber_changed <> nil then
    begin
      FBack_protoNumber_changed.Items.Clear;
      for _i := 0 to High(FprotoNumber_changed) do FBack_protoNumber_changed.Items.Add(FprotoNumber_changed[_i]);
      FEvent_protoNumber_changed.Send(FBack_protoNumber_changed, Time);
    end;
  end;
  if FDirty_parameterName then
  begin
    FDirty_parameterName := False;
    if FField_parameterName <> nil then
    begin
      FField_parameterName.Value := FparameterName;
      FBack_parameterName.Value := FparameterName;
      FFlushing_parameterName := True;
      try
        if (FField_parameterName.ParentNode is TX3DNode) and (TX3DNode(FField_parameterName.ParentNode).Scene <> nil) then
          FField_parameterName.EventOut.Send(FBack_parameterName, TX3DNode(FField_parameterName.ParentNode).Scene.NextEventTime)
        else
          FField_parameterName.EventOut.Send(FBack_parameterName, Time);
      finally
        FFlushing_parameterName := False;
      end;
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
end;

function TScript135Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript135Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript135Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript135Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript135Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript135Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript135Script.JsSpeechCancel;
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

function TScript135Script.JsSetTimeout(const AKind: TScript135Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript135Script.JsClearTimeout(const AId: Integer);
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

function TScript135Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript135Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript135Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript135Script.Consume(const E: String);
begin
end;

procedure TScript135Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript135Script_JsTimer;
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
      TScript135Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript135Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript135Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript135Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript135Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  v: Single;
  _mf0: TScript135Script_MFStringArray;
begin
  if not (Value is TSFVec3f) then Exit;
  v := (TSFVec3f(Value)).Value.X * FparameterScale;
  WriteLn(v, (TSFVec3f(Value)).Value.X, FparameterScale, FparameterName);
  if FparameterName = 'a' then
  begin
    Fa := v;
    FDirty_a := True;
  end
  else if FparameterName = 'b' then
  begin
    Fb := v;
    FDirty_b := True;
  end
  else if FparameterName = 'c' then
  begin
    Fc := v;
    FDirty_c := True;
  end
  else if FparameterName = 'd' then
  begin
    Fd := v;
    FDirty_d := True;
  end
  else if FparameterName = 'pdelta' then
  begin
    Fpdelta := v;
    FDirty_pdelta := True;
  end
  else if FparameterName = 'tdelta' then
  begin
    Ftdelta := v;
    FDirty_tdelta := True;
  end;
  FprotoValue_changed := v;
  FDirty_protoValue_changed := True;
  SetLength(_mf0, 1);
  _mf0[0] := JsToFixed(v, 2);
  FprotoNumber_changed := _mf0;
  FDirty_protoNumber_changed := True;
  FlushOutputs(Time);
end;

procedure TbumpyfreewrlslidersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script135_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript135List);
    Prefix := 'Script135_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript135List, Idx + 1);
    CompiledScript135List[Idx] := TScript135Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbumpyfreewrlslidersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Shape'] := 4;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['DIS'] := 2;
X3D0.Meta['title'] := 'bumpyfreewrlsliders.x3d';
X3D0.Meta['description'] := 'Bumpy Orbitals with Sliders for FreeWRL';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https:/coderextreme.net/X3DJSONLD/src/main/data/bumpyfreewrlsliders.x3d';
X3D0.Meta['license'] := 'license.html';
{ LayerSet with two layers, navigation happens in layer 1 }
LayerSet18 := TLayerSetNode.Create;
LayerSet18.ActiveLayer := 1;
LayerSet18.SetOrder([1, 2]);
{ the first Layer contains the main scenery - "The Review of the Flower (DIS Multiuser)" }
{ the second layer contains the sliders that are moved with the user's display }
{ like a HUD (heads up display) }
Layer19 := TLayerNode.Create;
Layer19.Pickable := True;
{ basic nodes, which might be present in any scene }
NavigationInfo20 := TNavigationInfoNode.Create;
NavigationInfo20.SetType(['EXAMINE', 'FLY', 'LOOKAT', 'ANY']);
NavigationInfo20.SetAvatarSize([0.25, 1.75, 0.75]);
Layer19.FdChildren.Add(NavigationInfo20);
DirectionalLight21 := TDirectionalLightNode.Create;
DirectionalLight21.AmbientIntensity := 0.2;
DirectionalLight21.Direction := Vector3(0, -1, 0);
Layer19.FdChildren.Add(DirectionalLight21);
DirectionalLight22 := TDirectionalLightNode.Create;
DirectionalLight22.AmbientIntensity := 0.2;
DirectionalLight22.Direction := Vector3(-1, -0.1, -1);
end;

procedure InitbumpyfreewrlslidersPart1;
begin
Layer19.FdChildren.Add(DirectionalLight22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.Description := 'My Overview';
Viewpoint23.FieldOfView := 1.570796;
Viewpoint23.Position := Vector3(0, 1.75, 60);
Layer19.FdChildren.Add(Viewpoint23);
{ this group contains the red/green/blue 3D crosshair }
Group24 := TGroupNode.Create;
{ Arrow X }
Transform25 := TTransformNode.Create;
Transform25.Translation := Vector3(25, 0, 0);
Transform25.Rotation := Vector4(0, 0, -1, 1.57);
Shape26 := TShapeNode.Create;
Cylinder27 := TCylinderNode.Create;
Cylinder27.X3DName := 'Shaft';
Cylinder27.Radius := 0.35;
Cylinder27.Height := 50;
Shape26.Geometry := Cylinder27;
Appearance28 := TAppearanceNode.Create;
Material29 := TMaterialNode.Create;
Material29.X3DName := 'RED';
Material29.DiffuseColor := Vector3(1, 0, 0);
Material29.EmissiveColor := Vector3(1, 0, 0);
Appearance28.Material := Material29;
Shape26.Appearance := Appearance28;
Transform25.FdChildren.Add(Shape26);
Group24.FdChildren.Add(Transform25);
Transform30 := TTransformNode.Create;
Transform30.Translation := Vector3(50, 0, 0);
Transform30.Rotation := Vector4(0, 0, -1, 1.57);
Shape31 := TShapeNode.Create;
Cone32 := TConeNode.Create;
Cone32.X3DName := 'Tip';
Cone32.BottomRadius := 0.8;
Cone32.Height := 3;
Shape31.Geometry := Cone32;
Appearance33 := TAppearanceNode.Create;
Appearance33.Material := Material29;
Shape31.Appearance := Appearance33;
Transform30.FdChildren.Add(Shape31);
end;

procedure InitbumpyfreewrlslidersPart2;
begin
Group24.FdChildren.Add(Transform30);
{ Arrow Y }
Transform35 := TTransformNode.Create;
Transform35.Translation := Vector3(0, 25, 0);
Shape36 := TShapeNode.Create;
Shape36.Geometry := Cylinder27;
Appearance38 := TAppearanceNode.Create;
Material39 := TMaterialNode.Create;
Material39.X3DName := 'GREEN';
Material39.DiffuseColor := Vector3(0, 1, 0);
Material39.EmissiveColor := Vector3(0, 1, 0);
Appearance38.Material := Material39;
Shape36.Appearance := Appearance38;
Transform35.FdChildren.Add(Shape36);
Group24.FdChildren.Add(Transform35);
Transform40 := TTransformNode.Create;
Transform40.Translation := Vector3(0, 50, 0);
Shape41 := TShapeNode.Create;
Shape41.Geometry := Cone32;
Appearance43 := TAppearanceNode.Create;
Appearance43.Material := Material39;
Shape41.Appearance := Appearance43;
Transform40.FdChildren.Add(Shape41);
Group24.FdChildren.Add(Transform40);
{ Arrow Z }
Transform45 := TTransformNode.Create;
Transform45.Translation := Vector3(0, 0, 25);
Transform45.Rotation := Vector4(1, 0, 0, 1.57);
Shape46 := TShapeNode.Create;
Shape46.Geometry := Cylinder27;
Appearance48 := TAppearanceNode.Create;
Material49 := TMaterialNode.Create;
Material49.X3DName := 'BLUE';
Material49.DiffuseColor := Vector3(0, 0, 1);
Material49.EmissiveColor := Vector3(0, 0, 1);
Appearance48.Material := Material49;
Shape46.Appearance := Appearance48;
Transform45.FdChildren.Add(Shape46);
Group24.FdChildren.Add(Transform45);
Transform50 := TTransformNode.Create;
end;

procedure InitbumpyfreewrlslidersPart3;
begin
Transform50.Translation := Vector3(0, 0, 50);
Transform50.Rotation := Vector4(1, 0, 0, 1.57);
Shape51 := TShapeNode.Create;
Shape51.Geometry := Cone32;
Appearance53 := TAppearanceNode.Create;
Appearance53.Material := Material49;
Shape51.Appearance := Appearance53;
Transform50.FdChildren.Add(Shape51);
Group24.FdChildren.Add(Transform50);
Layer19.FdChildren.Add(Group24);
{ the model that is being reviewed by the users of this scene }
Transform55 := TTransformNode.Create;
Transform55.X3DName := 'FlowerTransform';
{ <Inline DEF="Flower" url='"bumpyfreewrl.x3d"' /> }
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background56 := TBackgroundNode.Create;
Background56.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background56.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background56.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background56.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background56.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background56.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Transform57 := TTransformNode.Create;
Shape58 := TShapeNode.Create;
Sphere59 := TSphereNode.Create;
Sphere59.Radius := 5;
Shape58.Geometry := Sphere59;
Appearance60 := TAppearanceNode.Create;
Material61 := TMaterialNode.Create;
Material61.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material61.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance60.Material := Material61;
ComposedCubeMapTexture62 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture62.X3DName := 'freewrlTexture';
ImageTexture63 := TImageTextureNode.Create;
ImageTexture63.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture62.Back := ImageTexture63;
ImageTexture64 := TImageTextureNode.Create;
ImageTexture64.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture62.Bottom := ImageTexture64;
end;

procedure InitbumpyfreewrlslidersPart4;
begin
ImageTexture65 := TImageTextureNode.Create;
ImageTexture65.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture62.Front := ImageTexture65;
ImageTexture66 := TImageTextureNode.Create;
ImageTexture66.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture62.Left := ImageTexture66;
ImageTexture67 := TImageTextureNode.Create;
ImageTexture67.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture62.Right := ImageTexture67;
ImageTexture68 := TImageTextureNode.Create;
ImageTexture68.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture62.Top := ImageTexture68;
Appearance60.Texture := ComposedCubeMapTexture62;
ComposedShader69 := TComposedShaderNode.Create;
ComposedShader69.X3DName := 'freewrlShader';
ComposedShader69.Language := slGLSL;
FieldVal70 := TSFVec3f.Create(ComposedShader69, False, 'chromaticDispersion', Vector3(0.98, 1, 1.033));
ComposedShader69.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFInt32.Create(ComposedShader69, False, 'fw_textureCoordGenType', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TSFFloat.Create(ComposedShader69, False, 'bias', 0.5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TSFFloat.Create(ComposedShader69, False, 'scale', 0.5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFFloat.Create(ComposedShader69, False, 'power', 2);
ComposedShader69.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFFloat.Create(ComposedShader69, True, 'a', 10);
ComposedShader69.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFFloat.Create(ComposedShader69, True, 'b', 1);
ComposedShader69.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFFloat.Create(ComposedShader69, True, 'c', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFFloat.Create(ComposedShader69, True, 'd', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.Create(ComposedShader69, True, 'tdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(ComposedShader69, True, 'pdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal80);
ShaderPart81 := TShaderPartNode.Create;
ShaderPart81.SetUrl(['../shaders/freewrl_flowers_chromatic2.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/freewrl_flowers_chromatic.vs']);
end;

procedure InitbumpyfreewrlslidersPart5;
begin
ShaderPart81.ShaderType := stVertex;
ComposedShader69.FdParts.Add(ShaderPart81);
ShaderPart82 := TShaderPartNode.Create;
ShaderPart82.SetUrl(['../shaders/freewrl.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/freewrl.fs']);
ShaderPart82.ShaderType := stFragment;
ComposedShader69.FdParts.Add(ShaderPart82);
Appearance60.FdShaders.Add(ComposedShader69);
Shape58.Appearance := Appearance60;
Transform57.FdChildren.Add(Shape58);
Transform55.FdChildren.Add(Transform57);
Layer19.FdChildren.Add(Transform55);
{ DIS multiuser facilities }
DISEntityManager83 := TDISEntityManagerNode.Create;
DISEntityManager83.X3DName := 'EntityManager';
DISEntityTypeMapping84 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping84.Category := 77;
DISEntityTypeMapping84.Specific := 1;
DISEntityTypeMapping84.SetUrl(['../data/Leif8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Leif8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping84);
DISEntityTypeMapping85 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping85.Category := 77;
DISEntityTypeMapping85.Specific := 2;
DISEntityTypeMapping85.SetUrl(['../data/Lily8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Lily8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping85);
DISEntityTypeMapping86 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping86.Category := 77;
DISEntityTypeMapping86.Specific := 3;
DISEntityTypeMapping86.SetUrl(['../data/Tufani8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Tufani8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping86);
DISEntityTypeMapping87 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping87.Category := 77;
DISEntityTypeMapping87.Specific := 4;
DISEntityTypeMapping87.SetUrl(['../data/Gramps8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Gramps8Final.x3d']);
DISEntityManager83.FdChildren.Add(DISEntityTypeMapping87);
Layer19.FdChildren.Add(DISEntityManager83);
Collision88 := TCollisionNode.Create;
Group89 := TGroupNode.Create;
Group89.X3DName := 'AvatarHolder';
Collision88.Proxy := Group89;
Layer19.FdChildren.Add(Collision88);
end;

procedure InitbumpyfreewrlslidersPart6;
begin
{ ROUTE EntityManager.addedEntities TO AvatarHolder.addChildren }
SafeAddRoute(Layer19, DISEntityManager83.EventAddedEntities, Group89.EventAddChildren);
{ ROUTE EntityManager.removedEntities TO AvatarHolder.removeChildren }
SafeAddRoute(Layer19, DISEntityManager83.EventRemovedEntities, Group89.EventRemoveChildren);
LayerSet18.FdLayers.Add(Layer19);
LayoutLayer92 := TLayoutLayerNode.Create;
LayoutLayer92.Pickable := True;
{ positioning the LayoutLayer }
{ clipping the LayoutLayer }
{ the content (children) of the LayoutLayer }
{ first, the slider for scaling the model }
Transform93 := TTransformNode.Create;
Transform93.Translation := Vector3(0, 0, -3);
Shape94 := TShapeNode.Create;
Appearance95 := TAppearanceNode.Create;
Material96 := TMaterialNode.Create;
Material96.DiffuseColor := Vector3(0.1, 0.1, 0.1);
Material96.Transparency := 1;
Appearance95.Material := Material96;
Shape94.Appearance := Appearance95;
Box97 := TBoxNode.Create;
Box97.Size := Vector3(100, 100, 0.02);
Shape94.Geometry := Box97;
Transform93.FdChildren.Add(Shape94);
LayoutLayer92.FdChildren.Add(Transform93);
Transform98 := TTransformNode.Create;
Transform98.X3DName := 'equationTransform';
Transform99 := TTransformNode.Create;
Transform99.Translation := Vector3(0, 0, -20);
Shape100 := TShapeNode.Create;
Text101 := TTextNode.Create;
Text101.X3DName := 'equation';
Text101.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle102 := TFontStyleNode.Create;
FontStyle102.Size := 0.09;
Text101.FontStyle := FontStyle102;
Shape100.Geometry := Text101;
Appearance103 := TAppearanceNode.Create;
Material104 := TMaterialNode.Create;
Material104.DiffuseColor := Vector3(0, 1, 1);
end;

procedure InitbumpyfreewrlslidersPart7;
begin
Appearance103.Material := Material104;
Shape100.Appearance := Appearance103;
Transform99.FdChildren.Add(Shape100);
Transform98.FdChildren.Add(Transform99);
LayoutLayer92.FdChildren.Add(Transform98);
ProtoDeclare105 := CreateEmptyPrototype('SliderProto');
ProtoDeclare105.X3DName := 'SliderProto';
FieldVal107 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl107 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl107.FieldOrEvent := FieldVal107;
FieldVal107.ParentInterfaceDeclaration := FieldDecl107;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl107);
FieldVal108 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl108 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl108.FieldOrEvent := FieldVal108;
FieldVal108.ParentInterfaceDeclaration := FieldDecl108;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl108);
FieldVal109 := TSFVec3f.Create(nil, True, 'sensorTranslation', Vector3(0, 0, 0));
FieldDecl109 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl109.FieldOrEvent := FieldVal109;
FieldVal109.ParentInterfaceDeclaration := FieldDecl109;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl109);
FieldVal110 := TSFVec3f.Create(nil, True, 'numberTranslation', Vector3(0.2, 0, 0));
FieldDecl110 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl110.FieldOrEvent := FieldVal110;
FieldVal110.ParentInterfaceDeclaration := FieldDecl110;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl110);
FieldVal111 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl111 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl111.FieldOrEvent := FieldVal111;
FieldVal111.ParentInterfaceDeclaration := FieldDecl111;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl111);
FieldVal112 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl112 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl112.FieldOrEvent := FieldVal112;
FieldVal112.ParentInterfaceDeclaration := FieldDecl112;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl112);
FieldVal113 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl113 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl113.FieldOrEvent := FieldVal113;
end;

procedure InitbumpyfreewrlslidersPart8;
begin
FieldVal113.ParentInterfaceDeclaration := FieldDecl113;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl113);
FieldVal114 := TSFFloat.CreateEvent(nil, 'value_changed', False);
FieldDecl114 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl114.FieldOrEvent := FieldVal114;
FieldVal114.ParentInterfaceDeclaration := FieldDecl114;
ProtoDeclare105.InterfaceDeclarations.Add(FieldDecl114);
Group116 := TGroupNode.Create;
Transform117 := TTransformNode.Create;
Transform117.X3DName := 'protoSlider';
Transform117.Translation := Vector3(0, 0.7, 0);
Transform117.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform118 := TTransformNode.Create;
Transform118.Translation := Vector3(0, 0, 0.1);
Transform118.FieldOrEvent('translation', True).IsClauseNamesAdd('transformTranslation');
PlaneSensor119 := TPlaneSensorNode.Create;
PlaneSensor119.X3DName := 'protoSensor';
PlaneSensor119.MaxPosition := Vector2(2, 0);
PlaneSensor119.FieldOrEvent('offset', True).IsClauseNamesAdd('sensorTranslation');
Transform118.FdChildren.Add(PlaneSensor119);
Transform120 := TTransformNode.Create;
Transform120.X3DName := 'protoTransform';
Transform121 := TTransformNode.Create;
Transform121.Translation := Vector3(0, 0, 0);
TouchSensor122 := TTouchSensorNode.Create;
TouchSensor122.X3DName := 'protoTS';
Transform121.FdChildren.Add(TouchSensor122);
Transform120.FdChildren.Add(Transform121);
Transform123 := TTransformNode.Create;
Shape124 := TShapeNode.Create;
Text125 := TTextNode.Create;
Text125.X3DName := 'protoText';
Text125.SetText(['a=']);
Text125.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
FontStyle126 := TFontStyleNode.Create;
FontStyle126.Style := fsBold;
FontStyle126.Size := 0.2;
Text125.FontStyle := FontStyle126;
Shape124.Geometry := Text125;
Appearance127 := TAppearanceNode.Create;
end;

procedure InitbumpyfreewrlslidersPart9;
begin
Material128 := TMaterialNode.Create;
Material128.DiffuseColor := Vector3(1, 1, 1);
Appearance127.Material := Material128;
Shape124.Appearance := Appearance127;
Transform123.FdChildren.Add(Shape124);
Transform129 := TTransformNode.Create;
Transform129.FieldOrEvent('translation', True).IsClauseNamesAdd('numberTranslation');
Shape130 := TShapeNode.Create;
Text131 := TTextNode.Create;
Text131.X3DName := 'protoNumber';
Text131.SetText(['0']);
FontStyle132 := TFontStyleNode.Create;
FontStyle132.Style := fsBold;
FontStyle132.Size := 0.2;
Text131.FontStyle := FontStyle132;
Shape130.Geometry := Text131;
Appearance133 := TAppearanceNode.Create;
Material134 := TMaterialNode.Create;
Material134.DiffuseColor := Vector3(1, 1, 1);
Appearance133.Material := Material134;
Shape130.Appearance := Appearance133;
Transform129.FdChildren.Add(Shape130);
Transform123.FdChildren.Add(Transform129);
Transform120.FdChildren.Add(Transform123);
Transform118.FdChildren.Add(Transform120);
Transform117.FdChildren.Add(Transform118);
Group116.FdChildren.Add(Transform117);
Script135 := TScriptNode.Create;
Script135.X3DName := 'protoValueTransformerScript';
FieldVal136 := TSFFloat.Create(Script135, True, 'parameterScale', 30);
Script135.AddCustomFieldOrEvent(FieldVal136);
FieldVal137 := TSFVec3f.CreateEvent(Script135, 'newTranslation', True);
Script135.AddCustomFieldOrEvent(FieldVal137);
FieldVal138 := TSFFloat.CreateEvent(Script135, 'protoValue_changed', False);
Script135.AddCustomFieldOrEvent(FieldVal138);
FieldVal139 := TMFString.CreateEvent(Script135, 'protoNumber_changed', False);
Script135.AddCustomFieldOrEvent(FieldVal139);
FieldVal140 := TSFString.CreateUndefined(Script135, True, 'parameterName');
Script135.AddCustomFieldOrEvent(FieldVal140);
FieldVal141 := TSFFloat.Create(Script135, True, 'a', 10);
end;

procedure InitbumpyfreewrlslidersPart10;
begin
Script135.AddCustomFieldOrEvent(FieldVal141);
FieldVal142 := TSFFloat.Create(Script135, True, 'b', 1);
Script135.AddCustomFieldOrEvent(FieldVal142);
FieldVal143 := TSFFloat.Create(Script135, True, 'c', 5);
Script135.AddCustomFieldOrEvent(FieldVal143);
FieldVal144 := TSFFloat.Create(Script135, True, 'd', 5);
Script135.AddCustomFieldOrEvent(FieldVal144);
FieldVal145 := TSFFloat.Create(Script135, True, 'tdelta', 0);
Script135.AddCustomFieldOrEvent(FieldVal145);
FieldVal146 := TSFFloat.Create(Script135, True, 'pdelta', 0);
Script135.AddCustomFieldOrEvent(FieldVal146);
Script135.FieldOrEvent('parameterScale', True).IsClauseNamesAdd('parameterScale');
Script135.FieldOrEvent('parameterName', True).IsClauseNamesAdd('parameterName');
Script135.FieldOrEvent('protoValue_changed', True).IsClauseNamesAdd('value_changed');
Script135.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script135_newTranslation']);
Group116.FdChildren.Add(Script135);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
SafeAddRoute(Group116, PlaneSensor119.AnyEvent('translation_changed', False), Transform120.AnyEvent('set_translation', False));
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
SafeAddRoute(Group116, PlaneSensor119.AnyEvent('translation_changed', False), FieldVal137);
{ ROUTE protoValueTransformerScript.protoNumber_changed TO protoNumber.string }
SafeAddRoute(Group116, FieldVal139, Text131.FdString.EventIn);
ProtoDeclare105.Node.FdChildren.Add(Group116);
X3D0.AddPrototype(ProtoDeclare105);
ProtoInstance150 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance150.X3DName := 'aPI';
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('sliderTranslation') <> nil) then (ProtoInstance150.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('transformTranslation') <> nil) then (ProtoInstance150.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('sensorTranslation') <> nil) then (ProtoInstance150.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('numberTranslation') <> nil) then (ProtoInstance150.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('textString') <> nil) then (ProtoInstance150.Field('textString') as TMFString).Send(['a=']);
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('parameterName') <> nil) then (ProtoInstance150.Field('parameterName') as TSFString).Value := 'a';
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('parameterScale') <> nil) then (ProtoInstance150.Field('parameterScale') as TSFFloat).Value := 30;
ProtoInstance150Inst := nil;
if ProtoInstance150 <> nil then
  try
    ProtoInstance150Inst := ProtoInstance150.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance150);
      ProtoInstance150Inst := nil;
    end;
  end;
if ProtoInstance150Inst <> nil then LayoutLayer92.FdChildren.Add(ProtoInstance150Inst);
ProtoInstance158 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance158.X3DName := 'bPI';
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('sliderTranslation') <> nil) then (ProtoInstance158.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('transformTranslation') <> nil) then (ProtoInstance158.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('sensorTranslation') <> nil) then (ProtoInstance158.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
end;

procedure InitbumpyfreewrlslidersPart11;
begin
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('numberTranslation') <> nil) then (ProtoInstance158.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('textString') <> nil) then (ProtoInstance158.Field('textString') as TMFString).Send(['b=']);
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('parameterName') <> nil) then (ProtoInstance158.Field('parameterName') as TSFString).Value := 'b';
if (ProtoInstance158 <> nil) and (ProtoInstance158.Field('parameterScale') <> nil) then (ProtoInstance158.Field('parameterScale') as TSFFloat).Value := 30;
ProtoInstance158Inst := nil;
if ProtoInstance158 <> nil then
  try
    ProtoInstance158Inst := ProtoInstance158.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance158);
      ProtoInstance158Inst := nil;
    end;
  end;
if ProtoInstance158Inst <> nil then LayoutLayer92.FdChildren.Add(ProtoInstance158Inst);
ProtoInstance166 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance166.X3DName := 'cPI';
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('sliderTranslation') <> nil) then (ProtoInstance166.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('transformTranslation') <> nil) then (ProtoInstance166.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('sensorTranslation') <> nil) then (ProtoInstance166.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('numberTranslation') <> nil) then (ProtoInstance166.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('textString') <> nil) then (ProtoInstance166.Field('textString') as TMFString).Send(['c=']);
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('parameterName') <> nil) then (ProtoInstance166.Field('parameterName') as TSFString).Value := 'c';
if (ProtoInstance166 <> nil) and (ProtoInstance166.Field('parameterScale') <> nil) then (ProtoInstance166.Field('parameterScale') as TSFFloat).Value := 20;
ProtoInstance166Inst := nil;
if ProtoInstance166 <> nil then
  try
    ProtoInstance166Inst := ProtoInstance166.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance166);
      ProtoInstance166Inst := nil;
    end;
  end;
if ProtoInstance166Inst <> nil then LayoutLayer92.FdChildren.Add(ProtoInstance166Inst);
ProtoInstance174 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance174.X3DName := 'dPI';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('sliderTranslation') <> nil) then (ProtoInstance174.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('transformTranslation') <> nil) then (ProtoInstance174.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('sensorTranslation') <> nil) then (ProtoInstance174.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('numberTranslation') <> nil) then (ProtoInstance174.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.3, 0, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('textString') <> nil) then (ProtoInstance174.Field('textString') as TMFString).Send(['d=']);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('parameterName') <> nil) then (ProtoInstance174.Field('parameterName') as TSFString).Value := 'd';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('parameterScale') <> nil) then (ProtoInstance174.Field('parameterScale') as TSFFloat).Value := 20;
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
if ProtoInstance174Inst <> nil then LayoutLayer92.FdChildren.Add(ProtoInstance174Inst);
ProtoInstance182 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
ProtoInstance182.X3DName := 'tdeltaPI';
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('sliderTranslation') <> nil) then (ProtoInstance182.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('transformTranslation') <> nil) then (ProtoInstance182.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('sensorTranslation') <> nil) then (ProtoInstance182.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('numberTranslation') <> nil) then (ProtoInstance182.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.8, 0, 0);
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('textString') <> nil) then (ProtoInstance182.Field('textString') as TMFString).Send(['tdelta=']);
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('parameterName') <> nil) then (ProtoInstance182.Field('parameterName') as TSFString).Value := 'tdelta';
if (ProtoInstance182 <> nil) and (ProtoInstance182.Field('parameterScale') <> nil) then (ProtoInstance182.Field('parameterScale') as TSFFloat).Value := 6.28;
ProtoInstance182Inst := nil;
if ProtoInstance182 <> nil then
  try
    ProtoInstance182Inst := ProtoInstance182.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance182);
      ProtoInstance182Inst := nil;
    end;
  end;
if ProtoInstance182Inst <> nil then LayoutLayer92.FdChildren.Add(ProtoInstance182Inst);
ProtoInstance190 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare105);
end;

procedure InitbumpyfreewrlslidersPart12;
begin
ProtoInstance190.X3DName := 'pdeltaPI';
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('sliderTranslation') <> nil) then (ProtoInstance190.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('transformTranslation') <> nil) then (ProtoInstance190.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('sensorTranslation') <> nil) then (ProtoInstance190.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('numberTranslation') <> nil) then (ProtoInstance190.Field('numberTranslation') as TSFVec3f).Value := Vector3(0.8, 0, 0);
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('textString') <> nil) then (ProtoInstance190.Field('textString') as TMFString).Send(['pdelta=']);
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('parameterName') <> nil) then (ProtoInstance190.Field('parameterName') as TSFString).Value := 'pdelta';
if (ProtoInstance190 <> nil) and (ProtoInstance190.Field('parameterScale') <> nil) then (ProtoInstance190.Field('parameterScale') as TSFFloat).Value := 6.28;
ProtoInstance190Inst := nil;
if ProtoInstance190 <> nil then
  try
    ProtoInstance190Inst := ProtoInstance190.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance190);
      ProtoInstance190Inst := nil;
    end;
  end;
if ProtoInstance190Inst <> nil then LayoutLayer92.FdChildren.Add(ProtoInstance190Inst);
{ ROUTE aPI.value_changed TO freewrlShader.a }
if ProtoInstance150 <> nil then SafeAddRoute(LayoutLayer92, ProtoInstance150.FieldOrEvent('value_changed'), FieldVal75.EventIn);
{ ROUTE bPI.value_changed TO freewrlShader.b }
if ProtoInstance158 <> nil then SafeAddRoute(LayoutLayer92, ProtoInstance158.FieldOrEvent('value_changed'), FieldVal76.EventIn);
{ ROUTE cPI.value_changed TO freewrlShader.c }
if ProtoInstance166 <> nil then SafeAddRoute(LayoutLayer92, ProtoInstance166.FieldOrEvent('value_changed'), FieldVal77.EventIn);
{ ROUTE dPI.value_changed TO freewrlShader.d }
if ProtoInstance174 <> nil then SafeAddRoute(LayoutLayer92, ProtoInstance174.FieldOrEvent('value_changed'), FieldVal78.EventIn);
{ ROUTE tdeltaPI.value_changed TO freewrlShader.tdelta }
if ProtoInstance182 <> nil then SafeAddRoute(LayoutLayer92, ProtoInstance182.FieldOrEvent('value_changed'), FieldVal79.EventIn);
{ ROUTE pdeltaPI.value_changed TO freewrlShader.pdelta }
if ProtoInstance190 <> nil then SafeAddRoute(LayoutLayer92, ProtoInstance190.FieldOrEvent('value_changed'), FieldVal80.EventIn);
Layout204 := TLayoutNode.Create;
Layout204.SetAlign(['LEFT', 'BOTTOM']);
Layout204.SetOffset([-0.5, 0]);
LayoutLayer92.Layout := Layout204;
Viewport205 := TViewportNode.Create;
LayoutLayer92.FdViewport.Value := Viewport205;
LayerSet18.FdLayers.Add(LayoutLayer92);
Layer19.FdChildren.Add(Background56);
X3D0.FdChildren.Add(LayerSet18);
end;

function Createbumpyfreewrlsliders: TX3DRootNode;
var
  Binder: TbumpyfreewrlslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript135List) do
    FreeAndNil(CompiledScript135List[_i]);
  SetLength(CompiledScript135List, 0);
  InitbumpyfreewrlslidersPart0;
  InitbumpyfreewrlslidersPart1;
  InitbumpyfreewrlslidersPart2;
  InitbumpyfreewrlslidersPart3;
  InitbumpyfreewrlslidersPart4;
  InitbumpyfreewrlslidersPart5;
  InitbumpyfreewrlslidersPart6;
  InitbumpyfreewrlslidersPart7;
  InitbumpyfreewrlslidersPart8;
  InitbumpyfreewrlslidersPart9;
  InitbumpyfreewrlslidersPart10;
  InitbumpyfreewrlslidersPart11;
  InitbumpyfreewrlslidersPart12;
  Binder := TbumpyfreewrlslidersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbumpyfreewrlslidersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript135List) do
  begin
    CompiledScript135List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachbumpyfreewrlslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript135List) do
  begin
    CompiledScript135List[_i].Detach;
    FreeAndNil(CompiledScript135List[_i]);
  end;
  SetLength(CompiledScript135List, 0);
end;

procedure UpdatebumpyfreewrlslidersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript135List) do
    CompiledScript135List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyfreewrlslidersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript135List) > 0 do
  begin
    FreeAndNil(CompiledScript135List[High(CompiledScript135List)]);
    SetLength(CompiledScript135List, Length(CompiledScript135List) - 1);
  end;
end.
