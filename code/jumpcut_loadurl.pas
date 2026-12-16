unit jumpcut_loadurl;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createjumpcut_loadurl: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  WorldInfo15: TWorldInfoNode;
  Background16: TBackgroundNode;
  NavigationInfo17: TNavigationInfoNode;
  Viewpoint18: TViewpointNode;
  Viewpoint19: TViewpointNode;
  TouchSensor20: TTouchSensorNode;
  Transform21: TTransformNode;
  Shape22: TShapeNode;
  Appearance23: TAppearanceNode;
  Material24: TMaterialNode;
  Box25: TBoxNode;
  Script26: TScriptNode;
  FieldVal27: TMFString;
  FieldVal28: TMFString;
  FieldVal29: TX3DEvent;

procedure Initjumpcut_loadurlPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'jumpcut_loadurl.x3d';
X3D0.Meta['reference'] := 'http://www.nist.gov/vrml.html';
X3D0.Meta['reference'] := 'http://www.itl.nist.gov/div897/ctg/vrml/vrml.html';
X3D0.Meta['creator'] := 'http://www.itl.nist.gov/div897/ctg/vrml/members.html';
X3D0.Meta['disclaimer'] := 'This file was provided by the National Institute of Standards and Technology, and is part of the X3D Conformance Test Suite, available at http://www.nist.gov/vrml.html The information contained within this file is provided for use in establishing conformance to the ISO VRML97 Specification. Conformance to this test does not imply recommendation or endorsement by the National Institute of Standards and Technology. This software can be redistributed and/or modified freely provided that any derivative works bear some notice that they are derived from it, and any modified versions bear some notice that they have been modified.';
X3D0.Meta['info'] := 'Correct definition and compliance of this conformance scene is maintained by the X3D Working Group, https://www.web3d.org/working-groups/x3d';
X3D0.Meta['translator'] := 'Michael Kass NIST, Don Brutzman NPS';
X3D0.Meta['translated'] := '21 January 2001';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 16:53:27 GMT';
X3D0.Meta['description'] := 'Test jumpcut Viewpoint transition using Script loadUrl method. A NavigationInfo type of ANY is NOT included in the NavigationInfo node field in this world. Consequently, a Script node with a call to the "loadURL" method, with a url corresponding to the MFString "Top_View" (the name of a Viewpoint in this world) should create a "jump cut" transition of views when the Box geometry in this world is indicated by the pointing device. As a result, indicating the Box geometry should result in a Viewpoint transition to the top view of the Box geometry.';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/ConformanceNist/BindableNodes/NavigationInfo/jumpcut_loadurl.x3d';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
Group14 := TGroupNode.Create;
WorldInfo15 := TWorldInfoNode.Create;
WorldInfo15.Title := 'jumpcut_loadurl.x3d';
Group14.FdChildren.Add(WorldInfo15);
Background16 := TBackgroundNode.Create;
Background16.SetSkyColor([Vector3(0, 0, 1)]);
Background16.SetGroundAngle([1.57]);
Background16.SetGroundColor([Vector3(0, 0.5, 0), Vector3(0, 0.5, 0)]);
Group14.FdChildren.Add(Background16);
NavigationInfo17 := TNavigationInfoNode.Create;
NavigationInfo17.SetType(['EXAMINE', 'WALK', 'FLY', 'ANY']);
Group14.FdChildren.Add(NavigationInfo17);
Viewpoint18 := TViewpointNode.Create;
Viewpoint18.X3DName := 'Front_View';
Viewpoint18.Description := 'Front View';
Group14.FdChildren.Add(Viewpoint18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.X3DName := 'Top_View';
Viewpoint19.Description := 'Top View';
Viewpoint19.Position := Vector3(0, 10, 0);
Viewpoint19.Orientation := Vector4(1, 0, 0, -1.57);
Group14.FdChildren.Add(Viewpoint19);
TouchSensor20 := TTouchSensorNode.Create;
TouchSensor20.X3DName := 'STARTER';
end;

procedure Initjumpcut_loadurlPart1;
begin
TouchSensor20.Description := 'touch to activate';
Group14.FdChildren.Add(TouchSensor20);
Transform21 := TTransformNode.Create;
Transform21.X3DName := 'ROOT';
Shape22 := TShapeNode.Create;
Appearance23 := TAppearanceNode.Create;
Material24 := TMaterialNode.Create;
Appearance23.Material := Material24;
Shape22.Appearance := Appearance23;
Box25 := TBoxNode.Create;
Shape22.Geometry := Box25;
Transform21.FdChildren.Add(Shape22);
Group14.FdChildren.Add(Transform21);
Script26 := TScriptNode.Create;
Script26.X3DName := 'MYSCRIPT';
Script26.SetUrl(['jumpcut_loadurl.js', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/BindableNodes/NavigationInfo/jumpcut_loadurl.js']);
FieldVal27 := TMFString.Create(Script26, False, 'myParameter', ['Top_View']);
Script26.AddCustomFieldOrEvent(FieldVal27);
FieldVal28 := TMFString.Create(Script26, False, 'myUrl', ['jumpcut_loadurl.x3d#Top_View', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/BindableNodes/NavigationInfo/jumpcut_loadurl.x3d#Top_View', 'jumpcut_loadurl.wrl#Top_View', 'https://www.web3d.org/x3d/content/examples/ConformanceNist/BindableNodes/NavigationInfo/jumpcut_loadurl.wrl#Top_View']);
Script26.AddCustomFieldOrEvent(FieldVal28);
FieldVal29 := TSFBool.CreateEvent(Script26, 'trigger_event', True);
Script26.AddCustomFieldOrEvent(FieldVal29);
Group14.FdChildren.Add(Script26);
{ ROUTE STARTER.isActive TO MYSCRIPT.trigger_event }
Group14.AddRoute(TouchSensor20.EventIsActive, FieldVal29);
X3D0.AddChildren([Group14]);
end;

function Createjumpcut_loadurl: TX3DRootNode;
begin
  Initjumpcut_loadurlPart0;
  Initjumpcut_loadurlPart1;
  Result := X3D0;
end;

begin
end.
