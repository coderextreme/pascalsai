unit SpatialAudioCameraAnimation;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateSpatialAudioCameraAnimation: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group12: TGroupNode;
  WorldInfo13: TWorldInfoNode;
  NavigationInfo14: TNavigationInfoNode;
  Background15: TBackgroundNode;
  Viewpoint16: TViewpointNode;
  TimeSensor17: TTimeSensorNode;
  PositionInterpolator18: TPositionInterpolatorNode;
  OrientationInterpolator19: TOrientationInterpolatorNode;
  Transform20: TTransformNode;
  Shape21: TShapeNode;
  Appearance22: TAppearanceNode;
  Material23: TMaterialNode;
  Box24: TBoxNode;
  Transform25: TTransformNode;
  Shape26: TShapeNode;
  Appearance27: TAppearanceNode;
  Material28: TMaterialNode;
  Sphere29: TSphereNode;
  Billboard30: TBillboardNode;
  Transform31: TTransformNode;
  Shape32: TShapeNode;
  Appearance33: TAppearanceNode;
  Material34: TMaterialNode;
  Text35: TTextNode;
  FontStyle36: TFontStyleNode;
  Transform37: TTransformNode;
  Shape38: TShapeNode;
  Appearance39: TAppearanceNode;
  Material40: TMaterialNode;
  Sphere41: TSphereNode;
  Billboard42: TBillboardNode;
  Transform43: TTransformNode;
  Shape44: TShapeNode;
  Appearance45: TAppearanceNode;
  Material46: TMaterialNode;
  Text47: TTextNode;
  ListenerPointSource49: TListenerPointSourceNode;
  StreamAudioDestination50: TStreamAudioDestinationNode;
  SpatialSound51: TSpatialSoundNode;
  Gain52: TGainNode;
  AudioClip53: TAudioClipNode;
  SpatialSound54: TSpatialSoundNode;
  Gain55: TGainNode;
  AudioClip56: TAudioClipNode;

procedure InitSpatialAudioCameraAnimationPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'SpatialAudioCameraAnimation.x3d';
X3D0.Meta['description'] := 'In the last demo, there are two sound sources in different positions. Through the immersion in the X3D scene the user could attend a rational navigation. Whenever the camera moves in the direction of an existing sound source, the strength of this source increases, while the sound strength of the other (the second one) decreases and vice versa. Through this process, great realism of the scene is achieved, since it emulates the spatial sound in real world.';
X3D0.Meta['info'] := 'This work presents an innovative solution of the spatial sound in X3DOM framework, that based on a combinational methodology. Specifically, we suggested the enrichment of X3DOM with spatial sound features, using both the X3D sound nodes and the structure of Web Audio API.';
X3D0.Meta['creator'] := 'Efi Lakka, Athanasios Malamos, Dick Puk, Don Brutzman';
X3D0.Meta['created'] := '28 October 2020';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:09:08 GMT';
X3D0.Meta['reference'] := 'CHANGELOG.txt';
X3D0.Meta['TODO'] := 'credit for audio files';
X3D0.Meta['reference'] := 'https://www.medialab.hmu.gr/minipages/x3domAudio';
X3D0.Meta['identifier'] := 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/SpatialAudioCameraAnimation.x3d';
Group12 := TGroupNode.Create;
WorldInfo13 := TWorldInfoNode.Create;
WorldInfo13.Title := 'SpatialAudioCameraAnimation.x3d';
Group12.FdChildren.Add(WorldInfo13);
NavigationInfo14 := TNavigationInfoNode.Create;
Group12.FdChildren.Add(NavigationInfo14);
Background15 := TBackgroundNode.Create;
Background15.SetFrontUrl(['images/generic/FR1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/FR1.png']);
Background15.SetBackUrl(['images/generic/BK1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/BK1.png']);
Background15.SetLeftUrl(['images/generic/LF1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/LF1.png']);
Background15.SetRightUrl(['images/generic/RT1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/RT1.png']);
Background15.SetTopUrl(['images/generic/UP1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/UP1.png']);
Background15.SetBottomUrl(['images/generic/DN1.png', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/DN1.png']);
Group12.FdChildren.Add(Background15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.X3DName := 'Camera001';
Viewpoint16.Description := 'Viewpoint is like camera, prepositioned in locations (and directions) of interest. In this example the camera is the "ears of the user". So, if the trackCurrentView field from ListenerPointSource is TRUE then position and orientation matches the users current view';
Viewpoint16.Position := Vector3(0, 2000, -1837.469);
Viewpoint16.Orientation := Vector4(0.00110589858165508, -0.901169830724014, -0.433464777324733, 3.14447481521808);
Group12.FdChildren.Add(Viewpoint16);
TimeSensor17 := TTimeSensorNode.Create;
TimeSensor17.X3DName := 'TIMER';
TimeSensor17.CycleInterval := 33.333332;
TimeSensor17.Loop := True;
Group12.FdChildren.Add(TimeSensor17);
PositionInterpolator18 := TPositionInterpolatorNode.Create;
end;

procedure InitSpatialAudioCameraAnimationPart1;
begin
PositionInterpolator18.X3DName := 'Camera001-POS-INTERP';
PositionInterpolator18.SetKey([0, 0.25, 0.5, 0.75, 1]);
PositionInterpolator18.SetKeyValue([Vector3(0, 2000, 3500), Vector3(0, 2000, 0), Vector3(0, 2000, -3500), Vector3(0, 2000, 0), Vector3(0, 2000, 3500)]);
Group12.FdChildren.Add(PositionInterpolator18);
OrientationInterpolator19 := TOrientationInterpolatorNode.Create;
OrientationInterpolator19.X3DName := 'Camera001-ROT-INTERP';
OrientationInterpolator19.SetKey([0, 0.25, 0.5, 0.75, 1]);
OrientationInterpolator19.SetKeyValue([Vector4(1, 0, 0, -0.523599), Vector4(0.99999, 0.003554, 0.002727, -1.309007), Vector4(0, -0.965926, -0.258819, -3.141593), Vector4(0.002282, -0.793351, -0.60876, -3.135645), Vector4(1, -0.000001, 0, -0.523599)]);
Group12.FdChildren.Add(OrientationInterpolator19);
Transform20 := TTransformNode.Create;
Transform20.X3DName := 'Floor';
Transform20.Translation := Vector3(1.241, 0, 0.358);
Shape21 := TShapeNode.Create;
Appearance22 := TAppearanceNode.Create;
Appearance22.X3DName := 'WireColor';
Material23 := TMaterialNode.Create;
Material23.DiffuseColor := Vector3(0.122, 0.114, 0.125);
Appearance22.Material := Material23;
Shape21.Appearance := Appearance22;
Box24 := TBoxNode.Create;
Box24.Size := Vector3(2000, 1, 2000);
Shape21.Geometry := Box24;
Transform20.FdChildren.Add(Shape21);
Group12.FdChildren.Add(Transform20);
Transform25 := TTransformNode.Create;
Transform25.X3DName := 'TransformAudio1';
Transform25.Translation := Vector3(-933.1235, 0, -926.2532);
Shape26 := TShapeNode.Create;
Appearance27 := TAppearanceNode.Create;
Appearance27.X3DName := 'WireColor_1';
Material28 := TMaterialNode.Create;
Material28.DiffuseColor := Vector3(0.690196, 0.101961, 0.101961);
Appearance27.Material := Material28;
Shape26.Appearance := Appearance27;
Sphere29 := TSphereNode.Create;
Sphere29.Radius := 100;
Shape26.Geometry := Sphere29;
Transform25.FdChildren.Add(Shape26);
Billboard30 := TBillboardNode.Create;
Transform31 := TTransformNode.Create;
end;

procedure InitSpatialAudioCameraAnimationPart2;
begin
Transform31.X3DName := 'violin';
Transform31.Translation := Vector3(0, 100, 0);
Transform31.Rotation := Vector4(1, 0, 0, -0.5);
Transform31.Scale := Vector3(100, 100, 100);
Shape32 := TShapeNode.Create;
Appearance33 := TAppearanceNode.Create;
Material34 := TMaterialNode.Create;
Material34.AmbientIntensity := 0.0933;
Material34.DiffuseColor := Vector3(1, 1, 1);
Material34.SpecularColor := Vector3(0.46, 0.46, 0.46);
Material34.Shininess := 0.51;
Appearance33.Material := Material34;
Shape32.Appearance := Appearance33;
Text35 := TTextNode.Create;
Text35.SetText(['Violin']);
FontStyle36 := TFontStyleNode.Create;
FontStyle36.X3DName := 'ModelFontStyle';
FontStyle36.Style := fsBold;
Text35.FontStyle := FontStyle36;
Shape32.Geometry := Text35;
Transform31.FdChildren.Add(Shape32);
Billboard30.FdChildren.Add(Transform31);
Transform25.FdChildren.Add(Billboard30);
Group12.FdChildren.Add(Transform25);
Transform37 := TTransformNode.Create;
Transform37.X3DName := 'TransformAudio2';
Transform37.Translation := Vector3(933.4756, 0, 924.4232);
Shape38 := TShapeNode.Create;
Appearance39 := TAppearanceNode.Create;
Appearance39.X3DName := 'WireColor_2';
Material40 := TMaterialNode.Create;
Material40.DiffuseColor := Vector3(0.105882, 0.694118, 0.580392);
Appearance39.Material := Material40;
Shape38.Appearance := Appearance39;
Sphere41 := TSphereNode.Create;
Sphere41.Radius := 100;
Shape38.Geometry := Sphere41;
Transform37.FdChildren.Add(Shape38);
Billboard42 := TBillboardNode.Create;
Transform43 := TTransformNode.Create;
end;

procedure InitSpatialAudioCameraAnimationPart3;
begin
Transform43.X3DName := 'saxophone';
Transform43.Translation := Vector3(0, 100, 0);
Transform43.Rotation := Vector4(1, 0, 0, -0.5);
Transform43.Scale := Vector3(100, 100, 100);
Shape44 := TShapeNode.Create;
Appearance45 := TAppearanceNode.Create;
Material46 := TMaterialNode.Create;
Material46.AmbientIntensity := 0.0933;
Material46.DiffuseColor := Vector3(1, 1, 1);
Material46.SpecularColor := Vector3(0.46, 0.46, 0.46);
Material46.Shininess := 0.51;
Appearance45.Material := Material46;
Shape44.Appearance := Appearance45;
Text47 := TTextNode.Create;
Text47.SetText(['Saxophone']);
Text47.FontStyle := FontStyle36;
Shape44.Geometry := Text47;
Transform43.FdChildren.Add(Shape44);
Billboard42.FdChildren.Add(Transform43);
Transform37.FdChildren.Add(Billboard42);
Group12.FdChildren.Add(Transform37);
ListenerPointSource49 := TListenerPointSourceNode.Create;
ListenerPointSource49.TrackCurrentView := True;
Group12.FdChildren.Add(ListenerPointSource49);
StreamAudioDestination50 := TStreamAudioDestinationNode.Create;
SpatialSound51 := TSpatialSoundNode.Create;
SpatialSound51.X3DName := 'Audio1';
Gain52 := TGainNode.Create;
AudioClip53 := TAudioClipNode.Create;
AudioClip53.Description := 'Violin';
AudioClip53.SetUrl(['sound/violin.mp3', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/sound/violin.mp3']);
AudioClip53.Loop := True;
Gain52.FdChildren.Add(AudioClip53);
SpatialSound51.FdChildren.Add(Gain52);
StreamAudioDestination50.FdChildren.Add(SpatialSound51);
SpatialSound54 := TSpatialSoundNode.Create;
SpatialSound54.X3DName := 'Audio2';
Gain55 := TGainNode.Create;
AudioClip56 := TAudioClipNode.Create;
AudioClip56.Description := 'Saxophone';
end;

procedure InitSpatialAudioCameraAnimationPart4;
begin
AudioClip56.SetUrl(['sound/saxophone.mp3', 'https://x3dgraphics.com/examples/X3dForAdvancedModeling/AudioSpatialSound/sound/saxophone.mp3']);
AudioClip56.Loop := True;
Gain55.FdChildren.Add(AudioClip56);
SpatialSound54.FdChildren.Add(Gain55);
StreamAudioDestination50.FdChildren.Add(SpatialSound54);
Group12.FdChildren.Add(StreamAudioDestination50);
{ ROUTE TIMER.fraction_changed TO Camera001-POS-INTERP.set_fraction }
Group12.AddRoute(TimeSensor17.AnyEvent('fraction_changed', True), PositionInterpolator18.EventSet_fraction);
{ ROUTE Camera001-POS-INTERP.value_changed TO Camera001.set_position }
Group12.AddRoute(PositionInterpolator18.AnyEvent('value_changed', True), Viewpoint16.FdPosition.EventIn);
{ ROUTE TIMER.fraction_changed TO Camera001-ROT-INTERP.set_fraction }
Group12.AddRoute(TimeSensor17.AnyEvent('fraction_changed', True), OrientationInterpolator19.EventSet_fraction);
{ ROUTE Camera001-ROT-INTERP.value_changed TO Camera001.set_orientation }
Group12.AddRoute(OrientationInterpolator19.AnyEvent('value_changed', True), Viewpoint16.FdOrientation.EventIn);
X3D0.AddChildren([Group12]);
end;

function CreateSpatialAudioCameraAnimation: TX3DRootNode;
begin
  InitSpatialAudioCameraAnimationPart0;
  InitSpatialAudioCameraAnimationPart1;
  InitSpatialAudioCameraAnimationPart2;
  InitSpatialAudioCameraAnimationPart3;
  InitSpatialAudioCameraAnimationPart4;
  Result := X3D0;
end;

begin
end.
