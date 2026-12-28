unit TouchMe;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateTouchMe: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, CastleLog;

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
  Group10: TGroupNode;
  Viewpoint11: TViewpointNode;
  ScalarInterpolator12: TScalarInterpolatorNode;
  TimeSensor13: TTimeSensorNode;
  ProtoDeclare14: TX3DPrototype;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TSFVec3f;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TSFVec3f;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFString;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TMFString;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TX3DEvent;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TX3DEvent;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TX3DEvent;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TX3DEvent;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFVec2f;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFFloat;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFFloat;
  Group28: TGroupNode;
  Transform29: TTransformNode;
  TouchSensor30: TTouchSensorNode;
  Transform31: TTransformNode;
  Shape32: TShapeNode;
  Appearance33: TAppearanceNode;
  Material34: TMaterialNode;
  Text35: TTextNode;
  FontStyle36: TFontStyleNode;
  Transform37: TTransformNode;
  Switch38: TSwitchNode;
  Shape39: TShapeNode;
  Appearance40: TAppearanceNode;
  Material41: TMaterialNode;
  Rectangle2D42: TRectangle2DNode;
  Shape43: TShapeNode;
  Appearance44: TAppearanceNode;
  Material45: TMaterialNode;
  Rectangle2D46: TRectangle2DNode;
  TimeTrigger47: TTimeTriggerNode;
  TimeTrigger48: TTimeTriggerNode;
  BooleanFilter49: TBooleanFilterNode;
  BooleanFilter50: TBooleanFilterNode;
  BooleanSequencer51: TBooleanSequencerNode;
  IntegerSequencer52: TIntegerSequencerNode;
  IntegerSequencer53: TIntegerSequencerNode;
  ProtoInstance62: TX3DPrototypeNode;
  ProtoInstance62Inst: TX3DNode;

procedure InitTouchMePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Core'] := 1;
X3D0.Components['Grouping'] := 1;
X3D0.Components['Text'] := 1;
X3D0.Meta['title'] := 'TouchMe.x3d';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/ManyTouchMe.x3d';
X3D0.Meta['description'] := 'A single pressable button';
X3D0.Meta['created'] := '12 December 2026';
X3D0.Meta['creator'] := 'John Carlson';
Group10 := TGroupNode.Create;
Viewpoint11 := TViewpointNode.Create;
Group10.FdChildren.Add(Viewpoint11);
ScalarInterpolator12 := TScalarInterpolatorNode.Create;
ScalarInterpolator12.X3DName := 'AnimationAdapter_JinJawDrop';
ScalarInterpolator12.SetKey([0, 0.25, 0.5, 0.75, 1]);
ScalarInterpolator12.SetKeyValue([0, 0.5, 1, 0.5, 0]);
Group10.FdChildren.Add(ScalarInterpolator12);
TimeSensor13 := TTimeSensorNode.Create;
TimeSensor13.X3DName := 'JinJawDrop_Clock';
TimeSensor13.CycleInterval := 0.99;
TimeSensor13.Enabled := False;
TimeSensor13.Loop := True;
Group10.FdChildren.Add(TimeSensor13);
ProtoDeclare14 := CreateEmptyPrototype('MenuItem');
ProtoDeclare14.X3DName := 'MenuItem';
FieldVal16 := TSFVec3f.CreateUndefined(nil, True, 'translation');
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl16);
FieldVal17 := TSFVec3f.CreateUndefined(nil, True, 'textTranslation');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitTouchMePart1;
begin
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TMFString.CreateUndefined(nil, True, 'menuItemString');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFTime.CreateEvent(nil, 'startTime', False);
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFTime.CreateEvent(nil, 'stopTime', False);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFBool.CreateEvent(nil, 'enabled', False);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFBool.CreateEvent(nil, 'untoggle', True);
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFVec2f.Create(nil, False, 'size', Vector2(40, 3));
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFFloat.Create(nil, True, 'fontSize', 2.4);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFFloat.Create(nil, False, 'spacing', 1.2);
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitTouchMePart2;
begin
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl26);
Group28 := TGroupNode.Create;
Transform29 := TTransformNode.Create;
Transform29.FieldOrEvent('translation', True).IsClauseNamesAdd('translation');
TouchSensor30 := TTouchSensorNode.Create;
TouchSensor30.X3DName := 'StartStopAnimationUnit_Sensor';
TouchSensor30.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Transform29.FdChildren.Add(TouchSensor30);
Transform31 := TTransformNode.Create;
Transform31.FieldOrEvent('translation', True).IsClauseNamesAdd('textTranslation');
Shape32 := TShapeNode.Create;
Appearance33 := TAppearanceNode.Create;
Material34 := TMaterialNode.Create;
Material34.DiffuseColor := Vector3(1, 1, 1);
Appearance33.Material := Material34;
Shape32.Appearance := Appearance33;
Text35 := TTextNode.Create;
Text35.FieldOrEvent('string', True).IsClauseNamesAdd('menuItemString');
FontStyle36 := TFontStyleNode.Create;
FontStyle36.Justify := fjMiddle;
FontStyle36.JustifyMinor := fjMiddle;
FontStyle36.FieldOrEvent('size', True).IsClauseNamesAdd('fontSize');
FontStyle36.FieldOrEvent('spacing', True).IsClauseNamesAdd('spacing');
Text35.FontStyle := FontStyle36;
Shape32.Geometry := Text35;
Transform31.FdChildren.Add(Shape32);
Transform29.FdChildren.Add(Transform31);
Transform37 := TTransformNode.Create;
Transform37.Translation := Vector3(0, 0, -0.02);
Switch38 := TSwitchNode.Create;
Switch38.X3DName := 'itemMaterial';
Switch38.WhichChoice := 0;
Shape39 := TShapeNode.Create;
Appearance40 := TAppearanceNode.Create;
Material41 := TMaterialNode.Create;
Material41.DiffuseColor := Vector3(0, 0, 1);
Appearance40.Material := Material41;
Shape39.Appearance := Appearance40;
end;

procedure InitTouchMePart3;
begin
Rectangle2D42 := TRectangle2DNode.Create;
Rectangle2D42.Size := Vector2(40, 3);
Rectangle2D42.FieldOrEvent('size', True).IsClauseNamesAdd('size');
Shape39.Geometry := Rectangle2D42;
Switch38.FdChildren.Add(Shape39);
Shape43 := TShapeNode.Create;
Appearance44 := TAppearanceNode.Create;
Material45 := TMaterialNode.Create;
Material45.DiffuseColor := Vector3(0, 1, 0);
Appearance44.Material := Material45;
Shape43.Appearance := Appearance44;
Rectangle2D46 := TRectangle2DNode.Create;
Rectangle2D46.Size := Vector2(40, 3);
Rectangle2D46.FieldOrEvent('size', True).IsClauseNamesAdd('size');
Shape43.Geometry := Rectangle2D46;
Switch38.FdChildren.Add(Shape43);
Transform37.FdChildren.Add(Switch38);
Transform29.FdChildren.Add(Transform37);
Group28.FdChildren.Add(Transform29);
TimeTrigger47 := TTimeTriggerNode.Create;
TimeTrigger47.X3DName := 'startTime';
TimeTrigger47.FieldOrEvent('triggerTime', True).IsClauseNamesAdd('startTime');
Group28.FdChildren.Add(TimeTrigger47);
TimeTrigger48 := TTimeTriggerNode.Create;
TimeTrigger48.X3DName := 'stopTime';
TimeTrigger48.FieldOrEvent('triggerTime', True).IsClauseNamesAdd('stopTime');
Group28.FdChildren.Add(TimeTrigger48);
BooleanFilter49 := TBooleanFilterNode.Create;
BooleanFilter49.X3DName := 'veryTrue';
BooleanFilter49.FieldOrEvent('inputTrue', True).IsClauseNamesAdd('enabled');
Group28.FdChildren.Add(BooleanFilter49);
BooleanFilter50 := TBooleanFilterNode.Create;
BooleanFilter50.X3DName := 'veryFalse';
Group28.FdChildren.Add(BooleanFilter50);
BooleanSequencer51 := TBooleanSequencerNode.Create;
BooleanSequencer51.X3DName := 'clickBetweenStates';
BooleanSequencer51.SetKey([0, 1]);
BooleanSequencer51.SetKeyValue([True, False]);
Group28.FdChildren.Add(BooleanSequencer51);
IntegerSequencer52 := TIntegerSequencerNode.Create;
end;

procedure InitTouchMePart4;
begin
IntegerSequencer52.X3DName := 'toggler';
IntegerSequencer52.SetKey([0, 1]);
IntegerSequencer52.SetKeyValue([1, 0]);
Group28.FdChildren.Add(IntegerSequencer52);
IntegerSequencer53 := TIntegerSequencerNode.Create;
IntegerSequencer53.X3DName := 'untoggler';
IntegerSequencer53.SetKey([0, 1]);
IntegerSequencer53.SetKeyValue([0, 0]);
IntegerSequencer53.FieldOrEvent('next', True).IsClauseNamesAdd('untoggle');
Group28.FdChildren.Add(IntegerSequencer53);
{ ROUTE clickBetweenStates.value_changed TO veryTrue.set_boolean }
SafeAddRoute(Group28, BooleanSequencer51.AnyEvent('value_changed', False), BooleanFilter49.EventSet_boolean);
{ ROUTE veryTrue.inputTrue TO startTime.set_boolean }
SafeAddRoute(Group28, BooleanFilter49.EventInputTrue, TimeTrigger47.EventSet_boolean);
{ ROUTE clickBetweenStates.value_changed TO veryFalse.set_boolean }
SafeAddRoute(Group28, BooleanSequencer51.AnyEvent('value_changed', False), BooleanFilter50.EventSet_boolean);
{ ROUTE veryFalse.inputFalse TO stopTime.set_boolean }
SafeAddRoute(Group28, BooleanFilter50.EventInputFalse, TimeTrigger48.EventSet_boolean);
{ ROUTE StartStopAnimationUnit_Sensor.isActive TO toggler.next }
SafeAddRoute(Group28, TouchSensor30.EventIsActive, IntegerSequencer52.EventNext);
{ ROUTE toggler.value_changed TO itemMaterial.whichChoice }
SafeAddRoute(Group28, IntegerSequencer52.AnyEvent('value_changed', False), Switch38.FdWhichChoice.EventIn);
{ ROUTE untoggler.value_changed TO itemMaterial.whichChoice }
SafeAddRoute(Group28, IntegerSequencer53.AnyEvent('value_changed', False), Switch38.FdWhichChoice.EventIn);
{ ROUTE StartStopAnimationUnit_Sensor.isActive TO clickBetweenStates.next }
SafeAddRoute(Group28, TouchSensor30.EventIsActive, BooleanSequencer51.EventNext);
ProtoDeclare14.Node.FdChildren.Add(Group28);
X3D0.AddPrototype(ProtoDeclare14);
ProtoInstance62 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance62.X3DName := 'AUJinJawDrop';
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('translation') <> nil) then (ProtoInstance62.Field('translation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('textTranslation') <> nil) then (ProtoInstance62.Field('textTranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('description') <> nil) then (ProtoInstance62.Field('description') as TSFString).Value := 'Jin Jaw Drop';
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('menuItemString') <> nil) then (ProtoInstance62.Field('menuItemString') as TMFString).Send(['JinJawDrop']);
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('size') <> nil) then (ProtoInstance62.Field('size') as TSFVec2f).Value := Vector2(40, 3);
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('fontSize') <> nil) then (ProtoInstance62.Field('fontSize') as TSFFloat).Value := 2.4;
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('spacing') <> nil) then (ProtoInstance62.Field('spacing') as TSFFloat).Value := 1.2;
ProtoInstance62Inst := nil;
if ProtoInstance62 <> nil then
  try
    ProtoInstance62Inst := ProtoInstance62.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance62);
      ProtoInstance62Inst := nil;
    end;
  end;
if ProtoInstance62Inst <> nil then Group10.FdChildren.Add(ProtoInstance62Inst);
{ ROUTE JinJawDrop_Clock.fraction_changed TO AnimationAdapter_JinJawDrop.set_fraction }
end;

procedure InitTouchMePart5;
begin
SafeAddRoute(Group10, TimeSensor13.AnyEvent('fraction_changed', False), ScalarInterpolator12.EventSet_fraction);
{ ROUTE AUJinJawDrop.startTime TO JinJawDrop_Clock.startTime }
if ProtoInstance62 <> nil then SafeAddRoute(Group10, ProtoInstance62.FieldOrEvent('startTime'), TimeSensor13.FdStartTime.EventIn);
{ ROUTE AUJinJawDrop.stopTime TO JinJawDrop_Clock.stopTime }
if ProtoInstance62 <> nil then SafeAddRoute(Group10, ProtoInstance62.FieldOrEvent('stopTime'), TimeSensor13.FdStopTime.EventIn);
{ ROUTE AUJinJawDrop.enabled TO JinJawDrop_Clock.enabled }
if ProtoInstance62 <> nil then SafeAddRoute(Group10, ProtoInstance62.FieldOrEvent('enabled'), TimeSensor13.FdEnabled.EventIn);
X3D0.AddChildren([Group10]);
end;

function CreateTouchMe: TX3DRootNode;
begin
  InitTouchMePart0;
  InitTouchMePart1;
  InitTouchMePart2;
  InitTouchMePart3;
  InitTouchMePart4;
  InitTouchMePart5;
  Result := X3D0;
end;

begin
end.
