unit flowers4;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createflowers4: TX3DRootNode;
procedure Registerflowers4Scripts(const Scene: TCastleSceneCore);
procedure Detachflowers4Scripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime, CastleRenderOptions;

type
  TScript40Script_MFVec3Array = array of TVector3;
  TScript40Script_MFInt32Array = array of Int32;
  TScript40Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fcoordinates: TScript40Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript40Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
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
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AEvent_coordIndexes: TX3DEvent; const AField_e: TSFFloat; const AField_f: TSFFloat; const AField_g: TSFFloat; const AField_h: TSFFloat);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript40Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure UpdateCoordinates(const resolution: Integer; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tflowers4ScriptBinder = class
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
  FieldVal31: TSFInt32;
  FieldVal32: TSFVec3f;
  FieldVal33: TSFFloat;
  FieldVal34: TSFFloat;
  FieldVal35: TSFFloat;
  ShaderPart36: TShaderPartNode;
  ShaderPart37: TShaderPartNode;
  IndexedFaceSet38: TIndexedFaceSetNode;
  Coordinate39: TCoordinateNode;
  Script40: TScriptNode;
  FieldVal41: TX3DEvent;
  FieldVal42: TMFVec3f;
  FieldVal43: TX3DEvent;
  FieldVal44: TSFFloat;
  FieldVal45: TSFFloat;
  FieldVal46: TSFFloat;
  FieldVal47: TSFFloat;
  CompiledScript40List: array of TScript40Script;
  TimeSensor48: TTimeSensorNode;

constructor TScript40Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AEvent_coordIndexes: TX3DEvent; const AField_e: TSFFloat; const AField_f: TSFFloat; const AField_g: TSFFloat; const AField_h: TSFFloat);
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
  FEvent_coordIndexes := nil;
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
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
  FEvent_coordIndexes := AEvent_coordIndexes;
  FField_e := AField_e;
  if AField_e <> nil then Fe := AField_e.Value;
  FField_f := AField_f;
  if AField_f <> nil then Ff := AField_f.Value;
  FField_g := AField_g;
  if AField_g <> nil then Fg := AField_g.Value;
  FField_h := AField_h;
  if AField_h <> nil then Fh := AField_h.Value;
end;

class function TScript40Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript40Script;
begin
  Result := TScript40Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('e') as TSFFloat, AScriptNode.FieldOrEvent('f') as TSFFloat, AScriptNode.FieldOrEvent('g') as TSFFloat, AScriptNode.FieldOrEvent('h') as TSFFloat);
end;

destructor TScript40Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_e);
  FreeAndNil(FBack_f);
  FreeAndNil(FBack_g);
  FreeAndNil(FBack_h);
  inherited Destroy;
end;

procedure TScript40Script.Detach;
begin
end;

procedure TScript40Script.FlushOutputs(const Time: TX3DTime);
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
    if FEvent_coordIndexes <> nil then
    begin
      FBack_coordIndexes.Items.Clear;
      for _i := 0 to High(FcoordIndexes) do
        FBack_coordIndexes.Items.Add(FcoordIndexes[_i]);
      FEvent_coordIndexes.Send(FBack_coordIndexes, Time);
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
end;

procedure TScript40Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript40Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  localci: TScript40Script_MFInt32Array;
  arrIndex: Integer;
  i: Integer;
  j: Integer;
begin
  FScriptInitialized := True;
  resolution := 100;
  UpdateCoordinates(resolution, Time);
  localci := nil;
  arrIndex := 0;
  for i := 0 to (resolution - 1) - 1 do
  begin
    for j := 0 to (resolution - 1) - 1 do
    begin
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := i * resolution + j;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := i * resolution + j + 1;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := (i + 1) * resolution + j + 1;
      arrIndex := arrIndex + 1;
      if (Trunc(arrIndex)) >= Length(localci) then SetLength(localci, (Trunc(arrIndex)) + 1);
      localci[Trunc(arrIndex)] := (i + 1) * resolution + j;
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

procedure TScript40Script.UpdateCoordinates(const resolution: Integer; const Time: TX3DTime);
var
  theta: Single;
  phi: Single;
  delta: Single;
  localc: TScript40Script_MFVec3Array;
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

procedure TScript40Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  choice: Integer;
  resolution: Integer;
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
    Fe := 10;
    FDirty_e := True;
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
  resolution := 100;
  UpdateCoordinates(resolution, Time);
  FlushOutputs(Time);
end;

procedure Tflowers4ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script40_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript40List);
    Prefix := 'Script40_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript40List, Idx + 1);
    CompiledScript40List[Idx] := TScript40Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initflowers4Part0;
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
X3D0.Meta['title'] := 'flowers4.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/flowers4.x3d';
X3D0.Meta['description'] := 'an animated flower';
Group16 := TGroupNode.Create;
NavigationInfo17 := TNavigationInfoNode.Create;
Group16.FdChildren.Add(NavigationInfo17);
Background18 := TBackgroundNode.Create;
Background18.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background18.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background18.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background18.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background18.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background18.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Group16.FdChildren.Add(Background18);
Transform19 := TTransformNode.Create;
Transform19.X3DName := 'transform';
Shape20 := TShapeNode.Create;
Appearance21 := TAppearanceNode.Create;
Material22 := TMaterialNode.Create;
Material22.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material22.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance21.Material := Material22;
ComposedCubeMapTexture23 := TComposedCubeMapTextureNode.Create;
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
end;

procedure Initflowers4Part1;
begin
ComposedCubeMapTexture23.Back := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture23.Bottom := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture23.Front := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture23.Left := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture23.Right := ImageTexture28;
ImageTexture29 := TImageTextureNode.Create;
ImageTexture29.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture23.Top := ImageTexture29;
Appearance21.Texture := ComposedCubeMapTexture23;
ComposedShader30 := TComposedShaderNode.Create;
ComposedShader30.X3DName := 'shader';
ComposedShader30.Language := slGLSL;
FieldVal31 := TSFInt32.Create(ComposedShader30, True, 'cube', 0);
ComposedShader30.AddCustomFieldOrEvent(FieldVal31);
FieldVal32 := TSFVec3f.Create(ComposedShader30, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader30.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFFloat.Create(ComposedShader30, True, 'bias', 0.5);
ComposedShader30.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.Create(ComposedShader30, True, 'scale', 0.5);
ComposedShader30.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.Create(ComposedShader30, True, 'power', 2);
ComposedShader30.AddCustomFieldOrEvent(FieldVal35);
ShaderPart36 := TShaderPartNode.Create;
ShaderPart36.SetUrl(['../shaders/x_ite.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs']);
ShaderPart36.ShaderType := stVertex;
ComposedShader30.FdParts.Add(ShaderPart36);
ShaderPart37 := TShaderPartNode.Create;
ShaderPart37.SetUrl(['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ShaderPart37.ShaderType := stFragment;
ComposedShader30.FdParts.Add(ShaderPart37);
Appearance21.FdShaders.Add(ComposedShader30);
Shape20.Appearance := Appearance21;
end;

procedure Initflowers4Part2;
begin
{ <Sphere> }
IndexedFaceSet38 := TIndexedFaceSetNode.Create;
IndexedFaceSet38.Convex := False;
IndexedFaceSet38.X3DName := 'Orbit';
Coordinate39 := TCoordinateNode.Create;
Coordinate39.X3DName := 'OrbitCoordinates';
IndexedFaceSet38.Coord := Coordinate39;
Shape20.Geometry := IndexedFaceSet38;
Transform19.FdChildren.Add(Shape20);
Group16.FdChildren.Add(Transform19);
Script40 := TScriptNode.Create;
Script40.X3DName := 'OrbitScript';
FieldVal41 := TSFFloat.CreateEvent(Script40, 'set_fraction', True);
Script40.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TMFVec3f.CreateUndefined(Script40, True, 'coordinates');
Script40.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TMFInt32.CreateEvent(Script40, 'coordIndexes', False);
Script40.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFFloat.Create(Script40, True, 'e', 5);
Script40.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.Create(Script40, True, 'f', 5);
Script40.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFFloat.Create(Script40, True, 'g', 5);
Script40.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFFloat.Create(Script40, True, 'h', 5);
Script40.AddCustomFieldOrEvent(FieldVal47);
Script40.SetUrl(['compiled:' + LineEnding +
  'initialize=Script40_initialize' + LineEnding +
  'set_fraction=Script40_set_fraction']);
Group16.FdChildren.Add(Script40);
TimeSensor48 := TTimeSensorNode.Create;
TimeSensor48.X3DName := 'Clock';
TimeSensor48.CycleInterval := 16;
TimeSensor48.Loop := True;
Group16.FdChildren.Add(TimeSensor48);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
Group16.AddRoute(FieldVal43, IndexedFaceSet38.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
Group16.AddRoute(FieldVal42.EventOut, Coordinate39.FdPoint.EventIn);
{ ROUTE Clock.fraction_changed TO OrbitScript.set_fraction }
Group16.AddRoute(TimeSensor48.AnyEvent('fraction_changed', True), FieldVal41);
X3D0.AddChildren([Group16]);
end;

function Createflowers4: TX3DRootNode;
var
  Binder: Tflowers4ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript40List) do
    FreeAndNil(CompiledScript40List[_i]);
  SetLength(CompiledScript40List, 0);
  Initflowers4Part0;
  Initflowers4Part1;
  Initflowers4Part2;
  Binder := Tflowers4ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerflowers4Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript40List) do
  begin
    CompiledScript40List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript40List[_i].Initialized) then
      CompiledScript40List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachflowers4Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript40List) do
  begin
    CompiledScript40List[_i].Detach;
    FreeAndNil(CompiledScript40List[_i]);
  end;
  SetLength(CompiledScript40List, 0);
end;

finalization
  while Length(CompiledScript40List) > 0 do
  begin
    FreeAndNil(CompiledScript40List[High(CompiledScript40List)]);
    SetLength(CompiledScript40List, Length(CompiledScript40List) - 1);
  end;
end.
