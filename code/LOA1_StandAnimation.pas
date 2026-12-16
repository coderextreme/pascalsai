unit LOA1_StandAnimation;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateLOA1_StandAnimation: TX3DRootNode;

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
  Group16: TGroupNode;
  ProtoDeclare17: TX3DPrototype;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFTime;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFBool;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFBool;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFTime;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFTime;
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
  FieldDecl44: TX3DInterfaceDeclaration;
  FieldVal44: TX3DEvent;
  Group46: TGroupNode;
  TimeSensor47: TTimeSensorNode;
  PositionInterpolator48: TPositionInterpolatorNode;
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
  OrientationInterpolator60: TOrientationInterpolatorNode;
  OrientationInterpolator61: TOrientationInterpolatorNode;
  OrientationInterpolator62: TOrientationInterpolatorNode;
  OrientationInterpolator63: TOrientationInterpolatorNode;
  OrientationInterpolator64: TOrientationInterpolatorNode;
  OrientationInterpolator65: TOrientationInterpolatorNode;
  OrientationInterpolator66: TOrientationInterpolatorNode;
  WorldInfo86: TWorldInfoNode;
  Anchor87: TAnchorNode;
  Shape88: TShapeNode;
  Appearance89: TAppearanceNode;
  Material90: TMaterialNode;
  Text91: TTextNode;
  FontStyle92: TFontStyleNode;

procedure InitLOA1_StandAnimationPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'LOA1_StandAnimation.x3d';
X3D0.Meta['description'] := 'Humanoid animation prototype reusable by any Humanoid.';
X3D0.Meta['creator'] := 'Cindy Ballreich cindy@ballreich.net 3Name3D, Joe Williams, Don Brutzman';
X3D0.Meta['rights'] := '1997 3Name3D / Yglesias, Wallock, Divekar, Inc., all rights reserved.';
X3D0.Meta['translator'] := 'Ozan APAYDIN';
X3D0.Meta['created'] := '1 December 2001';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:02:29 GMT';
X3D0.Meta['TODO'] := 'consider adding eyeball animation';
X3D0.Meta['reference'] := 'https://www.ballreich.net/vrml/HAnim/nancy_HAnim.wrl';
X3D0.Meta['reference'] := 'https://www.HAnim.org';
X3D0.Meta['reference'] := 'https://HAnim.org/Models';
X3D0.Meta['reference'] := 'https://HAnim.org/Nodes';
X3D0.Meta['subject'] := 'Nancy Stand Animation HAnim 2001';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Prototypes/LOA1_StandAnimation.x3d';
Group16 := TGroupNode.Create;
ProtoDeclare17 := CreateEmptyPrototype('LOA1_StandAnimation');
ProtoDeclare17.X3DName := 'LOA1_StandAnimation';
FieldVal19 := TSFTime.Create(nil, True, 'cycleInterval', 0.00999999977648258);
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFBool.Create(nil, True, 'loop', True);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFTime.Create(nil, True, 'startTime', 0);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
end;

procedure InitLOA1_StandAnimationPart1;
begin
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFTime.CreateUndefined(nil, True, 'stopTime');
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFFloat.CreateEvent(nil, 'fraction_changed', False);
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFBool.CreateEvent(nil, 'isActive', False);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFVec3f.CreateEvent(nil, 'HumanoidRoot_translation_changed', False);
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFRotation.CreateEvent(nil, 'HumanoidRoot_rotation_changed', False);
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFRotation.CreateEvent(nil, 'lower_body_rotation_changed', False);
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl28);
FieldVal29 := TSFRotation.CreateEvent(nil, 'l_hip_rotation_changed', False);
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl29);
FieldVal30 := TSFRotation.CreateEvent(nil, 'l_knee_rotation_changed', False);
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
end;

procedure InitLOA1_StandAnimationPart2;
begin
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl30);
FieldVal31 := TSFRotation.CreateEvent(nil, 'l_ankle_rotation_changed', False);
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFRotation.CreateEvent(nil, 'l_midtarsal_rotation_changed', False);
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl32);
FieldVal33 := TSFRotation.CreateEvent(nil, 'r_hip_rotation_changed', False);
FieldDecl33 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl33.FieldOrEvent := FieldVal33;
FieldVal33.ParentInterfaceDeclaration := FieldDecl33;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl33);
FieldVal34 := TSFRotation.CreateEvent(nil, 'r_knee_rotation_changed', False);
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TSFRotation.CreateEvent(nil, 'r_ankle_rotation_changed', False);
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl35);
FieldVal36 := TSFRotation.CreateEvent(nil, 'r_midtarsal_rotation_changed', False);
FieldDecl36 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl36.FieldOrEvent := FieldVal36;
FieldVal36.ParentInterfaceDeclaration := FieldDecl36;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl36);
FieldVal37 := TSFRotation.CreateEvent(nil, 'vl5_rotation_changed', False);
FieldDecl37 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl37.FieldOrEvent := FieldVal37;
FieldVal37.ParentInterfaceDeclaration := FieldDecl37;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl37);
FieldVal38 := TSFRotation.CreateEvent(nil, 'skullbase_rotation_changed', False);
FieldDecl38 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl38.FieldOrEvent := FieldVal38;
FieldVal38.ParentInterfaceDeclaration := FieldDecl38;
end;

procedure InitLOA1_StandAnimationPart3;
begin
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl38);
FieldVal39 := TSFRotation.CreateEvent(nil, 'l_shoulder_rotation_changed', False);
FieldDecl39 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl39.FieldOrEvent := FieldVal39;
FieldVal39.ParentInterfaceDeclaration := FieldDecl39;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl39);
FieldVal40 := TSFRotation.CreateEvent(nil, 'l_elbow_rotation_changed', False);
FieldDecl40 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl40.FieldOrEvent := FieldVal40;
FieldVal40.ParentInterfaceDeclaration := FieldDecl40;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl40);
FieldVal41 := TSFRotation.CreateEvent(nil, 'l_wrist_rotation_changed', False);
FieldDecl41 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl41.FieldOrEvent := FieldVal41;
FieldVal41.ParentInterfaceDeclaration := FieldDecl41;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl41);
FieldVal42 := TSFRotation.CreateEvent(nil, 'r_shoulder_rotation_changed', False);
FieldDecl42 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl42.FieldOrEvent := FieldVal42;
FieldVal42.ParentInterfaceDeclaration := FieldDecl42;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl42);
FieldVal43 := TSFRotation.CreateEvent(nil, 'r_elbow_rotation_changed', False);
FieldDecl43 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl43.FieldOrEvent := FieldVal43;
FieldVal43.ParentInterfaceDeclaration := FieldDecl43;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl43);
FieldVal44 := TSFRotation.CreateEvent(nil, 'r_wrist_rotation_changed', False);
FieldDecl44 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl44.FieldOrEvent := FieldVal44;
FieldVal44.ParentInterfaceDeclaration := FieldDecl44;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl44);
Group46 := TGroupNode.Create;
TimeSensor47 := TTimeSensorNode.Create;
TimeSensor47.X3DName := 'TIMER';
TimeSensor47.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
TimeSensor47.FieldOrEvent('cycleInterval', True).IsClauseNamesAdd('cycleInterval');
TimeSensor47.FieldOrEvent('loop', True).IsClauseNamesAdd('loop');
TimeSensor47.FieldOrEvent('startTime', True).IsClauseNamesAdd('startTime');
TimeSensor47.FieldOrEvent('stopTime', True).IsClauseNamesAdd('stopTime');
TimeSensor47.FieldOrEvent('isActive', True).IsClauseNamesAdd('isActive');
end;

procedure InitLOA1_StandAnimationPart4;
begin
TimeSensor47.FieldOrEvent('fraction_changed', True).IsClauseNamesAdd('fraction_changed');
Group46.FdChildren.Add(TimeSensor47);
PositionInterpolator48 := TPositionInterpolatorNode.Create;
PositionInterpolator48.X3DName := 'HUMANOIDROOT_POSITION_ANIMATOR';
PositionInterpolator48.SetKey([0, 1]);
PositionInterpolator48.SetKeyValue([Vector3(0, 0, 0), Vector3(0, 0, 0)]);
PositionInterpolator48.FieldOrEvent('value_changed', True).IsClauseNamesAdd('HumanoidRoot_translation_changed');
Group46.FdChildren.Add(PositionInterpolator48);
OrientationInterpolator49 := TOrientationInterpolatorNode.Create;
OrientationInterpolator49.X3DName := 'HUMANOIDROOT_ANIMATOR';
OrientationInterpolator49.SetKey([0, 1]);
OrientationInterpolator49.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator49.FieldOrEvent('value_changed', True).IsClauseNamesAdd('HumanoidRoot_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator49);
OrientationInterpolator50 := TOrientationInterpolatorNode.Create;
OrientationInterpolator50.X3DName := 'SACROILIAC_ANIMATOR';
OrientationInterpolator50.SetKey([0, 1]);
OrientationInterpolator50.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator50.FieldOrEvent('value_changed', True).IsClauseNamesAdd('lower_body_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator50);
OrientationInterpolator51 := TOrientationInterpolatorNode.Create;
OrientationInterpolator51.X3DName := 'L_HIP_ANIMATOR';
OrientationInterpolator51.SetKey([0, 1]);
OrientationInterpolator51.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator51.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_hip_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator51);
OrientationInterpolator52 := TOrientationInterpolatorNode.Create;
OrientationInterpolator52.X3DName := 'L_KNEE_ANIMATOR';
OrientationInterpolator52.SetKey([0, 1]);
OrientationInterpolator52.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator52.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_knee_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator52);
OrientationInterpolator53 := TOrientationInterpolatorNode.Create;
OrientationInterpolator53.X3DName := 'L_ANKLE_ANIMATOR';
OrientationInterpolator53.SetKey([0, 1]);
OrientationInterpolator53.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator53.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_ankle_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator53);
OrientationInterpolator54 := TOrientationInterpolatorNode.Create;
OrientationInterpolator54.X3DName := 'L_MIDTARSAL_ANIMATOR';
end;

procedure InitLOA1_StandAnimationPart5;
begin
OrientationInterpolator54.SetKey([0, 1]);
OrientationInterpolator54.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 0)]);
OrientationInterpolator54.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_midtarsal_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator54);
OrientationInterpolator55 := TOrientationInterpolatorNode.Create;
OrientationInterpolator55.X3DName := 'R_HIP_ANIMATOR';
OrientationInterpolator55.SetKey([0, 1]);
OrientationInterpolator55.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator55.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_hip_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator55);
OrientationInterpolator56 := TOrientationInterpolatorNode.Create;
OrientationInterpolator56.X3DName := 'R_KNEE_ANIMATOR';
OrientationInterpolator56.SetKey([0, 1]);
OrientationInterpolator56.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator56.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_knee_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator56);
OrientationInterpolator57 := TOrientationInterpolatorNode.Create;
OrientationInterpolator57.X3DName := 'R_ANKLE_ANIMATOR';
OrientationInterpolator57.SetKey([0, 1]);
OrientationInterpolator57.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator57.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_ankle_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator57);
OrientationInterpolator58 := TOrientationInterpolatorNode.Create;
OrientationInterpolator58.X3DName := 'R_MIDTARSAL_ANIMATOR';
OrientationInterpolator58.SetKey([0, 1]);
OrientationInterpolator58.SetKeyValue([Vector4(1, 0, 0, 0), Vector4(1, 0, 0, 0)]);
OrientationInterpolator58.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_midtarsal_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator58);
OrientationInterpolator59 := TOrientationInterpolatorNode.Create;
OrientationInterpolator59.X3DName := 'VL5_ANIMATOR';
OrientationInterpolator59.SetKey([0, 1]);
OrientationInterpolator59.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator59.FieldOrEvent('value_changed', True).IsClauseNamesAdd('vl5_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator59);
OrientationInterpolator60 := TOrientationInterpolatorNode.Create;
OrientationInterpolator60.X3DName := 'SKULLBASE_ANIMATOR';
OrientationInterpolator60.SetKey([0, 0.5, 1]);
OrientationInterpolator60.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(-1, 0, 0, 0.5), Vector4(0, 0, 1, 0)]);
OrientationInterpolator60.FieldOrEvent('value_changed', True).IsClauseNamesAdd('skullbase_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator60);
end;

procedure InitLOA1_StandAnimationPart6;
begin
OrientationInterpolator61 := TOrientationInterpolatorNode.Create;
OrientationInterpolator61.X3DName := 'L_SHOULDER_ANIMATOR';
OrientationInterpolator61.SetKey([0, 1]);
OrientationInterpolator61.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator61.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_shoulder_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator61);
OrientationInterpolator62 := TOrientationInterpolatorNode.Create;
OrientationInterpolator62.X3DName := 'L_ELBOW_ANIMATOR';
OrientationInterpolator62.SetKey([0, 1]);
OrientationInterpolator62.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator62.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_elbow_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator62);
OrientationInterpolator63 := TOrientationInterpolatorNode.Create;
OrientationInterpolator63.X3DName := 'L_WRIST_ANIMATOR';
OrientationInterpolator63.SetKey([0, 1]);
OrientationInterpolator63.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator63.FieldOrEvent('value_changed', True).IsClauseNamesAdd('l_wrist_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator63);
OrientationInterpolator64 := TOrientationInterpolatorNode.Create;
OrientationInterpolator64.X3DName := 'R_SHOULDER_ANIMATOR';
OrientationInterpolator64.SetKey([0, 1]);
OrientationInterpolator64.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator64.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_shoulder_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator64);
OrientationInterpolator65 := TOrientationInterpolatorNode.Create;
OrientationInterpolator65.X3DName := 'R_ELBOW_ANIMATOR';
OrientationInterpolator65.SetKey([0, 1]);
OrientationInterpolator65.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator65.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_elbow_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator65);
OrientationInterpolator66 := TOrientationInterpolatorNode.Create;
OrientationInterpolator66.X3DName := 'R_WRIST_ANIMATOR';
OrientationInterpolator66.SetKey([0, 1]);
OrientationInterpolator66.SetKeyValue([Vector4(0, 0, 1, 0), Vector4(0, 0, 1, 0)]);
OrientationInterpolator66.FieldOrEvent('value_changed', True).IsClauseNamesAdd('r_wrist_rotation_changed');
Group46.FdChildren.Add(OrientationInterpolator66);
ProtoDeclare17.Node.FdChildren.Add(Group46);
{ ROUTE TIMER.fraction_changed TO HUMANOIDROOT_POSITION_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), PositionInterpolator48.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO HUMANOIDROOT_ANIMATOR.set_fraction }
end;

procedure InitLOA1_StandAnimationPart7;
begin
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator49.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO SACROILIAC_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator50.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_HIP_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator51.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_KNEE_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator52.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_ANKLE_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator53.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_MIDTARSAL_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator54.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_HIP_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator55.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_KNEE_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator56.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_ANKLE_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator57.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_MIDTARSAL_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator58.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO VL5_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator59.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO SKULLBASE_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator60.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_SHOULDER_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator61.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_ELBOW_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator62.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO L_WRIST_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator63.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_SHOULDER_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator64.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_ELBOW_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator65.EventSet_fraction);
{ ROUTE TIMER.fraction_changed TO R_WRIST_ANIMATOR.set_fraction }
ProtoDeclare17.Node.AddRoute(TimeSensor47.AnyEvent('fraction_changed', True), OrientationInterpolator66.EventSet_fraction);
X3D0.AddPrototype(ProtoDeclare17);
WorldInfo86 := TWorldInfoNode.Create;
WorldInfo86.Title := 'LOA1_StandAnimation.x3d';
Group16.FdChildren.Add(WorldInfo86);
Anchor87 := TAnchorNode.Create;
end;

procedure InitLOA1_StandAnimationPart8;
begin
Anchor87.Description := 'InterchangableActorsViaDynamicRouting';
Anchor87.SetUrl(['InterchangableActorsViaDynamicRouting.x3d', 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Prototypes/InterchangableActorsViaDynamicRouting.x3d', 'InterchangableActorsViaDynamicRouting.wrl', 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Prototypes/InterchangableActorsViaDynamicRouting.wrl']);
Anchor87.SetParameter(['target=_blank']);
Shape88 := TShapeNode.Create;
Appearance89 := TAppearanceNode.Create;
Material90 := TMaterialNode.Create;
Material90.DiffuseColor := Vector3(1, 1, 0.2);
Appearance89.Material := Material90;
Shape88.Appearance := Appearance89;
Text91 := TTextNode.Create;
Text91.SetText(['LOA1_StandAnimation.x3d', 'defines a prototype', 'for animating a humanoid.', 'Click this text to see', 'InterchangableActorsViaDynamicRouting example.']);
FontStyle92 := TFontStyleNode.Create;
FontStyle92.Size := 0.8;
FontStyle92.Justify := fjMiddle;
FontStyle92.JustifyMinor := fjMiddle;
Text91.FontStyle := FontStyle92;
Shape88.Geometry := Text91;
Anchor87.FdChildren.Add(Shape88);
Group16.FdChildren.Add(Anchor87);
X3D0.AddChildren([Group16]);
end;

function CreateLOA1_StandAnimation: TX3DRootNode;
begin
  InitLOA1_StandAnimationPart0;
  InitLOA1_StandAnimationPart1;
  InitLOA1_StandAnimationPart2;
  InitLOA1_StandAnimationPart3;
  InitLOA1_StandAnimationPart4;
  InitLOA1_StandAnimationPart5;
  InitLOA1_StandAnimationPart6;
  InitLOA1_StandAnimationPart7;
  InitLOA1_StandAnimationPart8;
  Result := X3D0;
end;

begin
end.
