unit HAnimPosePrototype;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateHAnimPosePrototype: TX3DRootNode;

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
  Group42: TGroupNode;
  WorldInfo43: TWorldInfoNode;
  Background44: TBackgroundNode;
  NavigationInfo45: TNavigationInfoNode;
  Group46: TGroupNode;
  Inline47: TInlineNode;
  Import48: TX3DImport;
  LoadSensor49: TLoadSensorNode;
  ProtoDeclare51: TX3DPrototype;
  FieldDecl53: TX3DInterfaceDeclaration;
  FieldVal53: TSFNode;
  FieldDecl54: TX3DInterfaceDeclaration;
  FieldVal54: TSFString;
  FieldDecl55: TX3DInterfaceDeclaration;
  FieldVal55: TMFNode;
  FieldDecl56: TX3DInterfaceDeclaration;
  FieldVal56: TSFString;
  FieldDecl57: TX3DInterfaceDeclaration;
  FieldVal57: TSFBool;
  FieldDecl58: TX3DInterfaceDeclaration;
  FieldVal58: TSFInt32;
  FieldDecl59: TX3DInterfaceDeclaration;
  FieldVal59: TSFTime;
  FieldDecl60: TX3DInterfaceDeclaration;
  FieldVal60: TSFNode;
  FieldDecl61: TX3DInterfaceDeclaration;
  FieldVal61: TX3DEvent;
  FieldDecl62: TX3DInterfaceDeclaration;
  FieldVal62: TX3DEvent;
  FieldDecl63: TX3DInterfaceDeclaration;
  FieldVal63: TX3DEvent;
  FieldDecl64: TX3DInterfaceDeclaration;
  FieldVal64: TX3DEvent;
  FieldDecl65: TX3DInterfaceDeclaration;
  FieldVal65: TX3DEvent;
  FieldDecl66: TX3DInterfaceDeclaration;
  FieldVal66: TX3DEvent;
  FieldDecl67: TX3DInterfaceDeclaration;
  FieldVal67: TSFBool;
  TimeSensor69: TTimeSensorNode;
  TimeSensor70: TTimeSensorNode;
  Group71: TGroupNode;
  Group72: TGroupNode;
  Script73: TScriptNode;
  FieldVal74: TSFNode;
  FieldVal75: TSFString;
  FieldVal76: TSFInt32;
  FieldVal77: TSFString;
  FieldVal78: TSFBool;
  FieldVal79: TX3DEvent;
  FieldVal80: TMFNode;
  FieldVal81: TSFTime;
  FieldVal82: TX3DEvent;
  FieldVal83: TX3DEvent;
  FieldVal84: TX3DEvent;
  FieldVal85: TX3DEvent;
  FieldVal86: TSFBool;
  FieldVal87: TSFInt32;
  FieldVal88: TSFInt32;
  FieldVal89: TMFNode;
  Viewpoint90: TViewpointNode;
  ProtoInstance91: TX3DPrototypeNode;
  HAnimJoint99: THAnimJointNode;
  HAnimJoint100: THAnimJointNode;
  ProtoInstance91Inst: TX3DNode;
  ProtoInstance102: TX3DPrototypeNode;
  HAnimJoint110: THAnimJointNode;
  HAnimJoint111: THAnimJointNode;
  ProtoInstance102Inst: TX3DNode;
  ProtoInstance114: TX3DPrototypeNode;
  HAnimJoint122: THAnimJointNode;
  HAnimJoint123: THAnimJointNode;
  HAnimJoint124: THAnimJointNode;
  HAnimJoint125: THAnimJointNode;
  HAnimJoint126: THAnimJointNode;
  HAnimJoint127: THAnimJointNode;
  HAnimJoint128: THAnimJointNode;
  HAnimJoint129: THAnimJointNode;
  HAnimJoint130: THAnimJointNode;
  HAnimJoint131: THAnimJointNode;
  HAnimJoint132: THAnimJointNode;
  HAnimJoint133: THAnimJointNode;
  HAnimJoint134: THAnimJointNode;
  HAnimJoint135: THAnimJointNode;
  HAnimJoint136: THAnimJointNode;
  HAnimJoint137: THAnimJointNode;
  ProtoInstance114Inst: TX3DNode;
  ProtoInstance140: TX3DPrototypeNode;
  ProtoInstance140Inst: TX3DNode;
  ProtoInstance150: TX3DPrototypeNode;
  ProtoInstance150Inst: TX3DNode;
  ProtoInstance156: TX3DPrototypeNode;
  HAnimJoint164: THAnimJointNode;
  ProtoInstance156Inst: TX3DNode;
  ProtoInstance167: TX3DPrototypeNode;
  HAnimJoint175: THAnimJointNode;
  ProtoInstance167Inst: TX3DNode;
  Group178: TGroupNode;
  Transform179: TTransformNode;
  Shape180: TShapeNode;
  Text181: TTextNode;
  FontStyle182: TFontStyleNode;
  Appearance183: TAppearanceNode;
  Material184: TMaterialNode;
  Transform185: TTransformNode;
  Shape186: TShapeNode;
  Text187: TTextNode;
  FontStyle188: TFontStyleNode;
  Shape190: TShapeNode;
  Appearance191: TAppearanceNode;
  Material192: TMaterialNode;
  Box193: TBoxNode;
  TouchSensor194: TTouchSensorNode;
  Transform196: TTransformNode;
  Shape197: TShapeNode;
  Text198: TTextNode;
  Shape201: TShapeNode;
  Box203: TBoxNode;
  TouchSensor204: TTouchSensorNode;
  Transform206: TTransformNode;
  Shape207: TShapeNode;
  Text208: TTextNode;
  Shape211: TShapeNode;
  Box213: TBoxNode;
  TouchSensor214: TTouchSensorNode;
  Transform216: TTransformNode;
  Shape217: TShapeNode;
  Text218: TTextNode;
  Shape221: TShapeNode;
  Box223: TBoxNode;
  TouchSensor224: TTouchSensorNode;
  Transform226: TTransformNode;
  Shape227: TShapeNode;
  Text228: TTextNode;
  Shape231: TShapeNode;
  Box233: TBoxNode;
  TouchSensor234: TTouchSensorNode;
  Transform236: TTransformNode;
  Shape237: TShapeNode;
  Text238: TTextNode;
  Shape241: TShapeNode;
  Box243: TBoxNode;
  TouchSensor244: TTouchSensorNode;
  Transform246: TTransformNode;
  Shape247: TShapeNode;
  Text248: TTextNode;
  Appearance250: TAppearanceNode;
  Material251: TMaterialNode;
  Shape252: TShapeNode;
  Box254: TBoxNode;
  TouchSensor255: TTouchSensorNode;
  TimeSensor256: TTimeSensorNode;
  ScalarInterpolator257: TScalarInterpolatorNode;
  Transform261: TTransformNode;
  Shape262: TShapeNode;
  Text263: TTextNode;
  Shape266: TShapeNode;
  Box268: TBoxNode;
  TouchSensor269: TTouchSensorNode;
  Group271: TGroupNode;
  Transform279: TTransformNode;
  Inline280: TInlineNode;
  Transform281: TTransformNode;
  Shape282: TShapeNode;
  Text283: TTextNode;
  FontStyle284: TFontStyleNode;
  Appearance285: TAppearanceNode;
  Material286: TMaterialNode;

procedure InitHAnimPosePrototypePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'HAnimPosePrototype.x3d';
X3D0.Meta['description'] := 'Define an experimental new node to simply capture a single pose for an HAnimHumanoid model. Expected usage is to allow HAnimHumanoid to contain multiple Pose nodes which can be activated and composed.';
X3D0.Meta['info'] := 'This model also takes advantage of Inline/IMPORT capabilities (equivalent to USE node) and thus avoids fully copying a large, complex HAnimHumanoid model. Multiple HAnimHumanoid models have been tested satisfactorily, for HAnim version 1 (X3d 3) AND HAnim version 2 (X3D 4).';
X3D0.Meta['created'] := '2 October 2025';
X3D0.Meta['modified'] := '26 April 2026';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['creator'] := 'Joe Williams';
X3D0.Meta['contributor'] := 'Holger Seelig for X_ITE, Sunrize on Windows, scripting guidance, and Inline IMPORT functionality as node-reference equivalent to USE';
X3D0.Meta['reference'] := 'HAnimPosePrototype.console.txt';
X3D0.Meta['MovingImage'] := 'demonstration video https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Poses/HAnimPosePrototypeDemoVideo.mp4';
X3D0.Meta['Image'] := 'HAnimPoseExampleTouchDown.png';
X3D0.Meta['Image'] := 'HAnimPoseExampleTouchDownFaceLeftAPose.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleBoxMan1.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleBoxMan2.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleJoeKick.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleJoeSkeletonSkinSite.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter01Jin.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter02Chul.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter03Hyun.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter04Young.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter05Ju.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter06Ga.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter07No.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter08Da.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter09Ru.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter10Mi.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter11Min.png';
X3D0.Meta['Image'] := 'images/HAnimPoseExampleKoreanCharacter12Sun.png';
X3D0.Meta['specificationSection'] := 'HAnim Architecture volume 1 version 2.1 draft, clause 6 Object interfaces, section 6.4 Pose';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/ObjectInterfaces.html#Pose';
X3D0.Meta['specificationSection'] := 'HAnim Architecture volume 1 version 2.1 draft, clause 4 Concepts, section 4.8.2 Modelling of human-like HAnim figures';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/concepts.html#ModellingHumanLikeHAnimFigures';
X3D0.Meta['specificationSection'] := 'HAnim Architecture volume 1 version 2.1 draft, clause 4 Concepts, section 4.8.3 Poses';
X3D0.Meta['specificationUrl'] := 'https://www.web3d.org/specifications/X3Dv4Draft/ISO-IEC19774/ISO-IEC19774-1/ISO-IEC19774-1v2.1/ISO-IEC19774-1v2.1-WD/Architecture/concepts.html#Poses';
X3D0.Meta['reference'] := 'Direct scene manipulations with Javascript, https://doc.instantreality.org/tutorial/direct-scene-manipulations-with-javascript';
X3D0.Meta['reference'] := 'earlier version of this prototype: originals/HAnimPosePreliminary.x3d';
end;

procedure InitHAnimPosePrototypePart1;
begin
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['generator'] := 'Sunrize X3D Editor V1.11.1, https://create3000.github.io/sunrize';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Poses/HAnimPosePrototype.x3d';
X3D0.Meta['license'] := 'https://www.web3d.org/x3d/content/examples/license.html';
Group42 := TGroupNode.Create;
WorldInfo43 := TWorldInfoNode.Create;
WorldInfo43.X3DName := 'ModelInfo';
WorldInfo43.SetInfo(['Design to illustrate a potential HAnimPose node']);
WorldInfo43.Title := 'HAnimPosePrototype.x3d';
Group42.FdChildren.Add(WorldInfo43);
Background44 := TBackgroundNode.Create;
Background44.SetSkyColor([Vector3(0.8, 0.8, 1)]);
Group42.FdChildren.Add(Background44);
NavigationInfo45 := TNavigationInfoNode.Create;
Group42.FdChildren.Add(NavigationInfo45);
Group46 := TGroupNode.Create;
Group46.X3DName := 'HandleInlineLoading';
{ Multiple HAnimHumanoid Inline/IMPORT models are available to support testing: Characters/ JinLOA1 JinLOA2 JinLOA3 JinLOA4 ../Skin/JoeKick ../Skin/JoeSkeletonSkinSite ../Skin/BoxMan1 ../Skin/BoxMan2 }
{ Also tested satisfactorily: KoreanCharacter01Jin KoreanCharacter02Chul KoreanCharacter03Hyun KoreanCharacter04Young KoreanCharacter05Ju KoreanCharacter06Ga KoreanCharacter07No KoreanCharacter08Da KoreanCharacter09Ru KoreanCharacter10Mi KoreanCharacter11Min KoreanCharacter12Sun }
Inline47 := TInlineNode.Create;
Inline47.X3DName := 'HumanoidInline';
Inline47.Description := 'remote HAnimHumanoid for IMPORT';
Inline47.SetUrl(['../Skin/BoxMan2.x3d', 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Skin/BoxMan2.x3d']);
Group46.FdChildren.Add(Inline47);
{ Note that the following importedDEF must match the EXPORT name found in remote file }
Import48 := TX3DImport.Create;
Import48.InlineNodeName := 'HumanoidInline';
Import48.ImportedNodeName := 'BoxMan2';
Import48.ImportedNodeAlias := 'HumanoidImported';
Group46.AddImport(Import48);
LoadSensor49 := TLoadSensorNode.Create;
LoadSensor49.X3DName := 'HumanoidInlineLoadSensor';
LoadSensor49.TimeOut := 2;
LoadSensor49.FdWatchList.Add(Inline47);
Group46.FdChildren.Add(LoadSensor49);
Group42.FdChildren.Add(Group46);
ProtoDeclare51 := CreateEmptyPrototype('MyHAnimPose');
ProtoDeclare51.X3DName := 'MyHAnimPose';
FieldVal53 := TSFNode.CreateUndefined(nil, True, 'parentHAnimHumanoid');
FieldDecl53 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitHAnimPosePrototypePart2;
begin
FieldDecl53.FieldOrEvent := FieldVal53;
FieldVal53.ParentInterfaceDeclaration := FieldDecl53;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl53);
FieldVal54 := TSFString.Create(nil, True, 'name', 'newPoseName');
FieldDecl54 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl54.FieldOrEvent := FieldVal54;
FieldVal54.ParentInterfaceDeclaration := FieldDecl54;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl54);
FieldVal55 := TMFNode.CreateUndefined(nil, True, 'children');
FieldDecl55 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl55.FieldOrEvent := FieldVal55;
FieldVal55.ParentInterfaceDeclaration := FieldDecl55;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl55);
FieldVal56 := TSFString.CreateUndefined(nil, True, 'description');
FieldDecl56 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl56.FieldOrEvent := FieldVal56;
FieldVal56.ParentInterfaceDeclaration := FieldDecl56;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl56);
FieldVal57 := TSFBool.Create(nil, True, 'enabled', True);
FieldDecl57 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl57.FieldOrEvent := FieldVal57;
FieldVal57.ParentInterfaceDeclaration := FieldDecl57;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl57);
FieldVal58 := TSFInt32.Create(nil, False, 'loa', -1);
FieldDecl58 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl58.FieldOrEvent := FieldVal58;
FieldVal58.ParentInterfaceDeclaration := FieldDecl58;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl58);
FieldVal59 := TSFTime.Create(nil, True, 'transitionDuration', 0);
FieldDecl59 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl59.FieldOrEvent := FieldVal59;
FieldVal59.ParentInterfaceDeclaration := FieldDecl59;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl59);
FieldVal60 := TSFNode.CreateUndefined(nil, True, 'metadata');
FieldDecl60 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl60.FieldOrEvent := FieldVal60;
FieldVal60.ParentInterfaceDeclaration := FieldDecl60;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl60);
FieldVal61 := TSFBool.CreateEvent(nil, 'isActive', False);
FieldDecl61 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitHAnimPosePrototypePart3;
begin
FieldDecl61.FieldOrEvent := FieldVal61;
FieldVal61.ParentInterfaceDeclaration := FieldDecl61;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl61);
FieldVal62 := TSFBool.CreateEvent(nil, 'commencePose', True);
FieldDecl62 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl62.FieldOrEvent := FieldVal62;
FieldVal62.ParentInterfaceDeclaration := FieldDecl62;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl62);
FieldVal63 := TSFBool.CreateEvent(nil, 'resetAllJoints', True);
FieldDecl63 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl63.FieldOrEvent := FieldVal63;
FieldVal63.ParentInterfaceDeclaration := FieldDecl63;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl63);
FieldVal64 := TSFFloat.CreateEvent(nil, 'set_fraction', True);
FieldDecl64 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl64.FieldOrEvent := FieldVal64;
FieldVal64.ParentInterfaceDeclaration := FieldDecl64;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl64);
FieldVal65 := TSFTime.CreateEvent(nil, 'set_startTime', True);
FieldDecl65 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl65.FieldOrEvent := FieldVal65;
FieldVal65.ParentInterfaceDeclaration := FieldDecl65;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl65);
FieldVal66 := TSFBool.CreateEvent(nil, 'isLoaded', True);
FieldDecl66 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl66.FieldOrEvent := FieldVal66;
FieldVal66.ParentInterfaceDeclaration := FieldDecl66;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl66);
FieldVal67 := TSFBool.Create(nil, True, 'traceEnabled', True);
FieldDecl67 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl67.FieldOrEvent := FieldVal67;
FieldVal67.ParentInterfaceDeclaration := FieldDecl67;
ProtoDeclare51.InterfaceDeclarations.Add(FieldDecl67);
TimeSensor69 := TTimeSensorNode.Create;
TimeSensor69.X3DName := 'ClockTimeSensor';
TimeSensor69.Description := 'control timing of pose animation when triggered';
TimeSensor69.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
TimeSensor69.FieldOrEvent('cycleInterval', True).IsClauseNamesAdd('transitionDuration');
TimeSensor69.FieldOrEvent('isActive', True).IsClauseNamesAdd('isActive');
TimeSensor69.FieldOrEvent('startTime', True).IsClauseNamesAdd('set_startTime');
end;

procedure InitHAnimPosePrototypePart4;
begin
TimeSensor69.FieldOrEvent('metadata', True).IsClauseNamesAdd('metadata');
ProtoDeclare51.Node.FdChildren.Add(TimeSensor69);
TimeSensor70 := TTimeSensorNode.Create;
TimeSensor70.X3DName := 'ResetTimeSensor';
TimeSensor70.Description := 'control timing of skeleton reset to "A" pose when triggered';
TimeSensor70.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
TimeSensor70.FieldOrEvent('cycleInterval', True).IsClauseNamesAdd('transitionDuration');
TimeSensor70.FieldOrEvent('startTime', True).IsClauseNamesAdd('set_startTime');
ProtoDeclare51.Node.FdChildren.Add(TimeSensor70);
Group71 := TGroupNode.Create;
Group71.X3DName := 'PoseInterpolatorGroup';
{ interpolators generated by prototype script appear here at runtime }
ProtoDeclare51.Node.FdChildren.Add(Group71);
Group72 := TGroupNode.Create;
Group72.X3DName := 'ResetInterpolatorGroup';
{ interpolators generated by prototype script appear here at runtime }
ProtoDeclare51.Node.FdChildren.Add(Group72);
Script73 := TScriptNode.Create;
Script73.X3DName := 'HAnimPoseScript';
Script73.DirectOutput := True;
Script73.SetUrl(['HAnimPosePrototypeScript.js', 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/Poses/HAnimPosePrototypeScript.js']);
FieldVal74 := TSFNode.CreateUndefined(Script73, True, 'parentHAnimHumanoid');
Script73.AddCustomFieldOrEvent(FieldVal74);
FieldVal75 := TSFString.CreateUndefined(Script73, True, 'name');
Script73.AddCustomFieldOrEvent(FieldVal75);
FieldVal76 := TSFInt32.CreateUndefined(Script73, False, 'loa');
Script73.AddCustomFieldOrEvent(FieldVal76);
FieldVal77 := TSFString.CreateUndefined(Script73, True, 'description');
Script73.AddCustomFieldOrEvent(FieldVal77);
FieldVal78 := TSFBool.CreateUndefined(Script73, True, 'enabled');
Script73.AddCustomFieldOrEvent(FieldVal78);
FieldVal79 := TSFBool.CreateEvent(Script73, 'resetAllJoints', True);
Script73.AddCustomFieldOrEvent(FieldVal79);
FieldVal80 := TMFNode.CreateUndefined(Script73, True, 'children');
Script73.AddCustomFieldOrEvent(FieldVal80);
FieldVal81 := TSFTime.CreateUndefined(Script73, True, 'transitionDuration');
Script73.AddCustomFieldOrEvent(FieldVal81);
FieldVal82 := TSFBool.CreateEvent(Script73, 'commencePose', True);
Script73.AddCustomFieldOrEvent(FieldVal82);
FieldVal83 := TSFFloat.CreateEvent(Script73, 'set_fraction', True);
end;

procedure InitHAnimPosePrototypePart5;
begin
Script73.AddCustomFieldOrEvent(FieldVal83);
FieldVal84 := TSFTime.CreateEvent(Script73, 'set_startTime', True);
Script73.AddCustomFieldOrEvent(FieldVal84);
FieldVal85 := TSFBool.CreateEvent(Script73, 'isLoaded', True);
Script73.AddCustomFieldOrEvent(FieldVal85);
FieldVal86 := TSFBool.CreateUndefined(Script73, True, 'traceEnabled');
Script73.AddCustomFieldOrEvent(FieldVal86);
FieldVal87 := TSFInt32.Create(Script73, False, 'numberPoseJoints', 0);
Script73.AddCustomFieldOrEvent(FieldVal87);
FieldVal88 := TSFInt32.Create(Script73, False, 'numberSkeletonJoints', 0);
Script73.AddCustomFieldOrEvent(FieldVal88);
FieldVal89 := TMFNode.CreateUndefined(Script73, False, 'jointOrientationInterpolators');
Script73.AddCustomFieldOrEvent(FieldVal89);
Script73.FieldOrEvent('parentHAnimHumanoid', True).IsClauseNamesAdd('parentHAnimHumanoid');
Script73.FieldOrEvent('name', True).IsClauseNamesAdd('name');
Script73.FieldOrEvent('loa', True).IsClauseNamesAdd('loa');
Script73.FieldOrEvent('description', True).IsClauseNamesAdd('description');
Script73.FieldOrEvent('enabled', True).IsClauseNamesAdd('enabled');
Script73.FieldOrEvent('resetAllJoints', True).IsClauseNamesAdd('resetAllJoints');
Script73.FieldOrEvent('children', True).IsClauseNamesAdd('children');
Script73.FieldOrEvent('transitionDuration', True).IsClauseNamesAdd('transitionDuration');
Script73.FieldOrEvent('commencePose', True).IsClauseNamesAdd('commencePose');
Script73.FieldOrEvent('set_fraction', True).IsClauseNamesAdd('set_fraction');
Script73.FieldOrEvent('set_startTime', True).IsClauseNamesAdd('set_startTime');
Script73.FieldOrEvent('isLoaded', True).IsClauseNamesAdd('isLoaded');
Script73.FieldOrEvent('traceEnabled', True).IsClauseNamesAdd('traceEnabled');
ProtoDeclare51.Node.FdChildren.Add(Script73);
X3D0.AddPrototype(ProtoDeclare51);
Viewpoint90 := TViewpointNode.Create;
Viewpoint90.Description := 'HAnimPose for HumanoidInline IMPORT model';
Viewpoint90.Position := Vector3(0, 1, 4);
Group42.FdChildren.Add(Viewpoint90);
{ no longer required: including full model <HAnimHumanoid DEF='hanim_JinLOA1' loa='2' name='JinLOA1' scale='0.0225 0.0225 0.0225'> etc... }
ProtoInstance91 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance91.X3DName := 'T_Pose';
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('name') <> nil) then (ProtoInstance91.Field('name') as TSFString).Value := 'T';
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('enabled') <> nil) then (ProtoInstance91.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('parentHAnimHumanoid') <> nil) then (ProtoInstance91.Field('parentHAnimHumanoid') as TSFNode).Value := HAnimHumanoid95;
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('loa') <> nil) then (ProtoInstance91.Field('loa') as TSFInt32).Value := 1;
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('description') <> nil) then (ProtoInstance91.Field('description') as TSFString).Value := 'arms stretched outward and level similar to letter T';
end;

procedure InitHAnimPosePrototypePart6;
begin
HAnimJoint99 := THAnimJointNode.Create;
HAnimJoint99.FdName.Value := 'l_shoulder';
HAnimJoint99.X3DName := 'PoseJoint_l_shoulder_1';
HAnimJoint99.Description := 'left shoulder';
HAnimJoint99.Rotation := Vector4(0, 0, 1, 1.57);
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('children') <> nil) then (ProtoInstance91.Field('children') as TMFNode).Clear;
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('children') <> nil) then (ProtoInstance91.Field('children') as TMFNode).Add(HAnimJoint99);
HAnimJoint100 := THAnimJointNode.Create;
HAnimJoint100.FdName.Value := 'r_shoulder';
HAnimJoint100.X3DName := 'PoseJoint_r_shoulder_1';
HAnimJoint100.Description := 'right shoulder';
HAnimJoint100.Rotation := Vector4(0, 0, -1, 1.57);
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('children') <> nil) then (ProtoInstance91.Field('children') as TMFNode).Add(HAnimJoint100);
if (ProtoInstance91 <> nil) and (ProtoInstance91.Field('transitionDuration') <> nil) then (ProtoInstance91.Field('transitionDuration') as TSFTime).Value := 1.3;
ProtoInstance91Inst := nil;
if ProtoInstance91 <> nil then
  try
    ProtoInstance91Inst := ProtoInstance91.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance91);
      ProtoInstance91Inst := nil;
    end;
  end;
if ProtoInstance91Inst <> nil then Group42.FdChildren.Add(ProtoInstance91Inst);
ProtoInstance102 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance102.X3DName := 'A_Pose';
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('name') <> nil) then (ProtoInstance102.Field('name') as TSFString).Value := 'A';
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('enabled') <> nil) then (ProtoInstance102.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('parentHAnimHumanoid') <> nil) then (ProtoInstance102.Field('parentHAnimHumanoid') as TSFNode).Value := HAnimHumanoid106;
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('loa') <> nil) then (ProtoInstance102.Field('loa') as TSFInt32).Value := 1;
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('description') <> nil) then (ProtoInstance102.Field('description') as TSFString).Value := 'arms stretched outward and downward similar to letter A';
HAnimJoint110 := THAnimJointNode.Create;
HAnimJoint110.FdName.Value := 'l_shoulder';
HAnimJoint110.X3DName := 'PoseJoint_l_shoulder';
HAnimJoint110.Description := 'left shoulder';
HAnimJoint110.Rotation := Vector4(0, 0, 1, 0.5);
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('children') <> nil) then (ProtoInstance102.Field('children') as TMFNode).Clear;
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('children') <> nil) then (ProtoInstance102.Field('children') as TMFNode).Add(HAnimJoint110);
HAnimJoint111 := THAnimJointNode.Create;
HAnimJoint111.FdName.Value := 'r_shoulder';
HAnimJoint111.X3DName := 'PoseJoint_r_shoulder';
HAnimJoint111.Description := 'right shoulder';
HAnimJoint111.Rotation := Vector4(0, 0, -1, 0.5);
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('children') <> nil) then (ProtoInstance102.Field('children') as TMFNode).Add(HAnimJoint111);
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('transitionDuration') <> nil) then (ProtoInstance102.Field('transitionDuration') as TSFTime).Value := 1.2;
if (ProtoInstance102 <> nil) and (ProtoInstance102.Field('traceEnabled') <> nil) then (ProtoInstance102.Field('traceEnabled') as TSFBool).Value := True;
ProtoInstance102Inst := nil;
if ProtoInstance102 <> nil then
  try
    ProtoInstance102Inst := ProtoInstance102.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance102);
      ProtoInstance102Inst := nil;
    end;
  end;
if ProtoInstance102Inst <> nil then Group42.FdChildren.Add(ProtoInstance102Inst);
end;

procedure InitHAnimPosePrototypePart7;
begin
ProtoInstance114 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance114.X3DName := 'TouchDown_Pose';
{ thanks Joe }
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('name') <> nil) then (ProtoInstance114.Field('name') as TSFString).Value := 'TouchDown';
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('enabled') <> nil) then (ProtoInstance114.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('parentHAnimHumanoid') <> nil) then (ProtoInstance114.Field('parentHAnimHumanoid') as TSFNode).Value := HAnimHumanoid118;
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('loa') <> nil) then (ProtoInstance114.Field('loa') as TSFInt32).Value := 1;
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('description') <> nil) then (ProtoInstance114.Field('description') as TSFString).Value := 'arms and legs stretched outward providing a TouchDown gesture';
HAnimJoint122 := THAnimJointNode.Create;
HAnimJoint122.FdName.Value := 'humanoid_root';
HAnimJoint122.X3DName := 'humanoid_root';
HAnimJoint122.Rotation := Vector4(0, 1, 0, -0.698132);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Clear;
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint122);
HAnimJoint123 := THAnimJointNode.Create;
HAnimJoint123.FdName.Value := 'l_hip';
HAnimJoint123.X3DName := 'l_hip';
HAnimJoint123.Rotation := Vector4(-1, 1, 1, 1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint123);
HAnimJoint124 := THAnimJointNode.Create;
HAnimJoint124.FdName.Value := 'l_knee';
HAnimJoint124.X3DName := 'l_knee';
HAnimJoint124.Rotation := Vector4(1, 0, 0, 1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint124);
HAnimJoint125 := THAnimJointNode.Create;
HAnimJoint125.FdName.Value := 'l_talocrural';
HAnimJoint125.X3DName := 'l_talocrural';
HAnimJoint125.Rotation := Vector4(-0.2, 0, 0.1, 0.225);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint125);
HAnimJoint126 := THAnimJointNode.Create;
HAnimJoint126.FdName.Value := 'r_hip';
HAnimJoint126.X3DName := 'r_hip';
HAnimJoint126.Rotation := Vector4(-1, -1, -1, 1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint126);
HAnimJoint127 := THAnimJointNode.Create;
HAnimJoint127.FdName.Value := 'r_knee';
HAnimJoint127.X3DName := 'r_knee';
HAnimJoint127.Rotation := Vector4(1, 0, 0, 1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint127);
HAnimJoint128 := THAnimJointNode.Create;
end;

procedure InitHAnimPosePrototypePart8;
begin
HAnimJoint128.FdName.Value := 'r_talocrural';
HAnimJoint128.X3DName := 'r_talocrural';
HAnimJoint128.Rotation := Vector4(-0.2, 0, 0.1, 0.25);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint128);
HAnimJoint129 := THAnimJointNode.Create;
HAnimJoint129.FdName.Value := 'vl5';
HAnimJoint129.X3DName := 'vl5';
HAnimJoint129.Rotation := Vector4(0, 0, 0.01, 0.2);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint129);
HAnimJoint130 := THAnimJointNode.Create;
HAnimJoint130.FdName.Value := 'vt10';
HAnimJoint130.X3DName := 'vt10';
HAnimJoint130.Rotation := Vector4(0, 0, 0.01, 0.1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint130);
HAnimJoint131 := THAnimJointNode.Create;
HAnimJoint131.FdName.Value := 'vc4';
HAnimJoint131.X3DName := 'vc4';
HAnimJoint131.Rotation := Vector4(0, 0, -0.01, 0.15);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint131);
HAnimJoint132 := THAnimJointNode.Create;
HAnimJoint132.FdName.Value := 'l_shoulder';
HAnimJoint132.X3DName := 'l_shoulder';
HAnimJoint132.Rotation := Vector4(-1, 0.5, 1, 2);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint132);
HAnimJoint133 := THAnimJointNode.Create;
HAnimJoint133.FdName.Value := 'l_elbow';
HAnimJoint133.X3DName := 'l_elbow';
HAnimJoint133.Rotation := Vector4(-1, 0, 0, 1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint133);
HAnimJoint134 := THAnimJointNode.Create;
HAnimJoint134.FdName.Value := 'l_radiocarpal';
HAnimJoint134.X3DName := 'l_radiocarpal';
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint134);
HAnimJoint135 := THAnimJointNode.Create;
HAnimJoint135.FdName.Value := 'r_shoulder';
HAnimJoint135.X3DName := 'r_shoulder';
HAnimJoint135.Rotation := Vector4(-1, -0.5, -1, 2.6);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint135);
HAnimJoint136 := THAnimJointNode.Create;
HAnimJoint136.FdName.Value := 'r_elbow';
end;

procedure InitHAnimPosePrototypePart9;
begin
HAnimJoint136.X3DName := 'r_elbow';
HAnimJoint136.Rotation := Vector4(-1, 0, 0, 1);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint136);
HAnimJoint137 := THAnimJointNode.Create;
HAnimJoint137.FdName.Value := 'r_radiocarpal';
HAnimJoint137.X3DName := 'r_radiocarpal';
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('children') <> nil) then (ProtoInstance114.Field('children') as TMFNode).Add(HAnimJoint137);
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('transitionDuration') <> nil) then (ProtoInstance114.Field('transitionDuration') as TSFTime).Value := 1.2;
if (ProtoInstance114 <> nil) and (ProtoInstance114.Field('traceEnabled') <> nil) then (ProtoInstance114.Field('traceEnabled') as TSFBool).Value := True;
ProtoInstance114Inst := nil;
if ProtoInstance114 <> nil then
  try
    ProtoInstance114Inst := ProtoInstance114.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance114);
      ProtoInstance114Inst := nil;
    end;
  end;
if ProtoInstance114Inst <> nil then Group42.FdChildren.Add(ProtoInstance114Inst);
ProtoInstance140 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance140.X3DName := 'I_Pose';
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('name') <> nil) then (ProtoInstance140.Field('name') as TSFString).Value := 'I';
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('enabled') <> nil) then (ProtoInstance140.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('parentHAnimHumanoid') <> nil) then (ProtoInstance140.Field('parentHAnimHumanoid') as TSFNode).Value := HAnimHumanoid144;
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('loa') <> nil) then (ProtoInstance140.Field('loa') as TSFInt32).Value := 1;
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('description') <> nil) then (ProtoInstance140.Field('description') as TSFString).Value := 'arms and legs straight down default binding pose for baseline Humanoid';
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('transitionDuration') <> nil) then (ProtoInstance140.Field('transitionDuration') as TSFTime).Value := 1.5;
if (ProtoInstance140 <> nil) and (ProtoInstance140.Field('traceEnabled') <> nil) then (ProtoInstance140.Field('traceEnabled') as TSFBool).Value := True;
ProtoInstance140Inst := nil;
if ProtoInstance140 <> nil then
  try
    ProtoInstance140Inst := ProtoInstance140.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance140);
      ProtoInstance140Inst := nil;
    end;
  end;
if ProtoInstance140Inst <> nil then Group42.FdChildren.Add(ProtoInstance140Inst);
ProtoInstance150 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance150.X3DName := 'H_Pose';
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('name') <> nil) then (ProtoInstance150.Field('name') as TSFString).Value := 'H';
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('enabled') <> nil) then (ProtoInstance150.Field('enabled') as TSFBool).Value := False;
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('description') <> nil) then (ProtoInstance150.Field('description') as TSFString).Value := 'TODO experimental pose not yet implemented';
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('transitionDuration') <> nil) then (ProtoInstance150.Field('transitionDuration') as TSFTime).Value := 1.4;
if (ProtoInstance150 <> nil) and (ProtoInstance150.Field('traceEnabled') <> nil) then (ProtoInstance150.Field('traceEnabled') as TSFBool).Value := True;
{ <fieldValue name='loa' value='1'/> }
ProtoInstance150Inst := nil;
if ProtoInstance150 <> nil then
  try
    ProtoInstance150Inst := ProtoInstance150.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance150);
      ProtoInstance150Inst := nil;
    end;
  end;
if ProtoInstance150Inst <> nil then Group42.FdChildren.Add(ProtoInstance150Inst);
ProtoInstance156 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance156.X3DName := 'FaceLeft_Pose';
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('name') <> nil) then (ProtoInstance156.Field('name') as TSFString).Value := 'FaceLeft';
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('enabled') <> nil) then (ProtoInstance156.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('parentHAnimHumanoid') <> nil) then (ProtoInstance156.Field('parentHAnimHumanoid') as TSFNode).Value := HAnimHumanoid160;
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('loa') <> nil) then (ProtoInstance156.Field('loa') as TSFInt32).Value := 0;
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('description') <> nil) then (ProtoInstance156.Field('description') as TSFString).Value := 'Only modify humanoid_root Joint node to face left';
HAnimJoint164 := THAnimJointNode.Create;
end;

procedure InitHAnimPosePrototypePart10;
begin
HAnimJoint164.FdName.Value := 'humanoid_root';
HAnimJoint164.X3DName := 'FaceLeft_humanoid_root';
HAnimJoint164.Description := 'Only rotate the model';
HAnimJoint164.Rotation := Vector4(0, 1, 0, 1.570796);
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('children') <> nil) then (ProtoInstance156.Field('children') as TMFNode).Clear;
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('children') <> nil) then (ProtoInstance156.Field('children') as TMFNode).Add(HAnimJoint164);
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('transitionDuration') <> nil) then (ProtoInstance156.Field('transitionDuration') as TSFTime).Value := 1.1;
if (ProtoInstance156 <> nil) and (ProtoInstance156.Field('traceEnabled') <> nil) then (ProtoInstance156.Field('traceEnabled') as TSFBool).Value := True;
ProtoInstance156Inst := nil;
if ProtoInstance156 <> nil then
  try
    ProtoInstance156Inst := ProtoInstance156.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance156);
      ProtoInstance156Inst := nil;
    end;
  end;
if ProtoInstance156Inst <> nil then Group42.FdChildren.Add(ProtoInstance156Inst);
ProtoInstance167 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare51);
ProtoInstance167.X3DName := 'FaceRight_Pose';
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('name') <> nil) then (ProtoInstance167.Field('name') as TSFString).Value := 'FaceRight';
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('enabled') <> nil) then (ProtoInstance167.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('parentHAnimHumanoid') <> nil) then (ProtoInstance167.Field('parentHAnimHumanoid') as TSFNode).Value := HAnimHumanoid171;
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('loa') <> nil) then (ProtoInstance167.Field('loa') as TSFInt32).Value := 0;
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('description') <> nil) then (ProtoInstance167.Field('description') as TSFString).Value := 'Only modify humanoid_root Joint node to face right';
HAnimJoint175 := THAnimJointNode.Create;
HAnimJoint175.FdName.Value := 'humanoid_root';
HAnimJoint175.X3DName := 'FaceRight_humanoid_root';
HAnimJoint175.Description := 'Only rotate the model';
HAnimJoint175.Rotation := Vector4(0, 1, 0, -1.570796);
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('children') <> nil) then (ProtoInstance167.Field('children') as TMFNode).Clear;
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('children') <> nil) then (ProtoInstance167.Field('children') as TMFNode).Add(HAnimJoint175);
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('transitionDuration') <> nil) then (ProtoInstance167.Field('transitionDuration') as TSFTime).Value := 1.1;
if (ProtoInstance167 <> nil) and (ProtoInstance167.Field('traceEnabled') <> nil) then (ProtoInstance167.Field('traceEnabled') as TSFBool).Value := True;
ProtoInstance167Inst := nil;
if ProtoInstance167 <> nil then
  try
    ProtoInstance167Inst := ProtoInstance167.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance167);
      ProtoInstance167Inst := nil;
    end;
  end;
if ProtoInstance167Inst <> nil then Group42.FdChildren.Add(ProtoInstance167Inst);
Group178 := TGroupNode.Create;
Group178.X3DName := 'InterfaceButtonsGroup';
Transform179 := TTransformNode.Create;
Transform179.X3DName := 'DisplayHeader';
Transform179.Translation := Vector3(0, 2, 0);
Shape180 := TShapeNode.Create;
Text181 := TTextNode.Create;
Text181.SetText(['HAnimPosePrototype example implementation']);
FontStyle182 := TFontStyleNode.Create;
FontStyle182.X3DName := 'HeaderFont';
FontStyle182.Family := ffSans;
FontStyle182.Justify := fjMiddle;
end;

procedure InitHAnimPosePrototypePart11;
begin
FontStyle182.JustifyMinor := fjMiddle;
FontStyle182.Size := 0.15;
FontStyle182.Style := fsBold;
Text181.FontStyle := FontStyle182;
Shape180.Geometry := Text181;
Appearance183 := TAppearanceNode.Create;
Appearance183.X3DName := 'PoseTextAppearance';
Material184 := TMaterialNode.Create;
Material184.DiffuseColor := Vector3(0.1, 0.5, 0.3);
Appearance183.Material := Material184;
Shape180.Appearance := Appearance183;
Transform179.FdChildren.Add(Shape180);
Group178.FdChildren.Add(Transform179);
Transform185 := TTransformNode.Create;
Transform185.X3DName := 'T_PoseInterface';
Transform185.Translation := Vector3(-1.5, 1.5, 0);
Shape186 := TShapeNode.Create;
Text187 := TTextNode.Create;
Text187.SetText(['"T" Pose']);
FontStyle188 := TFontStyleNode.Create;
FontStyle188.X3DName := 'SharedFont';
FontStyle188.Family := ffSans;
FontStyle188.Justify := fjMiddle;
FontStyle188.JustifyMinor := fjMiddle;
FontStyle188.Size := 0.1;
FontStyle188.Style := fsBold;
Text187.FontStyle := FontStyle188;
Shape186.Geometry := Text187;
Shape186.Appearance := Appearance183;
Transform185.FdChildren.Add(Shape186);
Shape190 := TShapeNode.Create;
Appearance191 := TAppearanceNode.Create;
Appearance191.X3DName := 'TransparentAppearance';
Material192 := TMaterialNode.Create;
Material192.Transparency := 0.8;
Appearance191.Material := Material192;
Shape190.Appearance := Appearance191;
Box193 := TBoxNode.Create;
Box193.Size := Vector3(0.45, 0.2, 0.001);
Shape190.Geometry := Box193;
end;

procedure InitHAnimPosePrototypePart12;
begin
Transform185.FdChildren.Add(Shape190);
TouchSensor194 := TTouchSensorNode.Create;
TouchSensor194.X3DName := 'T_PoseTouchSensor';
TouchSensor194.Description := 'select to move shoulders to "T" pose, leave other joints unchanged';
Transform185.FdChildren.Add(TouchSensor194);
{ ROUTE T_PoseTouchSensor.isActive TO T_Pose.commencePose }
if ProtoInstance91 <> nil then SafeAddRoute(Transform185, TouchSensor194.EventIsActive, ProtoInstance91.FieldOrEvent('commencePose'));
Group178.FdChildren.Add(Transform185);
Transform196 := TTransformNode.Create;
Transform196.X3DName := 'A_PoseInterface';
Transform196.Translation := Vector3(-1.5, 1, 0);
Shape197 := TShapeNode.Create;
Text198 := TTextNode.Create;
Text198.SetText(['"A" Pose']);
Text198.FontStyle := FontStyle188;
Shape197.Geometry := Text198;
Shape197.Appearance := Appearance183;
Transform196.FdChildren.Add(Shape197);
Shape201 := TShapeNode.Create;
{ Selectable Text transparent Box for easy user selection }
Shape201.Appearance := Appearance191;
Box203 := TBoxNode.Create;
Box203.Size := Vector3(0.45, 0.2, 0.001);
Shape201.Geometry := Box203;
Transform196.FdChildren.Add(Shape201);
TouchSensor204 := TTouchSensorNode.Create;
TouchSensor204.X3DName := 'A_PoseTouchSensor';
TouchSensor204.Description := 'select to move shoulders to "A" pose, leave other joints unchanged';
Transform196.FdChildren.Add(TouchSensor204);
{ ROUTE A_PoseTouchSensor.isActive TO A_Pose.commencePose }
if ProtoInstance102 <> nil then SafeAddRoute(Transform196, TouchSensor204.EventIsActive, ProtoInstance102.FieldOrEvent('commencePose'));
Group178.FdChildren.Add(Transform196);
Transform206 := TTransformNode.Create;
Transform206.X3DName := 'TouchDown_PoseInterface';
Transform206.Translation := Vector3(-1.5, 0.5, 0);
Shape207 := TShapeNode.Create;
Text208 := TTextNode.Create;
Text208.SetText(['TouchDown Pose']);
Text208.FontStyle := FontStyle188;
Shape207.Geometry := Text208;
end;

procedure InitHAnimPosePrototypePart13;
begin
Shape207.Appearance := Appearance183;
Transform206.FdChildren.Add(Shape207);
Shape211 := TShapeNode.Create;
{ Selectable Text transparent Box for easy user selection }
Shape211.Appearance := Appearance191;
Box213 := TBoxNode.Create;
Box213.Size := Vector3(0.85, 0.2, 0.001);
Shape211.Geometry := Box213;
Transform206.FdChildren.Add(Shape211);
TouchSensor214 := TTouchSensorNode.Create;
TouchSensor214.X3DName := 'TouchDown_PoseTouchSensor';
TouchSensor214.Description := 'select to transition all joints to TouchDown pose';
Transform206.FdChildren.Add(TouchSensor214);
{ ROUTE TouchDown_PoseTouchSensor.isActive TO TouchDown_Pose.commencePose }
if ProtoInstance114 <> nil then SafeAddRoute(Transform206, TouchSensor214.EventIsActive, ProtoInstance114.FieldOrEvent('commencePose'));
Group178.FdChildren.Add(Transform206);
Transform216 := TTransformNode.Create;
Transform216.X3DName := 'I_PoseInterface';
Transform216.Translation := Vector3(-1.5, 0, 0);
Shape217 := TShapeNode.Create;
Text218 := TTextNode.Create;
Text218.SetText(['"I" Pose']);
Text218.FontStyle := FontStyle188;
Shape217.Geometry := Text218;
Shape217.Appearance := Appearance183;
Transform216.FdChildren.Add(Shape217);
Shape221 := TShapeNode.Create;
{ Selectable Text transparent Box for easy user selection }
Shape221.Appearance := Appearance191;
Box223 := TBoxNode.Create;
Box223.Size := Vector3(0.45, 0.2, 0.001);
Shape221.Geometry := Box223;
Transform216.FdChildren.Add(Shape221);
TouchSensor224 := TTouchSensorNode.Create;
TouchSensor224.X3DName := 'I_PoseTouchSensor';
TouchSensor224.Description := 'select to transition all joints to "I" pose';
Transform216.FdChildren.Add(TouchSensor224);
{ ROUTE I_PoseTouchSensor.isActive TO I_Pose.commencePose }
if ProtoInstance140 <> nil then SafeAddRoute(Transform216, TouchSensor224.EventIsActive, ProtoInstance140.FieldOrEvent('commencePose'));
Group178.FdChildren.Add(Transform216);
end;

procedure InitHAnimPosePrototypePart14;
begin
Transform226 := TTransformNode.Create;
Transform226.X3DName := 'FaceLeftPoseInterface';
Transform226.Translation := Vector3(1.5, 1.5, 0);
Shape227 := TShapeNode.Create;
Text228 := TTextNode.Create;
Text228.SetText(['Face Left Pose']);
Text228.FontStyle := FontStyle188;
Shape227.Geometry := Text228;
Shape227.Appearance := Appearance183;
Transform226.FdChildren.Add(Shape227);
Shape231 := TShapeNode.Create;
Shape231.Appearance := Appearance191;
Box233 := TBoxNode.Create;
Box233.Size := Vector3(0.9, 0.2, 0.001);
Shape231.Geometry := Box233;
Transform226.FdChildren.Add(Shape231);
TouchSensor234 := TTouchSensorNode.Create;
TouchSensor234.X3DName := 'FaceLeftTouchSensor';
TouchSensor234.Description := 'select to rotate body and Face Left, leave other joints unchanged';
Transform226.FdChildren.Add(TouchSensor234);
{ ROUTE FaceLeftTouchSensor.isActive TO FaceLeft_Pose.commencePose }
if ProtoInstance156 <> nil then SafeAddRoute(Transform226, TouchSensor234.EventIsActive, ProtoInstance156.FieldOrEvent('commencePose'));
Group178.FdChildren.Add(Transform226);
Transform236 := TTransformNode.Create;
Transform236.X3DName := 'FaceRightPoseInterface';
Transform236.Translation := Vector3(1.5, 1, 0);
Shape237 := TShapeNode.Create;
Text238 := TTextNode.Create;
Text238.SetText(['Face Right Pose']);
Text238.FontStyle := FontStyle188;
Shape237.Geometry := Text238;
Shape237.Appearance := Appearance183;
Transform236.FdChildren.Add(Shape237);
Shape241 := TShapeNode.Create;
{ Selectable Text transparent Box for easy user selection }
Shape241.Appearance := Appearance191;
Box243 := TBoxNode.Create;
Box243.Size := Vector3(0.9, 0.2, 0.001);
Shape241.Geometry := Box243;
Transform236.FdChildren.Add(Shape241);
end;

procedure InitHAnimPosePrototypePart15;
begin
TouchSensor244 := TTouchSensorNode.Create;
TouchSensor244.X3DName := 'FaceRightTouchSensor';
TouchSensor244.Description := 'select to rotate body and Face Right, leave other joints unchanged';
Transform236.FdChildren.Add(TouchSensor244);
{ ROUTE FaceRightTouchSensor.isActive TO FaceRight_Pose.commencePose }
if ProtoInstance167 <> nil then SafeAddRoute(Transform236, TouchSensor244.EventIsActive, ProtoInstance167.FieldOrEvent('commencePose'));
Group178.FdChildren.Add(Transform236);
Transform246 := TTransformNode.Create;
Transform246.X3DName := 'AnimatePosesInterface';
Transform246.Translation := Vector3(1.5, 0.5, 0);
Shape247 := TShapeNode.Create;
Text248 := TTextNode.Create;
Text248.SetText(['Direct animation', 'to, from "I" Pose']);
Text248.FontStyle := FontStyle188;
Shape247.Geometry := Text248;
Appearance250 := TAppearanceNode.Create;
Appearance250.X3DName := 'AnimationTextAppearance';
Material251 := TMaterialNode.Create;
Material251.DiffuseColor := Vector3(0.1, 0.2, 0.3);
Appearance250.Material := Material251;
Shape247.Appearance := Appearance250;
Transform246.FdChildren.Add(Shape247);
Shape252 := TShapeNode.Create;
{ Selectable Text transparent Box for easy user selection }
Shape252.Appearance := Appearance191;
Box254 := TBoxNode.Create;
Box254.Size := Vector3(0.9, 0.25, 0.001);
Shape252.Geometry := Box254;
Transform246.FdChildren.Add(Shape252);
TouchSensor255 := TTouchSensorNode.Create;
TouchSensor255.X3DName := 'AnimatePosesTouchSensor';
TouchSensor255.Description := 'select to animate current pose to "I" pose, then back to original pose, using TimeSensor events';
Transform246.FdChildren.Add(TouchSensor255);
{ cycleInterval=4 also hard-coded in script execution message }
TimeSensor256 := TTimeSensorNode.Create;
TimeSensor256.X3DName := 'AnimatePosesClock';
TimeSensor256.CycleInterval := 4;
TimeSensor256.Description := 'directly animate several poses';
Transform246.FdChildren.Add(TimeSensor256);
ScalarInterpolator257 := TScalarInterpolatorNode.Create;
end;

procedure InitHAnimPosePrototypePart16;
begin
ScalarInterpolator257.X3DName := 'AnimatePosesLoopInterpolator';
ScalarInterpolator257.SetKey([0, 0.05, 0.45, 0.55, 0.95, 1]);
ScalarInterpolator257.SetKeyValue([0, 0, 1, 1, 0, 0]);
Transform246.FdChildren.Add(ScalarInterpolator257);
{ ROUTE AnimatePosesTouchSensor.touchTime TO AnimatePosesClock.startTime }
SafeAddRoute(Transform246, TouchSensor255.EventTouchTime, TimeSensor256.FdStartTime.EventIn);
{ ROUTE AnimatePosesClock.fraction_changed TO AnimatePosesLoopInterpolator.set_fraction }
SafeAddRoute(Transform246, TimeSensor256.AnyEvent('fraction_changed', False), ScalarInterpolator257.EventSet_fraction);
{ ROUTE AnimatePosesLoopInterpolator.value_changed TO I_Pose.set_fraction }
if ProtoInstance140 <> nil then SafeAddRoute(Transform246, ScalarInterpolator257.AnyEvent('value_changed', False), ProtoInstance140.FieldOrEvent('set_fraction'));
Group178.FdChildren.Add(Transform246);
Transform261 := TTransformNode.Create;
Transform261.X3DName := 'ResetDefaultPoseInterface';
Transform261.Translation := Vector3(1.5, 0, 0);
Shape262 := TShapeNode.Create;
Text263 := TTextNode.Create;
Text263.SetText(['Reset All Joints', 'to Default "I" Pose']);
Text263.FontStyle := FontStyle188;
Shape262.Geometry := Text263;
Shape262.Appearance := Appearance250;
Transform261.FdChildren.Add(Shape262);
Shape266 := TShapeNode.Create;
{ Selectable Text transparent Box for easy user selection }
Shape266.Appearance := Appearance191;
Box268 := TBoxNode.Create;
Box268.Size := Vector3(0.9, 0.25, 0.001);
Shape266.Geometry := Box268;
Transform261.FdChildren.Add(Shape266);
TouchSensor269 := TTouchSensorNode.Create;
TouchSensor269.X3DName := 'ResetPoseTouchSensor';
TouchSensor269.Description := 'select to immediately Rezero All Joints (to default "I" Pose) by sending resetAllJoints event';
Transform261.FdChildren.Add(TouchSensor269);
{ ROUTE ResetPoseTouchSensor.isActive TO FaceLeft_Pose.resetAllJoints }
if ProtoInstance156 <> nil then SafeAddRoute(Transform261, TouchSensor269.EventIsActive, ProtoInstance156.FieldOrEvent('resetAllJoints'));
Group178.FdChildren.Add(Transform261);
Group42.FdChildren.Add(Group178);
Group271 := TGroupNode.Create;
Group271.X3DName := 'HandleInlineLoadsensorRouting';
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO A_Pose.isLoaded }
if ProtoInstance102 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance102.FieldOrEvent('isLoaded'));
end;

procedure InitHAnimPosePrototypePart17;
begin
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO H_Pose.isLoaded }
if ProtoInstance150 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance150.FieldOrEvent('isLoaded'));
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO I_Pose.isLoaded }
if ProtoInstance140 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance140.FieldOrEvent('isLoaded'));
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO T_Pose.isLoaded }
if ProtoInstance91 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance91.FieldOrEvent('isLoaded'));
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO FaceLeft_Pose.isLoaded }
if ProtoInstance156 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance156.FieldOrEvent('isLoaded'));
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO FaceRight_Pose.isLoaded }
if ProtoInstance167 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance167.FieldOrEvent('isLoaded'));
{ ROUTE HumanoidInlineLoadSensor.isLoaded TO TouchDown_Pose.isLoaded }
if ProtoInstance114 <> nil then SafeAddRoute(Group271, LoadSensor49.EventIsLoaded, ProtoInstance114.FieldOrEvent('isLoaded'));
Group42.FdChildren.Add(Group271);
Transform279 := TTransformNode.Create;
Transform279.X3DName := 'CoordinateAxesAdjustedScale';
Transform279.Scale := Vector3(0.05, 0.05, 0.05);
Inline280 := TInlineNode.Create;
Inline280.X3DName := 'CoordinateAxes';
Inline280.SetUrl(['../../X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.x3d', '../../../Savage/Tools/Authoring/CoordinateAxes.x3d', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.x3d', 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/CoordinateAxes.x3d', '../../X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.wrl', '../../../Savage/Tools/Authoring/CoordinateAxes.wrl', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.wrl', 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/CoordinateAxes.wrl']);
Transform279.FdChildren.Add(Inline280);
Group42.FdChildren.Add(Transform279);
Transform281 := TTransformNode.Create;
Transform281.Translation := Vector3(0, -0.15, 0);
Shape282 := TShapeNode.Create;
Shape282.X3DName := 'TextShape';
Text283 := TTextNode.Create;
Text283.SetText(['humanoid', 'origin']);
FontStyle284 := TFontStyleNode.Create;
FontStyle284.Family := ffSans;
FontStyle284.Justify := fjMiddle;
FontStyle284.JustifyMinor := fjMiddle;
FontStyle284.Size := 0.05;
FontStyle284.Style := fsBold;
Text283.FontStyle := FontStyle284;
Shape282.Geometry := Text283;
Appearance285 := TAppearanceNode.Create;
Material286 := TMaterialNode.Create;
Material286.DiffuseColor := Vector3(0.3, 0.3, 0.3);
Appearance285.Material := Material286;
Shape282.Appearance := Appearance285;
end;

procedure InitHAnimPosePrototypePart18;
begin
Transform281.FdChildren.Add(Shape282);
Group42.FdChildren.Add(Transform281);
X3D0.AddChildren([Group42]);
end;

function CreateHAnimPosePrototype: TX3DRootNode;
begin
  InitHAnimPosePrototypePart0;
  InitHAnimPosePrototypePart1;
  InitHAnimPosePrototypePart2;
  InitHAnimPosePrototypePart3;
  InitHAnimPosePrototypePart4;
  InitHAnimPosePrototypePart5;
  InitHAnimPosePrototypePart6;
  InitHAnimPosePrototypePart7;
  InitHAnimPosePrototypePart8;
  InitHAnimPosePrototypePart9;
  InitHAnimPosePrototypePart10;
  InitHAnimPosePrototypePart11;
  InitHAnimPosePrototypePart12;
  InitHAnimPosePrototypePart13;
  InitHAnimPosePrototypePart14;
  InitHAnimPosePrototypePart15;
  InitHAnimPosePrototypePart16;
  InitHAnimPosePrototypePart17;
  InitHAnimPosePrototypePart18;
  Result := X3D0;
end;

begin
end.
