unit allflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createallflowers: TX3DRootNode;
procedure RegisterallflowersScripts(const Scene: TCastleSceneCore);
procedure DetachallflowersScripts;
procedure UpdateallflowersScripts(const SecondsPassed: Single);
function HandleKeyallflowersScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript58Script_JsTimerKind = (TScript58Script_tkSayLater, TScript58Script_tkDelayedBeep, TScript58Script_tkGeneric);
  TScript58Script_JsTimer = record
    Id: Integer;
    Kind: TScript58Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript58Script_JsTimerArray = array of TScript58Script_JsTimer;
  TScript58Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript58Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript58Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript58Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript58Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript58Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript58Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    FFlushing_translation: Boolean;
    Fvelocity: TVector3;
    FEvent_velocity: TX3DEvent;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    Fa: Single;
    FEvent_a: TX3DEvent;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    Fb: Single;
    FEvent_b: TX3DEvent;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    Fc: Single;
    FEvent_c: TX3DEvent;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    Fd: Single;
    FEvent_d: TX3DEvent;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    Ftdelta: Single;
    FEvent_tdelta: TX3DEvent;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    Fpdelta: Single;
    FEvent_pdelta: TX3DEvent;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    FMasterGain: Single;
    FTimers: TScript58Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript58Script_JsBeepEvent;
    FOnSpeak: TScript58Script_JsSpeechEvent;
    FOnStopSpeech: TScript58Script_JsStopSpeechEvent;
    FOnSaveText: TScript58Script_JsSaveTextEvent;
    FOnApplyImport: TScript58Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript58Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AEvent_velocity: TX3DEvent = nil; const AEvent_a: TX3DEvent = nil; const AEvent_b: TX3DEvent = nil; const AEvent_c: TX3DEvent = nil; const AEvent_d: TX3DEvent = nil; const AEvent_tdelta: TX3DEvent = nil; const AEvent_pdelta: TX3DEvent = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript58Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript58Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript58Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript58Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript58Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript58Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
    procedure Animate_flowers(const fraction: Single; const eventTime: Single; const Time: TX3DTime);
  end;

  TallflowersScriptBinder = class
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
  FieldVal17: TMFString;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TMFString;
  Transform20: TTransformNode;
  Shape21: TShapeNode;
  Appearance22: TAppearanceNode;
  Material23: TMaterialNode;
  ComposedCubeMapTexture24: TComposedCubeMapTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ImageTexture30: TImageTextureNode;
  ComposedShader31: TComposedShaderNode;
  FieldVal32: TX3DEvent;
  FieldVal33: TSFVec3f;
  FieldVal34: TX3DEvent;
  FieldVal35: TX3DEvent;
  FieldVal36: TX3DEvent;
  FieldVal37: TX3DEvent;
  FieldVal38: TX3DEvent;
  FieldVal39: TX3DEvent;
  FieldVal40: TX3DEvent;
  FieldVal41: TX3DEvent;
  FieldVal42: TX3DEvent;
  ShaderPart43: TShaderPartNode;
  ShaderPart44: TShaderPartNode;
  Sphere45: TSphereNode;
  Script46: TScriptNode;
  FieldVal47: TSFVec3f;
  FieldVal48: TSFInt32;
  FieldVal49: TSFInt32;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  Script58: TScriptNode;
  FieldVal59: TSFVec3f;
  FieldVal60: TX3DEvent;
  FieldVal61: TX3DEvent;
  FieldVal62: TX3DEvent;
  FieldVal63: TX3DEvent;
  FieldVal64: TX3DEvent;
  FieldVal65: TX3DEvent;
  FieldVal66: TX3DEvent;
  FieldVal67: TX3DEvent;
  CompiledScript58List: array of TScript58Script;
  TimeSensor68: TTimeSensorNode;
  NavigationInfo85: TNavigationInfoNode;
  Background86: TBackgroundNode;
  Group87: TGroupNode;
  ProtoInstance88: TX3DPrototypeNode;
  ProtoInstance88Inst: TX3DNode;
  ProtoInstance91: TX3DPrototypeNode;
  ProtoInstance91Inst: TX3DNode;
  ProtoInstance94: TX3DPrototypeNode;
  ProtoInstance94Inst: TX3DNode;
  Group97: TGroupNode;
  ProtoInstance98: TX3DPrototypeNode;
  ProtoInstance98Inst: TX3DNode;
  ProtoInstance101: TX3DPrototypeNode;
  ProtoInstance101Inst: TX3DNode;
  ProtoInstance104: TX3DPrototypeNode;
  ProtoInstance104Inst: TX3DNode;
  Group107: TGroupNode;
  ProtoInstance108: TX3DPrototypeNode;
  ProtoInstance108Inst: TX3DNode;
  ProtoInstance111: TX3DPrototypeNode;
  ProtoInstance111Inst: TX3DNode;
  ProtoInstance114: TX3DPrototypeNode;
  ProtoInstance114Inst: TX3DNode;
  Group117: TGroupNode;
  ProtoInstance118: TX3DPrototypeNode;
  ProtoInstance118Inst: TX3DNode;
  ProtoInstance121: TX3DPrototypeNode;
  ProtoInstance121Inst: TX3DNode;
  ProtoInstance124: TX3DPrototypeNode;
  ProtoInstance124Inst: TX3DNode;
  Group127: TGroupNode;
  ProtoInstance128: TX3DPrototypeNode;
  ProtoInstance128Inst: TX3DNode;
  ProtoInstance131: TX3DPrototypeNode;
  ProtoInstance131Inst: TX3DNode;
  ProtoInstance134: TX3DPrototypeNode;
  ProtoInstance134Inst: TX3DNode;

constructor TScript58Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AEvent_velocity: TX3DEvent = nil; const AEvent_a: TX3DEvent = nil; const AEvent_b: TX3DEvent = nil; const AEvent_c: TX3DEvent = nil; const AEvent_d: TX3DEvent = nil; const AEvent_tdelta: TX3DEvent = nil; const AEvent_pdelta: TX3DEvent = nil);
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
  Fvelocity := Vector3(0, 0, 0);
  FEvent_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  Fa := 0.0;
  FEvent_a := nil;
  FBack_a := TSFFloat.Create(nil, False, 'a', 0.0);
  FDirty_a := False;
  Fb := 0.0;
  FEvent_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  Fc := 0.0;
  FEvent_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  Fd := 0.0;
  FEvent_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  Ftdelta := 0.0;
  FEvent_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  Fpdelta := 0.0;
  FEvent_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FEvent_velocity := AEvent_velocity;
  FEvent_a := AEvent_a;
  FEvent_b := AEvent_b;
  FEvent_c := AEvent_c;
  FEvent_d := AEvent_d;
  FEvent_tdelta := AEvent_tdelta;
  FEvent_pdelta := AEvent_pdelta;
end;

class function TScript58Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript58Script;
begin
  Result := TScript58Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.AnyEvent('velocity'), AScriptNode.AnyEvent('a'), AScriptNode.AnyEvent('b'), AScriptNode.AnyEvent('c'), AScriptNode.AnyEvent('d'), AScriptNode.AnyEvent('tdelta'), AScriptNode.AnyEvent('pdelta'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript58Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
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

procedure TScript58Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript58Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_velocity then
  begin
    FDirty_velocity := False;
    if FEvent_velocity <> nil then
    begin
      FBack_velocity.Value := Fvelocity;
      FEvent_velocity.Send(FBack_velocity, Time);
    end;
  end;
  if FDirty_a then
  begin
    FDirty_a := False;
    if FEvent_a <> nil then
    begin
      FBack_a.Value := Fa;
      FEvent_a.Send(FBack_a, Time);
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FEvent_b <> nil then
    begin
      FBack_b.Value := Fb;
      FEvent_b.Send(FBack_b, Time);
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FEvent_c <> nil then
    begin
      FBack_c.Value := Fc;
      FEvent_c.Send(FBack_c, Time);
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FEvent_d <> nil then
    begin
      FBack_d.Value := Fd;
      FEvent_d.Send(FBack_d, Time);
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FEvent_tdelta <> nil then
    begin
      FBack_tdelta.Value := Ftdelta;
      FEvent_tdelta.Send(FBack_tdelta, Time);
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FEvent_pdelta <> nil then
    begin
      FBack_pdelta.Value := Fpdelta;
      FEvent_pdelta.Send(FBack_pdelta, Time);
    end;
  end;
end;

function TScript58Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript58Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript58Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript58Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript58Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript58Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript58Script.JsSpeechCancel;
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

function TScript58Script.JsSetTimeout(const AKind: TScript58Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript58Script.JsClearTimeout(const AId: Integer);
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

function TScript58Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript58Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript58Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript58Script.Consume(const E: String);
begin
end;

procedure TScript58Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript58Script_JsTimer;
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
      TScript58Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript58Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript58Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript58Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Ftranslation := Vector3(0, 0, 0);
  FDirty_translation := True;
  Fvelocity := Vector3(Random - 0.5, Random - 0.5, Random - 0.5);
  FDirty_velocity := True;
  FlushOutputs(Time);
end;

procedure TScript58Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  j: Integer;
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  for j := 0 to 2 do
  begin
    if Abs(Ftranslation.X) > 10 then
    begin
      Initialize(nil, Time);
    end
    else if Abs(Ftranslation.Y) > 10 then
    begin
      Initialize(nil, Time);
    end
    else if Abs(Ftranslation.Z) > 10 then
    begin
      Initialize(nil, Time);
    end
    else
    begin
      Fvelocity.X := Fvelocity.X + (Random * 0.2 - 0.1);
      FDirty_velocity := True;
      Fvelocity.Y := Fvelocity.Y + (Random * 0.2 - 0.1);
      FDirty_velocity := True;
      Fvelocity.Z := Fvelocity.Z + (Random * 0.2 - 0.1);
      FDirty_velocity := True;
    end;
  end;
  Animate_flowers(0.0, 0.0, Time);
  FlushOutputs(Time);
end;

procedure TScript58Script.Animate_flowers(const fraction: Single; const eventTime: Single; const Time: TX3DTime);
var
  choice: Integer;
begin
  choice := Floor(Random * 4);
  case choice of
    0:
    begin
      Fa := Fa + (Random * 0.2 - 0.1);
      FDirty_a := True;
    end;
    1:
    begin
      Fb := Fb + (Random * 0.2 - 0.1);
      FDirty_b := True;
    end;
    2:
    begin
      Fc := Fc + (Random * 2 - 1);
      FDirty_c := True;
    end;
    3:
    begin
      Fd := Fd + (Random * 2 - 1);
      FDirty_d := True;
    end;
  end;
  Ftdelta := Ftdelta + (0.5);
  FDirty_tdelta := True;
  Fpdelta := Fpdelta + (0.5);
  FDirty_pdelta := True;
  if Fa > 1 then
  begin
    Fa := 0.5;
    FDirty_a := True;
  end;
  if Fb > 1 then
  begin
    Fb := 0.5;
    FDirty_b := True;
  end;
  if Fc < 1 then
  begin
    Fc := 4;
    FDirty_c := True;
  end;
  if Fd < 1 then
  begin
    Fd := 4;
    FDirty_d := True;
  end;
  if Fc > 10 then
  begin
    Fc := 4;
    FDirty_c := True;
  end;
  if Fd > 10 then
  begin
    Fd := 4;
    FDirty_d := True;
  end;
end;

procedure TallflowersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script58_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript58List);
    Prefix := 'Script58_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript58List, Idx + 1);
    CompiledScript58List[Idx] := TScript58Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitallflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Core'] := 2;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Grouping'] := 2;
X3D0.Components['Scripting'] := 1;
X3D0.Components['Shaders'] := 1;
X3D0.Meta['title'] := 'allflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := 'Nov 13 2022';
X3D0.Meta['description'] := '3 Composed Shaders';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/allflowers.x3d';
X3D0.Meta['modified'] := 'Fri, 13 Nov 2026 21:19:45 GMT';
X3D0.Meta['generator'] := 'Sunrize X3D Editor V2.6.6, https://create3000.github.io/sunrize/';
Group14 := TGroupNode.Create;
ProtoDeclare15 := CreateEmptyPrototype('FlowerProto');
ProtoDeclare15.X3DName := 'FlowerProto';
FieldVal17 := TMFString.Create(nil, True, 'vertex', ['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TMFString.Create(nil, True, 'fragment', ['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare15.InterfaceDeclarations.Add(FieldDecl18);
Transform20 := TTransformNode.Create;
Transform20.X3DName := 'xform';
Shape21 := TShapeNode.Create;
Appearance22 := TAppearanceNode.Create;
Material23 := TMaterialNode.Create;
Material23.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material23.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance22.Material := Material23;
ComposedCubeMapTexture24 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture24.X3DName := 'texture';
ImageTexture25 := TImageTextureNode.Create;
end;

procedure InitallflowersPart1;
begin
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture24.Front := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture24.Back := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture24.Left := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture24.Right := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture24.Top := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture24.Bottom := ImageTexture30;
Appearance22.Texture := ComposedCubeMapTexture24;
ComposedShader31 := TComposedShaderNode.Create;
ComposedShader31.X3DName := 'shader';
ComposedShader31.Language := slGLSL;
FieldVal32 := TSFNode.CreateEvent(ComposedShader31, 'cube', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFVec3f.Create(ComposedShader31, False, 'chromaticDispersion', Vector3(0.98, 1, 1.033));
ComposedShader31.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.CreateEvent(ComposedShader31, 'bias', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.CreateEvent(ComposedShader31, 'scale', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.CreateEvent(ComposedShader31, 'power', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.CreateEvent(ComposedShader31, 'a', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.CreateEvent(ComposedShader31, 'b', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.CreateEvent(ComposedShader31, 'c', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.CreateEvent(ComposedShader31, 'd', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.CreateEvent(ComposedShader31, 'tdelta', True);
end;

procedure InitallflowersPart2;
begin
ComposedShader31.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.CreateEvent(ComposedShader31, 'pdelta', True);
ComposedShader31.AddCustomFieldOrEvent(FieldVal42);
ShaderPart43 := TShaderPartNode.Create;
ShaderPart43.ShaderType := stVertex;
ShaderPart43.FieldOrEvent('url', True).IsClauseNamesAdd('vertex');
ComposedShader31.FdParts.Add(ShaderPart43);
ShaderPart44 := TShaderPartNode.Create;
ShaderPart44.ShaderType := stFragment;
ShaderPart44.FieldOrEvent('url', True).IsClauseNamesAdd('fragment');
ComposedShader31.FdParts.Add(ShaderPart44);
Appearance22.FdShaders.Add(ComposedShader31);
Shape21.Appearance := Appearance22;
Sphere45 := TSphereNode.Create;
Shape21.Geometry := Sphere45;
Transform20.FdChildren.Add(Shape21);
Script46 := TScriptNode.Create;
Script46.X3DName := 'AnimateCastle';
FieldVal47 := TSFVec3f.CreateUndefined(Script46, True, 'translation');
Script46.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFInt32.Create(Script46, False, 'choice', 0);
Script46.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFInt32.Create(Script46, False, 'j', 0);
Script46.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFVec3f.CreateEvent(Script46, 'velocity', False);
Script46.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFFloat.CreateEvent(Script46, 'set_fraction', True);
Script46.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateEvent(Script46, 'a', False);
Script46.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateEvent(Script46, 'b', False);
Script46.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateEvent(Script46, 'c', False);
Script46.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFFloat.CreateEvent(Script46, 'd', False);
Script46.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFFloat.CreateEvent(Script46, 'tdelta', False);
Script46.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TSFFloat.CreateEvent(Script46, 'pdelta', False);
Script46.AddCustomFieldOrEvent(FieldVal57);
end;

procedure InitallflowersPart3;
begin
Script46.SetUrl(['castlescript:' + LineEnding +
  '' + LineEnding +
  '{ CastleScript cannot call user-defined functions, only built-ins,' + LineEnding +
  '  so everything is inlined into the two event handlers. }' + LineEnding +
  '' + LineEnding +
  'function initialize(timestamp)' + LineEnding +
  '  (' + LineEnding +
  '  translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '  velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)' + LineEnding +
  '  )' + LineEnding +
  '' + LineEnding +
  'function set_fraction(value, timestamp)' + LineEnding +
  '  (' + LineEnding +
  '  { move, bouncing back to a fresh start when out of the +-10 box }' + LineEnding +
  '  translation := translation + velocity;' + LineEnding +
  '  j := 0;' + LineEnding +
  '  while(j < 3,' + LineEnding +
  '    (' + LineEnding +
  '    if(abs(vector_get(translation, 0)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '    if(abs(vector_get(translation, 1)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '    if(abs(vector_get(translation, 2)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '      velocity := vector(' + LineEnding +
  '        vector_get(velocity, 0) + random() * 0.2 - 0.1,' + LineEnding +
  '        vector_get(velocity, 1) + random() * 0.2 - 0.1,' + LineEnding +
  '        vector_get(velocity, 2) + random() * 0.2 - 0.1))));' + LineEnding +
  '    j := j + 1' + LineEnding +
  '    )' + LineEnding +
  '  );' + LineEnding +
  '' + LineEnding +
  '  { animate the shader parameters }' + LineEnding +
  '  choice := floor(random() * 4);' + LineEnding +
  '  if(choice = 0, a := a + random() * 0.2 - 0.1,' + LineEnding +
  '  if(choice = 1, b := b + random() * 0.2 - 0.1,' + LineEnding +
  '  if(choice = 2, c := c + random() * 2 - 1,' + LineEnding +
  '                 d := d + random() * 2 - 1)));' + LineEnding +
  '  tdelta := tdelta + 0.5;' + LineEnding +
  '  pdelta := pdelta + 0.5;' + LineEnding +
  '  when(a > 1, a := 0.5);' + LineEnding +
  '  when(b > 1, b := 0.5);' + LineEnding +
  '  when(c < 1, c := 4);' + LineEnding +
  '  when(d < 1, d := 4);' + LineEnding +
  '  when(c > 10, c := 4);' + LineEnding +
  '  when(d > 10, d := 4)' + LineEnding +
  '  )']);
Transform20.FdChildren.Add(Script46);
Script58 := TScriptNode.Create;
Script58.X3DName := 'Animate';
Script58.DirectOutput := True;
FieldVal59 := TSFVec3f.CreateUndefined(Script58, True, 'translation');
Script58.AddCustomFieldOrEvent(FieldVal59);
FieldVal60 := TSFVec3f.CreateEvent(Script58, 'velocity', False);
Script58.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TSFFloat.CreateEvent(Script58, 'set_fraction', True);
Script58.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TSFFloat.CreateEvent(Script58, 'a', False);
Script58.AddCustomFieldOrEvent(FieldVal62);
FieldVal63 := TSFFloat.CreateEvent(Script58, 'b', False);
Script58.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TSFFloat.CreateEvent(Script58, 'c', False);
Script58.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TSFFloat.CreateEvent(Script58, 'd', False);
Script58.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TSFFloat.CreateEvent(Script58, 'tdelta', False);
Script58.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TSFFloat.CreateEvent(Script58, 'pdelta', False);
Script58.AddCustomFieldOrEvent(FieldVal67);
Script58.SetUrl(['compiled:' + LineEnding +
  'initialize=Script58_initialize' + LineEnding +
  'set_fraction=Script58_set_fraction']);
Transform20.FdChildren.Add(Script58);
TimeSensor68 := TTimeSensorNode.Create;
TimeSensor68.X3DName := 'TourTime';
TimeSensor68.CycleInterval := 5;
TimeSensor68.Loop := True;
Transform20.FdChildren.Add(TimeSensor68);
ProtoDeclare15.Node.FdChildren.Add(Transform20);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
SafeAddRoute(ProtoDeclare15.Node, TimeSensor68.AnyEvent('fraction_changed', False), FieldVal61);
{ ROUTE Animate.translation_changed TO xform.set_translation }
SafeAddRoute(ProtoDeclare15.Node, FieldVal59.EventOut, Transform20.AnyEvent('set_translation', False));
{ ROUTE Animate.a TO shader.a }
SafeAddRoute(ProtoDeclare15.Node, FieldVal62, FieldVal37);
{ ROUTE Animate.b TO shader.b }
SafeAddRoute(ProtoDeclare15.Node, FieldVal63, FieldVal38);
{ ROUTE Animate.c TO shader.c }
end;

procedure InitallflowersPart4;
begin
SafeAddRoute(ProtoDeclare15.Node, FieldVal64, FieldVal39);
{ ROUTE Animate.d TO shader.d }
SafeAddRoute(ProtoDeclare15.Node, FieldVal65, FieldVal40);
{ ROUTE Animate.tdelta TO shader.tdelta }
SafeAddRoute(ProtoDeclare15.Node, FieldVal66, FieldVal41);
{ ROUTE Animate.pdelta TO shader.pdelta }
SafeAddRoute(ProtoDeclare15.Node, FieldVal67, FieldVal42);
{ ROUTE TourTime.fraction_changed TO AnimateCastle.set_fraction }
SafeAddRoute(ProtoDeclare15.Node, TimeSensor68.AnyEvent('fraction_changed', False), FieldVal51);
{ ROUTE AnimateCastle.translation_changed TO xform.set_translation }
SafeAddRoute(ProtoDeclare15.Node, FieldVal47.EventOut, Transform20.AnyEvent('set_translation', False));
{ ROUTE AnimateCastle.a TO shader.a }
SafeAddRoute(ProtoDeclare15.Node, FieldVal52, FieldVal37);
{ ROUTE AnimateCastle.b TO shader.b }
SafeAddRoute(ProtoDeclare15.Node, FieldVal53, FieldVal38);
{ ROUTE AnimateCastle.c TO shader.c }
SafeAddRoute(ProtoDeclare15.Node, FieldVal54, FieldVal39);
{ ROUTE AnimateCastle.d TO shader.d }
SafeAddRoute(ProtoDeclare15.Node, FieldVal55, FieldVal40);
{ ROUTE AnimateCastle.tdelta TO shader.tdelta }
SafeAddRoute(ProtoDeclare15.Node, FieldVal56, FieldVal41);
{ ROUTE AnimateCastle.pdelta TO shader.pdelta }
SafeAddRoute(ProtoDeclare15.Node, FieldVal57, FieldVal42);
X3D0.AddPrototype(ProtoDeclare15);
NavigationInfo85 := TNavigationInfoNode.Create;
Group14.FdChildren.Add(NavigationInfo85);
Background86 := TBackgroundNode.Create;
Background86.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background86.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background86.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background86.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background86.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background86.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group14.FdChildren.Add(Background86);
Group87 := TGroupNode.Create;
ProtoInstance88 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('vertex') <> nil) then (ProtoInstance88.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('fragment') <> nil) then (ProtoInstance88.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance88Inst := nil;
if ProtoInstance88 <> nil then
  try
    ProtoInstance88Inst := ProtoInstance88.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance88);
      ProtoInstance88Inst := nil;
    end;
  end;
if ProtoInstance88Inst <> nil then Group87.FdChildren.Add(ProtoInstance88Inst);
end;

procedure InitallflowersPart5;
begin
ProtoInstance91 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('vertex') <> nil) then (ProtoInstance91.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('fragment') <> nil) then (ProtoInstance91.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance91Inst := nil;
if ProtoInstance91 <> nil then
  try
    ProtoInstance91Inst := ProtoInstance91.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance91);
      ProtoInstance91Inst := nil;
    end;
  end;
if ProtoInstance91Inst <> nil then Group87.FdChildren.Add(ProtoInstance91Inst);
ProtoInstance94 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('vertex') <> nil) then (ProtoInstance94.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if (ProtoInstance94 <> nil) and (ProtoInstance94.Field('fragment') <> nil) then (ProtoInstance94.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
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
if ProtoInstance94Inst <> nil then Group87.FdChildren.Add(ProtoInstance94Inst);
Group14.FdChildren.Add(Group87);
Group97 := TGroupNode.Create;
ProtoInstance98 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance98 <> nil) and (ProtoInstance98.Field('vertex') <> nil) then (ProtoInstance98.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if (ProtoInstance98 <> nil) and (ProtoInstance98.Field('fragment') <> nil) then (ProtoInstance98.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance98Inst := nil;
if ProtoInstance98 <> nil then
  try
    ProtoInstance98Inst := ProtoInstance98.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance98);
      ProtoInstance98Inst := nil;
    end;
  end;
if ProtoInstance98Inst <> nil then Group97.FdChildren.Add(ProtoInstance98Inst);
ProtoInstance101 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance101 <> nil) and (ProtoInstance101.Field('vertex') <> nil) then (ProtoInstance101.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if (ProtoInstance101 <> nil) and (ProtoInstance101.Field('fragment') <> nil) then (ProtoInstance101.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance101Inst := nil;
if ProtoInstance101 <> nil then
  try
    ProtoInstance101Inst := ProtoInstance101.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance101);
      ProtoInstance101Inst := nil;
    end;
  end;
if ProtoInstance101Inst <> nil then Group97.FdChildren.Add(ProtoInstance101Inst);
ProtoInstance104 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance104 <> nil) and (ProtoInstance104.Field('vertex') <> nil) then (ProtoInstance104.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if (ProtoInstance104 <> nil) and (ProtoInstance104.Field('fragment') <> nil) then (ProtoInstance104.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance104Inst := nil;
if ProtoInstance104 <> nil then
  try
    ProtoInstance104Inst := ProtoInstance104.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance104);
      ProtoInstance104Inst := nil;
    end;
  end;
if ProtoInstance104Inst <> nil then Group97.FdChildren.Add(ProtoInstance104Inst);
Group14.FdChildren.Add(Group97);
Group107 := TGroupNode.Create;
ProtoInstance108 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance108 <> nil) and (ProtoInstance108.Field('vertex') <> nil) then (ProtoInstance108.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if (ProtoInstance108 <> nil) and (ProtoInstance108.Field('fragment') <> nil) then (ProtoInstance108.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance108Inst := nil;
if ProtoInstance108 <> nil then
  try
    ProtoInstance108Inst := ProtoInstance108.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance108);
      ProtoInstance108Inst := nil;
    end;
  end;
if ProtoInstance108Inst <> nil then Group107.FdChildren.Add(ProtoInstance108Inst);
ProtoInstance111 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance111 <> nil) and (ProtoInstance111.Field('vertex') <> nil) then (ProtoInstance111.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if (ProtoInstance111 <> nil) and (ProtoInstance111.Field('fragment') <> nil) then (ProtoInstance111.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance111Inst := nil;
if ProtoInstance111 <> nil then
  try
    ProtoInstance111Inst := ProtoInstance111.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance111);
      ProtoInstance111Inst := nil;
    end;
  end;
if ProtoInstance111Inst <> nil then Group107.FdChildren.Add(ProtoInstance111Inst);
ProtoInstance114 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
end;

procedure InitallflowersPart6;
begin
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('vertex') <> nil) then (ProtoInstance114.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('fragment') <> nil) then (ProtoInstance114.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance114Inst := nil;
if ProtoInstance114 <> nil then
  try
    ProtoInstance114Inst := ProtoInstance114.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance114);
      ProtoInstance114Inst := nil;
    end;
  end;
if ProtoInstance114Inst <> nil then Group107.FdChildren.Add(ProtoInstance114Inst);
Group14.FdChildren.Add(Group107);
Group117 := TGroupNode.Create;
ProtoInstance118 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance118 <> nil) and (ProtoInstance118.Field('vertex') <> nil) then (ProtoInstance118.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if (ProtoInstance118 <> nil) and (ProtoInstance118.Field('fragment') <> nil) then (ProtoInstance118.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance118Inst := nil;
if ProtoInstance118 <> nil then
  try
    ProtoInstance118Inst := ProtoInstance118.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance118);
      ProtoInstance118Inst := nil;
    end;
  end;
if ProtoInstance118Inst <> nil then Group117.FdChildren.Add(ProtoInstance118Inst);
ProtoInstance121 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance121 <> nil) and (ProtoInstance121.Field('vertex') <> nil) then (ProtoInstance121.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if (ProtoInstance121 <> nil) and (ProtoInstance121.Field('fragment') <> nil) then (ProtoInstance121.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance121Inst := nil;
if ProtoInstance121 <> nil then
  try
    ProtoInstance121Inst := ProtoInstance121.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance121);
      ProtoInstance121Inst := nil;
    end;
  end;
if ProtoInstance121Inst <> nil then Group117.FdChildren.Add(ProtoInstance121Inst);
ProtoInstance124 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance124 <> nil) and (ProtoInstance124.Field('vertex') <> nil) then (ProtoInstance124.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if (ProtoInstance124 <> nil) and (ProtoInstance124.Field('fragment') <> nil) then (ProtoInstance124.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance124Inst := nil;
if ProtoInstance124 <> nil then
  try
    ProtoInstance124Inst := ProtoInstance124.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance124);
      ProtoInstance124Inst := nil;
    end;
  end;
if ProtoInstance124Inst <> nil then Group117.FdChildren.Add(ProtoInstance124Inst);
Group14.FdChildren.Add(Group117);
Group127 := TGroupNode.Create;
ProtoInstance128 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance128 <> nil) and (ProtoInstance128.Field('vertex') <> nil) then (ProtoInstance128.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if (ProtoInstance128 <> nil) and (ProtoInstance128.Field('fragment') <> nil) then (ProtoInstance128.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance128Inst := nil;
if ProtoInstance128 <> nil then
  try
    ProtoInstance128Inst := ProtoInstance128.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance128);
      ProtoInstance128Inst := nil;
    end;
  end;
if ProtoInstance128Inst <> nil then Group127.FdChildren.Add(ProtoInstance128Inst);
ProtoInstance131 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance131 <> nil) and (ProtoInstance131.Field('vertex') <> nil) then (ProtoInstance131.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if (ProtoInstance131 <> nil) and (ProtoInstance131.Field('fragment') <> nil) then (ProtoInstance131.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance131Inst := nil;
if ProtoInstance131 <> nil then
  try
    ProtoInstance131Inst := ProtoInstance131.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance131);
      ProtoInstance131Inst := nil;
    end;
  end;
if ProtoInstance131Inst <> nil then Group127.FdChildren.Add(ProtoInstance131Inst);
ProtoInstance134 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
if (ProtoInstance134 <> nil) and (ProtoInstance134.Field('vertex') <> nil) then (ProtoInstance134.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if (ProtoInstance134 <> nil) and (ProtoInstance134.Field('fragment') <> nil) then (ProtoInstance134.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance134Inst := nil;
if ProtoInstance134 <> nil then
  try
    ProtoInstance134Inst := ProtoInstance134.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance134);
      ProtoInstance134Inst := nil;
    end;
  end;
if ProtoInstance134Inst <> nil then Group127.FdChildren.Add(ProtoInstance134Inst);
Group14.FdChildren.Add(Group127);
X3D0.AddChildren([Group14]);
end;

function Createallflowers: TX3DRootNode;
var
  Binder: TallflowersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript58List) do
    FreeAndNil(CompiledScript58List[_i]);
  SetLength(CompiledScript58List, 0);
  InitallflowersPart0;
  InitallflowersPart1;
  InitallflowersPart2;
  InitallflowersPart3;
  InitallflowersPart4;
  InitallflowersPart5;
  InitallflowersPart6;
  Binder := TallflowersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterallflowersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript58List) do
  begin
    CompiledScript58List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript58List[_i].Initialized) then
      CompiledScript58List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachallflowersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript58List) do
  begin
    CompiledScript58List[_i].Detach;
    FreeAndNil(CompiledScript58List[_i]);
  end;
  SetLength(CompiledScript58List, 0);
end;

procedure UpdateallflowersScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript58List) do
    CompiledScript58List[_i].Update(SecondsPassed);
end;

function HandleKeyallflowersScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript58List) > 0 do
  begin
    FreeAndNil(CompiledScript58List[High(CompiledScript58List)]);
    SetLength(CompiledScript58List, Length(CompiledScript58List) - 1);
  end;
end.
