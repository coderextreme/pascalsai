unit flowers2;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createflowers2: TX3DRootNode;
procedure Registerflowers2Scripts(const Scene: TCastleSceneCore);
procedure Detachflowers2Scripts;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime;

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
  TScript26Script_MFVec3Array = array of TVector3;
  TScript26Script_MFInt32Array = array of Int32;
  TScript26Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fcoordinates: TScript26Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript26Script_MFInt32Array;
    FField_coordIndexes: TMFInt32;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
    Fe: Single;
    FField_e: TSFFloat;
    FBack_e: TSFFloat;
    FDirty_e: Boolean;
    Ff: Single;
    FField_f: TSFFloat;
    FBack_f: TSFFloat;
    FDirty_f: Boolean;
    Fg: Single;
    FField_g: TSFFloat;
    FBack_g: TSFFloat;
    FDirty_g: Boolean;
    Fh: Single;
    FField_h: TSFFloat;
    FBack_h: TSFFloat;
    FDirty_h: Boolean;
    Fresolution: Int32;
    FField_resolution: TSFInt32;
    FBack_resolution: TSFInt32;
    FDirty_resolution: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AField_coordIndexes: TMFInt32; const AField_e: TSFFloat; const AField_f: TSFFloat; const AField_g: TSFFloat; const AField_h: TSFFloat; const AField_resolution: TSFInt32);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript26Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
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
  Group9: TGroupNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFVec3f;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TSFColor;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TSFColor;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TSFFloat;
  Group17: TGroupNode;
  TimeSensor18: TTimeSensorNode;
  OrientationInterpolator19: TOrientationInterpolatorNode;
  Transform20: TTransformNode;
  Shape21: TShapeNode;
  Appearance22: TAppearanceNode;
  Material23: TMaterialNode;
  IndexedFaceSet24: TIndexedFaceSetNode;
  Coordinate25: TCoordinateNode;
  Script26: TScriptNode;
  FieldVal27: TX3DEvent;
  FieldVal28: TMFVec3f;
  FieldVal29: TMFInt32;
  FieldVal30: TSFFloat;
  FieldVal31: TSFFloat;
  FieldVal32: TSFFloat;
  FieldVal33: TSFFloat;
  FieldVal34: TSFInt32;
  CompiledScript26List: array of TScript26Script;
  NavigationInfo40: TNavigationInfoNode;
  Viewpoint41: TViewpointNode;
  Group42: TGroupNode;
  DirectionalLight43: TDirectionalLightNode;
  ProtoInstance44: TX3DPrototypeNode;
  ProtoInstance44Inst: TX3DNode;
  ProtoInstance45: TX3DPrototypeNode;
  ProtoInstance45Inst: TX3DNode;

constructor TScript26Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AField_coordIndexes: TMFInt32; const AField_e: TSFFloat; const AField_f: TSFFloat; const AField_g: TSFFloat; const AField_h: TSFFloat; const AField_resolution: TSFInt32);
var
  _i: Integer;
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fcoordinates := nil;
  FField_coordinates := nil;
  FBack_coordinates := TMFVec3f.CreateUndefined(nil, False, 'coordinates');
  FDirty_coordinates := False;
  FcoordIndexes := nil;
  FField_coordIndexes := nil;
  FBack_coordIndexes := TMFInt32.CreateUndefined(nil, False, 'coordIndexes');
  FDirty_coordIndexes := False;
  Fe := 0.0;
  FField_e := nil;
  FBack_e := TSFFloat.Create(nil, False, 'e', 0.0);
  FDirty_e := False;
  Ff := 0.0;
  FField_f := nil;
  FBack_f := TSFFloat.Create(nil, False, 'f', 0.0);
  FDirty_f := False;
  Fg := 0.0;
  FField_g := nil;
  FBack_g := TSFFloat.Create(nil, False, 'g', 0.0);
  FDirty_g := False;
  Fh := 0.0;
  FField_h := nil;
  FBack_h := TSFFloat.Create(nil, False, 'h', 0.0);
  FDirty_h := False;
  Fresolution := 0;
  FField_resolution := nil;
  FBack_resolution := TSFInt32.Create(nil, False, 'resolution', 0);
  FDirty_resolution := False;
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

class function TScript26Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript26Script;
begin
  Result := TScript26Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.FieldOrEvent('coordIndexes') as TMFInt32, AScriptNode.FieldOrEvent('e') as TSFFloat, AScriptNode.FieldOrEvent('f') as TSFFloat, AScriptNode.FieldOrEvent('g') as TSFFloat, AScriptNode.FieldOrEvent('h') as TSFFloat, AScriptNode.FieldOrEvent('resolution') as TSFInt32);
end;

destructor TScript26Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_e);
  FreeAndNil(FBack_f);
  FreeAndNil(FBack_g);
  FreeAndNil(FBack_h);
  FreeAndNil(FBack_resolution);
  inherited Destroy;
end;

procedure TScript26Script.Detach;
begin
end;

procedure TScript26Script.FlushOutputs(const Time: TX3DTime);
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
      if (FField_coordinates.ParentNode is TX3DNode) and (TX3DNode(FField_coordinates.ParentNode).Scene <> nil) then
        FField_coordinates.EventOut.Send(FBack_coordinates, TX3DNode(FField_coordinates.ParentNode).Scene.NextEventTime)
      else
        FField_coordinates.EventOut.Send(FBack_coordinates, Time);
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
      if (FField_coordIndexes.ParentNode is TX3DNode) and (TX3DNode(FField_coordIndexes.ParentNode).Scene <> nil) then
        FField_coordIndexes.EventOut.Send(FBack_coordIndexes, TX3DNode(FField_coordIndexes.ParentNode).Scene.NextEventTime)
      else
        FField_coordIndexes.EventOut.Send(FBack_coordIndexes, Time);
    end;
  end;
  if FDirty_e then
  begin
    FDirty_e := False;
    if FField_e <> nil then
    begin
      FField_e.Value := Fe;
      FBack_e.Value := Fe;
      if (FField_e.ParentNode is TX3DNode) and (TX3DNode(FField_e.ParentNode).Scene <> nil) then
        FField_e.EventOut.Send(FBack_e, TX3DNode(FField_e.ParentNode).Scene.NextEventTime)
      else
        FField_e.EventOut.Send(FBack_e, Time);
    end;
  end;
  if FDirty_f then
  begin
    FDirty_f := False;
    if FField_f <> nil then
    begin
      FField_f.Value := Ff;
      FBack_f.Value := Ff;
      if (FField_f.ParentNode is TX3DNode) and (TX3DNode(FField_f.ParentNode).Scene <> nil) then
        FField_f.EventOut.Send(FBack_f, TX3DNode(FField_f.ParentNode).Scene.NextEventTime)
      else
        FField_f.EventOut.Send(FBack_f, Time);
    end;
  end;
  if FDirty_g then
  begin
    FDirty_g := False;
    if FField_g <> nil then
    begin
      FField_g.Value := Fg;
      FBack_g.Value := Fg;
      if (FField_g.ParentNode is TX3DNode) and (TX3DNode(FField_g.ParentNode).Scene <> nil) then
        FField_g.EventOut.Send(FBack_g, TX3DNode(FField_g.ParentNode).Scene.NextEventTime)
      else
        FField_g.EventOut.Send(FBack_g, Time);
    end;
  end;
  if FDirty_h then
  begin
    FDirty_h := False;
    if FField_h <> nil then
    begin
      FField_h.Value := Fh;
      FBack_h.Value := Fh;
      if (FField_h.ParentNode is TX3DNode) and (TX3DNode(FField_h.ParentNode).Scene <> nil) then
        FField_h.EventOut.Send(FBack_h, TX3DNode(FField_h.ParentNode).Scene.NextEventTime)
      else
        FField_h.EventOut.Send(FBack_h, Time);
    end;
  end;
  if FDirty_resolution then
  begin
    FDirty_resolution := False;
    if FField_resolution <> nil then
    begin
      FField_resolution.Value := Fresolution;
      FBack_resolution.Value := Fresolution;
      if (FField_resolution.ParentNode is TX3DNode) and (TX3DNode(FField_resolution.ParentNode).Scene <> nil) then
        FField_resolution.EventOut.Send(FBack_resolution, TX3DNode(FField_resolution.ParentNode).Scene.NextEventTime)
      else
        FField_resolution.EventOut.Send(FBack_resolution, Time);
    end;
  end;
end;

procedure TScript26Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript26Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  arrIndex: Integer;
  i: Integer;
  j: Integer;
begin
  FScriptInitialized := True;
  GenerateCoordinates(Time);
  arrIndex := 0;
  for i := 0 to (Trunc(Fresolution - 1)) - 1 do
  begin
    for j := 0 to (Trunc(Fresolution - 1)) - 1 do
    begin
      if (Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (Trunc(arrIndex)) + 1);
      FcoordIndexes[Trunc(arrIndex)] := i * Fresolution + j;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (Trunc(arrIndex)) + 1);
      FcoordIndexes[Trunc(arrIndex)] := i * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (Trunc(arrIndex)) + 1);
      FcoordIndexes[Trunc(arrIndex)] := (i + 1) * Fresolution + j + 1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (Trunc(arrIndex)) + 1);
      FcoordIndexes[Trunc(arrIndex)] := (i + 1) * Fresolution + j;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
      if (Trunc(arrIndex)) >= Length(FcoordIndexes) then SetLength(FcoordIndexes, (Trunc(arrIndex)) + 1);
      FcoordIndexes[Trunc(arrIndex)] := -1;
      arrIndex := arrIndex + 1;
      FDirty_coordIndexes := True;
    end;
  end;
  FlushOutputs(Time);
end;

procedure TScript26Script.GenerateCoordinates(const Time: TX3DTime);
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
      if (Trunc(arrIndex)) >= Length(Fcoordinates) then SetLength(Fcoordinates, (Trunc(arrIndex)) + 1);
      Fcoordinates[Trunc(arrIndex)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      arrIndex := arrIndex + 1;
      FDirty_coordinates := True;
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
end;

procedure TScript26Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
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
  if Pos('=Script26_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript26List);
    Prefix := 'Script26_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript26List, Idx + 1);
    CompiledScript26List[Idx] := TScript26Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initflowers2Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Scripting'] := 1;
X3D0.Meta['title'] := 'flowers2.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := '23 January 2005';
X3D0.Meta['modified'] := 'Thu, 10 Dec 2026 07:55:20 GMT';
X3D0.Meta['description'] := '2 random mathematical roses in spherical dimensions. rho = a + b * cos(c * theta) * cos(d * phi)';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/flowers2.x3d';
Group9 := TGroupNode.Create;
ProtoDeclare10 := CreateEmptyPrototype('orbit');
ProtoDeclare10.X3DName := 'orbit';
FieldVal12 := TSFVec3f.Create(nil, True, 'translation', Vector3(-8, 0, 0));
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
FieldVal13 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(1, 0.5, 0));
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl13);
FieldVal14 := TSFColor.Create(nil, True, 'specularColor', Vector3(1, 0.5, 0));
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl14);
FieldVal15 := TSFFloat.Create(nil, True, 'transparency', 0.75);
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl15);
Group17 := TGroupNode.Create;
TimeSensor18 := TTimeSensorNode.Create;
TimeSensor18.X3DName := 'Clock';
TimeSensor18.CycleInterval := 16;
TimeSensor18.Loop := True;
Group17.FdChildren.Add(TimeSensor18);
end;

procedure Initflowers2Part1;
begin
OrientationInterpolator19 := TOrientationInterpolatorNode.Create;
OrientationInterpolator19.X3DName := 'OrbitPath';
OrientationInterpolator19.SetKey([0, 0.5, 1]);
OrientationInterpolator19.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 3.14), Vector4(1, 0, 0, 6.28)]);
Group17.FdChildren.Add(OrientationInterpolator19);
Transform20 := TTransformNode.Create;
Transform20.X3DName := 'OrbitTransform';
Shape21 := TShapeNode.Create;
Appearance22 := TAppearanceNode.Create;
Material23 := TMaterialNode.Create;
Material23.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material23.FieldOrEvent('specularColor', True).IsClauseNamesAdd('specularColor');
Material23.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
Appearance22.Material := Material23;
Shape21.Appearance := Appearance22;
IndexedFaceSet24 := TIndexedFaceSetNode.Create;
IndexedFaceSet24.X3DName := 'Orbit';
IndexedFaceSet24.Ccw := False;
IndexedFaceSet24.Convex := False;
IndexedFaceSet24.SetCoordIndex([0, 1, 2, -1]);
Coordinate25 := TCoordinateNode.Create;
Coordinate25.X3DName := 'OrbitCoordinates';
Coordinate25.SetPoint([Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0)]);
IndexedFaceSet24.Coord := Coordinate25;
Shape21.Geometry := IndexedFaceSet24;
Transform20.FdChildren.Add(Shape21);
Transform20.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Group17.FdChildren.Add(Transform20);
Script26 := TScriptNode.Create;
Script26.X3DName := 'OrbitScript';
FieldVal27 := TSFFloat.CreateEvent(Script26, 'set_fraction', True);
Script26.AddCustomFieldOrEvent(FieldVal27);
FieldVal28 := TMFVec3f.CreateUndefined(Script26, True, 'coordinates');
Script26.AddCustomFieldOrEvent(FieldVal28);
FieldVal29 := TMFInt32.CreateUndefined(Script26, True, 'coordIndexes');
Script26.AddCustomFieldOrEvent(FieldVal29);
FieldVal30 := TSFFloat.Create(Script26, True, 'e', 5);
Script26.AddCustomFieldOrEvent(FieldVal30);
FieldVal31 := TSFFloat.Create(Script26, True, 'f', 5);
Script26.AddCustomFieldOrEvent(FieldVal31);
end;

procedure Initflowers2Part2;
begin
FieldVal32 := TSFFloat.Create(Script26, True, 'g', 5);
Script26.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFFloat.Create(Script26, True, 'h', 5);
Script26.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFInt32.Create(Script26, True, 'resolution', 50);
Script26.AddCustomFieldOrEvent(FieldVal34);
Script26.SetUrl(['compiled:' + LineEnding +
  'initialize=Script26_initialize' + LineEnding +
  'set_fraction=Script26_set_fraction']);
Group17.FdChildren.Add(Script26);
ProtoDeclare10.Node.FdChildren.Add(Group17);
{ ROUTE OrbitScript.coordIndexes_changed TO Orbit.set_coordIndex }
ProtoDeclare10.Node.AddRoute(FieldVal29.EventOut, IndexedFaceSet24.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates_changed TO OrbitCoordinates.set_point }
ProtoDeclare10.Node.AddRoute(FieldVal28.EventOut, Coordinate25.FdPoint.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitScript.set_fraction }
ProtoDeclare10.Node.AddRoute(TimeSensor18.AnyEvent('fraction_changed', True), FieldVal27);
{ ROUTE OrbitPath.value_changed TO OrbitTransform.set_rotation }
ProtoDeclare10.Node.AddRoute(OrientationInterpolator19.AnyEvent('value_changed', True), Transform20.FdRotation.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitPath.set_fraction }
ProtoDeclare10.Node.AddRoute(TimeSensor18.AnyEvent('fraction_changed', True), OrientationInterpolator19.EventSet_fraction);
X3D0.AddPrototype(ProtoDeclare10);
NavigationInfo40 := TNavigationInfoNode.Create;
Group9.FdChildren.Add(NavigationInfo40);
Viewpoint41 := TViewpointNode.Create;
Viewpoint41.Description := 'Two mathematical orbitals';
Viewpoint41.Position := Vector3(0, 0, 50);
Group9.FdChildren.Add(Viewpoint41);
Group42 := TGroupNode.Create;
DirectionalLight43 := TDirectionalLightNode.Create;
DirectionalLight43.Direction := Vector3(1, 1, 1);
Group42.FdChildren.Add(DirectionalLight43);
ProtoInstance44 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance44Inst := ProtoInstance44.Instantiate;
Group42.FdChildren.Add(ProtoInstance44Inst);
ProtoInstance45 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if ProtoInstance45.Field('translation') <> nil then (ProtoInstance45.Field('translation') as TSFVec3f).Value := Vector3(8, 0, 0);
if ProtoInstance45.Field('diffuseColor') <> nil then (ProtoInstance45.Field('diffuseColor') as TSFColor).Value := Vector3(0, 0.5, 1);
if ProtoInstance45.Field('specularColor') <> nil then (ProtoInstance45.Field('specularColor') as TSFColor).Value := Vector3(0, 0.5, 1);
if ProtoInstance45.Field('transparency') <> nil then (ProtoInstance45.Field('transparency') as TSFFloat).Value := 0.5;
ProtoInstance45Inst := ProtoInstance45.Instantiate;
Group42.FdChildren.Add(ProtoInstance45Inst);
end;

procedure Initflowers2Part3;
begin
Group9.FdChildren.Add(Group42);
X3D0.AddChildren([Group9]);
end;

function Createflowers2: TX3DRootNode;
var
  Binder: Tflowers2ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript26List) do
    FreeAndNil(CompiledScript26List[_i]);
  SetLength(CompiledScript26List, 0);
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
  Randomize;
  for _i := 0 to High(CompiledScript26List) do
  begin
    CompiledScript26List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript26List[_i].Initialized) then
      CompiledScript26List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachflowers2Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript26List) do
  begin
    CompiledScript26List[_i].Detach;
    FreeAndNil(CompiledScript26List[_i]);
  end;
  SetLength(CompiledScript26List, 0);
end;

finalization
  while Length(CompiledScript26List) > 0 do
  begin
    FreeAndNil(CompiledScript26List[High(CompiledScript26List)]);
    SetLength(CompiledScript26List, Length(CompiledScript26List) - 1);
  end;
end.
