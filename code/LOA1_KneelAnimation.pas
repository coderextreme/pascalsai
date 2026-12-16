unit LOA1_KneelAnimation;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateLOA1_KneelAnimation: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors;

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

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  ProtoDeclare16: TX3DPrototype;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFTime;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFBool;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFBool;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFTime;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFTime;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TX3DEvent;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TX3DEvent;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TX3DEvent;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TX3DEvent;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TX3DEvent;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TX3DEvent;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TX3DEvent;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TX3DEvent;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TX3DEvent;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TX3DEvent;
  FieldDecl33: TX3DInterfaceDeclaration;
  FieldVal33: TX3DEvent;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TX3DEvent;
  FieldDecl35: TX3DInterfaceDeclaration;
  FieldVal35: TX3DEvent;
  FieldDecl36: TX3DInterfaceDeclaration;
  FieldVal36: TX3DEvent;
  FieldDecl37: TX3DInterfaceDeclaration;
  FieldVal37: TX3DEvent;
  FieldDecl38: TX3DInterfaceDeclaration;
  FieldVal38: TX3DEvent;
  FieldDecl39: TX3DInterfaceDeclaration;
  FieldVal39: TX3DEvent;
  FieldDecl40: TX3DInterfaceDeclaration;
  FieldVal40: TX3DEvent;
  FieldDecl41: TX3DInterfaceDeclaration;
  FieldVal41: TX3DEvent;
  FieldDecl42: TX3DInterfaceDeclaration;
  FieldVal42: TX3DEvent;
  FieldDecl43: TX3DInterfaceDeclaration;
  FieldVal43: TX3DEvent;
  Group45: TGroupNode;
  TimeSensor46: TTimeSensorNode;
  PositionInterpolator47: TPositionInterpolatorNode;
  OrientationInterpolator48: TOrientationInterpolatorNode;
  OrientationInterpolator49: TOrientationInterpolatorNode;
  OrientationInterpolator50: TOrientationInterpolatorNode;
  OrientationInterpolator51: TOrientationInterpolatorNode;
  OrientationInterpolator52: TOrientationInterpolatorNode;
  OrientationInterpolator53: TOrientationInterpolatorNode;
  OrientationInterpolator54: TOrientationInterpolatorNode;
  OrientationInterpolator55: TOrientationInterpolatorNode;
  OrientationInterpolator56: TOrientationInterpolatorNode;
  OrientationInterpolator57: TOrientationInterpolatorNode;
  OrientationInterpolator58: TOrientationInterpolatorNode;
  OrientationInterpolator59: TOrientationInterpolatorNode;
  WorldInfo73: TWorldInfoNode;
  Anchor74: TAnchorNode;
  Shape75: TShapeNode;
  Appearance76: TAppearanceNode;
  Material77: TMaterialNode;
  Text78: TTextNode;
  FontStyle79: TFontStyleNode;

procedure InitLOA1_KneelAnimationPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'LOA1_KneelAnimation.x3d';
X3D0.Meta['description'] := 'Humanoid animation prototype reusable by any Humanoid.';
X3D0.Meta['creator'] := 'Tom Miller';
X3D0.Meta['translator'] := 'Curt Blais';
X3D0.Meta['translated'] := '1 December 2001';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:02:18 GMT';
X3D0.Meta['reference'] := 'https://www.ballreich.net/vrml/HAnim/nancy_HAnim.wrl';
X3D0.Meta['reference'] := 'https://www.HAnim.org/Models/HAnim2001/boxman/protos/LOA1_WalkAnimation.wrl';
X3D0.Meta['reference'] := 'https://www.HAnim.org';
X3D0.Meta['reference'] := 'https://HAnim.org/Models';
X3D0.Meta['reference'] := 'https://HAnim.org/Nodes';
X3D0.Meta['subject'] := 'Nancy kneel Animation HAnim 2001';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Prototypes/LOA1_KneelAnimation.x3d';
Group15 := TGroupNode.Create;
ProtoDeclare16 := CreateEmptyPrototype('LOA1_KneelAnimation');
ProtoDeclare16.X3DName := 'LOA1_KneelAnimation';
FieldVal18 := TSFTime.Create(nil, True, 'cycleInterval', 2);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFBool.CreateUndefined(nil, True, 'loop');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFTime.Create(nil, True, 'startTime', 0);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl21);
end;

procedure InitLOA1_KneelAnimationPart1;
begin
FieldVal22 := TSFTime.CreateUndefined(nil, True, 'stopTime');
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFFloat.CreateEvent(nil, 'fraction_changed', False);
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFBool.CreateEvent(nil, 'isActive', False);
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFVec3f.CreateEvent(nil, 'HumanoidRoot_translation_changed', False);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFRotation.CreateEvent(nil, 'HumanoidRoot_rotation_changed', False);
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFRotation.CreateEvent(nil, 'lower_body_rotation_changed', False);
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFRotation.CreateEvent(nil, 'l_hip_rotation_changed', False);
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl28);
FieldVal29 := TSFRotation.CreateEvent(nil, 'l_knee_rotation_changed', False);
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl29);
end;

procedure InitLOA1_KneelAnimationPart2;
begin
FieldVal30 := TSFRotation.CreateEvent(nil, 'l_ankle_rotation_changed', False);
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl30);
FieldVal31 := TSFRotation.CreateEvent(nil, 'l_midtarsal_rotation_changed', False);
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFRotation.CreateEvent(nil, 'r_hip_rotation_changed', False);
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl32);
FieldVal33 := TSFRotation.CreateEvent(nil, 'r_knee_rotation_changed', False);
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TSFRotation.CreateEvent(nil, 'r_ankle_rotation_changed', False);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TSFRotation.CreateEvent(nil, 'r_midtarsal_rotation_changed', False);
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl35);
FieldVal36 := TSFRotation.CreateEvent(nil, 'vl5_rotation_changed', False);
FieldDecl36 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl36.FieldOrEvent := FieldVal36;
FieldVal36.ParentInterfaceDeclaration := FieldDecl36;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl36);
FieldVal37 := TSFRotation.CreateEvent(nil, 'skullbase_rotation_changed', False);
FieldDecl37 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl37.FieldOrEvent := FieldVal37;
FieldVal37.ParentInterfaceDeclaration := FieldDecl37;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl37);
end;

procedure InitLOA1_KneelAnimationPart3;
begin
FieldVal38 := TSFRotation.CreateEvent(nil, 'l_shoulder_rotation_changed', False);
FieldDecl38 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl38.FieldOrEvent := FieldVal38;
FieldVal38.ParentInterfaceDeclaration := FieldDecl38;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl38);
FieldVal39 := TSFRotation.CreateEvent(nil, 'l_elbow_rotation_changed', False);
FieldDecl39 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl39.FieldOrEvent := FieldVal39;
FieldVal39.ParentInterfaceDeclaration := FieldDecl39;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl39);
FieldVal40 := TSFRotation.CreateEvent(nil, 'l_wrist_rotation_changed', False);
FieldDecl40 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl40.FieldOrEvent := FieldVal40;
FieldVal40.ParentInterfaceDeclaration := FieldDecl40;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl40);
FieldVal41 := TSFRotation.CreateEvent(nil, 'r_shoulder_rotation_changed', False);
FieldDecl41 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl41.FieldOrEvent := FieldVal41;
FieldVal41.ParentInterfaceDeclaration := FieldDecl41;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl41);
FieldVal42 := TSFRotation.CreateEvent(nil, 'r_elbow_rotation_changed', False);
FieldDecl42 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl42.FieldOrEvent := FieldVal42;
FieldVal42.ParentInterfaceDeclaration := FieldDecl42;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl42);
FieldVal43 := TSFRotation.CreateEvent(nil, 'r_wrist_rotation_changed', False);
FieldDecl43 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl43.FieldOrEvent := FieldVal43;
FieldVal43.ParentInterfaceDeclaration := FieldDecl43;
ProtoDeclare16.InterfaceDeclarations.Add(FieldDecl43);
Group45 := TGroupNode.Create;
TimeSensor46 := TTimeSensorNode.Create;
TimeSensor46.X3DName := 'TIMER';
TimeSensor46.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
TimeSensor46.FieldOrEvent('cycleInterval', True).IsClauseNamesAdd('cycleInterval');
TimeSensor46.FieldOrEvent('loop', True).IsClauseNamesAdd('loop');
TimeSensor46.FieldOrEvent('startTime', True).IsClauseNamesAdd('startTime');
TimeSensor46.FieldOrEvent('stopTime', True).IsClauseNamesAdd('stopTime');
TimeSensor46.FieldOrEvent('isActive', True).IsClauseNamesAdd('isActive');
TimeSensor46.FieldOrEvent('fraction_changed', True).IsClauseNamesAdd('fraction_changed');
end;

procedure InitLOA1_KneelAnimationPart4;
begin
Group45.FdChildren.Add(TimeSensor46);
PositionInterpolator47 := TPositionInterpolatorNode.Create;
PositionInterpolator47.X3DName := 'HUMANOIDROOT_POSITION_ANIMATOR';
PositionInterpolator47.SetKey([0, 0.3125, 0.625, 1]);
PositionInterpolator47.SetKeyValue([Vector3(0, 0, 0), Vector3(0, -0.049999, 0), Vector3(0, -0.195, 0), Vector3(0, -0.439997, 0)]);
PositionInterpolator47.FieldOrEvent('value_changed', True).IsClauseNamesAdd('HumanoidRoot_translation_changed');
Group45.FdChildren.Add(PositionInterpolator47);
OrientationInterpolator48 := TOrientationInterpolatorNode.Create;
OrientationInterpolator48.X3DName := 'HUMANOIDROOT_ANIMATOR';
OrientationInterpolator48.SetKey([0, 1]);
OrientationInterpolator48.SetKeyValue([Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0)]);
OrientationInterpolator48.FieldOrEvent('value_changed', True).IsClauseNamesAdd('HumanoidRoot_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator48);
OrientationInterpolator49 := TOrientationInterpolatorNode.Create;
OrientationInterpolator49.X3DName := 'L_HIP_ANIMATOR';
OrientationInterpolator49.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator49.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-1, 0, 0, 0.619393), Vector4(-1, 0, 0, 1.069302), Vector4(-1, 0, 0, 1.937315)]);
OrientationInterpolator49.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_hip_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator49);
OrientationInterpolator50 := TOrientationInterpolatorNode.Create;
OrientationInterpolator50.X3DName := 'L_KNEE_ANIMATOR';
OrientationInterpolator50.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator50.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 0.615228), Vector4(1, 0, 0, 0.984524), Vector4(1, 0, 0, 2.076941)]);
OrientationInterpolator50.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_knee_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator50);
OrientationInterpolator51 := TOrientationInterpolatorNode.Create;
OrientationInterpolator51.X3DName := 'L_ANKLE_ANIMATOR';
OrientationInterpolator51.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator51.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-1, 0, 0, 0.017453), Vector4(-1, 0, 0, 0.069812), Vector4(1, 0, 0, 0.261799)]);
OrientationInterpolator51.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_ankle_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator51);
OrientationInterpolator52 := TOrientationInterpolatorNode.Create;
OrientationInterpolator52.X3DName := 'R_HIP_ANIMATOR';
OrientationInterpolator52.SetKey([0, 0.3125, 1]);
OrientationInterpolator52.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 0.523598), Vector4(-1, 0, 0, 0.157079)]);
OrientationInterpolator52.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_hip_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator52);
OrientationInterpolator53 := TOrientationInterpolatorNode.Create;
OrientationInterpolator53.X3DName := 'R_KNEE_ANIMATOR';
OrientationInterpolator53.SetKey([0, 0.3125, 0.625, 1]);
end;

procedure InitLOA1_KneelAnimationPart5;
begin
OrientationInterpolator53.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 0.349065), Vector4(1, 0, 0, 1.023397), Vector4(0.999934, 0.008043, 0.008185, 1.727938)]);
OrientationInterpolator53.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_knee_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator53);
OrientationInterpolator54 := TOrientationInterpolatorNode.Create;
OrientationInterpolator54.X3DName := 'R_ANKLE_ANIMATOR';
OrientationInterpolator54.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator54.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-0.991692, -0.072372, 0.106338, 0.205053), Vector4(-0.981083, -0.103267, 0.163741, 0.272231), Vector4(-1, 0, 0, 0.349065)]);
OrientationInterpolator54.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_ankle_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator54);
OrientationInterpolator55 := TOrientationInterpolatorNode.Create;
OrientationInterpolator55.X3DName := 'VL5_ANIMATOR';
OrientationInterpolator55.SetKey([0, 1]);
OrientationInterpolator55.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 0.174533)]);
OrientationInterpolator55.FieldOrEvent('value_changed', True).IsClauseNamesAdd('vl5_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator55);
OrientationInterpolator56 := TOrientationInterpolatorNode.Create;
OrientationInterpolator56.X3DName := 'L_SHOULDER_ANIMATOR';
OrientationInterpolator56.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator56.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-1, 0, 0, 0.279252), Vector4(-1, 0, 0, 0.506145), Vector4(-1, 0, 0, 0.191986)]);
OrientationInterpolator56.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_shoulder_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator56);
OrientationInterpolator57 := TOrientationInterpolatorNode.Create;
OrientationInterpolator57.X3DName := 'L_ELBOW_ANIMATOR';
OrientationInterpolator57.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator57.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-1, 0, 0, 0.052359), Vector4(-1, 0, 0, 0.296706), Vector4(-1, 0, 0, 1.431169)]);
OrientationInterpolator57.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_elbow_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator57);
OrientationInterpolator58 := TOrientationInterpolatorNode.Create;
OrientationInterpolator58.X3DName := 'R_SHOULDER_ANIMATOR';
OrientationInterpolator58.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator58.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-1, 0, 0, 0.104719), Vector4(-1, 0, 0, 0.157079), Vector4(1, 0, 0, 0.314159)]);
OrientationInterpolator58.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_shoulder_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator58);
OrientationInterpolator59 := TOrientationInterpolatorNode.Create;
OrientationInterpolator59.X3DName := 'R_ELBOW_ANIMATOR';
OrientationInterpolator59.SetKey([0, 0.3125, 0.625, 1]);
OrientationInterpolator59.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(-1, 0, 0, 0.837757), Vector4(-1, 0, 0, 1.239183), Vector4(-1, 0, 0, 1.500983)]);
OrientationInterpolator59.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_elbow_rotation_changed');
Group45.FdChildren.Add(OrientationInterpolator59);
ProtoDeclare16.Node.FdChildren.Add(Group45);
end;

procedure InitLOA1_KneelAnimationPart6;
begin
{ ROUTE TIMER.fraction_changed TO HUMANOIDROOT_POSITION_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), PositionInterpolator47.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO HUMANOIDROOT_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator48.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_HIP_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator49.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_KNEE_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator50.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_ANKLE_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator51.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_HIP_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator52.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_KNEE_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator53.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_ANKLE_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator54.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO VL5_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator55.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_SHOULDER_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator56.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_ELBOW_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator57.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_SHOULDER_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator58.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_ELBOW_ANIMATOR.set_fraction }
ProtoDeclare16.Node.AddRoute(TimeSensor46.AnyEvent('fraction_changed', True), OrientationInterpolator59.EventSet_fraction);
X3D0.AddPrototype(ProtoDeclare16);
WorldInfo73 := TWorldInfoNode.Create;
WorldInfo73.Title := 'LOA1_KneelAnimation.x3d';
Group15.FdChildren.Add(WorldInfo73);
Anchor74 := TAnchorNode.Create;
Anchor74.Description := 'InterchangableActorsViaDynamicRouting';
Anchor74.SetUrl(['InterchangableActorsViaDynamicRouting.x3d', 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Prototypes/InterchangableActorsViaDynamicRouting.x3d', 'InterchangableActorsViaDynamicRouting.wrl', 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Prototypes/InterchangableActorsViaDynamicRouting.wrl']);
Anchor74.SetParameter(['target=_blank']);
Shape75 := TShapeNode.Create;
Appearance76 := TAppearanceNode.Create;
Material77 := TMaterialNode.Create;
Material77.DiffuseColor := Vector3(1, 1, 0.2);
Appearance76.Material := Material77;
Shape75.Appearance := Appearance76;
end;

procedure InitLOA1_KneelAnimationPart7;
begin
Text78 := TTextNode.Create;
Text78.SetText(['LOA1_KneelAnimation.x3d', 'defines a prototype', 'for animating a humanoid.', 'Click this text to see', 'InterchangableActorsViaDynamicRouting example.']);
FontStyle79 := TFontStyleNode.Create;
FontStyle79.Size := 0.8;
FontStyle79.Justify := fjMiddle;
FontStyle79.JustifyMinor := fjMiddle;
Text78.FontStyle := FontStyle79;
Shape75.Geometry := Text78;
Anchor74.FdChildren.Add(Shape75);
Group15.FdChildren.Add(Anchor74);
X3D0.AddChildren([Group15]);
end;

function CreateLOA1_KneelAnimation: TX3DRootNode;
begin
  InitLOA1_KneelAnimationPart0;
  InitLOA1_KneelAnimationPart1;
  InitLOA1_KneelAnimationPart2;
  InitLOA1_KneelAnimationPart3;
  InitLOA1_KneelAnimationPart4;
  InitLOA1_KneelAnimationPart5;
  InitLOA1_KneelAnimationPart6;
  InitLOA1_KneelAnimationPart7;
  Result := X3D0;
end;

begin
end.
