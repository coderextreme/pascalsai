unit bubs3;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported, CastleSceneCore;

function Createbubs3: TX3DRootNode;
procedure Registerbubs3Scripts(const Scene: TCastleSceneCore);
procedure Detachbubs3Scripts;

implementation

uses SysUtils, CastleVectors, Math, X3DTime;

type
  TScript15Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fscale: TVector3;
    FField_scale: TSFVec3f;
    FBack_scale: TSFVec3f;
    FDirty_scale: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fvelocity: TVector3;
    FField_velocity: TSFVec3f;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    Fscalvel: TVector3;
    FField_scalvel: TSFVec3f;
    FBack_scalvel: TSFVec3f;
    FDirty_scalvel: Boolean;
    FSFVec3f: Integer;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript15Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript27Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fscale: TVector3;
    FField_scale: TSFVec3f;
    FBack_scale: TSFVec3f;
    FDirty_scale: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fvelocity: TVector3;
    FField_velocity: TSFVec3f;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    Fscalvel: TVector3;
    FField_scalvel: TSFVec3f;
    FBack_scalvel: TSFVec3f;
    FDirty_scalvel: Boolean;
    FSFVec3f: Integer;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript27Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript39Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fscale: TVector3;
    FField_scale: TSFVec3f;
    FBack_scale: TSFVec3f;
    FDirty_scale: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fvelocity: TVector3;
    FField_velocity: TSFVec3f;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    Fscalvel: TVector3;
    FField_scalvel: TSFVec3f;
    FBack_scalvel: TSFVec3f;
    FDirty_scalvel: Boolean;
    FSFVec3f: Integer;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript39Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  TScript51Script = class
  private
    FScriptHandlerPrefix: String;
    FScriptInitialized: Boolean;
    Fscale: TVector3;
    FField_scale: TSFVec3f;
    FBack_scale: TSFVec3f;
    FDirty_scale: Boolean;
    Ftranslation: TVector3;
    FField_translation: TSFVec3f;
    FBack_translation: TSFVec3f;
    FDirty_translation: Boolean;
    Fvelocity: TVector3;
    FField_velocity: TSFVec3f;
    FBack_velocity: TSFVec3f;
    FDirty_velocity: Boolean;
    Fscalvel: TVector3;
    FField_scalvel: TSFVec3f;
    FBack_scalvel: TSFVec3f;
    FDirty_scalvel: Boolean;
    FSFVec3f: Integer;
    procedure FlushOutputs(const Time: TX3DTime);
  public
    constructor Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
    class function CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript51Script;
    destructor Destroy; override;
    procedure Detach;
    procedure RegisterHandlers(const Scene: TCastleSceneCore);
    property Initialized: Boolean read FScriptInitialized;
    procedure Initialize(Value: TX3DField; const Time: TX3DTime);
    procedure Set_fraction(Value: TX3DField; const Time: TX3DTime);
  end;

  Tbubs3ScriptBinder = class
  private
    FBound: array of TScriptNode;
  public
    procedure BindNode(Node: TX3DNode);
  end;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  NavigationInfo7: TNavigationInfoNode;
  Viewpoint8: TViewpointNode;
  Background9: TBackgroundNode;
  Transform10: TTransformNode;
  Shape11: TShapeNode;
  Appearance12: TAppearanceNode;
  Material13: TMaterialNode;
  Sphere14: TSphereNode;
  Script15: TScriptNode;
  FieldVal16: TSFVec3f;
  FieldVal17: TSFVec3f;
  FieldVal18: TSFVec3f;
  FieldVal19: TSFVec3f;
  FieldVal20: TX3DEvent;
  CompiledScript15List: array of TScript15Script;
  TimeSensor21: TTimeSensorNode;
  Transform22: TTransformNode;
  Shape23: TShapeNode;
  Appearance24: TAppearanceNode;
  Material25: TMaterialNode;
  Sphere26: TSphereNode;
  Script27: TScriptNode;
  FieldVal28: TSFVec3f;
  FieldVal29: TSFVec3f;
  FieldVal30: TSFVec3f;
  FieldVal31: TSFVec3f;
  FieldVal32: TX3DEvent;
  CompiledScript27List: array of TScript27Script;
  TimeSensor33: TTimeSensorNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  Sphere38: TSphereNode;
  Script39: TScriptNode;
  FieldVal40: TSFVec3f;
  FieldVal41: TSFVec3f;
  FieldVal42: TSFVec3f;
  FieldVal43: TSFVec3f;
  FieldVal44: TX3DEvent;
  CompiledScript39List: array of TScript39Script;
  TimeSensor45: TTimeSensorNode;
  Transform46: TTransformNode;
  Shape47: TShapeNode;
  Appearance48: TAppearanceNode;
  Material49: TMaterialNode;
  Sphere50: TSphereNode;
  Script51: TScriptNode;
  FieldVal52: TSFVec3f;
  FieldVal53: TSFVec3f;
  FieldVal54: TSFVec3f;
  FieldVal55: TSFVec3f;
  FieldVal56: TX3DEvent;
  CompiledScript51List: array of TScript51Script;
  TimeSensor57: TTimeSensorNode;

constructor TScript15Script.Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fscale := Vector3(0, 0, 0);
  FField_scale := nil;
  FBack_scale := TSFVec3f.Create(nil, False, 'scale', Vector3(0, 0, 0));
  FDirty_scale := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fvelocity := Vector3(0, 0, 0);
  FField_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  Fscalvel := Vector3(0, 0, 0);
  FField_scalvel := nil;
  FBack_scalvel := TSFVec3f.Create(nil, False, 'scalvel', Vector3(0, 0, 0));
  FDirty_scalvel := False;
  FSFVec3f := 0;
  FField_scale := AField_scale;
  if AField_scale <> nil then Fscale := AField_scale.Value;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_velocity := AField_velocity;
  if AField_velocity <> nil then Fvelocity := AField_velocity.Value;
  FField_scalvel := AField_scalvel;
  if AField_scalvel <> nil then Fscalvel := AField_scalvel.Value;
end;

class function TScript15Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript15Script;
begin
  Result := TScript15Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('scale') as TSFVec3f, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('velocity') as TSFVec3f, AScriptNode.FieldOrEvent('scalvel') as TSFVec3f);
end;

destructor TScript15Script.Destroy;
begin
  FreeAndNil(FBack_scale);
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
  FreeAndNil(FBack_scalvel);
  inherited Destroy;
end;

procedure TScript15Script.Detach;
begin
end;

procedure TScript15Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_scale then
  begin
    FDirty_scale := False;
    if FField_scale <> nil then
    begin
      FField_scale.Value := Fscale;
      FBack_scale.Value := Fscale;
      if (FField_scale.ParentNode is TX3DNode) and (TX3DNode(FField_scale.ParentNode).Scene <> nil) then
        FField_scale.EventOut.Send(FBack_scale, TX3DNode(FField_scale.ParentNode).Scene.NextEventTime)
      else
        FField_scale.EventOut.Send(FBack_scale, Time);
    end;
  end;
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
  if FDirty_scalvel then
  begin
    FDirty_scalvel := False;
    if FField_scalvel <> nil then
    begin
      FField_scalvel.Value := Fscalvel;
      FBack_scalvel.Value := Fscalvel;
      if (FField_scalvel.ParentNode is TX3DNode) and (TX3DNode(FField_scalvel.ParentNode).Scene <> nil) then
        FField_scalvel.EventOut.Send(FBack_scalvel, TX3DNode(FField_scalvel.ParentNode).Scene.NextEventTime)
      else
        FField_scalvel.EventOut.Send(FBack_scalvel, Time);
    end;
  end;
end;

procedure TScript15Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript15Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Fvelocity := Vector3(Random * 0.25 - 0.125, Random * 0.25 - 0.125, Random * 0.25 - 0.125);
  FDirty_velocity := True;
  Fscalvel := Vector3(Random * 0.4, Random * 0.4, Random * 0.4);
  FDirty_scalvel := True;
  FlushOutputs(Time);
end;

procedure TScript15Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  Fscale := Vector3(Fscale.X + Fscalvel.X, Fscale.Y + Fscalvel.Y, Fscale.Z + Fscalvel.Z);
  FDirty_scale := True;
  if Abs(Ftranslation.X) > 256 then
  begin
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Y) > 256 then
  begin
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Z) > 256 then
  begin
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.X) > 20 then
  begin
    Fscale.X := Fscale.X / 20;
    FDirty_scale := True;
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Y) > 20 then
  begin
    Fscale.Y := Fscale.Y / 20;
    FDirty_scale := True;
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Z) > 20 then
  begin
    Fscale.Z := Fscale.Z / 20;
    FDirty_scale := True;
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  FlushOutputs(Time);
end;

constructor TScript27Script.Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fscale := Vector3(0, 0, 0);
  FField_scale := nil;
  FBack_scale := TSFVec3f.Create(nil, False, 'scale', Vector3(0, 0, 0));
  FDirty_scale := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fvelocity := Vector3(0, 0, 0);
  FField_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  Fscalvel := Vector3(0, 0, 0);
  FField_scalvel := nil;
  FBack_scalvel := TSFVec3f.Create(nil, False, 'scalvel', Vector3(0, 0, 0));
  FDirty_scalvel := False;
  FSFVec3f := 0;
  FField_scale := AField_scale;
  if AField_scale <> nil then Fscale := AField_scale.Value;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_velocity := AField_velocity;
  if AField_velocity <> nil then Fvelocity := AField_velocity.Value;
  FField_scalvel := AField_scalvel;
  if AField_scalvel <> nil then Fscalvel := AField_scalvel.Value;
end;

class function TScript27Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript27Script;
begin
  Result := TScript27Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('scale') as TSFVec3f, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('velocity') as TSFVec3f, AScriptNode.FieldOrEvent('scalvel') as TSFVec3f);
end;

destructor TScript27Script.Destroy;
begin
  FreeAndNil(FBack_scale);
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
  FreeAndNil(FBack_scalvel);
  inherited Destroy;
end;

procedure TScript27Script.Detach;
begin
end;

procedure TScript27Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_scale then
  begin
    FDirty_scale := False;
    if FField_scale <> nil then
    begin
      FField_scale.Value := Fscale;
      FBack_scale.Value := Fscale;
      if (FField_scale.ParentNode is TX3DNode) and (TX3DNode(FField_scale.ParentNode).Scene <> nil) then
        FField_scale.EventOut.Send(FBack_scale, TX3DNode(FField_scale.ParentNode).Scene.NextEventTime)
      else
        FField_scale.EventOut.Send(FBack_scale, Time);
    end;
  end;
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
  if FDirty_scalvel then
  begin
    FDirty_scalvel := False;
    if FField_scalvel <> nil then
    begin
      FField_scalvel.Value := Fscalvel;
      FBack_scalvel.Value := Fscalvel;
      if (FField_scalvel.ParentNode is TX3DNode) and (TX3DNode(FField_scalvel.ParentNode).Scene <> nil) then
        FField_scalvel.EventOut.Send(FBack_scalvel, TX3DNode(FField_scalvel.ParentNode).Scene.NextEventTime)
      else
        FField_scalvel.EventOut.Send(FBack_scalvel, Time);
    end;
  end;
end;

procedure TScript27Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript27Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Fvelocity := Vector3(Random * 0.25 - 0.125, Random * 0.25 - 0.125, Random * 0.25 - 0.125);
  FDirty_velocity := True;
  Fscalvel := Vector3(Random * 0.4, Random * 0.4, Random * 0.4);
  FDirty_scalvel := True;
  FlushOutputs(Time);
end;

procedure TScript27Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  Fscale := Vector3(Fscale.X + Fscalvel.X, Fscale.Y + Fscalvel.Y, Fscale.Z + Fscalvel.Z);
  FDirty_scale := True;
  if Abs(Ftranslation.X) > 256 then
  begin
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Y) > 256 then
  begin
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Z) > 256 then
  begin
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.X) > 20 then
  begin
    Fscale.X := Fscale.X / 20;
    FDirty_scale := True;
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Y) > 20 then
  begin
    Fscale.Y := Fscale.Y / 20;
    FDirty_scale := True;
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Z) > 20 then
  begin
    Fscale.Z := Fscale.Z / 20;
    FDirty_scale := True;
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  FlushOutputs(Time);
end;

constructor TScript39Script.Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fscale := Vector3(0, 0, 0);
  FField_scale := nil;
  FBack_scale := TSFVec3f.Create(nil, False, 'scale', Vector3(0, 0, 0));
  FDirty_scale := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fvelocity := Vector3(0, 0, 0);
  FField_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  Fscalvel := Vector3(0, 0, 0);
  FField_scalvel := nil;
  FBack_scalvel := TSFVec3f.Create(nil, False, 'scalvel', Vector3(0, 0, 0));
  FDirty_scalvel := False;
  FSFVec3f := 0;
  FField_scale := AField_scale;
  if AField_scale <> nil then Fscale := AField_scale.Value;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_velocity := AField_velocity;
  if AField_velocity <> nil then Fvelocity := AField_velocity.Value;
  FField_scalvel := AField_scalvel;
  if AField_scalvel <> nil then Fscalvel := AField_scalvel.Value;
end;

class function TScript39Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript39Script;
begin
  Result := TScript39Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('scale') as TSFVec3f, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('velocity') as TSFVec3f, AScriptNode.FieldOrEvent('scalvel') as TSFVec3f);
end;

destructor TScript39Script.Destroy;
begin
  FreeAndNil(FBack_scale);
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
  FreeAndNil(FBack_scalvel);
  inherited Destroy;
end;

procedure TScript39Script.Detach;
begin
end;

procedure TScript39Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_scale then
  begin
    FDirty_scale := False;
    if FField_scale <> nil then
    begin
      FField_scale.Value := Fscale;
      FBack_scale.Value := Fscale;
      if (FField_scale.ParentNode is TX3DNode) and (TX3DNode(FField_scale.ParentNode).Scene <> nil) then
        FField_scale.EventOut.Send(FBack_scale, TX3DNode(FField_scale.ParentNode).Scene.NextEventTime)
      else
        FField_scale.EventOut.Send(FBack_scale, Time);
    end;
  end;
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
  if FDirty_scalvel then
  begin
    FDirty_scalvel := False;
    if FField_scalvel <> nil then
    begin
      FField_scalvel.Value := Fscalvel;
      FBack_scalvel.Value := Fscalvel;
      if (FField_scalvel.ParentNode is TX3DNode) and (TX3DNode(FField_scalvel.ParentNode).Scene <> nil) then
        FField_scalvel.EventOut.Send(FBack_scalvel, TX3DNode(FField_scalvel.ParentNode).Scene.NextEventTime)
      else
        FField_scalvel.EventOut.Send(FBack_scalvel, Time);
    end;
  end;
end;

procedure TScript39Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript39Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Fvelocity := Vector3(Random * 0.25 - 0.125, Random * 0.25 - 0.125, Random * 0.25 - 0.125);
  FDirty_velocity := True;
  Fscalvel := Vector3(Random * 0.4, Random * 0.4, Random * 0.4);
  FDirty_scalvel := True;
  FlushOutputs(Time);
end;

procedure TScript39Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  Fscale := Vector3(Fscale.X + Fscalvel.X, Fscale.Y + Fscalvel.Y, Fscale.Z + Fscalvel.Z);
  FDirty_scale := True;
  if Abs(Ftranslation.X) > 256 then
  begin
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Y) > 256 then
  begin
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Z) > 256 then
  begin
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.X) > 20 then
  begin
    Fscale.X := Fscale.X / 20;
    FDirty_scale := True;
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Y) > 20 then
  begin
    Fscale.Y := Fscale.Y / 20;
    FDirty_scale := True;
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Z) > 20 then
  begin
    Fscale.Z := Fscale.Z / 20;
    FDirty_scale := True;
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  FlushOutputs(Time);
end;

constructor TScript51Script.Create(const AHandlerPrefix: String; const AField_scale: TSFVec3f; const AField_translation: TSFVec3f; const AField_velocity: TSFVec3f; const AField_scalvel: TSFVec3f);
begin
  inherited Create;
  FScriptHandlerPrefix := AHandlerPrefix;
  FScriptInitialized := False;
  Fscale := Vector3(0, 0, 0);
  FField_scale := nil;
  FBack_scale := TSFVec3f.Create(nil, False, 'scale', Vector3(0, 0, 0));
  FDirty_scale := False;
  Ftranslation := Vector3(0, 0, 0);
  FField_translation := nil;
  FBack_translation := TSFVec3f.Create(nil, False, 'translation', Vector3(0, 0, 0));
  FDirty_translation := False;
  Fvelocity := Vector3(0, 0, 0);
  FField_velocity := nil;
  FBack_velocity := TSFVec3f.Create(nil, False, 'velocity', Vector3(0, 0, 0));
  FDirty_velocity := False;
  Fscalvel := Vector3(0, 0, 0);
  FField_scalvel := nil;
  FBack_scalvel := TSFVec3f.Create(nil, False, 'scalvel', Vector3(0, 0, 0));
  FDirty_scalvel := False;
  FSFVec3f := 0;
  FField_scale := AField_scale;
  if AField_scale <> nil then Fscale := AField_scale.Value;
  FField_translation := AField_translation;
  if AField_translation <> nil then Ftranslation := AField_translation.Value;
  FField_velocity := AField_velocity;
  if AField_velocity <> nil then Fvelocity := AField_velocity.Value;
  FField_scalvel := AField_scalvel;
  if AField_scalvel <> nil then Fscalvel := AField_scalvel.Value;
end;

class function TScript51Script.CreateForNode(const AScriptNode: TScriptNode; const AHandlerPrefix: String): TScript51Script;
begin
  Result := TScript51Script.Create(AHandlerPrefix, AScriptNode.FieldOrEvent('scale') as TSFVec3f, AScriptNode.FieldOrEvent('translation') as TSFVec3f, AScriptNode.FieldOrEvent('velocity') as TSFVec3f, AScriptNode.FieldOrEvent('scalvel') as TSFVec3f);
end;

destructor TScript51Script.Destroy;
begin
  FreeAndNil(FBack_scale);
  FreeAndNil(FBack_translation);
  FreeAndNil(FBack_velocity);
  FreeAndNil(FBack_scalvel);
  inherited Destroy;
end;

procedure TScript51Script.Detach;
begin
end;

procedure TScript51Script.FlushOutputs(const Time: TX3DTime);
begin
  if FDirty_scale then
  begin
    FDirty_scale := False;
    if FField_scale <> nil then
    begin
      FField_scale.Value := Fscale;
      FBack_scale.Value := Fscale;
      if (FField_scale.ParentNode is TX3DNode) and (TX3DNode(FField_scale.ParentNode).Scene <> nil) then
        FField_scale.EventOut.Send(FBack_scale, TX3DNode(FField_scale.ParentNode).Scene.NextEventTime)
      else
        FField_scale.EventOut.Send(FBack_scale, Time);
    end;
  end;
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
  if FDirty_scalvel then
  begin
    FDirty_scalvel := False;
    if FField_scalvel <> nil then
    begin
      FField_scalvel.Value := Fscalvel;
      FBack_scalvel.Value := Fscalvel;
      if (FField_scalvel.ParentNode is TX3DNode) and (TX3DNode(FField_scalvel.ParentNode).Scene <> nil) then
        FField_scalvel.EventOut.Send(FBack_scalvel, TX3DNode(FField_scalvel.ParentNode).Scene.NextEventTime)
      else
        FField_scalvel.EventOut.Send(FBack_scalvel, Time);
    end;
  end;
end;

procedure TScript51Script.RegisterHandlers(const Scene: TCastleSceneCore);
begin
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'initialize', {$ifdef FPC}@{$endif}Initialize);
  Scene.RegisterCompiledScript(FScriptHandlerPrefix + 'set_fraction', {$ifdef FPC}@{$endif}Set_fraction);
end;

procedure TScript51Script.Initialize(Value: TX3DField; const Time: TX3DTime);
begin
  FScriptInitialized := True;
  Fvelocity := Vector3(Random * 0.25 - 0.125, Random * 0.25 - 0.125, Random * 0.25 - 0.125);
  FDirty_velocity := True;
  Fscalvel := Vector3(Random * 0.4, Random * 0.4, Random * 0.4);
  FDirty_scalvel := True;
  FlushOutputs(Time);
end;

procedure TScript51Script.Set_fraction(Value: TX3DField; const Time: TX3DTime);
begin
  Ftranslation := Vector3(Ftranslation.X + Fvelocity.X, Ftranslation.Y + Fvelocity.Y, Ftranslation.Z + Fvelocity.Z);
  FDirty_translation := True;
  Fscale := Vector3(Fscale.X + Fscalvel.X, Fscale.Y + Fscalvel.Y, Fscale.Z + Fscalvel.Z);
  FDirty_scale := True;
  if Abs(Ftranslation.X) > 256 then
  begin
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Y) > 256 then
  begin
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Ftranslation.Z) > 256 then
  begin
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.X) > 20 then
  begin
    Fscale.X := Fscale.X / 20;
    FDirty_scale := True;
    Ftranslation.X := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Y) > 20 then
  begin
    Fscale.Y := Fscale.Y / 20;
    FDirty_scale := True;
    Ftranslation.Y := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  if Abs(Fscale.Z) > 20 then
  begin
    Fscale.Z := Fscale.Z / 20;
    FDirty_scale := True;
    Ftranslation.Z := 0;
    FDirty_translation := True;
    Initialize(nil, Time);
  end;
  FlushOutputs(Time);
end;

procedure Tbubs3ScriptBinder.BindNode(Node: TX3DNode);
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
  if Pos('=Script15_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript15List);
    Prefix := 'Script15_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript15List, Idx + 1);
    CompiledScript15List[Idx] := TScript15Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script27_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript27List);
    Prefix := 'Script27_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript27List, Idx + 1);
    CompiledScript27List[Idx] := TScript27Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script39_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript39List);
    Prefix := 'Script39_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript39List, Idx + 1);
    CompiledScript39List[Idx] := TScript39Script.CreateForNode(S, Prefix);
    Exit;
  end;
  if Pos('=Script51_', UrlText) > 0 then
  begin
    Idx := Length(CompiledScript51List);
    Prefix := 'Script51_' + IntToStr(Idx) + '_';
    S.SetUrl(['compiled:' + LineEnding +
      'initialize=' + Prefix + 'initialize' + LineEnding +
      'set_fraction=' + Prefix + 'set_fraction']);
    SetLength(CompiledScript51List, Idx + 1);
    CompiledScript51List[Idx] := TScript51Script.CreateForNode(S, Prefix);
    Exit;
  end;
end;

procedure Initbubs3Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'bubs3.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['description'] := 'Tour around a prismatic sphere';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group6 := TGroupNode.Create;
NavigationInfo7 := TNavigationInfoNode.Create;
NavigationInfo7.SetType(['EXAMINE']);
Group6.FdChildren.Add(NavigationInfo7);
Viewpoint8 := TViewpointNode.Create;
Viewpoint8.Description := 'Bubbles in action';
Viewpoint8.Position := Vector3(0, 0, 4);
Group6.FdChildren.Add(Viewpoint8);
Background9 := TBackgroundNode.Create;
Background9.SetFrontUrl(['../resources/images/FR.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/FR.png']);
Background9.SetBackUrl(['../resources/images/BK.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/BK.png']);
Background9.SetLeftUrl(['../resources/images/LF.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/LF.png']);
Background9.SetRightUrl(['../resources/images/RT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/RT.png']);
Background9.SetTopUrl(['../resources/images/TP.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/TP.png']);
Background9.SetBottomUrl(['../resources/images/BT.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/BT.png']);
Group6.FdChildren.Add(Background9);
Transform10 := TTransformNode.Create;
Transform10.X3DName := 'DECLBubble_transformA';
Shape11 := TShapeNode.Create;
Appearance12 := TAppearanceNode.Create;
Material13 := TMaterialNode.Create;
Material13.DiffuseColor := Vector3(1, 0, 0);
Material13.Transparency := 0.2;
Appearance12.Material := Material13;
Shape11.Appearance := Appearance12;
Sphere14 := TSphereNode.Create;
Sphere14.Radius := 0.25;
Shape11.Geometry := Sphere14;
Transform10.FdChildren.Add(Shape11);
Script15 := TScriptNode.Create;
Script15.X3DName := 'DECLBubble_bubbleA_bounce';
FieldVal16 := TSFVec3f.Create(Script15, True, 'scale', Vector3(1, 1, 1));
end;

procedure Initbubs3Part1;
begin
Script15.AddCustomFieldOrEvent(FieldVal16);
FieldVal17 := TSFVec3f.CreateUndefined(Script15, True, 'translation');
Script15.AddCustomFieldOrEvent(FieldVal17);
FieldVal18 := TSFVec3f.CreateUndefined(Script15, True, 'velocity');
Script15.AddCustomFieldOrEvent(FieldVal18);
FieldVal19 := TSFVec3f.CreateUndefined(Script15, True, 'scalvel');
Script15.AddCustomFieldOrEvent(FieldVal19);
FieldVal20 := TSFFloat.CreateEvent(Script15, 'set_fraction', True);
Script15.AddCustomFieldOrEvent(FieldVal20);
Script15.SetUrl(['compiled:' + LineEnding +
  'initialize=Script15_initialize' + LineEnding +
  'set_fraction=Script15_set_fraction']);
Transform10.FdChildren.Add(Script15);
TimeSensor21 := TTimeSensorNode.Create;
TimeSensor21.X3DName := 'DECLBubble_bubbleA_bubbleClock';
TimeSensor21.CycleInterval := 10;
TimeSensor21.Loop := True;
Transform10.FdChildren.Add(TimeSensor21);
Group6.FdChildren.Add(Transform10);
Transform22 := TTransformNode.Create;
Transform22.X3DName := 'DECLBubble_transformB';
Shape23 := TShapeNode.Create;
Appearance24 := TAppearanceNode.Create;
Material25 := TMaterialNode.Create;
Material25.DiffuseColor := Vector3(1, 0, 0);
Material25.Transparency := 0.2;
Appearance24.Material := Material25;
Shape23.Appearance := Appearance24;
Sphere26 := TSphereNode.Create;
Sphere26.Radius := 0.25;
Shape23.Geometry := Sphere26;
Transform22.FdChildren.Add(Shape23);
Script27 := TScriptNode.Create;
Script27.X3DName := 'DECLBubble_bubbleB_bounce';
FieldVal28 := TSFVec3f.Create(Script27, True, 'scale', Vector3(1, 1, 1));
Script27.AddCustomFieldOrEvent(FieldVal28);
FieldVal29 := TSFVec3f.CreateUndefined(Script27, True, 'translation');
Script27.AddCustomFieldOrEvent(FieldVal29);
FieldVal30 := TSFVec3f.CreateUndefined(Script27, True, 'velocity');
Script27.AddCustomFieldOrEvent(FieldVal30);
FieldVal31 := TSFVec3f.CreateUndefined(Script27, True, 'scalvel');
Script27.AddCustomFieldOrEvent(FieldVal31);
end;

procedure Initbubs3Part2;
begin
FieldVal32 := TSFFloat.CreateEvent(Script27, 'set_fraction', True);
Script27.AddCustomFieldOrEvent(FieldVal32);
Script27.SetUrl(['compiled:' + LineEnding +
  'initialize=Script27_initialize' + LineEnding +
  'set_fraction=Script27_set_fraction']);
Transform22.FdChildren.Add(Script27);
TimeSensor33 := TTimeSensorNode.Create;
TimeSensor33.X3DName := 'DECLBubble_bubbleB_bubbleClock';
TimeSensor33.CycleInterval := 10;
TimeSensor33.Loop := True;
Transform22.FdChildren.Add(TimeSensor33);
Group6.FdChildren.Add(Transform22);
Transform34 := TTransformNode.Create;
Transform34.X3DName := 'DECLBubble_transformC';
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(1, 0, 0);
Material37.Transparency := 0.2;
Appearance36.Material := Material37;
Shape35.Appearance := Appearance36;
Sphere38 := TSphereNode.Create;
Sphere38.Radius := 0.25;
Shape35.Geometry := Sphere38;
Transform34.FdChildren.Add(Shape35);
Script39 := TScriptNode.Create;
Script39.X3DName := 'DECLBubble_bubbleC_bounce';
FieldVal40 := TSFVec3f.Create(Script39, True, 'scale', Vector3(1, 1, 1));
Script39.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFVec3f.CreateUndefined(Script39, True, 'translation');
Script39.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFVec3f.CreateUndefined(Script39, True, 'velocity');
Script39.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFVec3f.CreateUndefined(Script39, True, 'scalvel');
Script39.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFFloat.CreateEvent(Script39, 'set_fraction', True);
Script39.AddCustomFieldOrEvent(FieldVal44);
Script39.SetUrl(['compiled:' + LineEnding +
  'initialize=Script39_initialize' + LineEnding +
  'set_fraction=Script39_set_fraction']);
Transform34.FdChildren.Add(Script39);
TimeSensor45 := TTimeSensorNode.Create;
TimeSensor45.X3DName := 'DECLBubble_bubbleC_bubbleClock';
TimeSensor45.CycleInterval := 10;
end;

procedure Initbubs3Part3;
begin
TimeSensor45.Loop := True;
Transform34.FdChildren.Add(TimeSensor45);
Group6.FdChildren.Add(Transform34);
Transform46 := TTransformNode.Create;
Transform46.X3DName := 'DECLBubble_transformD';
Shape47 := TShapeNode.Create;
Appearance48 := TAppearanceNode.Create;
Material49 := TMaterialNode.Create;
Material49.DiffuseColor := Vector3(1, 0, 0);
Material49.Transparency := 0.2;
Appearance48.Material := Material49;
Shape47.Appearance := Appearance48;
Sphere50 := TSphereNode.Create;
Sphere50.Radius := 0.25;
Shape47.Geometry := Sphere50;
Transform46.FdChildren.Add(Shape47);
Script51 := TScriptNode.Create;
Script51.X3DName := 'DECLBubble_bubbleD_bounce';
FieldVal52 := TSFVec3f.Create(Script51, True, 'scale', Vector3(1, 1, 1));
Script51.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFVec3f.CreateUndefined(Script51, True, 'translation');
Script51.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFVec3f.CreateUndefined(Script51, True, 'velocity');
Script51.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFVec3f.CreateUndefined(Script51, True, 'scalvel');
Script51.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFFloat.CreateEvent(Script51, 'set_fraction', True);
Script51.AddCustomFieldOrEvent(FieldVal56);
Script51.SetUrl(['compiled:' + LineEnding +
  'initialize=Script51_initialize' + LineEnding +
  'set_fraction=Script51_set_fraction']);
Transform46.FdChildren.Add(Script51);
TimeSensor57 := TTimeSensorNode.Create;
TimeSensor57.X3DName := 'DECLBubble_bubbleD_bubbleClock';
TimeSensor57.CycleInterval := 10;
TimeSensor57.Loop := True;
Transform46.FdChildren.Add(TimeSensor57);
Group6.FdChildren.Add(Transform46);
{ ROUTE DECLBubble_bubbleA_bounce.translation_changed TO DECLBubble_transformA.set_translation }
Group6.AddRoute(FieldVal17.EventOut, Transform10.FdTranslation.EventIn);
{ ROUTE DECLBubble_bubbleA_bounce.scale_changed TO DECLBubble_transformA.set_scale }
Group6.AddRoute(FieldVal16.EventOut, Transform10.FdScale.EventIn);
end;

procedure Initbubs3Part4;
begin
{ ROUTE DECLBubble_bubbleA_bubbleClock.fraction_changed TO DECLBubble_bubbleA_bounce.set_fraction }
Group6.AddRoute(TimeSensor21.AnyEvent('fraction_changed', True), FieldVal20);
{ ROUTE DECLBubble_bubbleB_bounce.translation_changed TO DECLBubble_transformB.set_translation }
Group6.AddRoute(FieldVal29.EventOut, Transform22.FdTranslation.EventIn);
{ ROUTE DECLBubble_bubbleB_bounce.scale_changed TO DECLBubble_transformB.set_scale }
Group6.AddRoute(FieldVal28.EventOut, Transform22.FdScale.EventIn);
{ ROUTE DECLBubble_bubbleB_bubbleClock.fraction_changed TO DECLBubble_bubbleB_bounce.set_fraction }
Group6.AddRoute(TimeSensor33.AnyEvent('fraction_changed', True), FieldVal32);
{ ROUTE DECLBubble_bubbleC_bounce.translation_changed TO DECLBubble_transformC.set_translation }
Group6.AddRoute(FieldVal41.EventOut, Transform34.FdTranslation.EventIn);
{ ROUTE DECLBubble_bubbleC_bounce.scale_changed TO DECLBubble_transformC.set_scale }
Group6.AddRoute(FieldVal40.EventOut, Transform34.FdScale.EventIn);
{ ROUTE DECLBubble_bubbleC_bubbleClock.fraction_changed TO DECLBubble_bubbleC_bounce.set_fraction }
Group6.AddRoute(TimeSensor45.AnyEvent('fraction_changed', True), FieldVal44);
{ ROUTE DECLBubble_bubbleD_bounce.translation_changed TO DECLBubble_transformD.set_translation }
Group6.AddRoute(FieldVal53.EventOut, Transform46.FdTranslation.EventIn);
{ ROUTE DECLBubble_bubbleD_bounce.scale_changed TO DECLBubble_transformD.set_scale }
Group6.AddRoute(FieldVal52.EventOut, Transform46.FdScale.EventIn);
{ ROUTE DECLBubble_bubbleD_bubbleClock.fraction_changed TO DECLBubble_bubbleD_bounce.set_fraction }
Group6.AddRoute(TimeSensor57.AnyEvent('fraction_changed', True), FieldVal56);
X3D0.AddChildren([Group6]);
end;

function Createbubs3: TX3DRootNode;
var
  Binder: Tbubs3ScriptBinder;
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript15List) do
    FreeAndNil(CompiledScript15List[_i]);
  SetLength(CompiledScript15List, 0);
  for _i := 0 to High(CompiledScript27List) do
    FreeAndNil(CompiledScript27List[_i]);
  SetLength(CompiledScript27List, 0);
  for _i := 0 to High(CompiledScript39List) do
    FreeAndNil(CompiledScript39List[_i]);
  SetLength(CompiledScript39List, 0);
  for _i := 0 to High(CompiledScript51List) do
    FreeAndNil(CompiledScript51List[_i]);
  SetLength(CompiledScript51List, 0);
  Initbubs3Part0;
  Initbubs3Part1;
  Initbubs3Part2;
  Initbubs3Part3;
  Initbubs3Part4;
  Binder := Tbubs3ScriptBinder.Create;
  try
    X3D0.EnumerateNodes(TScriptNode, {$ifdef FPC}@{$endif}Binder.BindNode, False);
  finally
    FreeAndNil(Binder);
  end;
  Result := X3D0;
end;

procedure Registerbubs3Scripts(const Scene: TCastleSceneCore);
var
  _i: Integer;
begin
  Randomize;
  for _i := 0 to High(CompiledScript15List) do
  begin
    CompiledScript15List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript15List[_i].Initialized) then
      CompiledScript15List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript27List) do
  begin
    CompiledScript27List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript27List[_i].Initialized) then
      CompiledScript27List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript39List) do
  begin
    CompiledScript39List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript39List[_i].Initialized) then
      CompiledScript39List[_i].Initialize(nil, Scene.NextEventTime);
  end;
  for _i := 0 to High(CompiledScript51List) do
  begin
    CompiledScript51List[_i].RegisterHandlers(Scene);
    if (Scene.RootNode <> nil) and Scene.ProcessEvents and (not CompiledScript51List[_i].Initialized) then
      CompiledScript51List[_i].Initialize(nil, Scene.NextEventTime);
  end;
end;

procedure Detachbubs3Scripts;
var
  _i: Integer;
begin
  for _i := 0 to High(CompiledScript15List) do
  begin
    CompiledScript15List[_i].Detach;
    FreeAndNil(CompiledScript15List[_i]);
  end;
  SetLength(CompiledScript15List, 0);
  for _i := 0 to High(CompiledScript27List) do
  begin
    CompiledScript27List[_i].Detach;
    FreeAndNil(CompiledScript27List[_i]);
  end;
  SetLength(CompiledScript27List, 0);
  for _i := 0 to High(CompiledScript39List) do
  begin
    CompiledScript39List[_i].Detach;
    FreeAndNil(CompiledScript39List[_i]);
  end;
  SetLength(CompiledScript39List, 0);
  for _i := 0 to High(CompiledScript51List) do
  begin
    CompiledScript51List[_i].Detach;
    FreeAndNil(CompiledScript51List[_i]);
  end;
  SetLength(CompiledScript51List, 0);
end;

finalization
  while Length(CompiledScript15List) > 0 do
  begin
    FreeAndNil(CompiledScript15List[High(CompiledScript15List)]);
    SetLength(CompiledScript15List, Length(CompiledScript15List) - 1);
  end;
  while Length(CompiledScript27List) > 0 do
  begin
    FreeAndNil(CompiledScript27List[High(CompiledScript27List)]);
    SetLength(CompiledScript27List, Length(CompiledScript27List) - 1);
  end;
  while Length(CompiledScript39List) > 0 do
  begin
    FreeAndNil(CompiledScript39List[High(CompiledScript39List)]);
    SetLength(CompiledScript39List, Length(CompiledScript39List) - 1);
  end;
  while Length(CompiledScript51List) > 0 do
  begin
    FreeAndNil(CompiledScript51List[High(CompiledScript51List)]);
    SetLength(CompiledScript51List, Length(CompiledScript51List) - 1);
  end;
end.
