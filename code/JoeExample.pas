unit JoeExample;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function CreateJoeExample: TX3DRootNode;
procedure RegisterJoeExampleScripts(const Scene: TCastleSceneCore);
procedure DetachJoeExampleScripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime;

type
  TScript3Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    FvaultUnlocked: Double;
    FEvent_vaultUnlocked: TX3DEvent;
    FBack_vaultUnlocked: TSFTime;
    FDirty_vaultUnlocked: Boolean;
    Funlocked: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AEvent_vaultUnlocked: TX3DEvent; const AField_unlocked: TSFBool);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript3Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure CombinationEntered(Value: TX3DField; const Time: TX3DTime);
    procedure OpenVault(Value: TX3DField; const Time: TX3DTime);
  end;

  TJoeExampleScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group2: TGroupNode;
  Script3: TScriptNode;
  FieldVal4: TX3DEvent;
  FieldVal5: TX3DEvent;
  FieldVal6: TX3DEvent;
  FieldVal7: TSFBool;
  CompiledScript3List: array of TScript3Script;
  Shape8: TShapeNode;
  Appearance9: TAppearanceNode;
  Material10: TMaterialNode;
  Sphere11: TSphereNode;
  Sound12: TSoundNode;
  AudioClip13: TAudioClipNode;
  TouchSensor14: TTouchSensorNode;

constructor TScript3Script.Create(const AHandlerPrefix: String; const AEvent_vaultUnlocked: TX3DEvent; const AField_unlocked: TSFBool);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  FvaultUnlocked := 0.0;
  FEvent_vaultUnlocked := nil;
  FBack_vaultUnlocked := TSFTime.Create(nil, False, 'vaultUnlocked', 0.0);
  FDirty_vaultUnlocked := False;
  Funlocked := False;
  FEvent_vaultUnlocked := AEvent_vaultUnlocked;
  if AField_unlocked <> nil then Funlocked := AField_unlocked.Value;
end;

class function TScript3Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript3Script;
begin
  Result := TScript3Script.Create(AHandlerPrefix, AScriptNode.AnyEvent('vaultUnlocked'), AScriptNode.FieldOrEvent('unlocked') as TSFBool);
end;

destructor TScript3Script.Destroy;
begin
  FreeAndNil(FBack_vaultUnlocked);
  inherited Destroy;
end;

procedure TScript3Script.Detach;
begin
end;

procedure TScript3Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_vaultUnlocked then
  begin
    FDirty_vaultUnlocked := False;
    if FEvent_vaultUnlocked <> nil then
    begin
      FBack_vaultUnlocked.Value := FvaultUnlocked;
      FEvent_vaultUnlocked.Send(FBack_vaultUnlocked, Time);
    end;
  end;
end;

procedure TScript3Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'combinationEntered', {$ifdef FPC}@{$endif}CombinationEntered);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'openVault', {$ifdef FPC}@{$endif}OpenVault);
end;

procedure TScript3Script.CombinationEntered(Value: TX3DField; const Time: TX3DTime);
begin
  Funlocked := (Value as TSFBool).Value;
  FlushOutputs(Time);
end;

procedure TScript3Script.OpenVault(Value: TX3DField; const Time: TX3DTime);
begin
  if Funlocked then
    FvaultUnlocked := (Value as TSFTime).Value;
    FDirty_vaultUnlocked := True;
  FlushOutputs(Time);
end;

procedure TJoeExampleScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script3_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript3List);
    Prefix := 'Script3_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'combinationEntered=' + Prefix + 'combinationEntered' + LineEnding +
      'openVault=' + Prefix + 'openVault']);
    SetLength(CompiledScript3List, Idx + 1);
    CompiledScript3List[Idx] := TScript3Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitJoeExamplePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
Group2 := TGroupNode.Create;
Script3 := TScriptNode.Create;
Script3.X3DName := 'OpenVault';
FieldVal4 := TSFTime.CreateEvent(Script3, 'openVault', True);
Script3.AddCustomFieldOrEvent(FieldVal4);
FieldVal5 := TSFBool.CreateEvent(Script3, 'combinationEntered', True);
Script3.AddCustomFieldOrEvent(FieldVal5);
FieldVal6 := TSFTime.CreateEvent(Script3, 'vaultUnlocked', False);
Script3.AddCustomFieldOrEvent(FieldVal6);
FieldVal7 := TSFBool.CreateUndefined(Script3, False, 'unlocked');
Script3.AddCustomFieldOrEvent(FieldVal7);
Script3.SetUrl(['compiled:' + LineEnding +
  'combinationEntered=Script3_combinationEntered' + LineEnding +
  'openVault=Script3_openVault']);
Group2.FdChildren.Add(Script3);
Shape8 := TShapeNode.Create;
Appearance9 := TAppearanceNode.Create;
Material10 := TMaterialNode.Create;
Material10.DiffuseColor := Vector3(1, 0, 0);
Appearance9.Material := Material10;
Shape8.Appearance := Appearance9;
Sphere11 := TSphereNode.Create;
Shape8.Geometry := Sphere11;
Group2.FdChildren.Add(Shape8);
Sound12 := TSoundNode.Create;
Sound12.MinBack := 1000;
Sound12.MinFront := 1000;
Sound12.MaxBack := 1000;
Sound12.MaxFront := 1000;
AudioClip13 := TAudioClipNode.Create;
AudioClip13.X3DName := 'Click';
AudioClip13.Description := 'clicking sound';
AudioClip13.SetUrl(['../resources/chandubabamusic1.wav']);
AudioClip13.StopTime := 1;
Sound12.Source := AudioClip13;
Group2.FdChildren.Add(Sound12);
TouchSensor14 := TTouchSensorNode.Create;
TouchSensor14.X3DName := 'TS';
end;

procedure InitJoeExamplePart1;
begin
Group2.FdChildren.Add(TouchSensor14);
{ ROUTE TS.isOver TO OpenVault.combinationEntered }
Group2.AddRoute(TouchSensor14.EventIsOver, FieldVal5);
{ ROUTE TS.touchTime TO OpenVault.openVault }
Group2.AddRoute(TouchSensor14.EventTouchTime, FieldVal4);
{ ROUTE OpenVault.vaultUnlocked TO Click.set_startTime }
Group2.AddRoute(FieldVal6, AudioClip13.FdStartTime.EventIn);
X3D0.AddChildren([Group2]);
end;

function CreateJoeExample: TX3DRootNode;
var
  Binder: TJoeExampleScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript3List) do
    FreeAndNil(CompiledScript3List[_i]);
  SetLength(CompiledScript3List, 0);
  InitJoeExamplePart0;
  InitJoeExamplePart1;
  Binder := TJoeExampleScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterJoeExampleScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript3List) do
  begin
    CompiledScript3List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachJoeExampleScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript3List) do
  begin
    CompiledScript3List[_i].Detach;
    FreeAndNil(CompiledScript3List[_i]);
  end;
  SetLength(CompiledScript3List, 0);
end;

finalization
  while Length(CompiledScript3List) > 0 do
  begin
    FreeAndNil(CompiledScript3List[High(CompiledScript3List)]);
    SetLength(CompiledScript3List, Length(CompiledScript3List) - 1);
  end;
end.
