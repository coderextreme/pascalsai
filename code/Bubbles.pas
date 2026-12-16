unit Bubbles;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateBubbles: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group8: TGroupNode;
  WorldInfo9: TWorldInfoNode;
  Transform10: TTransformNode;
  Group11: TGroupNode;
  TimeSensor12: TTimeSensorNode;
  PositionInterpolator13: TPositionInterpolatorNode;
  PositionInterpolator14: TPositionInterpolatorNode;
  PositionInterpolator15: TPositionInterpolatorNode;
  PositionInterpolator16: TPositionInterpolatorNode;
  PositionInterpolator17: TPositionInterpolatorNode;
  PositionInterpolator18: TPositionInterpolatorNode;
  PositionInterpolator19: TPositionInterpolatorNode;
  PositionInterpolator20: TPositionInterpolatorNode;
  PositionInterpolator21: TPositionInterpolatorNode;
  PositionInterpolator22: TPositionInterpolatorNode;
  Transform23: TTransformNode;
  Transform24: TTransformNode;
  Shape25: TShapeNode;
  Appearance26: TAppearanceNode;
  Material27: TMaterialNode;
  Sphere28: TSphereNode;
  Transform29: TTransformNode;
  Shape30: TShapeNode;
  Appearance31: TAppearanceNode;
  Material32: TMaterialNode;
  Sphere33: TSphereNode;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  Sphere38: TSphereNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Appearance41: TAppearanceNode;
  Material42: TMaterialNode;
  Sphere43: TSphereNode;
  Transform44: TTransformNode;
  Shape45: TShapeNode;
  Appearance46: TAppearanceNode;
  Material47: TMaterialNode;
  Sphere48: TSphereNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;
  Appearance51: TAppearanceNode;
  Material52: TMaterialNode;
  Sphere53: TSphereNode;
  Transform54: TTransformNode;
  Shape55: TShapeNode;
  Appearance56: TAppearanceNode;
  Material57: TMaterialNode;
  Sphere58: TSphereNode;
  Transform59: TTransformNode;
  Shape60: TShapeNode;
  Appearance61: TAppearanceNode;
  Material62: TMaterialNode;
  Sphere63: TSphereNode;
  Transform64: TTransformNode;
  Shape65: TShapeNode;
  Appearance66: TAppearanceNode;
  Material67: TMaterialNode;
  Sphere68: TSphereNode;
  Transform69: TTransformNode;
  Shape70: TShapeNode;
  Appearance71: TAppearanceNode;
  Material72: TMaterialNode;
  Sphere73: TSphereNode;
  Background74: TBackgroundNode;

procedure InitBubblesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'Bubbles.x3d';
X3D0.Meta['description'] := 'Bubble animation used by Nancy Diving example.';
X3D0.Meta['creator'] := 'Etsuko Lippi';
X3D0.Meta['created'] := '24 January 2001';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 17:53:52 GMT';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Legacy/Bubbles.x3d';
Group8 := TGroupNode.Create;
WorldInfo9 := TWorldInfoNode.Create;
WorldInfo9.Title := 'Bubbles.x3d';
Group8.FdChildren.Add(WorldInfo9);
Transform10 := TTransformNode.Create;
Transform10.X3DName := 'Bubbles';
Group11 := TGroupNode.Create;
Group11.X3DName := 'Bubble';
TimeSensor12 := TTimeSensorNode.Create;
TimeSensor12.X3DName := 'BubbleClock';
TimeSensor12.CycleInterval := 6;
TimeSensor12.Loop := True;
Group11.FdChildren.Add(TimeSensor12);
PositionInterpolator13 := TPositionInterpolatorNode.Create;
PositionInterpolator13.X3DName := 'BubblePath1';
PositionInterpolator13.SetKey([0, 0.5, 0.8, 0.9, 1]);
PositionInterpolator13.SetKeyValue([Vector3(0, 0, 0), Vector3(0.75, 0.75, 0.75), Vector3(0.86, 0.86, 0.86), Vector3(0.99, 0.998, 0.9876), Vector3(1.272, 1.9044, 0.9509)]);
Group11.FdChildren.Add(PositionInterpolator13);
PositionInterpolator14 := TPositionInterpolatorNode.Create;
PositionInterpolator14.X3DName := 'BubblePath2';
PositionInterpolator14.SetKey([0, 0.3, 0.64, 0.85, 1]);
PositionInterpolator14.SetKeyValue([Vector3(0.1, 0.1, 0.1), Vector3(0.2, 0.4, 0.25), Vector3(0.3, 0.5, 0.46), Vector3(0.75, 0.5, 0.575), Vector3(0.03848348, 1.989, 1.098373)]);
Group11.FdChildren.Add(PositionInterpolator14);
PositionInterpolator15 := TPositionInterpolatorNode.Create;
PositionInterpolator15.X3DName := 'BubblePath3';
PositionInterpolator15.SetKey([0, 0.1, 0.45, 0.7, 1]);
PositionInterpolator15.SetKeyValue([Vector3(0.01, 0.01, 0.01), Vector3(0.25, 0.35, 0.0045), Vector3(0.55, 0.6, 0.0055), Vector3(0.66, 0.665, 0.00655), Vector3(1.555, 1.09043, 0.005734)]);
Group11.FdChildren.Add(PositionInterpolator15);
PositionInterpolator16 := TPositionInterpolatorNode.Create;
PositionInterpolator16.X3DName := 'BubblePath4';
end;

procedure InitBubblesPart1;
begin
PositionInterpolator16.SetKey([0, 0.5, 0.6, 0.8, 1]);
PositionInterpolator16.SetKeyValue([Vector3(0, 0, 0), Vector3(0.5, 0.5, 0.005), Vector3(0.6, 0.6, 0.006), Vector3(0.75, 0.75, 0.0075), Vector3(1.948594, 1.3983, 0.009009349)]);
Group11.FdChildren.Add(PositionInterpolator16);
PositionInterpolator17 := TPositionInterpolatorNode.Create;
PositionInterpolator17.X3DName := 'BubblePath5';
PositionInterpolator17.SetKey([0, 0.25, 0.35, 0.65, 1]);
PositionInterpolator17.SetKeyValue([Vector3(0, 0, 0), Vector3(0.5, 0.5, 0.005), Vector3(0.6, 0.6, 0.006), Vector3(0.75, 0.75, 0.0075), Vector3(1.84444, 1.22222, 0.1)]);
Group11.FdChildren.Add(PositionInterpolator17);
PositionInterpolator18 := TPositionInterpolatorNode.Create;
PositionInterpolator18.X3DName := 'BubblePath6';
PositionInterpolator18.SetKey([0, 0.15, 0.22235, 0.55565, 1]);
PositionInterpolator18.SetKeyValue([Vector3(0, 0, 0), Vector3(0.235, 0.3455, 0.0055), Vector3(0.356, 0.676, 0.00456), Vector3(0.5675, 0.75, 0.0074565), Vector3(1.098, 1.0343, 0.14)]);
Group11.FdChildren.Add(PositionInterpolator18);
PositionInterpolator19 := TPositionInterpolatorNode.Create;
PositionInterpolator19.X3DName := 'BubblePath7';
PositionInterpolator19.SetKey([0, 0.2425, 0.4535, 0.6775, 1]);
PositionInterpolator19.SetKeyValue([Vector3(0, 0, 0), Vector3(0.12345, 0.2225, 0.00335), Vector3(0.786, 0.456, 0.00666), Vector3(0.74555, 0.7335, 0.00234575), Vector3(0.08787, 1.022, 0.12)]);
Group11.FdChildren.Add(PositionInterpolator19);
PositionInterpolator20 := TPositionInterpolatorNode.Create;
PositionInterpolator20.X3DName := 'BubblePath8';
PositionInterpolator20.SetKey([0, 0.1125, 0.5535, 0.97865, 1]);
PositionInterpolator20.SetKeyValue([Vector3(0, 0, 0), Vector3(0.1235, 0.05, 0.00125), Vector3(0.5666, 0.4346, 0.005556), Vector3(0.8975, 0.34575, 0.0098775), Vector3(1.8787, 1.686, 0.86)]);
Group11.FdChildren.Add(PositionInterpolator20);
PositionInterpolator21 := TPositionInterpolatorNode.Create;
PositionInterpolator21.X3DName := 'BubblePath9';
PositionInterpolator21.SetKey([0, 0.0025, 0.035, 0.65, 1]);
PositionInterpolator21.SetKeyValue([Vector3(0, 0, 0), Vector3(0.522, 0.5445, 0.0057), Vector3(0.6543, 0.226, 0.0055), Vector3(0.45575, 0.4375, 0.0067), Vector3(1.8787, 2, 0.1545)]);
Group11.FdChildren.Add(PositionInterpolator21);
PositionInterpolator22 := TPositionInterpolatorNode.Create;
PositionInterpolator22.X3DName := 'BubblePath10';
PositionInterpolator22.SetKey([0, 0.00025, 0.035, 0.6895, 1]);
PositionInterpolator22.SetKeyValue([Vector3(0, 0, 0), Vector3(0.8765, 0.445, 0.00335), Vector3(0.3336, 0.4446, 0.005556), Vector3(0.765, 0.75, 0.0075), Vector3(1, 1, 0.1)]);
Group11.FdChildren.Add(PositionInterpolator22);
Transform23 := TTransformNode.Create;
Transform24 := TTransformNode.Create;
Transform24.X3DName := 'bubble1';
Transform24.Translation := Vector3(0.8903333, 0.8922, 0.8897733);
Shape25 := TShapeNode.Create;
Appearance26 := TAppearanceNode.Create;
Material27 := TMaterialNode.Create;
end;

procedure InitBubblesPart2;
begin
Material27.DiffuseColor := Vector3(1, 1, 1);
Material27.Transparency := 0.8;
Appearance26.Material := Material27;
Shape25.Appearance := Appearance26;
Sphere28 := TSphereNode.Create;
Sphere28.Radius := 0.025;
Shape25.Geometry := Sphere28;
Transform24.FdChildren.Add(Shape25);
Transform23.FdChildren.Add(Transform24);
Transform29 := TTransformNode.Create;
Transform29.X3DName := 'bubble2';
Transform29.Translation := Vector3(0.6928571, 0.5, 0.5603968);
Shape30 := TShapeNode.Create;
Appearance31 := TAppearanceNode.Create;
Material32 := TMaterialNode.Create;
Material32.DiffuseColor := Vector3(1, 1, 1);
Material32.Transparency := 0.8;
Appearance31.Material := Material32;
Shape30.Appearance := Appearance31;
Sphere33 := TSphereNode.Create;
Sphere33.Radius := 0.055;
Shape30.Geometry := Sphere33;
Transform29.FdChildren.Add(Shape30);
Transform23.FdChildren.Add(Transform29);
Transform34 := TTransformNode.Create;
Transform34.X3DName := 'bubble3';
Transform34.Translation := Vector3(1.027944, 0.839899, 0.006214533);
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(1, 1, 1);
Material37.Transparency := 0.8;
Appearance36.Material := Material37;
Shape35.Appearance := Appearance36;
Sphere38 := TSphereNode.Create;
Sphere38.Radius := 0.065;
Shape35.Geometry := Sphere38;
Transform34.FdChildren.Add(Shape35);
Transform23.FdChildren.Add(Transform34);
Transform39 := TTransformNode.Create;
end;

procedure InitBubblesPart3;
begin
Transform39.X3DName := 'bubble4';
Transform39.Translation := Vector3(0.8898358, 0.8256349, 0.00767609);
Shape40 := TShapeNode.Create;
Appearance41 := TAppearanceNode.Create;
Material42 := TMaterialNode.Create;
Material42.DiffuseColor := Vector3(1, 1, 1);
Material42.Transparency := 0.8;
Appearance41.Material := Material42;
Shape40.Appearance := Appearance41;
Sphere43 := TSphereNode.Create;
Sphere43.Radius := 0.015;
Shape40.Geometry := Sphere43;
Transform39.FdChildren.Add(Shape40);
Transform23.FdChildren.Add(Transform39);
Transform44 := TTransformNode.Create;
Transform44.X3DName := 'bubble5';
Transform44.Translation := Vector3(1.292008, 0.9838613, 0.05330952);
Shape45 := TShapeNode.Create;
Appearance46 := TAppearanceNode.Create;
Material47 := TMaterialNode.Create;
Material47.DiffuseColor := Vector3(1, 1, 1);
Material47.Transparency := 0.8;
Appearance46.Material := Material47;
Shape45.Appearance := Appearance46;
Sphere48 := TSphereNode.Create;
Sphere48.Radius := 0.075;
Shape45.Geometry := Sphere48;
Transform44.FdChildren.Add(Shape45);
Transform23.FdChildren.Add(Transform44);
Transform49 := TTransformNode.Create;
Transform49.X3DName := 'bubble6';
Transform49.Translation := Vector3(0.8870814, 0.9212667, 0.08730276);
Shape50 := TShapeNode.Create;
Appearance51 := TAppearanceNode.Create;
Material52 := TMaterialNode.Create;
Material52.DiffuseColor := Vector3(1, 1, 1);
Material52.Transparency := 0.8;
Appearance51.Material := Material52;
Shape50.Appearance := Appearance51;
Sphere53 := TSphereNode.Create;
end;

procedure InitBubblesPart4;
begin
Sphere53.Radius := 0.005;
Shape50.Geometry := Sphere53;
Transform49.FdChildren.Add(Shape50);
Transform23.FdChildren.Add(Transform49);
Transform54 := TTransformNode.Create;
Transform54.X3DName := 'bubble7';
Transform54.Translation := Vector3(0.4481495, 0.8639586, 0.05554857);
Shape55 := TShapeNode.Create;
Appearance56 := TAppearanceNode.Create;
Material57 := TMaterialNode.Create;
Material57.DiffuseColor := Vector3(1, 1, 1);
Material57.Transparency := 0.8;
Appearance56.Material := Material57;
Shape55.Appearance := Appearance56;
Sphere58 := TSphereNode.Create;
Sphere58.Radius := 0.035;
Shape55.Geometry := Sphere58;
Transform54.FdChildren.Add(Shape55);
Transform23.FdChildren.Add(Transform54);
Transform59 := TTransformNode.Create;
Transform59.X3DName := 'bubble8';
Transform59.Translation := Vector3(0.7766149, 0.3782089, 0.008298761);
Shape60 := TShapeNode.Create;
Appearance61 := TAppearanceNode.Create;
Material62 := TMaterialNode.Create;
Material62.DiffuseColor := Vector3(1, 1, 1);
Material62.Transparency := 0.8;
Appearance61.Material := Material62;
Shape60.Appearance := Appearance61;
Sphere63 := TSphereNode.Create;
Sphere63.Radius := 0.05;
Shape60.Geometry := Sphere63;
Transform59.FdChildren.Add(Shape60);
Transform23.FdChildren.Add(Transform59);
Transform64 := TTransformNode.Create;
Transform64.X3DName := 'bubble9';
Transform64.Translation := Vector3(1.160449, 1.21131, 0.07989619);
Shape65 := TShapeNode.Create;
Appearance66 := TAppearanceNode.Create;
Material67 := TMaterialNode.Create;
end;

procedure InitBubblesPart5;
begin
Material67.DiffuseColor := Vector3(1, 1, 1);
Material67.Transparency := 0.8;
Appearance66.Material := Material67;
Shape65.Appearance := Appearance66;
Sphere68 := TSphereNode.Create;
Sphere68.Radius := 0.045;
Shape65.Geometry := Sphere68;
Transform64.FdChildren.Add(Shape65);
Transform23.FdChildren.Add(Transform64);
Transform69 := TTransformNode.Create;
Transform69.X3DName := 'bubble10';
Transform69.Translation := Vector3(0.8662909, 0.8577563, 0.04736984);
Shape70 := TShapeNode.Create;
Appearance71 := TAppearanceNode.Create;
Material72 := TMaterialNode.Create;
Material72.DiffuseColor := Vector3(1, 1, 1);
Material72.Transparency := 0.8;
Appearance71.Material := Material72;
Shape70.Appearance := Appearance71;
Sphere73 := TSphereNode.Create;
Sphere73.Radius := 0.035;
Shape70.Geometry := Sphere73;
Transform69.FdChildren.Add(Shape70);
Transform23.FdChildren.Add(Transform69);
Group11.FdChildren.Add(Transform23);
Transform10.FdChildren.Add(Group11);
Group8.FdChildren.Add(Transform10);
Background74 := TBackgroundNode.Create;
Background74.SetSkyColor([Vector3(0, 0, 0.6)]);
Group8.FdChildren.Add(Background74);
{ ROUTE BubbleClock.fraction_changed TO BubblePath1.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator13.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath2.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator14.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath3.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator15.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath4.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator16.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath5.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator17.EventSet_fraction);
end;

procedure InitBubblesPart6;
begin
{ ROUTE BubbleClock.fraction_changed TO BubblePath6.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator18.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath7.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator19.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath8.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator20.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath9.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator21.EventSet_fraction);
{ ROUTE BubbleClock.fraction_changed TO BubblePath10.set_fraction }
Group8.AddRoute(TimeSensor12.AnyEvent('fraction_changed', True), PositionInterpolator22.EventSet_fraction);
{ ROUTE BubblePath1.value_changed TO bubble1.set_translation }
Group8.AddRoute(PositionInterpolator13.AnyEvent('value_changed', True), Transform24.FdTranslation.EventIn);
{ ROUTE BubblePath2.value_changed TO bubble2.set_translation }
Group8.AddRoute(PositionInterpolator14.AnyEvent('value_changed', True), Transform29.FdTranslation.EventIn);
{ ROUTE BubblePath3.value_changed TO bubble3.set_translation }
Group8.AddRoute(PositionInterpolator15.AnyEvent('value_changed', True), Transform34.FdTranslation.EventIn);
{ ROUTE BubblePath4.value_changed TO bubble4.set_translation }
Group8.AddRoute(PositionInterpolator16.AnyEvent('value_changed', True), Transform39.FdTranslation.EventIn);
{ ROUTE BubblePath5.value_changed TO bubble5.set_translation }
Group8.AddRoute(PositionInterpolator17.AnyEvent('value_changed', True), Transform44.FdTranslation.EventIn);
{ ROUTE BubblePath6.value_changed TO bubble6.set_translation }
Group8.AddRoute(PositionInterpolator18.AnyEvent('value_changed', True), Transform49.FdTranslation.EventIn);
{ ROUTE BubblePath7.value_changed TO bubble7.set_translation }
Group8.AddRoute(PositionInterpolator19.AnyEvent('value_changed', True), Transform54.FdTranslation.EventIn);
{ ROUTE BubblePath8.value_changed TO bubble8.set_translation }
Group8.AddRoute(PositionInterpolator20.AnyEvent('value_changed', True), Transform59.FdTranslation.EventIn);
{ ROUTE BubblePath9.value_changed TO bubble9.set_translation }
Group8.AddRoute(PositionInterpolator21.AnyEvent('value_changed', True), Transform64.FdTranslation.EventIn);
{ ROUTE BubblePath10.value_changed TO bubble10.set_translation }
Group8.AddRoute(PositionInterpolator22.AnyEvent('value_changed', True), Transform69.FdTranslation.EventIn);
X3D0.AddChildren([Group8]);
end;

function CreateBubbles: TX3DRootNode;
begin
  InitBubblesPart0;
  InitBubblesPart1;
  InitBubblesPart2;
  InitBubblesPart3;
  InitBubblesPart4;
  InitBubblesPart5;
  InitBubblesPart6;
  Result := X3D0;
end;

begin
end.
