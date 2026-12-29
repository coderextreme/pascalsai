unit bumpyfreewrljsonverse;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createbumpyfreewrljsonverse: TX3DRootNode;
procedure RegisterbumpyfreewrljsonverseScripts(const Scene: TCastleSceneCore);
procedure DetachbumpyfreewrljsonverseScripts;
procedure UpdatebumpyfreewrljsonverseScripts(const SecondsPassed: Single);
function HandleKeybumpyfreewrljsonverseScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript97Script_JsTimerKind = (TScript97Script_tkSayLater, TScript97Script_tkDelayedBeep, TScript97Script_tkGeneric);
  TScript97Script_JsTimer = record
    Id: Integer;
    Kind: TScript97Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript97Script_JsTimerArray = array of TScript97Script_JsTimer;
  TScript97Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript97Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript97Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript97Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript97Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript97Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript97Script_MFVec3Array = array of TVector3;
  TScript97Script_MFInt32Array = array of Int32;
  TScript97Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript97Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FFlushing_coordinates: Boolean;
    FcoordIndexes: TScript97Script_MFInt32Array;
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
    FMasterGain: Single;
    FTimers: TScript97Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript97Script_JsBeepEvent;
    FOnSpeak: TScript97Script_JsSpeechEvent;
    FOnStopSpeech: TScript97Script_JsStopSpeechEvent;
    FOnSaveText: TScript97Script_JsSaveTextEvent;
    FOnApplyImport: TScript97Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript97Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript97Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript97Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript97Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript97Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript97Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript97Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript152Script_JsTimerKind = (TScript152Script_tkSayLater, TScript152Script_tkDelayedBeep, TScript152Script_tkGeneric);
  TScript152Script_JsTimer = record
    Id: Integer;
    Kind: TScript152Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript152Script_JsTimerArray = array of TScript152Script_JsTimer;
  TScript152Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript152Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript152Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript152Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript152Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript152Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript152Script_MFStringArray = array of String;
  TScript152Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FFlushing_protoScale: Boolean;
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
    FprotoText_changed: TScript152Script_MFStringArray;
    FEvent_protoText_changed: TX3DEvent;
    FBack_protoText_changed: TMFString;
    FDirty_protoText_changed: Boolean;
    FMasterGain: Single;
    FTimers: TScript152Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript152Script_JsBeepEvent;
    FOnSpeak: TScript152Script_JsSpeechEvent;
    FOnStopSpeech: TScript152Script_JsStopSpeechEvent;
    FOnSaveText: TScript152Script_JsSaveTextEvent;
    FOnApplyImport: TScript152Script_JsApplyImportEvent;
    FScene: TCastleSceneCore;
    FNamedKeys: array of String;
    FNamedNodes: array of TX3DNode;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript152Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function JsToFixed(const V: Double; const Digits: Integer): String;
    function X3DGetNamedNode(const AName: String): TX3DNode;
    function GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript152Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript152Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript152Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript152Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript152Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript152Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TbumpyfreewrljsonverseScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group30: TGroupNode;
  NavigationInfo31: TNavigationInfoNode;
  DirectionalLight32: TDirectionalLightNode;
  DirectionalLight33: TDirectionalLightNode;
  Viewpoint34: TViewpointNode;
  LayerSet35: TLayerSetNode;
  Layer36: TLayerNode;
  Group37: TGroupNode;
  Transform38: TTransformNode;
  Shape39: TShapeNode;
  Cylinder40: TCylinderNode;
  Appearance41: TAppearanceNode;
  Material42: TMaterialNode;
  Transform43: TTransformNode;
  Shape44: TShapeNode;
  Cone45: TConeNode;
  Appearance46: TAppearanceNode;
  Transform48: TTransformNode;
  Shape49: TShapeNode;
  Appearance51: TAppearanceNode;
  Material52: TMaterialNode;
  Transform53: TTransformNode;
  Shape54: TShapeNode;
  Appearance56: TAppearanceNode;
  Transform58: TTransformNode;
  Shape59: TShapeNode;
  Appearance61: TAppearanceNode;
  Material62: TMaterialNode;
  Transform63: TTransformNode;
  Shape64: TShapeNode;
  Appearance66: TAppearanceNode;
  Transform68: TTransformNode;
  Background69: TBackgroundNode;
  Transform70: TTransformNode;
  Shape71: TShapeNode;
  IndexedFaceSet72: TIndexedFaceSetNode;
  Coordinate73: TCoordinateNode;
  Appearance74: TAppearanceNode;
  Material75: TMaterialNode;
  ComposedCubeMapTexture76: TComposedCubeMapTextureNode;
  ImageTexture77: TImageTextureNode;
  ImageTexture78: TImageTextureNode;
  ImageTexture79: TImageTextureNode;
  ImageTexture80: TImageTextureNode;
  ImageTexture81: TImageTextureNode;
  ImageTexture82: TImageTextureNode;
  ComposedShader83: TComposedShaderNode;
  FieldVal84: TX3DEvent;
  FieldVal85: TX3DEvent;
  FieldVal86: TX3DEvent;
  FieldVal87: TX3DEvent;
  FieldVal88: TX3DEvent;
  FieldVal89: TSFFloat;
  FieldVal90: TSFFloat;
  FieldVal91: TSFFloat;
  FieldVal92: TSFFloat;
  FieldVal93: TSFFloat;
  FieldVal94: TSFFloat;
  ShaderPart95: TShaderPartNode;
  ShaderPart96: TShaderPartNode;
  Script97: TScriptNode;
  FieldVal98: TMFVec3f;
  FieldVal99: TX3DEvent;
  FieldVal100: TSFFloat;
  FieldVal101: TSFFloat;
  FieldVal102: TSFFloat;
  FieldVal103: TSFFloat;
  FieldVal104: TSFFloat;
  FieldVal105: TSFFloat;
  CompiledScript97List: array of TScript97Script;
  DISEntityManager108: TDISEntityManagerNode;
  DISEntityTypeMapping109: TDISEntityTypeMappingNode;
  DISEntityTypeMapping110: TDISEntityTypeMappingNode;
  DISEntityTypeMapping111: TDISEntityTypeMappingNode;
  DISEntityTypeMapping112: TDISEntityTypeMappingNode;
  Collision113: TCollisionNode;
  Group114: TGroupNode;
  LayoutLayer117: TLayoutLayerNode;
  Transform118: TTransformNode;
  Shape119: TShapeNode;
  Appearance120: TAppearanceNode;
  Material121: TMaterialNode;
  Box122: TBoxNode;
  Transform123: TTransformNode;
  Transform124: TTransformNode;
  Shape125: TShapeNode;
  Text126: TTextNode;
  FontStyle127: TFontStyleNode;
  Appearance128: TAppearanceNode;
  Material129: TMaterialNode;
  ProtoDeclare130: TX3DPrototype;
  FieldDecl132: TX3DInterfaceDeclaration;
  FieldVal132: TSFVec3f;
  FieldDecl133: TX3DInterfaceDeclaration;
  FieldVal133: TSFVec3f;
  FieldDecl134: TX3DInterfaceDeclaration;
  FieldVal134: TSFVec3f;
  FieldDecl135: TX3DInterfaceDeclaration;
  FieldVal135: TMFString;
  FieldDecl136: TX3DInterfaceDeclaration;
  FieldVal136: TSFFloat;
  FieldDecl137: TX3DInterfaceDeclaration;
  FieldVal137: TSFString;
  FieldDecl138: TX3DInterfaceDeclaration;
  FieldVal138: TSFNode;
  Group140: TGroupNode;
  Transform141: TTransformNode;
  Transform142: TTransformNode;
  PlaneSensor143: TPlaneSensorNode;
  Transform144: TTransformNode;
  TouchSensor145: TTouchSensorNode;
  Transform146: TTransformNode;
  Shape147: TShapeNode;
  Text148: TTextNode;
  FontStyle149: TFontStyleNode;
  Appearance150: TAppearanceNode;
  Material151: TMaterialNode;
  Script152: TScriptNode;
  FieldVal153: TSFFloat;
  FieldVal154: TSFString;
  FieldVal155: TSFNode;
  FieldVal156: TX3DEvent;
  FieldVal157: TX3DEvent;
  FieldVal158: TX3DEvent;
  CompiledScript152List: array of TScript152Script;
  ProtoInstance162: TX3DPrototypeNode;
  ProtoInstance162Inst: TX3DNode;
  ProtoInstance171: TX3DPrototypeNode;
  ProtoInstance171Inst: TX3DNode;
  ProtoInstance180: TX3DPrototypeNode;
  ProtoInstance180Inst: TX3DNode;
  ProtoInstance189: TX3DPrototypeNode;
  ProtoInstance189Inst: TX3DNode;
  ProtoInstance198: TX3DPrototypeNode;
  ProtoInstance198Inst: TX3DNode;
  ProtoInstance207: TX3DPrototypeNode;
  ProtoInstance207Inst: TX3DNode;
  Layout216: TLayoutNode;
  Viewport217: TViewportNode;

constructor TScript97Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil);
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
  FFlushing_coordinates := False;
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
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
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
end;

class function TScript97Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript97Script;
begin
  Result := TScript97Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript97Script.Destroy;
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

procedure TScript97Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript97Script.FlushOutputs(const Time: TX3DTime);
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
      FFlushing_coordinates := True;
      try
        if (FField_coordinates.ParentNode is TX3DNode) and (TX3DNode(FField_coordinates.ParentNode).Scene <> nil) then
          FField_coordinates.EventOut.Send(FBack_coordinates, TX3DNode(FField_coordinates.ParentNode).Scene.NextEventTime)
        else
          FField_coordinates.EventOut.Send(FBack_coordinates, Time);
      finally
        FFlushing_coordinates := False;
      end;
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

function TScript97Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript97Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript97Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript97Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript97Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript97Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript97Script.JsSpeechCancel;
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

function TScript97Script.JsSetTimeout(const AKind: TScript97Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript97Script.JsClearTimeout(const AId: Integer);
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

function TScript97Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript97Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript97Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript97Script.Consume(const E: String);
begin
end;

procedure TScript97Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript97Script_JsTimer;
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
      TScript97Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript97Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript97Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript97Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  theta: Single;
  phi: Single;
  delta: Single;
  crds: TScript97Script_MFVec3Array;
  vecCount: Integer;
  i: Integer;
  j: Integer;
  rho: Single;
  cis: TScript97Script_MFInt32Array;
  intCount: Integer;
begin
  FScriptInitialized := True;
  resolution := 100;
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (resolution - 1);
  crds := nil;
  vecCount := 0;
  for i := 0 to (resolution) - 1 do
  begin
    for j := 0 to (resolution) - 1 do
    begin
      rho := Fa + Fb * Cos(Fc * theta + Ftdelta) * Cos(Fd * phi + Fpdelta);
      if (vecCount) >= Length(crds) then SetLength(crds, (vecCount) + 1);
      crds[vecCount] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      vecCount := vecCount + 1;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := crds;
  FDirty_coordinates := True;
  cis := nil;
  intCount := 0;
  for i := 0 to (resolution - 1) - 1 do
  begin
    for j := 0 to (resolution - 1) - 1 do
    begin
      if (System.Trunc(intCount)) >= Length(cis) then SetLength(cis, (System.Trunc(intCount)) + 1);
      cis[System.Trunc(intCount)] := i * resolution + j;
      intCount := intCount + 1;
      if (System.Trunc(intCount)) >= Length(cis) then SetLength(cis, (System.Trunc(intCount)) + 1);
      cis[System.Trunc(intCount)] := i * resolution + j + 1;
      intCount := intCount + 1;
      if (System.Trunc(intCount)) >= Length(cis) then SetLength(cis, (System.Trunc(intCount)) + 1);
      cis[System.Trunc(intCount)] := (i + 1) * resolution + j + 1;
      intCount := intCount + 1;
      if (System.Trunc(intCount)) >= Length(cis) then SetLength(cis, (System.Trunc(intCount)) + 1);
      cis[System.Trunc(intCount)] := (i + 1) * resolution + j;
      intCount := intCount + 1;
      if (System.Trunc(intCount)) >= Length(cis) then SetLength(cis, (System.Trunc(intCount)) + 1);
      cis[System.Trunc(intCount)] := -1;
      intCount := intCount + 1;
    end;
  end;
  FcoordIndexes := cis;
  FDirty_coordIndexes := True;
  FlushOutputs(Time);
end;

constructor TScript152Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_protoParameterName: TSFString = nil; const AField_shader: TSFNode = nil; const AEvent_protoValue_changed: TX3DEvent = nil; const AEvent_protoText_changed: TX3DEvent = nil);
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
  FScene := nil;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
  FField_protoParameterName := AField_protoParameterName;
  if AField_protoParameterName <> nil then FprotoParameterName := AField_protoParameterName.Value;
  FField_shader := AField_shader;
  if AField_shader <> nil then Fshader := AField_shader.Value;
  FEvent_protoValue_changed := AEvent_protoValue_changed;
  FEvent_protoText_changed := AEvent_protoText_changed;
end;

class function TScript152Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript152Script;
begin
  Result := TScript152Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('shader') as TSFNode, AScriptNode.AnyEvent('protoValue_changed'), AScriptNode.AnyEvent('protoText_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript152Script.Destroy;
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

procedure TScript152Script.Detach;
begin
  FScriptNode := nil;
  FScene := nil;
    SetLength(FTimers, 0);
end;

procedure TScript152Script.FlushOutputs(const Time: TX3DTime);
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

function TScript152Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript152Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript152Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript152Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript152Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript152Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript152Script.JsSpeechCancel;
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

function TScript152Script.JsSetTimeout(const AKind: TScript152Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript152Script.JsClearTimeout(const AId: Integer);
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

function TScript152Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript152Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript152Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript152Script.Consume(const E: String);
begin
end;

procedure TScript152Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript152Script_JsTimer;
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
      TScript152Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript152Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript152Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

function TScript152Script.X3DGetNamedNode(const AName: String): TX3DNode;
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

function TScript152Script.GetNodeMFFloatItem(const Node: TX3DNode; const FieldName: String; const Idx: Integer): Single;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := 0.0;
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if (FOE is TMFFloat) and (Idx >= 0) and (Idx < TMFFloat(FOE).Items.Count) then
    Result := TMFFloat(FOE).Items[Idx];
end;

procedure TScript152Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript152Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  FScene := Scene;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript152Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  orientation: Single;
  ps: TX3DNode;
  t: TX3DNode;
  txt: TX3DNode;
  stringField: Single;
  L_label: String;
  _mf0: TScript152Script_MFStringArray;
  _mf1: TScript152Script_MFStringArray;
begin
  if not (Value is TSFVec3f) then Exit;
  'use strict';
  FprotoValue_changed := (TSFVec3f(Value)).Value.X * FprotoScale;
  FDirty_protoValue_changed := True;
  SetLength(_mf0, 1);
  _mf0[0] := FprotoParameterName + '=' + JsToFixed(FprotoValue_changed, 2);
  FprotoText_changed := _mf0;
  FDirty_protoText_changed := True;
  orientation := (TSFVec3f(Value)).Value.X;
  ps := X3DGetNamedNode('protoSensor');
  t := X3DGetNamedNode('protoTransform');
  txt := X3DGetNamedNode('protoText');
  if ((Fshader) <> nil) then
  begin
    Fshader.getField(FprotoParameterName).setValue(orientation * FprotoScale);
  end;
  if ((txt) <> nil) then
  begin
    stringField := txt.getField('string');
    L_label := FprotoParameterName;
    SetLength(_mf1, 1);
    _mf1[0] := L_label + '=' + JsToFixed(orientation * FprotoScale, 2);
    stringField.setValue(_mf1);
  end;
  if ((ps) <> nil) then
  begin
    SendNodeVec3(ps, 'offset', Vector3(orientation, GetNodeMFFloatItem(ps, 'offset', 1), GetNodeMFFloatItem(ps, 'offset', 2)), Time);
  end;
  if ((t) <> nil) then
  begin
    SendNodeVec3(t, 'translation', Vector3(orientation, GetNodeMFFloatItem(t, 'translation', 1), GetNodeMFFloatItem(t, 'translation', 2)), Time);
  end;
  FlushOutputs(Time);
end;

procedure TbumpyfreewrljsonverseScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script97_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript97List);
    Prefix := 'Script97_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript97List, Idx + 1);
    CompiledScript97List[Idx] := TScript97Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script152_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript152List);
    Prefix := 'Script152_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript152List, Idx + 1);
    CompiledScript152List[Idx] := TScript152Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbumpyfreewrljsonversePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
{ <component name='Shape' level='4'></component> }
{ Additional authoring resources for meta-tags: http://www.dublincore.org/documents/dcmi-terms http://www.dublincore.org/documents/dces https://www.w3.org/TR/html4/struct/global.html#h-7.4.4 http://vancouver-webpages.com/META http://vancouver-webpages.com/META/about-mk-metas2.html Additional authoring resources for language codes: ftp://ftp.isi.edu/in-notes/bcp/bcp47.txt http://www.loc.gov/standards/iso639-2/langhome.html http://www.iana.org/numbers.html#L }
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Components['DIS'] := 2;
X3D0.Meta['title'] := 'bumpyfreewrljsonverse.x3d';
X3D0.Meta['description'] := '*enter description here, short-sentence summaries preferred*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['translator'] := '*if manually translating VRML-to-X3D, enter name of person translating here*';
X3D0.Meta['created'] := '*enter date of initial version here*';
X3D0.Meta['translated'] := '*enter date of translation here*';
X3D0.Meta['modified'] := '*enter date of latest revision here*';
X3D0.Meta['version'] := '*enter version here, if any*';
X3D0.Meta['reference'] := '*enter reference citation or relative/online url here*';
X3D0.Meta['reference'] := '*enter additional url/bibliographic reference information here*';
X3D0.Meta['requires'] := '*enter reference resource here if required to support function, delivery, or coherence of content*';
X3D0.Meta['drawing'] := '*enter drawing filename/url here*';
X3D0.Meta['MovingImage'] := '*enter movie filename/url here*';
X3D0.Meta['photo'] := '*enter photo filename/url here*';
X3D0.Meta['subject'] := '*enter subject keywords here*';
X3D0.Meta['accessRights'] := '*enter permission statements or url here*';
X3D0.Meta['identifier'] := '*enter online Uniform Resource Identifier (URI) or Uniform Resource Locator (URL) address for this file here*';
X3D0.Meta['generator'] := 'PSPad, http://www.pspad.com/';
X3D0.Meta['license'] := 'license.html';
{ "The Flower Review (TPREV)", a simple MU scene using DIS Sensor Event Distribution, }
{ It is assumed the reviewers (users) have a non-X3D voice channel (e.g. TeamSpeak) }
{ open for their "discussion about the teapot" }
Group30 := TGroupNode.Create;
{ basic nodes, which might be present in any scene }
NavigationInfo31 := TNavigationInfoNode.Create;
end;

procedure InitbumpyfreewrljsonversePart1;
begin
NavigationInfo31.SetType(['EXAMINE']);
NavigationInfo31.SetAvatarSize([0.25, 1.75, 0.75]);
DirectionalLight32 := TDirectionalLightNode.Create;
DirectionalLight32.AmbientIntensity := 0.2;
DirectionalLight32.Direction := Vector3(0, -1, 0);
Group30.FdChildren.Add(DirectionalLight32);
DirectionalLight33 := TDirectionalLightNode.Create;
DirectionalLight33.AmbientIntensity := 0.2;
DirectionalLight33.Direction := Vector3(-1, -0.1, -1);
Group30.FdChildren.Add(DirectionalLight33);
Viewpoint34 := TViewpointNode.Create;
Viewpoint34.Description := 'My Overview';
Viewpoint34.FieldOfView := 1.570796;
Viewpoint34.Position := Vector3(0, 1.75, 60);
Group30.FdChildren.Add(Viewpoint34);
{ LayerSet with two layers, navigation happens in layer 1 }
LayerSet35 := TLayerSetNode.Create;
LayerSet35.ActiveLayer := 1;
LayerSet35.SetOrder([1, 2]);
{ the first Layer contains the main scenery - "The Review of the Flower (DIS Multiuser)" }
{ the second layer contains the sliders that are moved with the user's display }
{ like a HUD (heads up display) }
Layer36 := TLayerNode.Create;
Layer36.Pickable := True;
Layer36.SetObjectType(['ALL']);
{ this group contains the red/green/blue 3D crosshair }
Group37 := TGroupNode.Create;
{ Arrow X }
Transform38 := TTransformNode.Create;
Transform38.Translation := Vector3(25, 0, 0);
Transform38.Rotation := Vector4(0, 0, -1, 1.57);
Shape39 := TShapeNode.Create;
Cylinder40 := TCylinderNode.Create;
Cylinder40.X3DName := 'Shaft';
Cylinder40.Radius := 0.35;
Cylinder40.Height := 50;
Shape39.Geometry := Cylinder40;
Appearance41 := TAppearanceNode.Create;
Material42 := TMaterialNode.Create;
Material42.X3DName := 'RED';
end;

procedure InitbumpyfreewrljsonversePart2;
begin
Material42.DiffuseColor := Vector3(1, 0, 0);
Material42.EmissiveColor := Vector3(1, 0, 0);
Appearance41.Material := Material42;
Shape39.Appearance := Appearance41;
Transform38.FdChildren.Add(Shape39);
Group37.FdChildren.Add(Transform38);
Transform43 := TTransformNode.Create;
Transform43.Translation := Vector3(50, 0, 0);
Transform43.Rotation := Vector4(0, 0, -1, 1.57);
Shape44 := TShapeNode.Create;
Cone45 := TConeNode.Create;
Cone45.X3DName := 'Tip';
Cone45.BottomRadius := 0.8;
Cone45.Height := 3;
Shape44.Geometry := Cone45;
Appearance46 := TAppearanceNode.Create;
Appearance46.Material := Material42;
Shape44.Appearance := Appearance46;
Transform43.FdChildren.Add(Shape44);
Group37.FdChildren.Add(Transform43);
{ Arrow Y }
Transform48 := TTransformNode.Create;
Transform48.Translation := Vector3(0, 25, 0);
Shape49 := TShapeNode.Create;
Shape49.Geometry := Cylinder40;
Appearance51 := TAppearanceNode.Create;
Material52 := TMaterialNode.Create;
Material52.X3DName := 'GREEN';
Material52.DiffuseColor := Vector3(0, 1, 0);
Material52.EmissiveColor := Vector3(0, 1, 0);
Appearance51.Material := Material52;
Shape49.Appearance := Appearance51;
Transform48.FdChildren.Add(Shape49);
Group37.FdChildren.Add(Transform48);
Transform53 := TTransformNode.Create;
Transform53.Translation := Vector3(0, 50, 0);
Shape54 := TShapeNode.Create;
Shape54.Geometry := Cone45;
Appearance56 := TAppearanceNode.Create;
Appearance56.Material := Material52;
end;

procedure InitbumpyfreewrljsonversePart3;
begin
Shape54.Appearance := Appearance56;
Transform53.FdChildren.Add(Shape54);
Group37.FdChildren.Add(Transform53);
{ Arrow Z }
Transform58 := TTransformNode.Create;
Transform58.Translation := Vector3(0, 0, 25);
Transform58.Rotation := Vector4(1, 0, 0, 1.57);
Shape59 := TShapeNode.Create;
Shape59.Geometry := Cylinder40;
Appearance61 := TAppearanceNode.Create;
Material62 := TMaterialNode.Create;
Material62.X3DName := 'BLUE';
Material62.DiffuseColor := Vector3(0, 0, 1);
Material62.EmissiveColor := Vector3(0, 0, 1);
Appearance61.Material := Material62;
Shape59.Appearance := Appearance61;
Transform58.FdChildren.Add(Shape59);
Group37.FdChildren.Add(Transform58);
Transform63 := TTransformNode.Create;
Transform63.Translation := Vector3(0, 0, 50);
Transform63.Rotation := Vector4(1, 0, 0, 1.57);
Shape64 := TShapeNode.Create;
Shape64.Geometry := Cone45;
Appearance66 := TAppearanceNode.Create;
Appearance66.Material := Material62;
Shape64.Appearance := Appearance66;
Transform63.FdChildren.Add(Shape64);
Group37.FdChildren.Add(Transform63);
Layer36.FdChildren.Add(Group37);
{ the model that is being reviewed by the users of this scene }
Transform68 := TTransformNode.Create;
Transform68.X3DName := 'FlowerTransform';
{ <Inline DEF="Flower" url='"bumpyfreewrl.x3d"' /> }
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background69 := TBackgroundNode.Create;
Background69.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background69.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background69.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background69.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background69.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
end;

procedure InitbumpyfreewrljsonversePart4;
begin
Background69.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Transform70 := TTransformNode.Create;
Shape71 := TShapeNode.Create;
{ <Sphere radius='40'></Sphere> }
IndexedFaceSet72 := TIndexedFaceSetNode.Create;
IndexedFaceSet72.Convex := False;
IndexedFaceSet72.X3DName := 'Orbit';
Coordinate73 := TCoordinateNode.Create;
Coordinate73.X3DName := 'OrbitCoordinates';
IndexedFaceSet72.Coord := Coordinate73;
Shape71.Geometry := IndexedFaceSet72;
Appearance74 := TAppearanceNode.Create;
Material75 := TMaterialNode.Create;
Material75.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material75.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance74.Material := Material75;
ComposedCubeMapTexture76 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture76.X3DName := 'texture';
ImageTexture77 := TImageTextureNode.Create;
ImageTexture77.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture76.Back := ImageTexture77;
ImageTexture78 := TImageTextureNode.Create;
ImageTexture78.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture76.Bottom := ImageTexture78;
ImageTexture79 := TImageTextureNode.Create;
ImageTexture79.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture76.Front := ImageTexture79;
ImageTexture80 := TImageTextureNode.Create;
ImageTexture80.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture76.Left := ImageTexture80;
ImageTexture81 := TImageTextureNode.Create;
ImageTexture81.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture76.Right := ImageTexture81;
ImageTexture82 := TImageTextureNode.Create;
ImageTexture82.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture76.Top := ImageTexture82;
Appearance74.Texture := ComposedCubeMapTexture76;
ComposedShader83 := TComposedShaderNode.Create;
ComposedShader83.X3DName := 'freewrlShader';
ComposedShader83.Language := slGLSL;
end;

procedure InitbumpyfreewrljsonversePart5;
begin
FieldVal84 := TSFVec3f.CreateEvent(ComposedShader83, 'chromaticDispersion', True);
ComposedShader83.AddCustomFieldOrEvent(FieldVal84);
FieldVal85 := TSFInt32.CreateEvent(ComposedShader83, 'fw_textureCoordGenType', True);
ComposedShader83.AddCustomFieldOrEvent(FieldVal85);
FieldVal86 := TSFFloat.CreateEvent(ComposedShader83, 'bias', True);
ComposedShader83.AddCustomFieldOrEvent(FieldVal86);
FieldVal87 := TSFFloat.CreateEvent(ComposedShader83, 'scale', True);
ComposedShader83.AddCustomFieldOrEvent(FieldVal87);
FieldVal88 := TSFFloat.CreateEvent(ComposedShader83, 'power', True);
ComposedShader83.AddCustomFieldOrEvent(FieldVal88);
FieldVal89 := TSFFloat.Create(ComposedShader83, True, 'a', 15);
ComposedShader83.AddCustomFieldOrEvent(FieldVal89);
FieldVal90 := TSFFloat.Create(ComposedShader83, True, 'b', 5);
ComposedShader83.AddCustomFieldOrEvent(FieldVal90);
FieldVal91 := TSFFloat.Create(ComposedShader83, True, 'c', 5);
ComposedShader83.AddCustomFieldOrEvent(FieldVal91);
FieldVal92 := TSFFloat.Create(ComposedShader83, True, 'd', 5);
ComposedShader83.AddCustomFieldOrEvent(FieldVal92);
FieldVal93 := TSFFloat.Create(ComposedShader83, True, 'tdelta', 0);
ComposedShader83.AddCustomFieldOrEvent(FieldVal93);
FieldVal94 := TSFFloat.Create(ComposedShader83, True, 'pdelta', 0);
ComposedShader83.AddCustomFieldOrEvent(FieldVal94);
ShaderPart95 := TShaderPartNode.Create;
ShaderPart95.SetUrl(['../shaders/freewrl_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/freewrl_flowers_chromatic.vs']);
ShaderPart95.ShaderType := stVertex;
ComposedShader83.FdParts.Add(ShaderPart95);
ShaderPart96 := TShaderPartNode.Create;
ShaderPart96.SetUrl(['../shaders/freewrl.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/freewrl_bubbles.fs']);
ShaderPart96.ShaderType := stFragment;
ComposedShader83.FdParts.Add(ShaderPart96);
{ TO CONVERT TO A SPHERE }
{ <ShaderPart url='"../shaders/freewrl.vs"'></ShaderPart> }
{ <ShaderPart url='"../shaders/freewrl_bubbles.fs"' type='FRAGMENT'></ShaderPart> }
Appearance74.FdShaders.Add(ComposedShader83);
Shape71.Appearance := Appearance74;
Transform70.FdChildren.Add(Shape71);
Transform68.FdChildren.Add(Transform70);
Layer36.FdChildren.Add(Transform68);
Script97 := TScriptNode.Create;
Script97.X3DName := 'OrbitScript';
end;

procedure InitbumpyfreewrljsonversePart6;
begin
FieldVal98 := TMFVec3f.CreateUndefined(Script97, True, 'coordinates');
Script97.AddCustomFieldOrEvent(FieldVal98);
FieldVal99 := TMFInt32.CreateEvent(Script97, 'coordIndexes', False);
Script97.AddCustomFieldOrEvent(FieldVal99);
FieldVal100 := TSFFloat.Create(Script97, True, 'a', 10);
Script97.AddCustomFieldOrEvent(FieldVal100);
FieldVal101 := TSFFloat.Create(Script97, True, 'b', 10);
Script97.AddCustomFieldOrEvent(FieldVal101);
FieldVal102 := TSFFloat.Create(Script97, True, 'c', 2);
Script97.AddCustomFieldOrEvent(FieldVal102);
FieldVal103 := TSFFloat.Create(Script97, True, 'd', 2);
Script97.AddCustomFieldOrEvent(FieldVal103);
FieldVal104 := TSFFloat.Create(Script97, True, 'pdelta', 0);
Script97.AddCustomFieldOrEvent(FieldVal104);
FieldVal105 := TSFFloat.Create(Script97, True, 'tdelta', 0);
Script97.AddCustomFieldOrEvent(FieldVal105);
Script97.SetUrl(['compiled:' + LineEnding +
  'initialize=Script97_initialize']);
Layer36.FdChildren.Add(Script97);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
SafeAddRoute(Layer36, FieldVal99, IndexedFaceSet72.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
SafeAddRoute(Layer36, FieldVal98.EventOut, Coordinate73.AnyEvent('set_point', False));
{ DIS multiuser facilities }
DISEntityManager108 := TDISEntityManagerNode.Create;
DISEntityManager108.X3DName := 'EntityManager';
DISEntityTypeMapping109 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping109.Category := 77;
DISEntityTypeMapping109.Specific := 1;
DISEntityTypeMapping109.SetUrl(['../data/Gramps8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Gramps8Final.x3d']);
DISEntityManager108.FdChildren.Add(DISEntityTypeMapping109);
DISEntityTypeMapping110 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping110.Category := 77;
DISEntityTypeMapping110.Specific := 2;
DISEntityTypeMapping110.SetUrl(['../data/Leif8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Leif8Final.x3d']);
DISEntityManager108.FdChildren.Add(DISEntityTypeMapping110);
DISEntityTypeMapping111 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping111.Category := 77;
DISEntityTypeMapping111.Specific := 3;
DISEntityTypeMapping111.SetUrl(['../data/Lily8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Lily8Final.x3d']);
DISEntityManager108.FdChildren.Add(DISEntityTypeMapping111);
end;

procedure InitbumpyfreewrljsonversePart7;
begin
DISEntityTypeMapping112 := TDISEntityTypeMappingNode.Create;
DISEntityTypeMapping112.Category := 77;
DISEntityTypeMapping112.Specific := 4;
DISEntityTypeMapping112.SetUrl(['../data/Tufani8Final.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/Tufani8Final.x3d']);
DISEntityManager108.FdChildren.Add(DISEntityTypeMapping112);
Layer36.FdChildren.Add(DISEntityManager108);
Collision113 := TCollisionNode.Create;
Collision113.Enabled := False;
Group114 := TGroupNode.Create;
Group114.X3DName := 'AvatarHolder';
Collision113.Proxy := Group114;
Layer36.FdChildren.Add(Collision113);
{ ROUTE EntityManager.addedEntities TO AvatarHolder.addChildren }
SafeAddRoute(Layer36, DISEntityManager108.EventAddedEntities, Group114.EventAddChildren);
{ ROUTE EntityManager.removedEntities TO AvatarHolder.removeChildren }
SafeAddRoute(Layer36, DISEntityManager108.EventRemovedEntities, Group114.EventRemoveChildren);
LayerSet35.FdLayers.Add(Layer36);
LayoutLayer117 := TLayoutLayerNode.Create;
LayoutLayer117.Pickable := True;
LayoutLayer117.SetObjectType(['ALL']);
{ positioning the LayoutLayer }
{ clipping the LayoutLayer }
{ the content (children) of the LayoutLayer }
{ first, the slider for scaling the model }
Transform118 := TTransformNode.Create;
Transform118.Translation := Vector3(0, 0, -3);
Shape119 := TShapeNode.Create;
Appearance120 := TAppearanceNode.Create;
Material121 := TMaterialNode.Create;
Material121.DiffuseColor := Vector3(0, 0, 0);
Material121.Transparency := 0.7;
Appearance120.Material := Material121;
Shape119.Appearance := Appearance120;
Box122 := TBoxNode.Create;
Box122.Size := Vector3(100, 100, 0.02);
Shape119.Geometry := Box122;
Transform118.FdChildren.Add(Shape119);
LayoutLayer117.FdChildren.Add(Transform118);
Transform123 := TTransformNode.Create;
Transform123.X3DName := 'equationTransform';
end;

procedure InitbumpyfreewrljsonversePart8;
begin
Transform124 := TTransformNode.Create;
Transform124.Translation := Vector3(0, 0, -20);
Shape125 := TShapeNode.Create;
Text126 := TTextNode.Create;
Text126.X3DName := 'equation';
Text126.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle127 := TFontStyleNode.Create;
FontStyle127.Size := 0.09;
Text126.FontStyle := FontStyle127;
Shape125.Geometry := Text126;
Appearance128 := TAppearanceNode.Create;
Material129 := TMaterialNode.Create;
Material129.DiffuseColor := Vector3(1, 1, 0);
Appearance128.Material := Material129;
Shape125.Appearance := Appearance128;
Transform124.FdChildren.Add(Shape125);
Transform123.FdChildren.Add(Transform124);
LayoutLayer117.FdChildren.Add(Transform123);
ProtoDeclare130 := CreateEmptyPrototype('SliderProto');
ProtoDeclare130.X3DName := 'SliderProto';
FieldVal132 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl132 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl132.FieldOrEvent := FieldVal132;
FieldVal132.ParentInterfaceDeclaration := FieldDecl132;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl132);
FieldVal133 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl133 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl133.FieldOrEvent := FieldVal133;
FieldVal133.ParentInterfaceDeclaration := FieldDecl133;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl133);
FieldVal134 := TSFVec3f.Create(nil, True, 'sensorTranslation', Vector3(0, 0, 0));
FieldDecl134 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl134.FieldOrEvent := FieldVal134;
FieldVal134.ParentInterfaceDeclaration := FieldDecl134;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl134);
FieldVal135 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl135 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl135.FieldOrEvent := FieldVal135;
FieldVal135.ParentInterfaceDeclaration := FieldDecl135;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl135);
end;

procedure InitbumpyfreewrljsonversePart9;
begin
FieldVal136 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl136 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl136.FieldOrEvent := FieldVal136;
FieldVal136.ParentInterfaceDeclaration := FieldDecl136;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl136);
FieldVal137 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl137 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl137.FieldOrEvent := FieldVal137;
FieldVal137.ParentInterfaceDeclaration := FieldDecl137;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl137);
FieldVal138 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl138 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl138.FieldOrEvent := FieldVal138;
FieldVal138.ParentInterfaceDeclaration := FieldDecl138;
ProtoDeclare130.InterfaceDeclarations.Add(FieldDecl138);
Group140 := TGroupNode.Create;
Transform141 := TTransformNode.Create;
Transform141.X3DName := 'protoSlider';
Transform141.Translation := Vector3(0, 0.7, 0);
Transform141.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform142 := TTransformNode.Create;
Transform142.X3DName := 'protoTransform';
Transform142.Translation := Vector3(0, 0, 0.1);
Transform142.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
PlaneSensor143 := TPlaneSensorNode.Create;
PlaneSensor143.X3DName := 'protoSensor';
PlaneSensor143.MaxPosition := Vector2(1, 0);
Transform142.FdChildren.Add(PlaneSensor143);
Transform144 := TTransformNode.Create;
Transform144.Translation := Vector3(0, 0, 0);
TouchSensor145 := TTouchSensorNode.Create;
TouchSensor145.X3DName := 'protoTS';
Transform144.FdChildren.Add(TouchSensor145);
Transform142.FdChildren.Add(Transform144);
Transform146 := TTransformNode.Create;
Shape147 := TShapeNode.Create;
Text148 := TTextNode.Create;
Text148.X3DName := 'protoText';
Text148.SetText(['a=']);
Text148.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
end;

procedure InitbumpyfreewrljsonversePart10;
begin
FontStyle149 := TFontStyleNode.Create;
FontStyle149.Size := 0.23;
Text148.FontStyle := FontStyle149;
Shape147.Geometry := Text148;
Appearance150 := TAppearanceNode.Create;
Material151 := TMaterialNode.Create;
Appearance150.Material := Material151;
Shape147.Appearance := Appearance150;
Transform146.FdChildren.Add(Shape147);
Transform142.FdChildren.Add(Transform146);
Transform141.FdChildren.Add(Transform142);
Group140.FdChildren.Add(Transform141);
Script152 := TScriptNode.Create;
Script152.X3DName := 'protoValueTransformerScript';
Script152.DirectOutput := True;
Script152.MustEvaluate := True;
FieldVal153 := TSFFloat.Create(Script152, True, 'protoScale', 30);
Script152.AddCustomFieldOrEvent(FieldVal153);
FieldVal154 := TSFString.Create(Script152, True, 'protoParameterName', 'a');
Script152.AddCustomFieldOrEvent(FieldVal154);
FieldVal155 := TSFNode.CreateUndefined(Script152, True, 'shader');
Script152.AddCustomFieldOrEvent(FieldVal155);
FieldVal156 := TSFVec3f.CreateEvent(Script152, 'newTranslation', True);
Script152.AddCustomFieldOrEvent(FieldVal156);
FieldVal157 := TSFFloat.CreateEvent(Script152, 'protoValue_changed', False);
Script152.AddCustomFieldOrEvent(FieldVal157);
FieldVal158 := TMFString.CreateEvent(Script152, 'protoText_changed', False);
Script152.AddCustomFieldOrEvent(FieldVal158);
Script152.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script152.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script152.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Script152.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script152_newTranslation']);
Group140.FdChildren.Add(Script152);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
SafeAddRoute(Group140, PlaneSensor143.AnyEvent('translation_changed', False), Transform142.AnyEvent('set_translation', False));
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
SafeAddRoute(Group140, PlaneSensor143.AnyEvent('translation_changed', False), FieldVal156);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.string }
SafeAddRoute(Group140, FieldVal158, Text148.FdString.EventIn);
ProtoDeclare130.Node.FdChildren.Add(Group140);
end;

procedure InitbumpyfreewrljsonversePart11;
begin
X3D0.AddPrototype(ProtoDeclare130);
ProtoInstance162 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare130);
ProtoInstance162.X3DName := 'aPI';
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('sliderTranslation') <> nil) then (ProtoInstance162.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('transformTranslation') <> nil) then (ProtoInstance162.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('sensorTranslation') <> nil) then (ProtoInstance162.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('textString') <> nil) then (ProtoInstance162.Field('textString') as TMFString).Send(['a=']);
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('parameterScale') <> nil) then (ProtoInstance162.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('parameterName') <> nil) then (ProtoInstance162.Field('parameterName') as TSFString).Value := 'a';
if (ProtoInstance162 <> nil) and (ProtoInstance162.Field('shaderNode') <> nil) then (ProtoInstance162.Field('shaderNode') as TSFNode).Value := ComposedShader83;
ProtoInstance162Inst := nil;
if ProtoInstance162 <> nil then
  try
    ProtoInstance162Inst := ProtoInstance162.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance162);
      ProtoInstance162Inst := nil;
    end;
  end;
if ProtoInstance162Inst <> nil then LayoutLayer117.FdChildren.Add(ProtoInstance162Inst);
ProtoInstance171 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare130);
ProtoInstance171.X3DName := 'bPI';
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('sliderTranslation') <> nil) then (ProtoInstance171.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('transformTranslation') <> nil) then (ProtoInstance171.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('sensorTranslation') <> nil) then (ProtoInstance171.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('textString') <> nil) then (ProtoInstance171.Field('textString') as TMFString).Send(['b=']);
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('parameterScale') <> nil) then (ProtoInstance171.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('parameterName') <> nil) then (ProtoInstance171.Field('parameterName') as TSFString).Value := 'b';
if (ProtoInstance171 <> nil) and (ProtoInstance171.Field('shaderNode') <> nil) then (ProtoInstance171.Field('shaderNode') as TSFNode).Value := ComposedShader83;
ProtoInstance171Inst := nil;
if ProtoInstance171 <> nil then
  try
    ProtoInstance171Inst := ProtoInstance171.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance171);
      ProtoInstance171Inst := nil;
    end;
  end;
if ProtoInstance171Inst <> nil then LayoutLayer117.FdChildren.Add(ProtoInstance171Inst);
ProtoInstance180 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare130);
ProtoInstance180.X3DName := 'cPI';
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('sliderTranslation') <> nil) then (ProtoInstance180.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('transformTranslation') <> nil) then (ProtoInstance180.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('sensorTranslation') <> nil) then (ProtoInstance180.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('textString') <> nil) then (ProtoInstance180.Field('textString') as TMFString).Send(['c=']);
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('parameterScale') <> nil) then (ProtoInstance180.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('parameterName') <> nil) then (ProtoInstance180.Field('parameterName') as TSFString).Value := 'c';
if (ProtoInstance180 <> nil) and (ProtoInstance180.Field('shaderNode') <> nil) then (ProtoInstance180.Field('shaderNode') as TSFNode).Value := ComposedShader83;
ProtoInstance180Inst := nil;
if ProtoInstance180 <> nil then
  try
    ProtoInstance180Inst := ProtoInstance180.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance180);
      ProtoInstance180Inst := nil;
    end;
  end;
if ProtoInstance180Inst <> nil then LayoutLayer117.FdChildren.Add(ProtoInstance180Inst);
ProtoInstance189 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare130);
ProtoInstance189.X3DName := 'dPI';
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('sliderTranslation') <> nil) then (ProtoInstance189.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('transformTranslation') <> nil) then (ProtoInstance189.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('sensorTranslation') <> nil) then (ProtoInstance189.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('textString') <> nil) then (ProtoInstance189.Field('textString') as TMFString).Send(['d=']);
end;

procedure InitbumpyfreewrljsonversePart12;
begin
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('parameterScale') <> nil) then (ProtoInstance189.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('parameterName') <> nil) then (ProtoInstance189.Field('parameterName') as TSFString).Value := 'd';
if (ProtoInstance189 <> nil) and (ProtoInstance189.Field('shaderNode') <> nil) then (ProtoInstance189.Field('shaderNode') as TSFNode).Value := ComposedShader83;
ProtoInstance189Inst := nil;
if ProtoInstance189 <> nil then
  try
    ProtoInstance189Inst := ProtoInstance189.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance189);
      ProtoInstance189Inst := nil;
    end;
  end;
if ProtoInstance189Inst <> nil then LayoutLayer117.FdChildren.Add(ProtoInstance189Inst);
ProtoInstance198 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare130);
ProtoInstance198.X3DName := 'tdeltaPI';
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('sliderTranslation') <> nil) then (ProtoInstance198.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('transformTranslation') <> nil) then (ProtoInstance198.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('sensorTranslation') <> nil) then (ProtoInstance198.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('textString') <> nil) then (ProtoInstance198.Field('textString') as TMFString).Send(['tdelta=']);
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('parameterScale') <> nil) then (ProtoInstance198.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('parameterName') <> nil) then (ProtoInstance198.Field('parameterName') as TSFString).Value := 'tdelta';
if (ProtoInstance198 <> nil) and (ProtoInstance198.Field('shaderNode') <> nil) then (ProtoInstance198.Field('shaderNode') as TSFNode).Value := ComposedShader83;
ProtoInstance198Inst := nil;
if ProtoInstance198 <> nil then
  try
    ProtoInstance198Inst := ProtoInstance198.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance198);
      ProtoInstance198Inst := nil;
    end;
  end;
if ProtoInstance198Inst <> nil then LayoutLayer117.FdChildren.Add(ProtoInstance198Inst);
ProtoInstance207 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare130);
ProtoInstance207.X3DName := 'pdeltaPI';
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('sliderTranslation') <> nil) then (ProtoInstance207.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('transformTranslation') <> nil) then (ProtoInstance207.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('sensorTranslation') <> nil) then (ProtoInstance207.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('textString') <> nil) then (ProtoInstance207.Field('textString') as TMFString).Send(['pdelta=']);
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('parameterScale') <> nil) then (ProtoInstance207.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('parameterName') <> nil) then (ProtoInstance207.Field('parameterName') as TSFString).Value := 'pdelta';
if (ProtoInstance207 <> nil) and (ProtoInstance207.Field('shaderNode') <> nil) then (ProtoInstance207.Field('shaderNode') as TSFNode).Value := ComposedShader83;
ProtoInstance207Inst := nil;
if ProtoInstance207 <> nil then
  try
    ProtoInstance207Inst := ProtoInstance207.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance207);
      ProtoInstance207Inst := nil;
    end;
  end;
if ProtoInstance207Inst <> nil then LayoutLayer117.FdChildren.Add(ProtoInstance207Inst);
Layout216 := TLayoutNode.Create;
Layout216.SetAlign(['LEFT', 'BOTTOM']);
Layout216.SetOffset([-0.2, 0.19]);
Layout216.SetOffsetUnits(['WORLD', 'WORLD']);
Layout216.SetScaleMode(['NONE', 'NONE']);
Layout216.SetSize([0.4, 0.6]);
Layout216.SetSizeUnits(['WORLD', 'WORLD']);
LayoutLayer117.Layout := Layout216;
Viewport217 := TViewportNode.Create;
Viewport217.SetClipBoundary([0, 1, 0, 1]);
LayoutLayer117.FdViewport.Value := Viewport217;
LayerSet35.FdLayers.Add(LayoutLayer117);
Layer36.FdChildren.Add(NavigationInfo31);
end;

procedure InitbumpyfreewrljsonversePart13;
begin
Layer36.FdChildren.Add(Background69);
X3D0.FdChildren.Add(LayerSet35);
X3D0.AddChildren([Group30]);
end;

function Createbumpyfreewrljsonverse: TX3DRootNode;
var
  Binder: TbumpyfreewrljsonverseScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript97List) do
    FreeAndNil(CompiledScript97List[_i]);
  SetLength(CompiledScript97List, 0);
  for _i := 0 to High(CompiledScript152List) do
    FreeAndNil(CompiledScript152List[_i]);
  SetLength(CompiledScript152List, 0);
  InitbumpyfreewrljsonversePart0;
  InitbumpyfreewrljsonversePart1;
  InitbumpyfreewrljsonversePart2;
  InitbumpyfreewrljsonversePart3;
  InitbumpyfreewrljsonversePart4;
  InitbumpyfreewrljsonversePart5;
  InitbumpyfreewrljsonversePart6;
  InitbumpyfreewrljsonversePart7;
  InitbumpyfreewrljsonversePart8;
  InitbumpyfreewrljsonversePart9;
  InitbumpyfreewrljsonversePart10;
  InitbumpyfreewrljsonversePart11;
  InitbumpyfreewrljsonversePart12;
  InitbumpyfreewrljsonversePart13;
  Binder := TbumpyfreewrljsonverseScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbumpyfreewrljsonverseScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript97List) do
  begin
    CompiledScript97List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript97List[_i].Initialized) then
      CompiledScript97List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript152List) do
  begin
    CompiledScript152List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachbumpyfreewrljsonverseScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript97List) do
  begin
    CompiledScript97List[_i].Detach;
    FreeAndNil(CompiledScript97List[_i]);
  end;
  SetLength(CompiledScript97List, 0);
  for _i := 0 to High(CompiledScript152List) do
  begin
    CompiledScript152List[_i].Detach;
    FreeAndNil(CompiledScript152List[_i]);
  end;
  SetLength(CompiledScript152List, 0);
end;

procedure UpdatebumpyfreewrljsonverseScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript97List) do
    CompiledScript97List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript152List) do
    CompiledScript152List[_i].Update(SecondsPassed);
end;

function HandleKeybumpyfreewrljsonverseScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript97List) > 0 do
  begin
    FreeAndNil(CompiledScript97List[High(CompiledScript97List)]);
    SetLength(CompiledScript97List, Length(CompiledScript97List) - 1);
  end;
  while Length(CompiledScript152List) > 0 do
  begin
    FreeAndNil(CompiledScript152List[High(CompiledScript152List)]);
    SetLength(CompiledScript152List, Length(CompiledScript152List) - 1);
  end;
end.
