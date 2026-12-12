unit bub;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createbub: TX3DRootNode;
procedure RegisterbubScripts(const Scene: TCastleSceneCore);
procedure DetachbubScripts;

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
  TScript47Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fvelocity: TVector3;
    FField_velocity: TSFVec3f;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    FSFVec3f: Integer;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript47Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TbubScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  ProtoDeclare15: TX3DPrototype;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  ComposedCubeMapTexture22: TComposedCubeMapTextureNode;
  ImageTexture23: TImageTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ComposedShader29: TComposedShaderNode;
  ShaderPart30: TShaderPartNode;
  ShaderPart31: TShaderPartNode;
  FieldVal32: TSFInt32;
  FieldVal33: TSFVec3f;
  FieldVal34: TSFFloat;
  FieldVal35: TSFFloat;
  FieldVal36: TSFFloat;
  ComposedShader37: TComposedShaderNode;
  ShaderPart38: TShaderPartNode;
  ShaderPart39: TShaderPartNode;
  FieldVal40: TSFNode;
  FieldVal42: TSFVec3f;
  FieldVal43: TSFFloat;
  FieldVal44: TSFFloat;
  FieldVal45: TSFFloat;
  Sphere46: TSphereNode;
  Script47: TScriptNode;
  FieldVal48: TSFVec3f;
  FieldVal49: TSFVec3f;
  FieldVal50: TX3DEvent;
  CompiledScript47List: array of TScript47Script;
  TimeSensor51: TTimeSensorNode;
  NavigationInfo54: TNavigationInfoNode;
  Background55: TBackgroundNode;
  Viewpoint56: TViewpointNode;
  ProtoInstance57: TX3DPrototypeNode;
  ProtoInstance57Inst: TX3DNode;
  ProtoInstance58: TX3DPrototypeNode;
  ProtoInstance58Inst: TX3DNode;
  ProtoInstance59: TX3DPrototypeNode;
  ProtoInstance59Inst: TX3DNode;

constructor TScript47Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fvelocity := Vector3(0, 0, 0);
  FField_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  FSFVec3f := 0;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_velocity := AField_velocity;
  if AField_velocity <> nil then Fvelocity := AField_velocity.Value;
end;

class function TScript47Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript47Script;
begin
  Result := TScript47Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('velocity') as TSFVec3f);
end;

destructor TScript47Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
  inherited Destroy;
end;

procedure TScript47Script.Detach;
begin
end;

procedure TScript47Script.FlushOutputs(const Time: TX3DTime);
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
  if FDirty_velocity then
  begin
    FDirty_velocity := False;
    if FField_velocity <> nil then
    begin
      FField_velocity.Value := Fvelocity;
      FBack_velocity.Value := Fvelocity;
      if (FField_velocity.ParentNode is TX3DNode) and (TX3DNode(FField_velocity.ParentNode).Scene <> nil) then
        FField_velocity.EventOut.Send(FBack_velocity, TX3DNode(FField_velocity.ParentNode).Scene.NextEventTime)
      else
        FField_velocity.EventOut.Send(FBack_velocity, Time);
    end;
  end;
end;

procedure TScript47Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript47Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Ftranslation := Vector3(0, 0, 0);
  FDirty_translation := True;
  Fvelocity := Vector3(Random - 0.5, Random - 0.5, Random - 0.5);
  FDirty_velocity := True;
  FlushOutputs(Time);
end;

procedure TScript47Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  if Abs(Ftranslation.X) > 10 then
  begin
    Initialize(nil, Time);
  end
  else if Abs(Ftranslation.Y) > 10 then
  begin
    Initialize(nil, Time);
  end
  else if Abs(Ftranslation.Z) > 10 then
  begin
    Initialize(nil, Time);
  end
  else
  begin
    Fvelocity.X := Fvelocity.X + (Random * 0.2 - 0.1);
    FDirty_velocity := True;
    Fvelocity.Y := Fvelocity.Y + (Random * 0.2 - 0.1);
    FDirty_velocity := True;
    Fvelocity.Z := Fvelocity.Z + (Random * 0.2 - 0.1);
    FDirty_velocity := True;
  end;
  FlushOutputs(Time);
end;

procedure TbubScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script47_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript47List);
    Prefix := 'Script47_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript47List, Idx + 1);
    CompiledScript47List[Idx] := TScript47Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbubPart0;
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
X3D0.Components['Grouping'] := 3;
X3D0.Components['Core'] := 1;
X3D0.Meta['title'] := 'bub.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := '3 prismatic spheres';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group14 := TGroupNode.Create;
ProtoDeclare15 := CreateEmptyPrototype('Bubble');
ProtoDeclare15.X3DName := 'Bubble';
Transform18 := TTransformNode.Create;
Transform18.X3DName := 'transform';
Shape19 := TShapeNode.Create;
Shape19.X3DName := 'myShape';
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material21.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance20.Material := Material21;
ComposedCubeMapTexture22 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture22.X3DName := 'texture';
ImageTexture23 := TImageTextureNode.Create;
ImageTexture23.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture22.Front := ImageTexture23;
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture22.Back := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture22.Left := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
end;

procedure InitbubPart1;
begin
ImageTexture26.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture22.Right := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture22.Top := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture22.Bottom := ImageTexture28;
Appearance20.Texture := ComposedCubeMapTexture22;
ComposedShader29 := TComposedShaderNode.Create;
ComposedShader29.X3DName := 'x3dom';
ComposedShader29.Language := slGLSL;
ShaderPart30 := TShaderPartNode.Create;
ShaderPart30.SetUrl(['../shaders/x3dom.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x3dom.vs']);
ComposedShader29.FdParts.Add(ShaderPart30);
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.ShaderType := stFragment;
ShaderPart31.SetUrl(['../shaders/pc_bubbles.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/pc_bubbles.fs']);
ComposedShader29.FdParts.Add(ShaderPart31);
FieldVal32 := TSFInt32.CreateUndefined(ComposedShader29, True, 'cube');
ComposedShader29.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFVec3f.Create(ComposedShader29, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader29.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.Create(ComposedShader29, True, 'bias', 0.5);
ComposedShader29.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.Create(ComposedShader29, True, 'scale', 0.5);
ComposedShader29.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.Create(ComposedShader29, True, 'power', 2);
ComposedShader29.AddCustomFieldOrEvent(FieldVal36);
Appearance20.FdShaders.Add(ComposedShader29);
ComposedShader37 := TComposedShaderNode.Create;
ComposedShader37.X3DName := 'x_ite';
ComposedShader37.Language := slGLSL;
ShaderPart38 := TShaderPartNode.Create;
ShaderPart38.SetUrl(['../shaders/x_ite.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.vs']);
ComposedShader37.FdParts.Add(ShaderPart38);
ShaderPart39 := TShaderPartNode.Create;
ShaderPart39.ShaderType := stFragment;
ShaderPart39.SetUrl(['../shaders/x_itebubbles.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_itebubbles.fs']);
ComposedShader37.FdParts.Add(ShaderPart39);
end;

procedure InitbubPart2;
begin
FieldVal40 := TSFNode.CreateUndefined(ComposedShader37, True, 'cube');
ComposedShader37.AddCustomFieldOrEvent(FieldVal40);
FieldVal40.Value := ComposedCubeMapTexture22;
FieldVal42 := TSFVec3f.Create(ComposedShader37, True, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader37.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.Create(ComposedShader37, True, 'bias', 0.5);
ComposedShader37.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFFloat.Create(ComposedShader37, True, 'scale', 0.5);
ComposedShader37.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.Create(ComposedShader37, True, 'power', 2);
ComposedShader37.AddCustomFieldOrEvent(FieldVal45);
Appearance20.FdShaders.Add(ComposedShader37);
Shape19.Appearance := Appearance20;
Sphere46 := TSphereNode.Create;
Shape19.Geometry := Sphere46;
Transform18.FdChildren.Add(Shape19);
ProtoDeclare15.Node.FdChildren.Add(Transform18);
Script47 := TScriptNode.Create;
Script47.X3DName := 'Bounce';
FieldVal48 := TSFVec3f.CreateUndefined(Script47, True, 'translation');
Script47.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFVec3f.CreateUndefined(Script47, True, 'velocity');
Script47.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFTime.CreateEvent(Script47, 'set_fraction', True);
Script47.AddCustomFieldOrEvent(FieldVal50);
Script47.SetUrl(['compiled:' + LineEnding +
  'initialize=Script47_initialize' + LineEnding +
  'set_fraction=Script47_set_fraction']);
ProtoDeclare15.Node.FdChildren.Add(Script47);
TimeSensor51 := TTimeSensorNode.Create;
TimeSensor51.X3DName := 'TourTime';
TimeSensor51.CycleInterval := 0.15;
TimeSensor51.Loop := True;
ProtoDeclare15.Node.FdChildren.Add(TimeSensor51);
{ ROUTE TourTime.cycleTime TO Bounce.set_fraction }
ProtoDeclare15.Node.AddRoute(TimeSensor51.EventCycleTime, FieldVal50);
{ ROUTE Bounce.translation_changed TO transform.set_translation }
ProtoDeclare15.Node.AddRoute(FieldVal48.EventOut, Transform18.FdTranslation.EventIn);
X3D0.AddPrototype(ProtoDeclare15);
NavigationInfo54 := TNavigationInfoNode.Create;
Group14.FdChildren.Add(NavigationInfo54);
Background55 := TBackgroundNode.Create;
end;

procedure InitbubPart3;
begin
Background55.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background55.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background55.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background55.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background55.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background55.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group14.FdChildren.Add(Background55);
Viewpoint56 := TViewpointNode.Create;
Viewpoint56.Description := 'Look at the bubbles flying';
Viewpoint56.Position := Vector3(0, 0, 20);
Group14.FdChildren.Add(Viewpoint56);
ProtoInstance57 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance57Inst := ProtoInstance57.Instantiate;
Group14.FdChildren.Add(ProtoInstance57Inst);
ProtoInstance58 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance58Inst := ProtoInstance58.Instantiate;
Group14.FdChildren.Add(ProtoInstance58Inst);
ProtoInstance59 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare15);
ProtoInstance59Inst := ProtoInstance59.Instantiate;
Group14.FdChildren.Add(ProtoInstance59Inst);
X3D0.AddChildren([Group14]);
end;

function Createbub: TX3DRootNode;
var
  Binder: TbubScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript47List) do
    FreeAndNil(CompiledScript47List[_i]);
  SetLength(CompiledScript47List, 0);
  InitbubPart0;
  InitbubPart1;
  InitbubPart2;
  InitbubPart3;
  Binder := TbubScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbubScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript47List) do
  begin
    CompiledScript47List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript47List[_i].Initialized) then
      CompiledScript47List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachbubScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript47List) do
  begin
    CompiledScript47List[_i].Detach;
    FreeAndNil(CompiledScript47List[_i]);
  end;
  SetLength(CompiledScript47List, 0);
end;

finalization
  while Length(CompiledScript47List) > 0 do
  begin
    FreeAndNil(CompiledScript47List[High(CompiledScript47List)]);
    SetLength(CompiledScript47List, Length(CompiledScript47List) - 1);
  end;
end.
