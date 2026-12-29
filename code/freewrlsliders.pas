unit freewrlsliders;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createfreewrlsliders: TX3DRootNode;
procedure RegisterfreewrlslidersScripts(const Scene: TCastleSceneCore);
procedure DetachfreewrlslidersScripts;
procedure UpdatefreewrlslidersScripts(const SecondsPassed: Single);
function HandleKeyfreewrlslidersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript62Script_MFVec3Array = array of TVector3;
  TScript62Script_MFInt32Array = array of Int32;
  TScript62Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript62Script_MFVec3Array;
    FEvent_coordinates: TX3DEvent;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript62Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fa: Single;
    Fb: Single;
    Fc: Single;
    Fd: Single;
    Fpdelta: Single;
    Ftdelta: Single;
    Fresolution: Int32;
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
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_resolution: TSFInt32 = nil);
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
    procedure Set_a(Value: TX3DField; const Time: TX3DTime);
    procedure Set_b(Value: TX3DField; const Time: TX3DTime);
    procedure Set_c(Value: TX3DField; const Time: TX3DTime);
    procedure Set_d(Value: TX3DField; const Time: TX3DTime);
    procedure Set_pdelta(Value: TX3DField; const Time: TX3DTime);
    procedure Set_tdelta(Value: TX3DField; const Time: TX3DTime);
    procedure Set_resolution(Value: TX3DField; const Time: TX3DTime);
    procedure GenerateIndexes(const Time: TX3DTime);
    procedure GenerateCoordinates(const Time: TX3DTime);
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
  TScript119Script_MFStringArray = array of String;
  TScript119Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FprotoScale: Single;
    FField_protoScale: TSFFloat;
    FBack_protoScale: TSFFloat;
    FDirty_protoScale: Boolean;
    FFlushing_protoScale: Boolean;
    FpetNames: TScript119Script_MFStringArray;
    FprotoParameterName: String;
    FField_protoParameterName: TSFString;
    FBack_protoParameterName: TSFString;
    FDirty_protoParameterName: Boolean;
    FFlushing_protoParameterName: Boolean;
    FprotoTargetEvent: String;
    FprotoScript: TX3DNode;
    FField_protoScript: TSFNode;
    FBack_protoScript: TSFNode;
    FDirty_protoScript: Boolean;
    FFlushing_protoScript: Boolean;
    FprotoText_changed: TScript119Script_MFStringArray;
    FEvent_protoText_changed: TX3DEvent;
    FBack_protoText_changed: TMFString;
    FDirty_protoText_changed: Boolean;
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
    function JsToFixed(const V: Double; const Digits: Integer): String;
    procedure SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_protoTargetEvent: TSFString = nil; const AField_protoScript: TSFNode = nil; const AEvent_protoText_changed: TX3DEvent = nil);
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
    procedure NewTranslation(Value: TX3DField; const Time: TX3DTime);
  end;

  TfreewrlslidersScriptBinder = class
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
  Transform56: TTransformNode;
  Shape57: TShapeNode;
  IndexedFaceSet58: TIndexedFaceSetNode;
  Coordinate59: TCoordinateNode;
  Appearance60: TAppearanceNode;
  Material61: TMaterialNode;
  Script62: TScriptNode;
  FieldVal63: TX3DEvent;
  FieldVal64: TX3DEvent;
  FieldVal65: TSFFloat;
  FieldVal66: TSFFloat;
  FieldVal67: TSFFloat;
  FieldVal68: TSFFloat;
  FieldVal69: TSFFloat;
  FieldVal70: TSFFloat;
  FieldVal71: TSFInt32;
  FieldVal72: TX3DEvent;
  FieldVal73: TX3DEvent;
  FieldVal74: TX3DEvent;
  FieldVal75: TX3DEvent;
  FieldVal76: TX3DEvent;
  FieldVal77: TX3DEvent;
  FieldVal78: TX3DEvent;
  CompiledScript62List: array of TScript62Script;
  LayoutLayer81: TLayoutLayerNode;
  Layout82: TLayoutNode;
  Viewport83: TViewportNode;
  Transform84: TTransformNode;
  Transform85: TTransformNode;
  Shape86: TShapeNode;
  Text87: TTextNode;
  FontStyle88: TFontStyleNode;
  Appearance89: TAppearanceNode;
  Material90: TMaterialNode;
  ProtoDeclare91: TX3DPrototype;
  FieldDecl93: TX3DInterfaceDeclaration;
  FieldVal93: TSFVec3f;
  FieldDecl94: TX3DInterfaceDeclaration;
  FieldVal94: TSFVec3f;
  FieldDecl95: TX3DInterfaceDeclaration;
  FieldVal95: TSFVec3f;
  FieldDecl96: TX3DInterfaceDeclaration;
  FieldVal96: TX3DEvent;
  FieldDecl97: TX3DInterfaceDeclaration;
  FieldVal97: TMFString;
  FieldDecl98: TX3DInterfaceDeclaration;
  FieldVal98: TSFFloat;
  FieldDecl99: TX3DInterfaceDeclaration;
  FieldVal99: TSFString;
  FieldDecl100: TX3DInterfaceDeclaration;
  FieldVal100: TSFString;
  FieldDecl101: TX3DInterfaceDeclaration;
  FieldVal101: TMFString;
  FieldDecl102: TX3DInterfaceDeclaration;
  FieldVal102: TSFNode;
  Group104: TGroupNode;
  Transform105: TTransformNode;
  Transform106: TTransformNode;
  PlaneSensor107: TPlaneSensorNode;
  Transform108: TTransformNode;
  Transform109: TTransformNode;
  Shape110: TShapeNode;
  Box111: TBoxNode;
  Appearance112: TAppearanceNode;
  Material113: TMaterialNode;
  Shape114: TShapeNode;
  Text115: TTextNode;
  FontStyle116: TFontStyleNode;
  Appearance117: TAppearanceNode;
  Material118: TMaterialNode;
  Script119: TScriptNode;
  FieldVal120: TSFFloat;
  FieldVal121: TMFString;
  FieldVal122: TSFString;
  FieldVal123: TSFString;
  FieldVal124: TSFNode;
  FieldVal125: TX3DEvent;
  FieldVal126: TX3DEvent;
  CompiledScript119List: array of TScript119Script;
  ProtoInstance130: TX3DPrototypeNode;
  ProtoInstance130Inst: TX3DNode;
  ProtoInstance141: TX3DPrototypeNode;
  ProtoInstance141Inst: TX3DNode;
  ProtoInstance152: TX3DPrototypeNode;
  ProtoInstance152Inst: TX3DNode;
  ProtoInstance163: TX3DPrototypeNode;
  ProtoInstance163Inst: TX3DNode;
  ProtoInstance174: TX3DPrototypeNode;
  ProtoInstance174Inst: TX3DNode;
  ProtoInstance185: TX3DPrototypeNode;
  ProtoInstance185Inst: TX3DNode;
  Layer196: TLayerNode;
  Viewpoint197: TViewpointNode;

constructor TScript62Script.Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent = nil; const AEvent_coordIndexes: TX3DEvent = nil; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_pdelta: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_resolution: TSFInt32 = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fcoordinates := nil;
  FEvent_coordinates := nil;
  FBack_coordinates := TMFVec3f.CreateUndefined(nil, False, 'coordinates');
  FDirty_coordinates := False;
  FcoordIndexes := nil;
  FEvent_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fa := 0.0;
  Fb := 0.0;
  Fc := 0.0;
  Fd := 0.0;
  Fpdelta := 0.0;
  Ftdelta := 0.0;
  Fresolution := 0;
  FEvent_coordinates := AEvent_coordinates;
  FEvent_coordIndexes := AEvent_coordIndexes;
  if AField_a <> nil then Fa := AField_a.Value;
  if AField_b <> nil then Fb := AField_b.Value;
  if AField_c <> nil then Fc := AField_c.Value;
  if AField_d <> nil then Fd := AField_d.Value;
  if AField_pdelta <> nil then Fpdelta := AField_pdelta.Value;
  if AField_tdelta <> nil then Ftdelta := AField_tdelta.Value;
  if AField_resolution <> nil then Fresolution := AField_resolution.Value;
end;

class function TScript62Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript62Script;
begin
  Result := TScript62Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('coordinates'), AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat, AScriptNode.FieldOrEvent('resolution') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript62Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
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
var
  _i: Integer;
begin
  if FDirty_coordinates then
  begin
    FDirty_coordinates := False;
    if FEvent_coordinates <> nil then
    begin
      FBack_coordinates.Items.Clear;
      for _i := 0 to High(Fcoordinates) do FBack_coordinates.Items.Add(Fcoordinates[_i]);
      FEvent_coordinates.Send(FBack_coordinates, Time);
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
procedure TScript62Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_a', {$ifdef FPC}@{$endif}Set_a);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_b', {$ifdef FPC}@{$endif}Set_b);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_c', {$ifdef FPC}@{$endif}Set_c);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_d', {$ifdef FPC}@{$endif}Set_d);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_pdelta', {$ifdef FPC}@{$endif}Set_pdelta);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_tdelta', {$ifdef FPC}@{$endif}Set_tdelta);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_resolution', {$ifdef FPC}@{$endif}Set_resolution);
end;

procedure TScript62Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  GenerateCoordinates(Time);
  GenerateIndexes(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_a(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  Fa := (TSFFloat(Value)).Value;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_b(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  Fb := (TSFFloat(Value)).Value;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_c(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  Fc := (TSFFloat(Value)).Value;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_d(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  Fd := (TSFFloat(Value)).Value;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_pdelta(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  Fpdelta := (TSFFloat(Value)).Value;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_tdelta(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFFloat) then Exit;
  Ftdelta := (TSFFloat(Value)).Value;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.Set_resolution(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFInt32) then Exit;
  Fresolution := (TSFInt32(Value)).Value;
  GenerateIndexes(Time);
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure TScript62Script.GenerateIndexes(const Time: TX3DTime);
var
  cis: TScript62Script_MFInt32Array;
  i: Integer;
  j: Integer;
  p0: Integer;
  p1: Integer;
  p2: Integer;
  p3: Integer;
begin
  if Fresolution < 2 then
    Exit;
  cis := nil;
  for i := 0 to (Fresolution - 1) - 1 do
  begin
    for j := 0 to (Fresolution - 1) - 1 do
    begin
      p0 := i * Fresolution + j;
      p1 := p0 + 1;
      p2 := (i + 1) * Fresolution + j + 1;
      p3 := (i + 1) * Fresolution + j;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := p0;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := p1;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := p2;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := -1;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := p0;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := p2;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := p3;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := -1;
    end;
  end;
  FcoordIndexes := cis;
  FDirty_coordIndexes := True;
end;

procedure TScript62Script.GenerateCoordinates(const Time: TX3DTime);
var
  phi: Single;
  delta: Single;
  crds: TScript62Script_MFVec3Array;
  i: Integer;
  cosPhi: Single;
  sinPhi: Single;
  ampPhi: Single;
  theta: Single;
  j: Integer;
  rho: Single;
begin
  if Fresolution < 2 then
    Exit;
  phi := 0.0;
  delta := 2.0 * 3.141592653 / (Fresolution - 1);
  crds := nil;
  for i := 0 to (Fresolution) - 1 do
  begin
    cosPhi := Cos(phi);
    sinPhi := Sin(phi);
    ampPhi := Fb * Cos(Fd * phi + Fpdelta);
    theta := 0.0;
    for j := 0 to (Fresolution) - 1 do
    begin
      rho := Fa + ampPhi * Cos(Fc * theta + Ftdelta);
      SetLength(crds, Length(crds) + 1);
      crds[High(crds)] := Vector3(rho * cosPhi * Cos(theta), rho * cosPhi * Sin(theta), rho * sinPhi);
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := crds;
  FDirty_coordinates := True;
end;

constructor TScript119Script.Create(const AHandlerPrefix: String; const AField_protoScale: TSFFloat = nil; const AField_petNames: TMFString = nil; const AField_protoParameterName: TSFString = nil; const AField_protoTargetEvent: TSFString = nil; const AField_protoScript: TSFNode = nil; const AEvent_protoText_changed: TX3DEvent = nil);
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
  FFlushing_protoScale := False;
  FpetNames := nil;
  FprotoParameterName := '';
  FField_protoParameterName := nil;
  FBack_protoParameterName := TSFString.Create(nil, False, 'protoParameterName', '');
  FDirty_protoParameterName := False;
  FFlushing_protoParameterName := False;
  FprotoTargetEvent := '';
  FprotoScript := nil;
  FField_protoScript := nil;
  FBack_protoScript := TSFNode.CreateUndefined(nil, False, 'protoScript');
  FDirty_protoScript := False;
  FFlushing_protoScript := False;
  FprotoText_changed := nil;
  FEvent_protoText_changed := nil;
  FBack_protoText_changed := TMFString.CreateUndefined(nil, False, 'protoText_changed');
  FDirty_protoText_changed := False;
  FField_protoScale := AField_protoScale;
  if AField_protoScale <> nil then FprotoScale := AField_protoScale.Value;
  if AField_petNames <> nil then
  begin
    SetLength(FpetNames, AField_petNames.Items.Count);
    for _i := 0 to AField_petNames.Items.Count - 1 do
      FpetNames[_i] := AField_petNames.Items[_i];
  end;
  FField_protoParameterName := AField_protoParameterName;
  if AField_protoParameterName <> nil then FprotoParameterName := AField_protoParameterName.Value;
  if AField_protoTargetEvent <> nil then FprotoTargetEvent := AField_protoTargetEvent.Value;
  FField_protoScript := AField_protoScript;
  if AField_protoScript <> nil then FprotoScript := AField_protoScript.Value;
  FEvent_protoText_changed := AEvent_protoText_changed;
end;

class function TScript119Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript119Script;
begin
  Result := TScript119Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('protoScale') as TSFFloat, AScriptNode.FieldOrEvent('petNames') as TMFString, AScriptNode.FieldOrEvent('protoParameterName') as TSFString, AScriptNode.FieldOrEvent('protoTargetEvent') as TSFString, AScriptNode.FieldOrEvent('protoScript') as TSFNode, AScriptNode.AnyEvent('protoText_changed'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript119Script.Destroy;
begin
  FreeAndNil(FBack_protoScale);
  FreeAndNil(FBack_protoParameterName);
  FreeAndNil(FBack_protoScript);
  FreeAndNil(FBack_protoText_changed);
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
  if FDirty_protoScript then
  begin
    FDirty_protoScript := False;
    if FField_protoScript <> nil then
    begin
      FField_protoScript.Value := FprotoScript;
      FBack_protoScript.Value := FprotoScript;
      FFlushing_protoScript := True;
      try
        if (FField_protoScript.ParentNode is TX3DNode) and (TX3DNode(FField_protoScript.ParentNode).Scene <> nil) then
          FField_protoScript.EventOut.Send(FBack_protoScript, TX3DNode(FField_protoScript.ParentNode).Scene.NextEventTime)
        else
          FField_protoScript.EventOut.Send(FBack_protoScript, Time);
      finally
        FFlushing_protoScript := False;
      end;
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
function TScript119Script.JsToFixed(const V: Double; const Digits: Integer): String;
var
  FS: TFormatSettings;
  D: Integer;
begin
  D := Max(0, Min(20, Digits));
  FillChar(FS, SizeOf(FS), 0);
  FS.DecimalSeparator := '.';
  Result := FloatToStrF(V, ffFixed, 18, D, FS);
end;

procedure TScript119Script.SendNodeFloat(const Node: TX3DNode; const EventName: String; const Val: Double; const Time: TX3DTime);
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

procedure TScript119Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'newTranslation', {$ifdef FPC}@{$endif}NewTranslation);
end;

procedure TScript119Script.NewTranslation(Value: TX3DField; const Time: TX3DTime);
var
  scaled: Single;
  _mf0: TScript119Script_MFStringArray;
begin
  if not (Value is TSFVec3f) then Exit;
  scaled := (TSFVec3f(Value)).Value.X * FprotoScale;
  SetLength(_mf0, 1);
  _mf0[0] := FprotoParameterName + '=' + JsToFixed(scaled, 2);
  FprotoText_changed := _mf0;
  FDirty_protoText_changed := True;
  if ((FprotoScript) <> nil) then
  begin
    SendNodeFloat(FprotoScript, FprotoTargetEvent, scaled, Time);
  end
  else
  begin
    WriteLn('SliderProto: no orbScript for ' + FprotoParameterName);
  end;
  FlushOutputs(Time);
end;

procedure TfreewrlslidersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script62_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript62List);
    Prefix := 'Script62_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_a=' + Prefix + 'set_a' + LineEnding +
      'set_b=' + Prefix + 'set_b' + LineEnding +
      'set_c=' + Prefix + 'set_c' + LineEnding +
      'set_d=' + Prefix + 'set_d' + LineEnding +
      'set_pdelta=' + Prefix + 'set_pdelta' + LineEnding +
      'set_tdelta=' + Prefix + 'set_tdelta' + LineEnding +
      'set_resolution=' + Prefix + 'set_resolution']);
    SetLength(CompiledScript62List, Idx + 1);
    CompiledScript62List[Idx] := TScript62Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script119_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript119List);
    Prefix := 'Script119_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'newTranslation=' + Prefix + 'newTranslation']);
    SetLength(CompiledScript119List, Idx + 1);
    CompiledScript119List[Idx] := TScript119Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitfreewrlslidersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
{ <component name='Shape' level='4'></component> }
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'x_itesliders.x3d';
X3D0.Meta['created'] := '8 August 2025';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['modified'] := '29 December 2026';
X3D0.Meta['description'] := 'Bumpy flower with prototype sliders';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https://www.coderextreme.net/X3DJSONLD/src/main/data/x_itesliders.x3d';
X3D0.Meta['license'] := 'license.html';
X3D0.Meta['generator'] := 'Vim, VI Improved';
LayerSet18 := TLayerSetNode.Create;
LayerSet18.ActiveLayer := 1;
LayerSet18.SetOrder([1, 2, 3]);
Layer19 := TLayerNode.Create;
Layer19.Pickable := True;
Layer19.SetObjectType(['ALL']);
NavigationInfo20 := TNavigationInfoNode.Create;
NavigationInfo20.SetType(['EXAMINE']);
NavigationInfo20.SetAvatarSize([0.25, 1.75, 0.75]);
Layer19.FdChildren.Add(NavigationInfo20);
DirectionalLight21 := TDirectionalLightNode.Create;
DirectionalLight21.AmbientIntensity := 0.2;
DirectionalLight21.Direction := Vector3(0, -1, 0);
Layer19.FdChildren.Add(DirectionalLight21);
DirectionalLight22 := TDirectionalLightNode.Create;
DirectionalLight22.AmbientIntensity := 0.2;
DirectionalLight22.Direction := Vector3(-1, -0.1, -1);
Layer19.FdChildren.Add(DirectionalLight22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.Description := 'Bumpy Flower View';
end;

procedure InitfreewrlslidersPart1;
begin
Viewpoint23.FieldOfView := 1.570796;
Viewpoint23.Position := Vector3(0, 1.75, 60);
Layer19.FdChildren.Add(Viewpoint23);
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
Group24.FdChildren.Add(Transform30);
{ Arrow Y }
Transform35 := TTransformNode.Create;
Transform35.Translation := Vector3(0, 25, 0);
end;

procedure InitfreewrlslidersPart2;
begin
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
Transform50.Translation := Vector3(0, 0, 50);
Transform50.Rotation := Vector4(1, 0, 0, 1.57);
Shape51 := TShapeNode.Create;
Shape51.Geometry := Cone32;
end;

procedure InitfreewrlslidersPart3;
begin
Appearance53 := TAppearanceNode.Create;
Appearance53.Material := Material49;
Shape51.Appearance := Appearance53;
Transform50.FdChildren.Add(Shape51);
Group24.FdChildren.Add(Transform50);
Layer19.FdChildren.Add(Group24);
{ the model that is being reviewed by the users of this scene }
Transform55 := TTransformNode.Create;
Transform55.X3DName := 'FlowerTransform';
Transform56 := TTransformNode.Create;
Shape57 := TShapeNode.Create;
IndexedFaceSet58 := TIndexedFaceSetNode.Create;
IndexedFaceSet58.X3DName := 'Orbit';
Coordinate59 := TCoordinateNode.Create;
Coordinate59.X3DName := 'OrbitCoordinates';
IndexedFaceSet58.Coord := Coordinate59;
Shape57.Geometry := IndexedFaceSet58;
Appearance60 := TAppearanceNode.Create;
Material61 := TMaterialNode.Create;
Material61.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material61.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance60.Material := Material61;
Shape57.Appearance := Appearance60;
Transform56.FdChildren.Add(Shape57);
Transform55.FdChildren.Add(Transform56);
Layer19.FdChildren.Add(Transform55);
Script62 := TScriptNode.Create;
Script62.X3DName := 'OrbitScript';
FieldVal63 := TMFVec3f.CreateEvent(Script62, 'coordinates', False);
Script62.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TMFInt32.CreateEvent(Script62, 'coordIndexes', False);
Script62.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TSFFloat.Create(Script62, False, 'a', 5);
Script62.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TSFFloat.Create(Script62, False, 'b', 5);
Script62.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TSFFloat.Create(Script62, False, 'c', 5);
Script62.AddCustomFieldOrEvent(FieldVal67);
FieldVal68 := TSFFloat.Create(Script62, False, 'd', 5);
Script62.AddCustomFieldOrEvent(FieldVal68);
end;

procedure InitfreewrlslidersPart4;
begin
FieldVal69 := TSFFloat.Create(Script62, False, 'pdelta', 0);
Script62.AddCustomFieldOrEvent(FieldVal69);
FieldVal70 := TSFFloat.Create(Script62, False, 'tdelta', 0);
Script62.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFInt32.Create(Script62, False, 'resolution', 50);
Script62.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TSFFloat.CreateEvent(Script62, 'set_a', True);
Script62.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TSFFloat.CreateEvent(Script62, 'set_b', True);
Script62.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFFloat.CreateEvent(Script62, 'set_c', True);
Script62.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFFloat.CreateEvent(Script62, 'set_d', True);
Script62.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFFloat.CreateEvent(Script62, 'set_pdelta', True);
Script62.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFFloat.CreateEvent(Script62, 'set_tdelta', True);
Script62.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFInt32.CreateEvent(Script62, 'set_resolution', True);
Script62.AddCustomFieldOrEvent(FieldVal78);
Script62.SetUrl(['compiled:' + LineEnding +
  'initialize=Script62_initialize' + LineEnding +
  'set_a=Script62_set_a' + LineEnding +
  'set_b=Script62_set_b' + LineEnding +
  'set_c=Script62_set_c' + LineEnding +
  'set_d=Script62_set_d' + LineEnding +
  'set_pdelta=Script62_set_pdelta' + LineEnding +
  'set_tdelta=Script62_set_tdelta' + LineEnding +
  'set_resolution=Script62_set_resolution']);
Layer19.FdChildren.Add(Script62);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
SafeAddRoute(Layer19, FieldVal64, IndexedFaceSet58.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
SafeAddRoute(Layer19, FieldVal63, Coordinate59.AnyEvent('set_point', False));
LayerSet18.FdLayers.Add(Layer19);
LayoutLayer81 := TLayoutLayerNode.Create;
LayoutLayer81.Pickable := True;
LayoutLayer81.SetObjectType(['ALL']);
Layout82 := TLayoutNode.Create;
Layout82.SetAlign(['LEFT', 'BOTTOM']);
Layout82.SetOffset([-0.2, 0.19]);
Layout82.SetSize([0.4, 0.6]);
LayoutLayer81.Layout := Layout82;
Viewport83 := TViewportNode.Create;
Viewport83.SetClipBoundary([0, 1, 0, 1]);
LayoutLayer81.FdViewport.Value := Viewport83;
Transform84 := TTransformNode.Create;
Transform84.X3DName := 'equationTransform';
end;

procedure InitfreewrlslidersPart5;
begin
Transform85 := TTransformNode.Create;
Transform85.Translation := Vector3(0, 0, -20);
Shape86 := TShapeNode.Create;
Text87 := TTextNode.Create;
Text87.X3DName := 'equation';
Text87.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle88 := TFontStyleNode.Create;
FontStyle88.Style := fsBold;
FontStyle88.Size := 0.09;
Text87.FontStyle := FontStyle88;
Shape86.Geometry := Text87;
Appearance89 := TAppearanceNode.Create;
Material90 := TMaterialNode.Create;
Material90.DiffuseColor := Vector3(1, 1, 0);
Appearance89.Material := Material90;
Shape86.Appearance := Appearance89;
Transform85.FdChildren.Add(Shape86);
Transform84.FdChildren.Add(Transform85);
LayoutLayer81.FdChildren.Add(Transform84);
{ The slider parameters }
ProtoDeclare91 := CreateEmptyPrototype('SliderProto');
ProtoDeclare91.X3DName := 'SliderProto';
FieldVal93 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl93 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl93.FieldOrEvent := FieldVal93;
FieldVal93.ParentInterfaceDeclaration := FieldDecl93;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl93);
FieldVal94 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl94 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl94.FieldOrEvent := FieldVal94;
FieldVal94.ParentInterfaceDeclaration := FieldDecl94;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl94);
FieldVal95 := TSFVec3f.Create(nil, True, 'sensorOffset', Vector3(0, 0, 0));
FieldDecl95 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl95.FieldOrEvent := FieldVal95;
FieldVal95.ParentInterfaceDeclaration := FieldDecl95;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl95);
FieldVal96 := TSFVec3f.CreateEvent(nil, 'sensorTranslation', False);
FieldDecl96 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl96.FieldOrEvent := FieldVal96;
end;

procedure InitfreewrlslidersPart6;
begin
FieldVal96.ParentInterfaceDeclaration := FieldDecl96;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl96);
FieldVal97 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl97 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl97.FieldOrEvent := FieldVal97;
FieldVal97.ParentInterfaceDeclaration := FieldDecl97;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl97);
FieldVal98 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl98 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl98.FieldOrEvent := FieldVal98;
FieldVal98.ParentInterfaceDeclaration := FieldDecl98;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl98);
FieldVal99 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl99 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl99.FieldOrEvent := FieldVal99;
FieldVal99.ParentInterfaceDeclaration := FieldDecl99;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl99);
FieldVal100 := TSFString.Create(nil, False, 'targetEvent', 'set_a');
FieldDecl100 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl100.FieldOrEvent := FieldVal100;
FieldVal100.ParentInterfaceDeclaration := FieldDecl100;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl100);
FieldVal101 := TMFString.CreateUndefined(nil, False, 'petNames');
FieldDecl101 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl101.FieldOrEvent := FieldVal101;
FieldVal101.ParentInterfaceDeclaration := FieldDecl101;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl101);
FieldVal102 := TSFNode.CreateUndefined(nil, True, 'orbScript');
FieldDecl102 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl102.FieldOrEvent := FieldVal102;
FieldVal102.ParentInterfaceDeclaration := FieldDecl102;
ProtoDeclare91.InterfaceDeclarations.Add(FieldDecl102);
Group104 := TGroupNode.Create;
Transform105 := TTransformNode.Create;
Transform105.X3DName := 'protoSlider';
Transform105.Translation := Vector3(0, 0.7, 0);
Transform105.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform106 := TTransformNode.Create;
Transform106.Translation := Vector3(0, 0, 0.1);
Transform106.FieldOrEvent('translation', True).IsClauseNamesAdd('transformTranslation');
end;

procedure InitfreewrlslidersPart7;
begin
{ PlaneSensor is a sibling of protoTransform, not a child }
PlaneSensor107 := TPlaneSensorNode.Create;
PlaneSensor107.X3DName := 'protoSensor';
PlaneSensor107.Description := 'Grab with mouse to adjust slider';
PlaneSensor107.MaxPosition := Vector2(1, 0);
PlaneSensor107.FieldOrEvent('offset', True).IsClauseNamesAdd('sensorOffset');
PlaneSensor107.FieldOrEvent('translation_changed', True).IsClauseNamesAdd('sensorTranslation');
Transform106.FdChildren.Add(PlaneSensor107);
Transform108 := TTransformNode.Create;
Transform108.X3DName := 'protoTransform';
Transform108.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorOffset');
{ Solid clickable backing box behind the text }
Transform109 := TTransformNode.Create;
Transform109.Translation := Vector3(0.2, 0.07, -0.02);
Shape110 := TShapeNode.Create;
Box111 := TBoxNode.Create;
Box111.Size := Vector3(0.55, 0.22, 0.01);
Shape110.Geometry := Box111;
Appearance112 := TAppearanceNode.Create;
Material113 := TMaterialNode.Create;
Material113.DiffuseColor := Vector3(0.2, 0.2, 0.2);
Material113.Transparency := 0.4;
Appearance112.Material := Material113;
Shape110.Appearance := Appearance112;
Transform109.FdChildren.Add(Shape110);
Transform108.FdChildren.Add(Transform109);
Shape114 := TShapeNode.Create;
Text115 := TTextNode.Create;
Text115.X3DName := 'protoText';
Text115.SetText(['a=']);
Text115.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
FontStyle116 := TFontStyleNode.Create;
FontStyle116.Style := fsBold;
FontStyle116.Size := 0.23;
Text115.FontStyle := FontStyle116;
Shape114.Geometry := Text115;
Appearance117 := TAppearanceNode.Create;
Material118 := TMaterialNode.Create;
Appearance117.Material := Material118;
Shape114.Appearance := Appearance117;
end;

procedure InitfreewrlslidersPart8;
begin
Transform108.FdChildren.Add(Shape114);
Transform106.FdChildren.Add(Transform108);
Transform105.FdChildren.Add(Transform106);
Group104.FdChildren.Add(Transform105);
Script119 := TScriptNode.Create;
Script119.X3DName := 'protoValueTransformerScript';
Script119.DirectOutput := True;
Script119.MustEvaluate := True;
FieldVal120 := TSFFloat.CreateUndefined(Script119, True, 'protoScale');
Script119.AddCustomFieldOrEvent(FieldVal120);
FieldVal121 := TMFString.CreateUndefined(Script119, False, 'petNames');
Script119.AddCustomFieldOrEvent(FieldVal121);
FieldVal122 := TSFString.CreateUndefined(Script119, True, 'protoParameterName');
Script119.AddCustomFieldOrEvent(FieldVal122);
FieldVal123 := TSFString.CreateUndefined(Script119, False, 'protoTargetEvent');
Script119.AddCustomFieldOrEvent(FieldVal123);
FieldVal124 := TSFNode.CreateUndefined(Script119, True, 'protoScript');
Script119.AddCustomFieldOrEvent(FieldVal124);
FieldVal125 := TSFVec3f.CreateEvent(Script119, 'newTranslation', True);
Script119.AddCustomFieldOrEvent(FieldVal125);
FieldVal126 := TMFString.CreateEvent(Script119, 'protoText_changed', False);
Script119.AddCustomFieldOrEvent(FieldVal126);
Script119.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script119.FieldOrEvent('petNames', True).IsClauseNamesAdd('petNames');
Script119.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script119.FieldOrEvent('protoTargetEvent', True).IsClauseNamesAdd('targetEvent');
Script119.FieldOrEvent('protoScript', True).IsClauseNamesAdd('orbScript');
Script119.SetUrl(['compiled:' + LineEnding +
  'newTranslation=Script119_newTranslation']);
Group104.FdChildren.Add(Script119);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
SafeAddRoute(Group104, PlaneSensor107.AnyEvent('translation_changed', False), Transform108.AnyEvent('set_translation', False));
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
SafeAddRoute(Group104, PlaneSensor107.AnyEvent('translation_changed', False), FieldVal125);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.string }
SafeAddRoute(Group104, FieldVal126, Text115.FdString.EventIn);
ProtoDeclare91.Node.FdChildren.Add(Group104);
X3D0.AddPrototype(ProtoDeclare91);
ProtoInstance130 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare91);
ProtoInstance130.X3DName := 'aPI';
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('sliderTranslation') <> nil) then (ProtoInstance130.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
end;

procedure InitfreewrlslidersPart9;
begin
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('transformTranslation') <> nil) then (ProtoInstance130.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('sensorOffset') <> nil) then (ProtoInstance130.Field('sensorOffset') as TSFVec3f).Value := Vector3(0.166667, 0, 0);
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('textString') <> nil) then (ProtoInstance130.Field('textString') as TMFString).Send(['a=5.00']);
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('parameterScale') <> nil) then (ProtoInstance130.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('parameterName') <> nil) then (ProtoInstance130.Field('parameterName') as TSFString).Value := 'a';
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('targetEvent') <> nil) then (ProtoInstance130.Field('targetEvent') as TSFString).Value := 'set_a';
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('petNames') <> nil) then (ProtoInstance130.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if (ProtoInstance130 <> nil) and (ProtoInstance130.Field('orbScript') <> nil) then (ProtoInstance130.Field('orbScript') as TSFNode).Value := Script62;
ProtoInstance130Inst := nil;
if ProtoInstance130 <> nil then
  try
    ProtoInstance130Inst := ProtoInstance130.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance130);
      ProtoInstance130Inst := nil;
    end;
  end;
if ProtoInstance130Inst <> nil then LayoutLayer81.FdChildren.Add(ProtoInstance130Inst);
ProtoInstance141 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare91);
ProtoInstance141.X3DName := 'bPI';
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('sliderTranslation') <> nil) then (ProtoInstance141.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('transformTranslation') <> nil) then (ProtoInstance141.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('sensorOffset') <> nil) then (ProtoInstance141.Field('sensorOffset') as TSFVec3f).Value := Vector3(0.166667, 0, 0);
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('textString') <> nil) then (ProtoInstance141.Field('textString') as TMFString).Send(['b=5.00']);
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('parameterScale') <> nil) then (ProtoInstance141.Field('parameterScale') as TSFFloat).Value := 30;
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('parameterName') <> nil) then (ProtoInstance141.Field('parameterName') as TSFString).Value := 'b';
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('targetEvent') <> nil) then (ProtoInstance141.Field('targetEvent') as TSFString).Value := 'set_b';
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('petNames') <> nil) then (ProtoInstance141.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if (ProtoInstance141 <> nil) and (ProtoInstance141.Field('orbScript') <> nil) then (ProtoInstance141.Field('orbScript') as TSFNode).Value := Script62;
ProtoInstance141Inst := nil;
if ProtoInstance141 <> nil then
  try
    ProtoInstance141Inst := ProtoInstance141.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance141);
      ProtoInstance141Inst := nil;
    end;
  end;
if ProtoInstance141Inst <> nil then LayoutLayer81.FdChildren.Add(ProtoInstance141Inst);
ProtoInstance152 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare91);
ProtoInstance152.X3DName := 'cPI';
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('sliderTranslation') <> nil) then (ProtoInstance152.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('transformTranslation') <> nil) then (ProtoInstance152.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('sensorOffset') <> nil) then (ProtoInstance152.Field('sensorOffset') as TSFVec3f).Value := Vector3(0.25, 0, 0);
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('textString') <> nil) then (ProtoInstance152.Field('textString') as TMFString).Send(['c=5.00']);
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('parameterScale') <> nil) then (ProtoInstance152.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('parameterName') <> nil) then (ProtoInstance152.Field('parameterName') as TSFString).Value := 'c';
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('targetEvent') <> nil) then (ProtoInstance152.Field('targetEvent') as TSFString).Value := 'set_c';
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('petNames') <> nil) then (ProtoInstance152.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if (ProtoInstance152 <> nil) and (ProtoInstance152.Field('orbScript') <> nil) then (ProtoInstance152.Field('orbScript') as TSFNode).Value := Script62;
ProtoInstance152Inst := nil;
if ProtoInstance152 <> nil then
  try
    ProtoInstance152Inst := ProtoInstance152.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance152);
      ProtoInstance152Inst := nil;
    end;
  end;
if ProtoInstance152Inst <> nil then LayoutLayer81.FdChildren.Add(ProtoInstance152Inst);
ProtoInstance163 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare91);
ProtoInstance163.X3DName := 'dPI';
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('sliderTranslation') <> nil) then (ProtoInstance163.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('transformTranslation') <> nil) then (ProtoInstance163.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
end;

procedure InitfreewrlslidersPart10;
begin
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('sensorOffset') <> nil) then (ProtoInstance163.Field('sensorOffset') as TSFVec3f).Value := Vector3(0.25, 0, 0);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('textString') <> nil) then (ProtoInstance163.Field('textString') as TMFString).Send(['d=5.00']);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('parameterScale') <> nil) then (ProtoInstance163.Field('parameterScale') as TSFFloat).Value := 20;
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('parameterName') <> nil) then (ProtoInstance163.Field('parameterName') as TSFString).Value := 'd';
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('targetEvent') <> nil) then (ProtoInstance163.Field('targetEvent') as TSFString).Value := 'set_d';
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('petNames') <> nil) then (ProtoInstance163.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if (ProtoInstance163 <> nil) and (ProtoInstance163.Field('orbScript') <> nil) then (ProtoInstance163.Field('orbScript') as TSFNode).Value := Script62;
ProtoInstance163Inst := nil;
if ProtoInstance163 <> nil then
  try
    ProtoInstance163Inst := ProtoInstance163.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance163);
      ProtoInstance163Inst := nil;
    end;
  end;
if ProtoInstance163Inst <> nil then LayoutLayer81.FdChildren.Add(ProtoInstance163Inst);
ProtoInstance174 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare91);
ProtoInstance174.X3DName := 'tdeltaPI';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('sliderTranslation') <> nil) then (ProtoInstance174.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('transformTranslation') <> nil) then (ProtoInstance174.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('sensorOffset') <> nil) then (ProtoInstance174.Field('sensorOffset') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('textString') <> nil) then (ProtoInstance174.Field('textString') as TMFString).Send(['tdelta=0.00']);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('parameterScale') <> nil) then (ProtoInstance174.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('parameterName') <> nil) then (ProtoInstance174.Field('parameterName') as TSFString).Value := 'tdelta';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('targetEvent') <> nil) then (ProtoInstance174.Field('targetEvent') as TSFString).Value := 'set_tdelta';
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('petNames') <> nil) then (ProtoInstance174.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if (ProtoInstance174 <> nil) and (ProtoInstance174.Field('orbScript') <> nil) then (ProtoInstance174.Field('orbScript') as TSFNode).Value := Script62;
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
if ProtoInstance174Inst <> nil then LayoutLayer81.FdChildren.Add(ProtoInstance174Inst);
ProtoInstance185 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare91);
ProtoInstance185.X3DName := 'pdeltaPI';
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('sliderTranslation') <> nil) then (ProtoInstance185.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('transformTranslation') <> nil) then (ProtoInstance185.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('sensorOffset') <> nil) then (ProtoInstance185.Field('sensorOffset') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('textString') <> nil) then (ProtoInstance185.Field('textString') as TMFString).Send(['pdelta=0.00']);
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('parameterScale') <> nil) then (ProtoInstance185.Field('parameterScale') as TSFFloat).Value := 6.28;
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('parameterName') <> nil) then (ProtoInstance185.Field('parameterName') as TSFString).Value := 'pdelta';
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('targetEvent') <> nil) then (ProtoInstance185.Field('targetEvent') as TSFString).Value := 'set_pdelta';
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('petNames') <> nil) then (ProtoInstance185.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if (ProtoInstance185 <> nil) and (ProtoInstance185.Field('orbScript') <> nil) then (ProtoInstance185.Field('orbScript') as TSFNode).Value := Script62;
ProtoInstance185Inst := nil;
if ProtoInstance185 <> nil then
  try
    ProtoInstance185Inst := ProtoInstance185.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance185);
      ProtoInstance185Inst := nil;
    end;
  end;
if ProtoInstance185Inst <> nil then LayoutLayer81.FdChildren.Add(ProtoInstance185Inst);
LayerSet18.FdLayers.Add(LayoutLayer81);
Layer196 := TLayerNode.Create;
Layer196.Pickable := True;
Layer196.SetObjectType(['ALL']);
Viewpoint197 := TViewpointNode.Create;
end;

procedure InitfreewrlslidersPart11;
begin
Viewpoint197.Description := 'Bumpy Flower View';
Viewpoint197.FieldOfView := 1.570796;
Viewpoint197.Position := Vector3(0, 1.75, 80);
Layer196.FdChildren.Add(Viewpoint197);
LayerSet18.FdLayers.Add(Layer196);
X3D0.FdChildren.Add(LayerSet18);
end;

function Createfreewrlsliders: TX3DRootNode;
var
  Binder: TfreewrlslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript62List) do
    FreeAndNil(CompiledScript62List[_i]);
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript119List) do
    FreeAndNil(CompiledScript119List[_i]);
  SetLength(CompiledScript119List, 0);
  InitfreewrlslidersPart0;
  InitfreewrlslidersPart1;
  InitfreewrlslidersPart2;
  InitfreewrlslidersPart3;
  InitfreewrlslidersPart4;
  InitfreewrlslidersPart5;
  InitfreewrlslidersPart6;
  InitfreewrlslidersPart7;
  InitfreewrlslidersPart8;
  InitfreewrlslidersPart9;
  InitfreewrlslidersPart10;
  InitfreewrlslidersPart11;
  Binder := TfreewrlslidersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterfreewrlslidersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript62List[_i].Initialized) then
      CompiledScript62List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript119List) do
  begin
    CompiledScript119List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachfreewrlslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].Detach;
    FreeAndNil(CompiledScript62List[_i]);
  end;
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript119List) do
  begin
    CompiledScript119List[_i].Detach;
    FreeAndNil(CompiledScript119List[_i]);
  end;
  SetLength(CompiledScript119List, 0);
end;

procedure UpdatefreewrlslidersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript62List) do
    CompiledScript62List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript119List) do
    CompiledScript119List[_i].Update(SecondsPassed);
end;

function HandleKeyfreewrlslidersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript62List) > 0 do
  begin
    FreeAndNil(CompiledScript62List[High(CompiledScript62List)]);
    SetLength(CompiledScript62List, Length(CompiledScript62List) - 1);
  end;
  while Length(CompiledScript119List) > 0 do
  begin
    FreeAndNil(CompiledScript119List[High(CompiledScript119List)]);
    SetLength(CompiledScript119List, Length(CompiledScript119List) - 1);
  end;
end.
