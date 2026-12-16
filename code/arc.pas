unit arc;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createarc: TX3DRootNode;
procedure RegisterarcScripts(const Scene: TCastleSceneCore);
procedure DetacharcScripts;
procedure UpdatearcScripts(const SecondsPassed: Single);
function HandleKeyarcScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
    Fset_location: Double;
    FField_set_location: TSFTime;
    FBack_set_location: TSFTime;
    FDirty_set_location: Boolean;
    FkeyValue: TScript17Script_MFVec3Array;
    FField_keyValue: TMFVec3f;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FLastTime_set_location: TX3DTime;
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
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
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
    procedure OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TScript41Script_JsTimerKind = (TScript41Script_tkSayLater, TScript41Script_tkDelayedBeep, TScript41Script_tkGeneric);
  TScript41Script_JsTimer = record
    Id: Integer;
    Kind: TScript41Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript41Script_JsTimerArray = array of TScript41Script_JsTimer;
  TScript41Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript41Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript41Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript41Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript41Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript41Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript41Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript41Script = class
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
    FTimers: TScript41Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript41Script_JsBeepEvent;
    FOnSpeak: TScript41Script_JsSpeechEvent;
    FOnStopSpeech: TScript41Script_JsStopSpeechEvent;
    FOnSaveText: TScript41Script_JsSaveTextEvent;
    FOnApplyImport: TScript41Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript41Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript41Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_position: TSFNode = nil; const AField_rotscale: TSFNode = nil; const AField_set_startpoint: TSFVec3f = nil; const AField_set_endpoint: TSFVec3f = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript41Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript41Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript41Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript41Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript41Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript41Script_Rec0;
    procedure Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_startpoint(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_startpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure Set_endpoint(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_endpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TarcScriptBinder = class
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
  FieldVal20: TSFTime;
  FieldVal21: TMFVec3f;
  CompiledScript17List: array of TScript17Script;
  TimeSensor22: TTimeSensorNode;
  ProtoDeclare27: TX3DPrototype;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TSFNode;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFNode;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TSFVec3f;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFVec3f;
  Group34: TGroupNode;
  Transform35: TTransformNode;
  Transform36: TTransformNode;
  Shape37: TShapeNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Cylinder40: TCylinderNode;
  Script41: TScriptNode;
  FieldVal42: TSFNode;
  FieldVal43: TSFNode;
  FieldVal44: TSFNode;
  FieldVal46: TSFNode;
  FieldVal48: TSFVec3f;
  FieldVal49: TSFVec3f;
  CompiledScript41List: array of TScript41Script;
  Viewpoint50: TViewpointNode;
  Background51: TBackgroundNode;
  ProtoInstance52: TX3DPrototypeNode;
  ProtoInstance52Inst: TX3DNode;
  ProtoInstance54: TX3DPrototypeNode;
  ProtoInstance54Inst: TX3DNode;
  ProtoInstance56: TX3DPrototypeNode;
  ProtoInstance56Inst: TX3DNode;
  ProtoInstance58: TX3DPrototypeNode;
  ProtoInstance58Inst: TX3DNode;
  ProtoInstance60: TX3DPrototypeNode;
  ProtoInstance60Inst: TX3DNode;
  ProtoInstance67: TX3DPrototypeNode;
  ProtoInstance67Inst: TX3DNode;
  ProtoInstance74: TX3DPrototypeNode;
  ProtoInstance74Inst: TX3DNode;

constructor TScript17Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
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

class function TScript17Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
begin
  Result := TScript17Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.FieldOrEvent('set_location') as TSFTime, AScriptNode.FieldOrEvent('keyValue') as TMFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript17Script.Destroy;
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

procedure TScript17Script.Detach;
begin
  FScriptNode := nil;
  if FField_set_location <> nil then
  begin
    FField_set_location.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_location);
    FField_set_location := nil;
  end;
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
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript17Script.OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_location(Value, Time);
end;

procedure TScript17Script.Set_location(Value: TX3DField; const Time: TX3DTime);
var
  _arr0: TScript17Script_MFVec3Array;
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

constructor TScript41Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_position: TSFNode = nil; const AField_rotscale: TSFNode = nil; const AField_set_startpoint: TSFVec3f = nil; const AField_set_endpoint: TSFVec3f = nil);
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

class function TScript41Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
begin
  Result := TScript41Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('position') as TSFNode, AScriptNode.FieldOrEvent('rotscale') as TSFNode, AScriptNode.FieldOrEvent('set_startpoint') as TSFVec3f, AScriptNode.FieldOrEvent('set_endpoint') as TSFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript41Script.Destroy;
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

procedure TScript41Script.Detach;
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

procedure TScript41Script.FlushOutputs(const Time: TX3DTime);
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

function TScript41Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript41Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript41Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript41Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript41Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript41Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript41Script.JsSpeechCancel;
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

function TScript41Script.JsSetTimeout(const AKind: TScript41Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript41Script.JsClearTimeout(const AId: Integer);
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

function TScript41Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript41Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript41Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript41Script.Consume(const E: String);
begin
end;

procedure TScript41Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript41Script_JsTimer;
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
      TScript41Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript41Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript41Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript41Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript41Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript41Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript41Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript41Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript41Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript41Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript41Script_Rec0;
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

procedure TScript41Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript41Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Fposition, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscale, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscale, 'scale', trafo.scale, Time);
end;

procedure TScript41Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript41Script.OnNotif_set_startpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_startpoint(Value, Time);
end;

procedure TScript41Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_startpoint.Seconds) and (Time.PlusTicks = FLastTime_set_startpoint.PlusTicks) then Exit;
  FLastTime_set_startpoint := Time;
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript41Script.OnNotif_set_endpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_endpoint(Value, Time);
end;

procedure TScript41Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_endpoint.Seconds) and (Time.PlusTicks = FLastTime_set_endpoint.PlusTicks) then Exit;
  FLastTime_set_endpoint := Time;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), (TSFVec3f(Value)).Value, Time);
  FlushOutputs(Time);
end;

procedure TarcScriptBinder.BindNode(Node: TX3DNode);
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
      'set_location=' + Prefix + 'set_location' + LineEnding +
      'set_set_location=' + Prefix + 'set_set_location']);
    SetLength(CompiledScript17List, Idx + 1);
    CompiledScript17List[Idx] := TScript17Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script41_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript41List);
    Prefix := 'Script41_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_set_startpoint=' + Prefix + 'set_set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint' + LineEnding +
      'set_set_endpoint=' + Prefix + 'set_set_endpoint']);
    SetLength(CompiledScript41List, Idx + 1);
    CompiledScript41List[Idx] := TScript41Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitarcPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'arc.x3d';
X3D0.Meta['creator'] := 'Lost, Doug Sanden I think';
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
FieldVal20 := TSFTime.CreateUndefined(Script17, True, 'set_location');
end;

procedure InitarcPart1;
begin
Script17.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TMFVec3f.Create(Script17, True, 'keyValue', [Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Script17.AddCustomFieldOrEvent(FieldVal21);
Script17.SetUrl(['compiled:' + LineEnding +
  'set_location=Script17_set_location' + LineEnding +
  'set_set_location=Script17_set_set_location']);
Transform11.FdChildren.Add(Script17);
TimeSensor22 := TTimeSensorNode.Create;
TimeSensor22.X3DName := 'CL1';
TimeSensor22.CycleInterval := 3;
TimeSensor22.Loop := True;
Transform11.FdChildren.Add(TimeSensor22);
Transform11.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
ProtoDeclare7.Node.FdChildren.Add(Transform11);
{ ROUTE CL1.cycleTime TO MB1.set_set_location }
ProtoDeclare7.Node.AddRoute(TimeSensor22.EventCycleTime, FieldVal20.EventIn);
{ ROUTE CL1.fraction_changed TO PI1.set_fraction }
ProtoDeclare7.Node.AddRoute(TimeSensor22.AnyEvent('fraction_changed', True), PositionInterpolator16.EventSet_fraction);
{ ROUTE MB1.keyValue_changed TO PI1.set_keyValue }
ProtoDeclare7.Node.AddRoute(FieldVal21.EventOut, PositionInterpolator16.FdKeyValue.EventIn);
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
FieldVal31 := TSFVec3f.CreateUndefined(nil, True, 'set_startpoint');
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFVec3f.CreateUndefined(nil, True, 'set_endpoint');
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitarcPart2;
begin
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare27.InterfaceDeclarations.Add(FieldDecl32);
Group34 := TGroupNode.Create;
Transform35 := TTransformNode.Create;
Transform35.X3DName := 'trans';
Transform36 := TTransformNode.Create;
Transform36.X3DName := 'rotscale';
Shape37 := TShapeNode.Create;
Appearance38 := TAppearanceNode.Create;
Material39 := TMaterialNode.Create;
Material39.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material39.Transparency := 0.5;
Appearance38.Material := Material39;
Shape37.Appearance := Appearance38;
Cylinder40 := TCylinderNode.Create;
Cylinder40.Radius := 0.05;
Shape37.Geometry := Cylinder40;
Transform36.FdChildren.Add(Shape37);
Transform35.FdChildren.Add(Transform36);
Group34.FdChildren.Add(Transform35);
Script41 := TScriptNode.Create;
Script41.X3DName := 'S1';
FieldVal42 := TSFNode.CreateUndefined(Script41, True, 'startnode');
Script41.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFNode.CreateUndefined(Script41, True, 'endnode');
Script41.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFNode.CreateUndefined(Script41, True, 'position');
Script41.AddCustomFieldOrEvent(FieldVal44);
FieldVal44.Value := Transform35;
FieldVal46 := TSFNode.CreateUndefined(Script41, True, 'rotscale');
Script41.AddCustomFieldOrEvent(FieldVal46);
FieldVal46.Value := Transform36;
FieldVal48 := TSFVec3f.CreateUndefined(Script41, True, 'set_startpoint');
Script41.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFVec3f.CreateUndefined(Script41, True, 'set_endpoint');
Script41.AddCustomFieldOrEvent(FieldVal49);
Script41.FieldOrEvent('startnode', True).IsClauseNamesAdd('startnode');
Script41.FieldOrEvent('endnode', True).IsClauseNamesAdd('endnode');
Script41.FieldOrEvent('set_startpoint', True).IsClauseNamesAdd('set_startpoint');
end;

procedure InitarcPart3;
begin
Script41.FieldOrEvent('set_endpoint', True).IsClauseNamesAdd('set_endpoint');
Script41.SetUrl(['compiled:' + LineEnding +
  'initialize=Script41_initialize' + LineEnding +
  'set_startpoint=Script41_set_startpoint' + LineEnding +
  'set_set_startpoint=Script41_set_set_startpoint' + LineEnding +
  'set_endpoint=Script41_set_endpoint' + LineEnding +
  'set_set_endpoint=Script41_set_set_endpoint']);
Group34.FdChildren.Add(Script41);
ProtoDeclare27.Node.FdChildren.Add(Group34);
X3D0.AddPrototype(ProtoDeclare27);
Viewpoint50 := TViewpointNode.Create;
Viewpoint50.Description := 'Only Viewpoint';
Viewpoint50.Position := Vector3(0, 0, 5);
Group6.FdChildren.Add(Viewpoint50);
Background51 := TBackgroundNode.Create;
Background51.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group6.FdChildren.Add(Background51);
ProtoInstance52 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance52.X3DName := 'G1';
if ProtoInstance52.Field('translation') <> nil then (ProtoInstance52.Field('translation') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance52Inst := ProtoInstance52.Instantiate;
Group6.FdChildren.Add(ProtoInstance52Inst);
ProtoInstance54 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance54.X3DName := 'G2';
if ProtoInstance54.Field('translation') <> nil then (ProtoInstance54.Field('translation') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance54Inst := ProtoInstance54.Instantiate;
Group6.FdChildren.Add(ProtoInstance54Inst);
ProtoInstance56 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance56.X3DName := 'G3';
if ProtoInstance56.Field('translation') <> nil then (ProtoInstance56.Field('translation') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance56Inst := ProtoInstance56.Instantiate;
Group6.FdChildren.Add(ProtoInstance56Inst);
ProtoInstance58 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance58.X3DName := 'G4';
if ProtoInstance58.Field('translation') <> nil then (ProtoInstance58.Field('translation') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance58Inst := ProtoInstance58.Instantiate;
Group6.FdChildren.Add(ProtoInstance58Inst);
ProtoInstance60 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare27);
ProtoInstance60.X3DName := 'connector1';
if ProtoInstance60.Field('startnode') <> nil then (ProtoInstance60.Field('startnode') as TSFNode).Value := ProtoInstance52Inst;
if ProtoInstance60.Field('endnode') <> nil then (ProtoInstance60.Field('endnode') as TSFNode).Value := ProtoInstance54Inst;
if ProtoInstance60.Field('set_startpoint') <> nil then (ProtoInstance60.Field('set_startpoint') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
if ProtoInstance60.Field('set_endpoint') <> nil then (ProtoInstance60.Field('set_endpoint') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance60Inst := ProtoInstance60.Instantiate;
Group6.FdChildren.Add(ProtoInstance60Inst);
end;

procedure InitarcPart4;
begin
ProtoInstance67 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare27);
ProtoInstance67.X3DName := 'connector2';
if ProtoInstance67.Field('startnode') <> nil then (ProtoInstance67.Field('startnode') as TSFNode).Value := ProtoInstance52Inst;
if ProtoInstance67.Field('endnode') <> nil then (ProtoInstance67.Field('endnode') as TSFNode).Value := ProtoInstance56Inst;
if ProtoInstance67.Field('set_startpoint') <> nil then (ProtoInstance67.Field('set_startpoint') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
if ProtoInstance67.Field('set_endpoint') <> nil then (ProtoInstance67.Field('set_endpoint') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance67Inst := ProtoInstance67.Instantiate;
Group6.FdChildren.Add(ProtoInstance67Inst);
ProtoInstance74 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare27);
ProtoInstance74.X3DName := 'connector3';
if ProtoInstance74.Field('startnode') <> nil then (ProtoInstance74.Field('startnode') as TSFNode).Value := ProtoInstance52Inst;
if ProtoInstance74.Field('endnode') <> nil then (ProtoInstance74.Field('endnode') as TSFNode).Value := ProtoInstance58Inst;
if ProtoInstance74.Field('set_startpoint') <> nil then (ProtoInstance74.Field('set_startpoint') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
if ProtoInstance74.Field('set_endpoint') <> nil then (ProtoInstance74.Field('set_endpoint') as TSFVec3f).Value := Vector3(0, 4.313334, 0);
ProtoInstance74Inst := ProtoInstance74.Instantiate;
Group6.FdChildren.Add(ProtoInstance74Inst);
{ ROUTE G1.translation_changed TO connector1.set_set_startpoint }
Group6.AddRoute(ProtoInstance52.FieldOrEvent('translation_changed'), ProtoInstance60.FieldOrEvent('set_set_startpoint'));
{ ROUTE G2.translation_changed TO connector1.set_set_endpoint }
Group6.AddRoute(ProtoInstance54.FieldOrEvent('translation_changed'), ProtoInstance60.FieldOrEvent('set_set_endpoint'));
{ ROUTE G1.translation_changed TO connector2.set_set_startpoint }
Group6.AddRoute(ProtoInstance52.FieldOrEvent('translation_changed'), ProtoInstance67.FieldOrEvent('set_set_startpoint'));
{ ROUTE G3.translation_changed TO connector2.set_set_endpoint }
Group6.AddRoute(ProtoInstance56.FieldOrEvent('translation_changed'), ProtoInstance67.FieldOrEvent('set_set_endpoint'));
{ ROUTE G1.translation_changed TO connector3.set_set_startpoint }
Group6.AddRoute(ProtoInstance52.FieldOrEvent('translation_changed'), ProtoInstance74.FieldOrEvent('set_set_startpoint'));
{ ROUTE G4.translation_changed TO connector3.set_set_endpoint }
Group6.AddRoute(ProtoInstance58.FieldOrEvent('translation_changed'), ProtoInstance74.FieldOrEvent('set_set_endpoint'));
X3D0.AddChildren([Group6]);
end;

function Createarc: TX3DRootNode;
var
  Binder: TarcScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    FreeAndNil(CompiledScript17List[_i]);
  SetLength(CompiledScript17List, 0);
  for _i := 0 to High(CompiledScript41List) do
    FreeAndNil(CompiledScript41List[_i]);
  SetLength(CompiledScript41List, 0);
  InitarcPart0;
  InitarcPart1;
  InitarcPart2;
  InitarcPart3;
  InitarcPart4;
  Binder := TarcScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterarcScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript41List[_i].Initialized) then
      CompiledScript41List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetacharcScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].Detach;
    FreeAndNil(CompiledScript17List[_i]);
  end;
  SetLength(CompiledScript17List, 0);
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].Detach;
    FreeAndNil(CompiledScript41List[_i]);
  end;
  SetLength(CompiledScript41List, 0);
end;

procedure UpdatearcScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    CompiledScript17List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript41List) do
    CompiledScript41List[_i].Update(SecondsPassed);
end;

function HandleKeyarcScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript17List) > 0 do
  begin
    FreeAndNil(CompiledScript17List[High(CompiledScript17List)]);
    SetLength(CompiledScript17List, Length(CompiledScript17List) - 1);
  end;
  while Length(CompiledScript41List) > 0 do
  begin
    FreeAndNil(CompiledScript41List[High(CompiledScript41List)]);
    SetLength(CompiledScript41List, Length(CompiledScript41List) - 1);
  end;
end.
