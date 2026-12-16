unit x3dconnectorProto;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createx3dconnectorProto: TX3DRootNode;
procedure Registerx3dconnectorProtoScripts(const Scene: TCastleSceneCore);
procedure Detachx3dconnectorProtoScripts;
procedure Updatex3dconnectorProtoScripts(const SecondsPassed: Single);
function HandleKeyx3dconnectorProtoScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript18Script_JsTimerKind = (TScript18Script_tkSayLater, TScript18Script_tkDelayedBeep, TScript18Script_tkGeneric);
  TScript18Script_JsTimer = record
    Id: Integer;
    Kind: TScript18Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript18Script_JsTimerArray = array of TScript18Script_JsTimer;
  TScript18Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript18Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript18Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript18Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript18Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript18Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript18Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript18Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fstartnode: TX3DNode;
    Fendnode: TX3DNode;
    Ftransnode: TX3DNode;
    Frotscalenode: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript18Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript18Script_JsBeepEvent;
    FOnSpeak: TScript18Script_JsSpeechEvent;
    FOnStopSpeech: TScript18Script_JsStopSpeechEvent;
    FOnSaveText: TScript18Script_JsSaveTextEvent;
    FOnApplyImport: TScript18Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript18Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript18Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript18Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript18Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript18Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript18Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript18Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript18Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript18Script_Rec0;
    procedure Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_startpoint(Value: TX3DField; const Time: TX3DTime);
    procedure Set_endpoint(Value: TX3DField; const Time: TX3DTime);
  end;

  Tx3dconnectorProtoScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  ProtoDeclare9: TX3DPrototype;
  FieldDecl11: TX3DInterfaceDeclaration;
  FieldVal11: TSFNode;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFNode;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TSFNode;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TSFNode;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TX3DEvent;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TX3DEvent;
  Script18: TScriptNode;
  FieldVal19: TSFNode;
  FieldVal20: TSFNode;
  FieldVal21: TSFNode;
  FieldVal22: TSFNode;
  FieldVal23: TX3DEvent;
  FieldVal24: TX3DEvent;
  CompiledScript18List: array of TScript18Script;
  WorldInfo25: TWorldInfoNode;
  Viewpoint26: TViewpointNode;
  Background27: TBackgroundNode;
  Transform28: TTransformNode;
  Shape29: TShapeNode;
  Appearance30: TAppearanceNode;
  Material31: TMaterialNode;
  Sphere32: TSphereNode;
  PlaneSensor33: TPlaneSensorNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  Sphere38: TSphereNode;
  PlaneSensor39: TPlaneSensorNode;
  Transform40: TTransformNode;
  Shape41: TShapeNode;
  Appearance42: TAppearanceNode;
  Material43: TMaterialNode;
  Sphere44: TSphereNode;
  PlaneSensor45: TPlaneSensorNode;
  Transform46: TTransformNode;
  Shape47: TShapeNode;
  Appearance48: TAppearanceNode;
  Material49: TMaterialNode;
  Sphere50: TSphereNode;
  PlaneSensor51: TPlaneSensorNode;
  Transform52: TTransformNode;
  Transform53: TTransformNode;
  Shape54: TShapeNode;
  Appearance55: TAppearanceNode;
  Material56: TMaterialNode;
  Cylinder57: TCylinderNode;
  Transform58: TTransformNode;
  Transform59: TTransformNode;
  Shape60: TShapeNode;
  Appearance61: TAppearanceNode;
  Material62: TMaterialNode;
  Cylinder63: TCylinderNode;
  Transform64: TTransformNode;
  Transform65: TTransformNode;
  Shape66: TShapeNode;
  Appearance67: TAppearanceNode;
  Material68: TMaterialNode;
  Cylinder69: TCylinderNode;
  ProtoInstance70: TX3DPrototypeNode;
  ProtoInstance70Inst: TX3DNode;
  ProtoInstance79: TX3DPrototypeNode;
  ProtoInstance79Inst: TX3DNode;
  ProtoInstance88: TX3DPrototypeNode;
  ProtoInstance88Inst: TX3DNode;

constructor TScript18Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fstartnode := nil;
  Fendnode := nil;
  Ftransnode := nil;
  Frotscalenode := nil;
  if AField_startnode <> nil then Fstartnode := AField_startnode.Value;
  if AField_endnode <> nil then Fendnode := AField_endnode.Value;
  if AField_transnode <> nil then Ftransnode := AField_transnode.Value;
  if AField_rotscalenode <> nil then Frotscalenode := AField_rotscalenode.Value;
end;

class function TScript18Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript18Script;
begin
  Result := TScript18Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('transnode') as TSFNode, AScriptNode.FieldOrEvent('rotscalenode') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript18Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript18Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript18Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript18Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript18Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript18Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript18Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript18Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript18Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript18Script.JsSpeechCancel;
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

function TScript18Script.JsSetTimeout(const AKind: TScript18Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript18Script.JsClearTimeout(const AId: Integer);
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

function TScript18Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript18Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript18Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript18Script.Consume(const E: String);
begin
end;

procedure TScript18Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript18Script_JsTimer;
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
      TScript18Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript18Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript18Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript18Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript18Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript18Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript18Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript18Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript18Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript18Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript18Script_Rec0;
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

procedure TScript18Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript18Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Ftransnode, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscalenode, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscalenode, 'scale', trafo.scale, Time);
end;

procedure TScript18Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
end;

procedure TScript18Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
end;

procedure TScript18Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), (TSFVec3f(Value)).Value, Time);
end;

procedure Tx3dconnectorProtoScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script18_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript18List);
    Prefix := 'Script18_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint']);
    SetLength(CompiledScript18List, Idx + 1);
    CompiledScript18List[Idx] := TScript18Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initx3dconnectorProtoPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'x3dconnectorProto.x3d';
X3D0.Meta['creator'] := 'Lost, Doug Sanden I think';
X3D0.Meta['created'] := 'Unknown';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:11:39 GMT';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group8 := TGroupNode.Create;
ProtoDeclare9 := CreateEmptyPrototype('x3dconnector');
ProtoDeclare9.X3DName := 'x3dconnector';
FieldVal11 := TSFNode.CreateUndefined(nil, False, 'startnode');
FieldDecl11 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl11.FieldOrEvent := FieldVal11;
FieldVal11.ParentInterfaceDeclaration := FieldDecl11;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl11);
FieldVal12 := TSFNode.CreateUndefined(nil, False, 'endnode');
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl12);
FieldVal13 := TSFNode.CreateUndefined(nil, False, 'transnode');
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl13);
FieldVal14 := TSFNode.CreateUndefined(nil, False, 'rotscalenode');
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl14);
FieldVal15 := TSFVec3f.CreateEvent(nil, 'set_startpoint', True);
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl15);
FieldVal16 := TSFVec3f.CreateEvent(nil, 'set_endpoint', True);
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure Initx3dconnectorProtoPart1;
begin
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare9.InterfaceDeclarations.Add(FieldDecl16);
Script18 := TScriptNode.Create;
Script18.X3DName := 'S1';
Script18.DirectOutput := True;
FieldVal19 := TSFNode.CreateUndefined(Script18, False, 'startnode');
Script18.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TSFNode.CreateUndefined(Script18, False, 'endnode');
Script18.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TSFNode.CreateUndefined(Script18, False, 'transnode');
Script18.AddCustomFieldOrEvent(FieldVal21);
FieldVal22 := TSFNode.CreateUndefined(Script18, False, 'rotscalenode');
Script18.AddCustomFieldOrEvent(FieldVal22);
FieldVal23 := TSFVec3f.CreateEvent(Script18, 'set_startpoint', True);
Script18.AddCustomFieldOrEvent(FieldVal23);
FieldVal24 := TSFVec3f.CreateEvent(Script18, 'set_endpoint', True);
Script18.AddCustomFieldOrEvent(FieldVal24);
Script18.FieldOrEvent('startnode', True).IsClauseNamesAdd('startnode');
Script18.FieldOrEvent('endnode', True).IsClauseNamesAdd('endnode');
Script18.FieldOrEvent('transnode', True).IsClauseNamesAdd('transnode');
Script18.FieldOrEvent('rotscalenode', True).IsClauseNamesAdd('rotscalenode');
Script18.FieldOrEvent('set_startpoint', True).IsClauseNamesAdd('set_startpoint');
Script18.FieldOrEvent('set_endpoint', True).IsClauseNamesAdd('set_endpoint');
Script18.SetUrl(['compiled:' + LineEnding +
  'initialize=Script18_initialize' + LineEnding +
  'set_startpoint=Script18_set_startpoint' + LineEnding +
  'set_endpoint=Script18_set_endpoint']);
ProtoDeclare9.Node.FdChildren.Add(Script18);
X3D0.AddPrototype(ProtoDeclare9);
WorldInfo25 := TWorldInfoNode.Create;
WorldInfo25.Title := 'Connector Proto';
Group8.FdChildren.Add(WorldInfo25);
Viewpoint26 := TViewpointNode.Create;
Viewpoint26.Description := 'Only Viewpoint';
Viewpoint26.Position := Vector3(0, 0, 5);
Group8.FdChildren.Add(Viewpoint26);
Background27 := TBackgroundNode.Create;
Background27.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group8.FdChildren.Add(Background27);
Transform28 := TTransformNode.Create;
Transform28.X3DName := 'G1';
Shape29 := TShapeNode.Create;
end;

procedure Initx3dconnectorProtoPart2;
begin
Appearance30 := TAppearanceNode.Create;
Material31 := TMaterialNode.Create;
Material31.DiffuseColor := Vector3(0.7, 0.2, 0.2);
Appearance30.Material := Material31;
Shape29.Appearance := Appearance30;
Sphere32 := TSphereNode.Create;
Sphere32.Radius := 0.1;
Shape29.Geometry := Sphere32;
Transform28.FdChildren.Add(Shape29);
PlaneSensor33 := TPlaneSensorNode.Create;
PlaneSensor33.X3DName := 'PS1';
PlaneSensor33.Description := 'Grab to move';
Transform28.FdChildren.Add(PlaneSensor33);
Group8.FdChildren.Add(Transform28);
Transform34 := TTransformNode.Create;
Transform34.X3DName := 'G2';
Transform34.Translation := Vector3(1, -1, 0.01);
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(0.2, 0.7, 0.2);
Appearance36.Material := Material37;
Shape35.Appearance := Appearance36;
Sphere38 := TSphereNode.Create;
Sphere38.Radius := 0.1;
Shape35.Geometry := Sphere38;
Transform34.FdChildren.Add(Shape35);
PlaneSensor39 := TPlaneSensorNode.Create;
PlaneSensor39.X3DName := 'PS2';
PlaneSensor39.Description := 'Grab to move';
PlaneSensor39.Offset := Vector3(1, -1, 0.01);
Transform34.FdChildren.Add(PlaneSensor39);
Group8.FdChildren.Add(Transform34);
Transform40 := TTransformNode.Create;
Transform40.X3DName := 'G3';
Transform40.Translation := Vector3(1, 1, 0.01);
Shape41 := TShapeNode.Create;
Appearance42 := TAppearanceNode.Create;
Material43 := TMaterialNode.Create;
Material43.DiffuseColor := Vector3(0.2, 0.7, 0.2);
end;

procedure Initx3dconnectorProtoPart3;
begin
Appearance42.Material := Material43;
Shape41.Appearance := Appearance42;
Sphere44 := TSphereNode.Create;
Sphere44.Radius := 0.1;
Shape41.Geometry := Sphere44;
Transform40.FdChildren.Add(Shape41);
PlaneSensor45 := TPlaneSensorNode.Create;
PlaneSensor45.X3DName := 'PS3';
PlaneSensor45.Description := 'Grab to move';
PlaneSensor45.Offset := Vector3(1, 1, 0.01);
Transform40.FdChildren.Add(PlaneSensor45);
Group8.FdChildren.Add(Transform40);
Transform46 := TTransformNode.Create;
Transform46.X3DName := 'G4';
Transform46.Translation := Vector3(-1, 1, 0.01);
Shape47 := TShapeNode.Create;
Appearance48 := TAppearanceNode.Create;
Material49 := TMaterialNode.Create;
Material49.DiffuseColor := Vector3(0.2, 0.7, 0.2);
Appearance48.Material := Material49;
Shape47.Appearance := Appearance48;
Sphere50 := TSphereNode.Create;
Sphere50.Radius := 0.1;
Shape47.Geometry := Sphere50;
Transform46.FdChildren.Add(Shape47);
PlaneSensor51 := TPlaneSensorNode.Create;
PlaneSensor51.X3DName := 'PS4';
PlaneSensor51.Description := 'Grab to move';
PlaneSensor51.Offset := Vector3(-1, 1, 0.01);
Transform46.FdChildren.Add(PlaneSensor51);
Group8.FdChildren.Add(Transform46);
Transform52 := TTransformNode.Create;
Transform52.X3DName := 'transC1';
Transform53 := TTransformNode.Create;
Transform53.X3DName := 'rotscaleC1';
Shape54 := TShapeNode.Create;
Appearance55 := TAppearanceNode.Create;
Material56 := TMaterialNode.Create;
Material56.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material56.Transparency := 0.5;
end;

procedure Initx3dconnectorProtoPart4;
begin
Appearance55.Material := Material56;
Shape54.Appearance := Appearance55;
Cylinder57 := TCylinderNode.Create;
Cylinder57.Radius := 0.05;
Shape54.Geometry := Cylinder57;
Transform53.FdChildren.Add(Shape54);
Transform52.FdChildren.Add(Transform53);
Group8.FdChildren.Add(Transform52);
Transform58 := TTransformNode.Create;
Transform58.X3DName := 'transC2';
Transform59 := TTransformNode.Create;
Transform59.X3DName := 'rotscaleC2';
Shape60 := TShapeNode.Create;
Appearance61 := TAppearanceNode.Create;
Material62 := TMaterialNode.Create;
Material62.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material62.Transparency := 0.5;
Appearance61.Material := Material62;
Shape60.Appearance := Appearance61;
Cylinder63 := TCylinderNode.Create;
Cylinder63.Radius := 0.05;
Shape60.Geometry := Cylinder63;
Transform59.FdChildren.Add(Shape60);
Transform58.FdChildren.Add(Transform59);
Group8.FdChildren.Add(Transform58);
Transform64 := TTransformNode.Create;
Transform64.X3DName := 'transC3';
Transform65 := TTransformNode.Create;
Transform65.X3DName := 'rotscaleC3';
Shape66 := TShapeNode.Create;
Appearance67 := TAppearanceNode.Create;
Material68 := TMaterialNode.Create;
Material68.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material68.Transparency := 0.5;
Appearance67.Material := Material68;
Shape66.Appearance := Appearance67;
Cylinder69 := TCylinderNode.Create;
Cylinder69.Radius := 0.05;
Shape66.Geometry := Cylinder69;
Transform65.FdChildren.Add(Shape66);
end;

procedure Initx3dconnectorProtoPart5;
begin
Transform64.FdChildren.Add(Transform65);
Group8.FdChildren.Add(Transform64);
ProtoInstance70 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance70.X3DName := 'connector1';
if ProtoInstance70.Field('startnode') <> nil then (ProtoInstance70.Field('startnode') as TSFNode).Value := Transform28;
if ProtoInstance70.Field('endnode') <> nil then (ProtoInstance70.Field('endnode') as TSFNode).Value := Transform34;
if ProtoInstance70.Field('transnode') <> nil then (ProtoInstance70.Field('transnode') as TSFNode).Value := Transform52;
if ProtoInstance70.Field('rotscalenode') <> nil then (ProtoInstance70.Field('rotscalenode') as TSFNode).Value := Transform53;
ProtoInstance70Inst := ProtoInstance70.Instantiate;
Group8.FdChildren.Add(ProtoInstance70Inst);
ProtoInstance79 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance79.X3DName := 'connector2';
if ProtoInstance79.Field('startnode') <> nil then (ProtoInstance79.Field('startnode') as TSFNode).Value := Transform28;
if ProtoInstance79.Field('endnode') <> nil then (ProtoInstance79.Field('endnode') as TSFNode).Value := Transform40;
if ProtoInstance79.Field('transnode') <> nil then (ProtoInstance79.Field('transnode') as TSFNode).Value := Transform58;
if ProtoInstance79.Field('rotscalenode') <> nil then (ProtoInstance79.Field('rotscalenode') as TSFNode).Value := Transform59;
ProtoInstance79Inst := ProtoInstance79.Instantiate;
Group8.FdChildren.Add(ProtoInstance79Inst);
ProtoInstance88 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare9);
ProtoInstance88.X3DName := 'connector3';
if ProtoInstance88.Field('startnode') <> nil then (ProtoInstance88.Field('startnode') as TSFNode).Value := Transform28;
if ProtoInstance88.Field('endnode') <> nil then (ProtoInstance88.Field('endnode') as TSFNode).Value := Transform46;
if ProtoInstance88.Field('transnode') <> nil then (ProtoInstance88.Field('transnode') as TSFNode).Value := Transform64;
if ProtoInstance88.Field('rotscalenode') <> nil then (ProtoInstance88.Field('rotscalenode') as TSFNode).Value := Transform65;
ProtoInstance88Inst := ProtoInstance88.Instantiate;
Group8.FdChildren.Add(ProtoInstance88Inst);
{ ROUTE PS1.translation_changed TO G1.set_translation }
Group8.AddRoute(PlaneSensor33.AnyEvent('translation_changed', True), Transform28.FdTranslation.EventIn);
{ ROUTE PS2.translation_changed TO G2.set_translation }
Group8.AddRoute(PlaneSensor39.AnyEvent('translation_changed', True), Transform34.FdTranslation.EventIn);
{ ROUTE PS3.translation_changed TO G3.set_translation }
Group8.AddRoute(PlaneSensor45.AnyEvent('translation_changed', True), Transform40.FdTranslation.EventIn);
{ ROUTE PS4.translation_changed TO G4.set_translation }
Group8.AddRoute(PlaneSensor51.AnyEvent('translation_changed', True), Transform46.FdTranslation.EventIn);
{ ROUTE G1.translation_changed TO connector1.set_startpoint }
Group8.AddRoute(Transform28.AnyEvent('translation_changed', True), ProtoInstance70.FieldOrEvent('set_startpoint'));
{ ROUTE G2.translation_changed TO connector1.set_endpoint }
Group8.AddRoute(Transform34.AnyEvent('translation_changed', True), ProtoInstance70.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector2.set_startpoint }
Group8.AddRoute(Transform28.AnyEvent('translation_changed', True), ProtoInstance79.FieldOrEvent('set_startpoint'));
end;

procedure Initx3dconnectorProtoPart6;
begin
{ ROUTE G3.translation_changed TO connector2.set_endpoint }
Group8.AddRoute(Transform40.AnyEvent('translation_changed', True), ProtoInstance79.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector3.set_startpoint }
Group8.AddRoute(Transform28.AnyEvent('translation_changed', True), ProtoInstance88.FieldOrEvent('set_startpoint'));
{ ROUTE G4.translation_changed TO connector3.set_endpoint }
Group8.AddRoute(Transform46.AnyEvent('translation_changed', True), ProtoInstance88.FieldOrEvent('set_endpoint'));
X3D0.AddChildren([Group8]);
end;

function Createx3dconnectorProto: TX3DRootNode;
var
  Binder: Tx3dconnectorProtoScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
    FreeAndNil(CompiledScript18List[_i]);
  SetLength(CompiledScript18List, 0);
  Initx3dconnectorProtoPart0;
  Initx3dconnectorProtoPart1;
  Initx3dconnectorProtoPart2;
  Initx3dconnectorProtoPart3;
  Initx3dconnectorProtoPart4;
  Initx3dconnectorProtoPart5;
  Initx3dconnectorProtoPart6;
  Binder := Tx3dconnectorProtoScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerx3dconnectorProtoScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript18List) do
  begin
    CompiledScript18List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript18List[_i].Initialized) then
      CompiledScript18List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachx3dconnectorProtoScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
  begin
    CompiledScript18List[_i].Detach;
    FreeAndNil(CompiledScript18List[_i]);
  end;
  SetLength(CompiledScript18List, 0);
end;

procedure Updatex3dconnectorProtoScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript18List) do
    CompiledScript18List[_i].Update(SecondsPassed);
end;

function HandleKeyx3dconnectorProtoScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript18List) > 0 do
  begin
    FreeAndNil(CompiledScript18List[High(CompiledScript18List)]);
    SetLength(CompiledScript18List, Length(CompiledScript18List) - 1);
  end;
end.
