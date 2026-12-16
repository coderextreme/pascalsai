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
  TScript17Script_JsTimerKind = (TScript17Script_tkSayLater, TScript17Script_tkDelayedBeep, TScript17Script_tkGeneric);
  TScript17Script_JsTimer = record
    Id: Integer;
    Kind: TScript17Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript17Script_JsTimerArray = array of TScript17Script_JsTimer;
  TScript17Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript17Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript17Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript17Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript17Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript17Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript17Script_MFVec3Array = array of TVector3;
  TScript17Script = class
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
    FkeyValue: TScript17Script_MFVec3Array;
    FEvent_keyValue: TX3DEvent;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FMasterGain: Single;
    FTimers: TScript17Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript17Script_JsBeepEvent;
    FOnSpeak: TScript17Script_JsSpeechEvent;
    FOnStopSpeech: TScript17Script_JsStopSpeechEvent;
    FOnSaveText: TScript17Script_JsSaveTextEvent;
    FOnApplyImport: TScript17Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript17Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AEvent_keyValue: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript17Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript17Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript17Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript17Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript17Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript36Script_JsTimerKind = (TScript36Script_tkSayLater, TScript36Script_tkDelayedBeep, TScript36Script_tkGeneric);
  TScript36Script_JsTimer = record
    Id: Integer;
    Kind: TScript36Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript36Script_JsTimerArray = array of TScript36Script_JsTimer;
  TScript36Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript36Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript36Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript36Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript36Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript36Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript36Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript36Script = class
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
    Ftransnode: TX3DNode;
    FField_transnode: TSFNode;
    FBack_transnode: TSFNode;
    FDirty_transnode: Boolean;
    Frotscalenode: TX3DNode;
    FField_rotscalenode: TSFNode;
    FBack_rotscalenode: TSFNode;
    FDirty_rotscalenode: Boolean;
    FMasterGain: Single;
    FTimers: TScript36Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript36Script_JsBeepEvent;
    FOnSpeak: TScript36Script_JsSpeechEvent;
    FOnStopSpeech: TScript36Script_JsStopSpeechEvent;
    FOnSaveText: TScript36Script_JsSaveTextEvent;
    FOnApplyImport: TScript36Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript36Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript36Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript36Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript36Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript36Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript36Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript36Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript36Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript36Script_Rec0;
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
  Group6: TGroupNode;
  ProtoDeclare7: TX3DPrototype;
  FieldDecl9: TX3DInterfaceDeclaration;
  FieldVal9: TSFVec3f;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  Sphere15: TSphereNode;
  PositionInterpolator16: TPositionInterpolatorNode;
  Script17: TScriptNode;
  FieldVal18: TSFVec3f;
  FieldVal19: TSFVec3f;
  FieldVal20: TX3DEvent;
  FieldVal21: TX3DEvent;
  CompiledScript17List: array of TScript17Script;
  TimeSensor22: TTimeSensorNode;
  ProtoDeclare27: TX3DPrototype;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TSFNode;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFNode;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TSFNode;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFNode;
  FieldDecl33: TX3DInterfaceDeclaration;
  FieldVal33: TX3DEvent;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TX3DEvent;
  Script36: TScriptNode;
  FieldVal37: TSFNode;
  FieldVal38: TSFNode;
  FieldVal39: TSFNode;
  FieldVal40: TSFNode;
  FieldVal41: TX3DEvent;
  FieldVal42: TX3DEvent;
  CompiledScript36List: array of TScript36Script;
  Viewpoint43: TViewpointNode;
  Background44: TBackgroundNode;
  Transform45: TTransformNode;
  Transform46: TTransformNode;
  Shape47: TShapeNode;
  Appearance48: TAppearanceNode;
  Material49: TMaterialNode;
  Cylinder50: TCylinderNode;
  Transform51: TTransformNode;
  Transform52: TTransformNode;
  Shape53: TShapeNode;
  Appearance54: TAppearanceNode;
  Material55: TMaterialNode;
  Cylinder56: TCylinderNode;
  Transform57: TTransformNode;
  Transform58: TTransformNode;
  Shape59: TShapeNode;
  Appearance60: TAppearanceNode;
  Material61: TMaterialNode;
  Cylinder62: TCylinderNode;
  ProtoInstance63: TX3DPrototypeNode;
  ProtoInstance63Inst: TX3DNode;
  ProtoInstance65: TX3DPrototypeNode;
  ProtoInstance65Inst: TX3DNode;
  ProtoInstance67: TX3DPrototypeNode;
  ProtoInstance67Inst: TX3DNode;
  ProtoInstance69: TX3DPrototypeNode;
  ProtoInstance69Inst: TX3DNode;
  ProtoInstance71: TX3DPrototypeNode;
  ProtoInstance71Inst: TX3DNode;
  ProtoInstance80: TX3DPrototypeNode;
  ProtoInstance80Inst: TX3DNode;
  ProtoInstance89: TX3DPrototypeNode;
  ProtoInstance89Inst: TX3DNode;

constructor TScript17Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AEvent_keyValue: TX3DEvent = nil);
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

class function TScript17Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
begin
  Result := TScript17Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.AnyEvent('keyValue'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript17Script.Destroy;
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

procedure TScript17Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript17Script.FlushOutputs(const Time: TX3DTime);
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

function TScript17Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript17Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript17Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript17Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript17Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript17Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript17Script.JsSpeechCancel;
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

function TScript17Script.JsSetTimeout(const AKind: TScript17Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript17Script.JsClearTimeout(const AId: Integer);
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

function TScript17Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript17Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript17Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript17Script.Consume(const E: String);
begin
end;

procedure TScript17Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript17Script_JsTimer;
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
      TScript17Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript17Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript17Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript17Script.Set_location(Value: TX3DField; const Time: TX3DTime);
var
  _arr0: TScript17Script_MFVec3Array;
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

constructor TScript36Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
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
  Ftransnode := nil;
  FField_transnode := nil;
  FBack_transnode := TSFNode.CreateUndefined(nil, False, 'transnode');
  FDirty_transnode := False;
  Frotscalenode := nil;
  FField_rotscalenode := nil;
  FBack_rotscalenode := TSFNode.CreateUndefined(nil, False, 'rotscalenode');
  FDirty_rotscalenode := False;
  FField_startnode := AField_startnode;
  if AField_startnode <> nil then Fstartnode := AField_startnode.Value;
  FField_endnode := AField_endnode;
  if AField_endnode <> nil then Fendnode := AField_endnode.Value;
  FField_transnode := AField_transnode;
  if AField_transnode <> nil then Ftransnode := AField_transnode.Value;
  FField_rotscalenode := AField_rotscalenode;
  if AField_rotscalenode <> nil then Frotscalenode := AField_rotscalenode.Value;
end;

class function TScript36Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript36Script;
begin
  Result := TScript36Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('transnode') as TSFNode, AScriptNode.FieldOrEvent('rotscalenode') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript36Script.Destroy;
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

procedure TScript36Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript36Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_transnode then
  begin
    FDirty_transnode := False;
    if FField_transnode <> nil then
    begin
      FField_transnode.Value := Ftransnode;
      FBack_transnode.Value := Ftransnode;
      if (FField_transnode.ParentNode is TX3DNode) and (TX3DNode(FField_transnode.ParentNode).Scene <> nil) then
        FField_transnode.EventOut.Send(FBack_transnode, TX3DNode(FField_transnode.ParentNode).Scene.NextEventTime)
      else
        FField_transnode.EventOut.Send(FBack_transnode, Time);
    end;
  end;
  if FDirty_rotscalenode then
  begin
    FDirty_rotscalenode := False;
    if FField_rotscalenode <> nil then
    begin
      FField_rotscalenode.Value := Frotscalenode;
      FBack_rotscalenode.Value := Frotscalenode;
      if (FField_rotscalenode.ParentNode is TX3DNode) and (TX3DNode(FField_rotscalenode.ParentNode).Scene <> nil) then
        FField_rotscalenode.EventOut.Send(FBack_rotscalenode, TX3DNode(FField_rotscalenode.ParentNode).Scene.NextEventTime)
      else
        FField_rotscalenode.EventOut.Send(FBack_rotscalenode, Time);
    end;
  end;
end;

function TScript36Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript36Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript36Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript36Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript36Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript36Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript36Script.JsSpeechCancel;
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

function TScript36Script.JsSetTimeout(const AKind: TScript36Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript36Script.JsClearTimeout(const AId: Integer);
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

function TScript36Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript36Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript36Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript36Script.Consume(const E: String);
begin
end;

procedure TScript36Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript36Script_JsTimer;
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
      TScript36Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript36Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript36Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript36Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript36Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript36Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript36Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript36Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript36Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript36Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript36Script_Rec0;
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

procedure TScript36Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript36Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Ftransnode, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscalenode, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscalenode, 'scale', trafo.scale, Time);
end;

procedure TScript36Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript36Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript36Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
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
  if Pos('=Script17_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript17List);
    Prefix := 'Script17_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location']);
    SetLength(CompiledScript17List, Idx + 1);
    CompiledScript17List[Idx] := TScript17Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script36_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript36List);
    Prefix := 'Script36_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint']);
    SetLength(CompiledScript36List, Idx + 1);
    CompiledScript36List[Idx] := TScript36Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitarcoldPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'arcold.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
ProtoDeclare7 := CreateEmptyPrototype('point');
ProtoDeclare7.X3DName := 'point';
FieldVal9 := TSFVec3f.CreateUndefined(nil, True, 'translation');
FieldDecl9 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl9.FieldOrEvent := FieldVal9;
FieldVal9.ParentInterfaceDeclaration := FieldDecl9;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl9);
Transform11 := TTransformNode.Create;
Transform11.X3DName := 'node';
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(1, 0, 0);
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
Sphere15 := TSphereNode.Create;
Sphere15.Radius := 0.1;
Shape12.Geometry := Sphere15;
Transform11.FdChildren.Add(Shape12);
PositionInterpolator16 := TPositionInterpolatorNode.Create;
PositionInterpolator16.X3DName := 'PI1';
PositionInterpolator16.SetKey([0, 1]);
PositionInterpolator16.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform11.FdChildren.Add(PositionInterpolator16);
Script17 := TScriptNode.Create;
Script17.X3DName := 'MB1';
FieldVal18 := TSFVec3f.Create(Script17, True, 'translation', Vector3(50, 50, 0));
Script17.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TSFVec3f.CreateUndefined(Script17, True, 'old');
Script17.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TSFTime.CreateEvent(Script17, 'set_location', True);
end;

procedure InitarcoldPart1;
begin
Script17.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TMFVec3f.CreateEvent(Script17, 'keyValue', False);
Script17.AddCustomFieldOrEvent(FieldVal21);
Script17.SetUrl(['compiled:' + LineEnding +
  'set_location=Script17_set_location']);
Transform11.FdChildren.Add(Script17);
TimeSensor22 := TTimeSensorNode.Create;
TimeSensor22.X3DName := 'CL1';
TimeSensor22.CycleInterval := 3;
TimeSensor22.Loop := True;
Transform11.FdChildren.Add(TimeSensor22);
Transform11.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
ProtoDeclare7.Node.FdChildren.Add(Transform11);
{ ROUTE CL1.cycleTime TO MB1.set_location }
ProtoDeclare7.Node.AddRoute(TimeSensor22.EventCycleTime, FieldVal20);
{ ROUTE CL1.fraction_changed TO PI1.set_fraction }
ProtoDeclare7.Node.AddRoute(TimeSensor22.AnyEvent('fraction_changed', True), PositionInterpolator16.EventSet_fraction);
{ ROUTE MB1.keyValue TO PI1.set_keyValue }
ProtoDeclare7.Node.AddRoute(FieldVal21, PositionInterpolator16.FdKeyValue.EventIn);
{ ROUTE PI1.value_changed TO node.set_translation }
ProtoDeclare7.Node.AddRoute(PositionInterpolator16.AnyEvent('value_changed', True), Transform11.FdTranslation.EventIn);
X3D0.AddPrototype(ProtoDeclare7);
ProtoDeclare27 := CreateEmptyPrototype('x3dconnector');
ProtoDeclare27.X3DName := 'x3dconnector';
FieldVal29 := TSFNode.CreateUndefined(nil, True, 'startnode');
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl29);
FieldVal30 := TSFNode.CreateUndefined(nil, True, 'endnode');
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl30);
FieldVal31 := TSFNode.CreateUndefined(nil, True, 'transnode');
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFNode.CreateUndefined(nil, True, 'rotscalenode');
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitarcoldPart2;
begin
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl32);
FieldVal33 := TSFVec3f.CreateEvent(nil, 'set_startpoint', True);
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TSFVec3f.CreateEvent(nil, 'set_endpoint', True);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl34);
Script36 := TScriptNode.Create;
Script36.X3DName := 'S1';
FieldVal37 := TSFNode.CreateUndefined(Script36, True, 'startnode');
Script36.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFNode.CreateUndefined(Script36, True, 'endnode');
Script36.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFNode.CreateUndefined(Script36, True, 'transnode');
Script36.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFNode.CreateUndefined(Script36, True, 'rotscalenode');
Script36.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFVec3f.CreateEvent(Script36, 'set_startpoint', True);
Script36.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFVec3f.CreateEvent(Script36, 'set_endpoint', True);
Script36.AddCustomFieldOrEvent(FieldVal42);
Script36.FieldOrEvent('startnode', True).IsClauseNamesAdd('startnode');
Script36.FieldOrEvent('endnode', True).IsClauseNamesAdd('endnode');
Script36.FieldOrEvent('transnode', True).IsClauseNamesAdd('transnode');
Script36.FieldOrEvent('rotscalenode', True).IsClauseNamesAdd('rotscalenode');
Script36.FieldOrEvent('set_startpoint', True).IsClauseNamesAdd('set_startpoint');
Script36.FieldOrEvent('set_endpoint', True).IsClauseNamesAdd('set_endpoint');
Script36.SetUrl(['compiled:' + LineEnding +
  'initialize=Script36_initialize' + LineEnding +
  'set_startpoint=Script36_set_startpoint' + LineEnding +
  'set_endpoint=Script36_set_endpoint']);
ProtoDeclare27.Node.FdChildren.Add(Script36);
X3D0.AddPrototype(ProtoDeclare27);
Viewpoint43 := TViewpointNode.Create;
Viewpoint43.Description := 'a moving graph';
Viewpoint43.Position := Vector3(0, 0, 5);
Group6.FdChildren.Add(Viewpoint43);
end;

procedure InitarcoldPart3;
begin
Background44 := TBackgroundNode.Create;
Background44.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group6.FdChildren.Add(Background44);
Transform45 := TTransformNode.Create;
Transform45.X3DName := 'trans1';
Transform46 := TTransformNode.Create;
Transform46.X3DName := 'rotscale1';
Shape47 := TShapeNode.Create;
Appearance48 := TAppearanceNode.Create;
Material49 := TMaterialNode.Create;
Material49.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Appearance48.Material := Material49;
Shape47.Appearance := Appearance48;
Cylinder50 := TCylinderNode.Create;
Cylinder50.Radius := 0.1;
Shape47.Geometry := Cylinder50;
Transform46.FdChildren.Add(Shape47);
Transform45.FdChildren.Add(Transform46);
Group6.FdChildren.Add(Transform45);
Transform51 := TTransformNode.Create;
Transform51.X3DName := 'trans2';
Transform52 := TTransformNode.Create;
Transform52.X3DName := 'rotscale2';
Shape53 := TShapeNode.Create;
Appearance54 := TAppearanceNode.Create;
Material55 := TMaterialNode.Create;
Material55.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Appearance54.Material := Material55;
Shape53.Appearance := Appearance54;
Cylinder56 := TCylinderNode.Create;
Cylinder56.Radius := 0.1;
Shape53.Geometry := Cylinder56;
Transform52.FdChildren.Add(Shape53);
Transform51.FdChildren.Add(Transform52);
Group6.FdChildren.Add(Transform51);
Transform57 := TTransformNode.Create;
Transform57.X3DName := 'trans3';
Transform58 := TTransformNode.Create;
Transform58.X3DName := 'rotscale3';
Shape59 := TShapeNode.Create;
end;

procedure InitarcoldPart4;
begin
Appearance60 := TAppearanceNode.Create;
Material61 := TMaterialNode.Create;
Material61.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Appearance60.Material := Material61;
Shape59.Appearance := Appearance60;
Cylinder62 := TCylinderNode.Create;
Cylinder62.Radius := 0.1;
Shape59.Geometry := Cylinder62;
Transform58.FdChildren.Add(Shape59);
Transform57.FdChildren.Add(Transform58);
Group6.FdChildren.Add(Transform57);
ProtoInstance63 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance63.X3DName := 'G1';
if ProtoInstance63.Field('translation') <> nil then (ProtoInstance63.Field('translation') as TSFVec3f).Value := Vector3(0, 3.878333, 0);
ProtoInstance63Inst := ProtoInstance63.Instantiate;
Group6.FdChildren.Add(ProtoInstance63Inst);
ProtoInstance65 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance65.X3DName := 'G2';
if ProtoInstance65.Field('translation') <> nil then (ProtoInstance65.Field('translation') as TSFVec3f).Value := Vector3(0, 3.878333, 0);
ProtoInstance65Inst := ProtoInstance65.Instantiate;
Group6.FdChildren.Add(ProtoInstance65Inst);
ProtoInstance67 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance67.X3DName := 'G3';
if ProtoInstance67.Field('translation') <> nil then (ProtoInstance67.Field('translation') as TSFVec3f).Value := Vector3(0, 3.878333, 0);
ProtoInstance67Inst := ProtoInstance67.Instantiate;
Group6.FdChildren.Add(ProtoInstance67Inst);
ProtoInstance69 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance69.X3DName := 'G4';
if ProtoInstance69.Field('translation') <> nil then (ProtoInstance69.Field('translation') as TSFVec3f).Value := Vector3(0, 3.878333, 0);
ProtoInstance69Inst := ProtoInstance69.Instantiate;
Group6.FdChildren.Add(ProtoInstance69Inst);
ProtoInstance71 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare27);
ProtoInstance71.X3DName := 'connector1';
if ProtoInstance71.Field('startnode') <> nil then (ProtoInstance71.Field('startnode') as TSFNode).Value := ProtoInstance63Inst;
if ProtoInstance71.Field('endnode') <> nil then (ProtoInstance71.Field('endnode') as TSFNode).Value := ProtoInstance65Inst;
if ProtoInstance71.Field('transnode') <> nil then (ProtoInstance71.Field('transnode') as TSFNode).Value := Transform45;
if ProtoInstance71.Field('rotscalenode') <> nil then (ProtoInstance71.Field('rotscalenode') as TSFNode).Value := Transform46;
ProtoInstance71Inst := ProtoInstance71.Instantiate;
Group6.FdChildren.Add(ProtoInstance71Inst);
ProtoInstance80 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare27);
end;

procedure InitarcoldPart5;
begin
ProtoInstance80.X3DName := 'connector2';
if ProtoInstance80.Field('startnode') <> nil then (ProtoInstance80.Field('startnode') as TSFNode).Value := ProtoInstance63Inst;
if ProtoInstance80.Field('endnode') <> nil then (ProtoInstance80.Field('endnode') as TSFNode).Value := ProtoInstance67Inst;
if ProtoInstance80.Field('transnode') <> nil then (ProtoInstance80.Field('transnode') as TSFNode).Value := Transform51;
if ProtoInstance80.Field('rotscalenode') <> nil then (ProtoInstance80.Field('rotscalenode') as TSFNode).Value := Transform52;
ProtoInstance80Inst := ProtoInstance80.Instantiate;
Group6.FdChildren.Add(ProtoInstance80Inst);
ProtoInstance89 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare27);
ProtoInstance89.X3DName := 'connector3';
if ProtoInstance89.Field('startnode') <> nil then (ProtoInstance89.Field('startnode') as TSFNode).Value := ProtoInstance63Inst;
if ProtoInstance89.Field('endnode') <> nil then (ProtoInstance89.Field('endnode') as TSFNode).Value := ProtoInstance69Inst;
if ProtoInstance89.Field('transnode') <> nil then (ProtoInstance89.Field('transnode') as TSFNode).Value := Transform57;
if ProtoInstance89.Field('rotscalenode') <> nil then (ProtoInstance89.Field('rotscalenode') as TSFNode).Value := Transform58;
ProtoInstance89Inst := ProtoInstance89.Instantiate;
Group6.FdChildren.Add(ProtoInstance89Inst);
{ ROUTE G1.translation_changed TO connector1.set_startpoint }
Group6.AddRoute(ProtoInstance63.FieldOrEvent('translation_changed'), ProtoInstance71.FieldOrEvent('set_startpoint'));
{ ROUTE G2.translation_changed TO connector1.set_endpoint }
Group6.AddRoute(ProtoInstance65.FieldOrEvent('translation_changed'), ProtoInstance71.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector2.set_startpoint }
Group6.AddRoute(ProtoInstance63.FieldOrEvent('translation_changed'), ProtoInstance80.FieldOrEvent('set_startpoint'));
{ ROUTE G3.translation_changed TO connector2.set_endpoint }
Group6.AddRoute(ProtoInstance67.FieldOrEvent('translation_changed'), ProtoInstance80.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector3.set_startpoint }
Group6.AddRoute(ProtoInstance63.FieldOrEvent('translation_changed'), ProtoInstance89.FieldOrEvent('set_startpoint'));
{ ROUTE G4.translation_changed TO connector3.set_endpoint }
Group6.AddRoute(ProtoInstance69.FieldOrEvent('translation_changed'), ProtoInstance89.FieldOrEvent('set_endpoint'));
X3D0.AddChildren([Group6]);
end;

function Createarcold: TX3DRootNode;
var
  Binder: TarcoldScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    FreeAndNil(CompiledScript17List[_i]);
  SetLength(CompiledScript17List, 0);
  for _i := 0 to High(CompiledScript36List) do
    FreeAndNil(CompiledScript36List[_i]);
  SetLength(CompiledScript36List, 0);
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
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript36List) do
  begin
    CompiledScript36List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript36List[_i].Initialized) then
      CompiledScript36List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetacharcoldScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].Detach;
    FreeAndNil(CompiledScript17List[_i]);
  end;
  SetLength(CompiledScript17List, 0);
  for _i := 0 to High(CompiledScript36List) do
  begin
    CompiledScript36List[_i].Detach;
    FreeAndNil(CompiledScript36List[_i]);
  end;
  SetLength(CompiledScript36List, 0);
end;

procedure UpdatearcoldScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    CompiledScript17List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript36List) do
    CompiledScript36List[_i].Update(SecondsPassed);
end;

function HandleKeyarcoldScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript17List) > 0 do
  begin
    FreeAndNil(CompiledScript17List[High(CompiledScript17List)]);
    SetLength(CompiledScript17List, Length(CompiledScript17List) - 1);
  end;
  while Length(CompiledScript36List) > 0 do
  begin
    FreeAndNil(CompiledScript36List[High(CompiledScript36List)]);
    SetLength(CompiledScript36List, Length(CompiledScript36List) - 1);
  end;
end.
