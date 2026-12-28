unit SpatialAudioCameraAnimation;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateSpatialAudioCameraAnimation: TX3DRootNode;

implementation

uses CastleVectors, CastleLog;

procedure SafeAddRoute(const Parent: TX3DNode; const Source, Destination: TX3DFieldOrEvent);
begin
  if (Parent = nil) or (Source = nil) or (Destination = nil) then
  begin
    WriteLnWarning('ROUTE', 'Skipping route with nil endpoint or parent');
    Exit;
  end;
  if (Source.ParentNode = nil) or (Destination.ParentNode = nil) then
  begin
    WriteLnWarning('ROUTE', 'Skipping route with detached endpoint');
    Exit;
  end;
  Parent.AddRoute(Source, Destination);
end;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  WorldInfo16: TWorldInfoNode;
  NavigationInfo17: TNavigationInfoNode;
  Background18: TBackgroundNode;
  Viewpoint19: TViewpointNode;
  TimeSensor20: TTimeSensorNode;
  PositionInterpolator21: TPositionInterpolatorNode;
  OrientationInterpolator22: TOrientationInterpolatorNode;
  Transform27: TTransformNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  Material30: TMaterialNode;
  Box31: TBoxNode;
  Transform32: TTransformNode;
  Shape33: TShapeNode;
  Appearance34: TAppearanceNode;
  Material35: TMaterialNode;
  Sphere36: TSphereNode;
  Billboard37: TBillboardNode;
  Transform38: TTransformNode;
  Shape39: TShapeNode;
  Appearance40: TAppearanceNode;
  Material41: TMaterialNode;
  Text42: TTextNode;
  FontStyle43: TFontStyleNode;
  Transform44: TTransformNode;
  Shape45: TShapeNode;
  Appearance46: TAppearanceNode;
  Material47: TMaterialNode;
  Sphere48: TSphereNode;
  Billboard49: TBillboardNode;
  Transform50: TTransformNode;
  Shape51: TShapeNode;
  Appearance52: TAppearanceNode;
  Material53: TMaterialNode;
  Text54: TTextNode;
  ListenerPointSource56: TListenerPointSourceNode;
  StreamAudioDestination57: TStreamAudioDestinationNode;
  SpatialSound58: TSpatialSoundNode;
  Gain59: TGainNode;
  AudioClip60: TAudioClipNode;
  SpatialSound61: TSpatialSoundNode;
  Gain62: TGainNode;
  AudioClip63: TAudioClipNode;

procedure InitSpatialAudioCameraAnimationPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'SpatialAudioCameraAnimation.x3d';
X3D0.Meta['description'] := 'In the last demo, there are two sound sources in different positions. Through the immersion in the X3D scene the user could attend a rational navigation. Whenever the camera moves in the direction of an existing sound source, the strength of this source increases, while the sound strength of the other (the second one) decreases and vice versa. Through this process, great realism of the scene is achieved, since it emulates the spatial sound in real world.';
X3D0.Meta['info'] := 'This work presents an innovative solution of the spatial sound in X3DOM framework, that based on a combinational methodology. Specifically, we suggested the enrichment of X3DOM with spatial sound features, using both the X3D sound nodes and the structure of Web Audio API.';
X3D0.Meta['creator'] := 'Efi Lakka, Athanasios Malamos, Dick Puk, Don Brutzman';
X3D0.Meta['created'] := '28 October 2020';
X3D0.Meta['modified'] := '30 June 2026';
X3D0.Meta['reference'] := 'CHANGELOG.txt';
X3D0.Meta['TODO'] := 'credit for audio files';
X3D0.Meta['reference'] := 'https://www.medialab.hmu.gr/minipages/x3domAudio';
X3D0.Meta['reference'] := 'https://medialab.hmu.gr/minipages/x3domAudio/SpatialAudioCameraAnimation.xhtml';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/SpatialAudioCameraAnimation.x3d';
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group15 := TGroupNode.Create;
WorldInfo16 := TWorldInfoNode.Create;
WorldInfo16.Title := 'SpatialAudioCameraAnimation.x3d';
Group15.FdChildren.Add(WorldInfo16);
NavigationInfo17 := TNavigationInfoNode.Create;
Group15.FdChildren.Add(NavigationInfo17);
Background18 := TBackgroundNode.Create;
Background18.SetBackUrl(['images/generic/BK1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/BK1.png']);
Background18.SetBottomUrl(['images/generic/DN1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/DN1.png']);
Background18.SetFrontUrl(['images/generic/FR1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/FR1.png']);
Background18.SetLeftUrl(['images/generic/LF1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/LF1.png']);
Background18.SetRightUrl(['images/generic/RT1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/RT1.png']);
Background18.SetTopUrl(['images/generic/UP1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/UP1.png']);
Group15.FdChildren.Add(Background18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.X3DName := 'Camera001';
Viewpoint19.Description := 'Viewpoint is like camera, prepositioned in locations (and directions) of interest. In this example the camera is the "ears of the user". So, if the trackCurrentView field from ListenerPointSource is TRUE then position and orientation matches the users current view';
Viewpoint19.Orientation := Vector4(1, 0, 0, -0.523599);
Viewpoint19.Position := Vector3(0, 2000, 3500);
Group15.FdChildren.Add(Viewpoint19);
TimeSensor20 := TTimeSensorNode.Create;
TimeSensor20.X3DName := 'TIMER';
TimeSensor20.CycleInterval := 33.333332;
end;

procedure InitSpatialAudioCameraAnimationPart1;
begin
TimeSensor20.Loop := True;
Group15.FdChildren.Add(TimeSensor20);
PositionInterpolator21 := TPositionInterpolatorNode.Create;
PositionInterpolator21.X3DName := 'Camera001_POS_INTERP';
PositionInterpolator21.SetKey([0, 0.25, 0.5, 0.75, 1]);
PositionInterpolator21.SetKeyValue([Vector3(0, 2000, 3500), Vector3(0, 2000, 0), Vector3(0, 2000, -3500), Vector3(0, 2000, 0), Vector3(0, 2000, 3500)]);
Group15.FdChildren.Add(PositionInterpolator21);
OrientationInterpolator22 := TOrientationInterpolatorNode.Create;
OrientationInterpolator22.X3DName := 'Camera001_ROT_INTERP';
OrientationInterpolator22.SetKey([0, 0.25, 0.5, 0.75, 1]);
OrientationInterpolator22.SetKeyValue([Vector4(1, 0, 0, -0.523599), Vector4(0.99999, 0.003554, 0.002727, -1.309007), Vector4(0, -0.965926, -0.258819, -3.141593), Vector4(0.002282, -0.793351, -0.60876, -3.135645), Vector4(1, -0.000001, 0, -0.523599)]);
Group15.FdChildren.Add(OrientationInterpolator22);
{ ROUTE TIMER.fraction_changed TO Camera001_POS_INTERP.set_fraction }
SafeAddRoute(Group15, TimeSensor20.AnyEvent('fraction_changed', False), PositionInterpolator21.EventSet_fraction);
{ ROUTE Camera001_POS_INTERP.value_changed TO Camera001.set_position }
SafeAddRoute(Group15, PositionInterpolator21.AnyEvent('value_changed', False), Viewpoint19.AnyEvent('set_position', False));
{ ROUTE TIMER.fraction_changed TO Camera001_ROT_INTERP.set_fraction }
SafeAddRoute(Group15, TimeSensor20.AnyEvent('fraction_changed', False), OrientationInterpolator22.EventSet_fraction);
{ ROUTE Camera001_ROT_INTERP.value_changed TO Camera001.set_orientation }
SafeAddRoute(Group15, OrientationInterpolator22.AnyEvent('value_changed', False), Viewpoint19.AnyEvent('set_orientation', False));
Transform27 := TTransformNode.Create;
Transform27.X3DName := 'Floor';
Transform27.Translation := Vector3(1.241, 0, 0.358);
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
Appearance29.X3DName := 'WireColor';
Material30 := TMaterialNode.Create;
Material30.DiffuseColor := Vector3(0.122, 0.114, 0.125);
Appearance29.Material := Material30;
Shape28.Appearance := Appearance29;
Box31 := TBoxNode.Create;
Box31.Size := Vector3(2000, 1, 2000);
Shape28.Geometry := Box31;
Transform27.FdChildren.Add(Shape28);
Group15.FdChildren.Add(Transform27);
Transform32 := TTransformNode.Create;
Transform32.X3DName := 'TransformAudio1';
Transform32.Translation := Vector3(-933.123474, 0, -926.253235);
Shape33 := TShapeNode.Create;
Appearance34 := TAppearanceNode.Create;
end;

procedure InitSpatialAudioCameraAnimationPart2;
begin
Appearance34.X3DName := 'WireColor_1';
Material35 := TMaterialNode.Create;
Material35.DiffuseColor := Vector3(0.690196, 0.101961, 0.101961);
Appearance34.Material := Material35;
Shape33.Appearance := Appearance34;
Sphere36 := TSphereNode.Create;
Sphere36.Radius := 100;
Shape33.Geometry := Sphere36;
Transform32.FdChildren.Add(Shape33);
Billboard37 := TBillboardNode.Create;
Transform38 := TTransformNode.Create;
Transform38.X3DName := 'violin';
Transform38.Rotation := Vector4(1, 0, 0, -0.5);
Transform38.Scale := Vector3(100, 100, 100);
Transform38.Translation := Vector3(0, 100, 0);
Shape39 := TShapeNode.Create;
Appearance40 := TAppearanceNode.Create;
Material41 := TMaterialNode.Create;
Material41.AmbientIntensity := 0.0933;
Material41.DiffuseColor := Vector3(1, 1, 1);
Material41.Shininess := 0.51;
Material41.SpecularColor := Vector3(0.46, 0.46, 0.46);
Appearance40.Material := Material41;
Shape39.Appearance := Appearance40;
Text42 := TTextNode.Create;
Text42.SetText(['Violin']);
FontStyle43 := TFontStyleNode.Create;
FontStyle43.X3DName := 'ModelFontStyle';
FontStyle43.Family := ffSans;
FontStyle43.Style := fsBold;
Text42.FontStyle := FontStyle43;
Shape39.Geometry := Text42;
Transform38.FdChildren.Add(Shape39);
Billboard37.FdChildren.Add(Transform38);
Transform32.FdChildren.Add(Billboard37);
Group15.FdChildren.Add(Transform32);
Transform44 := TTransformNode.Create;
Transform44.X3DName := 'TransformAudio2';
Transform44.Translation := Vector3(933.475586, 0, 924.423218);
Shape45 := TShapeNode.Create;
end;

procedure InitSpatialAudioCameraAnimationPart3;
begin
Appearance46 := TAppearanceNode.Create;
Appearance46.X3DName := 'WireColor_2';
Material47 := TMaterialNode.Create;
Material47.DiffuseColor := Vector3(0.105882, 0.694118, 0.580392);
Appearance46.Material := Material47;
Shape45.Appearance := Appearance46;
Sphere48 := TSphereNode.Create;
Sphere48.Radius := 100;
Shape45.Geometry := Sphere48;
Transform44.FdChildren.Add(Shape45);
Billboard49 := TBillboardNode.Create;
Transform50 := TTransformNode.Create;
Transform50.X3DName := 'saxophone';
Transform50.Rotation := Vector4(1, 0, 0, -0.5);
Transform50.Scale := Vector3(100, 100, 100);
Transform50.Translation := Vector3(0, 100, 0);
Shape51 := TShapeNode.Create;
Appearance52 := TAppearanceNode.Create;
Material53 := TMaterialNode.Create;
Material53.AmbientIntensity := 0.0933;
Material53.DiffuseColor := Vector3(1, 1, 1);
Material53.Shininess := 0.51;
Material53.SpecularColor := Vector3(0.46, 0.46, 0.46);
Appearance52.Material := Material53;
Shape51.Appearance := Appearance52;
Text54 := TTextNode.Create;
Text54.SetText(['Saxophone']);
Text54.FontStyle := FontStyle43;
Shape51.Geometry := Text54;
Transform50.FdChildren.Add(Shape51);
Billboard49.FdChildren.Add(Transform50);
Transform44.FdChildren.Add(Billboard49);
Group15.FdChildren.Add(Transform44);
ListenerPointSource56 := TListenerPointSourceNode.Create;
ListenerPointSource56.TrackCurrentView := True;
Group15.FdChildren.Add(ListenerPointSource56);
StreamAudioDestination57 := TStreamAudioDestinationNode.Create;
SpatialSound58 := TSpatialSoundNode.Create;
SpatialSound58.X3DName := 'Audio1';
Gain59 := TGainNode.Create;
end;

procedure InitSpatialAudioCameraAnimationPart4;
begin
AudioClip60 := TAudioClipNode.Create;
AudioClip60.Description := 'Violin';
AudioClip60.Enabled := False;
AudioClip60.SetUrl(['sound/violin.ogg', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/sound/violin.ogg', 'sound/violin.mp3', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/sound/violin.mp3', 'sound/violin.wav', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/sound/violin.wav']);
Gain59.FdChildren.Add(AudioClip60);
SpatialSound58.FdChildren.Add(Gain59);
StreamAudioDestination57.FdChildren.Add(SpatialSound58);
SpatialSound61 := TSpatialSoundNode.Create;
SpatialSound61.X3DName := 'Audio2';
Gain62 := TGainNode.Create;
AudioClip63 := TAudioClipNode.Create;
AudioClip63.Description := 'Saxophone';
AudioClip63.Loop := True;
AudioClip63.SetUrl(['sound/saxophone.mp3', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/sound/saxophone.mp3']);
Gain62.FdChildren.Add(AudioClip63);
SpatialSound61.FdChildren.Add(Gain62);
StreamAudioDestination57.FdChildren.Add(SpatialSound61);
Group15.FdChildren.Add(StreamAudioDestination57);
X3D0.AddChildren([Group15]);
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
