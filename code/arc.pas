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
  TScript20Script_JsTimerKind = (TScript20Script_tkSayLater, TScript20Script_tkDelayedBeep, TScript20Script_tkGeneric);
  TScript20Script_JsTimer = record
    Id: Integer;
    Kind: TScript20Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript20Script_JsTimerArray = array of TScript20Script_JsTimer;
  TScript20Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript20Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript20Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript20Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript20Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript20Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript20Script_MFVec3Array = array of TVector3;
  TScript20Script = class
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
    Fset_location: Double;
    FField_set_location: TSFTime;
    FBack_set_location: TSFTime;
    FDirty_set_location: Boolean;
    FFlushing_set_location: Boolean;
    FkeyValue: TScript20Script_MFVec3Array;
    FField_keyValue: TMFVec3f;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    FFlushing_keyValue: Boolean;
    FLastTime_set_location: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript20Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript20Script_JsBeepEvent;
    FOnSpeak: TScript20Script_JsSpeechEvent;
    FOnStopSpeech: TScript20Script_JsStopSpeechEvent;
    FOnSaveText: TScript20Script_JsSaveTextEvent;
    FOnApplyImport: TScript20Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript20Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript20Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript20Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript20Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript20Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript20Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript20Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

  TScript44Script_JsTimerKind = (TScript44Script_tkSayLater, TScript44Script_tkDelayedBeep, TScript44Script_tkGeneric);
  TScript44Script_JsTimer = record
    Id: Integer;
    Kind: TScript44Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript44Script_JsTimerArray = array of TScript44Script_JsTimer;
  TScript44Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript44Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript44Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript44Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript44Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript44Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript44Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript44Script = class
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
    Fposition: TX3DNode;
    FField_position: TSFNode;
    FBack_position: TSFNode;
    FDirty_position: Boolean;
    FFlushing_position: Boolean;
    Frotscale: TX3DNode;
    FField_rotscale: TSFNode;
    FBack_rotscale: TSFNode;
    FDirty_rotscale: Boolean;
    FFlushing_rotscale: Boolean;
    Fset_startpoint: TVector3;
    FField_set_startpoint: TSFVec3f;
    FBack_set_startpoint: TSFVec3f;
    FDirty_set_startpoint: Boolean;
    FFlushing_set_startpoint: Boolean;
    Fset_endpoint: TVector3;
    FField_set_endpoint: TSFVec3f;
    FBack_set_endpoint: TSFVec3f;
    FDirty_set_endpoint: Boolean;
    FFlushing_set_endpoint: Boolean;
    FLastTime_set_startpoint: TX3DTime;
    FLastTime_set_endpoint: TX3DTime;
    FMasterGain: Single;
    FTimers: TScript44Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript44Script_JsBeepEvent;
    FOnSpeak: TScript44Script_JsSpeechEvent;
    FOnStopSpeech: TScript44Script_JsStopSpeechEvent;
    FOnSaveText: TScript44Script_JsSaveTextEvent;
    FOnApplyImport: TScript44Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript44Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript44Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_position: TSFNode = nil; const AField_rotscale: TSFNode = nil; const AField_set_startpoint: TSFVec3f = nil; const AField_set_endpoint: TSFVec3f = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript44Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript44Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript44Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript44Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript44Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript44Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript44Script_Rec0;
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
  Group7: TGroupNode;
  Viewpoint8: TViewpointNode;
  Background9: TBackgroundNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFVec3f;
  Transform14: TTransformNode;
  Shape15: TShapeNode;
  Sphere16: TSphereNode;
  Appearance17: TAppearanceNode;
  Material18: TMaterialNode;
  PositionInterpolator19: TPositionInterpolatorNode;
  Script20: TScriptNode;
  FieldVal21: TSFVec3f;
  FieldVal22: TSFVec3f;
  FieldVal23: TSFTime;
  FieldVal24: TMFVec3f;
  CompiledScript20List: array of TScript20Script;
  TimeSensor25: TTimeSensorNode;
  ProtoDeclare30: TX3DPrototype;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFNode;
  FieldDecl33: TX3DInterfaceDeclaration;
  FieldVal33: TSFNode;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TSFVec3f;
  FieldDecl35: TX3DInterfaceDeclaration;
  FieldVal35: TSFVec3f;
  Group37: TGroupNode;
  Transform38: TTransformNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Appearance41: TAppearanceNode;
  Material42: TMaterialNode;
  Cylinder43: TCylinderNode;
  Script44: TScriptNode;
  FieldVal45: TSFNode;
  FieldVal46: TSFNode;
  FieldVal47: TSFNode;
  FieldVal49: TSFNode;
  FieldVal51: TSFVec3f;
  FieldVal52: TSFVec3f;
  CompiledScript44List: array of TScript44Script;
  ProtoInstance53: TX3DPrototypeNode;
  ProtoInstance53Inst: TX3DNode;
  ProtoInstance54: TX3DPrototypeNode;
  ProtoInstance54Inst: TX3DNode;
  ProtoInstance55: TX3DPrototypeNode;
  ProtoInstance55Inst: TX3DNode;
  ProtoInstance56: TX3DPrototypeNode;
  ProtoInstance56Inst: TX3DNode;
  ProtoInstance57: TX3DPrototypeNode;
  ProtoInstance57Inst: TX3DNode;
  ProtoInstance64: TX3DPrototypeNode;
  ProtoInstance64Inst: TX3DNode;
  ProtoInstance71: TX3DPrototypeNode;
  ProtoInstance71Inst: TX3DNode;

constructor TScript20Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AField_old: TSFVec3f = nil; const AField_set_location: TSFTime = nil; const AField_keyValue: TMFVec3f = nil);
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
  FFlushing_translation := False;
  Fold := Vector3(0, 0, 0);
  FField_old := nil;
  FBack_old := TSFVec3f.Create(nil, False, 'old', Vector3(0, 0, 0));
  FDirty_old := False;
  FFlushing_old := False;
  Fset_location := 0.0;
  FField_set_location := nil;
  FBack_set_location := TSFTime.Create(nil, False, 'set_location', 0.0);
  FDirty_set_location := False;
  FFlushing_set_location := False;
  FkeyValue := nil;
  FField_keyValue := nil;
  FBack_keyValue := TMFVec3f.CreateUndefined(nil, False, 'keyValue');
  FDirty_keyValue := False;
  FFlushing_keyValue := False;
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

class function TScript20Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript20Script;
begin
  Result := TScript20Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.FieldOrEvent('set_location') as TSFTime, AScriptNode.FieldOrEvent('keyValue') as TMFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript20Script.Destroy;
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

procedure TScript20Script.Detach;
begin
  FScriptNode := nil;
  if FField_set_location <> nil then
  begin
    FField_set_location.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_location);
    FField_set_location := nil;
  end;
    SetLength(FTimers, 0);
end;

procedure TScript20Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_set_location then
  begin
    FDirty_set_location := False;
    if FField_set_location <> nil then
    begin
      FField_set_location.Value := Fset_location;
      FBack_set_location.Value := Fset_location;
      FFlushing_set_location := True;
      try
        if (FField_set_location.ParentNode is TX3DNode) and (TX3DNode(FField_set_location.ParentNode).Scene <> nil) then
          FField_set_location.EventOut.Send(FBack_set_location, TX3DNode(FField_set_location.ParentNode).Scene.NextEventTime)
        else
          FField_set_location.EventOut.Send(FBack_set_location, Time);
      finally
        FFlushing_set_location := False;
      end;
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
      FFlushing_keyValue := True;
      try
        if (FField_keyValue.ParentNode is TX3DNode) and (TX3DNode(FField_keyValue.ParentNode).Scene <> nil) then
          FField_keyValue.EventOut.Send(FBack_keyValue, TX3DNode(FField_keyValue.ParentNode).Scene.NextEventTime)
        else
          FField_keyValue.EventOut.Send(FBack_keyValue, Time);
      finally
        FFlushing_keyValue := False;
      end;
    end;
  end;
end;

function TScript20Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript20Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript20Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript20Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript20Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript20Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript20Script.JsSpeechCancel;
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

function TScript20Script.JsSetTimeout(const AKind: TScript20Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript20Script.JsClearTimeout(const AId: Integer);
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

function TScript20Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript20Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript20Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript20Script.Consume(const E: String);
begin
end;

procedure TScript20Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript20Script_JsTimer;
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
      TScript20Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript20Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript20Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript20Script.OnNotif_set_location(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_location(Value, Time);
end;

procedure TScript20Script.Set_location(Value: TX3DField; const Time: TX3DTime);
var
  _arr0: TScript20Script_MFVec3Array;
begin
  if FFlushing_set_location then Exit;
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

constructor TScript44Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_position: TSFNode = nil; const AField_rotscale: TSFNode = nil; const AField_set_startpoint: TSFVec3f = nil; const AField_set_endpoint: TSFVec3f = nil);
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
  Fposition := nil;
  FField_position := nil;
  FBack_position := TSFNode.CreateUndefined(nil, False, 'position');
  FDirty_position := False;
  FFlushing_position := False;
  Frotscale := nil;
  FField_rotscale := nil;
  FBack_rotscale := TSFNode.CreateUndefined(nil, False, 'rotscale');
  FDirty_rotscale := False;
  FFlushing_rotscale := False;
  Fset_startpoint := Vector3(0, 0, 0);
  FField_set_startpoint := nil;
  FBack_set_startpoint := TSFVec3f.Create(nil, False, 'set_startpoint', Vector3(0, 0, 0));
  FDirty_set_startpoint := False;
  FFlushing_set_startpoint := False;
  Fset_endpoint := Vector3(0, 0, 0);
  FField_set_endpoint := nil;
  FBack_set_endpoint := TSFVec3f.Create(nil, False, 'set_endpoint', Vector3(0, 0, 0));
  FDirty_set_endpoint := False;
  FFlushing_set_endpoint := False;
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

class function TScript44Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript44Script;
begin
  Result := TScript44Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('position') as TSFNode, AScriptNode.FieldOrEvent('rotscale') as TSFNode, AScriptNode.FieldOrEvent('set_startpoint') as TSFVec3f, AScriptNode.FieldOrEvent('set_endpoint') as TSFVec3f);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript44Script.Destroy;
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

procedure TScript44Script.Detach;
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

procedure TScript44Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_position then
  begin
    FDirty_position := False;
    if FField_position <> nil then
    begin
      FField_position.Value := Fposition;
      FBack_position.Value := Fposition;
      FFlushing_position := True;
      try
        if (FField_position.ParentNode is TX3DNode) and (TX3DNode(FField_position.ParentNode).Scene <> nil) then
          FField_position.EventOut.Send(FBack_position, TX3DNode(FField_position.ParentNode).Scene.NextEventTime)
        else
          FField_position.EventOut.Send(FBack_position, Time);
      finally
        FFlushing_position := False;
      end;
    end;
  end;
  if FDirty_rotscale then
  begin
    FDirty_rotscale := False;
    if FField_rotscale <> nil then
    begin
      FField_rotscale.Value := Frotscale;
      FBack_rotscale.Value := Frotscale;
      FFlushing_rotscale := True;
      try
        if (FField_rotscale.ParentNode is TX3DNode) and (TX3DNode(FField_rotscale.ParentNode).Scene <> nil) then
          FField_rotscale.EventOut.Send(FBack_rotscale, TX3DNode(FField_rotscale.ParentNode).Scene.NextEventTime)
        else
          FField_rotscale.EventOut.Send(FBack_rotscale, Time);
      finally
        FFlushing_rotscale := False;
      end;
    end;
  end;
  if FDirty_set_startpoint then
  begin
    FDirty_set_startpoint := False;
    if FField_set_startpoint <> nil then
    begin
      FField_set_startpoint.Value := Fset_startpoint;
      FBack_set_startpoint.Value := Fset_startpoint;
      FFlushing_set_startpoint := True;
      try
        if (FField_set_startpoint.ParentNode is TX3DNode) and (TX3DNode(FField_set_startpoint.ParentNode).Scene <> nil) then
          FField_set_startpoint.EventOut.Send(FBack_set_startpoint, TX3DNode(FField_set_startpoint.ParentNode).Scene.NextEventTime)
        else
          FField_set_startpoint.EventOut.Send(FBack_set_startpoint, Time);
      finally
        FFlushing_set_startpoint := False;
      end;
    end;
  end;
  if FDirty_set_endpoint then
  begin
    FDirty_set_endpoint := False;
    if FField_set_endpoint <> nil then
    begin
      FField_set_endpoint.Value := Fset_endpoint;
      FBack_set_endpoint.Value := Fset_endpoint;
      FFlushing_set_endpoint := True;
      try
        if (FField_set_endpoint.ParentNode is TX3DNode) and (TX3DNode(FField_set_endpoint.ParentNode).Scene <> nil) then
          FField_set_endpoint.EventOut.Send(FBack_set_endpoint, TX3DNode(FField_set_endpoint.ParentNode).Scene.NextEventTime)
        else
          FField_set_endpoint.EventOut.Send(FBack_set_endpoint, Time);
      finally
        FFlushing_set_endpoint := False;
      end;
    end;
  end;
end;

function TScript44Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript44Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript44Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript44Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript44Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript44Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript44Script.JsSpeechCancel;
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

function TScript44Script.JsSetTimeout(const AKind: TScript44Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript44Script.JsClearTimeout(const AId: Integer);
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

function TScript44Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript44Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript44Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript44Script.Consume(const E: String);
begin
end;

procedure TScript44Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript44Script_JsTimer;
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
      TScript44Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript44Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript44Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript44Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript44Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript44Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript44Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript44Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript44Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript44Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript44Script_Rec0;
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

procedure TScript44Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript44Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Fposition, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscale, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscale, 'scale', trafo.scale, Time);
end;

procedure TScript44Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript44Script.OnNotif_set_startpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_startpoint(Value, Time);
end;

procedure TScript44Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_set_startpoint then Exit;
  if (Time.Seconds = FLastTime_set_startpoint.Seconds) and (Time.PlusTicks = FLastTime_set_startpoint.PlusTicks) then Exit;
  FLastTime_set_startpoint := Time;
  if not (Value is TSFVec3f) then Exit;
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
  FlushOutputs(Time);
end;

procedure TScript44Script.OnNotif_set_endpoint(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_endpoint(Value, Time);
end;

procedure TScript44Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if FFlushing_set_endpoint then Exit;
  if (Time.Seconds = FLastTime_set_endpoint.Seconds) and (Time.PlusTicks = FLastTime_set_endpoint.PlusTicks) then Exit;
  FLastTime_set_endpoint := Time;
  if not (Value is TSFVec3f) then Exit;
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
  if Pos('=Script20_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript20List);
    Prefix := 'Script20_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location' + LineEnding +
      'set_set_location=' + Prefix + 'set_set_location']);
    SetLength(CompiledScript20List, Idx + 1);
    CompiledScript20List[Idx] := TScript20Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script44_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript44List);
    Prefix := 'Script44_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_set_startpoint=' + Prefix + 'set_set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint' + LineEnding +
      'set_set_endpoint=' + Prefix + 'set_set_endpoint']);
    SetLength(CompiledScript44List, Idx + 1);
    CompiledScript44List[Idx] := TScript44Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitarcPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'arc.x3d';
X3D0.Meta['creator'] := 'Lost, Doug Sanden I think';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/arc.x3d';
X3D0.Meta['description'] := 'a generic proto to connect two objects';
Group7 := TGroupNode.Create;
Viewpoint8 := TViewpointNode.Create;
Viewpoint8.Position := Vector3(0, 0, 5);
Viewpoint8.Description := 'Only Viewpoint';
Group7.FdChildren.Add(Viewpoint8);
Background9 := TBackgroundNode.Create;
Background9.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group7.FdChildren.Add(Background9);
ProtoDeclare10 := CreateEmptyPrototype('point');
ProtoDeclare10.X3DName := 'point';
FieldVal12 := TSFVec3f.Create(nil, True, 'translation', Vector3(0, 0, 0));
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
Transform14 := TTransformNode.Create;
Transform14.X3DName := 'node';
Transform14.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Shape15 := TShapeNode.Create;
Sphere16 := TSphereNode.Create;
Sphere16.Radius := 0.1;
Shape15.Geometry := Sphere16;
Appearance17 := TAppearanceNode.Create;
Material18 := TMaterialNode.Create;
Material18.DiffuseColor := Vector3(1, 0, 0);
Appearance17.Material := Material18;
Shape15.Appearance := Appearance17;
Transform14.FdChildren.Add(Shape15);
PositionInterpolator19 := TPositionInterpolatorNode.Create;
PositionInterpolator19.X3DName := 'PI1';
PositionInterpolator19.SetKey([0, 1]);
end;

procedure InitarcPart1;
begin
PositionInterpolator19.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform14.FdChildren.Add(PositionInterpolator19);
Script20 := TScriptNode.Create;
Script20.X3DName := 'MB1';
FieldVal21 := TSFVec3f.Create(Script20, True, 'translation', Vector3(50, 50, 0));
Script20.AddCustomFieldOrEvent(FieldVal21);
FieldVal22 := TSFVec3f.Create(Script20, True, 'old', Vector3(0, 0, 0));
Script20.AddCustomFieldOrEvent(FieldVal22);
FieldVal23 := TSFTime.CreateUndefined(Script20, True, 'set_location');
Script20.AddCustomFieldOrEvent(FieldVal23);
FieldVal24 := TMFVec3f.Create(Script20, True, 'keyValue', [Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Script20.AddCustomFieldOrEvent(FieldVal24);
Script20.SetUrl(['compiled:' + LineEnding +
  'set_location=Script20_set_location' + LineEnding +
  'set_set_location=Script20_set_set_location']);
Transform14.FdChildren.Add(Script20);
TimeSensor25 := TTimeSensorNode.Create;
TimeSensor25.X3DName := 'CL1';
TimeSensor25.CycleInterval := 3;
TimeSensor25.Loop := True;
Transform14.FdChildren.Add(TimeSensor25);
{ ROUTE CL1.cycleTime TO MB1.set_location }
SafeAddRoute(Transform14, TimeSensor25.EventCycleTime, FieldVal23.EventIn);
{ ROUTE CL1.fraction_changed TO PI1.set_fraction }
SafeAddRoute(Transform14, TimeSensor25.AnyEvent('fraction_changed', False), PositionInterpolator19.EventSet_fraction);
{ ROUTE MB1.keyValue TO PI1.keyValue }
SafeAddRoute(Transform14, FieldVal24.EventOut, PositionInterpolator19.FdKeyValue.EventIn);
{ ROUTE PI1.value_changed TO node.set_translation }
SafeAddRoute(Transform14, PositionInterpolator19.AnyEvent('value_changed', False), Transform14.AnyEvent('set_translation', False));
ProtoDeclare10.Node.FdChildren.Add(Transform14);
X3D0.AddPrototype(ProtoDeclare10);
ProtoDeclare30 := CreateEmptyPrototype('x3dconnector');
ProtoDeclare30.X3DName := 'x3dconnector';
FieldVal32 := TSFNode.CreateUndefined(nil, True, 'startnode');
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare30.InterfaceDeclarations.Add(FieldDecl32);
FieldVal33 := TSFNode.CreateUndefined(nil, True, 'endnode');
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
end;

procedure InitarcPart2;
begin
ProtoDeclare30.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TSFVec3f.CreateUndefined(nil, True, 'set_startpoint');
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare30.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TSFVec3f.CreateUndefined(nil, True, 'set_endpoint');
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare30.InterfaceDeclarations.Add(FieldDecl35);
Group37 := TGroupNode.Create;
Transform38 := TTransformNode.Create;
Transform38.X3DName := 'trans';
Transform39 := TTransformNode.Create;
Transform39.X3DName := 'rotscale';
Shape40 := TShapeNode.Create;
Appearance41 := TAppearanceNode.Create;
Material42 := TMaterialNode.Create;
Material42.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material42.Transparency := 0.5;
Appearance41.Material := Material42;
Shape40.Appearance := Appearance41;
Cylinder43 := TCylinderNode.Create;
Cylinder43.Radius := 0.05;
Shape40.Geometry := Cylinder43;
Transform39.FdChildren.Add(Shape40);
Transform38.FdChildren.Add(Transform39);
Group37.FdChildren.Add(Transform38);
Script44 := TScriptNode.Create;
Script44.X3DName := 'S1';
FieldVal45 := TSFNode.CreateUndefined(Script44, True, 'startnode');
Script44.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFNode.CreateUndefined(Script44, True, 'endnode');
Script44.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFNode.CreateUndefined(Script44, True, 'position');
Script44.AddCustomFieldOrEvent(FieldVal47);
FieldVal47.Value := Transform38;
FieldVal49 := TSFNode.CreateUndefined(Script44, True, 'rotscale');
Script44.AddCustomFieldOrEvent(FieldVal49);
end;

procedure InitarcPart3;
begin
FieldVal49.Value := Transform39;
FieldVal51 := TSFVec3f.CreateUndefined(Script44, True, 'set_startpoint');
Script44.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFVec3f.CreateUndefined(Script44, True, 'set_endpoint');
Script44.AddCustomFieldOrEvent(FieldVal52);
Script44.FieldOrEvent('startnode', True).IsClauseNamesAdd('startnode');
Script44.FieldOrEvent('endnode', True).IsClauseNamesAdd('endnode');
Script44.FieldOrEvent('set_startpoint', True).IsClauseNamesAdd('set_startpoint');
Script44.FieldOrEvent('set_endpoint', True).IsClauseNamesAdd('set_endpoint');
Script44.SetUrl(['compiled:' + LineEnding +
  'initialize=Script44_initialize' + LineEnding +
  'set_startpoint=Script44_set_startpoint' + LineEnding +
  'set_set_startpoint=Script44_set_set_startpoint' + LineEnding +
  'set_endpoint=Script44_set_endpoint' + LineEnding +
  'set_set_endpoint=Script44_set_set_endpoint']);
Group37.FdChildren.Add(Script44);
ProtoDeclare30.Node.FdChildren.Add(Group37);
X3D0.AddPrototype(ProtoDeclare30);
ProtoInstance53 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance53.X3DName := 'G1';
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
if ProtoInstance53Inst <> nil then Group7.FdChildren.Add(ProtoInstance53Inst);
ProtoInstance54 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance54.X3DName := 'G2';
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
if ProtoInstance54Inst <> nil then Group7.FdChildren.Add(ProtoInstance54Inst);
ProtoInstance55 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance55.X3DName := 'G3';
ProtoInstance55Inst := nil;
if ProtoInstance55 <> nil then
  try
    ProtoInstance55Inst := ProtoInstance55.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance55);
      ProtoInstance55Inst := nil;
    end;
  end;
if ProtoInstance55Inst <> nil then Group7.FdChildren.Add(ProtoInstance55Inst);
ProtoInstance56 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance56.X3DName := 'G4';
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
if ProtoInstance56Inst <> nil then Group7.FdChildren.Add(ProtoInstance56Inst);
ProtoInstance57 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare30);
ProtoInstance57.X3DName := 'connector1';
if (ProtoInstance53Inst <> nil) and (ProtoInstance57 <> nil) and (ProtoInstance57.Field('startnode') <> nil) then (ProtoInstance57.Field('startnode') as TSFNode).Value := ProtoInstance53Inst;
if (ProtoInstance54Inst <> nil) and (ProtoInstance57 <> nil) and (ProtoInstance57.Field('endnode') <> nil) then (ProtoInstance57.Field('endnode') as TSFNode).Value := ProtoInstance54Inst;
ProtoInstance57Inst := nil;
if ProtoInstance57 <> nil then
  try
    ProtoInstance57Inst := ProtoInstance57.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance57);
      ProtoInstance57Inst := nil;
    end;
  end;
if ProtoInstance57Inst <> nil then Group7.FdChildren.Add(ProtoInstance57Inst);
ProtoInstance64 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare30);
ProtoInstance64.X3DName := 'connector2';
if (ProtoInstance53Inst <> nil) and (ProtoInstance64 <> nil) and (ProtoInstance64.Field('startnode') <> nil) then (ProtoInstance64.Field('startnode') as TSFNode).Value := ProtoInstance53Inst;
if (ProtoInstance55Inst <> nil) and (ProtoInstance64 <> nil) and (ProtoInstance64.Field('endnode') <> nil) then (ProtoInstance64.Field('endnode') as TSFNode).Value := ProtoInstance55Inst;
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
end;

procedure InitarcPart4;
begin
if ProtoInstance64Inst <> nil then Group7.FdChildren.Add(ProtoInstance64Inst);
ProtoInstance71 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare30);
ProtoInstance71.X3DName := 'connector3';
if (ProtoInstance53Inst <> nil) and (ProtoInstance71 <> nil) and (ProtoInstance71.Field('startnode') <> nil) then (ProtoInstance71.Field('startnode') as TSFNode).Value := ProtoInstance53Inst;
if (ProtoInstance56Inst <> nil) and (ProtoInstance71 <> nil) and (ProtoInstance71.Field('endnode') <> nil) then (ProtoInstance71.Field('endnode') as TSFNode).Value := ProtoInstance56Inst;
ProtoInstance71Inst := nil;
if ProtoInstance71 <> nil then
  try
    ProtoInstance71Inst := ProtoInstance71.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance71);
      ProtoInstance71Inst := nil;
    end;
  end;
if ProtoInstance71Inst <> nil then Group7.FdChildren.Add(ProtoInstance71Inst);
{ ROUTE G1.translation TO connector1.set_startpoint }
if (ProtoInstance53 <> nil) and (ProtoInstance57 <> nil) then SafeAddRoute(Group7, ProtoInstance53.FieldOrEvent('translation'), ProtoInstance57.FieldOrEvent('set_startpoint'));
{ ROUTE G2.translation TO connector1.set_endpoint }
if (ProtoInstance54 <> nil) and (ProtoInstance57 <> nil) then SafeAddRoute(Group7, ProtoInstance54.FieldOrEvent('translation'), ProtoInstance57.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation TO connector2.set_startpoint }
if (ProtoInstance53 <> nil) and (ProtoInstance64 <> nil) then SafeAddRoute(Group7, ProtoInstance53.FieldOrEvent('translation'), ProtoInstance64.FieldOrEvent('set_startpoint'));
{ ROUTE G3.translation TO connector2.set_endpoint }
if (ProtoInstance55 <> nil) and (ProtoInstance64 <> nil) then SafeAddRoute(Group7, ProtoInstance55.FieldOrEvent('translation'), ProtoInstance64.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation TO connector3.set_startpoint }
if (ProtoInstance53 <> nil) and (ProtoInstance71 <> nil) then SafeAddRoute(Group7, ProtoInstance53.FieldOrEvent('translation'), ProtoInstance71.FieldOrEvent('set_startpoint'));
{ ROUTE G4.translation TO connector3.set_endpoint }
if (ProtoInstance56 <> nil) and (ProtoInstance71 <> nil) then SafeAddRoute(Group7, ProtoInstance56.FieldOrEvent('translation'), ProtoInstance71.FieldOrEvent('set_endpoint'));
X3D0.AddChildren([Group7]);
end;

function Createarc: TX3DRootNode;
var
  Binder: TarcScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript20List) do
    FreeAndNil(CompiledScript20List[_i]);
  SetLength(CompiledScript20List, 0);
  for _i := 0 to High(CompiledScript44List) do
    FreeAndNil(CompiledScript44List[_i]);
  SetLength(CompiledScript44List, 0);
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
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript20List) do
  begin
    CompiledScript20List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript44List) do
  begin
    CompiledScript44List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript44List[_i].Initialized) then
      CompiledScript44List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetacharcScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript20List) do
  begin
    CompiledScript20List[_i].Detach;
    FreeAndNil(CompiledScript20List[_i]);
  end;
  SetLength(CompiledScript20List, 0);
  for _i := 0 to High(CompiledScript44List) do
  begin
    CompiledScript44List[_i].Detach;
    FreeAndNil(CompiledScript44List[_i]);
  end;
  SetLength(CompiledScript44List, 0);
end;

procedure UpdatearcScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript20List) do
    CompiledScript20List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript44List) do
    CompiledScript44List[_i].Update(SecondsPassed);
end;

function HandleKeyarcScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript20List) > 0 do
  begin
    FreeAndNil(CompiledScript20List[High(CompiledScript20List)]);
    SetLength(CompiledScript20List, Length(CompiledScript20List) - 1);
  end;
  while Length(CompiledScript44List) > 0 do
  begin
    FreeAndNil(CompiledScript44List[High(CompiledScript44List)]);
    SetLength(CompiledScript44List, Length(CompiledScript44List) - 1);
  end;
end.
