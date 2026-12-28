unit HumanoidRagdoll;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHumanoidRagdoll: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group4: TGroupNode;

procedure InitHumanoidRagdollPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'HumanoidRagdoll.x3d';
X3D0.Meta['description'] := 'HAnim humanoid: joint-rotation wave animation, click to switch to RigidBodyPhysics ragdoll that drives the HAnimJoint rotations; click again to reset.';
Group4 := TGroupNode.Create;
{ Visual ground }
{ ===================== HAnim figure ===================== }
{ Rest pose: every joint 'center' is its world position; children are nested, so joint rotation is about that center and inherited by children. }
{ ===================== Kinematic wave (joint rotation only) ===================== }
{ Skipped ROUTE WaveClock.fraction_changed TO Wave.set_fraction (missing DEF: WaveClock, Wave) }
{ Skipped ROUTE Wave.value_changed TO RShoulder.set_rotation (missing DEF: Wave, RShoulder) }
{ ===================== Rigid body physics ===================== }
{ Disabled until the figure is clicked. Body positions = segment centers. }
{ ===================== Glue: physics bodies -> HAnimJoint rotations ===================== }
{ Skipped ROUTE Click.touchTime TO Logic.set_toggle (missing DEF: Click, Logic) }
{ Skipped ROUTE Frame.time TO Logic.set_frame (missing DEF: Frame, Logic) }
X3D0.AddChildren([Group4]);
end;

function CreateHumanoidRagdoll: TX3DRootNode;
begin
  InitHumanoidRagdollPart0;
  Result := X3D0;
end;

begin
end.
