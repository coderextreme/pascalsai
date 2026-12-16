unit noweb3d;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createnoweb3d: TX3DRootNode;
procedure Registernoweb3dScripts(const Scene: TCastleSceneCore);
procedure Detachnoweb3dScripts;
procedure Updatenoweb3dScripts(const SecondsPassed: Single);
function HandleKeynoweb3dScripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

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
  TScript44Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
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
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AEvent_velocity: TX3DEvent = nil; const AEvent_a: TX3DEvent = nil; const AEvent_b: TX3DEvent = nil; const AEvent_c: TX3DEvent = nil; const AEvent_d: TX3DEvent = nil; const AEvent_tdelta: TX3DEvent = nil; const AEvent_pdelta: TX3DEvent = nil);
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
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
    procedure Animate_flowers(const fraction: Single; const eventTime: Single; const Time: TX3DTime);
  end;

  Tnoweb3dScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group12: TGroupNode;
  ProtoDeclare13: TX3DPrototype;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TMFString;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TMFString;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  ComposedCubeMapTexture22: TComposedCubeMapTextureNode;
  ImageTexture23: TImageTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ComposedShader29: TComposedShaderNode;
  ShaderPart30: TShaderPartNode;
  ShaderPart31: TShaderPartNode;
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
  Sphere43: TSphereNode;
  Script44: TScriptNode;
  FieldVal45: TSFVec3f;
  FieldVal46: TX3DEvent;
  FieldVal47: TX3DEvent;
  FieldVal48: TX3DEvent;
  FieldVal49: TX3DEvent;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  CompiledScript44List: array of TScript44Script;
  TimeSensor54: TTimeSensorNode;
  NavigationInfo63: TNavigationInfoNode;
  Background64: TBackgroundNode;
  Group65: TGroupNode;
  ProtoInstance66: TX3DPrototypeNode;
  ProtoInstance66Inst: TX3DNode;
  ProtoInstance69: TX3DPrototypeNode;
  ProtoInstance69Inst: TX3DNode;
  ProtoInstance72: TX3DPrototypeNode;
  ProtoInstance72Inst: TX3DNode;
  Group75: TGroupNode;
  ProtoInstance76: TX3DPrototypeNode;
  ProtoInstance76Inst: TX3DNode;
  ProtoInstance79: TX3DPrototypeNode;
  ProtoInstance79Inst: TX3DNode;
  ProtoInstance82: TX3DPrototypeNode;
  ProtoInstance82Inst: TX3DNode;
  Group85: TGroupNode;
  ProtoInstance86: TX3DPrototypeNode;
  ProtoInstance86Inst: TX3DNode;
  ProtoInstance89: TX3DPrototypeNode;
  ProtoInstance89Inst: TX3DNode;
  ProtoInstance92: TX3DPrototypeNode;
  ProtoInstance92Inst: TX3DNode;
  Group95: TGroupNode;
  ProtoInstance96: TX3DPrototypeNode;
  ProtoInstance96Inst: TX3DNode;
  ProtoInstance99: TX3DPrototypeNode;
  ProtoInstance99Inst: TX3DNode;
  ProtoInstance102: TX3DPrototypeNode;
  ProtoInstance102Inst: TX3DNode;
  Group105: TGroupNode;
  ProtoInstance106: TX3DPrototypeNode;
  ProtoInstance106Inst: TX3DNode;
  ProtoInstance109: TX3DPrototypeNode;
  ProtoInstance109Inst: TX3DNode;
  ProtoInstance112: TX3DPrototypeNode;
  ProtoInstance112Inst: TX3DNode;

constructor TScript44Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f = nil; const AEvent_velocity: TX3DEvent = nil; const AEvent_a: TX3DEvent = nil; const AEvent_b: TX3DEvent = nil; const AEvent_c: TX3DEvent = nil; const AEvent_d: TX3DEvent = nil; const AEvent_tdelta: TX3DEvent = nil; const AEvent_pdelta: TX3DEvent = nil);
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

class function TScript44Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript44Script;
begin
  Result := TScript44Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.AnyEvent('velocity'), AScriptNode.AnyEvent('a'), AScriptNode.AnyEvent('b'), AScriptNode.AnyEvent('c'), AScriptNode.AnyEvent('d'), AScriptNode.AnyEvent('tdelta'), AScriptNode.AnyEvent('pdelta'));
  Result.FScriptNode := AScriptNode;
end;

destructor TScript44Script.Destroy;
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

procedure TScript44Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript44Script.FlushOutputs(const Time: TX3DTime);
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
procedure TScript44Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript44Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Ftranslation := Vector3(0, 0, 0);
  FDirty_translation := True;
  Fvelocity := Vector3(Random - 0.5, Random - 0.5, Random - 0.5);
  FDirty_velocity := True;
  FlushOutputs(Time);
end;

procedure TScript44Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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

procedure TScript44Script.Animate_flowers(const fraction: Single; const eventTime: Single; const Time: TX3DTime);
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

procedure Tnoweb3dScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script44_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript44List);
    Prefix := 'Script44_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript44List, Idx + 1);
    CompiledScript44List[Idx] := TScript44Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initnoweb3dPart0;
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
Group12 := TGroupNode.Create;
ProtoDeclare13 := CreateEmptyPrototype('FlowerProto');
ProtoDeclare13.X3DName := 'FlowerProto';
FieldVal15 := TMFString.Create(nil, True, 'vertex', ['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare13.InterfaceDeclarations.Add(FieldDecl15);
FieldVal16 := TMFString.Create(nil, True, 'fragment', ['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare13.InterfaceDeclarations.Add(FieldDecl16);
Transform18 := TTransformNode.Create;
Transform18.X3DName := 'transform';
Shape19 := TShapeNode.Create;
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material21.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance20.Material := Material21;
ComposedCubeMapTexture22 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture22.X3DName := 'texture';
ImageTexture23 := TImageTextureNode.Create;
ImageTexture23.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture22.Front := ImageTexture23;
end;

procedure Initnoweb3dPart1;
begin
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture22.Back := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture22.Left := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture22.Right := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture22.Top := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture22.Bottom := ImageTexture28;
Appearance20.Texture := ComposedCubeMapTexture22;
ComposedShader29 := TComposedShaderNode.Create;
ComposedShader29.X3DName := 'shader';
ComposedShader29.Language := slGLSL;
ShaderPart30 := TShaderPartNode.Create;
ShaderPart30.FieldOrEvent('url', True).IsClauseNamesAdd('vertex');
ComposedShader29.FdParts.Add(ShaderPart30);
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.ShaderType := stFragment;
ShaderPart31.FieldOrEvent('url', True).IsClauseNamesAdd('fragment');
ComposedShader29.FdParts.Add(ShaderPart31);
FieldVal32 := TSFNode.CreateEvent(ComposedShader29, 'cube', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFVec3f.Create(ComposedShader29, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader29.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.CreateEvent(ComposedShader29, 'bias', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.CreateEvent(ComposedShader29, 'scale', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.CreateEvent(ComposedShader29, 'power', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.CreateEvent(ComposedShader29, 'a', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.CreateEvent(ComposedShader29, 'b', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal38);
end;

procedure Initnoweb3dPart2;
begin
FieldVal39 := TSFFloat.CreateEvent(ComposedShader29, 'c', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.CreateEvent(ComposedShader29, 'd', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.CreateEvent(ComposedShader29, 'tdelta', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.CreateEvent(ComposedShader29, 'pdelta', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal42);
Appearance20.FdShaders.Add(ComposedShader29);
Shape19.Appearance := Appearance20;
Sphere43 := TSphereNode.Create;
Shape19.Geometry := Sphere43;
Transform18.FdChildren.Add(Shape19);
Script44 := TScriptNode.Create;
Script44.X3DName := 'Animate';
Script44.DirectOutput := True;
FieldVal45 := TSFVec3f.CreateUndefined(Script44, True, 'translation');
Script44.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFVec3f.CreateEvent(Script44, 'velocity', False);
Script44.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFFloat.CreateEvent(Script44, 'set_fraction', True);
Script44.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFFloat.CreateEvent(Script44, 'a', False);
Script44.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFFloat.CreateEvent(Script44, 'b', False);
Script44.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.CreateEvent(Script44, 'c', False);
Script44.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFFloat.CreateEvent(Script44, 'd', False);
Script44.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateEvent(Script44, 'tdelta', False);
Script44.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateEvent(Script44, 'pdelta', False);
Script44.AddCustomFieldOrEvent(FieldVal53);
Script44.SetUrl(['compiled:' + LineEnding +
  'initialize=Script44_initialize' + LineEnding +
  'set_fraction=Script44_set_fraction']);
Transform18.FdChildren.Add(Script44);
TimeSensor54 := TTimeSensorNode.Create;
TimeSensor54.X3DName := 'TourTime';
TimeSensor54.CycleInterval := 5;
TimeSensor54.Loop := True;
end;

procedure Initnoweb3dPart3;
begin
Transform18.FdChildren.Add(TimeSensor54);
ProtoDeclare13.Node.FdChildren.Add(Transform18);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
ProtoDeclare13.Node.AddRoute(TimeSensor54.AnyEvent('fraction_changed', True), FieldVal47);
{ ROUTE Animate.translation_changed TO transform.set_translation }
ProtoDeclare13.Node.AddRoute(FieldVal45.EventOut, Transform18.FdTranslation.EventIn);
{ ROUTE Animate.a TO shader.a }
ProtoDeclare13.Node.AddRoute(FieldVal48, FieldVal37);
{ ROUTE Animate.b TO shader.b }
ProtoDeclare13.Node.AddRoute(FieldVal49, FieldVal38);
{ ROUTE Animate.c TO shader.c }
ProtoDeclare13.Node.AddRoute(FieldVal50, FieldVal39);
{ ROUTE Animate.d TO shader.d }
ProtoDeclare13.Node.AddRoute(FieldVal51, FieldVal40);
{ ROUTE Animate.tdelta TO shader.tdelta }
ProtoDeclare13.Node.AddRoute(FieldVal52, FieldVal41);
{ ROUTE Animate.pdelta TO shader.pdelta }
ProtoDeclare13.Node.AddRoute(FieldVal53, FieldVal42);
X3D0.AddPrototype(ProtoDeclare13);
NavigationInfo63 := TNavigationInfoNode.Create;
Group12.FdChildren.Add(NavigationInfo63);
Background64 := TBackgroundNode.Create;
Background64.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background64.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background64.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background64.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background64.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background64.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group12.FdChildren.Add(Background64);
Group65 := TGroupNode.Create;
ProtoInstance66 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance66.Field('vertex') <> nil then (ProtoInstance66.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance66.Field('fragment') <> nil then (ProtoInstance66.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance66Inst := ProtoInstance66.Instantiate;
Group65.FdChildren.Add(ProtoInstance66Inst);
ProtoInstance69 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance69.Field('vertex') <> nil then (ProtoInstance69.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance69.Field('fragment') <> nil then (ProtoInstance69.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance69Inst := ProtoInstance69.Instantiate;
Group65.FdChildren.Add(ProtoInstance69Inst);
end;

procedure Initnoweb3dPart4;
begin
ProtoInstance72 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance72.Field('vertex') <> nil then (ProtoInstance72.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance72.Field('fragment') <> nil then (ProtoInstance72.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance72Inst := ProtoInstance72.Instantiate;
Group65.FdChildren.Add(ProtoInstance72Inst);
Group12.FdChildren.Add(Group65);
Group75 := TGroupNode.Create;
ProtoInstance76 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance76.Field('vertex') <> nil then (ProtoInstance76.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance76.Field('fragment') <> nil then (ProtoInstance76.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance76Inst := ProtoInstance76.Instantiate;
Group75.FdChildren.Add(ProtoInstance76Inst);
ProtoInstance79 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance79.Field('vertex') <> nil then (ProtoInstance79.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance79.Field('fragment') <> nil then (ProtoInstance79.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance79Inst := ProtoInstance79.Instantiate;
Group75.FdChildren.Add(ProtoInstance79Inst);
ProtoInstance82 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance82.Field('vertex') <> nil then (ProtoInstance82.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance82.Field('fragment') <> nil then (ProtoInstance82.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance82Inst := ProtoInstance82.Instantiate;
Group75.FdChildren.Add(ProtoInstance82Inst);
Group12.FdChildren.Add(Group75);
Group85 := TGroupNode.Create;
ProtoInstance86 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance86.Field('vertex') <> nil then (ProtoInstance86.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance86.Field('fragment') <> nil then (ProtoInstance86.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance86Inst := ProtoInstance86.Instantiate;
Group85.FdChildren.Add(ProtoInstance86Inst);
ProtoInstance89 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance89.Field('vertex') <> nil then (ProtoInstance89.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance89.Field('fragment') <> nil then (ProtoInstance89.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance89Inst := ProtoInstance89.Instantiate;
Group85.FdChildren.Add(ProtoInstance89Inst);
ProtoInstance92 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance92.Field('vertex') <> nil then (ProtoInstance92.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance92.Field('fragment') <> nil then (ProtoInstance92.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance92Inst := ProtoInstance92.Instantiate;
Group85.FdChildren.Add(ProtoInstance92Inst);
Group12.FdChildren.Add(Group85);
end;

procedure Initnoweb3dPart5;
begin
Group95 := TGroupNode.Create;
ProtoInstance96 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance96.Field('vertex') <> nil then (ProtoInstance96.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance96.Field('fragment') <> nil then (ProtoInstance96.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance96Inst := ProtoInstance96.Instantiate;
Group95.FdChildren.Add(ProtoInstance96Inst);
ProtoInstance99 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance99.Field('vertex') <> nil then (ProtoInstance99.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance99.Field('fragment') <> nil then (ProtoInstance99.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance99Inst := ProtoInstance99.Instantiate;
Group95.FdChildren.Add(ProtoInstance99Inst);
ProtoInstance102 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance102.Field('vertex') <> nil then (ProtoInstance102.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance102.Field('fragment') <> nil then (ProtoInstance102.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance102Inst := ProtoInstance102.Instantiate;
Group95.FdChildren.Add(ProtoInstance102Inst);
Group12.FdChildren.Add(Group95);
Group105 := TGroupNode.Create;
ProtoInstance106 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance106.Field('vertex') <> nil then (ProtoInstance106.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance106.Field('fragment') <> nil then (ProtoInstance106.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance106Inst := ProtoInstance106.Instantiate;
Group105.FdChildren.Add(ProtoInstance106Inst);
ProtoInstance109 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance109.Field('vertex') <> nil then (ProtoInstance109.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance109.Field('fragment') <> nil then (ProtoInstance109.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance109Inst := ProtoInstance109.Instantiate;
Group105.FdChildren.Add(ProtoInstance109Inst);
ProtoInstance112 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance112.Field('vertex') <> nil then (ProtoInstance112.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance112.Field('fragment') <> nil then (ProtoInstance112.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance112Inst := ProtoInstance112.Instantiate;
Group105.FdChildren.Add(ProtoInstance112Inst);
Group12.FdChildren.Add(Group105);
X3D0.AddChildren([Group12]);
end;

function Createnoweb3d: TX3DRootNode;
var
  Binder: Tnoweb3dScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript44List) do
    FreeAndNil(CompiledScript44List[_i]);
  SetLength(CompiledScript44List, 0);
  Initnoweb3dPart0;
  Initnoweb3dPart1;
  Initnoweb3dPart2;
  Initnoweb3dPart3;
  Initnoweb3dPart4;
  Initnoweb3dPart5;
  Binder := Tnoweb3dScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registernoweb3dScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript44List) do
  begin
    CompiledScript44List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript44List[_i].Initialized) then
      CompiledScript44List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachnoweb3dScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript44List) do
  begin
    CompiledScript44List[_i].Detach;
    FreeAndNil(CompiledScript44List[_i]);
  end;
  SetLength(CompiledScript44List, 0);
end;

procedure Updatenoweb3dScripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript44List) do
    CompiledScript44List[_i].Update(SecondsPassed);
end;

function HandleKeynoweb3dScripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript44List) > 0 do
  begin
    FreeAndNil(CompiledScript44List[High(CompiledScript44List)]);
    SetLength(CompiledScript44List, Length(CompiledScript44List) - 1);
  end;
end.
