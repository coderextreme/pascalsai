unit ObliqueStrategies;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateObliqueStrategies: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group28: TGroupNode;
  NavigationInfo29: TNavigationInfoNode;
  Background30: TBackgroundNode;
  Transform31: TTransformNode;
  TouchSensor32: TTouchSensorNode;
  Shape33: TShapeNode;
  Text34: TTextNode;
  FontStyle35: TFontStyleNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  Transform38: TTransformNode;
  Shape39: TShapeNode;
  IndexedFaceSet40: TIndexedFaceSetNode;
  Coordinate41: TCoordinateNode;
  Appearance42: TAppearanceNode;
  Material43: TMaterialNode;
  Script44: TScriptNode;
  FieldVal45: TSFInt32;
  FieldVal46: TX3DEvent;
  FieldVal47: TX3DEvent;
  FieldVal48: TX3DEvent;
  FieldVal49: TX3DEvent;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TSFBool;
  Transform53: TTransformNode;
  Shape54: TShapeNode;
  Text55: TTextNode;
  FontStyle56: TFontStyleNode;
  Appearance57: TAppearanceNode;
  Material58: TMaterialNode;
  Sound60: TSoundNode;
  AudioClip61: TAudioClipNode;
  Transform64: TTransformNode;
  TouchSensor65: TTouchSensorNode;
  Shape67: TShapeNode;
  Text68: TTextNode;
  Appearance70: TAppearanceNode;
  Material71: TMaterialNode;
  Transform72: TTransformNode;
  Shape73: TShapeNode;
  IndexedFaceSet74: TIndexedFaceSetNode;
  Coordinate75: TCoordinateNode;
  Appearance76: TAppearanceNode;
  Material77: TMaterialNode;
  Transform78: TTransformNode;
  TouchSensor79: TTouchSensorNode;
  Shape81: TShapeNode;
  Text82: TTextNode;
  Transform85: TTransformNode;
  Transform87: TTransformNode;
  Shape90: TShapeNode;
  Text91: TTextNode;
  Transform94: TTransformNode;
  Transform96: TTransformNode;
  Anchor97: TAnchorNode;
  Shape99: TShapeNode;
  Text100: TTextNode;
  Transform103: TTransformNode;

procedure InitObliqueStrategiesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
X3D0.Meta['title'] := 'ObliqueStrategies.x3d';
X3D0.Meta['description'] := 'Text scripting and animation example using Oblique Strategies card set by Brian Eno.';
X3D0.Meta['creator'] := 'Don Brutzman, John Kelly, Ben Cheng';
X3D0.Meta['created'] := '3 November 2013';
X3D0.Meta['modified'] := '18 October 2015';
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
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group28 := TGroupNode.Create;
NavigationInfo29 := TNavigationInfoNode.Create;
Group28.FdChildren.Add(NavigationInfo29);
Background30 := TBackgroundNode.Create;
Background30.SetSkyColor([Vector3(0.419608, 0.427451, 1)]);
Group28.FdChildren.Add(Background30);
Transform31 := TTransformNode.Create;
Transform31.Scale := Vector3(0.4, 0.4, 0.4);
Transform31.Translation := Vector3(0, 1, 0);
TouchSensor32 := TTouchSensorNode.Create;
end;

procedure InitObliqueStrategiesPart1;
begin
TouchSensor32.X3DName := 'RandomTextClickedSensor';
TouchSensor32.Description := 'Select to see a new strategy';
Transform31.FdChildren.Add(TouchSensor32);
Shape33 := TShapeNode.Create;
Text34 := TTextNode.Create;
Text34.SetText(['Oblique Strategies', '(Over One Hundred Worthwhile Dilemmas)', 'by Brian Eno and Peter Schmidt']);
FontStyle35 := TFontStyleNode.Create;
FontStyle35.X3DName := 'MessageFont';
FontStyle35.Family := ffSans;
FontStyle35.Justify := fjMiddle;
FontStyle35.JustifyMinor := fjMiddle;
FontStyle35.Style := fsBold;
Text34.FontStyle := FontStyle35;
Shape33.Geometry := Text34;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(1, 1, 1);
Appearance36.Material := Material37;
Shape33.Appearance := Appearance36;
Transform31.FdChildren.Add(Shape33);
Transform38 := TTransformNode.Create;
Transform38.Scale := Vector3(10, 3, 1);
Shape39 := TShapeNode.Create;
Shape39.X3DName := 'HeadlineClickSurface';
IndexedFaceSet40 := TIndexedFaceSetNode.Create;
IndexedFaceSet40.SetCoordIndex([0, 1, 2, 3, -1]);
IndexedFaceSet40.Solid := False;
Coordinate41 := TCoordinateNode.Create;
Coordinate41.SetPoint([Vector3(1, 1, 0), Vector3(1, -1, 0), Vector3(-1, -1, 0), Vector3(-1, 1, 0)]);
IndexedFaceSet40.Coord := Coordinate41;
Shape39.Geometry := IndexedFaceSet40;
Appearance42 := TAppearanceNode.Create;
Material43 := TMaterialNode.Create;
Material43.AmbientIntensity := 0.245763;
Material43.DiffuseColor := Vector3(0.34773, 0.090909, 0.005289);
Material43.Shininess := 0.07;
Material43.SpecularColor := Vector3(0.336735, 0.051091, 0.051091);
Material43.Transparency := 0.8;
Appearance42.Material := Material43;
Shape39.Appearance := Appearance42;
end;

procedure InitObliqueStrategiesPart2;
begin
Transform38.FdChildren.Add(Shape39);
Transform31.FdChildren.Add(Transform38);
Group28.FdChildren.Add(Transform31);
Script44 := TScriptNode.Create;
Script44.X3DName := 'TextScript';
Script44.SetUrl(['./ObliqueStrategiesScript.js']);
{ initialize() method includes unit test to printAllStrategies() to console }
{ TODO insert field definitions here (index string_changed previous next random) and then animate! }
FieldVal45 := TSFInt32.Create(Script44, False, 'index', 0);
Script44.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TMFString.CreateEvent(Script44, 'string_changed', False);
Script44.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TMFString.CreateEvent(Script44, 'textToSpeechUrl', False);
Script44.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFTime.CreateEvent(Script44, 'newCardTime', False);
Script44.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFBool.CreateEvent(Script44, 'selectPreviousCard', True);
Script44.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFBool.CreateEvent(Script44, 'selectNextCard', True);
Script44.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFBool.CreateEvent(Script44, 'selectRandomCard', True);
Script44.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFBool.Create(Script44, False, 'traceEnabled', True);
Script44.AddCustomFieldOrEvent(FieldVal52);
Group28.FdChildren.Add(Script44);
Transform53 := TTransformNode.Create;
Transform53.X3DName := 'CardTransform';
Transform53.Scale := Vector3(0.4, 0.4, 0.4);
Transform53.Translation := Vector3(0, -1.5, 0);
Shape54 := TShapeNode.Create;
Text55 := TTextNode.Create;
Text55.X3DName := 'CardText';
FontStyle56 := TFontStyleNode.Create;
FontStyle56.Family := ffSans;
FontStyle56.Justify := fjMiddle;
FontStyle56.JustifyMinor := fjMiddle;
FontStyle56.Style := fsBold;
Text55.FontStyle := FontStyle56;
Shape54.Geometry := Text55;
Appearance57 := TAppearanceNode.Create;
end;

procedure InitObliqueStrategiesPart3;
begin
Material58 := TMaterialNode.Create;
Material58.DiffuseColor := Vector3(1, 1, 1);
Appearance57.Material := Material58;
Shape54.Appearance := Appearance57;
Transform53.FdChildren.Add(Shape54);
{ ROUTE TextScript.string_changed TO CardText.string }
Transform53.AddRoute(FieldVal46, Text55.FdString.EventIn);
Sound60 := TSoundNode.Create;
Sound60.X3DName := 'CardSoundSpatialization';
Sound60.MaxBack := 100;
Sound60.MaxFront := 100;
Sound60.MinBack := 20;
Sound60.MinFront := 20;
{ Make sure the sound source AudioClip is audible at the user location }
{ Not all X3D players seem to use the .mp3 }
{ &#38; is ampersand character, avoids escaping problems and inconsistencies in browsers and X3D players }
{ %20 is space character used in uri/url encoding }
AudioClip61 := TAudioClipNode.Create;
AudioClip61.X3DName := 'TextToSpeechAudioClip';
AudioClip61.Description := 'sends strategy text google translate';
AudioClip61.SetUrl(['http://translate.google.com/translate_tts?tl=en&q=Feed%20the%20recording%20back%20out%20of%20the%20medium', 'translate_tts_mp3FileFormatNotSupported.wav']);
Sound60.Source := AudioClip61;
Transform53.FdChildren.Add(Sound60);
{ ROUTE TextScript.textToSpeechUrl TO TextToSpeechAudioClip.url }
Transform53.AddRoute(FieldVal47, AudioClip61.FdUrl.EventIn);
{ ROUTE TextScript.newCardTime TO TextToSpeechAudioClip.startTime }
Transform53.AddRoute(FieldVal48, AudioClip61.FdStartTime.EventIn);
Group28.FdChildren.Add(Transform53);
Transform64 := TTransformNode.Create;
Transform64.Scale := Vector3(0.4, 0.4, 0.4);
Transform64.Translation := Vector3(-3.2, 2.5, 0);
TouchSensor65 := TTouchSensorNode.Create;
TouchSensor65.X3DName := 'PreviousTextClickedSensor';
TouchSensor65.Description := 'Select to see previous strategy';
Transform64.FdChildren.Add(TouchSensor65);
{ ROUTE PreviousTextClickedSensor.isActive TO TextScript.selectPreviousCard }
Transform64.AddRoute(TouchSensor65.EventIsActive, FieldVal49);
Shape67 := TShapeNode.Create;
Text68 := TTextNode.Create;
Text68.SetText(['previous']);
end;

procedure InitObliqueStrategiesPart4;
begin
Text68.FontStyle := FontStyle35;
Shape67.Geometry := Text68;
Appearance70 := TAppearanceNode.Create;
Appearance70.X3DName := 'InterfaceAppearance';
Material71 := TMaterialNode.Create;
Material71.DiffuseColor := Vector3(1, 0, 0.6);
Appearance70.Material := Material71;
Shape67.Appearance := Appearance70;
Transform64.FdChildren.Add(Shape67);
Transform72 := TTransformNode.Create;
Transform72.Scale := Vector3(2, 0.6, 1);
Shape73 := TShapeNode.Create;
Shape73.X3DName := 'TransparentClickSurface';
{ support Selectable Text with a scalable IFS }
IndexedFaceSet74 := TIndexedFaceSetNode.Create;
IndexedFaceSet74.SetCoordIndex([0, 1, 2, 3, -1]);
IndexedFaceSet74.Solid := False;
Coordinate75 := TCoordinateNode.Create;
Coordinate75.SetPoint([Vector3(1, 1, 0), Vector3(1, -1, 0), Vector3(-1, -1, 0), Vector3(-1, 1, 0)]);
IndexedFaceSet74.Coord := Coordinate75;
Shape73.Geometry := IndexedFaceSet74;
Appearance76 := TAppearanceNode.Create;
Material77 := TMaterialNode.Create;
Material77.Transparency := 1;
Appearance76.Material := Material77;
Shape73.Appearance := Appearance76;
Transform72.FdChildren.Add(Shape73);
Transform64.FdChildren.Add(Transform72);
Group28.FdChildren.Add(Transform64);
Transform78 := TTransformNode.Create;
Transform78.Scale := Vector3(0.4, 0.4, 0.4);
Transform78.Translation := Vector3(3.5, 2.5, 0);
TouchSensor79 := TTouchSensorNode.Create;
TouchSensor79.X3DName := 'NextTextClickedSensor';
TouchSensor79.Description := 'Select to see next strategy';
Transform78.FdChildren.Add(TouchSensor79);
{ ROUTE NextTextClickedSensor.isActive TO TextScript.selectNextCard }
Transform78.AddRoute(TouchSensor79.EventIsActive, FieldVal50);
Shape81 := TShapeNode.Create;
Text82 := TTextNode.Create;
end;

procedure InitObliqueStrategiesPart5;
begin
Text82.SetText(['next']);
Text82.FontStyle := FontStyle35;
Shape81.Geometry := Text82;
Shape81.Appearance := Appearance70;
Transform78.FdChildren.Add(Shape81);
Transform85 := TTransformNode.Create;
Transform85.Scale := Vector3(1.2, 0.6, 1);
Transform85.FdChildren.Add(Shape73);
Transform78.FdChildren.Add(Transform85);
Group28.FdChildren.Add(Transform78);
Transform87 := TTransformNode.Create;
Transform87.Scale := Vector3(0.4, 0.4, 0.4);
Transform87.Translation := Vector3(-3.3, -0.5, 0);
Transform87.FdChildren.Add(TouchSensor32);
{ ROUTE RandomTextClickedSensor.isActive TO TextScript.selectRandomCard }
Transform87.AddRoute(TouchSensor32.EventIsActive, FieldVal51);
Shape90 := TShapeNode.Create;
Text91 := TTextNode.Create;
Text91.SetText(['random']);
Text91.FontStyle := FontStyle35;
Shape90.Geometry := Text91;
Shape90.Appearance := Appearance70;
Transform87.FdChildren.Add(Shape90);
Transform94 := TTransformNode.Create;
Transform94.Scale := Vector3(1.8, 0.6, 1);
Transform94.FdChildren.Add(Shape73);
Transform87.FdChildren.Add(Transform94);
Group28.FdChildren.Add(Transform87);
Transform96 := TTransformNode.Create;
Transform96.Scale := Vector3(0.4, 0.4, 0.4);
Transform96.Translation := Vector3(3.3, -0.5, 0);
Anchor97 := TAnchorNode.Create;
Anchor97.X3DName := 'TextToSpeechAnchor';
Anchor97.Description := 'text to speech in browser';
Anchor97.SetParameter(['target=_blank']);
Anchor97.SetUrl(['http://translate.google.com/translate_tts?tl=en&q=Overtly%20resist%20change']);
{ ROUTE TextScript.textToSpeechUrl TO TextToSpeechAnchor.url }
Anchor97.AddRoute(FieldVal47, Anchor97.FdUrl.EventIn);
Shape99 := TShapeNode.Create;
Text100 := TTextNode.Create;
end;

procedure InitObliqueStrategiesPart6;
begin
Text100.SetText(['speech']);
Text100.FontStyle := FontStyle35;
Shape99.Geometry := Text100;
Shape99.Appearance := Appearance70;
Anchor97.FdChildren.Add(Shape99);
Transform103 := TTransformNode.Create;
Transform103.Scale := Vector3(1.8, 0.6, 1);
Transform103.FdChildren.Add(Shape73);
Anchor97.FdChildren.Add(Transform103);
Transform96.FdChildren.Add(Anchor97);
Group28.FdChildren.Add(Transform96);
X3D0.AddChildren([Group28]);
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
