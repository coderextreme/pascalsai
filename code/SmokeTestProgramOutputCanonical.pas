unit SmokeTestProgramOutputCanonical;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function CreateSmokeTestProgramOutputCanonical: TX3DRootNode;
procedure RegisterSmokeTestProgramOutputCanonicalScripts(const Scene: TCastleSceneCore);
procedure DetachSmokeTestProgramOutputCanonicalScripts;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, X3DTime, CastleDownload;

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
  TScript43Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fenabled: Boolean;
    FField_enabled: TSFBool;
    FBack_enabled: TSFBool;
    FDirty_enabled: Boolean;
    FdiffuseColor: TVector3;
    FField_diffuseColor: TSFColor;
    FBack_diffuseColor: TSFColor;
    FDirty_diffuseColor: Boolean;
    FnewColor: TVector3;
    FEvent_newColor: TX3DEvent;
    FBack_newColor: TSFColor;
    FDirty_newColor: Boolean;
    FLastTime_set_enabled: TX3DTime;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_enabled: TSFBool; const AField_diffuseColor: TSFColor; const AEvent_newColor: TX3DEvent);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript43Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_enabled(Value: TX3DField; const Time: TX3DTime);
    procedure OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
    procedure ClockTrigger(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript96Script_MFVec3Array = array of TVector3;
  TScript96Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FcolorsOutput: TScript96Script_MFVec3Array;
    FEvent_colorsOutput: TX3DEvent;
    FBack_colorsOutput: TMFColor;
    FDirty_colorsOutput: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript96Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure ColorInput(Value: TX3DField; const Time: TX3DTime);
  end;

  TSmokeTestProgramOutputCanonicalScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group22: TGroupNode;
  X3DExternalPrototype23: TX3DExternalPrototype;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFString;
  ProtoDeclare25: TX3DPrototype;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TSFString;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TSFBool;
  Material30: TMaterialNode;
  TouchSensor31: TTouchSensorNode;
  ProtoDeclare32: TX3DPrototype;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TSFBool;
  FieldDecl35: TX3DInterfaceDeclaration;
  FieldVal35: TSFColor;
  FieldDecl36: TX3DInterfaceDeclaration;
  FieldVal36: TSFColor;
  FieldDecl37: TX3DInterfaceDeclaration;
  FieldVal37: TSFColor;
  FieldDecl38: TX3DInterfaceDeclaration;
  FieldVal38: TSFFloat;
  FieldDecl39: TX3DInterfaceDeclaration;
  FieldVal39: TSFFloat;
  FieldDecl40: TX3DInterfaceDeclaration;
  FieldVal40: TSFFloat;
  Material42: TMaterialNode;
  Script43: TScriptNode;
  FieldVal44: TSFBool;
  FieldVal45: TSFColor;
  FieldVal46: TX3DEvent;
  FieldVal47: TX3DEvent;
  CompiledScript43List: array of TScript43Script;
  ProtoDeclare48: TX3DPrototype;
  FieldDecl50: TX3DInterfaceDeclaration;
  FieldVal50: TSFString;
  WorldInfo52: TWorldInfoNode;
  ProtoDeclare53: TX3DPrototype;
  ProgramShader56: TProgramShaderNode;
  ViewpointGroup57: TViewpointGroupNode;
  Viewpoint58: TViewpointNode;
  Viewpoint59: TViewpointNode;
  NavigationInfo60: TNavigationInfoNode;
  WorldInfo61: TWorldInfoNode;
  MetadataString64: TMetadataStringNode;
  LayerSet65: TLayerSetNode;
  Transform66: TTransformNode;
  Anchor67: TAnchorNode;
  Shape68: TShapeNode;
  Appearance69: TAppearanceNode;
  Material70: TMaterialNode;
  ImageTexture71: TImageTextureNode;
  Box72: TBoxNode;
  Shape73: TShapeNode;
  Appearance74: TAppearanceNode;
  Material75: TMaterialNode;
  IndexedLineSet76: TIndexedLineSetNode;
  Coordinate77: TCoordinateNode;
  PositionInterpolator78: TPositionInterpolatorNode;
  TimeSensor79: TTimeSensorNode;
  Transform80: TTransformNode;
  Shape81: TShapeNode;
  Appearance82: TAppearanceNode;
  Text84: TTextNode;
  MetadataSet85: TMetadataSetNode;
  MetadataString86: TMetadataStringNode;
  MetadataString87: TMetadataStringNode;
  FontStyle88: TFontStyleNode;
  Collision89: TCollisionNode;
  Shape90: TShapeNode;
  Text91: TTextNode;
  OrientationInterpolator92: TOrientationInterpolatorNode;
  TimeSensor93: TTimeSensorNode;
  Group94: TGroupNode;
  Background95: TBackgroundNode;
  Script96: TScriptNode;
  FieldVal97: TX3DEvent;
  FieldVal98: TX3DEvent;
  CompiledScript96List: array of TScript96Script;
  ColorInterpolator99: TColorInterpolatorNode;
  TimeSensor100: TTimeSensorNode;
  Shape101: TShapeNode;
  Appearance102: TAppearanceNode;
  ProtoInstance103: TX3DPrototypeNode;
  ProtoInstance103Inst: TX3DNode;
  Sphere105: TSphereNode;
  Shape106: TShapeNode;
  Appearance107: TAppearanceNode;
  ProtoInstance108: TX3DPrototypeNode;
  ProtoInstance108Inst: TX3DNode;
  Cone110: TConeNode;
  Shape111: TShapeNode;
  Appearance112: TAppearanceNode;
  Cylinder114: TCylinderNode;
  Inline115: TInlineNode;
  Group116: TGroupNode;
  Shape117: TShapeNode;
  MetadataString118: TMetadataStringNode;
  Appearance119: TAppearanceNode;
  ProtoInstance120: TX3DPrototypeNode;
  ProtoInstance120Inst: TX3DNode;
  Cone121: TConeNode;
  Group122: TGroupNode;
  Sound123: TSoundNode;
  AudioClip124: TAudioClipNode;
  Sound125: TSoundNode;
  MovieTexture126: TMovieTextureNode;
  Shape127: TShapeNode;
  Appearance128: TAppearanceNode;
  Material129: TMaterialNode;
  Extrusion130: TExtrusionNode;
  Group131: TGroupNode;
  ProtoInstance132: TX3DPrototypeNode;
  ProtoInstance132Inst: TX3DNode;
  Group134: TGroupNode;
  ProtoInstance135: TX3DPrototypeNode;
  ProtoInstance135Inst: TX3DNode;
  Transform136: TTransformNode;
  Shape137: TShapeNode;
  Appearance138: TAppearanceNode;
  ProgramShader139: TProgramShaderNode;
  ShaderProgram140: TShaderProgramNode;
  ProtoInstance141: TX3DPrototypeNode;
  ProtoInstance141Inst: TX3DNode;
  ComposedShader142: TComposedShaderNode;
  ShaderPart143: TShaderPartNode;
  Import144: TX3DImport;

constructor TScript43Script.Create(const AHandlerPrefix: String; const AField_enabled: TSFBool; const AField_diffuseColor: TSFColor; const AEvent_newColor: TX3DEvent);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fenabled := False;
  FField_enabled := nil;
  FBack_enabled := TSFBool.Create(nil, False, 'enabled', False);
  FDirty_enabled := False;
  FdiffuseColor := Vector3(0, 0, 0);
  FField_diffuseColor := nil;
  FBack_diffuseColor := TSFColor.Create(nil, False, 'diffuseColor', Vector3(0, 0, 0));
  FDirty_diffuseColor := False;
  FnewColor := Vector3(0, 0, 0);
  FEvent_newColor := nil;
  FBack_newColor := TSFColor.Create(nil, False, 'newColor', Vector3(0, 0, 0));
  FDirty_newColor := False;
  FLastTime_set_enabled := TX3DTime.Oldest;
  FField_enabled := AField_enabled;
  if AField_enabled <> nil then Fenabled := AField_enabled.Value;
  FField_diffuseColor := AField_diffuseColor;
  if AField_diffuseColor <> nil then FdiffuseColor := AField_diffuseColor.Value;
  FEvent_newColor := AEvent_newColor;
  if FField_enabled <> nil then
    FField_enabled.EventIn.AddNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
end;

class function TScript43Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript43Script;
begin
  Result := TScript43Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('enabled') as TSFBool, AScriptNode.FieldOrEvent('diffuseColor') as TSFColor, AScriptNode.AnyEvent('newColor'));
end;

destructor TScript43Script.Destroy;
begin
  FreeAndNil(FBack_enabled);
  FreeAndNil(FBack_diffuseColor);
  FreeAndNil(FBack_newColor);
  inherited Destroy;
end;

procedure TScript43Script.Detach;
begin
  if FField_enabled <> nil then
  begin
    FField_enabled.EventIn.RemoveNotification({$ifdef FPC}@{$endif}OnNotif_set_enabled);
    FField_enabled := nil;
  end;
end;

procedure TScript43Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_enabled then
  begin
    FDirty_enabled := False;
    if FField_enabled <> nil then
    begin
      FField_enabled.Value := Fenabled;
      FBack_enabled.Value := Fenabled;
      if (FField_enabled.ParentNode is TX3DNode) and (TX3DNode(FField_enabled.ParentNode).Scene <> nil) then
        FField_enabled.EventOut.Send(FBack_enabled, TX3DNode(FField_enabled.ParentNode).Scene.NextEventTime)
      else
        FField_enabled.EventOut.Send(FBack_enabled, Time);
    end;
  end;
  if FDirty_diffuseColor then
  begin
    FDirty_diffuseColor := False;
    if FField_diffuseColor <> nil then
    begin
      FField_diffuseColor.Value := FdiffuseColor;
      FBack_diffuseColor.Value := FdiffuseColor;
      if (FField_diffuseColor.ParentNode is TX3DNode) and (TX3DNode(FField_diffuseColor.ParentNode).Scene <> nil) then
        FField_diffuseColor.EventOut.Send(FBack_diffuseColor, TX3DNode(FField_diffuseColor.ParentNode).Scene.NextEventTime)
      else
        FField_diffuseColor.EventOut.Send(FBack_diffuseColor, Time);
    end;
  end;
  if FDirty_newColor then
  begin
    FDirty_newColor := False;
    if FEvent_newColor <> nil then
    begin
      FBack_newColor.Value := FnewColor;
      FEvent_newColor.Send(FBack_newColor, Time);
    end;
  end;
end;

procedure TScript43Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'enabled', {$ifdef FPC}@{$endif}Set_enabled);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'clockTrigger', {$ifdef FPC}@{$endif}ClockTrigger);
end;

procedure TScript43Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  FnewColor := FdiffuseColor;
  FDirty_newColor := True;
  FlushOutputs(Time);
end;

procedure TScript43Script.OnNotif_set_enabled(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
begin
  Set_enabled(Value, Time);
end;

procedure TScript43Script.Set_enabled(Value: TX3DField; const Time: TX3DTime);
begin
  if (Time.Seconds = FLastTime_set_enabled.Seconds) and (Time.PlusTicks = FLastTime_set_enabled.PlusTicks) then Exit;
  FLastTime_set_enabled := Time;
  Fenabled := (Value as TSFBool).Value;
  FDirty_enabled := True;
  FlushOutputs(Time);
end;

procedure TScript43Script.ClockTrigger(Value: TX3DField; const Time: TX3DTime);
var
  red: Single;
  green: Single;
  blue: Single;
begin
  if not (Fenabled) then
    Exit;
  red := FnewColor.X;
  green := FnewColor.Y;
  blue := FnewColor.Z;
  FnewColor := Vector3((red + 0.02) mod 1, (green + 0.03) mod 1, (blue + 0.04) mod 1);
  FDirty_newColor := True;
  if Fenabled then
  begin
    WriteLn('diffuseColor=(' + FloatToStr(red) + ',' + FloatToStr(green) + ',' + FloatToStr(blue) + ') newColor=' + FnewColor.ToString + #10);
  end;
  FlushOutputs(Time);
end;

constructor TScript96Script.Create(const AHandlerPrefix: String; const AEvent_colorsOutput: TX3DEvent);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FcolorsOutput := nil;
  FEvent_colorsOutput := nil;
  FBack_colorsOutput := TMFColor.CreateUndefined(nil, False, 'colorsOutput');
  FDirty_colorsOutput := False;
  FEvent_colorsOutput := AEvent_colorsOutput;
end;

class function TScript96Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript96Script;
begin
  Result := TScript96Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('colorsOutput'));
end;

destructor TScript96Script.Destroy;
begin
  FreeAndNil(FBack_colorsOutput);
  inherited Destroy;
end;

procedure TScript96Script.Detach;
begin
end;

procedure TScript96Script.FlushOutputs(const Time: TX3DTime);
var
  _i: Integer;
begin
  if FDirty_colorsOutput then
  begin
    FDirty_colorsOutput := False;
    if FEvent_colorsOutput <> nil then
    begin
      FBack_colorsOutput.Items.Clear;
      for _i := 0 to High(FcolorsOutput) do
        FBack_colorsOutput.Items.Add(FcolorsOutput[_i]);
      FEvent_colorsOutput.Send(FBack_colorsOutput, Time);
    end;
  end;
end;

procedure TScript96Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'colorInput', {$ifdef FPC}@{$endif}ColorInput);
end;

procedure TScript96Script.ColorInput(Value: TX3DField; const Time: TX3DTime);
begin
  FcolorsOutput := [(Value as TSFColor).Value];
  FDirty_colorsOutput := True;
  FlushOutputs(Time);
end;

procedure TSmokeTestProgramOutputCanonicalScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script43_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript43List);
    Prefix := 'Script43_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_enabled=' + Prefix + 'set_enabled' + LineEnding +
      'enabled=' + Prefix + 'enabled' + LineEnding +
      'clockTrigger=' + Prefix + 'clockTrigger']);
    SetLength(CompiledScript43List, Idx + 1);
    CompiledScript43List[Idx] := TScript43Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script96_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript96List);
    Prefix := 'Script96_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'colorInput=' + Prefix + 'colorInput']);
    SetLength(CompiledScript96List, Idx + 1);
    CompiledScript96List[Idx] := TScript96Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitSmokeTestProgramOutputCanonicalPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Navigation'] := 3;
X3D0.Components['Shaders'] := 1;
X3D0.Components['Layering'] := 1;
X3D0.Meta['title'] := 'HelloWorldProgramOutput.x3d';
X3D0.Meta['description'] := 'Example HelloWorldProgram creates an X3D model using the X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['reference'] := 'https://www.web3d.org/specifications/java/X3DJSAIL.html';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.6, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'HelloWorldProgramOutput.java';
X3D0.Meta['generator'] := 'X3D Java Scene Access Interface Library (X3DJSAIL)';
X3D0.Meta['generator'] := 'https://www.web3d.org/specifications/java/examples/HelloWorldProgram.java';
X3D0.Meta['generator'] := 'Netbeans http://www.netbeans.org';
X3D0.Meta['created'] := '6 September 2016';
X3D0.Meta['modified'] := 'Wed, 09 Dec 2026 08:56:08 GMT';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['reference'] := 'https://sourceforge.net/p/x3d/code/HEAD/tree/www.web3d.org/x3d/stylesheets/java/examples/HelloWorldProgramOutput.x3d';
X3D0.Meta['reference'] := 'Console output, ClassicVRML encoding, VRML97 encoding and pretty-print documentation:';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.txt';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.x3dv';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.wrl';
X3D0.Meta['reference'] := 'HelloWorldProgramOutput.html';
Group22 := TGroupNode.Create;
X3DExternalPrototype23 := TX3DExternalPrototype.Create;
X3DExternalPrototype23.X3DName := 'ArtDeco02Material';
X3DExternalPrototype23.UrlList.Send(['http://X3dGraphics.com/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3d#ArtDeco02Material', 'http://X3dGraphics.com/examples/X3dForWebAuthors/Chapter14Prototypes/ArtDecoPrototypesExcerpt.x3dv#ArtDeco02Material']);
FieldVal24 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
X3DExternalPrototype23.InterfaceDeclarations.Add(FieldDecl24);
if X3D0.BaseUrl <> '' then X3DExternalPrototype23.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype23.BaseUrl := 'castle-data:/';
X3DExternalPrototype23.LoadReferenced(X3D0.ForceVersion);
X3D0.AddPrototype(X3DExternalPrototype23);
ProtoDeclare25 := CreateEmptyPrototype('ArtDeco01Material');
ProtoDeclare25.X3DName := 'ArtDeco01Material';
FieldVal27 := TSFString.Create(nil, True, 'description', 'ArtDeco01Material prototype is a Material node');
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitSmokeTestProgramOutputCanonicalPart1;
begin
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare25.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare25.InterfaceDeclarations.Add(FieldDecl28);
Material30 := TMaterialNode.Create;
Material30.AmbientIntensity := 0.25;
Material30.DiffuseColor := Vector3(0.282435, 0.085159, 0.134462);
Material30.SpecularColor := Vector3(0.276305, 0.11431, 0.139857);
Material30.Shininess := 0.127273;
ProtoDeclare25.Node.FdChildren.Add(Material30);
TouchSensor31 := TTouchSensorNode.Create;
TouchSensor31.FieldOrEvent('description', True).IsClauseNamesAdd('description');
TouchSensor31.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
ProtoDeclare25.Node.FdChildren.Add(TouchSensor31);
X3D0.AddPrototype(ProtoDeclare25);
ProtoDeclare32 := CreateEmptyPrototype('MaterialModulator');
ProtoDeclare32.X3DName := 'MaterialModulator';
FieldVal34 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TSFColor.CreateUndefined(nil, True, 'diffuseColor');
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl35);
FieldVal36 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.05, 0.05, 0.5));
FieldDecl36 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl36.FieldOrEvent := FieldVal36;
FieldVal36.ParentInterfaceDeclaration := FieldDecl36;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl36);
FieldVal37 := TSFColor.CreateUndefined(nil, True, 'specularColor');
FieldDecl37 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl37.FieldOrEvent := FieldVal37;
FieldVal37.ParentInterfaceDeclaration := FieldDecl37;
end;

procedure InitSmokeTestProgramOutputCanonicalPart2;
begin
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl37);
FieldVal38 := TSFFloat.CreateUndefined(nil, True, 'transparency');
FieldDecl38 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl38.FieldOrEvent := FieldVal38;
FieldVal38.ParentInterfaceDeclaration := FieldDecl38;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl38);
FieldVal39 := TSFFloat.CreateUndefined(nil, True, 'shininess');
FieldDecl39 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl39.FieldOrEvent := FieldVal39;
FieldVal39.ParentInterfaceDeclaration := FieldDecl39;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl39);
FieldVal40 := TSFFloat.CreateUndefined(nil, True, 'ambientIntensity');
FieldDecl40 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl40.FieldOrEvent := FieldVal40;
FieldVal40.ParentInterfaceDeclaration := FieldDecl40;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl40);
Material42 := TMaterialNode.Create;
Material42.X3DName := 'MaterialNode';
Material42.FieldOrEvent('ambientIntensity', True).IsClauseNamesAdd('ambientIntensity');
Material42.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material42.FieldOrEvent('specularColor', True).IsClauseNamesAdd('specularColor');
Material42.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Material42.FieldOrEvent('shininess', True).IsClauseNamesAdd('shininess');
Material42.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
ProtoDeclare32.Node.FdChildren.Add(Material42);
Script43 := TScriptNode.Create;
Script43.X3DName := 'MaterialModulatorScript';
FieldVal44 := TSFBool.CreateUndefined(Script43, True, 'enabled');
Script43.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFColor.CreateUndefined(Script43, True, 'diffuseColor');
Script43.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFColor.CreateEvent(Script43, 'newColor', False);
Script43.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFTime.CreateEvent(Script43, 'clockTrigger', True);
Script43.AddCustomFieldOrEvent(FieldVal47);
Script43.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
Script43.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Script43.SetUrl(['compiled:' + LineEnding +
  'initialize=Script43_initialize' + LineEnding +
  'set_enabled=Script43_set_enabled' + LineEnding +
  'enabled=Script43_enabled' + LineEnding +
  'clockTrigger=Script43_clockTrigger']);
ProtoDeclare32.Node.FdChildren.Add(Script43);
X3D0.AddPrototype(ProtoDeclare32);
end;

procedure InitSmokeTestProgramOutputCanonicalPart3;
begin
ProtoDeclare48 := CreateEmptyPrototype('NewWorldInfo');
ProtoDeclare48.X3DName := 'NewWorldInfo';
FieldVal50 := TSFString.CreateUndefined(nil, False, 'description');
FieldDecl50 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl50.FieldOrEvent := FieldVal50;
FieldVal50.ParentInterfaceDeclaration := FieldDecl50;
ProtoDeclare48.InterfaceDeclarations.Add(FieldDecl50);
WorldInfo52 := TWorldInfoNode.Create;
ProtoDeclare48.Node.FdChildren.Add(WorldInfo52);
X3D0.AddPrototype(ProtoDeclare48);
ProtoDeclare53 := CreateEmptyPrototype('ShaderProto');
ProtoDeclare53.X3DName := 'ShaderProto';
ProgramShader56 := TProgramShaderNode.Create;
ProtoDeclare53.Node.FdChildren.Add(ProgramShader56);
X3D0.AddPrototype(ProtoDeclare53);
ViewpointGroup57 := TViewpointGroupNode.Create;
ViewpointGroup57.Description := 'Available viewpoints';
Viewpoint58 := TViewpointNode.Create;
Viewpoint58.X3DName := 'DefaultView';
Viewpoint58.Description := 'Hello X3DJSAIL';
ViewpointGroup57.FdChildren.Add(Viewpoint58);
Viewpoint59 := TViewpointNode.Create;
Viewpoint59.X3DName := 'TopDownView';
Viewpoint59.Description := 'top-down view from above';
Viewpoint59.Position := Vector3(0, 100, 0);
Viewpoint59.Orientation := Vector4(1, 0, 0, -1.570796);
ViewpointGroup57.FdChildren.Add(Viewpoint59);
Group22.FdChildren.Add(ViewpointGroup57);
NavigationInfo60 := TNavigationInfoNode.Create;
NavigationInfo60.SetType(['EXAMINE', 'FLY', 'ANY']);
Group22.FdChildren.Add(NavigationInfo60);
WorldInfo61 := TWorldInfoNode.Create;
WorldInfo61.X3DName := 'WorldInfoDEF';
WorldInfo61.Title := 'HelloWorldProgram produced by X3D Java SAI Library (X3DJSAIL)';
Group22.FdChildren.Add(WorldInfo61);
Group22.FdChildren.Add(WorldInfo61);
Group22.FdChildren.Add(WorldInfo61);
MetadataString64 := TMetadataStringNode.Create;
MetadataString64.X3DName := 'scene_addChildMetadata';
MetadataString64.X3DName := 'test';
end;

procedure InitSmokeTestProgramOutputCanonicalPart4;
begin
MetadataString64.SetValue(['Top-level root Metadata node beneath Scene needs to be one of ''-children'' in JSON encoding']);
Group22.FdMetadata.Value := MetadataString64;
LayerSet65 := TLayerSetNode.Create;
LayerSet65.X3DName := 'scene_addChildLayerSetTest';
Group22.FdChildren.Add(LayerSet65);
Transform66 := TTransformNode.Create;
Transform66.X3DName := 'LogoGeometryTransform';
Transform66.Translation := Vector3(1.01, 1.5, 0);
Anchor67 := TAnchorNode.Create;
Anchor67.Description := 'select for X3D Java SAI Library (X3DJSAIL) description';
Anchor67.SetUrl(['../X3DJSAIL.html', 'https://www.web3d.org/specifications/java/X3DJSAIL.html']);
Shape68 := TShapeNode.Create;
Shape68.X3DName := 'BoxShape';
Appearance69 := TAppearanceNode.Create;
Material70 := TMaterialNode.Create;
Material70.X3DName := 'GreenMaterial';
Material70.DiffuseColor := Vector3(0, 1, 1);
Material70.EmissiveColor := Vector3(0.8, 0, 0);
Material70.Transparency := 0.1;
Appearance69.Material := Material70;
ImageTexture71 := TImageTextureNode.Create;
ImageTexture71.SetUrl(['images/X3dJavaSceneAccessInterfaceSaiLibrary.png', 'https://www.web3d.org/specifications/java/examples/images/X3dJavaSceneAccessInterfaceSaiLibrary.png']);
Appearance69.Texture := ImageTexture71;
Shape68.Appearance := Appearance69;
Box72 := TBoxNode.Create;
Box72.X3DName := 'test-NMTOKEN_regex_0123456789';
Shape68.Geometry := Box72;
Anchor67.FdChildren.Add(Shape68);
Transform66.FdChildren.Add(Anchor67);
Group22.FdChildren.Add(Transform66);
Shape73 := TShapeNode.Create;
Shape73.X3DName := 'LineShape';
Appearance74 := TAppearanceNode.Create;
Material75 := TMaterialNode.Create;
Material75.EmissiveColor := Vector3(0.6, 0.1960784, 0.8);
Appearance74.Material := Material75;
Shape73.Appearance := Appearance74;
IndexedLineSet76 := TIndexedLineSetNode.Create;
IndexedLineSet76.SetCoordIndex([0, 1, 2, 3, 4, 0]);
Coordinate77 := TCoordinateNode.Create;
end;

procedure InitSmokeTestProgramOutputCanonicalPart5;
begin
Coordinate77.SetPoint([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
IndexedLineSet76.Coord := Coordinate77;
Shape73.Geometry := IndexedLineSet76;
Group22.FdChildren.Add(Shape73);
PositionInterpolator78 := TPositionInterpolatorNode.Create;
PositionInterpolator78.X3DName := 'BoxPathAnimator';
PositionInterpolator78.SetKey([0, 0.125, 0.375, 0.625, 0.875, 1]);
PositionInterpolator78.SetKeyValue([Vector3(0, 1.5, 0), Vector3(2, 1.5, 0), Vector3(2, 1.5, -2), Vector3(-2, 1.5, -2), Vector3(-2, 1.5, 0), Vector3(0, 1.5, 0)]);
Group22.FdChildren.Add(PositionInterpolator78);
TimeSensor79 := TTimeSensorNode.Create;
TimeSensor79.X3DName := 'OrbitClock';
TimeSensor79.CycleInterval := 8;
TimeSensor79.Loop := True;
Group22.FdChildren.Add(TimeSensor79);
Transform80 := TTransformNode.Create;
Transform80.X3DName := 'TextTransform';
Transform80.Translation := Vector3(0, -1.5, 0);
Transform80.Rotation := Vector4(0, 1, 0, 0.631460262156057);
Shape81 := TShapeNode.Create;
Appearance82 := TAppearanceNode.Create;
Appearance82.Material := Material70;
Shape81.Appearance := Appearance82;
Text84 := TTextNode.Create;
Text84.SetText(['X3D Java', 'SAI Library', 'X3DJSAIL']);
MetadataSet85 := TMetadataSetNode.Create;
MetadataSet85.X3DName := 'EscapedQuotationMarksMetadataSet';
MetadataString86 := TMetadataStringNode.Create;
MetadataString86.X3DName := 'quotesTestC';
MetadataString86.SetValue(['MFString example C, backslash-escaped quotes: He said, "Immel did it!"']);
MetadataSet85.FdValue.Add(MetadataString86);
MetadataString87 := TMetadataStringNode.Create;
MetadataString87.X3DName := 'extraChildTest';
MetadataString87.SetValue(['checks MetadataSetObject addValue() method']);
MetadataSet85.FdValue.Add(MetadataString87);
Text84.FdMetadata.Value := MetadataSet85;
FontStyle88 := TFontStyleNode.Create;
FontStyle88.Justify := fjMiddle;
FontStyle88.JustifyMinor := fjMiddle;
Text84.FontStyle := FontStyle88;
Shape81.Geometry := Text84;
end;

procedure InitSmokeTestProgramOutputCanonicalPart6;
begin
Transform80.FdChildren.Add(Shape81);
Collision89 := TCollisionNode.Create;
Shape90 := TShapeNode.Create;
Shape90.X3DName := 'ProxyShape';
Text91 := TTextNode.Create;
Text91.SetText(['One, Two, Text', 'He said, "Immel did it!" ""']);
Shape90.Geometry := Text91;
Collision89.Proxy := Shape90;
Transform80.FdChildren.Add(Collision89);
Group22.FdChildren.Add(Transform80);
OrientationInterpolator92 := TOrientationInterpolatorNode.Create;
OrientationInterpolator92.X3DName := 'SpinInterpolator';
OrientationInterpolator92.SetKey([0, 0.5, 1]);
OrientationInterpolator92.SetKeyValue([Vector4(0, 1, 0, 4.712389), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 1.5707964)]);
Group22.FdChildren.Add(OrientationInterpolator92);
TimeSensor93 := TTimeSensorNode.Create;
TimeSensor93.X3DName := 'SpinClock';
TimeSensor93.CycleInterval := 5;
TimeSensor93.Loop := True;
Group22.FdChildren.Add(TimeSensor93);
Group94 := TGroupNode.Create;
Group94.X3DName := 'BackgroundGroup';
Background95 := TBackgroundNode.Create;
Background95.X3DName := 'GradualBackground';
Group94.FdChildren.Add(Background95);
Script96 := TScriptNode.Create;
Script96.X3DName := 'colorTypeConversionScript';
FieldVal97 := TSFColor.CreateEvent(Script96, 'colorInput', True);
Script96.AddCustomFieldOrEvent(FieldVal97);
FieldVal98 := TMFColor.CreateEvent(Script96, 'colorsOutput', False);
Script96.AddCustomFieldOrEvent(FieldVal98);
Script96.SetUrl(['compiled:' + LineEnding +
  'colorInput=Script96_colorInput']);
Group94.FdChildren.Add(Script96);
ColorInterpolator99 := TColorInterpolatorNode.Create;
ColorInterpolator99.X3DName := 'ColorAnimator';
ColorInterpolator99.SetKey([0, 0.5, 1]);
ColorInterpolator99.SetKeyValue([Vector3(0.9411765, 1, 1), Vector3(0.2941177, 0, 0.509804), Vector3(0.9411765, 1, 1)]);
Group94.FdChildren.Add(ColorInterpolator99);
TimeSensor100 := TTimeSensorNode.Create;
TimeSensor100.X3DName := 'ColorClock';
end;

procedure InitSmokeTestProgramOutputCanonicalPart7;
begin
TimeSensor100.CycleInterval := 60;
TimeSensor100.Loop := True;
Group94.FdChildren.Add(TimeSensor100);
Group22.FdChildren.Add(Group94);
Shape101 := TShapeNode.Create;
Shape101.X3DName := 'TestShape1';
Appearance102 := TAppearanceNode.Create;
Appearance102.X3DName := 'TestAppearance1';
ProtoInstance103 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare25);
if ProtoInstance103.Field('description') <> nil then (ProtoInstance103.Field('description') as TSFString).Value := 'ArtDeco01Material can substitute for a Material node';
ProtoInstance103Inst := ProtoInstance103.Instantiate;
Appearance102.FdMaterial.Value := ProtoInstance103Inst;
Shape101.Appearance := Appearance102;
Sphere105 := TSphereNode.Create;
Sphere105.Radius := 0.001;
Shape101.Geometry := Sphere105;
Group22.FdChildren.Add(Shape101);
Shape106 := TShapeNode.Create;
Shape106.X3DName := 'TestShape2';
Appearance107 := TAppearanceNode.Create;
Appearance107.X3DName := 'TestAppearance2';
ProtoInstance108 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype23);
ProtoInstance108.X3DName := 'ArtDeco02MaterialDEF';
if ProtoInstance108.Field('description') <> nil then (ProtoInstance108.Field('description') as TSFString).Value := 'ArtDeco02Material can substitute for another Material node';
ProtoInstance108Inst := ProtoInstance108.Instantiate;
Appearance107.FdMaterial.Value := ProtoInstance108Inst;
Shape106.Appearance := Appearance107;
Cone110 := TConeNode.Create;
Cone110.Height := 0.001;
Cone110.BottomRadius := 0.001;
Shape106.Geometry := Cone110;
Group22.FdChildren.Add(Shape106);
Shape111 := TShapeNode.Create;
Shape111.X3DName := 'TestShape3';
Appearance112 := TAppearanceNode.Create;
Appearance112.X3DName := 'TestAppearance3';
Appearance112.FdMaterial.Value := ProtoInstance108Inst;
Shape111.Appearance := Appearance112;
Cylinder114 := TCylinderNode.Create;
Cylinder114.Height := 0.001;
end;

procedure InitSmokeTestProgramOutputCanonicalPart8;
begin
Cylinder114.Radius := 0.001;
Shape111.Geometry := Cylinder114;
Group22.FdChildren.Add(Shape111);
Inline115 := TInlineNode.Create;
Inline115.X3DName := 'inlineSceneDef';
Inline115.SetUrl(['someOtherScene.x3d', 'https://www.web3d.org/specifications/java/examples/someOtherScene.x3d']);
Group22.FdChildren.Add(Inline115);
Group116 := TGroupNode.Create;
Group116.X3DName := 'DeclarativeGroupExample';
Shape117 := TShapeNode.Create;
MetadataString118 := TMetadataStringNode.Create;
MetadataString118.X3DName := 'FindableMetadataStringTest';
MetadataString118.X3DName := 'findThisNameValue';
MetadataString118.SetValue(['test case']);
Shape117.FdMetadata.Value := MetadataString118;
Appearance119 := TAppearanceNode.Create;
Appearance119.X3DName := 'DeclarativeAppearanceExample';
ProtoInstance120 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare32);
ProtoInstance120.X3DName := 'MyMaterialModulator';
ProtoInstance120Inst := ProtoInstance120.Instantiate;
Appearance119.FdMaterial.Value := ProtoInstance120Inst;
Shape117.Appearance := Appearance119;
Cone121 := TConeNode.Create;
Cone121.Bottom := False;
Cone121.Height := 0.1;
Cone121.BottomRadius := 0.05;
Shape117.Geometry := Cone121;
Group116.FdChildren.Add(Shape117);
Group22.FdChildren.Add(Group116);
Group122 := TGroupNode.Create;
Group122.X3DName := 'TestFieldObjectsGroup';
Group22.FdChildren.Add(Group122);
Sound123 := TSoundNode.Create;
Sound123.Location := Vector3(0, 1.6, 0);
AudioClip124 := TAudioClipNode.Create;
AudioClip124.Description := 'chimes';
AudioClip124.SetUrl(['chimes.wav', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Sounds/AudioClip/chimes.wav']);
Sound123.Source := AudioClip124;
Group22.FdChildren.Add(Sound123);
Sound125 := TSoundNode.Create;
end;

procedure InitSmokeTestProgramOutputCanonicalPart9;
begin
Sound125.Location := Vector3(0, 1.6, 0);
MovieTexture126 := TMovieTextureNode.Create;
MovieTexture126.Description := 'mpgsys.mpg from ConformanceNist suite';
MovieTexture126.SetUrl(['mpgsys.mpg', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/Appearance/MovieTexture/mpgsys.mpg']);
Sound125.Source := MovieTexture126;
Group22.FdChildren.Add(Sound125);
Shape127 := TShapeNode.Create;
Shape127.X3DName := 'ExtrusionShape';
Appearance128 := TAppearanceNode.Create;
Appearance128.X3DName := 'TransparentAppearance';
Material129 := TMaterialNode.Create;
Material129.Transparency := 1;
Appearance128.Material := Material129;
Shape127.Appearance := Appearance128;
Extrusion130 := TExtrusionNode.Create;
Extrusion130.X3DName := 'ExampleExtrusion';
Shape127.Geometry := Extrusion130;
Group22.FdChildren.Add(Shape127);
Group131 := TGroupNode.Create;
ProtoInstance132 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare48);
ProtoInstance132.X3DName := 'Proto1';
if ProtoInstance132.Field('description') <> nil then (ProtoInstance132.Field('description') as TSFString).Value := 'testing 1 2 3';
ProtoInstance132Inst := ProtoInstance132.Instantiate;
Group131.FdChildren.Add(ProtoInstance132Inst);
Group134 := TGroupNode.Create;
Group134.X3DName := 'Node2';
Group131.FdChildren.Add(Group134);
ProtoInstance135 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare48);
ProtoInstance135.X3DName := 'Proto3';
ProtoInstance135Inst := ProtoInstance135.Instantiate;
Group131.FdChildren.Add(ProtoInstance135Inst);
Transform136 := TTransformNode.Create;
Transform136.X3DName := 'Node4';
Group131.FdChildren.Add(Transform136);
Group22.FdChildren.Add(Group131);
Shape137 := TShapeNode.Create;
Appearance138 := TAppearanceNode.Create;
ProgramShader139 := TProgramShaderNode.Create;
ProgramShader139.X3DName := 'TestShader1';
ShaderProgram140 := TShaderProgramNode.Create;
end;

procedure InitSmokeTestProgramOutputCanonicalPart10;
begin
ShaderProgram140.X3DName := 'TestShader2';
ProgramShader139.FdPrograms.Add(ShaderProgram140);
Appearance138.FdShaders.Add(ProgramShader139);
ProtoInstance141 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare53);
ProtoInstance141.X3DName := 'TestShader3';
ProtoInstance141Inst := ProtoInstance141.Instantiate;
Appearance138.FdShaders.Add(ProtoInstance141Inst);
ComposedShader142 := TComposedShaderNode.Create;
ComposedShader142.X3DName := 'TestShader4';
ShaderPart143 := TShaderPartNode.Create;
ShaderPart143.X3DName := 'TestShader5';
ComposedShader142.FdParts.Add(ShaderPart143);
Appearance138.FdShaders.Add(ComposedShader142);
Shape137.Appearance := Appearance138;
Group22.FdChildren.Add(Shape137);
Import144 := TX3DImport.Create;
Import144.InlineNodeName := 'inlineSceneDef';
Import144.ImportedNodeName := 'WorldInfoDEF';
Import144.ImportedNodeAlias := 'WorldInfoDEF2';
X3D0.AddImport(Import144);
{ ROUTE OrbitClock.fraction_changed TO BoxPathAnimator.set_fraction }
Group22.AddRoute(TimeSensor79.AnyEvent('fraction_changed', True), PositionInterpolator78.EventSet_fraction);
{ ROUTE BoxPathAnimator.value_changed TO LogoGeometryTransform.set_translation }
Group22.AddRoute(PositionInterpolator78.AnyEvent('value_changed', True), Transform66.FdTranslation.EventIn);
{ ROUTE SpinClock.fraction_changed TO SpinInterpolator.set_fraction }
Group22.AddRoute(TimeSensor93.AnyEvent('fraction_changed', True), OrientationInterpolator92.EventSet_fraction);
{ ROUTE SpinInterpolator.value_changed TO TextTransform.set_rotation }
Group22.AddRoute(OrientationInterpolator92.AnyEvent('value_changed', True), Transform80.FdRotation.EventIn);
{ ROUTE colorTypeConversionScript.colorsOutput TO GradualBackground.set_skyColor }
Group22.AddRoute(FieldVal98, Background95.FdSkyColor.EventIn);
{ ROUTE ColorAnimator.value_changed TO colorTypeConversionScript.colorInput }
Group22.AddRoute(ColorInterpolator99.AnyEvent('value_changed', True), FieldVal97);
{ ROUTE ColorClock.fraction_changed TO ColorAnimator.set_fraction }
Group22.AddRoute(TimeSensor100.AnyEvent('fraction_changed', True), ColorInterpolator99.EventSet_fraction);
X3D0.ExportNode(WorldInfo61, 'WorldInfoDEF3');
X3D0.AddChildren([Group22]);
end;

function CreateSmokeTestProgramOutputCanonical: TX3DRootNode;
var
  Binder: TSmokeTestProgramOutputCanonicalScriptBinder;
  _i: Integer;
begin
  EnableBlockingDownloads := True;
  for _i := 0 to High(CompiledScript43List) do
    FreeAndNil(CompiledScript43List[_i]);
  SetLength(CompiledScript43List, 0);
  for _i := 0 to High(CompiledScript96List) do
    FreeAndNil(CompiledScript96List[_i]);
  SetLength(CompiledScript96List, 0);
  InitSmokeTestProgramOutputCanonicalPart0;
  InitSmokeTestProgramOutputCanonicalPart1;
  InitSmokeTestProgramOutputCanonicalPart2;
  InitSmokeTestProgramOutputCanonicalPart3;
  InitSmokeTestProgramOutputCanonicalPart4;
  InitSmokeTestProgramOutputCanonicalPart5;
  InitSmokeTestProgramOutputCanonicalPart6;
  InitSmokeTestProgramOutputCanonicalPart7;
  InitSmokeTestProgramOutputCanonicalPart8;
  InitSmokeTestProgramOutputCanonicalPart9;
  InitSmokeTestProgramOutputCanonicalPart10;
  Binder := TSmokeTestProgramOutputCanonicalScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterSmokeTestProgramOutputCanonicalScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript43List) do
  begin
    CompiledScript43List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript43List[_i].Initialized) then
      CompiledScript43List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript96List) do
  begin
    CompiledScript96List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachSmokeTestProgramOutputCanonicalScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript43List) do
  begin
    CompiledScript43List[_i].Detach;
    FreeAndNil(CompiledScript43List[_i]);
  end;
  SetLength(CompiledScript43List, 0);
  for _i := 0 to High(CompiledScript96List) do
  begin
    CompiledScript96List[_i].Detach;
    FreeAndNil(CompiledScript96List[_i]);
  end;
  SetLength(CompiledScript96List, 0);
end;

finalization
  while Length(CompiledScript43List) > 0 do
  begin
    FreeAndNil(CompiledScript43List[High(CompiledScript43List)]);
    SetLength(CompiledScript43List, Length(CompiledScript43List) - 1);
  end;
  while Length(CompiledScript96List) > 0 do
  begin
    FreeAndNil(CompiledScript96List[High(CompiledScript96List)]);
    SetLength(CompiledScript96List, Length(CompiledScript96List) - 1);
  end;
end.
