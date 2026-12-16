unit PoseCollection;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreatePoseCollection: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  WorldInfo16: TWorldInfoNode;
  HAnimPose17: THAnimPoseNode;
  HAnimJoint18: THAnimJointNode;
  HAnimJoint19: THAnimJointNode;
  HAnimJoint20: THAnimJointNode;
  HAnimJoint21: THAnimJointNode;
  HAnimJoint22: THAnimJointNode;
  HAnimJoint23: THAnimJointNode;
  HAnimJoint24: THAnimJointNode;
  HAnimJoint25: THAnimJointNode;
  HAnimJoint26: THAnimJointNode;
  HAnimJoint27: THAnimJointNode;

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
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:06:31 GMT';
X3D0.Meta['TODO'] := 'how to negate right-side values used for left-side orientations?';
X3D0.Meta['specificationSection'] := 'HAnim 2.1 Architecture, ISO/IEC 19774-1:202x, clause 4 Concepts, 4.8.3 Poses';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/concepts.html#Poses';
X3D0.Meta['specificationSection'] := 'HAnim 2.1 Architecture, ISO/IEC 19774-1:202x, clause 6 Object interfaces, 6.5 Pose';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/ObjectInterfaces.html#Pose';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Poses/PoseCollection.x3d';
Group15 := TGroupNode.Create;
WorldInfo16 := TWorldInfoNode.Create;
WorldInfo16.Title := 'PoseCollection.x3d';
Group15.FdChildren.Add(WorldInfo16);
HAnimPose17 := THAnimPoseNode.Create;
HAnimPose17.Description := 'Standing position, I pose';
HAnimPose17.FdName.Value := 'Stand';
HAnimPose17.X3DName := 'Stand';
HAnimPose17.Loa := 1;
HAnimJoint18 := THAnimJointNode.Create;
HAnimJoint18.Description := 'right wrist';
HAnimJoint18.FdName.Value := 'r_wrist';
HAnimJoint18.X3DName := 'r_wrist';
HAnimJoint18.Rotation := Vector4(0, -0.2, 0, 0.25);
HAnimPose17.FdChildren.Add(HAnimJoint18);
HAnimJoint19 := THAnimJointNode.Create;
HAnimJoint19.Description := 'right elbow';
HAnimJoint19.FdName.Value := 'r_elbow';
HAnimJoint19.X3DName := 'r_elbow';
HAnimJoint19.Rotation := Vector4(-0.75, 1, 1, 1.6);
HAnimPose17.FdChildren.Add(HAnimJoint19);
HAnimJoint20 := THAnimJointNode.Create;
HAnimJoint20.Description := 'right shoulder';
end;

procedure InitPoseCollectionPart1;
begin
HAnimJoint20.FdName.Value := 'r_shoulder';
HAnimJoint20.X3DName := 'r_shoulder';
HAnimJoint20.Rotation := Vector4(-0.1, 0, -0.02, 0.25);
HAnimPose17.FdChildren.Add(HAnimJoint20);
HAnimJoint21 := THAnimJointNode.Create;
HAnimJoint21.Description := 'right acromioclavicular';
HAnimJoint21.FdName.Value := 'r_acromioclavicular';
HAnimJoint21.X3DName := 'r_acromioclavicular';
HAnimJoint21.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose17.FdChildren.Add(HAnimJoint21);
HAnimJoint22 := THAnimJointNode.Create;
HAnimJoint22.Description := 'right sternoclavicular';
HAnimJoint22.FdName.Value := 'r_sternoclavicular';
HAnimJoint22.X3DName := 'r_sternoclavicular';
HAnimJoint22.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose17.FdChildren.Add(HAnimJoint22);
HAnimJoint23 := THAnimJointNode.Create;
HAnimJoint23.Description := 'left wrist';
HAnimJoint23.FdName.Value := 'l_wrist';
HAnimJoint23.X3DName := 'l_wrist';
HAnimJoint23.Rotation := Vector4(0, -0.2, 0, 0.25);
HAnimPose17.FdChildren.Add(HAnimJoint23);
HAnimJoint24 := THAnimJointNode.Create;
HAnimJoint24.Description := 'left elbow';
HAnimJoint24.FdName.Value := 'l_elbow';
HAnimJoint24.X3DName := 'l_elbow';
HAnimJoint24.Rotation := Vector4(-0.75, 1, 1, 1.6);
HAnimPose17.FdChildren.Add(HAnimJoint24);
HAnimJoint25 := THAnimJointNode.Create;
HAnimJoint25.Description := 'left shoulder';
HAnimJoint25.FdName.Value := 'l_shoulder';
HAnimJoint25.X3DName := 'l_shoulder';
HAnimJoint25.Rotation := Vector4(-0.1, 0, -0.02, 0.25);
HAnimPose17.FdChildren.Add(HAnimJoint25);
HAnimJoint26 := THAnimJointNode.Create;
HAnimJoint26.Description := 'left acromioclavicular';
HAnimJoint26.FdName.Value := 'l_acromioclavicular';
HAnimJoint26.X3DName := 'l_acromioclavicular';
HAnimJoint26.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose17.FdChildren.Add(HAnimJoint26);
end;

procedure InitPoseCollectionPart2;
begin
HAnimJoint27 := THAnimJointNode.Create;
HAnimJoint27.Description := 'left sternoclavicular';
HAnimJoint27.FdName.Value := 'l_sternoclavicular';
HAnimJoint27.X3DName := 'l_sternoclavicular';
HAnimJoint27.Rotation := Vector4(0, 0.05, 0, 0.05);
HAnimPose17.FdChildren.Add(HAnimJoint27);
Group15.FdChildren.Add(HAnimPose17);
X3D0.AddChildren([Group15]);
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
