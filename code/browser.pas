unit browser;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createbrowser: TX3DRootNode;
procedure RegisterbrowserScripts(const Scene: TCastleSceneCore);
procedure DetachbrowserScripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime;

type
  TScript7Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript7Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript8Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript8Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Cumulustranslation(const Time: TX3DTime);
  end;

  TbrowserScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  Script7: TScriptNode;
  CompiledScript7List: array of TScript7Script;
  Script8: TScriptNode;
  CompiledScript8List: array of TScript8Script;

constructor TScript7Script.Create(const AHandlerPrefix: String);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
end;

class function TScript7Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript7Script;
begin
  Result := TScript7Script.Create(AHandlerPrefix);
end;

destructor TScript7Script.Destroy;
begin
  inherited Destroy;
end;

procedure TScript7Script.Detach;
begin
end;

procedure TScript7Script.FlushOutputs(const Time: TX3DTime);
begin
end;

procedure TScript7Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
end;

procedure TScript7Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  WriteLn('DUDES'#10 + '"DUDETTES');
end;

constructor TScript8Script.Create(const AHandlerPrefix: String);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
end;

class function TScript8Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript8Script;
begin
  Result := TScript8Script.Create(AHandlerPrefix);
end;

destructor TScript8Script.Destroy;
begin
  inherited Destroy;
end;

procedure TScript8Script.Detach;
begin
end;

procedure TScript8Script.FlushOutputs(const Time: TX3DTime);
begin
end;

procedure TScript8Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
end;

procedure TScript8Script.Cumulustranslation(const Time: TX3DTime);
var
  xxx: String;
begin
  xxx := ' ' + ' ' + #9'Transform'#9#9#10 + '    ' + '               '#9#10;
end;

procedure TbrowserScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script7_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript7List);
    Prefix := 'Script7_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize']);
    SetLength(CompiledScript7List, Idx + 1);
    CompiledScript7List[Idx] := TScript7Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure InitbrowserPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'browser.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
Script7 := TScriptNode.Create;
Script7.X3DName := 'Browser';
Script7.SetUrl(['compiled:' + LineEnding +
  'initialize=Script7_initialize']);
Group6.FdChildren.Add(Script7);
Script8 := TScriptNode.Create;
Script8.X3DName := 'Clouds';
Script8.SetUrl(['compiled:' + LineEnding +
  '']);
Group6.FdChildren.Add(Script8);
X3D0.AddChildren([Group6]);
end;

function Createbrowser: TX3DRootNode;
var
  Binder: TbrowserScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript7List) do
    FreeAndNil(CompiledScript7List[_i]);
  SetLength(CompiledScript7List, 0);
  for _i := 0 to High(CompiledScript8List) do
    FreeAndNil(CompiledScript8List[_i]);
  SetLength(CompiledScript8List, 0);
  InitbrowserPart0;
  Binder := TbrowserScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure RegisterbrowserScripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript7List) do
  begin
    CompiledScript7List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript7List[_i].Initialized) then
      CompiledScript7List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript8List) do
  begin
    CompiledScript8List[_i].RegisterHandlers(Scene);
  end;
end;

procedure DetachbrowserScripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript7List) do
  begin
    CompiledScript7List[_i].Detach;
    FreeAndNil(CompiledScript7List[_i]);
  end;
  SetLength(CompiledScript7List, 0);
  for _i := 0 to High(CompiledScript8List) do
  begin
    CompiledScript8List[_i].Detach;
    FreeAndNil(CompiledScript8List[_i]);
  end;
  SetLength(CompiledScript8List, 0);
end;

finalization
  while Length(CompiledScript7List) > 0 do
  begin
    FreeAndNil(CompiledScript7List[High(CompiledScript7List)]);
    SetLength(CompiledScript7List, Length(CompiledScript7List) - 1);
  end;
  while Length(CompiledScript8List) > 0 do
  begin
    FreeAndNil(CompiledScript8List[High(CompiledScript8List)]);
    SetLength(CompiledScript8List, Length(CompiledScript8List) - 1);
  end;
end.
