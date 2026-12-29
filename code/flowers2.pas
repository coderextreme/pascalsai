unit flowers2;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createflowers2: TX3DRootNode;
procedure Registerflowers2Scripts(const Scene: TCastleSceneCore);
procedure Detachflowers2Scripts;
procedure Updateflowers2Scripts(const SecondsPassed: Single);
function HandleKeyflowers2Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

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
  TScript32Script_JsTimerKind = (TScript32Script_tkSayLater, TScript32Script_tkDelayedBeep, TScript32Script_tkGeneric);
  TScript32Script_JsTimer = record
    Id: Integer;
    Kind: TScript32Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript32Script_JsTimerArray = array of TScript32Script_JsTimer;
  TScript32Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript32Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript32Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript32Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript32Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript32Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript32Script_MFVec3Array = array of TVector3;
  TScript32Script_MFInt32Array = array of Int32;
  TScript32Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fcoordinates: TScript32Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FFlushing_coordinates: Boolean;
    FcoordIndexes: TScript32Script_MFInt32Array;
    FField_coordIndexes: TMFInt32;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    FFlushing_coordIndexes: Boolean;
    Fe: Single;
    FField_e: TSFFloat;
    FBack_e: TSFFloat;
    FDirty_e: Boolean;
    FFlushing_e: Boolean;
    Ff: Single;
    FField_f: TSFFloat;
    FBack_f: TSFFloat;
    FDirty_f: Boolean;
    FFlushing_f: Boolean;
    Fg: Single;
    FField_g: TSFFloat;
    FBack_g: TSFFloat;
    FDirty_g: Boolean;
    FFlushing_g: Boolean;
    Fh: Single;
    FField_h: TSFFloat;
    FBack_h: TSFFloat;
    FDirty_h: Boolean;
    FFlushing_h: Boolean;
    Fresolution: Int32;
    FField_resolution: TSFInt32;
    FBack_resolution: TSFInt32;
    FDirty_resolution: Boolean;
    FFlushing_resolution: Boolean;
    FMasterGain: Single;
    FTimers: TScript32Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript32Script_JsBeepEvent;
    FOnSpeak: TScript32Script_JsSpeechEvent;
    FOnStopSpeech: TScript32Script_JsStopSpeechEvent;
    FOnSaveText: TScript32Script_JsSaveTextEvent;
    FOnApplyImport: TScript32Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript32Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AField_coordIndexes: TMFInt32 = nil; const AField_e: TSFFloat = nil; const AField_f: TSFFloat = nil; const AField_g: TSFFloat = nil; const AField_h: TSFFloat = nil; const AField_resolution: TSFInt32 = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript32Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript32Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript32Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript32Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript32Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript32Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure GenerateCoordinates(const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tflowers2ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group11: TGroupNode;
  NavigationInfo12: TNavigationInfoNode;
  Viewpoint13: TViewpointNode;
  Group14: TGroupNode;
  DirectionalLight15: TDirectionalLightNode;
  ProtoDeclare16: TX3DPrototype;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFVec3f;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFColor;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFColor;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFFloat;
  Group23: TGroupNode;
  TimeSensor24: TTimeSensorNode;
  OrientationInterpolator25: TOrientationInterpolatorNode;
  Transform26: TTransformNode;
  Shape27: TShapeNode;
  Appearance28: TAppearanceNode;
  Material29: TMaterialNode;
  IndexedFaceSet30: TIndexedFaceSetNode;
  Coordinate31: TCoordinateNode;
  Script32: TScriptNode;
  FieldVal33: TX3DEvent;
  FieldVal34: TMFVec3f;
  FieldVal35: TMFInt32;
  FieldVal36: TSFFloat;
  FieldVal37: TSFFloat;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFInt32;
  CompiledScript32List: array of TScript32Script;
  ProtoInstance46: TX3DPrototypeNode;
  ProtoInstance46Inst: TX3DNode;
  ProtoInstance51: TX3DPrototypeNode;
  ProtoInstance51Inst: TX3DNode;

constructor TScript32Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f = nil; const AField_coordIndexes: TMFInt32 = nil; const AField_e: TSFFloat = nil; const AField_f: TSFFloat = nil; const AField_g: TSFFloat = nil; const AField_h: TSFFloat = nil; const AField_resolution: TSFInt32 = nil);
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
  FField_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  FFlushing_coordIndexes := False;
  Fe := 0.0;
  FField_e := nil;
  FBack_e := TSFFloat.Create(nil, False, 'e', 0.0);
  FDirty_e := False;
  FFlushing_e := False;
  Ff := 0.0;
  FField_f := nil;
  FBack_f := TSFFloat.Create(nil, False, 'f', 0.0);
  FDirty_f := False;
  FFlushing_f := False;
  Fg := 0.0;
  FField_g := nil;
  FBack_g := TSFFloat.Create(nil, False, 'g', 0.0);
  FDirty_g := False;
  FFlushing_g := False;
  Fh := 0.0;
  FField_h := nil;
  FBack_h := TSFFloat.Create(nil, False, 'h', 0.0);
  FDirty_h := False;
  FFlushing_h := False;
  Fresolution := 0;
  FField_resolution := nil;
  FBack_resolution := TSFInt32.Create(nil, False, 'resolution', 0);
  FDirty_resolution := False;
  FFlushing_resolution := False;
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
  FField_coordIndexes := AField_coordIndexes;
  if AField_coordIndexes <> nil then
  begin
    SetLength(FcoordIndexes, AField_coordIndexes.Items.Count);
    for _i := 0 to AField_coordIndexes.Items.Count - 1 do
      FcoordIndexes[_i] := AField_coordIndexes.Items[_i];
  end;
  FField_e := AField_e;
  if AField_e <> nil then Fe := AField_e.Value;
  FField_f := AField_f;
  if AField_f <> nil then Ff := AField_f.Value;
  FField_g := AField_g;
  if AField_g <> nil then Fg := AField_g.Value;
  FField_h := AField_h;
  if AField_h <> nil then Fh := AField_h.Value;
  FField_resolution := AField_resolution;
  if AField_resolution <> nil then Fresolution := AField_resolution.Value;
end;

class function TScript32Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript32Script;
begin
  Result := TScript32Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.FieldOrEvent('coordIndexes') as TMFInt32, AScriptNode.FieldOrEvent('e') as TSFFloat, AScriptNode.FieldOrEvent('f') as TSFFloat, AScriptNode.FieldOrEvent('g') as TSFFloat, AScriptNode.FieldOrEvent('h') as TSFFloat, AScriptNode.FieldOrEvent('resolution') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript32Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_e);
  FreeAndNil(FBack_f);
  FreeAndNil(FBack_g);
  FreeAndNil(FBack_h);
  FreeAndNil(FBack_resolution);
    SetLength(FTimers, 0);
    {$ifdef MSWINDOWS}
    FSapiVoice := Unassigned;
    {$endif}
  inherited Destroy;
end;

procedure TScript32Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript32Script.FlushOutputs(const Time: TX3DTime);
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
    if FField_coordIndexes <> nil then
    begin
      FField_coordIndexes.Items.Clear;
      FBack_coordIndexes.Items.Clear;
      for _i := 0 to High(FcoordIndexes) do
      begin
        FField_coordIndexes.Items.Add(FcoordIndexes[_i]);
        FBack_coordIndexes.Items.Add(FcoordIndexes[_i]);
      end;
      FFlushing_coordIndexes := True;
      try
        if (FField_coordIndexes.ParentNode is TX3DNode) and (TX3DNode(FField_coordIndexes.ParentNode).Scene <> nil) then
          FField_coordIndexes.EventOut.Send(FBack_coordIndexes, TX3DNode(FField_coordIndexes.ParentNode).Scene.NextEventTime)
        else
          FField_coordIndexes.EventOut.Send(FBack_coordIndexes, Time);
      finally
        FFlushing_coordIndexes := False;
      end;
    end;
  end;
  if FDirty_e then
  begin
    FDirty_e := False;
    if FField_e <> nil then
    begin
      FField_e.Value := Fe;
      FBack_e.Value := Fe;
      FFlushing_e := True;
      try
        if (FField_e.ParentNode is TX3DNode) and (TX3DNode(FField_e.ParentNode).Scene <> nil) then
          FField_e.EventOut.Send(FBack_e, TX3DNode(FField_e.ParentNode).Scene.NextEventTime)
        else
          FField_e.EventOut.Send(FBack_e, Time);
      finally
        FFlushing_e := False;
      end;
    end;
  end;
  if FDirty_f then
  begin
    FDirty_f := False;
    if FField_f <> nil then
    begin
      FField_f.Value := Ff;
      FBack_f.Value := Ff;
      FFlushing_f := True;
      try
        if (FField_f.ParentNode is TX3DNode) and (TX3DNode(FField_f.ParentNode).Scene <> nil) then
          FField_f.EventOut.Send(FBack_f, TX3DNode(FField_f.ParentNode).Scene.NextEventTime)
        else
          FField_f.EventOut.Send(FBack_f, Time);
      finally
        FFlushing_f := False;
      end;
    end;
  end;
  if FDirty_g then
  begin
    FDirty_g := False;
    if FField_g <> nil then
    begin
      FField_g.Value := Fg;
      FBack_g.Value := Fg;
      FFlushing_g := True;
      try
        if (FField_g.ParentNode is TX3DNode) and (TX3DNode(FField_g.ParentNode).Scene <> nil) then
          FField_g.EventOut.Send(FBack_g, TX3DNode(FField_g.ParentNode).Scene.NextEventTime)
        else
          FField_g.EventOut.Send(FBack_g, Time);
      finally
        FFlushing_g := False;
      end;
    end;
  end;
  if FDirty_h then
  begin
    FDirty_h := False;
    if FField_h <> nil then
    begin
      FField_h.Value := Fh;
      FBack_h.Value := Fh;
      FFlushing_h := True;
      try
        if (FField_h.ParentNode is TX3DNode) and (TX3DNode(FField_h.ParentNode).Scene <> nil) then
          FField_h.EventOut.Send(FBack_h, TX3DNode(FField_h.ParentNode).Scene.NextEventTime)
        else
          FField_h.EventOut.Send(FBack_h, Time);
      finally
        FFlushing_h := False;
      end;
    end;
  end;
  if FDirty_resolution then
  begin
    FDirty_resolution := False;
    if FField_resolution <> nil then
    begin
      FField_resolution.Value := Fresolution;
      FBack_resolution.Value := Fresolution;
      FFlushing_resolution := True;
      try
        if (FField_resolution.ParentNode is TX3DNode) and (TX3DNode(FField_resolution.ParentNode).Scene <> nil) then
          FField_resolution.EventOut.Send(FBack_resolution, TX3DNode(FField_resolution.ParentNode).Scene.NextEventTime)
        else
          FField_resolution.EventOut.Send(FBack_resolution, Time);
      finally
        FFlushing_resolution := False;
      end;
    end;
  end;
end;

function TScript32Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript32Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript32Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript32Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript32Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript32Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript32Script.JsSpeechCancel;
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

function TScript32Script.JsSetTimeout(const AKind: TScript32Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript32Script.JsClearTimeout(const AId: Integer);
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

function TScript32Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript32Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript32Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript32Script.Consume(const E: String);
begin
end;

procedure TScript32Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript32Script_JsTimer;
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
      TScript32Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript32Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript32Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript32Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  arrIndex: Integer;
  i: Integer;
  j: Integer;
begin
  FScriptInitialized := True;
  GenerateCoordinates(Time);
  arrIndex := 0;
  for i := 0 to (Fresolution - 1) - 1 do
  begin
    for j := 0 to (Fresolution - 1) - 1 do
    begin
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := i * Fresolution + j;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := i * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := (i + 1) * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := (i + 1) * Fresolution + j;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (System.Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (System.Trunc(arrIndex)) + 1);
      FcoordIndexes[System.Trunc(arrIndex)] := -1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
    end;
  end;
  FlushOutputs(Time);
end;

procedure TScript32Script.GenerateCoordinates(const Time: TX3DTime);
var
  theta: Single;
  phi: Single;
  delta: Single;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
  rho: Single;
begin
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (Fresolution - 1);
  arrIndex := 0;
  for i := 0 to (Fresolution) - 1 do
  begin
    for j := 0 to (Fresolution) - 1 do
    begin
      rho := Fe + Ff * Cos(Fg * theta) * Cos(Fh * phi);
      if (System.Trunc(arrIndex)) >= Length(Fcoordinates) then SetLength(Fcoordinates, (System.Trunc(arrIndex)) + 1);
      Fcoordinates[System.Trunc(arrIndex)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      arrIndex := arrIndex + 1;
      FDirty_coordinates := True;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
end;

procedure TScript32Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  choice: Integer;
begin
  choice := Floor(Random * 4);
  case choice of
    0:
    begin
      Fe := Fe + (Floor(Random * 2) * 2 - 1);
      FDirty_e := True;
    end;
    1:
    begin
      Ff := Ff + (Floor(Random * 2) * 2 - 1);
      FDirty_f := True;
    end;
    2:
    begin
      Fg := Fg + (Floor(Random * 2) * 2 - 1);
      FDirty_g := True;
    end;
    3:
    begin
      Fh := Fh + (Floor(Random * 2) * 2 - 1);
      FDirty_h := True;
    end;
  end;
  if Fe < 1 then
  begin
    Ff := 10;
    FDirty_f := True;
  end;
  if Ff < 1 then
  begin
    Ff := 10;
    FDirty_f := True;
  end;
  if Fg < 1 then
  begin
    Fg := 4;
    FDirty_g := True;
  end;
  if Fh < 1 then
  begin
    Fh := 4;
    FDirty_h := True;
  end;
  GenerateCoordinates(Time);
  FlushOutputs(Time);
end;

procedure Tflowers2ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script32_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript32List);
    Prefix := 'Script32_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript32List, Idx + 1);
    CompiledScript32List[Idx] := TScript32Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initflowers2Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Scripting'] := 1;
X3D0.Meta['title'] := 'flowers2.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := '23 January 2005';
X3D0.Meta['modified'] := '9 November 2024';
X3D0.Meta['description'] := '2 random mathematical roses in spherical dimensions. rho = a + b * cos(c * theta) * cos(d * phi)';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/flowers2.x3d';
X3D0.Meta['generator'] := 'manually written';
X3D0.Meta['license'] := 'https://www.web3d.org/x3d/content/examples/license.html';
Group11 := TGroupNode.Create;
NavigationInfo12 := TNavigationInfoNode.Create;
Group11.FdChildren.Add(NavigationInfo12);
Viewpoint13 := TViewpointNode.Create;
Viewpoint13.Description := 'Two mathematical orbitals';
Viewpoint13.Position := Vector3(0, 0, 50);
Group11.FdChildren.Add(Viewpoint13);
Group14 := TGroupNode.Create;
DirectionalLight15 := TDirectionalLightNode.Create;
DirectionalLight15.Direction := Vector3(1, 1, 1);
Group14.FdChildren.Add(DirectionalLight15);
ProtoDeclare16 := CreateEmptyPrototype('orbit');
ProtoDeclare16.X3DName := 'orbit';
FieldVal18 := TSFVec3f.Create(nil, True, 'translation', Vector3(-8, 0, 0));
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(1, 0.5, 0));
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFColor.Create(nil, True, 'specularColor', Vector3(1, 0.5, 0));
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
end;

procedure Initflowers2Part1;
begin
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.Create(nil, True, 'transparency', 0.75);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl21);
Group23 := TGroupNode.Create;
TimeSensor24 := TTimeSensorNode.Create;
TimeSensor24.X3DName := 'Clock';
TimeSensor24.CycleInterval := 16;
TimeSensor24.Loop := True;
Group23.FdChildren.Add(TimeSensor24);
OrientationInterpolator25 := TOrientationInterpolatorNode.Create;
OrientationInterpolator25.X3DName := 'OrbitPath';
OrientationInterpolator25.SetKey([0, 0.5, 1]);
OrientationInterpolator25.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 3.14), Vector4(1, 0, 0, 6.28)]);
Group23.FdChildren.Add(OrientationInterpolator25);
Transform26 := TTransformNode.Create;
Transform26.X3DName := 'OrbitTransform';
Transform26.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Shape27 := TShapeNode.Create;
Appearance28 := TAppearanceNode.Create;
Material29 := TMaterialNode.Create;
Material29.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material29.FieldOrEvent('specularColor', True).IsClauseNamesAdd('specularColor');
Material29.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
Appearance28.Material := Material29;
Shape27.Appearance := Appearance28;
{ <IndexedFaceSet DEF="Orbit"> }
{ <Coordinate DEF="OrbitCoordinates"/> }
{ </IndexedFaceSet> }
IndexedFaceSet30 := TIndexedFaceSetNode.Create;
IndexedFaceSet30.Ccw := False;
IndexedFaceSet30.Convex := False;
IndexedFaceSet30.SetCoordIndex([0, 1, 2, -1]);
IndexedFaceSet30.X3DName := 'Orbit';
Coordinate31 := TCoordinateNode.Create;
Coordinate31.X3DName := 'OrbitCoordinates';
Coordinate31.SetPoint([Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0)]);
IndexedFaceSet30.Coord := Coordinate31;
end;

procedure Initflowers2Part2;
begin
Shape27.Geometry := IndexedFaceSet30;
Transform26.FdChildren.Add(Shape27);
Group23.FdChildren.Add(Transform26);
Script32 := TScriptNode.Create;
Script32.X3DName := 'OrbitScript';
FieldVal33 := TSFFloat.CreateEvent(Script32, 'set_fraction', True);
Script32.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TMFVec3f.CreateUndefined(Script32, True, 'coordinates');
Script32.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TMFInt32.CreateUndefined(Script32, True, 'coordIndexes');
Script32.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.Create(Script32, True, 'e', 5);
Script32.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.Create(Script32, True, 'f', 5);
Script32.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.Create(Script32, True, 'g', 5);
Script32.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(Script32, True, 'h', 5);
Script32.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFInt32.Create(Script32, True, 'resolution', 50);
Script32.AddCustomFieldOrEvent(FieldVal40);
Script32.SetUrl(['compiled:' + LineEnding +
  'initialize=Script32_initialize' + LineEnding +
  'set_fraction=Script32_set_fraction']);
Group23.FdChildren.Add(Script32);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
SafeAddRoute(Group23, FieldVal35.EventOut, IndexedFaceSet30.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.point }
SafeAddRoute(Group23, FieldVal34.EventOut, Coordinate31.FdPoint.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitScript.set_fraction }
SafeAddRoute(Group23, TimeSensor24.AnyEvent('fraction_changed', False), FieldVal33);
{ ROUTE OrbitPath.value_changed TO OrbitTransform.rotation }
SafeAddRoute(Group23, OrientationInterpolator25.AnyEvent('value_changed', False), Transform26.FdRotation.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitPath.set_fraction }
SafeAddRoute(Group23, TimeSensor24.AnyEvent('fraction_changed', False), OrientationInterpolator25.EventSet_fraction);
ProtoDeclare16.Node.FdChildren.Add(Group23);
X3D0.AddPrototype(ProtoDeclare16);
ProtoInstance46 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
if (ProtoInstance46 <> nil) and (ProtoInstance46.Field('translation') <> nil) then (ProtoInstance46.Field('translation') as TSFVec3f).Value := Vector3(-8, 0, 0);
if (ProtoInstance46 <> nil) and (ProtoInstance46.Field('diffuseColor') <> nil) then (ProtoInstance46.Field('diffuseColor') as TSFColor).Value := Vector3(1, 0.5, 0);
if (ProtoInstance46 <> nil) and (ProtoInstance46.Field('specularColor') <> nil) then (ProtoInstance46.Field('specularColor') as TSFColor).Value := Vector3(1, 0.5, 0);
if (ProtoInstance46 <> nil) and (ProtoInstance46.Field('transparency') <> nil) then (ProtoInstance46.Field('transparency') as TSFFloat).Value := 0.75;
end;

procedure Initflowers2Part3;
begin
ProtoInstance46Inst := nil;
if ProtoInstance46 <> nil then
  try
    ProtoInstance46Inst := ProtoInstance46.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance46);
      ProtoInstance46Inst := nil;
    end;
  end;
if ProtoInstance46Inst <> nil then Group14.FdChildren.Add(ProtoInstance46Inst);
ProtoInstance51 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare16);
if (ProtoInstance51 <> nil) and (ProtoInstance51.Field('translation') <> nil) then (ProtoInstance51.Field('translation') as TSFVec3f).Value := Vector3(8, 0, 0);
if (ProtoInstance51 <> nil) and (ProtoInstance51.Field('diffuseColor') <> nil) then (ProtoInstance51.Field('diffuseColor') as TSFColor).Value := Vector3(0, 0.5, 1);
if (ProtoInstance51 <> nil) and (ProtoInstance51.Field('specularColor') <> nil) then (ProtoInstance51.Field('specularColor') as TSFColor).Value := Vector3(0, 0.5, 1);
if (ProtoInstance51 <> nil) and (ProtoInstance51.Field('transparency') <> nil) then (ProtoInstance51.Field('transparency') as TSFFloat).Value := 0.5;
ProtoInstance51Inst := nil;
if ProtoInstance51 <> nil then
  try
    ProtoInstance51Inst := ProtoInstance51.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance51);
      ProtoInstance51Inst := nil;
    end;
  end;
if ProtoInstance51Inst <> nil then Group14.FdChildren.Add(ProtoInstance51Inst);
Group11.FdChildren.Add(Group14);
X3D0.AddChildren([Group11]);
end;

function Createflowers2: TX3DRootNode;
var
  Binder: Tflowers2ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript32List) do
    FreeAndNil(CompiledScript32List[_i]);
  SetLength(CompiledScript32List, 0);
  Initflowers2Part0;
  Initflowers2Part1;
  Initflowers2Part2;
  Initflowers2Part3;
  Binder := Tflowers2ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerflowers2Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript32List) do
  begin
    CompiledScript32List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript32List[_i].Initialized) then
      CompiledScript32List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachflowers2Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript32List) do
  begin
    CompiledScript32List[_i].Detach;
    FreeAndNil(CompiledScript32List[_i]);
  end;
  SetLength(CompiledScript32List, 0);
end;

procedure Updateflowers2Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript32List) do
    CompiledScript32List[_i].Update(SecondsPassed);
end;

function HandleKeyflowers2Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript32List) > 0 do
  begin
    FreeAndNil(CompiledScript32List[High(CompiledScript32List)]);
    SetLength(CompiledScript32List, Length(CompiledScript32List) - 1);
  end;
end.
