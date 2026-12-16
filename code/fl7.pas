unit fl7;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createfl7: TX3DRootNode;
procedure Registerfl7Scripts(const Scene: TCastleSceneCore);
procedure Detachfl7Scripts;
procedure Updatefl7Scripts(const SecondsPassed: Single);
function HandleKeyfl7Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

type
  TScript63Script_JsTimerKind = (TScript63Script_tkSayLater, TScript63Script_tkDelayedBeep, TScript63Script_tkGeneric);
  TScript63Script_JsTimer = record
    Id: Integer;
    Kind: TScript63Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript63Script_JsTimerArray = array of TScript63Script_JsTimer;
  TScript63Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript63Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript63Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript63Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript63Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript63Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript63Script_MFStringArray = array of String;
  TScript63Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FfrontUrls: TScript63Script_MFStringArray;
    FbackUrls: TScript63Script_MFStringArray;
    FleftUrls: TScript63Script_MFStringArray;
    FrightUrls: TScript63Script_MFStringArray;
    FtopUrls: TScript63Script_MFStringArray;
    FbottomUrls: TScript63Script_MFStringArray;
    Ffront: TScript63Script_MFStringArray;
    FField_front: TMFString;
    FBack_front: TMFString;
    FDirty_front: Boolean;
    Fback: TScript63Script_MFStringArray;
    FField_back: TMFString;
    FBack_back: TMFString;
    FDirty_back: Boolean;
    Fleft: TScript63Script_MFStringArray;
    FField_left: TMFString;
    FBack_left: TMFString;
    FDirty_left: Boolean;
    Fright: TScript63Script_MFStringArray;
    FField_right: TMFString;
    FBack_right: TMFString;
    FDirty_right: Boolean;
    Ftop: TScript63Script_MFStringArray;
    FField_top: TMFString;
    FBack_top: TMFString;
    FDirty_top: Boolean;
    Fbottom: TScript63Script_MFStringArray;
    FField_bottom: TMFString;
    FBack_bottom: TMFString;
    FDirty_bottom: Boolean;
    Fold: Int32;
    FField_old: TSFInt32;
    FBack_old: TSFInt32;
    FDirty_old: Boolean;
    FMasterGain: Single;
    FTimers: TScript63Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript63Script_JsBeepEvent;
    FOnSpeak: TScript63Script_JsSpeechEvent;
    FOnStopSpeech: TScript63Script_JsStopSpeechEvent;
    FOnSaveText: TScript63Script_JsSaveTextEvent;
    FOnApplyImport: TScript63Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript63Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AField_front: TMFString = nil; const AField_back: TMFString = nil; const AField_left: TMFString = nil; const AField_right: TMFString = nil; const AField_top: TMFString = nil; const AField_bottom: TMFString = nil; const AField_old: TSFInt32 = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript63Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript63Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript63Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript63Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript63Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript63Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript78Script_JsTimerKind = (TScript78Script_tkSayLater, TScript78Script_tkDelayedBeep, TScript78Script_tkGeneric);
  TScript78Script_JsTimer = record
    Id: Integer;
    Kind: TScript78Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript78Script_JsTimerArray = array of TScript78Script_JsTimer;
  TScript78Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript78Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript78Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript78Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript78Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript78Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript78Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    Fa: Single;
    FField_a: TSFFloat;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    Fb: Single;
    FField_b: TSFFloat;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    Fc: Single;
    FField_c: TSFFloat;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    Fd: Single;
    FField_d: TSFFloat;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    FMasterGain: Single;
    FTimers: TScript78Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript78Script_JsBeepEvent;
    FOnSpeak: TScript78Script_JsSpeechEvent;
    FOnStopSpeech: TScript78Script_JsStopSpeechEvent;
    FOnSaveText: TScript78Script_JsSaveTextEvent;
    FOnApplyImport: TScript78Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript78Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript78Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript78Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript78Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript78Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript78Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript78Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tfl7ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group16: TGroupNode;
  WorldInfo17: TWorldInfoNode;
  NavigationInfo18: TNavigationInfoNode;
  Background19: TBackgroundNode;
  Viewpoint20: TViewpointNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  ComposedCubeMapTexture25: TComposedCubeMapTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ImageTexture30: TImageTextureNode;
  ImageTexture31: TImageTextureNode;
  ComposedShader32: TComposedShaderNode;
  ShaderPart33: TShaderPartNode;
  ShaderPart34: TShaderPartNode;
  FieldVal35: TSFNode;
  FieldVal37: TSFVec3f;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  FieldVal41: TSFFloat;
  FieldVal42: TSFFloat;
  FieldVal43: TSFFloat;
  FieldVal44: TSFFloat;
  FieldVal45: TSFFloat;
  FieldVal46: TSFFloat;
  ComposedShader47: TComposedShaderNode;
  ShaderPart48: TShaderPartNode;
  ShaderPart49: TShaderPartNode;
  FieldVal50: TSFNode;
  FieldVal52: TSFVec3f;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  FieldVal58: TX3DEvent;
  FieldVal59: TX3DEvent;
  FieldVal60: TX3DEvent;
  FieldVal61: TX3DEvent;
  Sphere62: TSphereNode;
  Script63: TScriptNode;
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
  FieldVal75: TMFString;
  FieldVal76: TX3DEvent;
  FieldVal77: TSFInt32;
  CompiledScript63List: array of TScript63Script;
  Script78: TScriptNode;
  FieldVal79: TX3DEvent;
  FieldVal80: TSFFloat;
  FieldVal81: TSFFloat;
  FieldVal82: TSFFloat;
  FieldVal83: TSFFloat;
  FieldVal84: TSFFloat;
  FieldVal85: TSFFloat;
  CompiledScript78List: array of TScript78Script;
  TimeSensor86: TTimeSensorNode;

constructor TScript63Script.Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AField_front: TMFString = nil; const AField_back: TMFString = nil; const AField_left: TMFString = nil; const AField_right: TMFString = nil; const AField_top: TMFString = nil; const AField_bottom: TMFString = nil; const AField_old: TSFInt32 = nil);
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
  Fback := nil;
  FField_back := nil;
  FBack_back := TMFString.CreateUndefined(nil, False, 'back');
  FDirty_back := False;
  Fleft := nil;
  FField_left := nil;
  FBack_left := TMFString.CreateUndefined(nil, False, 'left');
  FDirty_left := False;
  Fright := nil;
  FField_right := nil;
  FBack_right := TMFString.CreateUndefined(nil, False, 'right');
  FDirty_right := False;
  Ftop := nil;
  FField_top := nil;
  FBack_top := TMFString.CreateUndefined(nil, False, 'top');
  FDirty_top := False;
  Fbottom := nil;
  FField_bottom := nil;
  FBack_bottom := TMFString.CreateUndefined(nil, False, 'bottom');
  FDirty_bottom := False;
  Fold := 0;
  FField_old := nil;
  FBack_old := TSFInt32.Create(nil, False, 'old', 0);
  FDirty_old := False;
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

class function TScript63Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript63Script;
begin
  Result := TScript63Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('frontUrls') as TMFString, AScriptNode.FieldOrEvent('backUrls') as TMFString, AScriptNode.FieldOrEvent('leftUrls') as TMFString, AScriptNode.FieldOrEvent('rightUrls') as TMFString, AScriptNode.FieldOrEvent('topUrls') as TMFString, AScriptNode.FieldOrEvent('bottomUrls') as TMFString, AScriptNode.FieldOrEvent('front') as TMFString, AScriptNode.FieldOrEvent('back') as TMFString, AScriptNode.FieldOrEvent('left') as TMFString, AScriptNode.FieldOrEvent('right') as TMFString, AScriptNode.FieldOrEvent('top') as TMFString, AScriptNode.FieldOrEvent('bottom') as TMFString, AScriptNode.FieldOrEvent('old') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript63Script.Destroy;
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

procedure TScript63Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript63Script.FlushOutputs(const Time: TX3DTime);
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
      if (FField_front.ParentNode is TX3DNode) and (TX3DNode(FField_front.ParentNode).Scene <> nil) then
        FField_front.EventOut.Send(FBack_front, TX3DNode(FField_front.ParentNode).Scene.NextEventTime)
      else
        FField_front.EventOut.Send(FBack_front, Time);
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
      if (FField_back.ParentNode is TX3DNode) and (TX3DNode(FField_back.ParentNode).Scene <> nil) then
        FField_back.EventOut.Send(FBack_back, TX3DNode(FField_back.ParentNode).Scene.NextEventTime)
      else
        FField_back.EventOut.Send(FBack_back, Time);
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
      if (FField_left.ParentNode is TX3DNode) and (TX3DNode(FField_left.ParentNode).Scene <> nil) then
        FField_left.EventOut.Send(FBack_left, TX3DNode(FField_left.ParentNode).Scene.NextEventTime)
      else
        FField_left.EventOut.Send(FBack_left, Time);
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
      if (FField_right.ParentNode is TX3DNode) and (TX3DNode(FField_right.ParentNode).Scene <> nil) then
        FField_right.EventOut.Send(FBack_right, TX3DNode(FField_right.ParentNode).Scene.NextEventTime)
      else
        FField_right.EventOut.Send(FBack_right, Time);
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
      if (FField_top.ParentNode is TX3DNode) and (TX3DNode(FField_top.ParentNode).Scene <> nil) then
        FField_top.EventOut.Send(FBack_top, TX3DNode(FField_top.ParentNode).Scene.NextEventTime)
      else
        FField_top.EventOut.Send(FBack_top, Time);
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
      if (FField_bottom.ParentNode is TX3DNode) and (TX3DNode(FField_bottom.ParentNode).Scene <> nil) then
        FField_bottom.EventOut.Send(FBack_bottom, TX3DNode(FField_bottom.ParentNode).Scene.NextEventTime)
      else
        FField_bottom.EventOut.Send(FBack_bottom, Time);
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
end;

function TScript63Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript63Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript63Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript63Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript63Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript63Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript63Script.JsSpeechCancel;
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

function TScript63Script.JsSetTimeout(const AKind: TScript63Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript63Script.JsClearTimeout(const AId: Integer);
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

function TScript63Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript63Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript63Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript63Script.Consume(const E: String);
begin
end;

procedure TScript63Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript63Script_JsTimer;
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
      TScript63Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript63Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript63Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript63Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  side: Integer;
begin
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

constructor TScript78Script.Create(const AHandlerPrefix: String; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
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
  Fb := 0.0;
  FField_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  Fc := 0.0;
  FField_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  Fd := 0.0;
  FField_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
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

class function TScript78Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript78Script;
begin
  Result := TScript78Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript78Script.Destroy;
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

procedure TScript78Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript78Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_a then
  begin
    FDirty_a := False;
    if FField_a <> nil then
    begin
      FField_a.Value := Fa;
      FBack_a.Value := Fa;
      if (FField_a.ParentNode is TX3DNode) and (TX3DNode(FField_a.ParentNode).Scene <> nil) then
        FField_a.EventOut.Send(FBack_a, TX3DNode(FField_a.ParentNode).Scene.NextEventTime)
      else
        FField_a.EventOut.Send(FBack_a, Time);
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FField_b <> nil then
    begin
      FField_b.Value := Fb;
      FBack_b.Value := Fb;
      if (FField_b.ParentNode is TX3DNode) and (TX3DNode(FField_b.ParentNode).Scene <> nil) then
        FField_b.EventOut.Send(FBack_b, TX3DNode(FField_b.ParentNode).Scene.NextEventTime)
      else
        FField_b.EventOut.Send(FBack_b, Time);
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FField_c <> nil then
    begin
      FField_c.Value := Fc;
      FBack_c.Value := Fc;
      if (FField_c.ParentNode is TX3DNode) and (TX3DNode(FField_c.ParentNode).Scene <> nil) then
        FField_c.EventOut.Send(FBack_c, TX3DNode(FField_c.ParentNode).Scene.NextEventTime)
      else
        FField_c.EventOut.Send(FBack_c, Time);
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FField_d <> nil then
    begin
      FField_d.Value := Fd;
      FBack_d.Value := Fd;
      if (FField_d.ParentNode is TX3DNode) and (TX3DNode(FField_d.ParentNode).Scene <> nil) then
        FField_d.EventOut.Send(FBack_d, TX3DNode(FField_d.ParentNode).Scene.NextEventTime)
      else
        FField_d.EventOut.Send(FBack_d, Time);
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FField_tdelta <> nil then
    begin
      FField_tdelta.Value := Ftdelta;
      FBack_tdelta.Value := Ftdelta;
      if (FField_tdelta.ParentNode is TX3DNode) and (TX3DNode(FField_tdelta.ParentNode).Scene <> nil) then
        FField_tdelta.EventOut.Send(FBack_tdelta, TX3DNode(FField_tdelta.ParentNode).Scene.NextEventTime)
      else
        FField_tdelta.EventOut.Send(FBack_tdelta, Time);
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FField_pdelta <> nil then
    begin
      FField_pdelta.Value := Fpdelta;
      FBack_pdelta.Value := Fpdelta;
      if (FField_pdelta.ParentNode is TX3DNode) and (TX3DNode(FField_pdelta.ParentNode).Scene <> nil) then
        FField_pdelta.EventOut.Send(FBack_pdelta, TX3DNode(FField_pdelta.ParentNode).Scene.NextEventTime)
      else
        FField_pdelta.EventOut.Send(FBack_pdelta, Time);
    end;
  end;
end;

function TScript78Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript78Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript78Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript78Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript78Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript78Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript78Script.JsSpeechCancel;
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

function TScript78Script.JsSetTimeout(const AKind: TScript78Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript78Script.JsClearTimeout(const AId: Integer);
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

function TScript78Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript78Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript78Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript78Script.Consume(const E: String);
begin
end;

procedure TScript78Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript78Script_JsTimer;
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
      TScript78Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript78Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript78Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript78Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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

procedure Tfl7ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script63_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript63List);
    Prefix := 'Script63_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript63List, Idx + 1);
    CompiledScript63List[Idx] := TScript63Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script78_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript78List);
    Prefix := 'Script78_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript78List, Idx + 1);
    CompiledScript78List[Idx] := TScript78Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initfl7Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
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
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/flowers7.x3d';
Group16 := TGroupNode.Create;
WorldInfo17 := TWorldInfoNode.Create;
WorldInfo17.Title := 'flowers7.x3d';
Group16.FdChildren.Add(WorldInfo17);
NavigationInfo18 := TNavigationInfoNode.Create;
Group16.FdChildren.Add(NavigationInfo18);
Background19 := TBackgroundNode.Create;
Background19.X3DName := 'background';
Background19.SetFrontUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
Background19.SetBackUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
Background19.SetLeftUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
Background19.SetRightUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
Background19.SetTopUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
Background19.SetBottomUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
Group16.FdChildren.Add(Background19);
Viewpoint20 := TViewpointNode.Create;
Viewpoint20.Description := 'Transparent rose';
Viewpoint20.Position := Vector3(0, 0, 40);
Group16.FdChildren.Add(Viewpoint20);
Transform21 := TTransformNode.Create;
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
end;

procedure Initfl7Part1;
begin
Material24 := TMaterialNode.Create;
Material24.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material24.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance23.Material := Material24;
ComposedCubeMapTexture25 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture25.X3DName := 'texture';
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.X3DName := 'frontShader';
ImageTexture26.SetUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
ComposedCubeMapTexture25.Front := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.X3DName := 'backShader';
ImageTexture27.SetUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
ComposedCubeMapTexture25.Back := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.X3DName := 'leftShader';
ImageTexture28.SetUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
ComposedCubeMapTexture25.Left := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.X3DName := 'rightShader';
ImageTexture29.SetUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
ComposedCubeMapTexture25.Right := ImageTexture29;
ImageTexture30 := TImageTextureNode.Create;
ImageTexture30.X3DName := 'topShader';
ImageTexture30.SetUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
ComposedCubeMapTexture25.Top := ImageTexture30;
ImageTexture31 := TImageTextureNode.Create;
ImageTexture31.X3DName := 'bottomShader';
ImageTexture31.SetUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
ComposedCubeMapTexture25.Bottom := ImageTexture31;
Appearance23.Texture := ComposedCubeMapTexture25;
ComposedShader32 := TComposedShaderNode.Create;
ComposedShader32.X3DName := 'x3dom';
ComposedShader32.Language := slGLSL;
ShaderPart33 := TShaderPartNode.Create;
ShaderPart33.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom_flowers_chromatic.vs']);
ComposedShader32.FdParts.Add(ShaderPart33);
ShaderPart34 := TShaderPartNode.Create;
ShaderPart34.ShaderType := stFragment;
ShaderPart34.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs']);
end;

procedure Initfl7Part2;
begin
ComposedShader32.FdParts.Add(ShaderPart34);
FieldVal35 := TSFNode.CreateUndefined(ComposedShader32, True, 'cube');
ComposedShader32.AddCustomFieldOrEvent(FieldVal35);
FieldVal35.Value := ComposedCubeMapTexture25;
FieldVal37 := TSFVec3f.Create(ComposedShader32, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader32.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.Create(ComposedShader32, True, 'bias', 0.5);
ComposedShader32.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(ComposedShader32, True, 'scale', 0.5);
ComposedShader32.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.Create(ComposedShader32, True, 'power', 2);
ComposedShader32.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.Create(ComposedShader32, True, 'a', 10);
ComposedShader32.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.Create(ComposedShader32, True, 'b', 1);
ComposedShader32.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.Create(ComposedShader32, True, 'c', 20);
ComposedShader32.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFFloat.Create(ComposedShader32, True, 'd', 20);
ComposedShader32.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.CreateUndefined(ComposedShader32, True, 'tdelta');
ComposedShader32.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFFloat.CreateUndefined(ComposedShader32, True, 'pdelta');
ComposedShader32.AddCustomFieldOrEvent(FieldVal46);
Appearance23.FdShaders.Add(ComposedShader32);
ComposedShader47 := TComposedShaderNode.Create;
ComposedShader47.X3DName := 'x_ite';
ComposedShader47.Language := slGLSL;
ShaderPart48 := TShaderPartNode.Create;
ShaderPart48.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ComposedShader47.FdParts.Add(ShaderPart48);
ShaderPart49 := TShaderPartNode.Create;
ShaderPart49.ShaderType := stFragment;
ShaderPart49.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ComposedShader47.FdParts.Add(ShaderPart49);
FieldVal50 := TSFNode.CreateUndefined(ComposedShader47, True, 'cube');
ComposedShader47.AddCustomFieldOrEvent(FieldVal50);
FieldVal50.Value := ComposedCubeMapTexture25;
FieldVal52 := TSFVec3f.Create(ComposedShader47, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader47.AddCustomFieldOrEvent(FieldVal52);
end;

procedure Initfl7Part3;
begin
FieldVal53 := TSFFloat.CreateEvent(ComposedShader47, 'bias', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateEvent(ComposedShader47, 'scale', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFFloat.CreateEvent(ComposedShader47, 'power', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFFloat.CreateEvent(ComposedShader47, 'a', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TSFFloat.CreateEvent(ComposedShader47, 'b', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TSFFloat.CreateEvent(ComposedShader47, 'c', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFFloat.CreateEvent(ComposedShader47, 'd', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal59);
FieldVal60 := TSFFloat.CreateEvent(ComposedShader47, 'tdelta', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TSFFloat.CreateEvent(ComposedShader47, 'pdelta', True);
ComposedShader47.AddCustomFieldOrEvent(FieldVal61);
Appearance23.FdShaders.Add(ComposedShader47);
Shape22.Appearance := Appearance23;
Sphere62 := TSphereNode.Create;
Shape22.Geometry := Sphere62;
Transform21.FdChildren.Add(Shape22);
Group16.FdChildren.Add(Transform21);
Script63 := TScriptNode.Create;
Script63.X3DName := 'UrlSelector';
Script63.DirectOutput := True;
FieldVal64 := TMFString.Create(Script63, False, 'frontUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_front.png']);
Script63.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TMFString.Create(Script63, False, 'backUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_back.png']);
Script63.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TMFString.Create(Script63, False, 'leftUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_left.png']);
Script63.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TMFString.Create(Script63, False, 'rightUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_right.png']);
Script63.AddCustomFieldOrEvent(FieldVal67);
FieldVal68 := TMFString.Create(Script63, False, 'topUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_top.png']);
Script63.AddCustomFieldOrEvent(FieldVal68);
FieldVal69 := TMFString.Create(Script63, False, 'bottomUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_bottom.png']);
Script63.AddCustomFieldOrEvent(FieldVal69);
FieldVal70 := TMFString.CreateUndefined(Script63, True, 'front');
end;

procedure Initfl7Part4;
begin
Script63.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TMFString.CreateUndefined(Script63, True, 'back');
Script63.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TMFString.CreateUndefined(Script63, True, 'left');
Script63.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TMFString.CreateUndefined(Script63, True, 'right');
Script63.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TMFString.CreateUndefined(Script63, True, 'top');
Script63.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TMFString.CreateUndefined(Script63, True, 'bottom');
Script63.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFFloat.CreateEvent(Script63, 'set_fraction', True);
Script63.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFInt32.Create(Script63, True, 'old', -1);
Script63.AddCustomFieldOrEvent(FieldVal77);
Script63.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script63_set_fraction']);
Group16.FdChildren.Add(Script63);
Script78 := TScriptNode.Create;
Script78.X3DName := 'Animate';
Script78.DirectOutput := True;
FieldVal79 := TSFFloat.CreateEvent(Script78, 'set_fraction', True);
Script78.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(Script78, True, 'a', 10);
Script78.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFFloat.Create(Script78, True, 'b', 1);
Script78.AddCustomFieldOrEvent(FieldVal81);
FieldVal82 := TSFFloat.Create(Script78, True, 'c', 20);
Script78.AddCustomFieldOrEvent(FieldVal82);
FieldVal83 := TSFFloat.Create(Script78, True, 'd', 20);
Script78.AddCustomFieldOrEvent(FieldVal83);
FieldVal84 := TSFFloat.CreateUndefined(Script78, True, 'tdelta');
Script78.AddCustomFieldOrEvent(FieldVal84);
FieldVal85 := TSFFloat.CreateUndefined(Script78, True, 'pdelta');
Script78.AddCustomFieldOrEvent(FieldVal85);
Script78.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script78_set_fraction']);
Group16.FdChildren.Add(Script78);
TimeSensor86 := TTimeSensorNode.Create;
TimeSensor86.X3DName := 'TourTime';
TimeSensor86.CycleInterval := 5;
TimeSensor86.Loop := True;
end;

procedure Initfl7Part5;
begin
Group16.FdChildren.Add(TimeSensor86);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
Group16.AddRoute(TimeSensor86.AnyEvent('fraction_changed', True), FieldVal79);
{ ROUTE Animate.a_changed TO x_ite.a }
Group16.AddRoute(FieldVal80.EventOut, FieldVal56);
{ ROUTE Animate.b_changed TO x_ite.b }
Group16.AddRoute(FieldVal81.EventOut, FieldVal57);
{ ROUTE Animate.c_changed TO x_ite.c }
Group16.AddRoute(FieldVal82.EventOut, FieldVal58);
{ ROUTE Animate.d_changed TO x_ite.d }
Group16.AddRoute(FieldVal83.EventOut, FieldVal59);
{ ROUTE Animate.pdelta_changed TO x_ite.pdelta }
Group16.AddRoute(FieldVal85.EventOut, FieldVal61);
{ ROUTE Animate.tdelta_changed TO x_ite.tdelta }
Group16.AddRoute(FieldVal84.EventOut, FieldVal60);
{ ROUTE Animate.a_changed TO x3dom.set_a }
Group16.AddRoute(FieldVal80.EventOut, FieldVal41.EventIn);
{ ROUTE Animate.b_changed TO x3dom.set_b }
Group16.AddRoute(FieldVal81.EventOut, FieldVal42.EventIn);
{ ROUTE Animate.c_changed TO x3dom.set_c }
Group16.AddRoute(FieldVal82.EventOut, FieldVal43.EventIn);
{ ROUTE Animate.d_changed TO x3dom.set_d }
Group16.AddRoute(FieldVal83.EventOut, FieldVal44.EventIn);
{ ROUTE Animate.pdelta_changed TO x3dom.set_pdelta }
Group16.AddRoute(FieldVal85.EventOut, FieldVal46.EventIn);
{ ROUTE Animate.tdelta_changed TO x3dom.set_tdelta }
Group16.AddRoute(FieldVal84.EventOut, FieldVal45.EventIn);
X3D0.AddChildren([Group16]);
end;

function Createfl7: TX3DRootNode;
var
  Binder: Tfl7ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript63List) do
    FreeAndNil(CompiledScript63List[_i]);
  SetLength(CompiledScript63List, 0);
  for _i := 0 to High(CompiledScript78List) do
    FreeAndNil(CompiledScript78List[_i]);
  SetLength(CompiledScript78List, 0);
  Initfl7Part0;
  Initfl7Part1;
  Initfl7Part2;
  Initfl7Part3;
  Initfl7Part4;
  Initfl7Part5;
  Binder := Tfl7ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerfl7Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript63List) do
  begin
    CompiledScript63List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript78List) do
  begin
    CompiledScript78List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachfl7Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript63List) do
  begin
    CompiledScript63List[_i].Detach;
    FreeAndNil(CompiledScript63List[_i]);
  end;
  SetLength(CompiledScript63List, 0);
  for _i := 0 to High(CompiledScript78List) do
  begin
    CompiledScript78List[_i].Detach;
    FreeAndNil(CompiledScript78List[_i]);
  end;
  SetLength(CompiledScript78List, 0);
end;

procedure Updatefl7Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript63List) do
    CompiledScript63List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript78List) do
    CompiledScript78List[_i].Update(SecondsPassed);
end;

function HandleKeyfl7Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript63List) > 0 do
  begin
    FreeAndNil(CompiledScript63List[High(CompiledScript63List)]);
    SetLength(CompiledScript63List, Length(CompiledScript63List) - 1);
  end;
  while Length(CompiledScript78List) > 0 do
  begin
    FreeAndNil(CompiledScript78List[High(CompiledScript78List)]);
    SetLength(CompiledScript78List, Length(CompiledScript78List) - 1);
  end;
end.
