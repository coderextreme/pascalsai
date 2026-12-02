{
  HAnimPoseNode -- X3D 4.1 draft HAnimPose node for Castle Game Engine.

  Developed by Claude.ai

  Defines THAnimPoseNode (ISO/IEC 19774-1 v2.1 draft, 6.4 Pose) as a
  user-level node class and registers it with the X3D nodes manager, so that
  generated Pascal code (PascalSerializer.js output) such as HAnimPoseExample
  and PoseCollection compiles, and the node can also be read from / written
  to X3D files.

  Only the data model is provided (fields, events, containment); CGE does not
  (yet) animate poses. Hook up behaviour by observing the events, e.g.
  EventCommencePose, or by implementing a Script / a TCastleScene event
  handler.

  Usage: add HAnimPoseNode to the uses clause of the generated unit
  (any place that uses THAnimPoseNode). The node registers itself in the
  initialization section; RegisterHAnimPoseNode is idempotent-safe to call
  explicitly as well.

  Works with FPC and Delphi.
}
unit HAnimPoseSupport;

{$ifdef FPC}{$mode objfpc}{$H+}{$modeswitch advancedrecords}{$endif}

interface

uses SysUtils, X3DNodes, X3DFields, CastleVectors, CastleTimeUtils;

type
  { Lets generated code write  Node.FdCommencePose.EventIn  for the
    inputOnly events of HAnimPose. The X3D spec defines commencePose and
    resetAllJoints as inputOnly events, so there is no real "field" behind
    them; this record only forwards to the event. }
  TX3DEventPort = record
    EventIn: TX3DEvent;
  end;

  { Captures a single pose of an HAnimHumanoid: a set of HAnimJoint nodes whose
    rotation / translation / ... are the target values of that pose. }
  THAnimPoseNode = class(TAbstractChildNode)
  strict private
    FFdName: TSFString;
    FFdChildren: TMFNode;
    FFdDescription: TSFString;
    FFdEnabled: TSFBool;
    FFdLoa: TSFInt32;
    FFdTransitionDuration: TSFTime;
    FFdParentHAnimHumanoid: TSFNode;
    FFdTraceEnabled: TSFBool;
    FEventIsActive: TSFBoolEvent;
    FEventCommencePose: TSFBoolEvent;
    FEventResetAllJoints: TSFBoolEvent;
    FEventSet_fraction: TSFFloatEvent;
    FEventSet_startTime: TSFTimeEvent;
    FEventIsLoaded: TSFBoolEvent;
    function GetName: String;
    procedure SetName(const Value: String);
    function GetDescription: String;
    procedure SetDescription(const Value: String);
    function GetEnabled: Boolean;
    procedure SetEnabled(const Value: Boolean);
    function GetLoa: Integer;
    procedure SetLoa(const Value: Integer);
    function GetTransitionDuration: TFloatTime;
    procedure SetTransitionDuration(const Value: TFloatTime);
    function GetTraceEnabled: Boolean;
    procedure SetTraceEnabled(const Value: Boolean);
    function GetFdCommencePose: TX3DEventPort;
    function GetFdResetAllJoints: TX3DEventPort;
  public
    procedure CreateNode; override;
    class function ClassX3DType: String; override;

    { X3D field "name" (X3DName is the DEF name, this is the pose's own name). }
    property FdName: TSFString read FFdName;
    property NameField: String read GetName write SetName;

    { Pose joints: HAnimJoint nodes holding the target values of this pose. }
    property FdChildren: TMFNode read FFdChildren;

    property FdDescription: TSFString read FFdDescription;
    property Description: String read GetDescription write SetDescription;

    property FdEnabled: TSFBool read FFdEnabled;
    property Enabled: Boolean read GetEnabled write SetEnabled;

    { Level of articulation, -1 (default) means "not specified". initializeOnly. }
    property FdLoa: TSFInt32 read FFdLoa;
    property Loa: Integer read GetLoa write SetLoa;

    property FdTransitionDuration: TSFTime read FFdTransitionDuration;
    property TransitionDuration: TFloatTime
      read GetTransitionDuration write SetTransitionDuration;

    property FdParentHAnimHumanoid: TSFNode read FFdParentHAnimHumanoid;

    property FdTraceEnabled: TSFBool read FFdTraceEnabled;
    property TraceEnabled: Boolean read GetTraceEnabled write SetTraceEnabled;

    { outputOnly }
    property EventIsActive: TSFBoolEvent read FEventIsActive;
    { inputOnly }
    property EventCommencePose: TSFBoolEvent read FEventCommencePose;
    property EventResetAllJoints: TSFBoolEvent read FEventResetAllJoints;
    property EventSet_fraction: TSFFloatEvent read FEventSet_fraction;
    property EventSet_startTime: TSFTimeEvent read FEventSet_startTime;
    property EventIsLoaded: TSFBoolEvent read FEventIsLoaded;

    { Compatibility with generated code: FdCommencePose.EventIn,
      FdResetAllJoints.EventIn. }
    property FdCommencePose: TX3DEventPort read GetFdCommencePose;
    property FdResetAllJoints: TX3DEventPort read GetFdResetAllJoints;
  end;

  { THAnimHumanoidNode in CGE has no "children" field, but the HAnimPose
    examples put HAnimPose nodes into HAnimHumanoid.FdChildren. This helper
    adds that field to a humanoid instance on first use, so that
    Humanoid.FdChildren.Add(Pose) compiles and the poses are written out. }
  THAnimHumanoidPoseHelper = class helper for THAnimHumanoidNode
  strict private
    function GetFdChildren: TMFNode;
  public
    property FdChildren: TMFNode read GetFdChildren;
  end;

{ Register THAnimPoseNode with the X3D nodes manager (needed to read
  HAnimPose from X3D files). Called automatically at initialization. }
procedure RegisterHAnimPoseNode;

implementation

{ THAnimPoseNode ----------------------------------------------------------- }

class function THAnimPoseNode.ClassX3DType: String;
begin
  Result := 'HAnimPose';
end;

procedure THAnimPoseNode.CreateNode;
begin
  inherited;

  FFdName := TSFString.Create(Self, True, 'name', '');
  FFdName.ChangeAlways := chVisibleNonGeometry;
  AddField(FFdName);

  FFdChildren := TMFNode.Create(Self, True, 'children', [THAnimJointNode]);
  FFdChildren.ChangeAlways := chVisibleNonGeometry;
  AddField(FFdChildren);

  FFdDescription := TSFString.Create(Self, True, 'description', '');
  FFdDescription.ChangeAlways := chNone;
  AddField(FFdDescription);

  FFdEnabled := TSFBool.Create(Self, True, 'enabled', True);
  FFdEnabled.ChangeAlways := chVisibleNonGeometry;
  AddField(FFdEnabled);

  FFdLoa := TSFInt32.Create(Self, False, 'loa', -1);
  FFdLoa.ChangeAlways := chNone;
  AddField(FFdLoa);

  FFdTransitionDuration := TSFTime.Create(Self, True, 'transitionDuration', 0);
  FFdTransitionDuration.ChangeAlways := chNone;
  AddField(FFdTransitionDuration);

  FFdParentHAnimHumanoid := TSFNode.Create(Self, True, 'parentHAnimHumanoid',
    [THAnimHumanoidNode]);
  FFdParentHAnimHumanoid.ChangeAlways := chNone;
  AddField(FFdParentHAnimHumanoid);

  FFdTraceEnabled := TSFBool.Create(Self, True, 'traceEnabled', False);
  FFdTraceEnabled.ChangeAlways := chNone;
  AddField(FFdTraceEnabled);

  FEventIsActive := TSFBoolEvent.Create(Self, 'isActive', False);
  AddEvent(FEventIsActive);

  FEventCommencePose := TSFBoolEvent.Create(Self, 'commencePose', True);
  AddEvent(FEventCommencePose);

  FEventResetAllJoints := TSFBoolEvent.Create(Self, 'resetAllJoints', True);
  AddEvent(FEventResetAllJoints);

  FEventSet_fraction := TSFFloatEvent.Create(Self, 'set_fraction', True);
  AddEvent(FEventSet_fraction);

  FEventSet_startTime := TSFTimeEvent.Create(Self, 'set_startTime', True);
  AddEvent(FEventSet_startTime);

  FEventIsLoaded := TSFBoolEvent.Create(Self, 'isLoaded', True);
  AddEvent(FEventIsLoaded);

  DefaultContainerField := 'children';
end;

function THAnimPoseNode.GetName: String;
begin
  Result := FdName.Value;
end;

procedure THAnimPoseNode.SetName(const Value: String);
begin
  FdName.Send(Value);
end;

function THAnimPoseNode.GetDescription: String;
begin
  Result := FdDescription.Value;
end;

procedure THAnimPoseNode.SetDescription(const Value: String);
begin
  FdDescription.Send(Value);
end;

function THAnimPoseNode.GetEnabled: Boolean;
begin
  Result := FdEnabled.Value;
end;

procedure THAnimPoseNode.SetEnabled(const Value: Boolean);
begin
  FdEnabled.Send(Value);
end;

function THAnimPoseNode.GetLoa: Integer;
begin
  Result := FdLoa.Value;
end;

procedure THAnimPoseNode.SetLoa(const Value: Integer);
begin
  FdLoa.Send(Value);
end;

function THAnimPoseNode.GetTransitionDuration: TFloatTime;
begin
  Result := FdTransitionDuration.Value;
end;

procedure THAnimPoseNode.SetTransitionDuration(const Value: TFloatTime);
begin
  FdTransitionDuration.Send(Value);
end;

function THAnimPoseNode.GetTraceEnabled: Boolean;
begin
  Result := FdTraceEnabled.Value;
end;

procedure THAnimPoseNode.SetTraceEnabled(const Value: Boolean);
begin
  FdTraceEnabled.Send(Value);
end;

function THAnimPoseNode.GetFdCommencePose: TX3DEventPort;
begin
  Result.EventIn := FEventCommencePose;
end;

function THAnimPoseNode.GetFdResetAllJoints: TX3DEventPort;
begin
  Result.EventIn := FEventResetAllJoints;
end;

{ THAnimHumanoidPoseHelper --------------------------------------------------- }

function THAnimHumanoidPoseHelper.GetFdChildren: TMFNode;
var
  F: TX3DField;
begin
  F := Field('children');
  if F = nil then
  begin
    Result := TMFNode.Create(Self, True, 'children', [THAnimPoseNode]);
    Result.ChangeAlways := chVisibleNonGeometry;
    AddField(Result);
  end else
    Result := F as TMFNode;
end;

{ registration --------------------------------------------------------------- }

procedure RegisterHAnimPoseNode;
begin
  NodesManager.RegisterNodeClasses([THAnimPoseNode]);
end;

initialization
  RegisterHAnimPoseNode;
end.
