unit TouchMe;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateTouchMe: TX3DRootNode;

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
  Group9: TGroupNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFVec3f;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TSFVec3f;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TSFString;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TMFString;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TX3DEvent;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TX3DEvent;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TX3DEvent;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TX3DEvent;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFVec2f;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFFloat;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFFloat;
  Group24: TGroupNode;
  Transform25: TTransformNode;
  TouchSensor26: TTouchSensorNode;
  Transform27: TTransformNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  Material30: TMaterialNode;
  Text31: TTextNode;
  FontStyle32: TFontStyleNode;
  Transform33: TTransformNode;
  Switch34: TSwitchNode;
  Shape35: TShapeNode;
  Appearance36: TAppearanceNode;
  Material37: TMaterialNode;
  Rectangle2D38: TRectangle2DNode;
  Shape39: TShapeNode;
  Appearance40: TAppearanceNode;
  Material41: TMaterialNode;
  Rectangle2D42: TRectangle2DNode;
  TimeTrigger43: TTimeTriggerNode;
  TimeTrigger44: TTimeTriggerNode;
  BooleanFilter45: TBooleanFilterNode;
  BooleanFilter46: TBooleanFilterNode;
  BooleanSequencer47: TBooleanSequencerNode;
  IntegerSequencer48: TIntegerSequencerNode;
  IntegerSequencer49: TIntegerSequencerNode;
  Viewpoint58: TViewpointNode;
  ScalarInterpolator59: TScalarInterpolatorNode;
  TimeSensor60: TTimeSensorNode;
  ProtoInstance61: TX3DPrototypeNode;
  ProtoInstance61Inst: TX3DNode;

procedure InitTouchMePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Core'] := 1;
X3D0.Components['Grouping'] := 1;
X3D0.Components['Text'] := 1;
X3D0.Meta['title'] := 'TouchMe.x3d';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/ManyTouchMe.x3d';
X3D0.Meta['description'] := 'A single pressable button';
X3D0.Meta['created'] := '12 December 2026';
Group9 := TGroupNode.Create;
ProtoDeclare10 := CreateEmptyPrototype('MenuItem');
ProtoDeclare10.X3DName := 'MenuItem';
FieldVal12 := TSFVec3f.CreateUndefined(nil, True, 'translation');
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
FieldVal13 := TSFVec3f.CreateUndefined(nil, True, 'textTranslation');
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl13);
FieldVal14 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl14);
FieldVal15 := TMFString.CreateUndefined(nil, True, 'menuItemString');
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl15);
FieldVal16 := TSFTime.CreateEvent(nil, 'startTime', False);
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl16);
FieldVal17 := TSFTime.CreateEvent(nil, 'stopTime', False);
end;

procedure InitTouchMePart1;
begin
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFBool.CreateEvent(nil, 'enabled', False);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFBool.CreateEvent(nil, 'untoggle', True);
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFVec2f.Create(nil, False, 'size', Vector2(40, 3));
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.Create(nil, True, 'fontSize', 2.4);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFFloat.Create(nil, False, 'spacing', 1.2);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl22);
Group24 := TGroupNode.Create;
Transform25 := TTransformNode.Create;
TouchSensor26 := TTouchSensorNode.Create;
TouchSensor26.X3DName := 'StartStopAnimationUnit_Sensor';
TouchSensor26.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Transform25.FdChildren.Add(TouchSensor26);
Transform27 := TTransformNode.Create;
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
Material30 := TMaterialNode.Create;
Material30.DiffuseColor := Vector3(1, 1, 1);
end;

procedure InitTouchMePart2;
begin
Appearance29.Material := Material30;
Shape28.Appearance := Appearance29;
Text31 := TTextNode.Create;
FontStyle32 := TFontStyleNode.Create;
FontStyle32.Justify := fjMiddle;
FontStyle32.JustifyMinor := fjMiddle;
FontStyle32.FieldOrEvent('size', True).IsClauseNamesAdd('fontSize');
FontStyle32.FieldOrEvent('spacing', True).IsClauseNamesAdd('spacing');
Text31.FontStyle := FontStyle32;
Text31.FieldOrEvent('string', True).IsClauseNamesAdd('menuItemString');
Shape28.Geometry := Text31;
Transform27.FdChildren.Add(Shape28);
Transform27.FieldOrEvent('translation', True).IsClauseNamesAdd('textTranslation');
Transform25.FdChildren.Add(Transform27);
Transform33 := TTransformNode.Create;
Transform33.Translation := Vector3(0, 0, -0.02);
Switch34 := TSwitchNode.Create;
Switch34.X3DName := 'itemMaterial';
Switch34.WhichChoice := 0;
Shape35 := TShapeNode.Create;
Appearance36 := TAppearanceNode.Create;
Material37 := TMaterialNode.Create;
Material37.DiffuseColor := Vector3(0, 0, 1);
Appearance36.Material := Material37;
Shape35.Appearance := Appearance36;
Rectangle2D38 := TRectangle2DNode.Create;
Rectangle2D38.FieldOrEvent('size', True).IsClauseNamesAdd('size');
Shape35.Geometry := Rectangle2D38;
Switch34.FdChildren.Add(Shape35);
Shape39 := TShapeNode.Create;
Appearance40 := TAppearanceNode.Create;
Material41 := TMaterialNode.Create;
Material41.DiffuseColor := Vector3(0, 1, 0);
Appearance40.Material := Material41;
Shape39.Appearance := Appearance40;
Rectangle2D42 := TRectangle2DNode.Create;
Rectangle2D42.FieldOrEvent('size', True).IsClauseNamesAdd('size');
Shape39.Geometry := Rectangle2D42;
Switch34.FdChildren.Add(Shape39);
Transform33.FdChildren.Add(Switch34);
end;

procedure InitTouchMePart3;
begin
Transform25.FdChildren.Add(Transform33);
Transform25.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
Group24.FdChildren.Add(Transform25);
TimeTrigger43 := TTimeTriggerNode.Create;
TimeTrigger43.X3DName := 'startTime';
TimeTrigger43.FieldOrEvent('triggerTime', True).IsClauseNamesAdd('startTime');
Group24.FdChildren.Add(TimeTrigger43);
TimeTrigger44 := TTimeTriggerNode.Create;
TimeTrigger44.X3DName := 'stopTime';
TimeTrigger44.FieldOrEvent('triggerTime', True).IsClauseNamesAdd('stopTime');
Group24.FdChildren.Add(TimeTrigger44);
BooleanFilter45 := TBooleanFilterNode.Create;
BooleanFilter45.X3DName := 'veryTrue';
BooleanFilter45.FieldOrEvent('inputTrue', True).IsClauseNamesAdd('enabled');
Group24.FdChildren.Add(BooleanFilter45);
BooleanFilter46 := TBooleanFilterNode.Create;
BooleanFilter46.X3DName := 'veryFalse';
Group24.FdChildren.Add(BooleanFilter46);
BooleanSequencer47 := TBooleanSequencerNode.Create;
BooleanSequencer47.X3DName := 'clickBetweenStates';
BooleanSequencer47.SetKey([0, 1]);
BooleanSequencer47.SetKeyValue([True, False]);
Group24.FdChildren.Add(BooleanSequencer47);
IntegerSequencer48 := TIntegerSequencerNode.Create;
IntegerSequencer48.X3DName := 'toggler';
IntegerSequencer48.SetKey([0, 1]);
IntegerSequencer48.SetKeyValue([1, 0]);
Group24.FdChildren.Add(IntegerSequencer48);
IntegerSequencer49 := TIntegerSequencerNode.Create;
IntegerSequencer49.X3DName := 'untoggler';
IntegerSequencer49.SetKey([0, 1]);
IntegerSequencer49.SetKeyValue([0, 0]);
IntegerSequencer49.FieldOrEvent('next', True).IsClauseNamesAdd('untoggle');
Group24.FdChildren.Add(IntegerSequencer49);
ProtoDeclare10.Node.FdChildren.Add(Group24);
{ ROUTE clickBetweenStates.value_changed TO veryTrue.set_boolean }
ProtoDeclare10.Node.AddRoute(BooleanSequencer47.AnyEvent('value_changed', True), BooleanFilter45.EventSet_boolean);
{ ROUTE veryTrue.inputTrue TO startTime.set_boolean }
ProtoDeclare10.Node.AddRoute(BooleanFilter45.EventInputTrue, TimeTrigger43.EventSet_boolean);
{ ROUTE clickBetweenStates.value_changed TO veryFalse.set_boolean }
end;

procedure InitTouchMePart4;
begin
ProtoDeclare10.Node.AddRoute(BooleanSequencer47.AnyEvent('value_changed', True), BooleanFilter46.EventSet_boolean);
{ ROUTE veryFalse.inputFalse TO stopTime.set_boolean }
ProtoDeclare10.Node.AddRoute(BooleanFilter46.EventInputFalse, TimeTrigger44.EventSet_boolean);
{ ROUTE StartStopAnimationUnit_Sensor.isActive TO toggler.next }
ProtoDeclare10.Node.AddRoute(TouchSensor26.EventIsActive, IntegerSequencer48.EventNext);
{ ROUTE toggler.value_changed TO itemMaterial.set_whichChoice }
ProtoDeclare10.Node.AddRoute(IntegerSequencer48.AnyEvent('value_changed', True), Switch34.FdWhichChoice.EventIn);
{ ROUTE untoggler.value_changed TO itemMaterial.set_whichChoice }
ProtoDeclare10.Node.AddRoute(IntegerSequencer49.AnyEvent('value_changed', True), Switch34.FdWhichChoice.EventIn);
{ ROUTE StartStopAnimationUnit_Sensor.isActive TO clickBetweenStates.next }
ProtoDeclare10.Node.AddRoute(TouchSensor26.EventIsActive, BooleanSequencer47.EventNext);
X3D0.AddPrototype(ProtoDeclare10);
Viewpoint58 := TViewpointNode.Create;
Group9.FdChildren.Add(Viewpoint58);
ScalarInterpolator59 := TScalarInterpolatorNode.Create;
ScalarInterpolator59.X3DName := 'AnimationAdapter_JinJawDrop';
ScalarInterpolator59.SetKey([0, 0.25, 0.5, 0.75, 1]);
ScalarInterpolator59.SetKeyValue([0, 0.5, 1, 0.5, 0]);
Group9.FdChildren.Add(ScalarInterpolator59);
TimeSensor60 := TTimeSensorNode.Create;
TimeSensor60.X3DName := 'JinJawDrop_Clock';
TimeSensor60.Enabled := False;
TimeSensor60.CycleInterval := 0.99;
TimeSensor60.Loop := True;
Group9.FdChildren.Add(TimeSensor60);
ProtoInstance61 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
ProtoInstance61.X3DName := 'AUJinJawDrop';
if ProtoInstance61.Field('description') <> nil then (ProtoInstance61.Field('description') as TSFString).Value := 'Jin Jaw Drop';
if ProtoInstance61.Field('menuItemString') <> nil then (ProtoInstance61.Field('menuItemString') as TMFString).Send(['JinJawDrop']);
ProtoInstance61Inst := ProtoInstance61.Instantiate;
Group9.FdChildren.Add(ProtoInstance61Inst);
{ ROUTE JinJawDrop_Clock.fraction_changed TO AnimationAdapter_JinJawDrop.set_fraction }
Group9.AddRoute(TimeSensor60.AnyEvent('fraction_changed', True), ScalarInterpolator59.EventSet_fraction);
{ ROUTE AUJinJawDrop.startTime TO JinJawDrop_Clock.set_startTime }
Group9.AddRoute(ProtoInstance61.FieldOrEvent('startTime'), TimeSensor60.FdStartTime.EventIn);
{ ROUTE AUJinJawDrop.stopTime TO JinJawDrop_Clock.set_stopTime }
Group9.AddRoute(ProtoInstance61.FieldOrEvent('stopTime'), TimeSensor60.FdStopTime.EventIn);
{ ROUTE AUJinJawDrop.enabled TO JinJawDrop_Clock.set_enabled }
Group9.AddRoute(ProtoInstance61.FieldOrEvent('enabled'), TimeSensor60.FdEnabled.EventIn);
X3D0.AddChildren([Group9]);
end;

function CreateTouchMe: TX3DRootNode;
begin
  InitTouchMePart0;
  InitTouchMePart1;
  InitTouchMePart2;
  InitTouchMePart3;
  InitTouchMePart4;
  Result := X3D0;
end;

begin
end.
