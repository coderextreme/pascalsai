unit arc2;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createarc2: TX3DRootNode;
procedure Registerarc2Scripts(const Scene: TCastleSceneCore);
procedure Detacharc2Scripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime;

type
  TScript16Script_MFVec3Array = array of TVector3;
  TScript16Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fold: TVector3;
    FField_old: TSFVec3f;
    FBack_old: TSFVec3f;
    FDirty_old: Boolean;
    FkeyValue: TScript16Script_MFVec3Array;
    FField_keyValue: TMFVec3f;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AField_old: TSFVec3f; const AField_keyValue: TMFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript16Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript29Script_MFVec3Array = array of TVector3;
  TScript29Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fold: TVector3;
    FField_old: TSFVec3f;
    FBack_old: TSFVec3f;
    FDirty_old: Boolean;
    FkeyValue: TScript29Script_MFVec3Array;
    FField_keyValue: TMFVec3f;
    FBack_keyValue: TMFVec3f;
    FDirty_keyValue: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AField_old: TSFVec3f; const AField_keyValue: TMFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript29Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Set_location(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript41Script_Rec0 = record
    scale: TVector3;
    translation: TVector3;
    rotation: TVector4;
  end;
  TScript41Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fstartnode: TX3DNode;
    Fendnode: TX3DNode;
    FtransC1: TX3DNode;
    FrotscaleC1: TX3DNode;
    procedure FlushOutputs(const Time: TX3DTime);
    function RotationBetweenVectors(const V1, V2: TVector3): TVector4;
    procedure SendNodeVec3(const Node: TX3DNode; const EventName: String; const Val: TVector3; const Time: TX3DTime);
    procedure SendNodeVec4(const Node: TX3DNode; const EventName: String; const Val: TVector4; const Time: TX3DTime);
    function GetNodeVec3(const Node: TX3DNode; const FieldName: String): TVector3;
    function MakeRec0(const A_scale: TVector3; const A_translation: TVector3; const A_rotation: TVector4): TScript41Script_Rec0;
  public
    constructor Create(const AHandlerPrefix: String; const AField_startnode: TSFNode; const AField_endnode: TSFNode; const AField_transC1: TSFNode; const AField_rotscaleC1: TSFNode);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    function Recompute(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime): TScript41Script_Rec0;
    procedure Recompute_and_route(const startpoint: TVector3; const endpoint: TVector3; const Time: TX3DTime);
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_startpoint(Value: TX3DField; const Time: TX3DTime);
    procedure Set_endpoint(Value: TX3DField; const Time: TX3DTime);
  end;

  Tarc2ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  Viewpoint7: TViewpointNode;
  Background8: TBackgroundNode;
  Transform9: TTransformNode;
  Transform10: TTransformNode;
  Shape11: TShapeNode;
  Appearance12: TAppearanceNode;
  Material13: TMaterialNode;
  Sphere14: TSphereNode;
  PositionInterpolator15: TPositionInterpolatorNode;
  Script16: TScriptNode;
  FieldVal17: TSFVec3f;
  FieldVal18: TSFVec3f;
  FieldVal19: TX3DEvent;
  FieldVal20: TMFVec3f;
  CompiledScript16List: array of TScript16Script;
  TimeSensor21: TTimeSensorNode;
  Transform22: TTransformNode;
  Transform23: TTransformNode;
  Shape24: TShapeNode;
  Appearance25: TAppearanceNode;
  Material26: TMaterialNode;
  Sphere27: TSphereNode;
  PositionInterpolator28: TPositionInterpolatorNode;
  Script29: TScriptNode;
  FieldVal30: TSFVec3f;
  FieldVal31: TSFVec3f;
  FieldVal32: TX3DEvent;
  FieldVal33: TMFVec3f;
  CompiledScript29List: array of TScript29Script;
  TimeSensor34: TTimeSensorNode;
  Transform35: TTransformNode;
  Transform36: TTransformNode;
  Shape37: TShapeNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Cylinder40: TCylinderNode;
  Script41: TScriptNode;
  FieldVal42: TSFNode;
  FieldVal44: TSFNode;
  FieldVal46: TSFNode;
  FieldVal48: TSFNode;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  CompiledScript41List: array of TScript41Script;

constructor TScript16Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AField_old: TSFVec3f; const AField_keyValue: TMFVec3f);
var
  _i: Integer;
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fold := Vector3(0, 0, 0);
  FField_old := nil;
  FBack_old := TSFVec3f.Create(nil, False, 'old', Vector3(0, 0, 0));
  FDirty_old := False;
  FkeyValue := nil;
  FField_keyValue := nil;
  FBack_keyValue := TMFVec3f.CreateUndefined(nil, False, 'keyValue');
  FDirty_keyValue := False;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
  FField_keyValue := AField_keyValue;
  if AField_keyValue <> nil then
  begin
    SetLength(FkeyValue, AField_keyValue.Items.Count);
    for _i := 0 to AField_keyValue.Items.Count - 1 do
      FkeyValue[_i] := AField_keyValue.Items[_i];
  end;
end;

class function TScript16Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript16Script;
begin
  Result := TScript16Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.FieldOrEvent('keyValue') as TMFVec3f);
end;

destructor TScript16Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_old);
  FreeAndNil(FBack_keyValue);
  inherited Destroy;
end;

procedure TScript16Script.Detach;
begin
end;

procedure TScript16Script.FlushOutputs(const Time: TX3DTime);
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

procedure TScript16Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript16Script.Set_location(Value: TX3DField; const Time: TX3DTime);
begin
  Fold := Ftranslation;
  FDirty_old := True;
  Ftranslation := Vector3(Random * 10 - 5, Random * 10 - 5, Random * 10 - 5);
  FDirty_translation := True;
  FkeyValue := [Fold, Ftranslation];
  FDirty_keyValue := True;
  FlushOutputs(Time);
end;

constructor TScript29Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AField_old: TSFVec3f; const AField_keyValue: TMFVec3f);
var
  _i: Integer;
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fold := Vector3(0, 0, 0);
  FField_old := nil;
  FBack_old := TSFVec3f.Create(nil, False, 'old', Vector3(0, 0, 0));
  FDirty_old := False;
  FkeyValue := nil;
  FField_keyValue := nil;
  FBack_keyValue := TMFVec3f.CreateUndefined(nil, False, 'keyValue');
  FDirty_keyValue := False;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_old := AField_old;
  if AField_old <> nil then Fold := AField_old.Value;
  FField_keyValue := AField_keyValue;
  if AField_keyValue <> nil then
  begin
    SetLength(FkeyValue, AField_keyValue.Items.Count);
    for _i := 0 to AField_keyValue.Items.Count - 1 do
      FkeyValue[_i] := AField_keyValue.Items[_i];
  end;
end;

class function TScript29Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript29Script;
begin
  Result := TScript29Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('old') as TSFVec3f, AScriptNode.FieldOrEvent('keyValue') as TMFVec3f);
end;

destructor TScript29Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_old);
  FreeAndNil(FBack_keyValue);
  inherited Destroy;
end;

procedure TScript29Script.Detach;
begin
end;

procedure TScript29Script.FlushOutputs(const Time: TX3DTime);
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

procedure TScript29Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_location', {$ifdef FPC}@{$endif}Set_location);
end;

procedure TScript29Script.Set_location(Value: TX3DField; const Time: TX3DTime);
begin
  Fold := Ftranslation;
  FDirty_old := True;
  Ftranslation := Vector3(Random * 10 - 5, Random * 10 - 5, Random * 10 - 5);
  FDirty_translation := True;
  FkeyValue := [Fold, Ftranslation];
  FDirty_keyValue := True;
  FlushOutputs(Time);
end;

constructor TScript41Script.Create(const AHandlerPrefix: String; const AField_startnode: TSFNode; const AField_endnode: TSFNode; const AField_transC1: TSFNode; const AField_rotscaleC1: TSFNode);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fstartnode := nil;
  Fendnode := nil;
  FtransC1 := nil;
  FrotscaleC1 := nil;
  if AField_startnode <> nil then Fstartnode := AField_startnode.Value;
  if AField_endnode <> nil then Fendnode := AField_endnode.Value;
  if AField_transC1 <> nil then FtransC1 := AField_transC1.Value;
  if AField_rotscaleC1 <> nil then FrotscaleC1 := AField_rotscaleC1.Value;
end;

class function TScript41Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript41Script;
begin
  Result := TScript41Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('startnode') as TSFNode, AScriptNode.FieldOrEvent('endnode') as TSFNode, AScriptNode.FieldOrEvent('transC1') as TSFNode, AScriptNode.FieldOrEvent('rotscaleC1') as TSFNode);
end;

destructor TScript41Script.Destroy;
begin
  inherited Destroy;
end;

procedure TScript41Script.Detach;
begin
end;

procedure TScript41Script.FlushOutputs(const Time: TX3DTime);
begin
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
  if E is TSFVec3fEvent then
    TSFVec3fEvent(E).Send(Val, Time)
  else if E is TSFColorEvent then
    TSFColorEvent(E).Send(Val, Time);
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
  if E is TSFVec4fEvent then
    TSFVec4fEvent(E).Send(Val, Time)
  else if E is TSFRotationEvent then
    TSFRotationEvent(E).Send(Val, Time)
  else if E is TSFColorRGBAEvent then
    TSFColorRGBAEvent(E).Send(Val, Time);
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
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_startpoint', {$ifdef FPC}@{$endif}Set_startpoint);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_endpoint', {$ifdef FPC}@{$endif}Set_endpoint);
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
  SendNodeVec3(FtransC1, 'translation', trafo.translation, Time);
  SendNodeVec4(FrotscaleC1, 'rotation', trafo.rotation, Time);
  SendNodeVec3(FrotscaleC1, 'scale', trafo.scale, Time);
end;

procedure TScript41Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), GetNodeVec3(Fendnode, 'translation'), Time);
end;

procedure TScript41Script.Set_startpoint(Value: TX3DField; const Time: TX3DTime);
begin
  Recompute_and_route((Value as TSFVec3f).Value, GetNodeVec3(Fendnode, 'translation'), Time);
end;

procedure TScript41Script.Set_endpoint(Value: TX3DField; const Time: TX3DTime);
begin
  Recompute_and_route(GetNodeVec3(Fstartnode, 'translation'), (Value as TSFVec3f).Value, Time);
end;

procedure Tarc2ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script16_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript16List);
    Prefix := 'Script16_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location']);
    SetLength(CompiledScript16List, Idx + 1);
    CompiledScript16List[Idx] := TScript16Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script29_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript29List);
    Prefix := 'Script29_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_location=' + Prefix + 'set_location']);
    SetLength(CompiledScript29List, Idx + 1);
    CompiledScript29List[Idx] := TScript29Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script41_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript41List);
    Prefix := 'Script41_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_startpoint=' + Prefix + 'set_startpoint' + LineEnding +
      'set_endpoint=' + Prefix + 'set_endpoint']);
    SetLength(CompiledScript41List, Idx + 1);
    CompiledScript41List[Idx] := TScript41Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initarc2Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'arc2.x3d';
X3D0.Meta['creator'] := 'Lost, Doug Sanden I think';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
Viewpoint7 := TViewpointNode.Create;
Viewpoint7.Description := 'Only Viewpoint';
Viewpoint7.Position := Vector3(0, 0, 5);
Group6.FdChildren.Add(Viewpoint7);
Background8 := TBackgroundNode.Create;
Background8.SetSkyColor([Vector3(0.4, 0.4, 0.4)]);
Group6.FdChildren.Add(Background8);
Transform9 := TTransformNode.Create;
Transform9.X3DName := 'G1';
Transform10 := TTransformNode.Create;
Transform10.X3DName := 'DECLpoint_INSTANCE_node';
Transform10.Translation := Vector3(0, 0.9600002, 0);
Shape11 := TShapeNode.Create;
Appearance12 := TAppearanceNode.Create;
Material13 := TMaterialNode.Create;
Material13.DiffuseColor := Vector3(1, 0, 0);
Appearance12.Material := Material13;
Shape11.Appearance := Appearance12;
Sphere14 := TSphereNode.Create;
Sphere14.Radius := 0.1;
Shape11.Geometry := Sphere14;
Transform10.FdChildren.Add(Shape11);
PositionInterpolator15 := TPositionInterpolatorNode.Create;
PositionInterpolator15.X3DName := 'DECLpoint_INSTANCE_PI1';
PositionInterpolator15.SetKey([0, 1]);
PositionInterpolator15.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform10.FdChildren.Add(PositionInterpolator15);
Script16 := TScriptNode.Create;
Script16.X3DName := 'DECLpoint_INSTANCE_MB1';
FieldVal17 := TSFVec3f.CreateUndefined(Script16, True, 'translation');
Script16.AddCustomFieldOrEvent(FieldVal17);
end;

procedure Initarc2Part1;
begin
FieldVal18 := TSFVec3f.CreateUndefined(Script16, True, 'old');
Script16.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TSFTime.CreateEvent(Script16, 'set_location', True);
Script16.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TMFVec3f.Create(Script16, True, 'keyValue', [Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Script16.AddCustomFieldOrEvent(FieldVal20);
Script16.SetUrl(['compiled:' + LineEnding +
  'set_location=Script16_set_location']);
Transform10.FdChildren.Add(Script16);
TimeSensor21 := TTimeSensorNode.Create;
TimeSensor21.X3DName := 'DECLpoint_INSTANCE_CL1';
TimeSensor21.CycleInterval := 3;
TimeSensor21.Loop := True;
Transform10.FdChildren.Add(TimeSensor21);
Transform9.FdChildren.Add(Transform10);
Group6.FdChildren.Add(Transform9);
Transform22 := TTransformNode.Create;
Transform22.X3DName := 'G2';
Transform23 := TTransformNode.Create;
Transform23.X3DName := 'DECLpoint_INSTANCE1000_node';
Transform23.Translation := Vector3(0, 0.9600002, 0);
Shape24 := TShapeNode.Create;
Appearance25 := TAppearanceNode.Create;
Material26 := TMaterialNode.Create;
Material26.DiffuseColor := Vector3(1, 0, 0);
Appearance25.Material := Material26;
Shape24.Appearance := Appearance25;
Sphere27 := TSphereNode.Create;
Sphere27.Radius := 0.1;
Shape24.Geometry := Sphere27;
Transform23.FdChildren.Add(Shape24);
PositionInterpolator28 := TPositionInterpolatorNode.Create;
PositionInterpolator28.X3DName := 'DECLpoint_INSTANCE1000_PI1';
PositionInterpolator28.SetKey([0, 1]);
PositionInterpolator28.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Transform23.FdChildren.Add(PositionInterpolator28);
Script29 := TScriptNode.Create;
Script29.X3DName := 'DECLpoint_INSTANCE1000_MB1';
FieldVal30 := TSFVec3f.CreateUndefined(Script29, True, 'translation');
Script29.AddCustomFieldOrEvent(FieldVal30);
FieldVal31 := TSFVec3f.CreateUndefined(Script29, True, 'old');
end;

procedure Initarc2Part2;
begin
Script29.AddCustomFieldOrEvent(FieldVal31);
FieldVal32 := TSFTime.CreateEvent(Script29, 'set_location', True);
Script29.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TMFVec3f.Create(Script29, True, 'keyValue', [Vector3(0, 0, 0), Vector3(0, 5, 0)]);
Script29.AddCustomFieldOrEvent(FieldVal33);
Script29.SetUrl(['compiled:' + LineEnding +
  'set_location=Script29_set_location']);
Transform23.FdChildren.Add(Script29);
TimeSensor34 := TTimeSensorNode.Create;
TimeSensor34.X3DName := 'DECLpoint_INSTANCE1000_CL1';
TimeSensor34.CycleInterval := 3;
TimeSensor34.Loop := True;
Transform23.FdChildren.Add(TimeSensor34);
Transform22.FdChildren.Add(Transform23);
Group6.FdChildren.Add(Transform22);
Transform35 := TTransformNode.Create;
Transform35.X3DName := 'transC1';
Transform36 := TTransformNode.Create;
Transform36.X3DName := 'rotscaleC1';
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
Group6.FdChildren.Add(Transform35);
Script41 := TScriptNode.Create;
Script41.X3DName := 'DECLx3dconnector_connector1_S1';
FieldVal42 := TSFNode.CreateUndefined(Script41, False, 'startnode');
Script41.AddCustomFieldOrEvent(FieldVal42);
FieldVal42.Value := Transform9;
FieldVal44 := TSFNode.CreateUndefined(Script41, False, 'endnode');
Script41.AddCustomFieldOrEvent(FieldVal44);
FieldVal44.Value := Transform22;
FieldVal46 := TSFNode.CreateUndefined(Script41, False, 'transC1');
end;

procedure Initarc2Part3;
begin
Script41.AddCustomFieldOrEvent(FieldVal46);
FieldVal46.Value := Transform35;
FieldVal48 := TSFNode.CreateUndefined(Script41, False, 'rotscaleC1');
Script41.AddCustomFieldOrEvent(FieldVal48);
FieldVal48.Value := Transform36;
FieldVal50 := TSFVec3f.CreateEvent(Script41, 'set_startpoint', True);
Script41.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFVec3f.CreateEvent(Script41, 'set_endpoint', True);
Script41.AddCustomFieldOrEvent(FieldVal51);
Script41.SetUrl(['compiled:' + LineEnding +
  'initialize=Script41_initialize' + LineEnding +
  'set_startpoint=Script41_set_startpoint' + LineEnding +
  'set_endpoint=Script41_set_endpoint']);
Group6.FdChildren.Add(Script41);
{ ROUTE DECLpoint_INSTANCE_CL1.cycleTime TO DECLpoint_INSTANCE_MB1.set_location }
Group6.AddRoute(TimeSensor21.EventCycleTime, FieldVal19);
{ ROUTE DECLpoint_INSTANCE_CL1.fraction_changed TO DECLpoint_INSTANCE_PI1.set_fraction }
Group6.AddRoute(TimeSensor21.AnyEvent('fraction_changed', True), PositionInterpolator15.EventSet_fraction);
{ ROUTE DECLpoint_INSTANCE_MB1.keyValue_changed TO DECLpoint_INSTANCE_PI1.set_keyValue }
Group6.AddRoute(FieldVal20.EventOut, PositionInterpolator15.FdKeyValue.EventIn);
{ ROUTE DECLpoint_INSTANCE_PI1.value_changed TO DECLpoint_INSTANCE_node.set_translation }
Group6.AddRoute(PositionInterpolator15.AnyEvent('value_changed', True), Transform10.FdTranslation.EventIn);
{ ROUTE DECLpoint_INSTANCE_MB1.translation_changed TO DECLpoint_INSTANCE_node.set_translation }
Group6.AddRoute(FieldVal17.EventOut, Transform10.FdTranslation.EventIn);
{ ROUTE DECLpoint_INSTANCE1000_CL1.cycleTime TO DECLpoint_INSTANCE1000_MB1.set_location }
Group6.AddRoute(TimeSensor34.EventCycleTime, FieldVal32);
{ ROUTE DECLpoint_INSTANCE1000_CL1.fraction_changed TO DECLpoint_INSTANCE1000_PI1.set_fraction }
Group6.AddRoute(TimeSensor34.AnyEvent('fraction_changed', True), PositionInterpolator28.EventSet_fraction);
{ ROUTE DECLpoint_INSTANCE1000_MB1.keyValue_changed TO DECLpoint_INSTANCE1000_PI1.set_keyValue }
Group6.AddRoute(FieldVal33.EventOut, PositionInterpolator28.FdKeyValue.EventIn);
{ ROUTE DECLpoint_INSTANCE1000_PI1.value_changed TO DECLpoint_INSTANCE1000_node.set_translation }
Group6.AddRoute(PositionInterpolator28.AnyEvent('value_changed', True), Transform23.FdTranslation.EventIn);
{ ROUTE DECLpoint_INSTANCE1000_MB1.translation_changed TO DECLpoint_INSTANCE1000_node.set_translation }
Group6.AddRoute(FieldVal30.EventOut, Transform23.FdTranslation.EventIn);
{ ROUTE G1.translation_changed TO DECLx3dconnector_connector1_S1.set_startpoint }
Group6.AddRoute(Transform9.AnyEvent('translation_changed', True), FieldVal50);
{ ROUTE G2.translation_changed TO DECLx3dconnector_connector1_S1.set_endpoint }
Group6.AddRoute(Transform22.AnyEvent('translation_changed', True), FieldVal51);
X3D0.AddChildren([Group6]);
end;

function Createarc2: TX3DRootNode;
var
  Binder: Tarc2ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript16List) do
    FreeAndNil(CompiledScript16List[_i]);
  SetLength(CompiledScript16List, 0);
  for _i := 0 to High(CompiledScript29List) do
    FreeAndNil(CompiledScript29List[_i]);
  SetLength(CompiledScript29List, 0);
  for _i := 0 to High(CompiledScript41List) do
    FreeAndNil(CompiledScript41List[_i]);
  SetLength(CompiledScript41List, 0);
  Initarc2Part0;
  Initarc2Part1;
  Initarc2Part2;
  Initarc2Part3;
  Binder := Tarc2ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerarc2Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript16List) do
  begin
    CompiledScript16List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript29List) do
  begin
    CompiledScript29List[_i].RegisterHandlers(Scene);
  end;
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript41List[_i].Initialized) then
      CompiledScript41List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detacharc2Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript16List) do
  begin
    CompiledScript16List[_i].Detach;
    FreeAndNil(CompiledScript16List[_i]);
  end;
  SetLength(CompiledScript16List, 0);
  for _i := 0 to High(CompiledScript29List) do
  begin
    CompiledScript29List[_i].Detach;
    FreeAndNil(CompiledScript29List[_i]);
  end;
  SetLength(CompiledScript29List, 0);
  for _i := 0 to High(CompiledScript41List) do
  begin
    CompiledScript41List[_i].Detach;
    FreeAndNil(CompiledScript41List[_i]);
  end;
  SetLength(CompiledScript41List, 0);
end;

finalization
  while Length(CompiledScript16List) > 0 do
  begin
    FreeAndNil(CompiledScript16List[High(CompiledScript16List)]);
    SetLength(CompiledScript16List, Length(CompiledScript16List) - 1);
  end;
  while Length(CompiledScript29List) > 0 do
  begin
    FreeAndNil(CompiledScript29List[High(CompiledScript29List)]);
    SetLength(CompiledScript29List, Length(CompiledScript29List) - 1);
  end;
  while Length(CompiledScript41List) > 0 do
  begin
    FreeAndNil(CompiledScript41List[High(CompiledScript41List)]);
    SetLength(CompiledScript41List, Length(CompiledScript41List) - 1);
  end;
end.
