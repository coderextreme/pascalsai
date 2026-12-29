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
  TScript69Script_JsTimerKind = (TScript69Script_tkSayLater, TScript69Script_tkDelayedBeep, TScript69Script_tkGeneric);
  TScript69Script_JsTimer = record
    Id: Integer;
    Kind: TScript69Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript69Script_JsTimerArray = array of TScript69Script_JsTimer;
  TScript69Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript69Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript69Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript69Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript69Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript69Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript69Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript69Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fstartnode: TX3DNode;
    Fendnode: TX3DNode;
    Ftransnode: TX3DNode;
    Frotscalenode: TX3DNode;
    FMasterGain: Single;
    FTimers: TScript69Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript69Script_JsBeepEvent;
    FOnSpeak: TScript69Script_JsSpeechEvent;
    FOnStopSpeech: TScript69Script_JsStopSpeechEvent;
    FOnSaveText: TScript69Script_JsSaveTextEvent;
    FOnApplyImport: TScript69Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript69Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript69Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript69Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript69Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript69Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript69Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript69Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript69Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript69Script_Rec0;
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
  Group10: TGroupNode;
  WorldInfo11: TWorldInfoNode;
  Viewpoint12: TViewpointNode;
  Background13: TBackgroundNode;
  Transform14: TTransformNode;
  Shape15: TShapeNode;
  Appearance16: TAppearanceNode;
  Material17: TMaterialNode;
  Sphere18: TSphereNode;
  PlaneSensor19: TPlaneSensorNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  Sphere25: TSphereNode;
  PlaneSensor26: TPlaneSensorNode;
  Transform28: TTransformNode;
  Shape29: TShapeNode;
  Appearance30: TAppearanceNode;
  Material31: TMaterialNode;
  Sphere32: TSphereNode;
  PlaneSensor33: TPlaneSensorNode;
  Transform35: TTransformNode;
  Shape36: TShapeNode;
  Appearance37: TAppearanceNode;
  Material38: TMaterialNode;
  Sphere39: TSphereNode;
  PlaneSensor40: TPlaneSensorNode;
  Transform42: TTransformNode;
  Transform43: TTransformNode;
  Shape44: TShapeNode;
  Appearance45: TAppearanceNode;
  Material46: TMaterialNode;
  Cylinder47: TCylinderNode;
  Transform48: TTransformNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Appearance51: TAppearanceNode;
  Material52: TMaterialNode;
  Cylinder53: TCylinderNode;
  Transform54: TTransformNode;
  Transform55: TTransformNode;
  Shape56: TShapeNode;
  Appearance57: TAppearanceNode;
  Material58: TMaterialNode;
  Cylinder59: TCylinderNode;
  ProtoDeclare60: TX3DPrototype;
  FieldDecl62: TX3DInterfaceDeclaration;
  FieldVal62: TSFNode;
  FieldDecl63: TX3DInterfaceDeclaration;
  FieldVal63: TSFNode;
  FieldDecl64: TX3DInterfaceDeclaration;
  FieldVal64: TSFNode;
  FieldDecl65: TX3DInterfaceDeclaration;
  FieldVal65: TSFNode;
  FieldDecl66: TX3DInterfaceDeclaration;
  FieldVal66: TX3DEvent;
  FieldDecl67: TX3DInterfaceDeclaration;
  FieldVal67: TX3DEvent;
  Script69: TScriptNode;
  FieldVal70: TSFNode;
  FieldVal71: TSFNode;
  FieldVal72: TSFNode;
  FieldVal73: TSFNode;
  FieldVal74: TX3DEvent;
  FieldVal75: TX3DEvent;
  CompiledScript69List: array of TScript69Script;
  ProtoInstance76: TX3DPrototypeNode;
  ProtoInstance76Inst: TX3DNode;
  ProtoInstance85: TX3DPrototypeNode;
  ProtoInstance85Inst: TX3DNode;
  ProtoInstance94: TX3DPrototypeNode;
  ProtoInstance94Inst: TX3DNode;

constructor TScript69Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode = nil; const AField_endnode: TSFNode = nil; const AField_transnode: TSFNode = nil; const AField_rotscalenode: TSFNode = nil);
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

class function TScript69Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript69Script;
begin
  Result := TScript69Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('transnode') as TSFNode, AScriptNode.FieldOrEvent('rotscalenode') as TSFNode);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript69Script.Destroy;
begin
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript69Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript69Script.FlushOutputs(const Time: TX3DTime);
begin
end;

function TScript69Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript69Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript69Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript69Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript69Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript69Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript69Script.JsSpeechCancel;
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

function TScript69Script.JsSetTimeout(const AKind: TScript69Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript69Script.JsClearTimeout(const AId: Integer);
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

function TScript69Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript69Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript69Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript69Script.Consume(const E: String);
begin
end;

procedure TScript69Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript69Script_JsTimer;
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
      TScript69Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript69Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
function TScript69Script.RotationBetweenVectors(const V1, V2: TVector3): TVector4;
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

procedure TScript69Script.SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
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

procedure TScript69Script.SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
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

function TScript69Script.GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
var
  FOE: TX3DFieldOrEvent;
begin
  Result := Vector3(0, 0, 0);
  if Node = nil then Exit;
  FOE := Node.FieldOrEvent(FieldName);
  if FOE is TSFVec3f then Result := TSFVec3f(FOE).Value
  else if FOE is TSFColor then Result := TSFColor(FOE).Value;
end;

function TScript69Script.MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript69Script_Rec0;
begin
  Result.scale := A_scale;
  Result.translation := A_translation;
  Result.rotation := A_rotation;
end;

procedure TScript69Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
end;

function TScript69Script.Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript69Script_Rec0;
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

procedure TScript69Script.Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
var
  trafo: TScript69Script_Rec0;
begin
  trafo := Recompute(startpoint, endpoint, Time);
  SendNodeVec3(Ftransnode, 'translation', trafo.translation, Time);
  SendNodeVec4(Frotscalenode, 'rotation', trafo.rotation, Time);
  SendNodeVec3(Frotscalenode, 'scale', trafo.scale, Time);
end;

procedure TScript69Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
end;

procedure TScript69Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFVec3f) then Exit;
  Recompute_and_route((TSFVec3f(Value)).Value, GetNodeVec3(Fendnode, 'translation'), Time);
end;

procedure TScript69Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  if not (Value is TSFVec3f) then Exit;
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
  if Pos('=Script69_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript69List);
    Prefix := 'Script69_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint']);
    SetLength(CompiledScript69List, Idx + 1);
    CompiledScript69List[Idx] := TScript69Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initx3dconnectorProtoPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'x3dconnectorProto.x3d';
X3D0.Meta['creator'] := 'Lost, Doug Sanden I think';
X3D0.Meta['created'] := 'Unknown';
X3D0.Meta['modified'] := 'July 30 2023';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/x3dconnectorProto.x3d';
X3D0.Meta['description'] := 'a generic proto to connect two objects';
X3D0.Meta['license'] := 'https://www.web3d.org/x3d/content/examples/license.html';
Group10 := TGroupNode.Create;
WorldInfo11 := TWorldInfoNode.Create;
WorldInfo11.Title := 'Connector Proto';
Group10.FdChildren.Add(WorldInfo11);
Viewpoint12 := TViewpointNode.Create;
Viewpoint12.Position := Vector3(0, 0, 5);
Viewpoint12.Description := 'Only Viewpoint';
Group10.FdChildren.Add(Viewpoint12);
Background13 := TBackgroundNode.Create;
Background13.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group10.FdChildren.Add(Background13);
Transform14 := TTransformNode.Create;
Transform14.X3DName := 'G1';
Shape15 := TShapeNode.Create;
Appearance16 := TAppearanceNode.Create;
Material17 := TMaterialNode.Create;
Material17.DiffuseColor := Vector3(0.7, 0.2, 0.2);
Appearance16.Material := Material17;
Shape15.Appearance := Appearance16;
Sphere18 := TSphereNode.Create;
Sphere18.Radius := 0.1;
Shape15.Geometry := Sphere18;
Transform14.FdChildren.Add(Shape15);
PlaneSensor19 := TPlaneSensorNode.Create;
PlaneSensor19.Description := 'Grab to move';
PlaneSensor19.X3DName := 'PS1';
Transform14.FdChildren.Add(PlaneSensor19);
{ ROUTE PS1.translation_changed TO G1.set_translation }
end;

procedure Initx3dconnectorProtoPart1;
begin
SafeAddRoute(Transform14, PlaneSensor19.AnyEvent('translation_changed', False), Transform14.AnyEvent('set_translation', False));
Group10.FdChildren.Add(Transform14);
Transform21 := TTransformNode.Create;
Transform21.X3DName := 'G2';
Transform21.Translation := Vector3(1, -1, 0.01);
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Material24.DiffuseColor := Vector3(0.2, 0.7, 0.2);
Appearance23.Material := Material24;
Shape22.Appearance := Appearance23;
Sphere25 := TSphereNode.Create;
Sphere25.Radius := 0.1;
Shape22.Geometry := Sphere25;
Transform21.FdChildren.Add(Shape22);
PlaneSensor26 := TPlaneSensorNode.Create;
PlaneSensor26.Description := 'Grab to move';
PlaneSensor26.Offset := Vector3(1, -1, 0.01);
PlaneSensor26.X3DName := 'PS2';
Transform21.FdChildren.Add(PlaneSensor26);
{ ROUTE PS2.translation_changed TO G2.set_translation }
SafeAddRoute(Transform21, PlaneSensor26.AnyEvent('translation_changed', False), Transform21.AnyEvent('set_translation', False));
Group10.FdChildren.Add(Transform21);
Transform28 := TTransformNode.Create;
Transform28.X3DName := 'G3';
Transform28.Translation := Vector3(1, 1, 0.01);
Shape29 := TShapeNode.Create;
Appearance30 := TAppearanceNode.Create;
Material31 := TMaterialNode.Create;
Material31.DiffuseColor := Vector3(0.2, 0.7, 0.2);
Appearance30.Material := Material31;
Shape29.Appearance := Appearance30;
Sphere32 := TSphereNode.Create;
Sphere32.Radius := 0.1;
Shape29.Geometry := Sphere32;
Transform28.FdChildren.Add(Shape29);
PlaneSensor33 := TPlaneSensorNode.Create;
PlaneSensor33.Description := 'Grab to move';
PlaneSensor33.Offset := Vector3(1, 1, 0.01);
PlaneSensor33.X3DName := 'PS3';
end;

procedure Initx3dconnectorProtoPart2;
begin
Transform28.FdChildren.Add(PlaneSensor33);
{ ROUTE PS3.translation_changed TO G3.set_translation }
SafeAddRoute(Transform28, PlaneSensor33.AnyEvent('translation_changed', False), Transform28.AnyEvent('set_translation', False));
Group10.FdChildren.Add(Transform28);
Transform35 := TTransformNode.Create;
Transform35.X3DName := 'G4';
Transform35.Translation := Vector3(-1, 1, 0.01);
Shape36 := TShapeNode.Create;
Appearance37 := TAppearanceNode.Create;
Material38 := TMaterialNode.Create;
Material38.DiffuseColor := Vector3(0.2, 0.7, 0.2);
Appearance37.Material := Material38;
Shape36.Appearance := Appearance37;
Sphere39 := TSphereNode.Create;
Sphere39.Radius := 0.1;
Shape36.Geometry := Sphere39;
Transform35.FdChildren.Add(Shape36);
PlaneSensor40 := TPlaneSensorNode.Create;
PlaneSensor40.Description := 'Grab to move';
PlaneSensor40.Offset := Vector3(-1, 1, 0.01);
PlaneSensor40.X3DName := 'PS4';
Transform35.FdChildren.Add(PlaneSensor40);
{ ROUTE PS4.translation_changed TO G4.set_translation }
SafeAddRoute(Transform35, PlaneSensor40.AnyEvent('translation_changed', False), Transform35.AnyEvent('set_translation', False));
Group10.FdChildren.Add(Transform35);
Transform42 := TTransformNode.Create;
Transform42.X3DName := 'transC1';
Transform43 := TTransformNode.Create;
Transform43.X3DName := 'rotscaleC1';
Shape44 := TShapeNode.Create;
Appearance45 := TAppearanceNode.Create;
Material46 := TMaterialNode.Create;
Material46.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material46.Transparency := 0.5;
Appearance45.Material := Material46;
Shape44.Appearance := Appearance45;
Cylinder47 := TCylinderNode.Create;
Cylinder47.Radius := 0.05;
Shape44.Geometry := Cylinder47;
Transform43.FdChildren.Add(Shape44);
end;

procedure Initx3dconnectorProtoPart3;
begin
Transform42.FdChildren.Add(Transform43);
Group10.FdChildren.Add(Transform42);
Transform48 := TTransformNode.Create;
Transform48.X3DName := 'transC2';
Transform49 := TTransformNode.Create;
Transform49.X3DName := 'rotscaleC2';
Shape50 := TShapeNode.Create;
Appearance51 := TAppearanceNode.Create;
Material52 := TMaterialNode.Create;
Material52.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material52.Transparency := 0.5;
Appearance51.Material := Material52;
Shape50.Appearance := Appearance51;
Cylinder53 := TCylinderNode.Create;
Cylinder53.Radius := 0.05;
Shape50.Geometry := Cylinder53;
Transform49.FdChildren.Add(Shape50);
Transform48.FdChildren.Add(Transform49);
Group10.FdChildren.Add(Transform48);
Transform54 := TTransformNode.Create;
Transform54.X3DName := 'transC3';
Transform55 := TTransformNode.Create;
Transform55.X3DName := 'rotscaleC3';
Shape56 := TShapeNode.Create;
Appearance57 := TAppearanceNode.Create;
Material58 := TMaterialNode.Create;
Material58.DiffuseColor := Vector3(0.2, 0.7, 0.7);
Material58.Transparency := 0.5;
Appearance57.Material := Material58;
Shape56.Appearance := Appearance57;
Cylinder59 := TCylinderNode.Create;
Cylinder59.Radius := 0.05;
Shape56.Geometry := Cylinder59;
Transform55.FdChildren.Add(Shape56);
Transform54.FdChildren.Add(Transform55);
Group10.FdChildren.Add(Transform54);
ProtoDeclare60 := CreateEmptyPrototype('x3dconnector');
ProtoDeclare60.X3DName := 'x3dconnector';
FieldVal62 := TSFNode.CreateUndefined(nil, False, 'startnode');
FieldDecl62 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure Initx3dconnectorProtoPart4;
begin
FieldDecl62.FieldOrEvent := FieldVal62;
FieldVal62.ParentInterfaceDeclaration := FieldDecl62;
ProtoDeclare60.InterfaceDeclarations.Add(FieldDecl62);
FieldVal63 := TSFNode.CreateUndefined(nil, False, 'endnode');
FieldDecl63 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl63.FieldOrEvent := FieldVal63;
FieldVal63.ParentInterfaceDeclaration := FieldDecl63;
ProtoDeclare60.InterfaceDeclarations.Add(FieldDecl63);
FieldVal64 := TSFNode.CreateUndefined(nil, False, 'transnode');
FieldDecl64 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl64.FieldOrEvent := FieldVal64;
FieldVal64.ParentInterfaceDeclaration := FieldDecl64;
ProtoDeclare60.InterfaceDeclarations.Add(FieldDecl64);
FieldVal65 := TSFNode.CreateUndefined(nil, False, 'rotscalenode');
FieldDecl65 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl65.FieldOrEvent := FieldVal65;
FieldVal65.ParentInterfaceDeclaration := FieldDecl65;
ProtoDeclare60.InterfaceDeclarations.Add(FieldDecl65);
FieldVal66 := TSFVec3f.CreateEvent(nil, 'set_startpoint', True);
FieldDecl66 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl66.FieldOrEvent := FieldVal66;
FieldVal66.ParentInterfaceDeclaration := FieldDecl66;
ProtoDeclare60.InterfaceDeclarations.Add(FieldDecl66);
FieldVal67 := TSFVec3f.CreateEvent(nil, 'set_endpoint', True);
FieldDecl67 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl67.FieldOrEvent := FieldVal67;
FieldVal67.ParentInterfaceDeclaration := FieldDecl67;
ProtoDeclare60.InterfaceDeclarations.Add(FieldDecl67);
Script69 := TScriptNode.Create;
Script69.X3DName := 'S1';
Script69.DirectOutput := True;
FieldVal70 := TSFNode.CreateUndefined(Script69, False, 'startnode');
Script69.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFNode.CreateUndefined(Script69, False, 'endnode');
Script69.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TSFNode.CreateUndefined(Script69, False, 'transnode');
Script69.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TSFNode.CreateUndefined(Script69, False, 'rotscalenode');
Script69.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFVec3f.CreateEvent(Script69, 'set_startpoint', True);
end;

procedure Initx3dconnectorProtoPart5;
begin
Script69.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFVec3f.CreateEvent(Script69, 'set_endpoint', True);
Script69.AddCustomFieldOrEvent(FieldVal75);
Script69.FieldOrEvent('startnode', True).IsClauseNamesAdd('startnode');
Script69.FieldOrEvent('endnode', True).IsClauseNamesAdd('endnode');
Script69.FieldOrEvent('transnode', True).IsClauseNamesAdd('transnode');
Script69.FieldOrEvent('rotscalenode', True).IsClauseNamesAdd('rotscalenode');
Script69.FieldOrEvent('set_startpoint', True).IsClauseNamesAdd('set_startpoint');
Script69.FieldOrEvent('set_endpoint', True).IsClauseNamesAdd('set_endpoint');
Script69.SetUrl(['compiled:' + LineEnding +
  'initialize=Script69_initialize' + LineEnding +
  'set_startpoint=Script69_set_startpoint' + LineEnding +
  'set_endpoint=Script69_set_endpoint']);
ProtoDeclare60.Node.FdChildren.Add(Script69);
X3D0.AddPrototype(ProtoDeclare60);
ProtoInstance76 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare60);
ProtoInstance76.X3DName := 'connector1';
if (ProtoInstance76 <> nil) and (ProtoInstance76.Field('startnode') <> nil) then (ProtoInstance76.Field('startnode') as TSFNode).Value := Transform14;
if (ProtoInstance76 <> nil) and (ProtoInstance76.Field('endnode') <> nil) then (ProtoInstance76.Field('endnode') as TSFNode).Value := Transform21;
if (ProtoInstance76 <> nil) and (ProtoInstance76.Field('transnode') <> nil) then (ProtoInstance76.Field('transnode') as TSFNode).Value := Transform42;
if (ProtoInstance76 <> nil) and (ProtoInstance76.Field('rotscalenode') <> nil) then (ProtoInstance76.Field('rotscalenode') as TSFNode).Value := Transform43;
ProtoInstance76Inst := nil;
if ProtoInstance76 <> nil then
  try
    ProtoInstance76Inst := ProtoInstance76.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance76);
      ProtoInstance76Inst := nil;
    end;
  end;
if ProtoInstance76Inst <> nil then Group10.FdChildren.Add(ProtoInstance76Inst);
ProtoInstance85 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare60);
ProtoInstance85.X3DName := 'connector2';
if (ProtoInstance85 <> nil) and (ProtoInstance85.Field('startnode') <> nil) then (ProtoInstance85.Field('startnode') as TSFNode).Value := Transform14;
if (ProtoInstance85 <> nil) and (ProtoInstance85.Field('endnode') <> nil) then (ProtoInstance85.Field('endnode') as TSFNode).Value := Transform28;
if (ProtoInstance85 <> nil) and (ProtoInstance85.Field('transnode') <> nil) then (ProtoInstance85.Field('transnode') as TSFNode).Value := Transform48;
if (ProtoInstance85 <> nil) and (ProtoInstance85.Field('rotscalenode') <> nil) then (ProtoInstance85.Field('rotscalenode') as TSFNode).Value := Transform49;
ProtoInstance85Inst := nil;
if ProtoInstance85 <> nil then
  try
    ProtoInstance85Inst := ProtoInstance85.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance85);
      ProtoInstance85Inst := nil;
    end;
  end;
if ProtoInstance85Inst <> nil then Group10.FdChildren.Add(ProtoInstance85Inst);
ProtoInstance94 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare60);
ProtoInstance94.X3DName := 'connector3';
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('startnode') <> nil) then (ProtoInstance94.Field('startnode') as TSFNode).Value := Transform14;
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('endnode') <> nil) then (ProtoInstance94.Field('endnode') as TSFNode).Value := Transform35;
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('transnode') <> nil) then (ProtoInstance94.Field('transnode') as TSFNode).Value := Transform54;
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('rotscalenode') <> nil) then (ProtoInstance94.Field('rotscalenode') as TSFNode).Value := Transform55;
ProtoInstance94Inst := nil;
if ProtoInstance94 <> nil then
  try
    ProtoInstance94Inst := ProtoInstance94.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance94);
      ProtoInstance94Inst := nil;
    end;
  end;
if ProtoInstance94Inst <> nil then Group10.FdChildren.Add(ProtoInstance94Inst);
{ ROUTE G1.translation_changed TO connector1.set_startpoint }
if ProtoInstance76 <> nil then SafeAddRoute(Group10, Transform14.AnyEvent('translation_changed', False), ProtoInstance76.FieldOrEvent('set_startpoint'));
{ ROUTE G2.translation_changed TO connector1.set_endpoint }
if ProtoInstance76 <> nil then SafeAddRoute(Group10, Transform21.AnyEvent('translation_changed', False), ProtoInstance76.FieldOrEvent('set_endpoint'));
end;

procedure Initx3dconnectorProtoPart6;
begin
{ ROUTE G1.translation_changed TO connector2.set_startpoint }
if ProtoInstance85 <> nil then SafeAddRoute(Group10, Transform14.AnyEvent('translation_changed', False), ProtoInstance85.FieldOrEvent('set_startpoint'));
{ ROUTE G3.translation_changed TO connector2.set_endpoint }
if ProtoInstance85 <> nil then SafeAddRoute(Group10, Transform28.AnyEvent('translation_changed', False), ProtoInstance85.FieldOrEvent('set_endpoint'));
{ ROUTE G1.translation_changed TO connector3.set_startpoint }
if ProtoInstance94 <> nil then SafeAddRoute(Group10, Transform14.AnyEvent('translation_changed', False), ProtoInstance94.FieldOrEvent('set_startpoint'));
{ ROUTE G4.translation_changed TO connector3.set_endpoint }
if ProtoInstance94 <> nil then SafeAddRoute(Group10, Transform35.AnyEvent('translation_changed', False), ProtoInstance94.FieldOrEvent('set_endpoint'));
X3D0.AddChildren([Group10]);
end;

function Createx3dconnectorProto: TX3DRootNode;
var
  Binder: Tx3dconnectorProtoScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript69List) do
    FreeAndNil(CompiledScript69List[_i]);
  SetLength(CompiledScript69List, 0);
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
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript69List) do
  begin
    CompiledScript69List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript69List[_i].Initialized) then
      CompiledScript69List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachx3dconnectorProtoScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript69List) do
  begin
    CompiledScript69List[_i].Detach;
    FreeAndNil(CompiledScript69List[_i]);
  end;
  SetLength(CompiledScript69List, 0);
end;

procedure Updatex3dconnectorProtoScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript69List) do
    CompiledScript69List[_i].Update(SecondsPassed);
end;

function HandleKeyx3dconnectorProtoScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript69List) > 0 do
  begin
    FreeAndNil(CompiledScript69List[High(CompiledScript69List)]);
    SetLength(CompiledScript69List, Length(CompiledScript69List) - 1);
  end;
end.
