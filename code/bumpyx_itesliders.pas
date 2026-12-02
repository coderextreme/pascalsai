unit bumpyx_itesliders;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createbumpyx_itesliders: TX3DRootNode;
procedure Registerbumpyx_iteslidersScripts(const Scene: TCastleSceneCore);
procedure Detachbumpyx_iteslidersScripts;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleRenderOptions;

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
  TScript84Script_MFVec3Array = array of TVector3;
  TScript84Script_MFInt32Array = array of Int32;
  TScript84Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fcoordinates: TScript84Script_MFVec3Array;
    FField_coordinates: TMFVec3f;
    FBack_coordinates: TMFVec3f;
    FDirty_coordinates: Boolean;
    FcoordIndexes: TScript84Script_MFInt32Array;
    FEvent_coordIndexes: TX3DEvent;
    FBack_coordIndexes: TMFInt32;
    FDirty_coordIndexes: Boolean;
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
    Fpdelta: Single;
    FField_pdelta: TSFFloat;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    Ftdelta: Single;
    FField_tdelta: TSFFloat;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AEvent_coordIndexes: TX3DEvent; const AField_a: TSFFloat; const AField_b: TSFFloat; const AField_c: TSFFloat; const AField_d: TSFFloat; const AField_pdelta: TSFFloat; const AField_tdelta: TSFFloat);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript84Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  Tbumpyx_iteslidersScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group16: TGroupNode;
  LayerSet17: TLayerSetNode;
  Layer18: TLayerNode;
  NavigationInfo19: TNavigationInfoNode;
  DirectionalLight20: TDirectionalLightNode;
  DirectionalLight21: TDirectionalLightNode;
  Viewpoint22: TViewpointNode;
  Group23: TGroupNode;
  Transform24: TTransformNode;
  Shape25: TShapeNode;
  Cylinder26: TCylinderNode;
  Appearance27: TAppearanceNode;
  Material28: TMaterialNode;
  Transform29: TTransformNode;
  Shape30: TShapeNode;
  Cone31: TConeNode;
  Appearance32: TAppearanceNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance37: TAppearanceNode;
  Material38: TMaterialNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Appearance42: TAppearanceNode;
  Transform44: TTransformNode;
  Shape45: TShapeNode;
  Appearance47: TAppearanceNode;
  Material48: TMaterialNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Appearance52: TAppearanceNode;
  Transform54: TTransformNode;
  Background55: TBackgroundNode;
  Transform56: TTransformNode;
  Shape57: TShapeNode;
  IndexedFaceSet58: TIndexedFaceSetNode;
  Coordinate59: TCoordinateNode;
  Appearance60: TAppearanceNode;
  Material61: TMaterialNode;
  ComposedCubeMapTexture62: TComposedCubeMapTextureNode;
  ImageTexture63: TImageTextureNode;
  ImageTexture64: TImageTextureNode;
  ImageTexture65: TImageTextureNode;
  ImageTexture66: TImageTextureNode;
  ImageTexture67: TImageTextureNode;
  ImageTexture68: TImageTextureNode;
  ComposedShader69: TComposedShaderNode;
  FieldVal70: TX3DEvent;
  FieldVal71: TSFNode;
  FieldVal73: TX3DEvent;
  FieldVal74: TX3DEvent;
  FieldVal75: TX3DEvent;
  FieldVal76: TSFFloat;
  FieldVal77: TSFFloat;
  FieldVal78: TSFFloat;
  FieldVal79: TSFFloat;
  FieldVal80: TSFFloat;
  FieldVal81: TSFFloat;
  ShaderPart82: TShaderPartNode;
  ShaderPart83: TShaderPartNode;
  Script84: TScriptNode;
  FieldVal85: TMFVec3f;
  FieldVal86: TX3DEvent;
  FieldVal87: TSFFloat;
  FieldVal88: TSFFloat;
  FieldVal89: TSFFloat;
  FieldVal90: TSFFloat;
  FieldVal91: TSFFloat;
  FieldVal92: TSFFloat;
  CompiledScript84List: array of TScript84Script;
  LayoutLayer95: TLayoutLayerNode;
  Layout96: TLayoutNode;
  Viewport97: TViewportNode;
  Transform98: TTransformNode;
  Shape99: TShapeNode;
  Appearance100: TAppearanceNode;
  Material101: TMaterialNode;
  Box102: TBoxNode;
  Transform103: TTransformNode;
  Transform104: TTransformNode;
  Shape105: TShapeNode;
  Text106: TTextNode;
  FontStyle107: TFontStyleNode;
  Appearance108: TAppearanceNode;
  Material109: TMaterialNode;
  ProtoDeclare110: TX3DPrototype;
  FieldDecl112: TX3DInterfaceDeclaration;
  FieldVal112: TSFVec3f;
  FieldDecl113: TX3DInterfaceDeclaration;
  FieldVal113: TSFVec3f;
  FieldDecl114: TX3DInterfaceDeclaration;
  FieldVal114: TSFVec3f;
  FieldDecl115: TX3DInterfaceDeclaration;
  FieldVal115: TMFString;
  FieldDecl116: TX3DInterfaceDeclaration;
  FieldVal116: TSFFloat;
  FieldDecl117: TX3DInterfaceDeclaration;
  FieldVal117: TSFString;
  FieldDecl118: TX3DInterfaceDeclaration;
  FieldVal118: TMFString;
  FieldDecl119: TX3DInterfaceDeclaration;
  FieldVal119: TSFNode;
  Group121: TGroupNode;
  Transform122: TTransformNode;
  Transform123: TTransformNode;
  PlaneSensor124: TPlaneSensorNode;
  Transform125: TTransformNode;
  TouchSensor126: TTouchSensorNode;
  Transform127: TTransformNode;
  Shape128: TShapeNode;
  Text129: TTextNode;
  FontStyle130: TFontStyleNode;
  Appearance131: TAppearanceNode;
  Material132: TMaterialNode;
  Script133: TScriptNode;
  FieldVal134: TSFFloat;
  FieldVal135: TMFString;
  FieldVal136: TSFString;
  FieldVal137: TSFNode;
  FieldVal138: TX3DEvent;
  FieldVal139: TX3DEvent;
  FieldVal140: TX3DEvent;
  ProtoInstance144: TX3DPrototypeNode;
  ProtoInstance144Inst: TX3DNode;
  ProtoInstance154: TX3DPrototypeNode;
  ProtoInstance154Inst: TX3DNode;
  ProtoInstance164: TX3DPrototypeNode;
  ProtoInstance164Inst: TX3DNode;
  ProtoInstance174: TX3DPrototypeNode;
  ProtoInstance174Inst: TX3DNode;
  ProtoInstance184: TX3DPrototypeNode;
  ProtoInstance184Inst: TX3DNode;
  ProtoInstance194: TX3DPrototypeNode;
  ProtoInstance194Inst: TX3DNode;
  Layer204: TLayerNode;
  Viewpoint205: TViewpointNode;
  Script206: TScriptNode;
  Group207: TGroupNode;
  Group208: TGroupNode;

constructor TScript84Script.Create(const AHandlerPrefix: String; const AField_coordinates: TMFVec3f; const AEvent_coordIndexes: TX3DEvent; const AField_a: TSFFloat; const AField_b: TSFFloat; const AField_c: TSFFloat; const AField_d: TSFFloat; const AField_pdelta: TSFFloat; const AField_tdelta: TSFFloat);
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
  Fpdelta := 0.0;
  FField_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  Ftdelta := 0.0;
  FField_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  FField_coordinates := AField_coordinates;
  if AField_coordinates <> nil then
  begin
    SetLength(Fcoordinates, AField_coordinates.Items.Count);
    for _i := 0 to AField_coordinates.Items.Count - 1 do
      Fcoordinates[_i] := AField_coordinates.Items[_i];
  end;
  FEvent_coordIndexes := AEvent_coordIndexes;
  FField_a := AField_a;
  if AField_a <> nil then Fa := AField_a.Value;
  FField_b := AField_b;
  if AField_b <> nil then Fb := AField_b.Value;
  FField_c := AField_c;
  if AField_c <> nil then Fc := AField_c.Value;
  FField_d := AField_d;
  if AField_d <> nil then Fd := AField_d.Value;
  FField_pdelta := AField_pdelta;
  if AField_pdelta <> nil then Fpdelta := AField_pdelta.Value;
  FField_tdelta := AField_tdelta;
  if AField_tdelta <> nil then Ftdelta := AField_tdelta.Value;
end;

class function TScript84Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript84Script;
begin
  Result := TScript84Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('coordinates') as TMFVec3f, AScriptNode.AnyEvent('coordIndexes'), AScriptNode.FieldOrEvent('a') as TSFFloat, AScriptNode.FieldOrEvent('b') as TSFFloat, AScriptNode.FieldOrEvent('c') as TSFFloat, AScriptNode.FieldOrEvent('d') as TSFFloat, AScriptNode.FieldOrEvent('pdelta') as TSFFloat, AScriptNode.FieldOrEvent('tdelta') as TSFFloat);
end;

destructor TScript84Script.Destroy;
begin
  FreeAndNil(FBack_coordinates);
  FreeAndNil(FBack_coordIndexes);
  FreeAndNil(FBack_a);
  FreeAndNil(FBack_b);
  FreeAndNil(FBack_c);
  FreeAndNil(FBack_d);
  FreeAndNil(FBack_pdelta);
  FreeAndNil(FBack_tdelta);
  inherited Destroy;
end;

procedure TScript84Script.Detach;
begin
end;

procedure TScript84Script.FlushOutputs(const Time: TX3DTime);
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
end;

procedure TScript84Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript84Script.Initialize(Value: TX3DField; const Time: TX3DTime);
var
  resolution: Integer;
  theta: Single;
  phi: Single;
  delta: Single;
  crds: TScript84Script_MFVec3Array;
  i: Integer;
  j: Integer;
  rho: Single;
  cis: TScript84Script_MFInt32Array;
begin
  FScriptInitialized := True;
  resolution := 300;
  theta := 0.0;
  phi := 0.0;
  delta := 2 * 3.141592653 / (resolution - 1);
  crds := nil;
  for i := 0 to (resolution) - 1 do
  begin
    for j := 0 to (resolution) - 1 do
    begin
      rho := Fa + Fb * Cos(Fc * theta + Ftdelta) * Cos(Fd * phi + Fpdelta);
      SetLength(crds, Length(crds) + 1);
      crds[High(crds)] := Vector3(rho * Cos(phi) * Cos(theta), rho * Cos(phi) * Sin(theta), rho * Sin(phi));
      theta := theta + (delta);
    end;
    phi := phi + (delta);
  end;
  Fcoordinates := crds;
  FDirty_coordinates := True;
  cis := nil;
  for i := 0 to (resolution - 1) - 1 do
  begin
    for j := 0 to (resolution - 1) - 1 do
    begin
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := i * resolution + j;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := i * resolution + j + 1;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := (i + 1) * resolution + j + 1;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := (i + 1) * resolution + j;
      SetLength(cis, Length(cis) + 1);
      cis[High(cis)] := -1;
    end;
  end;
  FcoordIndexes := cis;
  FDirty_coordIndexes := True;
  FlushOutputs(Time);
end;

procedure Tbumpyx_iteslidersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script84_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript84List);
    Prefix := 'Script84_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript84List, Idx + 1);
    CompiledScript84List[Idx] := TScript84Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initbumpyx_iteslidersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
{ <component name='Shape' level='4'></component> }
{ <component name='DIS' level='2'></component> }
X3D0.Components['Scripting'] := 1;
X3D0.Components['EnvironmentalEffects'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Texturing'] := 1;
X3D0.Components['Rendering'] := 1;
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'bumpyx_itesliders.x3d';
X3D0.Meta['description'] := '*Bumpy flower with prototype sliders*';
X3D0.Meta['creator'] := 'Doug Sanden, Christoph Valentin, John Carlson';
X3D0.Meta['identifier'] := 'https://github.com/coderextreme/JSONverse/public/x3d/bumpyx_itesliders.x3d';
X3D0.Meta['generator'] := 'PSPad, http://www.pspad.com/';
X3D0.Meta['license'] := 'license.html';
{ "The Flower Review (TPREV)", a simple MU scene using DIS Sensor Event Distribution, }
{ It is assumed the reviewers (users) have a non-X3D voice channel (e.g. TeamSpeak) }
{ open for their "discussion about the teapot" }
Group16 := TGroupNode.Create;
{ LayerSet with two layers, navigation happens in layer 1 }
LayerSet17 := TLayerSetNode.Create;
LayerSet17.ActiveLayer := 1;
LayerSet17.SetOrder([1, 2, 3]);
{ the first Layer contains the main scenery - "The Review of the Flower (DIS Multiuser)" }
Layer18 := TLayerNode.Create;
Layer18.Pickable := True;
Layer18.SetObjectType(['ALL']);
{ basic nodes, which might be present in any scene }
NavigationInfo19 := TNavigationInfoNode.Create;
NavigationInfo19.SetType(['EXAMINE']);
NavigationInfo19.SetAvatarSize([0.25, 1.75, 0.75]);
Layer18.FdChildren.Add(NavigationInfo19);
DirectionalLight20 := TDirectionalLightNode.Create;
DirectionalLight20.AmbientIntensity := 0.2;
DirectionalLight20.Direction := Vector3(0, -1, 0);
end;

procedure Initbumpyx_iteslidersPart1;
begin
Layer18.FdChildren.Add(DirectionalLight20);
DirectionalLight21 := TDirectionalLightNode.Create;
DirectionalLight21.AmbientIntensity := 0.2;
DirectionalLight21.Direction := Vector3(-1, -0.1, -1);
Layer18.FdChildren.Add(DirectionalLight21);
Viewpoint22 := TViewpointNode.Create;
Viewpoint22.Description := 'My Overview';
Viewpoint22.FieldOfView := 1.570796;
Viewpoint22.Position := Vector3(0, 1.75, 60);
Layer18.FdChildren.Add(Viewpoint22);
{ this group contains the red/green/blue 3D crosshair }
Group23 := TGroupNode.Create;
{ Arrow X }
Transform24 := TTransformNode.Create;
Transform24.Translation := Vector3(25, 0, 0);
Transform24.Rotation := Vector4(0, 0, -1, 1.57);
Shape25 := TShapeNode.Create;
Cylinder26 := TCylinderNode.Create;
Cylinder26.X3DName := 'Shaft';
Cylinder26.Radius := 0.35;
Cylinder26.Height := 50;
Shape25.Geometry := Cylinder26;
Appearance27 := TAppearanceNode.Create;
Material28 := TMaterialNode.Create;
Material28.X3DName := 'RED';
Material28.DiffuseColor := Vector3(1, 0, 0);
Material28.EmissiveColor := Vector3(1, 0, 0);
Appearance27.Material := Material28;
Shape25.Appearance := Appearance27;
Transform24.FdChildren.Add(Shape25);
Group23.FdChildren.Add(Transform24);
Transform29 := TTransformNode.Create;
Transform29.Translation := Vector3(50, 0, 0);
Transform29.Rotation := Vector4(0, 0, -1, 1.57);
Shape30 := TShapeNode.Create;
Cone31 := TConeNode.Create;
Cone31.X3DName := 'Tip';
Cone31.BottomRadius := 0.8;
Cone31.Height := 3;
Shape30.Geometry := Cone31;
end;

procedure Initbumpyx_iteslidersPart2;
begin
Appearance32 := TAppearanceNode.Create;
Appearance32.Material := Material28;
Shape30.Appearance := Appearance32;
Transform29.FdChildren.Add(Shape30);
Group23.FdChildren.Add(Transform29);
{ Arrow Y }
Transform34 := TTransformNode.Create;
Transform34.Translation := Vector3(0, 25, 0);
Shape35 := TShapeNode.Create;
Shape35.Geometry := Cylinder26;
Appearance37 := TAppearanceNode.Create;
Material38 := TMaterialNode.Create;
Material38.X3DName := 'GREEN';
Material38.DiffuseColor := Vector3(0, 1, 0);
Material38.EmissiveColor := Vector3(0, 1, 0);
Appearance37.Material := Material38;
Shape35.Appearance := Appearance37;
Transform34.FdChildren.Add(Shape35);
Group23.FdChildren.Add(Transform34);
Transform39 := TTransformNode.Create;
Transform39.Translation := Vector3(0, 50, 0);
Shape40 := TShapeNode.Create;
Shape40.Geometry := Cone31;
Appearance42 := TAppearanceNode.Create;
Appearance42.Material := Material38;
Shape40.Appearance := Appearance42;
Transform39.FdChildren.Add(Shape40);
Group23.FdChildren.Add(Transform39);
{ Arrow Z }
Transform44 := TTransformNode.Create;
Transform44.Translation := Vector3(0, 0, 25);
Transform44.Rotation := Vector4(1, 0, 0, 1.57);
Shape45 := TShapeNode.Create;
Shape45.Geometry := Cylinder26;
Appearance47 := TAppearanceNode.Create;
Material48 := TMaterialNode.Create;
Material48.X3DName := 'BLUE';
Material48.DiffuseColor := Vector3(0, 0, 1);
Material48.EmissiveColor := Vector3(0, 0, 1);
Appearance47.Material := Material48;
end;

procedure Initbumpyx_iteslidersPart3;
begin
Shape45.Appearance := Appearance47;
Transform44.FdChildren.Add(Shape45);
Group23.FdChildren.Add(Transform44);
Transform49 := TTransformNode.Create;
Transform49.Translation := Vector3(0, 0, 50);
Transform49.Rotation := Vector4(1, 0, 0, 1.57);
Shape50 := TShapeNode.Create;
Shape50.Geometry := Cone31;
Appearance52 := TAppearanceNode.Create;
Appearance52.Material := Material48;
Shape50.Appearance := Appearance52;
Transform49.FdChildren.Add(Shape50);
Group23.FdChildren.Add(Transform49);
Layer18.FdChildren.Add(Group23);
{ the model that is being reviewed by the users of this scene }
Transform54 := TTransformNode.Create;
Transform54.X3DName := 'FlowerTransform';
{ <Inline DEF="Flower" url='"bumpyx_ite.x3d"' /> }
{ Images courtesy of Paul Debevec's Light Probe Image Gallery }
Background55 := TBackgroundNode.Create;
Background55.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background55.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Background55.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background55.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background55.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background55.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Transform54.FdChildren.Add(Background55);
Transform56 := TTransformNode.Create;
Shape57 := TShapeNode.Create;
{ <Sphere radius='40'></Sphere> }
IndexedFaceSet58 := TIndexedFaceSetNode.Create;
IndexedFaceSet58.Convex := False;
IndexedFaceSet58.X3DName := 'Orbit';
Coordinate59 := TCoordinateNode.Create;
Coordinate59.X3DName := 'OrbitCoordinates';
IndexedFaceSet58.Coord := Coordinate59;
Shape57.Geometry := IndexedFaceSet58;
Appearance60 := TAppearanceNode.Create;
Material61 := TMaterialNode.Create;
Material61.DiffuseColor := Vector3(0.7, 0.7, 0.7);
end;

procedure Initbumpyx_iteslidersPart4;
begin
Material61.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance60.Material := Material61;
ComposedCubeMapTexture62 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture62.X3DName := 'texture';
ImageTexture63 := TImageTextureNode.Create;
ImageTexture63.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture62.Back := ImageTexture63;
ImageTexture64 := TImageTextureNode.Create;
ImageTexture64.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture62.Bottom := ImageTexture64;
ImageTexture65 := TImageTextureNode.Create;
ImageTexture65.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture62.Front := ImageTexture65;
ImageTexture66 := TImageTextureNode.Create;
ImageTexture66.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture62.Left := ImageTexture66;
ImageTexture67 := TImageTextureNode.Create;
ImageTexture67.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture62.Right := ImageTexture67;
ImageTexture68 := TImageTextureNode.Create;
ImageTexture68.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture62.Top := ImageTexture68;
Appearance60.Texture := ComposedCubeMapTexture62;
ComposedShader69 := TComposedShaderNode.Create;
ComposedShader69.X3DName := 'x_iteShader';
ComposedShader69.Language := slGLSL;
FieldVal70 := TSFVec3f.CreateEvent(ComposedShader69, 'chromaticDispertion', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal70);
FieldVal71 := TSFNode.CreateUndefined(ComposedShader69, True, 'cube');
ComposedShader69.AddCustomFieldOrEvent(FieldVal71);
FieldVal71.Value := ComposedCubeMapTexture62;
FieldVal73 := TSFFloat.CreateEvent(ComposedShader69, 'bias', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal73);
FieldVal74 := TSFFloat.CreateEvent(ComposedShader69, 'scale', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFFloat.CreateEvent(ComposedShader69, 'power', True);
ComposedShader69.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFFloat.Create(ComposedShader69, True, 'a', 15);
ComposedShader69.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFFloat.Create(ComposedShader69, True, 'b', 5);
end;

procedure Initbumpyx_iteslidersPart5;
begin
ComposedShader69.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFFloat.Create(ComposedShader69, True, 'c', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFFloat.Create(ComposedShader69, True, 'd', 5);
ComposedShader69.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TSFFloat.Create(ComposedShader69, True, 'tdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFFloat.Create(ComposedShader69, True, 'pdelta', 0);
ComposedShader69.AddCustomFieldOrEvent(FieldVal81);
ShaderPart82 := TShaderPartNode.Create;
ShaderPart82.SetUrl(['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
ShaderPart82.ShaderType := stVertex;
ComposedShader69.FdParts.Add(ShaderPart82);
ShaderPart83 := TShaderPartNode.Create;
ShaderPart83.SetUrl(['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
ShaderPart83.ShaderType := stFragment;
ComposedShader69.FdParts.Add(ShaderPart83);
{ TO CONVERT TO A SPHERE }
{ <ShaderPart url='"../shaders/x_ite.vs" "https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs"' type="VERTEX" containerField='parts'></ShaderPart> }
{ <ShaderPart url='"../shaders/x_itebubbles.fs" "https://coderextreme.net/X3DJSONLD/src/main/shaders/xite_bubbles.fs"' containerField='parts' type='FRAGMENT'></ShaderPart> }
Appearance60.FdShaders.Add(ComposedShader69);
Shape57.Appearance := Appearance60;
Transform56.FdChildren.Add(Shape57);
Transform54.FdChildren.Add(Transform56);
Layer18.FdChildren.Add(Transform54);
Script84 := TScriptNode.Create;
Script84.X3DName := 'OrbitScript';
FieldVal85 := TMFVec3f.CreateUndefined(Script84, True, 'coordinates');
Script84.AddCustomFieldOrEvent(FieldVal85);
FieldVal86 := TMFInt32.CreateEvent(Script84, 'coordIndexes', False);
Script84.AddCustomFieldOrEvent(FieldVal86);
FieldVal87 := TSFFloat.Create(Script84, True, 'a', 10);
Script84.AddCustomFieldOrEvent(FieldVal87);
FieldVal88 := TSFFloat.Create(Script84, True, 'b', 10);
Script84.AddCustomFieldOrEvent(FieldVal88);
FieldVal89 := TSFFloat.Create(Script84, True, 'c', 2);
Script84.AddCustomFieldOrEvent(FieldVal89);
FieldVal90 := TSFFloat.Create(Script84, True, 'd', 2);
Script84.AddCustomFieldOrEvent(FieldVal90);
FieldVal91 := TSFFloat.Create(Script84, True, 'pdelta', 0);
end;

procedure Initbumpyx_iteslidersPart6;
begin
Script84.AddCustomFieldOrEvent(FieldVal91);
FieldVal92 := TSFFloat.Create(Script84, True, 'tdelta', 0);
Script84.AddCustomFieldOrEvent(FieldVal92);
Script84.SetUrl(['compiled:' + LineEnding +
  'initialize=Script84_initialize']);
Layer18.FdChildren.Add(Script84);
{ ROUTE OrbitScript.coordIndexes TO Orbit.set_coordIndex }
Layer18.AddRoute(FieldVal86, IndexedFaceSet58.EventSet_coordIndex);
{ ROUTE OrbitScript.coordinates TO OrbitCoordinates.set_point }
Layer18.AddRoute(FieldVal85.EventOut, Coordinate59.FdPoint.EventIn);
LayerSet17.FdLayers.Add(Layer18);
LayoutLayer95 := TLayoutLayerNode.Create;
LayoutLayer95.Pickable := True;
LayoutLayer95.SetObjectType(['ALL']);
Layout96 := TLayoutNode.Create;
Layout96.SetAlign(['LEFT', 'BOTTOM']);
Layout96.SetOffset([-0.2, 0.19]);
Layout96.SetSize([0.4, 0.6]);
LayoutLayer95.Layout := Layout96;
Viewport97 := TViewportNode.Create;
Viewport97.SetClipBoundary([0, 1, 0, 1]);
LayoutLayer95.FdViewport.Value := Viewport97;
Transform98 := TTransformNode.Create;
Transform98.Translation := Vector3(0, 0, -3);
Shape99 := TShapeNode.Create;
Appearance100 := TAppearanceNode.Create;
Material101 := TMaterialNode.Create;
Material101.DiffuseColor := Vector3(0, 0, 0);
Material101.Transparency := 0.7;
Appearance100.Material := Material101;
Shape99.Appearance := Appearance100;
Box102 := TBoxNode.Create;
Box102.Size := Vector3(100, 100, 0.02);
Shape99.Geometry := Box102;
Transform98.FdChildren.Add(Shape99);
LayoutLayer95.FdChildren.Add(Transform98);
Transform103 := TTransformNode.Create;
Transform103.X3DName := 'equationTransform';
Transform104 := TTransformNode.Create;
Transform104.Translation := Vector3(0, 0, -20);
Shape105 := TShapeNode.Create;
end;

procedure Initbumpyx_iteslidersPart7;
begin
Text106 := TTextNode.Create;
Text106.X3DName := 'equation';
Text106.SetText(['r = a + b * cos(c * theta + tdelta) * cos (d * phi + pdelta)']);
FontStyle107 := TFontStyleNode.Create;
FontStyle107.Size := 0.09;
Text106.FontStyle := FontStyle107;
Shape105.Geometry := Text106;
Appearance108 := TAppearanceNode.Create;
Material109 := TMaterialNode.Create;
Material109.DiffuseColor := Vector3(1, 1, 0);
Appearance108.Material := Material109;
Shape105.Appearance := Appearance108;
Transform104.FdChildren.Add(Shape105);
Transform103.FdChildren.Add(Transform104);
LayoutLayer95.FdChildren.Add(Transform103);
ProtoDeclare110 := CreateEmptyPrototype('SliderProto');
ProtoDeclare110.X3DName := 'SliderProto';
FieldVal112 := TSFVec3f.Create(nil, True, 'sliderTranslation', Vector3(0, 0.7, 0));
FieldDecl112 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl112.FieldOrEvent := FieldVal112;
FieldVal112.ParentInterfaceDeclaration := FieldDecl112;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl112);
FieldVal113 := TSFVec3f.Create(nil, True, 'transformTranslation', Vector3(0, 0, 0.1));
FieldDecl113 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl113.FieldOrEvent := FieldVal113;
FieldVal113.ParentInterfaceDeclaration := FieldDecl113;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl113);
FieldVal114 := TSFVec3f.Create(nil, True, 'sensorTranslation', Vector3(0, 0, 0));
FieldDecl114 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl114.FieldOrEvent := FieldVal114;
FieldVal114.ParentInterfaceDeclaration := FieldDecl114;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl114);
FieldVal115 := TMFString.Create(nil, True, 'textString', ['a=']);
FieldDecl115 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl115.FieldOrEvent := FieldVal115;
FieldVal115.ParentInterfaceDeclaration := FieldDecl115;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl115);
FieldVal116 := TSFFloat.Create(nil, True, 'parameterScale', 30);
FieldDecl116 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl116.FieldOrEvent := FieldVal116;
end;

procedure Initbumpyx_iteslidersPart8;
begin
FieldVal116.ParentInterfaceDeclaration := FieldDecl116;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl116);
FieldVal117 := TSFString.Create(nil, True, 'parameterName', 'a');
FieldDecl117 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl117.FieldOrEvent := FieldVal117;
FieldVal117.ParentInterfaceDeclaration := FieldDecl117;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl117);
FieldVal118 := TMFString.CreateUndefined(nil, True, 'petNames');
FieldDecl118 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl118.FieldOrEvent := FieldVal118;
FieldVal118.ParentInterfaceDeclaration := FieldDecl118;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl118);
FieldVal119 := TSFNode.CreateUndefined(nil, True, 'shaderNode');
FieldDecl119 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl119.FieldOrEvent := FieldVal119;
FieldVal119.ParentInterfaceDeclaration := FieldDecl119;
ProtoDeclare110.InterfaceDeclarations.Add(FieldDecl119);
Group121 := TGroupNode.Create;
Transform122 := TTransformNode.Create;
Transform122.X3DName := 'protoSlider';
Transform122.Translation := Vector3(0, 0.7, 0);
Transform122.FieldOrEvent('translation', True).IsClauseNamesAdd('sliderTranslation');
Transform123 := TTransformNode.Create;
Transform123.X3DName := 'protoTransform';
Transform123.Translation := Vector3(0, 0, 0.1);
Transform123.FieldOrEvent('translation', True).IsClauseNamesAdd('sensorTranslation');
PlaneSensor124 := TPlaneSensorNode.Create;
PlaneSensor124.X3DName := 'protoSensor';
PlaneSensor124.Description := 'Grab with mouse to adjust slider';
PlaneSensor124.MaxPosition := Vector2(1, 0);
Transform123.FdChildren.Add(PlaneSensor124);
Transform125 := TTransformNode.Create;
Transform125.Translation := Vector3(0, 0, 0);
TouchSensor126 := TTouchSensorNode.Create;
TouchSensor126.X3DName := 'protoTS';
Transform125.FdChildren.Add(TouchSensor126);
Transform123.FdChildren.Add(Transform125);
Transform127 := TTransformNode.Create;
Shape128 := TShapeNode.Create;
Text129 := TTextNode.Create;
end;

procedure Initbumpyx_iteslidersPart9;
begin
Text129.X3DName := 'protoText';
Text129.SetText(['a=']);
Text129.FieldOrEvent('string', True).IsClauseNamesAdd('textString');
FontStyle130 := TFontStyleNode.Create;
FontStyle130.Size := 0.23;
Text129.FontStyle := FontStyle130;
Shape128.Geometry := Text129;
Appearance131 := TAppearanceNode.Create;
Material132 := TMaterialNode.Create;
Appearance131.Material := Material132;
Shape128.Appearance := Appearance131;
Transform127.FdChildren.Add(Shape128);
Transform123.FdChildren.Add(Transform127);
Transform122.FdChildren.Add(Transform123);
Group121.FdChildren.Add(Transform122);
Script133 := TScriptNode.Create;
Script133.SetUrl(['../javascripts/X3DUser.js', 'https://raw.githubusercontent.com/coderextreme/JSONverse/refs/heads/main/public/javascripts/X3DUser.js']);
Script133.X3DName := 'protoValueTransformerScript';
Script133.DirectOutput := True;
Script133.MustEvaluate := True;
FieldVal134 := TSFFloat.CreateUndefined(Script133, True, 'protoScale');
Script133.AddCustomFieldOrEvent(FieldVal134);
FieldVal135 := TMFString.CreateUndefined(Script133, True, 'petNames');
Script133.AddCustomFieldOrEvent(FieldVal135);
FieldVal136 := TSFString.CreateUndefined(Script133, True, 'protoParameterName');
Script133.AddCustomFieldOrEvent(FieldVal136);
FieldVal137 := TSFNode.CreateUndefined(Script133, True, 'shader');
Script133.AddCustomFieldOrEvent(FieldVal137);
FieldVal138 := TSFVec3f.CreateEvent(Script133, 'newTranslation', True);
Script133.AddCustomFieldOrEvent(FieldVal138);
FieldVal139 := TSFFloat.CreateEvent(Script133, 'protoValue_changed', False);
Script133.AddCustomFieldOrEvent(FieldVal139);
FieldVal140 := TMFString.CreateEvent(Script133, 'protoText_changed', False);
Script133.AddCustomFieldOrEvent(FieldVal140);
Script133.FieldOrEvent('protoScale', True).IsClauseNamesAdd('parameterScale');
Script133.FieldOrEvent('petNames', True).IsClauseNamesAdd('petNames');
Script133.FieldOrEvent('protoParameterName', True).IsClauseNamesAdd('parameterName');
Script133.FieldOrEvent('shader', True).IsClauseNamesAdd('shaderNode');
Group121.FdChildren.Add(Script133);
{ ROUTE protoSensor.translation_changed TO protoTransform.set_translation }
end;

procedure Initbumpyx_iteslidersPart10;
begin
Group121.AddRoute(PlaneSensor124.AnyEvent('translation_changed', True), Transform123.FdTranslation.EventIn);
{ ROUTE protoSensor.translation_changed TO protoValueTransformerScript.newTranslation }
Group121.AddRoute(PlaneSensor124.AnyEvent('translation_changed', True), FieldVal138);
{ ROUTE protoValueTransformerScript.protoText_changed TO protoText.string }
Group121.AddRoute(FieldVal140, Text129.FdString.EventIn);
ProtoDeclare110.Node.FdChildren.Add(Group121);
X3D0.AddPrototype(ProtoDeclare110);
ProtoInstance144 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance144.X3DName := 'aPI';
if ProtoInstance144.Field('sliderTranslation') <> nil then (ProtoInstance144.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.7, 0);
if ProtoInstance144.Field('transformTranslation') <> nil then (ProtoInstance144.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance144.Field('sensorTranslation') <> nil then (ProtoInstance144.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance144.Field('textString') <> nil then (ProtoInstance144.Field('textString') as TMFString).Send(['a=']);
if ProtoInstance144.Field('parameterScale') <> nil then (ProtoInstance144.Field('parameterScale') as TSFFloat).Value := 30;
if ProtoInstance144.Field('parameterName') <> nil then (ProtoInstance144.Field('parameterName') as TSFString).Value := 'a';
if ProtoInstance144.Field('petNames') <> nil then (ProtoInstance144.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if ProtoInstance144.Field('shaderNode') <> nil then (ProtoInstance144.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance144Inst := ProtoInstance144.Instantiate;
LayoutLayer95.FdChildren.Add(ProtoInstance144Inst);
ProtoInstance154 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance154.X3DName := 'bPI';
if ProtoInstance154.Field('sliderTranslation') <> nil then (ProtoInstance154.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.4, 0);
if ProtoInstance154.Field('transformTranslation') <> nil then (ProtoInstance154.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance154.Field('sensorTranslation') <> nil then (ProtoInstance154.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance154.Field('textString') <> nil then (ProtoInstance154.Field('textString') as TMFString).Send(['b=']);
if ProtoInstance154.Field('parameterScale') <> nil then (ProtoInstance154.Field('parameterScale') as TSFFloat).Value := 30;
if ProtoInstance154.Field('parameterName') <> nil then (ProtoInstance154.Field('parameterName') as TSFString).Value := 'b';
if ProtoInstance154.Field('petNames') <> nil then (ProtoInstance154.Field('petNames') as TMFString).Send(['yottzumm', 'group1-petname']);
if ProtoInstance154.Field('shaderNode') <> nil then (ProtoInstance154.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance154Inst := ProtoInstance154.Instantiate;
LayoutLayer95.FdChildren.Add(ProtoInstance154Inst);
ProtoInstance164 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance164.X3DName := 'cPI';
if ProtoInstance164.Field('sliderTranslation') <> nil then (ProtoInstance164.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, 0.1, 0);
if ProtoInstance164.Field('transformTranslation') <> nil then (ProtoInstance164.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance164.Field('sensorTranslation') <> nil then (ProtoInstance164.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance164.Field('textString') <> nil then (ProtoInstance164.Field('textString') as TMFString).Send(['c=']);
if ProtoInstance164.Field('parameterScale') <> nil then (ProtoInstance164.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance164.Field('parameterName') <> nil then (ProtoInstance164.Field('parameterName') as TSFString).Value := 'c';
if ProtoInstance164.Field('petNames') <> nil then (ProtoInstance164.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
end;

procedure Initbumpyx_iteslidersPart11;
begin
if ProtoInstance164.Field('shaderNode') <> nil then (ProtoInstance164.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance164Inst := ProtoInstance164.Instantiate;
LayoutLayer95.FdChildren.Add(ProtoInstance164Inst);
ProtoInstance174 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance174.X3DName := 'dPI';
if ProtoInstance174.Field('sliderTranslation') <> nil then (ProtoInstance174.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.2, 0);
if ProtoInstance174.Field('transformTranslation') <> nil then (ProtoInstance174.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance174.Field('sensorTranslation') <> nil then (ProtoInstance174.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance174.Field('textString') <> nil then (ProtoInstance174.Field('textString') as TMFString).Send(['d=']);
if ProtoInstance174.Field('parameterScale') <> nil then (ProtoInstance174.Field('parameterScale') as TSFFloat).Value := 20;
if ProtoInstance174.Field('parameterName') <> nil then (ProtoInstance174.Field('parameterName') as TSFString).Value := 'd';
if ProtoInstance174.Field('petNames') <> nil then (ProtoInstance174.Field('petNames') as TMFString).Send(['yottzumm', 'yottzumm2', 'group1-petname']);
if ProtoInstance174.Field('shaderNode') <> nil then (ProtoInstance174.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance174Inst := ProtoInstance174.Instantiate;
LayoutLayer95.FdChildren.Add(ProtoInstance174Inst);
ProtoInstance184 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance184.X3DName := 'tdeltaPI';
if ProtoInstance184.Field('sliderTranslation') <> nil then (ProtoInstance184.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.5, 0);
if ProtoInstance184.Field('transformTranslation') <> nil then (ProtoInstance184.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance184.Field('sensorTranslation') <> nil then (ProtoInstance184.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance184.Field('textString') <> nil then (ProtoInstance184.Field('textString') as TMFString).Send(['tdelta=']);
if ProtoInstance184.Field('parameterScale') <> nil then (ProtoInstance184.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance184.Field('parameterName') <> nil then (ProtoInstance184.Field('parameterName') as TSFString).Value := 'tdelta';
if ProtoInstance184.Field('petNames') <> nil then (ProtoInstance184.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if ProtoInstance184.Field('shaderNode') <> nil then (ProtoInstance184.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance184Inst := ProtoInstance184.Instantiate;
LayoutLayer95.FdChildren.Add(ProtoInstance184Inst);
ProtoInstance194 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare110);
ProtoInstance194.X3DName := 'pdeltaPI';
if ProtoInstance194.Field('sliderTranslation') <> nil then (ProtoInstance194.Field('sliderTranslation') as TSFVec3f).Value := Vector3(0, -0.8, 0);
if ProtoInstance194.Field('transformTranslation') <> nil then (ProtoInstance194.Field('transformTranslation') as TSFVec3f).Value := Vector3(0, 0, 0.1);
if ProtoInstance194.Field('sensorTranslation') <> nil then (ProtoInstance194.Field('sensorTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if ProtoInstance194.Field('textString') <> nil then (ProtoInstance194.Field('textString') as TMFString).Send(['pdelta=']);
if ProtoInstance194.Field('parameterScale') <> nil then (ProtoInstance194.Field('parameterScale') as TSFFloat).Value := 6.28;
if ProtoInstance194.Field('parameterName') <> nil then (ProtoInstance194.Field('parameterName') as TSFString).Value := 'pdelta';
if ProtoInstance194.Field('petNames') <> nil then (ProtoInstance194.Field('petNames') as TMFString).Send(['yottzumm2', 'group1-petname']);
if ProtoInstance194.Field('shaderNode') <> nil then (ProtoInstance194.Field('shaderNode') as TSFNode).Value := ComposedShader69;
ProtoInstance194Inst := ProtoInstance194.Instantiate;
LayoutLayer95.FdChildren.Add(ProtoInstance194Inst);
LayerSet17.FdLayers.Add(LayoutLayer95);
end;

procedure Initbumpyx_iteslidersPart12;
begin
Layer204 := TLayerNode.Create;
Layer204.Pickable := True;
Layer204.SetObjectType(['ALL']);
Viewpoint205 := TViewpointNode.Create;
Viewpoint205.Description := 'My Humanoids';
Viewpoint205.FieldOfView := 1.570796;
Viewpoint205.Position := Vector3(0, 1.75, 80);
Layer204.FdChildren.Add(Viewpoint205);
Script206 := TScriptNode.Create;
Script206.SetUrl(['../javascripts/X3DAvatar.js', 'https://raw.githubusercontent.com/coderextreme/JSONverse/refs/heads/main/public/javascripts/X3DAvatar.js']);
Script206.X3DName := 'HumanoidScript';
Script206.DirectOutput := True;
Script206.MustEvaluate := True;
Layer204.FdChildren.Add(Script206);
Group207 := TGroupNode.Create;
Group207.X3DName := 'humanoidGroup';
Group208 := TGroupNode.Create;
Group207.FdChildren.Add(Group208);
Layer204.FdChildren.Add(Group207);
LayerSet17.FdLayers.Add(Layer204);
Group16.FdChildren.Add(LayerSet17);
X3D0.AddChildren([Group16]);
end;

function Createbumpyx_itesliders: TX3DRootNode;
var
  Binder: Tbumpyx_iteslidersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript84List) do
    FreeAndNil(CompiledScript84List[_i]);
  SetLength(CompiledScript84List, 0);
  Initbumpyx_iteslidersPart0;
  Initbumpyx_iteslidersPart1;
  Initbumpyx_iteslidersPart2;
  Initbumpyx_iteslidersPart3;
  Initbumpyx_iteslidersPart4;
  Initbumpyx_iteslidersPart5;
  Initbumpyx_iteslidersPart6;
  Initbumpyx_iteslidersPart7;
  Initbumpyx_iteslidersPart8;
  Initbumpyx_iteslidersPart9;
  Initbumpyx_iteslidersPart10;
  Initbumpyx_iteslidersPart11;
  Initbumpyx_iteslidersPart12;
  Binder := Tbumpyx_iteslidersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerbumpyx_iteslidersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript84List) do
  begin
    CompiledScript84List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript84List[_i].Initialized) then
      CompiledScript84List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachbumpyx_iteslidersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript84List) do
  begin
    CompiledScript84List[_i].Detach;
    FreeAndNil(CompiledScript84List[_i]);
  end;
  SetLength(CompiledScript84List, 0);
end;

finalization
  while Length(CompiledScript84List) > 0 do
  begin
    FreeAndNil(CompiledScript84List[High(CompiledScript84List)]);
    SetLength(CompiledScript84List, Length(CompiledScript84List) - 1);
  end;
end.
