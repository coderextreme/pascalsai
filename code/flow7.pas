unit flow7;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createflow7: TX3DRootNode;
procedure Registerflow7Scripts(const Scene: TCastleSceneCore);
procedure Detachflow7Scripts;
procedure Updateflow7Scripts(const SecondsPassed: Single);
function HandleKeyflow7Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions, CastleLog;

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
  TScript62Script_MFStringArray = array of String;
  TScript62Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FfrontUrls: TScript62Script_MFStringArray;
    FbackUrls: TScript62Script_MFStringArray;
    FleftUrls: TScript62Script_MFStringArray;
    FrightUrls: TScript62Script_MFStringArray;
    FtopUrls: TScript62Script_MFStringArray;
    FbottomUrls: TScript62Script_MFStringArray;
    Ffront: TScript62Script_MFStringArray;
    FField_front: TMFString;
    FBack_front: TMFString;
    FDirty_front: Boolean;
    FFlushing_front: Boolean;
    Fback: TScript62Script_MFStringArray;
    FField_back: TMFString;
    FBack_back: TMFString;
    FDirty_back: Boolean;
    FFlushing_back: Boolean;
    Fleft: TScript62Script_MFStringArray;
    FField_left: TMFString;
    FBack_left: TMFString;
    FDirty_left: Boolean;
    FFlushing_left: Boolean;
    Fright: TScript62Script_MFStringArray;
    FField_right: TMFString;
    FBack_right: TMFString;
    FDirty_right: Boolean;
    FFlushing_right: Boolean;
    Ftop: TScript62Script_MFStringArray;
    FField_top: TMFString;
    FBack_top: TMFString;
    FDirty_top: Boolean;
    FFlushing_top: Boolean;
    Fbottom: TScript62Script_MFStringArray;
    FField_bottom: TMFString;
    FBack_bottom: TMFString;
    FDirty_bottom: Boolean;
    FFlushing_bottom: Boolean;
    Fold: Int32;
    FField_old: TSFInt32;
    FBack_old: TSFInt32;
    FDirty_old: Boolean;
    FFlushing_old: Boolean;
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
    constructor Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AField_front: TMFString = nil; const AField_back: TMFString = nil; const AField_left: TMFString = nil; const AField_right: TMFString = nil; const AField_top: TMFString = nil; const AField_bottom: TMFString = nil; const AField_old: TSFInt32 = nil);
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
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript77Script_JsTimerKind = (TScript77Script_tkSayLater, TScript77Script_tkDelayedBeep, TScript77Script_tkGeneric);
  TScript77Script_JsTimer = record
    Id: Integer;
    Kind: TScript77Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript77Script_JsTimerArray = array of TScript77Script_JsTimer;
  TScript77Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript77Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript77Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript77Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript77Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript77Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript77Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fa: Single;
    FField_a: TSFFloat;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    FFlushing_a: Boolean;
    Fb: Single;
    FField_b: TSFFloat;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    FFlushing_b: Boolean;
    Fc: Single;
    FField_c: TSFFloat;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    FFlushing_c: Boolean;
    Fd: Single;
    FField_d: TSFFloat;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    FFlushing_d: Boolean;
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    FFlushing_tdelta: Boolean;
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    FFlushing_pdelta: Boolean;
    FMasterGain: Single;
    FTimers: TScript77Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript77Script_JsBeepEvent;
    FOnSpeak: TScript77Script_JsSpeechEvent;
    FOnStopSpeech: TScript77Script_JsStopSpeechEvent;
    FOnSaveText: TScript77Script_JsSaveTextEvent;
    FOnApplyImport: TScript77Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript77Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript77Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript77Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript77Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript77Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript77Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript77Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tflow7ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group16: TGroupNode;
  NavigationInfo17: TNavigationInfoNode;
  Background18: TBackgroundNode;
  Viewpoint19: TViewpointNode;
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
  FieldVal32: TSFNode;
  FieldVal34: TSFVec3f;
  FieldVal35: TSFFloat;
  FieldVal36: TSFFloat;
  FieldVal37: TSFFloat;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  FieldVal41: TSFFloat;
  FieldVal42: TSFFloat;
  FieldVal43: TSFFloat;
  ShaderPart44: TShaderPartNode;
  ShaderPart45: TShaderPartNode;
  ComposedShader46: TComposedShaderNode;
  FieldVal47: TSFNode;
  FieldVal49: TSFVec3f;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  FieldVal58: TX3DEvent;
  ShaderPart59: TShaderPartNode;
  ShaderPart60: TShaderPartNode;
  Sphere61: TSphereNode;
  Script62: TScriptNode;
  FieldVal63: TMFString;
  FieldVal64: TMFString;
  FieldVal65: TMFString;
  FieldVal66: TMFString;
  FieldVal67: TMFString;
  FieldVal68: TMFString;
  FieldVal69: TMFString;
  FieldVal70: TMFString;
  FieldVal71: TMFString;
  FieldVal72: TMFString;
  FieldVal73: TMFString;
  FieldVal74: TMFString;
  FieldVal75: TX3DEvent;
  FieldVal76: TSFInt32;
  CompiledScript62List: array of TScript62Script;
  Script77: TScriptNode;
  FieldVal78: TX3DEvent;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  FieldVal81: TSFFloat;
  FieldVal82: TSFFloat;
  FieldVal83: TSFFloat;
  FieldVal84: TSFFloat;
  CompiledScript77List: array of TScript77Script;
  TimeSensor85: TTimeSensorNode;

constructor TScript62Script.Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AField_front: TMFString = nil; const AField_back: TMFString = nil; const AField_left: TMFString = nil; const AField_right: TMFString = nil; const AField_top: TMFString = nil; const AField_bottom: TMFString = nil; const AField_old: TSFInt32 = nil);
var
  _i: Integer;
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  FfrontUrls := nil;
  FbackUrls := nil;
  FleftUrls := nil;
  FrightUrls := nil;
  FtopUrls := nil;
  FbottomUrls := nil;
  Ffront := nil;
  FField_front := nil;
  FBack_front := TMFString.CreateUndefined(nil, False, 'front');
  FDirty_front := False;
  FFlushing_front := False;
  Fback := nil;
  FField_back := nil;
  FBack_back := TMFString.CreateUndefined(nil, False, 'back');
  FDirty_back := False;
  FFlushing_back := False;
  Fleft := nil;
  FField_left := nil;
  FBack_left := TMFString.CreateUndefined(nil, False, 'left');
  FDirty_left := False;
  FFlushing_left := False;
  Fright := nil;
  FField_right := nil;
  FBack_right := TMFString.CreateUndefined(nil, False, 'right');
  FDirty_right := False;
  FFlushing_right := False;
  Ftop := nil;
  FField_top := nil;
  FBack_top := TMFString.CreateUndefined(nil, False, 'top');
  FDirty_top := False;
  FFlushing_top := False;
  Fbottom := nil;
  FField_bottom := nil;
  FBack_bottom := TMFString.CreateUndefined(nil, False, 'bottom');
  FDirty_bottom := False;
  FFlushing_bottom := False;
  Fold := 0;
  FField_old := nil;
  FBack_old := TSFInt32.Create(nil, False, 'old', 0);
  FDirty_old := False;
  FFlushing_old := False;
  if AField_frontUrls <> nil then
  begin
    SetLength(FfrontUrls, AField_frontUrls.Items.Count);
    for _i := 0 to AField_frontUrls.Items.Count - 1 do
      FfrontUrls[_i] := AField_frontUrls.Items[_i];
  end;
  if AField_backUrls <> nil then
  begin
    SetLength(FbackUrls, AField_backUrls.Items.Count);
    for _i := 0 to AField_backUrls.Items.Count - 1 do
      FbackUrls[_i] := AField_backUrls.Items[_i];
  end;
  if AField_leftUrls <> nil then
  begin
    SetLength(FleftUrls, AField_leftUrls.Items.Count);
    for _i := 0 to AField_leftUrls.Items.Count - 1 do
      FleftUrls[_i] := AField_leftUrls.Items[_i];
  end;
  if AField_rightUrls <> nil then
  begin
    SetLength(FrightUrls, AField_rightUrls.Items.Count);
    for _i := 0 to AField_rightUrls.Items.Count - 1 do
      FrightUrls[_i] := AField_rightUrls.Items[_i];
  end;
  if AField_topUrls <> nil then
  begin
    SetLength(FtopUrls, AField_topUrls.Items.Count);
    for _i := 0 to AField_topUrls.Items.Count - 1 do
      FtopUrls[_i] := AField_topUrls.Items[_i];
  end;
  if AField_bottomUrls <> nil then
  begin
    SetLength(FbottomUrls, AField_bottomUrls.Items.Count);
    for _i := 0 to AField_bottomUrls.Items.Count - 1 do
      FbottomUrls[_i] := AField_bottomUrls.Items[_i];
  end;
  FField_front := AField_front;
  if AField_front <> nil then
  begin
    SetLength(Ffront, AField_front.Items.Count);
    for _i := 0 to AField_front.Items.Count - 1 do
      Ffront[_i] := AField_front.Items[_i];
  end;
  FField_back := AField_back;
  if AField_back <> nil then
  begin
    SetLength(Fback, AField_back.Items.Count);
    for _i := 0 to AField_back.Items.Count - 1 do
      Fback[_i] := AField_back.Items[_i];
  end;
  FField_left := AField_left;
  if AField_left <> nil then
  begin
    SetLength(Fleft, AField_left.Items.Count);
    for _i := 0 to AField_left.Items.Count - 1 do
      Fleft[_i] := AField_left.Items[_i];
  end;
  FField_right := AField_right;
  if AField_right <> nil then
  begin
    SetLength(Fright, AField_right.Items.Count);
    for _i := 0 to AField_right.Items.Count - 1 do
      Fright[_i] := AField_right.Items[_i];
  end;
  FField_top := AField_top;
  if AField_top <> nil then
  begin
    SetLength(Ftop, AField_top.Items.Count);
    for _i := 0 to AField_top.Items.Count - 1 do
      Ftop[_i] := AField_top.Items[_i];
  end;
  FField_bottom := AField_bottom;
  if AField_bottom <> nil then
  begin
    SetLength(Fbottom, AField_bottom.Items.Count);
    for _i := 0 to AField_bottom.Items.Count - 1 do
      Fbottom[_i] := AField_bottom.Items[_i];
  end;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
end;

class function TScript62Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript62Script;
begin
  Result := TScript62Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('frontUrls') as TMFString, AScriptNode.FieldOrEvent('backUrls') as TMFString, AScriptNode.FieldOrEvent('leftUrls') as TMFString, AScriptNode.FieldOrEvent('rightUrls') as TMFString, AScriptNode.FieldOrEvent('topUrls') as TMFString, AScriptNode.FieldOrEvent('bottomUrls') as TMFString, AScriptNode.FieldOrEvent('front') as TMFString, AScriptNode.FieldOrEvent('back') as TMFString, AScriptNode.FieldOrEvent('left') as TMFString, AScriptNode.FieldOrEvent('right') as TMFString, AScriptNode.FieldOrEvent('top') as TMFString, AScriptNode.FieldOrEvent('bottom') as TMFString, AScriptNode.FieldOrEvent('old') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript62Script.Destroy;
begin
  FreeAndNil(FBack_front);
  FreeAndNil(FBack_back);
  FreeAndNil(FBack_left);
  FreeAndNil(FBack_right);
  FreeAndNil(FBack_top);
  FreeAndNil(FBack_bottom);
  FreeAndNil(FBack_old);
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
  if FDirty_front then
  begin
    FDirty_front := False;
    if FField_front <> nil then
    begin
      FField_front.Items.Clear;
      FBack_front.Items.Clear;
      for _i := 0 to High(Ffront) do
      begin
        FField_front.Items.Add(Ffront[_i]);
        FBack_front.Items.Add(Ffront[_i]);
      end;
      FFlushing_front := True;
      try
        if (FField_front.ParentNode is TX3DNode) and (TX3DNode(FField_front.ParentNode).Scene <> nil) then
          FField_front.EventOut.Send(FBack_front, TX3DNode(FField_front.ParentNode).Scene.NextEventTime)
        else
          FField_front.EventOut.Send(FBack_front, Time);
      finally
        FFlushing_front := False;
      end;
    end;
  end;
  if FDirty_back then
  begin
    FDirty_back := False;
    if FField_back <> nil then
    begin
      FField_back.Items.Clear;
      FBack_back.Items.Clear;
      for _i := 0 to High(Fback) do
      begin
        FField_back.Items.Add(Fback[_i]);
        FBack_back.Items.Add(Fback[_i]);
      end;
      FFlushing_back := True;
      try
        if (FField_back.ParentNode is TX3DNode) and (TX3DNode(FField_back.ParentNode).Scene <> nil) then
          FField_back.EventOut.Send(FBack_back, TX3DNode(FField_back.ParentNode).Scene.NextEventTime)
        else
          FField_back.EventOut.Send(FBack_back, Time);
      finally
        FFlushing_back := False;
      end;
    end;
  end;
  if FDirty_left then
  begin
    FDirty_left := False;
    if FField_left <> nil then
    begin
      FField_left.Items.Clear;
      FBack_left.Items.Clear;
      for _i := 0 to High(Fleft) do
      begin
        FField_left.Items.Add(Fleft[_i]);
        FBack_left.Items.Add(Fleft[_i]);
      end;
      FFlushing_left := True;
      try
        if (FField_left.ParentNode is TX3DNode) and (TX3DNode(FField_left.ParentNode).Scene <> nil) then
          FField_left.EventOut.Send(FBack_left, TX3DNode(FField_left.ParentNode).Scene.NextEventTime)
        else
          FField_left.EventOut.Send(FBack_left, Time);
      finally
        FFlushing_left := False;
      end;
    end;
  end;
  if FDirty_right then
  begin
    FDirty_right := False;
    if FField_right <> nil then
    begin
      FField_right.Items.Clear;
      FBack_right.Items.Clear;
      for _i := 0 to High(Fright) do
      begin
        FField_right.Items.Add(Fright[_i]);
        FBack_right.Items.Add(Fright[_i]);
      end;
      FFlushing_right := True;
      try
        if (FField_right.ParentNode is TX3DNode) and (TX3DNode(FField_right.ParentNode).Scene <> nil) then
          FField_right.EventOut.Send(FBack_right, TX3DNode(FField_right.ParentNode).Scene.NextEventTime)
        else
          FField_right.EventOut.Send(FBack_right, Time);
      finally
        FFlushing_right := False;
      end;
    end;
  end;
  if FDirty_top then
  begin
    FDirty_top := False;
    if FField_top <> nil then
    begin
      FField_top.Items.Clear;
      FBack_top.Items.Clear;
      for _i := 0 to High(Ftop) do
      begin
        FField_top.Items.Add(Ftop[_i]);
        FBack_top.Items.Add(Ftop[_i]);
      end;
      FFlushing_top := True;
      try
        if (FField_top.ParentNode is TX3DNode) and (TX3DNode(FField_top.ParentNode).Scene <> nil) then
          FField_top.EventOut.Send(FBack_top, TX3DNode(FField_top.ParentNode).Scene.NextEventTime)
        else
          FField_top.EventOut.Send(FBack_top, Time);
      finally
        FFlushing_top := False;
      end;
    end;
  end;
  if FDirty_bottom then
  begin
    FDirty_bottom := False;
    if FField_bottom <> nil then
    begin
      FField_bottom.Items.Clear;
      FBack_bottom.Items.Clear;
      for _i := 0 to High(Fbottom) do
      begin
        FField_bottom.Items.Add(Fbottom[_i]);
        FBack_bottom.Items.Add(Fbottom[_i]);
      end;
      FFlushing_bottom := True;
      try
        if (FField_bottom.ParentNode is TX3DNode) and (TX3DNode(FField_bottom.ParentNode).Scene <> nil) then
          FField_bottom.EventOut.Send(FBack_bottom, TX3DNode(FField_bottom.ParentNode).Scene.NextEventTime)
        else
          FField_bottom.EventOut.Send(FBack_bottom, Time);
      finally
        FFlushing_bottom := False;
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
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript62Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  side: Integer;
begin
  if not (Value is TSFFloat) then Exit;
  side := Floor((TSFFloat(Value)).Value * Length(FfrontUrls));
  if side > Length(FfrontUrls) - 1 then
  begin
    side := 0;
  end;
  if side <> Fold then
  begin
    Fold := side;
    FDirty_old := True;
    if (0) >= Length(Ffront) then SetLength(Ffront, (0) + 1);
    Ffront[0] := FfrontUrls[side];
    FDirty_front := True;
    if (0) >= Length(Fback) then SetLength(Fback, (0) + 1);
    Fback[0] := FbackUrls[side];
    FDirty_back := True;
    if (0) >= Length(Fleft) then SetLength(Fleft, (0) + 1);
    Fleft[0] := FleftUrls[side];
    FDirty_left := True;
    if (0) >= Length(Fright) then SetLength(Fright, (0) + 1);
    Fright[0] := FrightUrls[side];
    FDirty_right := True;
    if (0) >= Length(Ftop) then SetLength(Ftop, (0) + 1);
    Ftop[0] := FtopUrls[side];
    FDirty_top := True;
    if (0) >= Length(Fbottom) then SetLength(Fbottom, (0) + 1);
    Fbottom[0] := FbottomUrls[side];
    FDirty_bottom := True;
  end;
  FlushOutputs(Time);
end;

constructor TScript77Script.Create(const AHandlerPrefix: String; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
begin
  inherited Create;
    FMasterGain := 0.6;
    FNextTimerId := 1;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FScriptNode := nil;
  Fa := 0.0;
  FField_a := nil;
  FBack_a := TSFFloat.Create(nil, False, 'a', 0.0);
  FDirty_a := False;
  FFlushing_a := False;
  Fb := 0.0;
  FField_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  FFlushing_b := False;
  Fc := 0.0;
  FField_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  FFlushing_c := False;
  Fd := 0.0;
  FField_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  FFlushing_d := False;
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  FFlushing_tdelta := False;
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  FFlushing_pdelta := False;
  FField_a := AField_a;
  if AField_a <> nil then Fa := AField_a.Value;
  FField_b := AField_b;
  if AField_b <> nil then Fb := AField_b.Value;
  FField_c := AField_c;
  if AField_c <> nil then Fc := AField_c.Value;
  FField_d := AField_d;
  if AField_d <> nil then Fd := AField_d.Value;
  FField_tdelta := AField_tdelta;
  if AField_tdelta <> nil then Ftdelta := AField_tdelta.Value;
  FField_pdelta := AField_pdelta;
  if AField_pdelta <> nil then Fpdelta := AField_pdelta.Value;
end;

class function TScript77Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript77Script;
begin
  Result := TScript77Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript77Script.Destroy;
begin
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

procedure TScript77Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript77Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_a then
  begin
    FDirty_a := False;
    if FField_a <> nil then
    begin
      FField_a.Value := Fa;
      FBack_a.Value := Fa;
      FFlushing_a := True;
      try
        if (FField_a.ParentNode is TX3DNode) and (TX3DNode(FField_a.ParentNode).Scene <> nil) then
          FField_a.EventOut.Send(FBack_a, TX3DNode(FField_a.ParentNode).Scene.NextEventTime)
        else
          FField_a.EventOut.Send(FBack_a, Time);
      finally
        FFlushing_a := False;
      end;
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FField_b <> nil then
    begin
      FField_b.Value := Fb;
      FBack_b.Value := Fb;
      FFlushing_b := True;
      try
        if (FField_b.ParentNode is TX3DNode) and (TX3DNode(FField_b.ParentNode).Scene <> nil) then
          FField_b.EventOut.Send(FBack_b, TX3DNode(FField_b.ParentNode).Scene.NextEventTime)
        else
          FField_b.EventOut.Send(FBack_b, Time);
      finally
        FFlushing_b := False;
      end;
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FField_c <> nil then
    begin
      FField_c.Value := Fc;
      FBack_c.Value := Fc;
      FFlushing_c := True;
      try
        if (FField_c.ParentNode is TX3DNode) and (TX3DNode(FField_c.ParentNode).Scene <> nil) then
          FField_c.EventOut.Send(FBack_c, TX3DNode(FField_c.ParentNode).Scene.NextEventTime)
        else
          FField_c.EventOut.Send(FBack_c, Time);
      finally
        FFlushing_c := False;
      end;
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FField_d <> nil then
    begin
      FField_d.Value := Fd;
      FBack_d.Value := Fd;
      FFlushing_d := True;
      try
        if (FField_d.ParentNode is TX3DNode) and (TX3DNode(FField_d.ParentNode).Scene <> nil) then
          FField_d.EventOut.Send(FBack_d, TX3DNode(FField_d.ParentNode).Scene.NextEventTime)
        else
          FField_d.EventOut.Send(FBack_d, Time);
      finally
        FFlushing_d := False;
      end;
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FField_tdelta <> nil then
    begin
      FField_tdelta.Value := Ftdelta;
      FBack_tdelta.Value := Ftdelta;
      FFlushing_tdelta := True;
      try
        if (FField_tdelta.ParentNode is TX3DNode) and (TX3DNode(FField_tdelta.ParentNode).Scene <> nil) then
          FField_tdelta.EventOut.Send(FBack_tdelta, TX3DNode(FField_tdelta.ParentNode).Scene.NextEventTime)
        else
          FField_tdelta.EventOut.Send(FBack_tdelta, Time);
      finally
        FFlushing_tdelta := False;
      end;
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FField_pdelta <> nil then
    begin
      FField_pdelta.Value := Fpdelta;
      FBack_pdelta.Value := Fpdelta;
      FFlushing_pdelta := True;
      try
        if (FField_pdelta.ParentNode is TX3DNode) and (TX3DNode(FField_pdelta.ParentNode).Scene <> nil) then
          FField_pdelta.EventOut.Send(FBack_pdelta, TX3DNode(FField_pdelta.ParentNode).Scene.NextEventTime)
        else
          FField_pdelta.EventOut.Send(FBack_pdelta, Time);
      finally
        FFlushing_pdelta := False;
      end;
    end;
  end;
end;

function TScript77Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript77Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript77Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript77Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript77Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript77Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript77Script.JsSpeechCancel;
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

function TScript77Script.JsSetTimeout(const AKind: TScript77Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript77Script.JsClearTimeout(const AId: Integer);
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

function TScript77Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript77Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript77Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript77Script.Consume(const E: String);
begin
end;

procedure TScript77Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript77Script_JsTimer;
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
      TScript77Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript77Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript77Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene = nil then Exit;
  Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript77Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  choice: Integer;
begin
  choice := Floor(Random * 4);
  case choice of
    0:
    begin
      Fa := Fa + Floor(Random * 2) * 2 - 1;
      FDirty_a := True;
    end;
    1:
    begin
      Fb := Fb + Floor(Random * 2) * 2 - 1;
      FDirty_b := True;
    end;
    2:
    begin
      Fc := Fc + Floor(Random * 2) * 2 - 1;
      FDirty_c := True;
    end;
    3:
    begin
      Fd := Fd + Floor(Random * 2) * 2 - 1;
      FDirty_d := True;
    end;
  end;
  Ftdelta := Ftdelta + 0.5;
  FDirty_tdelta := True;
  Fpdelta := Fpdelta + 0.5;
  FDirty_pdelta := True;
  if Fa < 1 then
  begin
    Fa := 10;
    FDirty_a := True;
  end;
  if Fb < 1 then
  begin
    Fb := 10;
    FDirty_b := True;
  end;
  if Fc < 1 then
  begin
    Fc := 4;
    FDirty_c := True;
  end;
  if Fc > 20 then
  begin
    Fc := 4;
    FDirty_c := True;
  end;
  if Fd < 1 then
  begin
    Fd := 4;
    FDirty_d := True;
  end;
  if Fd > 20 then
  begin
    Fd := 4;
    FDirty_d := True;
  end;
  FlushOutputs(Time);
end;

procedure Tflow7ScriptBinder.BindNode(Node: TX3DNode);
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
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript62List, Idx + 1);
    CompiledScript62List[Idx] := TScript62Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script77_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript77List);
    Prefix := 'Script77_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript77List, Idx + 1);
    CompiledScript77List[Idx] := TScript77Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initflow7Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Shape'] := 4;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'flowers7.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/flowers7.x3d';
X3D0.Meta['description'] := 'a flower';
Group16 := TGroupNode.Create;
NavigationInfo17 := TNavigationInfoNode.Create;
Group16.FdChildren.Add(NavigationInfo17);
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background18 := TBackgroundNode.Create;
Background18.X3DName := 'background';
Background18.SetBackUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
Background18.SetBottomUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
Background18.SetFrontUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
Background18.SetLeftUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
Background18.SetRightUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
Background18.SetTopUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
Group16.FdChildren.Add(Background18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.Description := 'Transparent rose';
Viewpoint19.Position := Vector3(0, 0, 40);
Group16.FdChildren.Add(Viewpoint19);
Transform20 := TTransformNode.Create;
Shape21 := TShapeNode.Create;
Appearance22 := TAppearanceNode.Create;
Material23 := TMaterialNode.Create;
Material23.DiffuseColor := Vector3(0.7, 0.7, 0.7);
end;

procedure Initflow7Part1;
begin
Material23.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance22.Material := Material23;
ComposedCubeMapTexture24 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture24.X3DName := 'texture';
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.X3DName := 'backShader';
ImageTexture25.SetUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
ComposedCubeMapTexture24.Back := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.X3DName := 'bottomShader';
ImageTexture26.SetUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
ComposedCubeMapTexture24.Bottom := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.X3DName := 'frontShader';
ImageTexture27.SetUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
ComposedCubeMapTexture24.Front := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.X3DName := 'leftShader';
ImageTexture28.SetUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
ComposedCubeMapTexture24.Left := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.X3DName := 'rightShader';
ImageTexture29.SetUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
ComposedCubeMapTexture24.Right := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.X3DName := 'topShader';
ImageTexture30.SetUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
ComposedCubeMapTexture24.Top := ImageTexture30;
Appearance22.Texture := ComposedCubeMapTexture24;
ComposedShader31 := TComposedShaderNode.Create;
ComposedShader31.X3DName := 'x3dom';
ComposedShader31.Language := slGLSL;
{ TODO VERIFY <field name='cube' type='SFInt32' accessType='inputOutput' value='0'></field> }
FieldVal32 := TSFNode.CreateUndefined(ComposedShader31, True, 'cube');
ComposedShader31.AddCustomFieldOrEvent(FieldVal32);
FieldVal32.Value := ComposedCubeMapTexture24;
FieldVal34 := TSFVec3f.Create(ComposedShader31, False, 'chromaticDispersion', Vector3(0.98, 1, 1.033));
ComposedShader31.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.Create(ComposedShader31, True, 'bias', 0.5);
ComposedShader31.AddCustomFieldOrEvent(FieldVal35);
end;

procedure Initflow7Part2;
begin
FieldVal36 := TSFFloat.Create(ComposedShader31, True, 'scale', 0.5);
ComposedShader31.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.Create(ComposedShader31, True, 'power', 2);
ComposedShader31.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.Create(ComposedShader31, True, 'a', 10);
ComposedShader31.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(ComposedShader31, True, 'b', 1);
ComposedShader31.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.Create(ComposedShader31, True, 'c', 20);
ComposedShader31.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.Create(ComposedShader31, True, 'd', 20);
ComposedShader31.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.Create(ComposedShader31, True, 'tdelta', 0);
ComposedShader31.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.Create(ComposedShader31, True, 'pdelta', 0);
ComposedShader31.AddCustomFieldOrEvent(FieldVal43);
ShaderPart44 := TShaderPartNode.Create;
ShaderPart44.ShaderType := stVertex;
ShaderPart44.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom_flowers_chromatic.vs']);
ComposedShader31.FdParts.Add(ShaderPart44);
ShaderPart45 := TShaderPartNode.Create;
ShaderPart45.ShaderType := stFragment;
ShaderPart45.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs']);
ComposedShader31.FdParts.Add(ShaderPart45);
Appearance22.FdShaders.Add(ComposedShader31);
ComposedShader46 := TComposedShaderNode.Create;
ComposedShader46.X3DName := 'x_ite';
ComposedShader46.Language := slGLSL;
FieldVal47 := TSFNode.CreateUndefined(ComposedShader46, True, 'cube');
ComposedShader46.AddCustomFieldOrEvent(FieldVal47);
FieldVal47.Value := ComposedCubeMapTexture24;
FieldVal49 := TSFVec3f.Create(ComposedShader46, False, 'chromaticDispersion', Vector3(0.98, 1, 1.033));
ComposedShader46.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.CreateEvent(ComposedShader46, 'bias', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFFloat.CreateEvent(ComposedShader46, 'scale', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateEvent(ComposedShader46, 'power', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateEvent(ComposedShader46, 'a', True);
end;

procedure Initflow7Part3;
begin
ComposedShader46.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateEvent(ComposedShader46, 'b', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFFloat.CreateEvent(ComposedShader46, 'c', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFFloat.CreateEvent(ComposedShader46, 'd', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TSFFloat.CreateEvent(ComposedShader46, 'tdelta', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TSFFloat.CreateEvent(ComposedShader46, 'pdelta', True);
ComposedShader46.AddCustomFieldOrEvent(FieldVal58);
ShaderPart59 := TShaderPartNode.Create;
ShaderPart59.ShaderType := stVertex;
ShaderPart59.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ComposedShader46.FdParts.Add(ShaderPart59);
ShaderPart60 := TShaderPartNode.Create;
ShaderPart60.ShaderType := stFragment;
ShaderPart60.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ComposedShader46.FdParts.Add(ShaderPart60);
Appearance22.FdShaders.Add(ComposedShader46);
Shape21.Appearance := Appearance22;
Sphere61 := TSphereNode.Create;
Shape21.Geometry := Sphere61;
Transform20.FdChildren.Add(Shape21);
Group16.FdChildren.Add(Transform20);
Script62 := TScriptNode.Create;
Script62.X3DName := 'UrlSelector';
Script62.DirectOutput := True;
FieldVal63 := TMFString.Create(Script62, False, 'frontUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_front.png']);
Script62.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TMFString.Create(Script62, False, 'backUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_back.png']);
Script62.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TMFString.Create(Script62, False, 'leftUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_left.png']);
Script62.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TMFString.Create(Script62, False, 'rightUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_right.png']);
Script62.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TMFString.Create(Script62, False, 'topUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_top.png']);
Script62.AddCustomFieldOrEvent(FieldVal67);
FieldVal68 := TMFString.Create(Script62, False, 'bottomUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_bottom.png']);
Script62.AddCustomFieldOrEvent(FieldVal68);
end;

procedure Initflow7Part4;
begin
FieldVal69 := TMFString.CreateUndefined(Script62, True, 'front');
Script62.AddCustomFieldOrEvent(FieldVal69);
FieldVal70 := TMFString.CreateUndefined(Script62, True, 'back');
Script62.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TMFString.CreateUndefined(Script62, True, 'left');
Script62.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TMFString.CreateUndefined(Script62, True, 'right');
Script62.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TMFString.CreateUndefined(Script62, True, 'top');
Script62.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TMFString.CreateUndefined(Script62, True, 'bottom');
Script62.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFFloat.CreateEvent(Script62, 'set_fraction', True);
Script62.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFInt32.Create(Script62, True, 'old', -1);
Script62.AddCustomFieldOrEvent(FieldVal76);
Script62.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script62_set_fraction']);
Group16.FdChildren.Add(Script62);
{ <TimeSensor DEF="Clock" cycleInterval="45" loop='true'></TimeSensor> <ROUTE fromNode='Clock' fromField='fraction_changed' toNode='UrlSelector' toField='set_fraction'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='front' toNode='background' toField='frontUrl'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='back' toNode='background' toField='backUrl'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='left' toNode='background' toField='leftUrl'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='right' toNode='background' toField='rightUrl'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='top' toNode='background' toField='topUrl'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='bottom' toNode='background' toField='bottomUrl'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='front' toNode='frontShader' toField='url'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='back' toNode='backShader' toField='url'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='left' toNode='leftShader' toField='url'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='right' toNode='rightShader' toField='url'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='top' toNode='topShader' toField='url'></ROUTE> <ROUTE fromNode='UrlSelector' fromField='bottom' toNode='bottomShader' toField='url'></ROUTE> }
Script77 := TScriptNode.Create;
Script77.X3DName := 'Animate';
Script77.DirectOutput := True;
FieldVal78 := TSFFloat.CreateEvent(Script77, 'set_fraction', True);
Script77.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.Create(Script77, True, 'a', 10);
Script77.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(Script77, True, 'b', 1);
Script77.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFFloat.Create(Script77, True, 'c', 20);
Script77.AddCustomFieldOrEvent(FieldVal81);
FieldVal82 := TSFFloat.Create(Script77, True, 'd', 20);
Script77.AddCustomFieldOrEvent(FieldVal82);
FieldVal83 := TSFFloat.Create(Script77, True, 'tdelta', 0);
Script77.AddCustomFieldOrEvent(FieldVal83);
FieldVal84 := TSFFloat.Create(Script77, True, 'pdelta', 0);
Script77.AddCustomFieldOrEvent(FieldVal84);
Script77.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script77_set_fraction']);
Group16.FdChildren.Add(Script77);
TimeSensor85 := TTimeSensorNode.Create;
TimeSensor85.X3DName := 'TourTime';
end;

procedure Initflow7Part5;
begin
TimeSensor85.CycleInterval := 5;
TimeSensor85.Loop := True;
Group16.FdChildren.Add(TimeSensor85);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
SafeAddRoute(Group16, TimeSensor85.AnyEvent('fraction_changed', False), FieldVal78);
{ ROUTE Animate.a TO x_ite.a }
SafeAddRoute(Group16, FieldVal79.EventOut, FieldVal53);
{ ROUTE Animate.b TO x_ite.b }
SafeAddRoute(Group16, FieldVal80.EventOut, FieldVal54);
{ ROUTE Animate.c TO x_ite.c }
SafeAddRoute(Group16, FieldVal81.EventOut, FieldVal55);
{ ROUTE Animate.d TO x_ite.d }
SafeAddRoute(Group16, FieldVal82.EventOut, FieldVal56);
{ ROUTE Animate.pdelta TO x_ite.pdelta }
SafeAddRoute(Group16, FieldVal84.EventOut, FieldVal58);
{ ROUTE Animate.tdelta TO x_ite.tdelta }
SafeAddRoute(Group16, FieldVal83.EventOut, FieldVal57);
{ ROUTE Animate.a TO x3dom.a }
SafeAddRoute(Group16, FieldVal79.EventOut, FieldVal38.EventIn);
{ ROUTE Animate.b TO x3dom.b }
SafeAddRoute(Group16, FieldVal80.EventOut, FieldVal39.EventIn);
{ ROUTE Animate.c TO x3dom.c }
SafeAddRoute(Group16, FieldVal81.EventOut, FieldVal40.EventIn);
{ ROUTE Animate.d TO x3dom.d }
SafeAddRoute(Group16, FieldVal82.EventOut, FieldVal41.EventIn);
{ ROUTE Animate.pdelta TO x3dom.pdelta }
SafeAddRoute(Group16, FieldVal84.EventOut, FieldVal43.EventIn);
{ ROUTE Animate.tdelta TO x3dom.tdelta }
SafeAddRoute(Group16, FieldVal83.EventOut, FieldVal42.EventIn);
X3D0.AddChildren([Group16]);
end;

function Createflow7: TX3DRootNode;
var
  Binder: Tflow7ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript62List) do
    FreeAndNil(CompiledScript62List[_i]);
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript77List) do
    FreeAndNil(CompiledScript77List[_i]);
  SetLength(CompiledScript77List, 0);
  Initflow7Part0;
  Initflow7Part1;
  Initflow7Part2;
  Initflow7Part3;
  Initflow7Part4;
  Initflow7Part5;
  Binder := Tflow7ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerflow7Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  if Scene = nil then Exit;
  Randomize;
  Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript77List) do
  begin
    CompiledScript77List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachflow7Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript62List) do
  begin
    CompiledScript62List[_i].Detach;
    FreeAndNil(CompiledScript62List[_i]);
  end;
  SetLength(CompiledScript62List, 0);
  for _i := 0 to High(CompiledScript77List) do
  begin
    CompiledScript77List[_i].Detach;
    FreeAndNil(CompiledScript77List[_i]);
  end;
  SetLength(CompiledScript77List, 0);
end;

procedure Updateflow7Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript62List) do
    CompiledScript62List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript77List) do
    CompiledScript77List[_i].Update(SecondsPassed);
end;

function HandleKeyflow7Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript62List) > 0 do
  begin
    FreeAndNil(CompiledScript62List[High(CompiledScript62List)]);
    SetLength(CompiledScript62List, Length(CompiledScript62List) - 1);
  end;
  while Length(CompiledScript77List) > 0 do
  begin
    FreeAndNil(CompiledScript77List[High(CompiledScript77List)]);
    SetLength(CompiledScript77List, Length(CompiledScript77List) - 1);
  end;
end.
