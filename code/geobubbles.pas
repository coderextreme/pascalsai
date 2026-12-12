unit geobubbles;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Creategeobubbles: TX3DRootNode;
procedure RegistergeobubblesScripts(const Scene: TCastleSceneCore);
procedure DetachgeobubblesScripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime, CastleProjection;

type
  TScript17Script_MFVec3DoubleArray = array of TVector3Double;
  TScript17Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fval: Single;
    FField_val: TSFFloat;
    FBack_val: TSFFloat;
    FDirty_val: Boolean;
    Fpositions: TScript17Script_MFVec3DoubleArray;
    FField_positions: TMFVec3d;
    FBack_positions: TMFVec3d;
    FDirty_positions: Boolean;
    Fposition: TScript17Script_MFVec3DoubleArray;
    FField_position: TMFVec3d;
    FBack_position: TMFVec3d;
    FDirty_position: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_val: TSFFloat; const AField_positions: TMFVec3d; const AField_position: TMFVec3d);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Set_cycle(Value: TX3DField; const Time: TX3DTime);
  end;

  TgeobubblesScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

  TSafeGeoViewpointNode = class(TGeoViewpointNode)
  public
    class function ProjectionType: TProjectionType; override;
  end;

var
  X3D0: TX3DRootNode;
  Group7: TGroupNode;
  GeoViewpoint8: TGeoViewpointNode;
  Background9: TBackgroundNode;
  Transform10: TTransformNode;
  Shape11: TShapeNode;
  Appearance12: TAppearanceNode;
  Material13: TMaterialNode;
  Sphere14: TSphereNode;
  TimeSensor15: TTimeSensorNode;
  GeoPositionInterpolator16: TGeoPositionInterpolatorNode;
  Script17: TScriptNode;
  FieldVal18: TX3DEvent;
  FieldVal19: TSFFloat;
  FieldVal20: TMFVec3d;
  FieldVal21: TMFVec3d;
  CompiledScript17List: array of TScript17Script;

class function TSafeGeoViewpointNode.ProjectionType: TProjectionType;
begin
  Result := ptPerspective;
end;

constructor TScript17Script.Create(const AHandlerPrefix: String; const AField_val: TSFFloat; const AField_positions: TMFVec3d; const AField_position: TMFVec3d);
var
  _i: Integer;
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fval := 0.0;
  FField_val := nil;
  FBack_val := TSFFloat.Create(nil, False, 'val', 0.0);
  FDirty_val := False;
  Fpositions := nil;
  FField_positions := nil;
  FBack_positions := TMFVec3d.CreateUndefined(nil, False, 'positions');
  FDirty_positions := False;
  Fposition := nil;
  FField_position := nil;
  FBack_position := TMFVec3d.CreateUndefined(nil, False, 'position');
  FDirty_position := False;
  FField_val := AField_val;
  if AField_val <> nil then Fval := AField_val.Value;
  FField_positions := AField_positions;
  if AField_positions <> nil then
  begin
    SetLength(Fpositions, AField_positions.Items.Count);
    for _i := 0 to AField_positions.Items.Count - 1 do
      Fpositions[_i] := AField_positions.Items[_i];
  end;
  FField_position := AField_position;
  if AField_position <> nil then
  begin
    SetLength(Fposition, AField_position.Items.Count);
    for _i := 0 to AField_position.Items.Count - 1 do
      Fposition[_i] := AField_position.Items[_i];
  end;
end;

class function TScript17Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
begin
  Result := TScript17Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('val') as TSFFloat, AScriptNode.FieldOrEvent('positions') as TMFVec3d, AScriptNode.FieldOrEvent('position') as TMFVec3d);
end;

destructor TScript17Script.Destroy;
begin
  FreeAndNil(FBack_val);
  FreeAndNil(FBack_positions);
  FreeAndNil(FBack_position);
  inherited Destroy;
end;

procedure TScript17Script.Detach;
begin
end;

procedure TScript17Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_val then
  begin
    FDirty_val := False;
    if FField_val <> nil then
    begin
      FField_val.Value := Fval;
      FBack_val.Value := Fval;
      if (FField_val.ParentNode is TX3DNode) and (TX3DNode(FField_val.ParentNode).Scene <> nil) then
        FField_val.EventOut.Send(FBack_val, TX3DNode(FField_val.ParentNode).Scene.NextEventTime)
      else
        FField_val.EventOut.Send(FBack_val, Time);
    end;
  end;
  if FDirty_positions then
  begin
    FDirty_positions := False;
    if FField_positions <> nil then
    begin
      FField_positions.Items.Clear;
      FBack_positions.Items.Clear;
      for _i := 0 to High(Fpositions) do
      begin
        FField_positions.Items.Add(Fpositions[_i]);
        FBack_positions.Items.Add(Fpositions[_i]);
      end;
      if (FField_positions.ParentNode is TX3DNode) and (TX3DNode(FField_positions.ParentNode).Scene <> nil) then
        FField_positions.EventOut.Send(FBack_positions, TX3DNode(FField_positions.ParentNode).Scene.NextEventTime)
      else
        FField_positions.EventOut.Send(FBack_positions, Time);
    end;
  end;
  if FDirty_position then
  begin
    FDirty_position := False;
    if FField_position <> nil then
    begin
      FField_position.Items.Clear;
      FBack_position.Items.Clear;
      for _i := 0 to High(Fposition) do
      begin
        FField_position.Items.Add(Fposition[_i]);
        FBack_position.Items.Add(Fposition[_i]);
      end;
      if (FField_position.ParentNode is TX3DNode) and (TX3DNode(FField_position.ParentNode).Scene <> nil) then
        FField_position.EventOut.Send(FBack_position, TX3DNode(FField_position.ParentNode).Scene.NextEventTime)
      else
        FField_position.EventOut.Send(FBack_position, Time);
    end;
  end;
end;

procedure TScript17Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_cycle', {$ifdef FPC}@{$endif}Set_cycle);
end;

procedure TScript17Script.Set_cycle(Value: TX3DField; const Time: TX3DTime);
var
  cartesianMult: Integer;
  ov: Single;
  vc: Single;
begin
  cartesianMult := -150;
  ov := Fval;
  repeat
    Fval := Floor(Random * 2);
    FDirty_val := True;
    vc := Fval;
    if (Trunc(vc)) >= Length(Fpositions) then SetLength(Fpositions, (Trunc(vc)) + 1);
    Fpositions[Trunc(vc)] := Vector3Double(Round(Random * 2) * 0.0015708 * cartesianMult, Round(Random * 2) * 0.0015708 * cartesianMult, 4);
    FDirty_positions := True;
  until not (((Fpositions[Trunc(ov)].X = Fpositions[Trunc(vc)].X) and (Fpositions[Trunc(ov)].Y = Fpositions[Trunc(vc)].Y)) and (Fpositions[Trunc(ov)].Z = Fpositions[Trunc(vc)].Z));
  Fposition := nil;
  FDirty_position := True;
  if (0) >= Length(Fposition) then SetLength(Fposition, (0) + 1);
  Fposition[0] := Vector3Double(Fpositions[Trunc(ov)].X, Fpositions[Trunc(ov)].Y, Fpositions[Trunc(ov)].Z);
  FDirty_position := True;
  if (1) >= Length(Fposition) then SetLength(Fposition, (1) + 1);
  Fposition[1] := Vector3Double(Fpositions[Trunc(vc)].X, Fpositions[Trunc(vc)].Y, Fpositions[Trunc(vc)].Z);
  FDirty_position := True;
  FlushOutputs(Time);
end;

procedure TgeobubblesScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script17_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript17List);
    Prefix := 'Script17_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'set_cycle=' + Prefix + 'set_cycle']);
    SetLength(CompiledScript17List, Idx + 1);
    CompiledScript17List[Idx] := TScript17Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitgeobubblesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Geospatial'] := 1;
X3D0.Meta['title'] := 'geobubbles.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group7 := TGroupNode.Create;
GeoViewpoint8 := TSafeGeoViewpointNode.Create;
GeoViewpoint8.X3DName := 'Tour';
GeoViewpoint8.Description := 'Tour Views';
GeoViewpoint8.Position := Vector3(0.000660992687557563, 0.000909807312646859, 3.99999611545354);
Group7.FdChildren.Add(GeoViewpoint8);
Background9 := TBackgroundNode.Create;
Background9.SetFrontUrl(['../resources/images/FR.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/FR.png']);
Background9.SetBackUrl(['../resources/images/BK.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/BK.png']);
Background9.SetLeftUrl(['../resources/images/LF.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/LF.png']);
Background9.SetRightUrl(['../resources/images/RT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/RT.png']);
Background9.SetTopUrl(['../resources/images/TP.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/TP.png']);
Background9.SetBottomUrl(['../resources/images/BT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/BT.png']);
Group7.FdChildren.Add(Background9);
Transform10 := TTransformNode.Create;
Shape11 := TShapeNode.Create;
Appearance12 := TAppearanceNode.Create;
Material13 := TMaterialNode.Create;
Material13.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material13.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance12.Material := Material13;
Shape11.Appearance := Appearance12;
Sphere14 := TSphereNode.Create;
Shape11.Geometry := Sphere14;
Transform10.FdChildren.Add(Shape11);
Group7.FdChildren.Add(Transform10);
TimeSensor15 := TTimeSensorNode.Create;
TimeSensor15.X3DName := 'TourTime';
TimeSensor15.CycleInterval := 5;
TimeSensor15.Loop := True;
Group7.FdChildren.Add(TimeSensor15);
end;

procedure InitgeobubblesPart1;
begin
GeoPositionInterpolator16 := TGeoPositionInterpolatorNode.Create;
GeoPositionInterpolator16.X3DName := 'TourPosition';
GeoPositionInterpolator16.SetKey([0, 1]);
GeoPositionInterpolator16.SetKeyValue([Vector3Double(0.0015708, 0, 4), Vector3Double(0, 0.0015708, 4)]);
Group7.FdChildren.Add(GeoPositionInterpolator16);
Script17 := TScriptNode.Create;
Script17.X3DName := 'RandomTourTime';
FieldVal18 := TSFTime.CreateEvent(Script17, 'set_cycle', True);
Script17.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TSFFloat.CreateUndefined(Script17, True, 'val');
Script17.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TMFVec3d.Create(Script17, True, 'positions', [Vector3Double(0.0015708, 0, 4), Vector3Double(0, 0.0015708, 4)]);
Script17.AddCustomFieldOrEvent(FieldVal20);
FieldVal21 := TMFVec3d.Create(Script17, True, 'position', [Vector3Double(0.0015708, 0, 4), Vector3Double(0, 0.0015708, 4)]);
Script17.AddCustomFieldOrEvent(FieldVal21);
Script17.SetUrl(['compiled:' + LineEnding +
  'set_cycle=Script17_set_cycle']);
Group7.FdChildren.Add(Script17);
{ ROUTE TourTime.cycleTime TO RandomTourTime.set_cycle }
Group7.AddRoute(TimeSensor15.EventCycleTime, FieldVal18);
{ ROUTE RandomTourTime.position_changed TO TourPosition.set_keyValue }
Group7.AddRoute(FieldVal21.EventOut, GeoPositionInterpolator16.FdKeyValue.EventIn);
{ ROUTE TourTime.fraction_changed TO TourPosition.set_fraction }
Group7.AddRoute(TimeSensor15.AnyEvent('fraction_changed', True), GeoPositionInterpolator16.EventSet_fraction);
{ ROUTE TourPosition.geovalue_changed TO Tour.set_position }
Group7.AddRoute(GeoPositionInterpolator16.AnyEvent('geovalue_changed', True), GeoViewpoint8.FdPosition.EventIn);
X3D0.AddChildren([Group7]);
end;

function Creategeobubbles: TX3DRootNode;
var
  Binder: TgeobubblesScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    FreeAndNil(CompiledScript17List[_i]);
  SetLength(CompiledScript17List, 0);
  InitgeobubblesPart0;
  InitgeobubblesPart1;
  Binder := TgeobubblesScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegistergeobubblesScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachgeobubblesScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].Detach;
    FreeAndNil(CompiledScript17List[_i]);
  end;
  SetLength(CompiledScript17List, 0);
end;

finalization
  while Length(CompiledScript17List) > 0 do
  begin
    FreeAndNil(CompiledScript17List[High(CompiledScript17List)]);
    SetLength(CompiledScript17List, Length(CompiledScript17List) - 1);
  end;
end.
