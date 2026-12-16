unit flowers7;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore{$ifdef MSWINDOWS}, Variants{$endif};

function Createflowers7: TX3DRootNode;
procedure Registerflowers7Scripts(const Scene: TCastleSceneCore);
procedure Detachflowers7Scripts;
procedure Updateflowers7Scripts(const SecondsPassed: Single);
function HandleKeyflowers7Scripts(const AKey: String; const AShift: Boolean = False; const AAlt: Boolean = False; const ACtrl: Boolean = False): Boolean;

implementation

uses SysUtils, CastleVectors, Classes, Math, X3DTime, CastleSoundEngine{$ifdef FPC}, Process{$endif}{$ifdef MSWINDOWS}, ComObj{$endif}{$if defined(ANDROID) or defined(IOS) or defined(CASTLE_IOS)}, CastleMessaging{$endif}, CastleRenderOptions;

type
  TScript61Script_JsTimerKind = (TScript61Script_tkSayLater, TScript61Script_tkDelayedBeep, TScript61Script_tkGeneric);
  TScript61Script_JsTimer = record
    Id: Integer;
    Kind: TScript61Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript61Script_JsTimerArray = array of TScript61Script_JsTimer;
  TScript61Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript61Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript61Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript61Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript61Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript61Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript61Script_MFStringArray = array of String;
  TScript61Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FScriptNode: TScriptNode;
    FfrontUrls: TScript61Script_MFStringArray;
    FbackUrls: TScript61Script_MFStringArray;
    FleftUrls: TScript61Script_MFStringArray;
    FrightUrls: TScript61Script_MFStringArray;
    FtopUrls: TScript61Script_MFStringArray;
    FbottomUrls: TScript61Script_MFStringArray;
    Ffront: TScript61Script_MFStringArray;
    FField_front: TMFString;
    FBack_front: TMFString;
    FDirty_front: Boolean;
    Fback: TScript61Script_MFStringArray;
    FField_back: TMFString;
    FBack_back: TMFString;
    FDirty_back: Boolean;
    Fleft: TScript61Script_MFStringArray;
    FField_left: TMFString;
    FBack_left: TMFString;
    FDirty_left: Boolean;
    Fright: TScript61Script_MFStringArray;
    FField_right: TMFString;
    FBack_right: TMFString;
    FDirty_right: Boolean;
    Ftop: TScript61Script_MFStringArray;
    FField_top: TMFString;
    FBack_top: TMFString;
    FDirty_top: Boolean;
    Fbottom: TScript61Script_MFStringArray;
    FField_bottom: TMFString;
    FBack_bottom: TMFString;
    FDirty_bottom: Boolean;
    Fold: Int32;
    FField_old: TSFInt32;
    FBack_old: TSFInt32;
    FDirty_old: Boolean;
    FMasterGain: Single;
    FTimers: TScript61Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript61Script_JsBeepEvent;
    FOnSpeak: TScript61Script_JsSpeechEvent;
    FOnStopSpeech: TScript61Script_JsStopSpeechEvent;
    FOnSaveText: TScript61Script_JsSaveTextEvent;
    FOnApplyImport: TScript61Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript61Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AField_front: TMFString = nil; const AField_back: TMFString = nil; const AField_left: TMFString = nil; const AField_right: TMFString = nil; const AField_top: TMFString = nil; const AField_bottom: TMFString = nil; const AField_old: TSFInt32 = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript61Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript61Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript61Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript61Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript61Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript61Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript76Script_JsTimerKind = (TScript76Script_tkSayLater, TScript76Script_tkDelayedBeep, TScript76Script_tkGeneric);
  TScript76Script_JsTimer = record
    Id: Integer;
    Kind: TScript76Script_JsTimerKind;
    RemainingSec: Single;
    Msg: String;
    Freq: Single;
    Dur: Single;
    Vol: Single;
    Pan: Single;
    WaveType: String;
  end;
  TScript76Script_JsTimerArray = array of TScript76Script_JsTimer;
  TScript76Script_JsKeyEvent = record
    Key: String;
    ShiftKey: Boolean;
    AltKey: Boolean;
    CtrlKey: Boolean;
    MetaKey: Boolean;
  end;
  TScript76Script_JsBeepEvent = procedure(Sender: TObject; const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single) of object;
  TScript76Script_JsSpeechEvent = procedure(Sender: TObject; const AMsg: String; const ARate: Single) of object;
  TScript76Script_JsStopSpeechEvent = procedure(Sender: TObject) of object;
  TScript76Script_JsSaveTextEvent = procedure(Sender: TObject; const AFName, AText: String) of object;
  TScript76Script_JsApplyImportEvent = procedure(Sender: TObject; const AText, AFName: String) of object;
  TScript76Script = class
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
    FTimers: TScript76Script_JsTimerArray;
    FNextTimerId: Integer;
    FSayTimer: Integer;
    {$ifdef MSWINDOWS}
    FSapiVoice: Variant;
    {$endif}
    FOnBeep: TScript76Script_JsBeepEvent;
    FOnSpeak: TScript76Script_JsSpeechEvent;
    FOnStopSpeech: TScript76Script_JsStopSpeechEvent;
    FOnSaveText: TScript76Script_JsSaveTextEvent;
    FOnApplyImport: TScript76Script_JsApplyImportEvent;
    procedure FlushOutputs(const Time: TX3DTime);
    function JsAudioInit: Boolean;
    procedure JsAudioSetMasterGain(const AGain: Single);
    procedure JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
    procedure JsSpeechSpeak(const AMsg: String; const ARate: Single);
    procedure JsSpeechCancel;
    function JsSetTimeout(const AKind: TScript76Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String = ''): Integer;
    procedure JsClearTimeout(const AId: Integer);
    function JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
    procedure Consume(const E: TX3DNode); overload;
    procedure Consume(const E: String); overload;
  public
    constructor Create(const AHandlerPrefix: String; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript76Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Update(const SecondsPassed: Single);
    property MasterGain: Single read FMasterGain write JsAudioSetMasterGain;
    property OnBeep: TScript76Script_JsBeepEvent read FOnBeep write FOnBeep;
    property OnSpeak: TScript76Script_JsSpeechEvent read FOnSpeak write FOnSpeak;
    property OnStopSpeech: TScript76Script_JsStopSpeechEvent read FOnStopSpeech write FOnStopSpeech;
    property OnSaveText: TScript76Script_JsSaveTextEvent read FOnSaveText write FOnSaveText;
    property OnApplyImport: TScript76Script_JsApplyImportEvent read FOnApplyImport write FOnApplyImport;
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tflowers7ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  NavigationInfo16: TNavigationInfoNode;
  Background17: TBackgroundNode;
  Viewpoint18: TViewpointNode;
  Transform19: TTransformNode;
  Shape20: TShapeNode;
  Appearance21: TAppearanceNode;
  Material22: TMaterialNode;
  ComposedCubeMapTexture23: TComposedCubeMapTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ImageTexture29: TImageTextureNode;
  ComposedShader30: TComposedShaderNode;
  ShaderPart31: TShaderPartNode;
  ShaderPart32: TShaderPartNode;
  FieldVal33: TSFNode;
  FieldVal35: TSFVec3f;
  FieldVal36: TSFFloat;
  FieldVal37: TSFFloat;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  FieldVal41: TSFFloat;
  FieldVal42: TSFFloat;
  FieldVal43: TSFFloat;
  FieldVal44: TSFFloat;
  ComposedShader45: TComposedShaderNode;
  ShaderPart46: TShaderPartNode;
  ShaderPart47: TShaderPartNode;
  FieldVal48: TSFNode;
  FieldVal50: TSFVec3f;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  FieldVal58: TX3DEvent;
  FieldVal59: TX3DEvent;
  Sphere60: TSphereNode;
  Script61: TScriptNode;
  FieldVal62: TMFString;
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
  FieldVal74: TX3DEvent;
  FieldVal75: TSFInt32;
  CompiledScript61List: array of TScript61Script;
  Script76: TScriptNode;
  FieldVal77: TX3DEvent;
  FieldVal78: TSFFloat;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  FieldVal81: TSFFloat;
  FieldVal82: TSFFloat;
  FieldVal83: TSFFloat;
  CompiledScript76List: array of TScript76Script;
  TimeSensor84: TTimeSensorNode;

constructor TScript61Script.Create(const AHandlerPrefix: String; const AField_frontUrls: TMFString = nil; const AField_backUrls: TMFString = nil; const AField_leftUrls: TMFString = nil; const AField_rightUrls: TMFString = nil; const AField_topUrls: TMFString = nil; const AField_bottomUrls: TMFString = nil; const AField_front: TMFString = nil; const AField_back: TMFString = nil; const AField_left: TMFString = nil; const AField_right: TMFString = nil; const AField_top: TMFString = nil; const AField_bottom: TMFString = nil; const AField_old: TSFInt32 = nil);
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

class function TScript61Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript61Script;
begin
  Result := TScript61Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('frontUrls') as TMFString, AScriptNode.FieldOrEvent('backUrls') as TMFString, AScriptNode.FieldOrEvent('leftUrls') as TMFString, AScriptNode.FieldOrEvent('rightUrls') as TMFString, AScriptNode.FieldOrEvent('topUrls') as TMFString, AScriptNode.FieldOrEvent('bottomUrls') as TMFString, AScriptNode.FieldOrEvent('front') as TMFString, AScriptNode.FieldOrEvent('back') as TMFString, AScriptNode.FieldOrEvent('left') as TMFString, AScriptNode.FieldOrEvent('right') as TMFString, AScriptNode.FieldOrEvent('top') as TMFString, AScriptNode.FieldOrEvent('bottom') as TMFString, AScriptNode.FieldOrEvent('old') as TSFInt32);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript61Script.Destroy;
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

procedure TScript61Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript61Script.FlushOutputs(const Time: TX3DTime);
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

function TScript61Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript61Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript61Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript61Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript61Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript61Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript61Script.JsSpeechCancel;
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

function TScript61Script.JsSetTimeout(const AKind: TScript61Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript61Script.JsClearTimeout(const AId: Integer);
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

function TScript61Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript61Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript61Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript61Script.Consume(const E: String);
begin
end;

procedure TScript61Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript61Script_JsTimer;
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
      TScript61Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript61Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript61Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript61Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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

constructor TScript76Script.Create(const AHandlerPrefix: String; const AField_a: TSFFloat = nil; const AField_b: TSFFloat = nil; const AField_c: TSFFloat = nil; const AField_d: TSFFloat = nil; const AField_tdelta: TSFFloat = nil; const AField_pdelta: TSFFloat = nil);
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

class function TScript76Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript76Script;
begin
  Result := TScript76Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat);
  Result.FScriptNode := AScriptNode;
end;

destructor TScript76Script.Destroy;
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

procedure TScript76Script.Detach;
begin
  FScriptNode := nil;
    SetLength(FTimers, 0);
end;

procedure TScript76Script.FlushOutputs(const Time: TX3DTime);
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

function TScript76Script.JsAudioInit: Boolean;
begin
  try
    SoundEngine.Enabled := True;
    Result := SoundEngine.Enabled;
  except
    Result := False;
  end;
end;

procedure TScript76Script.JsAudioSetMasterGain(const AGain: Single);
begin
  FMasterGain := AGain;
end;

procedure TScript76Script.JsAudioBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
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

procedure TScript76Script.JsScheduleBeep(const AFreq, ADur: Single; const AType: String; const AVol, APan, ADelay: Single);
var
  Idx: Integer;
begin
  Inc(FNextTimerId);
  Idx := Length(FTimers);
  SetLength(FTimers, Idx + 1);
  FTimers[Idx].Id := FNextTimerId;
  FTimers[Idx].Kind := TScript76Script_tkDelayedBeep;
  FTimers[Idx].RemainingSec := Max(0.0, ADelay);
  FTimers[Idx].Msg := '';
  FTimers[Idx].Freq := AFreq;
  FTimers[Idx].Dur := ADur;
  FTimers[Idx].WaveType := AType;
  FTimers[Idx].Vol := AVol;
  FTimers[Idx].Pan := APan;
end;

procedure TScript76Script.JsSpeechSpeak(const AMsg: String; const ARate: Single);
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

procedure TScript76Script.JsSpeechCancel;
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

function TScript76Script.JsSetTimeout(const AKind: TScript76Script_JsTimerKind; const AMilliseconds: Single; const AMsg: String): Integer;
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

procedure TScript76Script.JsClearTimeout(const AId: Integer);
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

function TScript76Script.JsScheduleSay(const AMsg: String; const AMilliseconds: Single): Integer;
begin
  Result := JsSetTimeout(TScript76Script_tkSayLater, AMilliseconds, AMsg);
end;

procedure TScript76Script.Consume(const E: TX3DNode);
begin
end;

procedure TScript76Script.Consume(const E: String);
begin
end;

procedure TScript76Script.Update(const SecondsPassed: Single);
var
  _i, _newLen: Integer;
  _fired: array of TScript76Script_JsTimer;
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
      TScript76Script_tkSayLater:
        begin
          if FSayTimer = _fired[_i].Id then
            FSayTimer := 0;
          JsSpeechSpeak(_fired[_i].Msg, 1.15);
        end;
      TScript76Script_tkDelayedBeep:
        begin
          JsAudioBeep(_fired[_i].Freq, _fired[_i].Dur, _fired[_i].WaveType, _fired[_i].Vol, _fired[_i].Pan, 0);
        end;
    end;
  end;
end;
procedure TScript76Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  if Scene <> nil then
    Scene.ListenPressRelease := True;
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript76Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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

procedure Tflowers7ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script61_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript61List);
    Prefix := 'Script61_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript61List, Idx + 1);
    CompiledScript61List[Idx] := TScript61Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script76_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript76List);
    Prefix := 'Script76_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript76List, Idx + 1);
    CompiledScript76List[Idx] := TScript76Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initflowers7Part0;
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
Group15 := TGroupNode.Create;
NavigationInfo16 := TNavigationInfoNode.Create;
Group15.FdChildren.Add(NavigationInfo16);
Background17 := TBackgroundNode.Create;
Background17.X3DName := 'background';
Background17.SetFrontUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
Background17.SetBackUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
Background17.SetLeftUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
Background17.SetRightUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
Background17.SetTopUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
Background17.SetBottomUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
Group15.FdChildren.Add(Background17);
Viewpoint18 := TViewpointNode.Create;
Viewpoint18.Description := 'Transparent rose';
Viewpoint18.Position := Vector3(0, 0, 40);
Group15.FdChildren.Add(Viewpoint18);
Transform19 := TTransformNode.Create;
Shape20 := TShapeNode.Create;
Appearance21 := TAppearanceNode.Create;
Material22 := TMaterialNode.Create;
Material22.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material22.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance21.Material := Material22;
end;

procedure Initflowers7Part1;
begin
ComposedCubeMapTexture23 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture23.X3DName := 'texture';
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.X3DName := 'frontShader';
ImageTexture24.SetUrl(['../resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png']);
ComposedCubeMapTexture23.Front := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.X3DName := 'backShader';
ImageTexture25.SetUrl(['../resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png']);
ComposedCubeMapTexture23.Back := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.X3DName := 'leftShader';
ImageTexture26.SetUrl(['../resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png']);
ComposedCubeMapTexture23.Left := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.X3DName := 'rightShader';
ImageTexture27.SetUrl(['../resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png']);
ComposedCubeMapTexture23.Right := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.X3DName := 'topShader';
ImageTexture28.SetUrl(['../resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png']);
ComposedCubeMapTexture23.Top := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.X3DName := 'bottomShader';
ImageTexture29.SetUrl(['../resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png']);
ComposedCubeMapTexture23.Bottom := ImageTexture29;
Appearance21.Texture := ComposedCubeMapTexture23;
ComposedShader30 := TComposedShaderNode.Create;
ComposedShader30.X3DName := 'x3dom';
ComposedShader30.Language := slGLSL;
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom_flowers_chromatic.vs']);
ComposedShader30.FdParts.Add(ShaderPart31);
ShaderPart32 := TShaderPartNode.Create;
ShaderPart32.ShaderType := stFragment;
ShaderPart32.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/common.fs']);
ComposedShader30.FdParts.Add(ShaderPart32);
FieldVal33 := TSFNode.CreateUndefined(ComposedShader30, True, 'cube');
ComposedShader30.AddCustomFieldOrEvent(FieldVal33);
FieldVal33.Value := ComposedCubeMapTexture23;
end;

procedure Initflowers7Part2;
begin
FieldVal35 := TSFVec3f.Create(ComposedShader30, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader30.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.Create(ComposedShader30, True, 'bias', 0.5);
ComposedShader30.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.Create(ComposedShader30, True, 'scale', 0.5);
ComposedShader30.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.Create(ComposedShader30, True, 'power', 2);
ComposedShader30.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.Create(ComposedShader30, True, 'a', 10);
ComposedShader30.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.Create(ComposedShader30, True, 'b', 1);
ComposedShader30.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.Create(ComposedShader30, True, 'c', 20);
ComposedShader30.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.Create(ComposedShader30, True, 'd', 20);
ComposedShader30.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.CreateUndefined(ComposedShader30, True, 'tdelta');
ComposedShader30.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFFloat.CreateUndefined(ComposedShader30, True, 'pdelta');
ComposedShader30.AddCustomFieldOrEvent(FieldVal44);
Appearance21.FdShaders.Add(ComposedShader30);
ComposedShader45 := TComposedShaderNode.Create;
ComposedShader45.X3DName := 'x_ite';
ComposedShader45.Language := slGLSL;
ShaderPart46 := TShaderPartNode.Create;
ShaderPart46.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ComposedShader45.FdParts.Add(ShaderPart46);
ShaderPart47 := TShaderPartNode.Create;
ShaderPart47.ShaderType := stFragment;
ShaderPart47.SetUrl(['https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ComposedShader45.FdParts.Add(ShaderPart47);
FieldVal48 := TSFNode.CreateUndefined(ComposedShader45, True, 'cube');
ComposedShader45.AddCustomFieldOrEvent(FieldVal48);
FieldVal48.Value := ComposedCubeMapTexture23;
FieldVal50 := TSFVec3f.Create(ComposedShader45, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader45.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFFloat.CreateEvent(ComposedShader45, 'bias', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateEvent(ComposedShader45, 'scale', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal52);
end;

procedure Initflowers7Part3;
begin
FieldVal53 := TSFFloat.CreateEvent(ComposedShader45, 'power', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateEvent(ComposedShader45, 'a', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFFloat.CreateEvent(ComposedShader45, 'b', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFFloat.CreateEvent(ComposedShader45, 'c', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TSFFloat.CreateEvent(ComposedShader45, 'd', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TSFFloat.CreateEvent(ComposedShader45, 'tdelta', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFFloat.CreateEvent(ComposedShader45, 'pdelta', True);
ComposedShader45.AddCustomFieldOrEvent(FieldVal59);
Appearance21.FdShaders.Add(ComposedShader45);
Shape20.Appearance := Appearance21;
Sphere60 := TSphereNode.Create;
Shape20.Geometry := Sphere60;
Transform19.FdChildren.Add(Shape20);
Group15.FdChildren.Add(Transform19);
Script61 := TScriptNode.Create;
Script61.X3DName := 'UrlSelector';
Script61.DirectOutput := True;
FieldVal62 := TMFString.Create(Script61, False, 'frontUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_front.png']);
Script61.AddCustomFieldOrEvent(FieldVal62);
FieldVal63 := TMFString.Create(Script61, False, 'backUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_back.png']);
Script61.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TMFString.Create(Script61, False, 'leftUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_left.png']);
Script61.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TMFString.Create(Script61, False, 'rightUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_right.png']);
Script61.AddCustomFieldOrEvent(FieldVal65);
FieldVal66 := TMFString.Create(Script61, False, 'topUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_top.png']);
Script61.AddCustomFieldOrEvent(FieldVal66);
FieldVal67 := TMFString.Create(Script61, False, 'bottomUrls', ['https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/beach_cross/beach_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/building_cross/building_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/campus_cross/campus_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/galileo_cross/galileo_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/grace_cross/grace_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/kitchen_cross/kitchen_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/rnl_cross/rnl_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/uffizi_cross/uffizi_bottom.png']);
Script61.AddCustomFieldOrEvent(FieldVal67);
FieldVal68 := TMFString.CreateUndefined(Script61, True, 'front');
Script61.AddCustomFieldOrEvent(FieldVal68);
FieldVal69 := TMFString.CreateUndefined(Script61, True, 'back');
Script61.AddCustomFieldOrEvent(FieldVal69);
FieldVal70 := TMFString.CreateUndefined(Script61, True, 'left');
end;

procedure Initflowers7Part4;
begin
Script61.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TMFString.CreateUndefined(Script61, True, 'right');
Script61.AddCustomFieldOrEvent(FieldVal71);
FieldVal72 := TMFString.CreateUndefined(Script61, True, 'top');
Script61.AddCustomFieldOrEvent(FieldVal72);
FieldVal73 := TMFString.CreateUndefined(Script61, True, 'bottom');
Script61.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFFloat.CreateEvent(Script61, 'set_fraction', True);
Script61.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFInt32.Create(Script61, True, 'old', -1);
Script61.AddCustomFieldOrEvent(FieldVal75);
Script61.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script61_set_fraction']);
Group15.FdChildren.Add(Script61);
Script76 := TScriptNode.Create;
Script76.X3DName := 'Animate';
Script76.DirectOutput := True;
FieldVal77 := TSFFloat.CreateEvent(Script76, 'set_fraction', True);
Script76.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFFloat.Create(Script76, True, 'a', 10);
Script76.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.Create(Script76, True, 'b', 1);
Script76.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(Script76, True, 'c', 20);
Script76.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFFloat.Create(Script76, True, 'd', 20);
Script76.AddCustomFieldOrEvent(FieldVal81);
FieldVal82 := TSFFloat.CreateUndefined(Script76, True, 'tdelta');
Script76.AddCustomFieldOrEvent(FieldVal82);
FieldVal83 := TSFFloat.CreateUndefined(Script76, True, 'pdelta');
Script76.AddCustomFieldOrEvent(FieldVal83);
Script76.SetUrl(['compiled:' + LineEnding +
  'set_fraction=Script76_set_fraction']);
Group15.FdChildren.Add(Script76);
TimeSensor84 := TTimeSensorNode.Create;
TimeSensor84.X3DName := 'TourTime';
TimeSensor84.CycleInterval := 5;
TimeSensor84.Loop := True;
Group15.FdChildren.Add(TimeSensor84);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
Group15.AddRoute(TimeSensor84.AnyEvent('fraction_changed', True), FieldVal77);
{ ROUTE Animate.a_changed TO x_ite.a }
end;

procedure Initflowers7Part5;
begin
Group15.AddRoute(FieldVal78.EventOut, FieldVal54);
{ ROUTE Animate.b_changed TO x_ite.b }
Group15.AddRoute(FieldVal79.EventOut, FieldVal55);
{ ROUTE Animate.c_changed TO x_ite.c }
Group15.AddRoute(FieldVal80.EventOut, FieldVal56);
{ ROUTE Animate.d_changed TO x_ite.d }
Group15.AddRoute(FieldVal81.EventOut, FieldVal57);
{ ROUTE Animate.pdelta_changed TO x_ite.pdelta }
Group15.AddRoute(FieldVal83.EventOut, FieldVal59);
{ ROUTE Animate.tdelta_changed TO x_ite.tdelta }
Group15.AddRoute(FieldVal82.EventOut, FieldVal58);
{ ROUTE Animate.a_changed TO x3dom.set_a }
Group15.AddRoute(FieldVal78.EventOut, FieldVal39.EventIn);
{ ROUTE Animate.b_changed TO x3dom.set_b }
Group15.AddRoute(FieldVal79.EventOut, FieldVal40.EventIn);
{ ROUTE Animate.c_changed TO x3dom.set_c }
Group15.AddRoute(FieldVal80.EventOut, FieldVal41.EventIn);
{ ROUTE Animate.d_changed TO x3dom.set_d }
Group15.AddRoute(FieldVal81.EventOut, FieldVal42.EventIn);
{ ROUTE Animate.pdelta_changed TO x3dom.set_pdelta }
Group15.AddRoute(FieldVal83.EventOut, FieldVal44.EventIn);
{ ROUTE Animate.tdelta_changed TO x3dom.set_tdelta }
Group15.AddRoute(FieldVal82.EventOut, FieldVal43.EventIn);
X3D0.AddChildren([Group15]);
end;

function Createflowers7: TX3DRootNode;
var
  Binder: Tflowers7ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript61List) do
    FreeAndNil(CompiledScript61List[_i]);
  SetLength(CompiledScript61List, 0);
  for _i := 0 to High(CompiledScript76List) do
    FreeAndNil(CompiledScript76List[_i]);
  SetLength(CompiledScript76List, 0);
  Initflowers7Part0;
  Initflowers7Part1;
  Initflowers7Part2;
  Initflowers7Part3;
  Initflowers7Part4;
  Initflowers7Part5;
  Binder := Tflowers7ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerflowers7Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  if Scene <> nil then Scene.ListenPressRelease := True;
  for _i := 0 to High(CompiledScript61List) do
  begin
    CompiledScript61List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript76List) do
  begin
    CompiledScript76List[_i].RegisterHandlers(Scene);
  end;
end;

procedure Detachflowers7Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript61List) do
  begin
    CompiledScript61List[_i].Detach;
    FreeAndNil(CompiledScript61List[_i]);
  end;
  SetLength(CompiledScript61List, 0);
  for _i := 0 to High(CompiledScript76List) do
  begin
    CompiledScript76List[_i].Detach;
    FreeAndNil(CompiledScript76List[_i]);
  end;
  SetLength(CompiledScript76List, 0);
end;

procedure Updateflowers7Scripts(const SecondsPassed: Single);
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript61List) do
    CompiledScript61List[_i].Update(SecondsPassed);
  for _i := 0 to High(CompiledScript76List) do
    CompiledScript76List[_i].Update(SecondsPassed);
end;

function HandleKeyflowers7Scripts(const AKey: String; const AShift: Boolean; const AAlt: Boolean; const ACtrl: Boolean): Boolean;
begin
  Result := False;
end;

finalization
  while Length(CompiledScript61List) > 0 do
  begin
    FreeAndNil(CompiledScript61List[High(CompiledScript61List)]);
    SetLength(CompiledScript61List, Length(CompiledScript61List) - 1);
  end;
  while Length(CompiledScript76List) > 0 do
  begin
    FreeAndNil(CompiledScript76List[High(CompiledScript76List)]);
    SetLength(CompiledScript76List, Length(CompiledScript76List) - 1);
  end;
end.
