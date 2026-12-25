unit PoseCollection;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreatePoseCollection: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group17: TGroupNode;
  WorldInfo18: TWorldInfoNode;
  HAnimPose19: THAnimPoseNode;
  HAnimJoint20: THAnimJointNode;
  HAnimJoint21: THAnimJointNode;
  HAnimJoint22: THAnimJointNode;
  HAnimJoint23: THAnimJointNode;
  HAnimJoint24: THAnimJointNode;
  HAnimJoint25: THAnimJointNode;
  HAnimJoint26: THAnimJointNode;
  HAnimJoint27: THAnimJointNode;
  HAnimJoint28: THAnimJointNode;
  HAnimJoint29: THAnimJointNode;

procedure InitPoseCollectionPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['HAnim'] := 2;
X3D0.Meta['title'] := 'PoseCollection.x3d';
X3D0.Meta['description'] := 'Collection of reusable HAnimPose nodes';
X3D0.Meta['creator'] := 'Joe Williams';
X3D0.Meta['creator'] := 'Joe Williams';
X3D0.Meta['created'] := '23 February 2026';
X3D0.Meta['modified'] := '23 February 2026';
X3D0.Meta['TODO'] := 'how to negate right-side values used for left-side orientations?';
X3D0.Meta['specificationSection'] := 'HAnim 2.1 Architecture, ISO/IEC 19774-1:202x, clause 4 Concepts, 4.8.3 Poses';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/concepts.html#Poses';
X3D0.Meta['specificationSection'] := 'HAnim 2.1 Architecture, ISO/IEC 19774-1:202x, clause 6 Object interfaces, 6.5 Pose';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/ObjectInterfaces.html#Pose';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Poses/PoseCollection.x3d';
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group17 := TGroupNode.Create;
WorldInfo18 := TWorldInfoNode.Create;
WorldInfo18.Title := 'PoseCollection.x3d';
Group17.FdChildren.Add(WorldInfo18);
HAnimPose19 := THAnimPoseNode.Create;
HAnimPose19.FdName.Value := 'Stand';
HAnimPose19.X3DName := 'Stand';
HAnimPose19.Description := 'Standing position, I pose';
HAnimPose19.Loa := 1;
HAnimPose19.TransitionDuration := 0;
HAnimJoint20 := THAnimJointNode.Create;
HAnimJoint20.FdName.Value := 'r_wrist';
HAnimJoint20.X3DName := 'r_wrist';
HAnimJoint20.Description := 'right wrist';
HAnimJoint20.Rotation := Vector4(0, -0.2, 0, 0.25);
HAnimPose19.FdChildren.Add(HAnimJoint20);
HAnimJoint21 := THAnimJointNode.Create;
HAnimJoint21.FdName.Value := 'r_elbow';
HAnimJoint21.X3DName := 'r_elbow';
HAnimJoint21.Description := 'right elbow';
HAnimJoint21.Rotation := Vector4(-0.75, 1, 1, 1.6);
end;

procedure InitPoseCollectionPart1;
begin
HAnimPose19.FdChildren.Add(HAnimJoint21);
HAnimJoint22 := THAnimJointNode.Create;
HAnimJoint22.FdName.Value := 'r_shoulder';
HAnimJoint22.X3DName := 'r_shoulder';
HAnimJoint22.Description := 'right shoulder';
HAnimJoint22.Rotation := Vector4(-0.1, 0, -0.02, 0.25);
HAnimPose19.FdChildren.Add(HAnimJoint22);
HAnimJoint23 := THAnimJointNode.Create;
HAnimJoint23.FdName.Value := 'r_acromioclavicular';
HAnimJoint23.X3DName := 'r_acromioclavicular';
HAnimJoint23.Description := 'right acromioclavicular';
HAnimJoint23.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose19.FdChildren.Add(HAnimJoint23);
HAnimJoint24 := THAnimJointNode.Create;
HAnimJoint24.FdName.Value := 'r_sternoclavicular';
HAnimJoint24.X3DName := 'r_sternoclavicular';
HAnimJoint24.Description := 'right sternoclavicular';
HAnimJoint24.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose19.FdChildren.Add(HAnimJoint24);
HAnimJoint25 := THAnimJointNode.Create;
HAnimJoint25.FdName.Value := 'l_wrist';
HAnimJoint25.X3DName := 'l_wrist';
HAnimJoint25.Description := 'left wrist';
HAnimJoint25.Rotation := Vector4(0, -0.2, 0, 0.25);
HAnimPose19.FdChildren.Add(HAnimJoint25);
HAnimJoint26 := THAnimJointNode.Create;
HAnimJoint26.FdName.Value := 'l_elbow';
HAnimJoint26.X3DName := 'l_elbow';
HAnimJoint26.Description := 'left elbow';
HAnimJoint26.Rotation := Vector4(-0.75, 1, 1, 1.6);
HAnimPose19.FdChildren.Add(HAnimJoint26);
HAnimJoint27 := THAnimJointNode.Create;
HAnimJoint27.FdName.Value := 'l_shoulder';
HAnimJoint27.X3DName := 'l_shoulder';
HAnimJoint27.Description := 'left shoulder';
HAnimJoint27.Rotation := Vector4(-0.1, 0, -0.02, 0.25);
HAnimPose19.FdChildren.Add(HAnimJoint27);
HAnimJoint28 := THAnimJointNode.Create;
HAnimJoint28.FdName.Value := 'l_acromioclavicular';
HAnimJoint28.X3DName := 'l_acromioclavicular';
end;

procedure InitPoseCollectionPart2;
begin
HAnimJoint28.Description := 'left acromioclavicular';
HAnimJoint28.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose19.FdChildren.Add(HAnimJoint28);
HAnimJoint29 := THAnimJointNode.Create;
HAnimJoint29.FdName.Value := 'l_sternoclavicular';
HAnimJoint29.X3DName := 'l_sternoclavicular';
HAnimJoint29.Description := 'left sternoclavicular';
HAnimJoint29.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose19.FdChildren.Add(HAnimJoint29);
Group17.FdChildren.Add(HAnimPose19);
X3D0.AddChildren([Group17]);
end;

function CreatePoseCollection: TX3DRootNode;
begin
  InitPoseCollectionPart0;
  InitPoseCollectionPart1;
  InitPoseCollectionPart2;
  Result := X3D0;
end;

begin
end.
