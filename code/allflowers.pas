unit allflowers;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createallflowers: TX3DRootNode;
procedure RegisterallflowersScripts(const Scene: TCastleSceneCore);
procedure DetachallflowersScripts;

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
  TScript56Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fvelocity: TVector3;
    FEvent_velocity: TX3DEvent;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    Fa: Single;
    FEvent_a: TX3DEvent;
    FBack_a: TSFFloat;
    FDirty_a: Boolean;
    Fb: Single;
    FEvent_b: TX3DEvent;
    FBack_b: TSFFloat;
    FDirty_b: Boolean;
    Fc: Single;
    FEvent_c: TX3DEvent;
    FBack_c: TSFFloat;
    FDirty_c: Boolean;
    Fd: Single;
    FEvent_d: TX3DEvent;
    FBack_d: TSFFloat;
    FDirty_d: Boolean;
    Ftdelta: Single;
    FEvent_tdelta: TX3DEvent;
    FBack_tdelta: TSFFloat;
    FDirty_tdelta: Boolean;
    Fpdelta: Single;
    FEvent_pdelta: TX3DEvent;
    FBack_pdelta: TSFFloat;
    FDirty_pdelta: Boolean;
    FSFVec3f: Integer;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AEvent_velocity: TX3DEvent; const AEvent_a: TX3DEvent; const AEvent_b: TX3DEvent; const AEvent_c: TX3DEvent; const AEvent_d: TX3DEvent; const AEvent_tdelta: TX3DEvent; const AEvent_pdelta: TX3DEvent);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript56Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
    procedure Animate_flowers(const fraction: Single; const eventTime: Single; const Time: TX3DTime);
  end;

  TallflowersScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group12: TGroupNode;
  ProtoDeclare13: TX3DPrototype;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TMFString;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TMFString;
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
  FieldVal32: TX3DEvent;
  FieldVal33: TSFVec3f;
  FieldVal34: TX3DEvent;
  FieldVal35: TX3DEvent;
  FieldVal36: TX3DEvent;
  FieldVal37: TX3DEvent;
  FieldVal38: TX3DEvent;
  FieldVal39: TX3DEvent;
  FieldVal40: TX3DEvent;
  FieldVal41: TX3DEvent;
  FieldVal42: TX3DEvent;
  Sphere43: TSphereNode;
  Script44: TScriptNode;
  FieldVal45: TSFVec3f;
  FieldVal46: TSFInt32;
  FieldVal47: TSFInt32;
  FieldVal48: TX3DEvent;
  FieldVal49: TX3DEvent;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  Script56: TScriptNode;
  FieldVal57: TSFVec3f;
  FieldVal58: TX3DEvent;
  FieldVal59: TX3DEvent;
  FieldVal60: TX3DEvent;
  FieldVal61: TX3DEvent;
  FieldVal62: TX3DEvent;
  FieldVal63: TX3DEvent;
  FieldVal64: TX3DEvent;
  FieldVal65: TX3DEvent;
  CompiledScript56List: array of TScript56Script;
  TimeSensor66: TTimeSensorNode;
  NavigationInfo83: TNavigationInfoNode;
  Background84: TBackgroundNode;
  Group85: TGroupNode;
  ProtoInstance86: TX3DPrototypeNode;
  ProtoInstance86Inst: TX3DNode;
  ProtoInstance89: TX3DPrototypeNode;
  ProtoInstance89Inst: TX3DNode;
  ProtoInstance92: TX3DPrototypeNode;
  ProtoInstance92Inst: TX3DNode;
  Group95: TGroupNode;
  ProtoInstance96: TX3DPrototypeNode;
  ProtoInstance96Inst: TX3DNode;
  ProtoInstance99: TX3DPrototypeNode;
  ProtoInstance99Inst: TX3DNode;
  ProtoInstance102: TX3DPrototypeNode;
  ProtoInstance102Inst: TX3DNode;
  Group105: TGroupNode;
  ProtoInstance106: TX3DPrototypeNode;
  ProtoInstance106Inst: TX3DNode;
  ProtoInstance109: TX3DPrototypeNode;
  ProtoInstance109Inst: TX3DNode;
  ProtoInstance112: TX3DPrototypeNode;
  ProtoInstance112Inst: TX3DNode;
  Group115: TGroupNode;
  ProtoInstance116: TX3DPrototypeNode;
  ProtoInstance116Inst: TX3DNode;
  ProtoInstance119: TX3DPrototypeNode;
  ProtoInstance119Inst: TX3DNode;
  ProtoInstance122: TX3DPrototypeNode;
  ProtoInstance122Inst: TX3DNode;
  Group125: TGroupNode;
  ProtoInstance126: TX3DPrototypeNode;
  ProtoInstance126Inst: TX3DNode;
  ProtoInstance129: TX3DPrototypeNode;
  ProtoInstance129Inst: TX3DNode;
  ProtoInstance132: TX3DPrototypeNode;
  ProtoInstance132Inst: TX3DNode;

constructor TScript56Script.Create(const AHandlerPrefix: String; const AField_translation: TSFVec3f; const AEvent_velocity: TX3DEvent; const AEvent_a: TX3DEvent; const AEvent_b: TX3DEvent; const AEvent_c: TX3DEvent; const AEvent_d: TX3DEvent; const AEvent_tdelta: TX3DEvent; const AEvent_pdelta: TX3DEvent);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fvelocity := Vector3(0, 0, 0);
  FEvent_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  Fa := 0.0;
  FEvent_a := nil;
  FBack_a := TSFFloat.Create(nil, False, 'a', 0.0);
  FDirty_a := False;
  Fb := 0.0;
  FEvent_b := nil;
  FBack_b := TSFFloat.Create(nil, False, 'b', 0.0);
  FDirty_b := False;
  Fc := 0.0;
  FEvent_c := nil;
  FBack_c := TSFFloat.Create(nil, False, 'c', 0.0);
  FDirty_c := False;
  Fd := 0.0;
  FEvent_d := nil;
  FBack_d := TSFFloat.Create(nil, False, 'd', 0.0);
  FDirty_d := False;
  Ftdelta := 0.0;
  FEvent_tdelta := nil;
  FBack_tdelta := TSFFloat.Create(nil, False, 'tdelta', 0.0);
  FDirty_tdelta := False;
  Fpdelta := 0.0;
  FEvent_pdelta := nil;
  FBack_pdelta := TSFFloat.Create(nil, False, 'pdelta', 0.0);
  FDirty_pdelta := False;
  FSFVec3f := 0;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FEvent_velocity := AEvent_velocity;
  FEvent_a := AEvent_a;
  FEvent_b := AEvent_b;
  FEvent_c := AEvent_c;
  FEvent_d := AEvent_d;
  FEvent_tdelta := AEvent_tdelta;
  FEvent_pdelta := AEvent_pdelta;
end;

class function TScript56Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript56Script;
begin
  Result := TScript56Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.AnyEvent('velocity'), AScriptNode.AnyEvent('a'), AScriptNode.AnyEvent('b'), AScriptNode.AnyEvent('c'), AScriptNode.AnyEvent('d'), AScriptNode.AnyEvent('tdelta'), AScriptNode.AnyEvent('pdelta'));
end;

destructor TScript56Script.Destroy;
begin
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
  FreeAndNil(FBack_a);
  FreeAndNil(FBack_b);
  FreeAndNil(FBack_c);
  FreeAndNil(FBack_d);
  FreeAndNil(FBack_tdelta);
  FreeAndNil(FBack_pdelta);
  inherited Destroy;
end;

procedure TScript56Script.Detach;
begin
end;

procedure TScript56Script.FlushOutputs(const Time: TX3DTime);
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
    if FEvent_velocity <> nil then
    begin
      FBack_velocity.Value := Fvelocity;
      FEvent_velocity.Send(FBack_velocity, Time);
    end;
  end;
  if FDirty_a then
  begin
    FDirty_a := False;
    if FEvent_a <> nil then
    begin
      FBack_a.Value := Fa;
      FEvent_a.Send(FBack_a, Time);
    end;
  end;
  if FDirty_b then
  begin
    FDirty_b := False;
    if FEvent_b <> nil then
    begin
      FBack_b.Value := Fb;
      FEvent_b.Send(FBack_b, Time);
    end;
  end;
  if FDirty_c then
  begin
    FDirty_c := False;
    if FEvent_c <> nil then
    begin
      FBack_c.Value := Fc;
      FEvent_c.Send(FBack_c, Time);
    end;
  end;
  if FDirty_d then
  begin
    FDirty_d := False;
    if FEvent_d <> nil then
    begin
      FBack_d.Value := Fd;
      FEvent_d.Send(FBack_d, Time);
    end;
  end;
  if FDirty_tdelta then
  begin
    FDirty_tdelta := False;
    if FEvent_tdelta <> nil then
    begin
      FBack_tdelta.Value := Ftdelta;
      FEvent_tdelta.Send(FBack_tdelta, Time);
    end;
  end;
  if FDirty_pdelta then
  begin
    FDirty_pdelta := False;
    if FEvent_pdelta <> nil then
    begin
      FBack_pdelta.Value := Fpdelta;
      FEvent_pdelta.Send(FBack_pdelta, Time);
    end;
  end;
end;

procedure TScript56Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript56Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Ftranslation := Vector3(0, 0, 0);
  FDirty_translation := True;
  Fvelocity := Vector3(Random - 0.5, Random - 0.5, Random - 0.5);
  FDirty_velocity := True;
  FlushOutputs(Time);
end;

procedure TScript56Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
var
  j: Integer;
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  for j := 0 to 2 do
  begin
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
  end;
  Animate_flowers(0.0, 0.0, Time);
  FlushOutputs(Time);
end;

procedure TScript56Script.Animate_flowers(const fraction: Single; const eventTime: Single; const Time: TX3DTime);
var
  choice: Integer;
begin
  choice := Floor(Random * 4);
  case choice of
    0:
    begin
      Fa := Fa + (Random * 0.2 - 0.1);
      FDirty_a := True;
    end;
    1:
    begin
      Fb := Fb + (Random * 0.2 - 0.1);
      FDirty_b := True;
    end;
    2:
    begin
      Fc := Fc + (Random * 2 - 1);
      FDirty_c := True;
    end;
    3:
    begin
      Fd := Fd + (Random * 2 - 1);
      FDirty_d := True;
    end;
  end;
  Ftdelta := Ftdelta + (0.5);
  FDirty_tdelta := True;
  Fpdelta := Fpdelta + (0.5);
  FDirty_pdelta := True;
  if Fa > 1 then
  begin
    Fa := 0.5;
    FDirty_a := True;
  end;
  if Fb > 1 then
  begin
    Fb := 0.5;
    FDirty_b := True;
  end;
  if Fc < 1 then
  begin
    Fc := 4;
    FDirty_c := True;
  end;
  if Fd < 1 then
  begin
    Fd := 4;
    FDirty_d := True;
  end;
  if Fc > 10 then
  begin
    Fc := 4;
    FDirty_c := True;
  end;
  if Fd > 10 then
  begin
    Fd := 4;
    FDirty_d := True;
  end;
end;

procedure TallflowersScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script56_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript56List);
    Prefix := 'Script56_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript56List, Idx + 1);
    CompiledScript56List[Idx] := TScript56Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitallflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Core'] := 2;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Grouping'] := 2;
X3D0.Components['Scripting'] := 1;
X3D0.Components['Shaders'] := 1;
X3D0.Meta['title'] := 'allflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := 'Nov 13 2022';
X3D0.Meta['description'] := '3 Composed Shaders';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/allflowers.x3d';
Group12 := TGroupNode.Create;
ProtoDeclare13 := CreateEmptyPrototype('FlowerProto');
ProtoDeclare13.X3DName := 'FlowerProto';
FieldVal15 := TMFString.Create(nil, True, 'vertex', ['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare13.InterfaceDeclarations.Add(FieldDecl15);
FieldVal16 := TMFString.Create(nil, True, 'fragment', ['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare13.InterfaceDeclarations.Add(FieldDecl16);
Transform18 := TTransformNode.Create;
Transform18.X3DName := 'xform';
Shape19 := TShapeNode.Create;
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
end;

procedure InitallflowersPart1;
begin
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture22.Back := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture22.Left := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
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
ComposedShader29.X3DName := 'shader';
ComposedShader29.Language := slGLSL;
ShaderPart30 := TShaderPartNode.Create;
ShaderPart30.FieldOrEvent('url', True).IsClauseNamesAdd('vertex');
ComposedShader29.FdParts.Add(ShaderPart30);
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.ShaderType := stFragment;
ShaderPart31.FieldOrEvent('url', True).IsClauseNamesAdd('fragment');
ComposedShader29.FdParts.Add(ShaderPart31);
FieldVal32 := TSFNode.CreateEvent(ComposedShader29, 'cube', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFVec3f.Create(ComposedShader29, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader29.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.CreateEvent(ComposedShader29, 'bias', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.CreateEvent(ComposedShader29, 'scale', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.CreateEvent(ComposedShader29, 'power', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.CreateEvent(ComposedShader29, 'a', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.CreateEvent(ComposedShader29, 'b', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal38);
end;

procedure InitallflowersPart2;
begin
FieldVal39 := TSFFloat.CreateEvent(ComposedShader29, 'c', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.CreateEvent(ComposedShader29, 'd', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.CreateEvent(ComposedShader29, 'tdelta', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.CreateEvent(ComposedShader29, 'pdelta', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal42);
Appearance20.FdShaders.Add(ComposedShader29);
Shape19.Appearance := Appearance20;
Sphere43 := TSphereNode.Create;
Shape19.Geometry := Sphere43;
Transform18.FdChildren.Add(Shape19);
Script44 := TScriptNode.Create;
Script44.X3DName := 'AnimateCastle';
Script44.FdUrl.Items.Clear;
Script44.FdUrl.Items.Capacity := 1;
Script44.FdUrl.Items.Add('castlescript:' + LineEnding +
  '' + LineEnding +
  '{ CastleScript cannot call user-defined functions, only built-ins,' + LineEnding +
  '  so everything is inlined into the two event handlers. }' + LineEnding +
  '' + LineEnding +
  'function initialize(timestamp)' + LineEnding +
  '  (' + LineEnding +
  '  translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '  velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)' + LineEnding +
  '  )' + LineEnding +
  '' + LineEnding +
  'function set_fraction(value, timestamp)' + LineEnding +
  '  (' + LineEnding +
  '  { move, bouncing back to a fresh start when out of the +-10 box }' + LineEnding +
  '  translation := translation + velocity;' + LineEnding +
  '  j := 0;' + LineEnding +
  '  while(j < 3,' + LineEnding +
  '    (' + LineEnding +
  '    if(abs(vector_get(translation, 0)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '    if(abs(vector_get(translation, 1)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '    if(abs(vector_get(translation, 2)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '      velocity := vector(' + LineEnding +
  '        vector_get(velocity, 0) + random() * 0.2 - 0.1,' + LineEnding +
  '        vector_get(velocity, 1) + random() * 0.2 - 0.1,' + LineEnding +
  '        vector_get(velocity, 2) + random() * 0.2 - 0.1))));' + LineEnding +
  '    j := j + 1' + LineEnding +
  '    )' + LineEnding +
  '  );' + LineEnding +
  '' + LineEnding +
  '  { animate the shader parameters }' + LineEnding +
  '  choice := floor(random() * 4);' + LineEnding +
  '  if(choice = 0, a := a + random() * 0.2 - 0.1,' + LineEnding +
  '  if(choice = 1, b := b + random() * 0.2 - 0.1,' + LineEnding +
  '  if(choice = 2, c := c + random() * 2 - 1,' + LineEnding +
  '                 d := d + random() * 2 - 1)));' + LineEnding +
  '  tdelta := tdelta + 0.5;' + LineEnding +
  '  pdelta := pdelta + 0.5;' + LineEnding +
  '  when(a > 1, a := 0.5);' + LineEnding +
  '  when(b > 1, b := 0.5);' + LineEnding +
  '  when(c < 1, c := 4);' + LineEnding +
  '  when(d < 1, d := 4);' + LineEnding +
  '  when(c > 10, c := 4);' + LineEnding +
  '  when(d > 10, d := 4)' + LineEnding +
  '  )' + LineEnding +
  '' + LineEnding +
  '');
FieldVal45 := TSFVec3f.CreateUndefined(Script44, True, 'translation');
Script44.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFInt32.CreateUndefined(Script44, False, 'choice');
Script44.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFInt32.CreateUndefined(Script44, False, 'j');
Script44.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFVec3f.CreateEvent(Script44, 'velocity', False);
Script44.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFFloat.CreateEvent(Script44, 'set_fraction', True);
Script44.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.CreateEvent(Script44, 'a', False);
Script44.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFFloat.CreateEvent(Script44, 'b', False);
Script44.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateEvent(Script44, 'c', False);
Script44.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateEvent(Script44, 'd', False);
Script44.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateEvent(Script44, 'tdelta', False);
Script44.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFFloat.CreateEvent(Script44, 'pdelta', False);
Script44.AddCustomFieldOrEvent(FieldVal55);
end;

procedure InitallflowersPart3;
begin
Transform18.FdChildren.Add(Script44);
Script56 := TScriptNode.Create;
Script56.X3DName := 'Animate';
Script56.DirectOutput := True;
FieldVal57 := TSFVec3f.CreateUndefined(Script56, True, 'translation');
Script56.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TSFVec3f.CreateEvent(Script56, 'velocity', False);
Script56.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFFloat.CreateEvent(Script56, 'set_fraction', True);
Script56.AddCustomFieldOrEvent(FieldVal59);
FieldVal60 := TSFFloat.CreateEvent(Script56, 'a', False);
Script56.AddCustomFieldOrEvent(FieldVal60);
FieldVal61 := TSFFloat.CreateEvent(Script56, 'b', False);
Script56.AddCustomFieldOrEvent(FieldVal61);
FieldVal62 := TSFFloat.CreateEvent(Script56, 'c', False);
Script56.AddCustomFieldOrEvent(FieldVal62);
FieldVal63 := TSFFloat.CreateEvent(Script56, 'd', False);
Script56.AddCustomFieldOrEvent(FieldVal63);
FieldVal64 := TSFFloat.CreateEvent(Script56, 'tdelta', False);
Script56.AddCustomFieldOrEvent(FieldVal64);
FieldVal65 := TSFFloat.CreateEvent(Script56, 'pdelta', False);
Script56.AddCustomFieldOrEvent(FieldVal65);
Script56.SetUrl(['compiled:' + LineEnding +
  'initialize=Script56_initialize' + LineEnding +
  'set_fraction=Script56_set_fraction']);
Transform18.FdChildren.Add(Script56);
TimeSensor66 := TTimeSensorNode.Create;
TimeSensor66.X3DName := 'TourTime';
TimeSensor66.CycleInterval := 5;
TimeSensor66.Loop := True;
Transform18.FdChildren.Add(TimeSensor66);
ProtoDeclare13.Node.FdChildren.Add(Transform18);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
ProtoDeclare13.Node.AddRoute(TimeSensor66.AnyEvent('fraction_changed', True), FieldVal59);
{ ROUTE Animate.translation_changed TO xform.set_translation }
ProtoDeclare13.Node.AddRoute(FieldVal57.EventOut, Transform18.FdTranslation.EventIn);
{ ROUTE Animate.a TO shader.a }
ProtoDeclare13.Node.AddRoute(FieldVal60, FieldVal37);
{ ROUTE Animate.b TO shader.b }
ProtoDeclare13.Node.AddRoute(FieldVal61, FieldVal38);
{ ROUTE Animate.c TO shader.c }
ProtoDeclare13.Node.AddRoute(FieldVal62, FieldVal39);
end;

procedure InitallflowersPart4;
begin
{ ROUTE Animate.d TO shader.d }
ProtoDeclare13.Node.AddRoute(FieldVal63, FieldVal40);
{ ROUTE Animate.tdelta TO shader.tdelta }
ProtoDeclare13.Node.AddRoute(FieldVal64, FieldVal41);
{ ROUTE Animate.pdelta TO shader.pdelta }
ProtoDeclare13.Node.AddRoute(FieldVal65, FieldVal42);
{ ROUTE TourTime.fraction_changed TO AnimateCastle.set_fraction }
ProtoDeclare13.Node.AddRoute(TimeSensor66.AnyEvent('fraction_changed', True), FieldVal49);
{ ROUTE AnimateCastle.translation_changed TO xform.set_translation }
ProtoDeclare13.Node.AddRoute(FieldVal45.EventOut, Transform18.FdTranslation.EventIn);
{ ROUTE AnimateCastle.a TO shader.a }
ProtoDeclare13.Node.AddRoute(FieldVal50, FieldVal37);
{ ROUTE AnimateCastle.b TO shader.b }
ProtoDeclare13.Node.AddRoute(FieldVal51, FieldVal38);
{ ROUTE AnimateCastle.c TO shader.c }
ProtoDeclare13.Node.AddRoute(FieldVal52, FieldVal39);
{ ROUTE AnimateCastle.d TO shader.d }
ProtoDeclare13.Node.AddRoute(FieldVal53, FieldVal40);
{ ROUTE AnimateCastle.tdelta TO shader.tdelta }
ProtoDeclare13.Node.AddRoute(FieldVal54, FieldVal41);
{ ROUTE AnimateCastle.pdelta TO shader.pdelta }
ProtoDeclare13.Node.AddRoute(FieldVal55, FieldVal42);
X3D0.AddPrototype(ProtoDeclare13);
NavigationInfo83 := TNavigationInfoNode.Create;
Group12.FdChildren.Add(NavigationInfo83);
Background84 := TBackgroundNode.Create;
Background84.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background84.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background84.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background84.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background84.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background84.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group12.FdChildren.Add(Background84);
Group85 := TGroupNode.Create;
ProtoInstance86 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance86.Field('vertex') <> nil then (ProtoInstance86.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance86.Field('fragment') <> nil then (ProtoInstance86.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance86Inst := ProtoInstance86.Instantiate;
Group85.FdChildren.Add(ProtoInstance86Inst);
ProtoInstance89 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
end;

procedure InitallflowersPart5;
begin
if ProtoInstance89.Field('vertex') <> nil then (ProtoInstance89.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance89.Field('fragment') <> nil then (ProtoInstance89.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance89Inst := ProtoInstance89.Instantiate;
Group85.FdChildren.Add(ProtoInstance89Inst);
ProtoInstance92 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance92.Field('vertex') <> nil then (ProtoInstance92.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance92.Field('fragment') <> nil then (ProtoInstance92.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance92Inst := ProtoInstance92.Instantiate;
Group85.FdChildren.Add(ProtoInstance92Inst);
Group12.FdChildren.Add(Group85);
Group95 := TGroupNode.Create;
ProtoInstance96 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance96.Field('vertex') <> nil then (ProtoInstance96.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance96.Field('fragment') <> nil then (ProtoInstance96.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance96Inst := ProtoInstance96.Instantiate;
Group95.FdChildren.Add(ProtoInstance96Inst);
ProtoInstance99 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance99.Field('vertex') <> nil then (ProtoInstance99.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance99.Field('fragment') <> nil then (ProtoInstance99.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance99Inst := ProtoInstance99.Instantiate;
Group95.FdChildren.Add(ProtoInstance99Inst);
ProtoInstance102 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance102.Field('vertex') <> nil then (ProtoInstance102.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance102.Field('fragment') <> nil then (ProtoInstance102.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance102Inst := ProtoInstance102.Instantiate;
Group95.FdChildren.Add(ProtoInstance102Inst);
Group12.FdChildren.Add(Group95);
Group105 := TGroupNode.Create;
ProtoInstance106 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance106.Field('vertex') <> nil then (ProtoInstance106.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance106.Field('fragment') <> nil then (ProtoInstance106.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance106Inst := ProtoInstance106.Instantiate;
Group105.FdChildren.Add(ProtoInstance106Inst);
ProtoInstance109 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance109.Field('vertex') <> nil then (ProtoInstance109.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance109.Field('fragment') <> nil then (ProtoInstance109.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance109Inst := ProtoInstance109.Instantiate;
Group105.FdChildren.Add(ProtoInstance109Inst);
ProtoInstance112 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance112.Field('vertex') <> nil then (ProtoInstance112.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
end;

procedure InitallflowersPart6;
begin
if ProtoInstance112.Field('fragment') <> nil then (ProtoInstance112.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance112Inst := ProtoInstance112.Instantiate;
Group105.FdChildren.Add(ProtoInstance112Inst);
Group12.FdChildren.Add(Group105);
Group115 := TGroupNode.Create;
ProtoInstance116 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance116.Field('vertex') <> nil then (ProtoInstance116.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance116.Field('fragment') <> nil then (ProtoInstance116.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance116Inst := ProtoInstance116.Instantiate;
Group115.FdChildren.Add(ProtoInstance116Inst);
ProtoInstance119 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance119.Field('vertex') <> nil then (ProtoInstance119.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance119.Field('fragment') <> nil then (ProtoInstance119.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance119Inst := ProtoInstance119.Instantiate;
Group115.FdChildren.Add(ProtoInstance119Inst);
ProtoInstance122 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance122.Field('vertex') <> nil then (ProtoInstance122.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance122.Field('fragment') <> nil then (ProtoInstance122.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance122Inst := ProtoInstance122.Instantiate;
Group115.FdChildren.Add(ProtoInstance122Inst);
Group12.FdChildren.Add(Group115);
Group125 := TGroupNode.Create;
ProtoInstance126 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance126.Field('vertex') <> nil then (ProtoInstance126.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance126.Field('fragment') <> nil then (ProtoInstance126.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance126Inst := ProtoInstance126.Instantiate;
Group125.FdChildren.Add(ProtoInstance126Inst);
ProtoInstance129 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance129.Field('vertex') <> nil then (ProtoInstance129.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance129.Field('fragment') <> nil then (ProtoInstance129.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance129Inst := ProtoInstance129.Instantiate;
Group125.FdChildren.Add(ProtoInstance129Inst);
ProtoInstance132 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance132.Field('vertex') <> nil then (ProtoInstance132.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance132.Field('fragment') <> nil then (ProtoInstance132.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance132Inst := ProtoInstance132.Instantiate;
Group125.FdChildren.Add(ProtoInstance132Inst);
Group12.FdChildren.Add(Group125);
X3D0.AddChildren([Group12]);
end;

function Createallflowers: TX3DRootNode;
var
  Binder: TallflowersScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript56List) do
    FreeAndNil(CompiledScript56List[_i]);
  SetLength(CompiledScript56List, 0);
  InitallflowersPart0;
  InitallflowersPart1;
  InitallflowersPart2;
  InitallflowersPart3;
  InitallflowersPart4;
  InitallflowersPart5;
  InitallflowersPart6;
  Binder := TallflowersScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterallflowersScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript56List) do
  begin
    CompiledScript56List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript56List[_i].Initialized) then
      CompiledScript56List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure DetachallflowersScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript56List) do
  begin
    CompiledScript56List[_i].Detach;
    FreeAndNil(CompiledScript56List[_i]);
  end;
  SetLength(CompiledScript56List, 0);
end;

finalization
  while Length(CompiledScript56List) > 0 do
  begin
    FreeAndNil(CompiledScript56List[High(CompiledScript56List)]);
    SetLength(CompiledScript56List, Length(CompiledScript56List) - 1);
  end;
end.
