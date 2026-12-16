unit ObliqueStrategies;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateObliqueStrategies: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group26: TGroupNode;
  NavigationInfo27: TNavigationInfoNode;
  Background28: TBackgroundNode;
  Transform29: TTransformNode;
  TouchSensor30: TTouchSensorNode;
  Shape31: TShapeNode;
  Appearance32: TAppearanceNode;
  Material33: TMaterialNode;
  Text34: TTextNode;
  FontStyle35: TFontStyleNode;
  Transform36: TTransformNode;
  Shape37: TShapeNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  IndexedFaceSet40: TIndexedFaceSetNode;
  Coordinate41: TCoordinateNode;
  Script42: TScriptNode;
  FieldVal43: TSFInt32;
  FieldVal44: TX3DEvent;
  FieldVal45: TX3DEvent;
  FieldVal46: TX3DEvent;
  FieldVal47: TX3DEvent;
  FieldVal48: TX3DEvent;
  FieldVal49: TX3DEvent;
  FieldVal50: TSFBool;
  Transform51: TTransformNode;
  Shape52: TShapeNode;
  Appearance53: TAppearanceNode;
  Material54: TMaterialNode;
  Text55: TTextNode;
  FontStyle56: TFontStyleNode;
  Sound57: TSoundNode;
  AudioClip58: TAudioClipNode;
  Transform59: TTransformNode;
  TouchSensor60: TTouchSensorNode;
  Shape61: TShapeNode;
  Appearance62: TAppearanceNode;
  Material63: TMaterialNode;
  Text64: TTextNode;
  Transform66: TTransformNode;
  Shape67: TShapeNode;
  Appearance68: TAppearanceNode;
  Material69: TMaterialNode;
  IndexedFaceSet70: TIndexedFaceSetNode;
  Coordinate71: TCoordinateNode;
  Transform72: TTransformNode;
  TouchSensor73: TTouchSensorNode;
  Shape74: TShapeNode;
  Text76: TTextNode;
  Transform78: TTransformNode;
  Transform80: TTransformNode;
  Shape82: TShapeNode;
  Text84: TTextNode;
  Transform86: TTransformNode;
  Transform88: TTransformNode;
  Anchor89: TAnchorNode;
  Shape90: TShapeNode;
  Text92: TTextNode;
  Transform94: TTransformNode;

procedure InitObliqueStrategiesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ObliqueStrategies.x3d';
X3D0.Meta['description'] := 'Text scripting and animation example using Oblique Strategies card set by Brian Eno.';
X3D0.Meta['creator'] := 'Don Brutzman, John Kelly, Ben Cheng';
X3D0.Meta['created'] := '3 November 2013';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:05:37 GMT';
X3D0.Meta['reference'] := 'oblique.html';
X3D0.Meta['reference'] := 'ObliqueStrategies.txt';
X3D0.Meta['reference'] := 'ObliqueStrategiesScript.js';
X3D0.Meta['reference'] := 'http://music.hyperreal.org/artists/brian_eno/oblique/oblique.html';
X3D0.Meta['reference'] := 'http://www.eno-web.co.uk/obliques.html';
X3D0.Meta['reference'] := 'http://gothpunk.com/haiku-intro.html';
X3D0.Meta['reference'] := 'http://www.rtqe.net/ObliqueStrategies/OSintro.html';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Oblique_Strategies';
X3D0.Meta['subject'] := 'Brian Eno, Oblique Strategies';
X3D0.Meta['Image'] := 'images/ObliqueStrategiesEntryScreen.png';
X3D0.Meta['audio'] := 'http://translate.google.com/translate_tts?tl=en&q=hello%20X3D';
X3D0.Meta['audio'] := 'translate_tts_HelloX3D.mp3';
X3D0.Meta['audio'] := 'translate_tts_HelloX3D.wav';
X3D0.Meta['TODO'] := 'multiliingual translation parameter';
X3D0.Meta['reference'] := 'http://stackoverflow.com/questions/9163988/download-mp3-from-google-translate-text-to-speech';
X3D0.Meta['reference'] := 'http://www.greenbot.com/article/2105862/how-to-get-started-with-google-text-to-speech.html';
X3D0.Meta['warning'] := 'under development, scene Sound/AudioClip triggering (or retrieved file format) not working';
X3D0.Meta['warning'] := 'BSContact error: Script node TextScript: parse error: line 15 " var strategy = [];';
X3D0.Meta['identifier'] := 'http://X3dGraphics.com/examples/X3dForAdvancedModeling/Inspiration/ObliqueStrategies.x3d';
Group26 := TGroupNode.Create;
NavigationInfo27 := TNavigationInfoNode.Create;
Group26.FdChildren.Add(NavigationInfo27);
Background28 := TBackgroundNode.Create;
Background28.SetSkyColor([Vector3(0.419608, 0.427451, 1)]);
Group26.FdChildren.Add(Background28);
Transform29 := TTransformNode.Create;
Transform29.Translation := Vector3(0, 1, 0);
Transform29.Scale := Vector3(0.4, 0.4, 0.4);
TouchSensor30 := TTouchSensorNode.Create;
TouchSensor30.X3DName := 'RandomTextClickedSensor';
TouchSensor30.Description := 'Select to see a new strategy';
end;

procedure InitObliqueStrategiesPart1;
begin
Transform29.FdChildren.Add(TouchSensor30);
Shape31 := TShapeNode.Create;
Appearance32 := TAppearanceNode.Create;
Material33 := TMaterialNode.Create;
Material33.DiffuseColor := Vector3(1, 1, 1);
Appearance32.Material := Material33;
Shape31.Appearance := Appearance32;
Text34 := TTextNode.Create;
Text34.SetText(['Oblique Strategies', '(Over One Hundred Worthwhile Dilemmas)', 'by Brian Eno and Peter Schmidt']);
FontStyle35 := TFontStyleNode.Create;
FontStyle35.X3DName := 'MessageFont';
FontStyle35.Family := ffSans;
FontStyle35.Style := fsBold;
FontStyle35.Justify := fjMiddle;
FontStyle35.JustifyMinor := fjMiddle;
Text34.FontStyle := FontStyle35;
Shape31.Geometry := Text34;
Transform29.FdChildren.Add(Shape31);
Transform36 := TTransformNode.Create;
Transform36.Scale := Vector3(10, 3, 1);
Shape37 := TShapeNode.Create;
Shape37.X3DName := 'HeadlineClickSurface';
Appearance38 := TAppearanceNode.Create;
Material39 := TMaterialNode.Create;
Material39.AmbientIntensity := 0.245763;
Material39.DiffuseColor := Vector3(0.34773, 0.090909, 0.005289);
Material39.SpecularColor := Vector3(0.336735, 0.051091, 0.051091);
Material39.Shininess := 0.07;
Material39.Transparency := 0.8;
Appearance38.Material := Material39;
Shape37.Appearance := Appearance38;
IndexedFaceSet40 := TIndexedFaceSetNode.Create;
IndexedFaceSet40.Solid := False;
IndexedFaceSet40.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate41 := TCoordinateNode.Create;
Coordinate41.SetPoint([Vector3(1, 1, 0), Vector3(1, -1, 0), Vector3(-1, -1, 0), Vector3(-1, 1, 0)]);
IndexedFaceSet40.Coord := Coordinate41;
Shape37.Geometry := IndexedFaceSet40;
Transform36.FdChildren.Add(Shape37);
Transform29.FdChildren.Add(Transform36);
end;

procedure InitObliqueStrategiesPart2;
begin
Group26.FdChildren.Add(Transform29);
Script42 := TScriptNode.Create;
Script42.X3DName := 'TextScript';
Script42.SetUrl(['./ObliqueStrategiesScript.js']);
FieldVal43 := TSFInt32.CreateUndefined(Script42, False, 'index');
Script42.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TMFString.CreateEvent(Script42, 'string_changed', False);
Script42.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TMFString.CreateEvent(Script42, 'textToSpeechUrl', False);
Script42.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFTime.CreateEvent(Script42, 'newCardTime', False);
Script42.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFBool.CreateEvent(Script42, 'selectPreviousCard', True);
Script42.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFBool.CreateEvent(Script42, 'selectNextCard', True);
Script42.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFBool.CreateEvent(Script42, 'selectRandomCard', True);
Script42.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFBool.Create(Script42, False, 'traceEnabled', True);
Script42.AddCustomFieldOrEvent(FieldVal50);
Group26.FdChildren.Add(Script42);
Transform51 := TTransformNode.Create;
Transform51.X3DName := 'CardTransform';
Transform51.Translation := Vector3(0, -1.5, 0);
Transform51.Scale := Vector3(0.4, 0.4, 0.4);
Shape52 := TShapeNode.Create;
Appearance53 := TAppearanceNode.Create;
Material54 := TMaterialNode.Create;
Material54.DiffuseColor := Vector3(1, 1, 1);
Appearance53.Material := Material54;
Shape52.Appearance := Appearance53;
Text55 := TTextNode.Create;
Text55.X3DName := 'CardText';
FontStyle56 := TFontStyleNode.Create;
FontStyle56.Family := ffSans;
FontStyle56.Style := fsBold;
FontStyle56.Justify := fjMiddle;
FontStyle56.JustifyMinor := fjMiddle;
Text55.FontStyle := FontStyle56;
Shape52.Geometry := Text55;
end;

procedure InitObliqueStrategiesPart3;
begin
Transform51.FdChildren.Add(Shape52);
Sound57 := TSoundNode.Create;
Sound57.X3DName := 'CardSoundSpatialization';
Sound57.MinBack := 20;
Sound57.MinFront := 20;
Sound57.MaxBack := 100;
Sound57.MaxFront := 100;
AudioClip58 := TAudioClipNode.Create;
AudioClip58.X3DName := 'TextToSpeechAudioClip';
AudioClip58.Description := 'sends strategy text google translate';
AudioClip58.SetUrl(['http://translate.google.com/translate_tts?tl=en&q=Feed%20the%20recording%20back%20out%20of%20the%20medium', 'translate_tts_mp3FileFormatNotSupported.wav']);
Sound57.Source := AudioClip58;
Transform51.FdChildren.Add(Sound57);
Group26.FdChildren.Add(Transform51);
Transform59 := TTransformNode.Create;
Transform59.Translation := Vector3(-3.2, 2.5, 0);
Transform59.Scale := Vector3(0.4, 0.4, 0.4);
TouchSensor60 := TTouchSensorNode.Create;
TouchSensor60.X3DName := 'PreviousTextClickedSensor';
TouchSensor60.Description := 'Select to see previous strategy';
Transform59.FdChildren.Add(TouchSensor60);
Shape61 := TShapeNode.Create;
Appearance62 := TAppearanceNode.Create;
Appearance62.X3DName := 'InterfaceAppearance';
Material63 := TMaterialNode.Create;
Material63.DiffuseColor := Vector3(1, 0, 0.6);
Appearance62.Material := Material63;
Shape61.Appearance := Appearance62;
Text64 := TTextNode.Create;
Text64.SetText(['previous']);
Text64.FontStyle := FontStyle35;
Shape61.Geometry := Text64;
Transform59.FdChildren.Add(Shape61);
Transform66 := TTransformNode.Create;
Transform66.Scale := Vector3(2, 0.6, 1);
Shape67 := TShapeNode.Create;
Shape67.X3DName := 'TransparentClickSurface';
Appearance68 := TAppearanceNode.Create;
Material69 := TMaterialNode.Create;
Material69.Transparency := 1;
end;

procedure InitObliqueStrategiesPart4;
begin
Appearance68.Material := Material69;
Shape67.Appearance := Appearance68;
IndexedFaceSet70 := TIndexedFaceSetNode.Create;
IndexedFaceSet70.Solid := False;
IndexedFaceSet70.SetCoordIndex([0, 1, 2, 3, -1]);
Coordinate71 := TCoordinateNode.Create;
Coordinate71.SetPoint([Vector3(1, 1, 0), Vector3(1, -1, 0), Vector3(-1, -1, 0), Vector3(-1, 1, 0)]);
IndexedFaceSet70.Coord := Coordinate71;
Shape67.Geometry := IndexedFaceSet70;
Transform66.FdChildren.Add(Shape67);
Transform59.FdChildren.Add(Transform66);
Group26.FdChildren.Add(Transform59);
Transform72 := TTransformNode.Create;
Transform72.Translation := Vector3(3.5, 2.5, 0);
Transform72.Scale := Vector3(0.4, 0.4, 0.4);
TouchSensor73 := TTouchSensorNode.Create;
TouchSensor73.X3DName := 'NextTextClickedSensor';
TouchSensor73.Description := 'Select to see next strategy';
Transform72.FdChildren.Add(TouchSensor73);
Shape74 := TShapeNode.Create;
Shape74.Appearance := Appearance62;
Text76 := TTextNode.Create;
Text76.SetText(['next']);
Text76.FontStyle := FontStyle35;
Shape74.Geometry := Text76;
Transform72.FdChildren.Add(Shape74);
Transform78 := TTransformNode.Create;
Transform78.Scale := Vector3(1.2, 0.6, 1);
Transform78.FdChildren.Add(Shape67);
Transform72.FdChildren.Add(Transform78);
Group26.FdChildren.Add(Transform72);
Transform80 := TTransformNode.Create;
Transform80.Translation := Vector3(-3.3, -0.5, 0);
Transform80.Scale := Vector3(0.4, 0.4, 0.4);
Transform80.FdChildren.Add(TouchSensor30);
Shape82 := TShapeNode.Create;
Shape82.Appearance := Appearance62;
Text84 := TTextNode.Create;
Text84.SetText(['random']);
Text84.FontStyle := FontStyle35;
end;

procedure InitObliqueStrategiesPart5;
begin
Shape82.Geometry := Text84;
Transform80.FdChildren.Add(Shape82);
Transform86 := TTransformNode.Create;
Transform86.Scale := Vector3(1.8, 0.6, 1);
Transform86.FdChildren.Add(Shape67);
Transform80.FdChildren.Add(Transform86);
Group26.FdChildren.Add(Transform80);
Transform88 := TTransformNode.Create;
Transform88.Translation := Vector3(3.3, -0.5, 0);
Transform88.Scale := Vector3(0.4, 0.4, 0.4);
Anchor89 := TAnchorNode.Create;
Anchor89.X3DName := 'TextToSpeechAnchor';
Anchor89.Description := 'text to speech in browser';
Anchor89.SetUrl(['http://translate.google.com/translate_tts?tl=en&q=Overtly%20resist%20change']);
Anchor89.SetParameter(['target=_blank']);
Shape90 := TShapeNode.Create;
Shape90.Appearance := Appearance62;
Text92 := TTextNode.Create;
Text92.SetText(['speech']);
Text92.FontStyle := FontStyle35;
Shape90.Geometry := Text92;
Anchor89.FdChildren.Add(Shape90);
Transform94 := TTransformNode.Create;
Transform94.Scale := Vector3(1.8, 0.6, 1);
Transform94.FdChildren.Add(Shape67);
Anchor89.FdChildren.Add(Transform94);
Transform88.FdChildren.Add(Anchor89);
Group26.FdChildren.Add(Transform88);
{ ROUTE TextScript.string_changed TO CardText.set_string }
Group26.AddRoute(FieldVal44, Text55.FdString.EventIn);
{ ROUTE TextScript.textToSpeechUrl TO TextToSpeechAudioClip.set_url }
Group26.AddRoute(FieldVal45, AudioClip58.FdUrl.EventIn);
{ ROUTE TextScript.newCardTime TO TextToSpeechAudioClip.set_startTime }
Group26.AddRoute(FieldVal46, AudioClip58.FdStartTime.EventIn);
{ ROUTE PreviousTextClickedSensor.isActive TO TextScript.selectPreviousCard }
Group26.AddRoute(TouchSensor60.EventIsActive, FieldVal47);
{ ROUTE NextTextClickedSensor.isActive TO TextScript.selectNextCard }
Group26.AddRoute(TouchSensor73.EventIsActive, FieldVal48);
{ ROUTE RandomTextClickedSensor.isActive TO TextScript.selectRandomCard }
Group26.AddRoute(TouchSensor30.EventIsActive, FieldVal49);
end;

procedure InitObliqueStrategiesPart6;
begin
{ ROUTE TextScript.textToSpeechUrl TO TextToSpeechAnchor.set_url }
Group26.AddRoute(FieldVal45, Anchor89.FdUrl.EventIn);
X3D0.AddChildren([Group26]);
end;

function CreateObliqueStrategies: TX3DRootNode;
begin
  InitObliqueStrategiesPart0;
  InitObliqueStrategiesPart1;
  InitObliqueStrategiesPart2;
  InitObliqueStrategiesPart3;
  InitObliqueStrategiesPart4;
  InitObliqueStrategiesPart5;
  InitObliqueStrategiesPart6;
  Result := X3D0;
end;

begin
end.
