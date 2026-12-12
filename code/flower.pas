unit flower;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createflower: TX3DRootNode;
procedure RegisterflowerScripts(const Scene: TCastleSceneCore);
procedure DetachflowerScripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime;

type
  TScript17Script_MFVec3Array = array of TVector3;
  TScript17Script_MFInt32Array = array of Int32;
  TScript17Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fcoordinates: TScript17Script_MFVec3Array;
    FEvent_coordinates: TX3DEvent;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript17Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fe: Integer;
    Ff: Integer;
    Fg: Integer;
    Fh: Integer;
    Fresolution: Integer;
    Ft: Single;
    Fp: Single;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent; const AEvent_coordIndexes: TX3DEvent);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure GenerateCoordinates(const resolution: Integer; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TflowerScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  NavigationInfo7: TNavigationInfoNode;
  DirectionalLight8: TDirectionalLightNode;
  Background9: TBackgroundNode;
  Viewpoint10: TViewpointNode;
  Transform11: TTransformNode;
  Shape12: TShapeNode;
  Appearance13: TAppearanceNode;
  Material14: TMaterialNode;
  IndexedFaceSet15: TIndexedFaceSetNode;
  Coordinate16: TCoordinateNode;
  Script17: TScriptNode;
  FieldVal18: TX3DEvent;
  FieldVal19: TX3DEvent;
  FieldVal20: TX3DEvent;
  CompiledScript17List: array of TScript17Script;
  TimeSensor21: TTimeSensorNode;

constructor TScript17Script.Create(const AHandlerPrefix: String; const AEvent_coordinates: TX3DEvent; const AEvent_coordIndexes: TX3DEvent);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fcoordinates := nil;
  FEvent_coordinates := nil;
  FBack_coordinates := TMFVec3f.CreateUndefined(nil, False, 'coordinates');
  FDirty_coordinates := False;
  FcoordIndexes := nil;
  FEvent_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fe := 0;
  Ff := 0;
  Fg := 0;
  Fh := 0;
  Fresolution := 0;
  Ft := 0.0;
  Fp := 0.0;
  FEvent_coordinates := AEvent_coordinates;
  FEvent_coordIndexes := AEvent_coordIndexes;
  Fe := 5;
  Ff := 5;
  Fg := 5;
  Fh := 5;
  Fresolution := 100;
  Ft := 0;
  Fp := 0;
end;

class function TScript17Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript17Script;
begin
  Result := TScript17Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('coordinates'), AScriptNode.AnyEvent('coordIndexes'));
end;

destructor TScript17Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  inherited Destroy;
end;

procedure TScript17Script.Detach;
begin
end;

procedure TScript17Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_coordinates then
  begin
    FDirty_coordinates := False;
    if FEvent_coordinates <> nil then
    begin
      FBack_coordinates.Items.Clear;
      for _i := 0 to High(Fcoordinates) do
        FBack_coordinates.Items.Add(Fcoordinates[_i]);
      FEvent_coordinates.Send(FBack_coordinates, Time);
    end;
  end;
  if FDirty_coordIndexes then
  begin
    FDirty_coordIndexes := False;
    if FEvent_coordIndexes <> nil then
    begin
      FBack_coordIndexes.Items.Clear;
      for _i := 0 to High(FcoordIndexes) do
        FBack_coordIndexes.Items.Add(FcoordIndexes[_i]);
      FEvent_coordIndexes.Send(FBack_coordIndexes, Time);
    end;
  end;
end;

procedure TScript17Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript17Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  localci: TScript17Script_MFInt32Array;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
begin
  FScriptInitialized := True;
  GenerateCoordinates(Fresolution, Time);
  localci := nil;
  arrIndex := 0;
  for i := 0 to (Fresolution - 1) - 1 do
  begin
    for j := 0 to (Fresolution - 1) - 1 do
    begin
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := i * Fresolution + j;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := i * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := (i + 1) * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := (i + 1) * Fresolution + j;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := -1;
      arrIndex := arrIndex + 1;
    end;
  end;
  FcoordIndexes := localci;
  FDirty_coordIndexes := True;
  FlushOutputs(Time);
end;

procedure TScript17Script.GenerateCoordinates(const resolution: Integer; const Time: TX3DTime);
var
  theta: Single;
  phi: Single;
  delta: Single;
  localc: TScript17Script_MFVec3Array;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
  rho: Single;
begin
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (resolution - 1);
  localc := nil;
  arrIndex := 0;
  for i := 0 to (resolution) - 1 do
  begin
    for j := 0 to (resolution) - 1 do
    begin
      rho := Fe + Ff * Cos(Fg * theta) * Cos(Fh * phi);
      if (Trunc(arrIndex)) >= Length(localc) then SetLength(localc, (Trunc(arrIndex)) + 1);
      localc[Trunc(arrIndex)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      arrIndex := arrIndex + 1;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := localc;
  FDirty_coordinates := True;
end;

procedure TScript17Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  choice: Integer;
begin
  Ft := Ft + (0.5);
  Fp := Fp + (0.5);
  choice := Floor(Random * 4);
  case choice of
    0:
    begin
      Fe := Fe + (Floor(Random * 2) * 2 - 1);
    end;
    1:
    begin
      Ff := Ff + (Floor(Random * 2) * 2 - 1);
    end;
    2:
    begin
      Fg := Fg + (Floor(Random * 2) * 2 - 1);
    end;
    3:
    begin
      Fh := Fh + (Floor(Random * 2) * 2 - 1);
    end;
  end;
  if Ff < 1 then
  begin
    Ff := 10;
  end;
  if Fg < 1 then
  begin
    Fg := 4;
  end;
  if Fh < 1 then
  begin
    Fh := 4;
  end;
  GenerateCoordinates(Fresolution, Time);
  FlushOutputs(Time);
end;

procedure TflowerScriptBinder.BindNode(Node: TX3DNode);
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
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript17List, Idx + 1);
    CompiledScript17List[Idx] := TScript17Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitflowerPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'flower.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
NavigationInfo7 := TNavigationInfoNode.Create;
Group6.FdChildren.Add(NavigationInfo7);
DirectionalLight8 := TDirectionalLightNode.Create;
DirectionalLight8.Intensity := 0.5;
DirectionalLight8.Direction := Vector3(0, -0.8, -0.2);
Group6.FdChildren.Add(DirectionalLight8);
Background9 := TBackgroundNode.Create;
Background9.SetSkyColor([Vector3(1, 1, 1)]);
Group6.FdChildren.Add(Background9);
Viewpoint10 := TViewpointNode.Create;
Viewpoint10.Description := 'One mathematical orbital';
Viewpoint10.Position := Vector3(0, 0, 50);
Group6.FdChildren.Add(Viewpoint10);
Transform11 := TTransformNode.Create;
Transform11.Translation := Vector3(0, -1, 1);
Transform11.Rotation := Vector4(0, 1, 0, 3.1415926);
Transform11.Scale := Vector3(1.5, 1.5, 1.5);
Shape12 := TShapeNode.Create;
Appearance13 := TAppearanceNode.Create;
Material14 := TMaterialNode.Create;
Material14.DiffuseColor := Vector3(0.9, 0.3, 0.3);
Material14.SpecularColor := Vector3(0.8, 0.8, 0.8);
Material14.Shininess := 0.145;
Material14.Transparency := 0.1;
Appearance13.Material := Material14;
Shape12.Appearance := Appearance13;
IndexedFaceSet15 := TIndexedFaceSetNode.Create;
IndexedFaceSet15.X3DName := 'Orbit';
IndexedFaceSet15.Ccw := False;
IndexedFaceSet15.Convex := False;
IndexedFaceSet15.SetCoordIndex([0, 1, 2, -1]);
end;

procedure InitflowerPart1;
begin
Coordinate16 := TCoordinateNode.Create;
Coordinate16.X3DName := 'OrbitCoordinates';
Coordinate16.SetPoint([Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0)]);
IndexedFaceSet15.Coord := Coordinate16;
Shape12.Geometry := IndexedFaceSet15;
Transform11.FdChildren.Add(Shape12);
Group6.FdChildren.Add(Transform11);
Script17 := TScriptNode.Create;
Script17.X3DName := 'OrbitScript';
FieldVal18 := TSFFloat.CreateEvent(Script17, 'set_fraction', True);
Script17.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TMFVec3f.CreateEvent(Script17, 'coordinates', False);
Script17.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TMFInt32.CreateEvent(Script17, 'coordIndexes', False);
Script17.AddCustomFieldOrEvent(FieldVal20);
Script17.SetUrl(['compiled:' + LineEnding +
  'initialize=Script17_initialize' + LineEnding +
  'set_fraction=Script17_set_fraction']);
Group6.FdChildren.Add(Script17);
TimeSensor21 := TTimeSensorNode.Create;
TimeSensor21.X3DName := 'Clock';
TimeSensor21.CycleInterval := 16;
TimeSensor21.Loop := True;
Group6.FdChildren.Add(TimeSensor21);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
Group6.AddRoute(FieldVal20, IndexedFaceSet15.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
Group6.AddRoute(FieldVal19, Coordinate16.FdPoint.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitScript.set_fraction }
Group6.AddRoute(TimeSensor21.AnyEvent('fraction_changed', True), FieldVal18);
X3D0.AddChildren([Group6]);
end;

function Createflower: TX3DRootNode;
var
  Binder: TflowerScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript17List) do
    FreeAndNil(CompiledScript17List[_i]);
  SetLength(CompiledScript17List, 0);
  InitflowerPart0;
  InitflowerPart1;
  Binder := TflowerScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterflowerScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript17List) do
  begin
    CompiledScript17List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript17List[_i].Initialized) then
      CompiledScript17List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachflowerScripts;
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
