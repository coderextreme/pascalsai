unit arcold;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createarcold: TX3DRootNode;
procedure RegisterarcoldScripts(const Scene: TCastleSceneCore);
procedure DetacharcoldScripts;
procedure UpdatearcoldScripts(const SecondsPassed: Single);
function HandleKeyarcoldScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript38Script_JsTimerKind = (TScript38Script_tkSayLater, TScript38Script_tkDelayedBeep, TScript38Script_tkGeneric);
  TScript38Script_JsTimer = record
    Id: Integer;
    Kind: TScript38Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript38Script_JsTimerArray = array of TScript38Script_JsTimer;
  TScript38Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript38Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript38Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript38Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript38Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript38Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript38Script_MFVec3Array = array of TVector3;
  TScript38Script = class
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
    FkeyValue: TScript38Script_MFVec3Array;
    FEvent_keyValue: TX3DEvent;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FMasterGain: Single;
    FTimers: TScript38Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript38Script_JsBeepEvent;
    FOnSpeak: TScript38Script_JsSpeechEvent;
    FOnStopSpeech: TScript38Script_JsStopSpeechEvent;
    FOnSaveText: TScript38Script_JsSaveTextEvent;
    FOnApplyImport: TScript38Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript38Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AEvent_keyValue: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript38Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript38Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript38Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript38Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript38Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript38Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript57Script_JsTimerKind = (TScript57Script_tkSayLater, TScript57Script_tkDelayedBeep, TScript57Script_tkGeneric);
  TScript57Script_JsTimer = record
    Id: Integer;
    Kind: TScript57Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript57Script_JsTimerArray = array of TScript57Script_JsTimer;
  TScript57Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript57Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript57Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript57Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript57Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript57Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript57Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript57Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fstartnode: TX3DNode;
    FField_startnode: TSFNode;
    FBack_startnode: TSFNode;
    FDirty_startnode: Boolean;
    FFlushing_startnode: Boolean;
    Fendnode: TX3DNode;
    FField_endnode: TSFNode;
    FBack_endnode: TSFNode;
    FDirty_endnode: Boolean;
    FFlushing_endnode: Boolean;
    Ftransnode: TX3DNode;
    FField_transnode: TSFNode;
    FBack_transnode: TSFNode;
    FDirty_transnode: Boolean;
    FFlushing_transnode: Boolean;
    Frotscalenode: TX3DNode;
    FField_rotscalenode: TSFNode;
    FBack_rotscalenode: TSFNode;
    FDirty_rotscalenode: Boolean;
    FFlushing_rotscalenode: Boolean;
    FMasterGain: Single;
    FTimers: TScript57Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript57Script_JsBeepEvent;
    FOnSpeak: TScript57Script_JsSpeechEvent;
    FOnStopSpeech: TScript57Script_JsStopSpeechEvent;
    FOnSaveText: TScript57Script_JsSaveTextEvent;
    FOnApplyImport: TScript57Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript57Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript57Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript57Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript57Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript57Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript57Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript57Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript57Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript57Script_Rec0;
    procedure Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_startpoint(Value: TX3DField; const Time: TX3DTime);
    procedure Set_endpoint(Value: TX3DField; const Time: TX3DTime);
  end;

  TarcoldScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group7: TGroupNode;
  Viewpoint8: TViewpointNode;
  Background9: TBackgroundNode;
  Transform10: TTransformNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  Cylinder15: TCylinderNode;
  Transform16: TTransformNode;
  Transform17: TTransformNode;
  Shape18: TShapeNode;
  Appearance19: TAppearanceNode;
  Material20: TMaterialNode;
  Cylinder21: TCylinderNode;
  Transform22: TTransformNode;
  Transform23: TTransformNode;
  Shape24: TShapeNode;
  Appearance25: TAppearanceNode;
  Material26: TMaterialNode;
  Cylinder27: TCylinderNode;
  ProtoDeclare28: TX3DPrototype;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFVec3f;
  Transform32: TTransformNode;
  Shape33: TShapeNode;
  Sphere34: TSphereNode;
  Appearance35: TAppearanceNode;
  Material36: TMaterialNode;
  PositionInterpolator37: TPositionInterpolatorNode;
  Script38: TScriptNode;
  FieldVal39: TSFVec3f;
  FieldVal40: TSFVec3f;
  FieldVal41: TX3DEvent;
  FieldVal42: TX3DEvent;
  CompiledScript38List: array of TScript38Script;
  TimeSensor43: TTimeSensorNode;
  ProtoDeclare48: TX3DPrototype;
  FieldDecl50: TX3DInterfaceDeclaration;
  FieldVal50: TSFNode;
  FieldDecl51: TX3DInterfaceDeclaration;
  FieldVal51: TSFNode;
  FieldDecl52: TX3DInterfaceDeclaration;
  FieldVal52: TSFNode;
  FieldDecl53: TX3DInterfaceDeclaration;
  FieldVal53: TSFNode;
  FieldDecl54: TX3DInterfaceDeclaration;
  FieldVal54: TX3DEvent;
  FieldDecl55: TX3DInterfaceDeclaration;
  FieldVal55: TX3DEvent;
  Script57: TScriptNode;
  FieldVal58: TSFNode;
  FieldVal59: TSFNode;
  FieldVal60: TSFNode;
  FieldVal61: TSFNode;
  FieldVal62: TX3DEvent;
  FieldVal63: TX3DEvent;
  CompiledScript57List: array of TScript57Script;
  ProtoInstance64: TX3DPrototypeNode;
  ProtoInstance64Inst: TX3DNode;
  ProtoInstance65: TX3DPrototypeNode;
  ProtoInstance65Inst: TX3DNode;
  ProtoInstance66: TX3DPrototypeNode;
  ProtoInstance66Inst: TX3DNode;
  ProtoInstance67: TX3DPrototypeNode;
  ProtoInstance67Inst: TX3DNode;
  ProtoInstance68: TX3DPrototypeNode;
  ProtoInstance68Inst: TX3DNode;
  ProtoInstance77: TX3DPrototypeNode;
  ProtoInstance77Inst: TX3DNode;
  ProtoInstance86: TX3DPrototypeNode;
  ProtoInstance86Inst: TX3DNode;

constructor TScript38Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AEvent_keyValue: TX3DEvent = nil);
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

class function TScript38Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript38Script;
begin
  Result := TScript38Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.AnyEvent('keyValue'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript38Script.Destroy;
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

procedure TScript38Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript38Script.FlushOutputs(const Time: TX3DTime);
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

function TScript38Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript38Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript38Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript38Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript38Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript38Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript38Script.JsSpeechCancel;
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

function TScript38Script.JsSetTimeout(const AKind: TScript38Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript38Script.JsClearTimeout(const AId: Integer);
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

function TScript38Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript38Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript38Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript38Script.Consume(const E: String);
begin
end;

procedure TScript38Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript38Script_JsTimer;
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
      TScript38Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript38Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript38Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript38Script.Set_location(Value: TX3DField; const Time: TX3DTime);
var
  _arr0: TScript38Script_MFVec3Array;
begin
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

constructor TScript57Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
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
  FFlushing_startnode := False;
  Fendnode := nil;
  FField_endnode := nil;
  FBack_endnode := TSFNode.CreateUndefined(nil, False, 'endnode');
  FDirty_endnode := False;
  FFlushing_endnode := False;
  Ftransnode := nil;
  FField_transnode := nil;
  FBack_transnode := TSFNode.CreateUndefined(nil, False, 'transnode');
  FDirty_transnode := False;
  FFlushing_transnode := False;
  Frotscalenode := nil;
  FField_rotscalenode := nil;
  FBack_rotscalenode := TSFNode.CreateUndefined(nil, False, 'rotscalenode');
  FDirty_rotscalenode := False;
  FFlushing_rotscalenode := False;
  FField_startnode := AField_startnode;
  if AField_startnode <> nil then Fstartnode := AField_startnode.Value;
  FField_endnode := AField_endnode;
  if AField_endnode <> nil then Fendnode := AField_endnode.Value;
  FField_transnode := AField_transnode;
  if AField_transnode <> nil then Ftransnode := AField_transnode.Value;
  FField_rotscalenode := AField_rotscalenode;
  if AField_rotscalenode <> nil then Frotscalenode := AField_rotscalenode.Value;
end;

class function TScript57Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript57Script;
begin
  Result := TScript57Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('transnode') as TSFNode, AScriptNode.FieldOrEvent('rotscalenode') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript57Script.Destroy;
begin
  FreeAndNil(FBack_startnode);
  FreeAndNil(FBack_endnode);
  FreeAndNil(FBack_transnode);
  FreeAndNil(FBack_rotscalenode);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript57Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript57Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_startnode then
  begin
    FDirty_startnode := False;
    if FField_startnode <> nil then
    begin
      FField_startnode.Value := Fstartnode;
      FBack_startnode.Value := Fstartnode;
      FFlushing_startnode := True;
      try
        if (FField_startnode.ParentNode is TX3DNode) and (TX3DNode(FField_startnode.ParentNode).Scene <> nil) then
          FField_startnode.EventOut.Send(FBack_startnode, TX3DNode(FField_startnode.ParentNode).Scene.NextEventTime)
        else
          FField_startnode.EventOut.Send(FBack_startnode, Time);
      finally
        FFlushing_startnode := False;
      end;
    end;
  end;
  if FDirty_endnode then
  begin
    FDirty_endnode := False;
    if FField_endnode <> nil then
    begin
      FField_endnode.Value := Fendnode;
      FBack_endnode.Value := Fendnode;
      FFlushing_endnode := True;
      try
        if (FField_endnode.ParentNode is TX3DNode) and (TX3DNode(FField_endnode.ParentNode).Scene <> nil) then
          FField_endnode.EventOut.Send(FBack_endnode, TX3DNode(FField_endnode.ParentNode).Scene.NextEventTime)
        else
          FField_endnode.EventOut.Send(FBack_endnode, Time);
      finally
        FFlushing_endnode := False;
      end;
    end;
  end;
  if FDirty_transnode then
  begin
    FDirty_transnode := False;
    if FField_transnode <> nil then
    begin
      FField_transnode.Value := Ftransnode;
      FBack_transnode.Value := Ftransnode;
      FFlushing_transnode := True;
      try
        if (FField_transnode.ParentNode is TX3DNode) and (TX3DNode(FField_transnode.ParentNode).Scene <> nil) then
          FField_transnode.EventOut.Send(FBack_transnode, TX3DNode(FField_transnode.ParentNode).Scene.NextEventTime)
        else
          FField_transnode.EventOut.Send(FBack_transnode, Time);
      finally
        FFlushing_transnode := False;
      end;
    end;
  end;
  if FDirty_rotscalenode then
  begin
    FDirty_rotscalenode := False;
    if FField_rotscalenode <> nil then
    begin
      FField_rotscalenode.Value := Frotscalenode;
      FBack_rotscalenode.Value := Frotscalenode;
      FFlushing_rotscalenode := True;
      try
        if (FField_rotscalenode.ParentNode is TX3DNode) and (TX3DNode(FField_rotscalenode.ParentNode).Scene <> nil) then
          FField_rotscalenode.EventOut.Send(FBack_rotscalenode, TX3DNode(FField_rotscalenode.ParentNode).Scene.NextEventTime)
        else
          FField_rotscalenode.EventOut.Send(FBack_rotscalenode, Time);
      finally
        FFlushing_rotscalenode := False;
      end;
    end;
  end;
end;

function TScript57Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript57Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript57Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript57Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript57Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript57Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript57Script.JsSpeechCancel;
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

function TScript57Script.JsSetTimeout(const AKind: TScript57Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript57Script.JsClearTimeout(const AId: Integer);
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

function TScript57Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript57Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript57Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript57Script.Consume(const E: String);
begin
end;

procedure TScript57Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript57Script_JsTimer;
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
      TScript57Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript57Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript57Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript57Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript57Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript57Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript57Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript57Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript57Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript57Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript57Script_Rec0;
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

procedure TScript57Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript57Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Ftransnode, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscalenode, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscalenode, 'scale', trafo.scale, Time);
end;

procedure TScript57Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript57Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFVec3f) then Exit;
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript57Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFVec3f) then Exit;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), (TSFVec3f(Value)).Value, Time);
  FlushOutputs(Time);
end;

procedure TarcoldScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script38_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript38List);
    Prefix := 'Script38_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location']);
    SetLength(CompiledScript38List, Idx + 1);
    CompiledScript38List[Idx] := TScript38Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script57_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript57List);
    Prefix := 'Script57_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint']);
    SetLength(CompiledScript57List, Idx + 1);
    CompiledScript57List[Idx] := TScript57Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitarcoldPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'arcold.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/arc.x3d';
X3D0.Meta['description'] := 'an attempt to implement an arc in a graph';
Group7 := TGroupNode.Create;
Viewpoint8 := TViewpointNode.Create;
Viewpoint8.Position := Vector3(0, 0, 5);
Viewpoint8.Description := 'a moving graph';
Group7.FdChildren.Add(Viewpoint8);
Background9 := TBackgroundNode.Create;
Background9.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group7.FdChildren.Add(Background9);
Transform10 := TTransformNode.Create;
Transform10.X3DName := 'trans1';
Transform11 := TTransformNode.Create;
Transform11.X3DName := 'rotscale1';
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
Cylinder15 := TCylinderNode.Create;
Cylinder15.Radius := 0.1;
Shape12.Geometry := Cylinder15;
Transform11.FdChildren.Add(Shape12);
Transform10.FdChildren.Add(Transform11);
Group7.FdChildren.Add(Transform10);
Transform16 := TTransformNode.Create;
Transform16.X3DName := 'trans2';
Transform17 := TTransformNode.Create;
Transform17.X3DName := 'rotscale2';
Shape18 := TShapeNode.Create;
Appearance19 := TAppearanceNode.Create;
Material20 := TMaterialNode.Create;
end;

procedure InitarcoldPart1;
begin
Material20.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Appearance19.Material := Material20;
Shape18.Appearance := Appearance19;
Cylinder21 := TCylinderNode.Create;
Cylinder21.Radius := 0.1;
Shape18.Geometry := Cylinder21;
Transform17.FdChildren.Add(Shape18);
Transform16.FdChildren.Add(Transform17);
Group7.FdChildren.Add(Transform16);
Transform22 := TTransformNode.Create;
Transform22.X3DName := 'trans3';
Transform23 := TTransformNode.Create;
Transform23.X3DName := 'rotscale3';
Shape24 := TShapeNode.Create;
Appearance25 := TAppearanceNode.Create;
Material26 := TMaterialNode.Create;
Material26.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Appearance25.Material := Material26;
Shape24.Appearance := Appearance25;
Cylinder27 := TCylinderNode.Create;
Cylinder27.Radius := 0.1;
Shape24.Geometry := Cylinder27;
Transform23.FdChildren.Add(Shape24);
Transform22.FdChildren.Add(Transform23);
Group7.FdChildren.Add(Transform22);
ProtoDeclare28 := CreateEmptyPrototype('point');
ProtoDeclare28.X3DName := 'point';
ProtoDeclare28.X3DName := 'point';
FieldVal30 := TSFVec3f.Create(nil, True, 'translation', Vector3(0, 0, 0));
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
ProtoDeclare28.InterfaceDeclarations.Add(FieldDecl30);
Transform32 := TTransformNode.Create;
Transform32.X3DName := 'node';
Transform32.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Shape33 := TShapeNode.Create;
Sphere34 := TSphereNode.Create;
Sphere34.Radius := 0.1;
Shape33.Geometry := Sphere34;
end;

procedure InitarcoldPart2;
begin
Appearance35 := TAppearanceNode.Create;
Material36 := TMaterialNode.Create;
Material36.DiffuseColor := Vector3(1, 0, 0);
Appearance35.Material := Material36;
Shape33.Appearance := Appearance35;
Transform32.FdChildren.Add(Shape33);
PositionInterpolator37 := TPositionInterpolatorNode.Create;
PositionInterpolator37.X3DName := 'PI1';
PositionInterpolator37.SetKey([0, 1]);
PositionInterpolator37.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform32.FdChildren.Add(PositionInterpolator37);
Script38 := TScriptNode.Create;
Script38.X3DName := 'MB1';
FieldVal39 := TSFVec3f.Create(Script38, True, 'translation', Vector3(50, 50, 0));
Script38.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFVec3f.Create(Script38, True, 'old', Vector3(0, 0, 0));
Script38.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFTime.CreateEvent(Script38, 'set_location', True);
Script38.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TMFVec3f.CreateEvent(Script38, 'keyValue', False);
Script38.AddCustomFieldOrEvent(FieldVal42);
Script38.SetUrl(['compiled:' + LineEnding +
  'set_location=Script38_set_location']);
Transform32.FdChildren.Add(Script38);
TimeSensor43 := TTimeSensorNode.Create;
TimeSensor43.X3DName := 'CL1';
TimeSensor43.CycleInterval := 3;
TimeSensor43.Loop := True;
Transform32.FdChildren.Add(TimeSensor43);
{ ROUTE CL1.cycleTime TO MB1.set_location }
SafeAddRoute(Transform32, TimeSensor43.EventCycleTime, FieldVal41);
{ ROUTE CL1.fraction_changed TO PI1.set_fraction }
SafeAddRoute(Transform32, TimeSensor43.AnyEvent('fraction_changed', False), PositionInterpolator37.EventSet_fraction);
{ ROUTE MB1.keyValue TO PI1.keyValue }
SafeAddRoute(Transform32, FieldVal42, PositionInterpolator37.FdKeyValue.EventIn);
{ ROUTE PI1.value_changed TO node.set_translation }
SafeAddRoute(Transform32, PositionInterpolator37.AnyEvent('value_changed', False), Transform32.AnyEvent('set_translation', False));
ProtoDeclare28.Node.FdChildren.Add(Transform32);
X3D0.AddPrototype(ProtoDeclare28);
{ from doug sanden }
ProtoDeclare48 := CreateEmptyPrototype('x3dconnector');
end;

procedure InitarcoldPart3;
begin
ProtoDeclare48.X3DName := 'x3dconnector';
ProtoDeclare48.X3DName := 'x3dconnector';
FieldVal50 := TSFNode.CreateUndefined(nil, True, 'startnode');
FieldDecl50 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl50.FieldOrEvent := FieldVal50;
FieldVal50.ParentInterfaceDeclaration := FieldDecl50;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl50);
FieldVal51 := TSFNode.CreateUndefined(nil, True, 'endnode');
FieldDecl51 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl51.FieldOrEvent := FieldVal51;
FieldVal51.ParentInterfaceDeclaration := FieldDecl51;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl51);
FieldVal52 := TSFNode.CreateUndefined(nil, True, 'transnode');
FieldDecl52 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl52.FieldOrEvent := FieldVal52;
FieldVal52.ParentInterfaceDeclaration := FieldDecl52;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl52);
FieldVal53 := TSFNode.CreateUndefined(nil, True, 'rotscalenode');
FieldDecl53 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl53.FieldOrEvent := FieldVal53;
FieldVal53.ParentInterfaceDeclaration := FieldDecl53;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl53);
FieldVal54 := TSFVec3f.CreateEvent(nil, 'set_startpoint', True);
FieldDecl54 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl54.FieldOrEvent := FieldVal54;
FieldVal54.ParentInterfaceDeclaration := FieldDecl54;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl54);
FieldVal55 := TSFVec3f.CreateEvent(nil, 'set_endpoint', True);
FieldDecl55 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl55.FieldOrEvent := FieldVal55;
FieldVal55.ParentInterfaceDeclaration := FieldDecl55;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl55);
Script57 := TScriptNode.Create;
Script57.X3DName := 'S1';
FieldVal58 := TSFNode.CreateUndefined(Script57, True, 'startnode');
Script57.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFNode.CreateUndefined(Script57, True, 'endnode');
Script57.AddCustomFieldOrEvent(FieldVal59);
FieldVal60 := TSFNode.CreateUndefined(Script57, True, 'transnode');
Script57.AddCustomFieldOrEvent(FieldVal60);
end;

procedure InitarcoldPart4;
begin
FieldVal61 := TSFNode.CreateUndefined(Script57, True, 'rotscalenode');
Script57.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TSFVec3f.CreateEvent(Script57, 'set_startpoint', True);
Script57.AddCustomFieldOrEvent(FieldVal62);
FieldVal63 := TSFVec3f.CreateEvent(Script57, 'set_endpoint', True);
Script57.AddCustomFieldOrEvent(FieldVal63);
Script57.FieldOrEvent('startnode', True).IsClauseNamesAdd('startnode');
Script57.FieldOrEvent('endnode', True).IsClauseNamesAdd('endnode');
Script57.FieldOrEvent('transnode', True).IsClauseNamesAdd('transnode');
Script57.FieldOrEvent('rotscalenode', True).IsClauseNamesAdd('rotscalenode');
Script57.FieldOrEvent('set_startpoint', True).IsClauseNamesAdd('set_startpoint');
Script57.FieldOrEvent('set_endpoint', True).IsClauseNamesAdd('set_endpoint');
Script57.SetUrl(['compiled:' + LineEnding +
  'initialize=Script57_initialize' + LineEnding +
  'set_startpoint=Script57_set_startpoint' + LineEnding +
  'set_endpoint=Script57_set_endpoint']);
ProtoDeclare48.Node.FdChildren.Add(Script57);
X3D0.AddPrototype(ProtoDeclare48);
ProtoInstance64 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare28);
ProtoInstance64.X3DName := 'G1';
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
if ProtoInstance64Inst <> nil then Group7.FdChildren.Add(ProtoInstance64Inst);
ProtoInstance65 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare28);
ProtoInstance65.X3DName := 'G2';
ProtoInstance65Inst := nil;
if ProtoInstance65 <> nil then
  try
    ProtoInstance65Inst := ProtoInstance65.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance65);
      ProtoInstance65Inst := nil;
    end;
  end;
if ProtoInstance65Inst <> nil then Group7.FdChildren.Add(ProtoInstance65Inst);
ProtoInstance66 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare28);
ProtoInstance66.X3DName := 'G3';
ProtoInstance66Inst := nil;
if ProtoInstance66 <> nil then
  try
    ProtoInstance66Inst := ProtoInstance66.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance66);
      ProtoInstance66Inst := nil;
    end;
  end;
if ProtoInstance66Inst <> nil then Group7.FdChildren.Add(ProtoInstance66Inst);
ProtoInstance67 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare28);
ProtoInstance67.X3DName := 'G4';
ProtoInstance67Inst := nil;
if ProtoInstance67 <> nil then
  try
    ProtoInstance67Inst := ProtoInstance67.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance67);
      ProtoInstance67Inst := nil;
    end;
  end;
if ProtoInstance67Inst <> nil then Group7.FdChildren.Add(ProtoInstance67Inst);
ProtoInstance68 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare48);
ProtoInstance68.X3DName := 'connector1';
if (ProtoInstance64Inst <> nil) and (ProtoInstance68 <> nil) and (ProtoInstance68.Field('startnode') <> nil) then (ProtoInstance68.Field('startnode') as TSFNode).Value := ProtoInstance64Inst;
if (ProtoInstance65Inst <> nil) and (ProtoInstance68 <> nil) and (ProtoInstance68.Field('endnode') <> nil) then (ProtoInstance68.Field('endnode') as TSFNode).Value := ProtoInstance65Inst;
if (ProtoInstance68 <> nil) and (ProtoInstance68.Field('transnode') <> nil) then (ProtoInstance68.Field('transnode') as TSFNode).Value := Transform10;
if (ProtoInstance68 <> nil) and (ProtoInstance68.Field('rotscalenode') <> nil) then (ProtoInstance68.Field('rotscalenode') as TSFNode).Value := Transform11;
ProtoInstance68Inst := nil;
if ProtoInstance68 <> nil then
  try
    ProtoInstance68Inst := ProtoInstance68.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance68);
      ProtoInstance68Inst := nil;
    end;
  end;
if ProtoInstance68Inst <> nil then Group7.FdChildren.Add(ProtoInstance68Inst);
ProtoInstance77 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare48);
end;

procedure InitarcoldPart5;
begin
ProtoInstance77.X3DName := 'connector2';
if (ProtoInstance64Inst <> nil) and (ProtoInstance77 <> nil) and (ProtoInstance77.Field('startnode') <> nil) then (ProtoInstance77.Field('startnode') as TSFNode).Value := ProtoInstance64Inst;
if (ProtoInstance66Inst <> nil) and (ProtoInstance77 <> nil) and (ProtoInstance77.Field('endnode') <> nil) then (ProtoInstance77.Field('endnode') as TSFNode).Value := ProtoInstance66Inst;
if (ProtoInstance77 <> nil) and (ProtoInstance77.Field('transnode') <> nil) then (ProtoInstance77.Field('transnode') as TSFNode).Value := Transform16;
if (ProtoInstance77 <> nil) and (ProtoInstance77.Field('rotscalenode') <> nil) then (ProtoInstance77.Field('rotscalenode') as TSFNode).Value := Transform17;
ProtoInstance77Inst := nil;
if ProtoInstance77 <> nil then
  try
    ProtoInstance77Inst := ProtoInstance77.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance77);
      ProtoInstance77Inst := nil;
    end;
  end;
if ProtoInstance77Inst <> nil then Group7.FdChildren.Add(ProtoInstance77Inst);
ProtoInstance86 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare48);
ProtoInstance86.X3DName := 'connector3';
if (ProtoInstance64Inst <> nil) and (ProtoInstance86 <> nil) and (ProtoInstance86.Field('startnode') <> nil) then (ProtoInstance86.Field('startnode') as TSFNode).Value := ProtoInstance64Inst;
if (ProtoInstance67Inst <> nil) and (ProtoInstance86 <> nil) and (ProtoInstance86.Field('endnode') <> nil) then (ProtoInstance86.Field('endnode') as TSFNode).Value := ProtoInstance67Inst;
if (ProtoInstance86 <> nil) and (ProtoInstance86.Field('transnode') <> nil) then (ProtoInstance86.Field('transnode') as TSFNode).Value := Transform22;
if (ProtoInstance86 <> nil) and (ProtoInstance86.Field('rotscalenode') <> nil) then (ProtoInstance86.Field('rotscalenode') as TSFNode).Value := Transform23;
ProtoInstance86Inst := nil;
if ProtoInstance86 <> nil then
  try
    ProtoInstance86Inst := ProtoInstance86.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance86);
      ProtoInstance86Inst := nil;
    end;
  end;
if ProtoInstance86Inst <> nil then Group7.FdChildren.Add(ProtoInstance86Inst);
{ ROUTE G1.translation_changed TO connector1.set_startpoint }
if (ProtoInstance64 <> nil) and (ProtoInstance68 <> nil) then SafeAddRoute(Group7, ProtoInstance64.FieldOrEvent('translation_changed'), ProtoInstance68.FieldOrEvent('set_startpoint'));
{ ROUTE G2.translation_changed TO connector1.set_endpoint }
if (ProtoInstance65 <> nil) and (ProtoInstance68 <> nil) then SafeAddRoute(Group7, ProtoInstance65.FieldOrEvent('translation_changed'), ProtoInstance68.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector2.set_startpoint }
if (ProtoInstance64 <> nil) and (ProtoInstance77 <> nil) then SafeAddRoute(Group7, ProtoInstance64.FieldOrEvent('translation_changed'), ProtoInstance77.FieldOrEvent('set_startpoint'));
{ ROUTE G3.translation_changed TO connector2.set_endpoint }
if (ProtoInstance66 <> nil) and (ProtoInstance77 <> nil) then SafeAddRoute(Group7, ProtoInstance66.FieldOrEvent('translation_changed'), ProtoInstance77.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector3.set_startpoint }
if (ProtoInstance64 <> nil) and (ProtoInstance86 <> nil) then SafeAddRoute(Group7, ProtoInstance64.FieldOrEvent('translation_changed'), ProtoInstance86.FieldOrEvent('set_startpoint'));
{ ROUTE G4.translation_changed TO connector3.set_endpoint }
if (ProtoInstance67 <> nil) and (ProtoInstance86 <> nil) then SafeAddRoute(Group7, ProtoInstance67.FieldOrEvent('translation_changed'), ProtoInstance86.FieldOrEvent('set_endpoint'));
X3D0.AddChildren([Group7]);
end;

function Createarcold: TX3DRootNode;
var
  Binder: TarcoldScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript38List) do
    FreeAndNil(CompiledScript38List[_i]);
  SetLength(CompiledScript38List, 0);
  for _i := 0 to High(CompiledScript57List) do
    FreeAndNil(CompiledScript57List[_i]);
  SetLength(CompiledScript57List, 0);
  InitarcoldPart0;
  InitarcoldPart1;
  InitarcoldPart2;
  InitarcoldPart3;
  InitarcoldPart4;
  InitarcoldPart5;
  Binder := TarcoldScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterarcoldScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript38List) do
  begin
    CompiledScript38List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript57List) do
  begin
    CompiledScript57List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript57List[_i].Initialized) then
      CompiledScript57List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetacharcoldScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript38List) do
  begin
    CompiledScript38List[_i].Detach;
    FreeAndNil(CompiledScript38List[_i]);
  end;
  SetLength(CompiledScript38List, 0);
  for _i := 0 to High(CompiledScript57List) do
  begin
    CompiledScript57List[_i].Detach;
    FreeAndNil(CompiledScript57List[_i]);
  end;
  SetLength(CompiledScript57List, 0);
end;

procedure UpdatearcoldScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript38List) do
    CompiledScript38List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript57List) do
    CompiledScript57List[_i].Update(SecondsPassed);
end;

function HandleKeyarcoldScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript38List) > 0 do
  begin
    FreeAndNil(CompiledScript38List[High(CompiledScript38List)]);
    SetLength(CompiledScript38List, Length(CompiledScript38List) - 1);
  end;
  while Length(CompiledScript57List) > 0 do
  begin
    FreeAndNil(CompiledScript57List[High(CompiledScript57List)]);
    SetLength(CompiledScript57List, Length(CompiledScript57List) - 1);
  end;
end.
