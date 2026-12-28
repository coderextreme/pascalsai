unit CaliforniaCampuses;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateCaliforniaCampuses: TX3DRootNode;

implementation

uses CastleVectors, CastleProjection, CastleDownload, SysUtils, CastleLog;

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

type
  TSafeGeoViewpointNode = class(TGeoViewpointNode)
  public
    class function ProjectionType: TProjectionType; override;
  end;

var
  X3D0: TX3DRootNode;
  Group20: TGroupNode;
  WorldInfo21: TWorldInfoNode;
  Switch22: TSwitchNode;
  Inline23: TInlineNode;
  NavigationInfo24: TNavigationInfoNode;
  Group25: TGroupNode;
  GeoViewpoint26: TGeoViewpointNode;
  GeoViewpoint27: TGeoViewpointNode;
  GeoViewpoint28: TGeoViewpointNode;
  GeoViewpoint29: TGeoViewpointNode;
  GeoViewpoint30: TGeoViewpointNode;
  GeoViewpoint31: TGeoViewpointNode;
  GeoViewpoint32: TGeoViewpointNode;
  GeoViewpoint33: TGeoViewpointNode;
  GeoViewpoint34: TGeoViewpointNode;
  GeoViewpoint35: TGeoViewpointNode;
  GeoViewpoint36: TGeoViewpointNode;
  GeoViewpoint37: TGeoViewpointNode;
  GeoViewpoint38: TGeoViewpointNode;
  GeoViewpoint39: TGeoViewpointNode;
  GeoViewpoint40: TGeoViewpointNode;
  GeoViewpoint41: TGeoViewpointNode;
  GeoViewpoint42: TGeoViewpointNode;
  GeoViewpoint43: TGeoViewpointNode;
  GeoViewpoint44: TGeoViewpointNode;
  GeoViewpoint45: TGeoViewpointNode;
  GeoViewpoint46: TGeoViewpointNode;
  GeoViewpoint47: TGeoViewpointNode;
  GeoViewpoint48: TGeoViewpointNode;
  GeoViewpoint49: TGeoViewpointNode;
  GeoViewpoint50: TGeoViewpointNode;
  GeoViewpoint51: TGeoViewpointNode;
  GeoViewpoint52: TGeoViewpointNode;
  GeoViewpoint53: TGeoViewpointNode;
  GeoViewpoint54: TGeoViewpointNode;
  GeoViewpoint55: TGeoViewpointNode;
  GeoViewpoint56: TGeoViewpointNode;
  GeoViewpoint57: TGeoViewpointNode;
  GeoViewpoint58: TGeoViewpointNode;
  GeoViewpoint59: TGeoViewpointNode;
  GeoViewpoint60: TGeoViewpointNode;
  X3DExternalPrototype61: TX3DExternalPrototype;
  FieldDecl62: TX3DInterfaceDeclaration;
  FieldVal62: TSFBool;
  FieldDecl63: TX3DInterfaceDeclaration;
  FieldVal63: TX3DEvent;
  FieldDecl64: TX3DInterfaceDeclaration;
  FieldVal64: TSFColor;
  FieldDecl65: TX3DInterfaceDeclaration;
  FieldVal65: TSFVec3f;
  FieldDecl66: TX3DInterfaceDeclaration;
  FieldVal66: TSFVec3f;
  ProtoInstance67: TX3DPrototypeNode;
  ProtoInstance67Inst: TX3DNode;
  X3DExternalPrototype72: TX3DExternalPrototype;
  FieldDecl73: TX3DInterfaceDeclaration;
  FieldVal73: TMFNode;
  FieldDecl74: TX3DInterfaceDeclaration;
  FieldVal74: TSFVec3f;
  FieldDecl75: TX3DInterfaceDeclaration;
  FieldVal75: TX3DEvent;
  FieldDecl76: TX3DInterfaceDeclaration;
  FieldVal76: TX3DEvent;
  X3DExternalPrototype77: TX3DExternalPrototype;
  FieldDecl78: TX3DInterfaceDeclaration;
  FieldVal78: TMFNode;
  FieldDecl79: TX3DInterfaceDeclaration;
  FieldVal79: TSFTime;
  FieldDecl80: TX3DInterfaceDeclaration;
  FieldVal80: TSFBool;
  FieldDecl81: TX3DInterfaceDeclaration;
  FieldVal81: TX3DEvent;
  FieldDecl82: TX3DInterfaceDeclaration;
  FieldVal82: TX3DEvent;
  FieldDecl83: TX3DInterfaceDeclaration;
  FieldVal83: TX3DEvent;
  FieldDecl84: TX3DInterfaceDeclaration;
  FieldVal84: TMFString;
  FieldDecl85: TX3DInterfaceDeclaration;
  FieldVal85: TSFFloat;
  FieldDecl86: TX3DInterfaceDeclaration;
  FieldVal86: TSFColor;
  FieldDecl87: TX3DInterfaceDeclaration;
  FieldVal87: TSFBool;
  ProtoInstance88: TX3DPrototypeNode;
  Viewpoint128: TViewpointNode;
  ProtoInstance88Inst: TX3DNode;
  GeoLocation129: TGeoLocationNode;
  Billboard130: TBillboardNode;
  Shape131: TShapeNode;
  Text132: TTextNode;
  FontStyle133: TFontStyleNode;
  Appearance134: TAppearanceNode;
  Material135: TMaterialNode;
  TouchSensor136: TTouchSensorNode;
  BooleanToggle137: TBooleanToggleNode;
  X3DExternalPrototype140: TX3DExternalPrototype;
  FieldDecl141: TX3DInterfaceDeclaration;
  FieldVal141: TSFBool;
  FieldDecl142: TX3DInterfaceDeclaration;
  FieldVal142: TSFBool;
  FieldDecl143: TX3DInterfaceDeclaration;
  FieldVal143: TX3DEvent;
  FieldDecl144: TX3DInterfaceDeclaration;
  FieldVal144: TX3DEvent;
  FieldDecl145: TX3DInterfaceDeclaration;
  FieldVal145: TX3DEvent;
  FieldDecl146: TX3DInterfaceDeclaration;
  FieldVal146: TX3DEvent;
  ProtoInstance147: TX3DPrototypeNode;
  ProtoInstance147Inst: TX3DNode;

class function TSafeGeoViewpointNode.ProjectionType: TProjectionType;
begin
  Result := ptPerspective;
end;

procedure InitCaliforniaCampusesPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Geospatial'] := 1;
X3D0.Meta['title'] := 'CaliforniaCampuses.x3d';
X3D0.Meta['description'] := 'Viewpoints and tour of California campuses';
X3D0.Meta['creator'] := 'Don Brutzman, Dale Tourtelotte, Mike Bailey, Don McGregor';
X3D0.Meta['created'] := '4 March 2010';
X3D0.Meta['modified'] := '20 October 2019';
X3D0.Meta['reference'] := 'CaliforniaCampuses.kml';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d-earth';
X3D0.Meta['reference'] := 'http://x3d-earth.nps.edu';
X3D0.Meta['reference'] := 'http://hamming.uc.nps.edu';
X3D0.Meta['subject'] := 'X3D Earth';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/Basic/Geospatial/CaliforniaCampuses.x3d';
X3D0.Meta['reference'] := 'http://mmog.ern.nps.edu/California/California.x3d';
X3D0.Meta['warning'] := 'under development';
X3D0.Meta['warning'] := 'mmog.ern.nps.edu restricted to internal access within NPS firewall only';
X3D0.Meta['generator'] := 'KmlToX3dViewpoints.xslt';
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['license'] := 'https://savage.nps.edu/Savage/license.html';
Group20 := TGroupNode.Create;
WorldInfo21 := TWorldInfoNode.Create;
WorldInfo21.Title := 'CaliforniaCampuses.x3d';
Group20.FdChildren.Add(WorldInfo21);
Switch22 := TSwitchNode.Create;
Switch22.X3DName := 'SwitchGlobes';
Switch22.WhichChoice := 0;
{ Select globe of interest. Warning: may need to keep alternate globes commented out to prevent browser caching. }
Inline23 := TInlineNode.Create;
Inline23.SetUrl(['http://x3d-earth.nps.edu/osmdemo.x3d']);
Switch22.FdChildren.Add(Inline23);
{ <Inline load='false' url='"http://mmog.ern.nps.edu/California/California.x3d"'/> }
{ <Inline load='false' url='"http://x3d-earth.nps.edu/7_levels_plus/tiles/0/globe.x3d"'/> }
{ <Inline load='false' url='"http://x3d-earth.nps.edu/globe/MBARI1MinuteBathy/world.x3d"'/> }
{ <Inline load='false' url='"http://x3d-earth.nps.edu/globe/SRTM30Plus/world.x3d"'/> }
Group20.FdChildren.Add(Switch22);
NavigationInfo24 := TNavigationInfoNode.Create;
NavigationInfo24.SetTransitionType(['ANIMATE']);
end;

procedure InitCaliforniaCampusesPart1;
begin
Group20.FdChildren.Add(NavigationInfo24);
Group25 := TGroupNode.Create;
Group25.X3DName := 'PlacemarkGroup';
GeoViewpoint26 := TSafeGeoViewpointNode.Create;
GeoViewpoint26.X3DName := 'View01';
GeoViewpoint26.Description := 'Naval Postgraduate School';
GeoViewpoint26.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint26.Position := Vector3(36.595599, -121.877148, 250000);
Group25.FdChildren.Add(GeoViewpoint26);
GeoViewpoint27 := TSafeGeoViewpointNode.Create;
GeoViewpoint27.X3DName := 'View02';
GeoViewpoint27.Description := 'University of California Davis';
GeoViewpoint27.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint27.Position := Vector3(38.53650615157984, -121.7489628616831, 250000);
Group25.FdChildren.Add(GeoViewpoint27);
GeoViewpoint28 := TSafeGeoViewpointNode.Create;
GeoViewpoint28.X3DName := 'View03';
GeoViewpoint28.Description := 'University of California Berkeley';
GeoViewpoint28.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint28.Position := Vector3(37.86963434512325, -122.2593873127355, 250000);
Group25.FdChildren.Add(GeoViewpoint28);
GeoViewpoint29 := TSafeGeoViewpointNode.Create;
GeoViewpoint29.X3DName := 'View04';
GeoViewpoint29.Description := 'University of California San Francisco';
GeoViewpoint29.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint29.Position := Vector3(37.76340647188392, -122.4582475377715, 250000);
Group25.FdChildren.Add(GeoViewpoint29);
GeoViewpoint30 := TSafeGeoViewpointNode.Create;
GeoViewpoint30.X3DName := 'View05';
GeoViewpoint30.Description := 'University of California Santa Cruz';
GeoViewpoint30.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint30.Position := Vector3(36.99628443046043, -122.0534325473795, 250000);
Group25.FdChildren.Add(GeoViewpoint30);
GeoViewpoint31 := TSafeGeoViewpointNode.Create;
GeoViewpoint31.X3DName := 'View06';
GeoViewpoint31.Description := 'University of California Merced';
GeoViewpoint31.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint31.Position := Vector3(37.365508575977, -120.4252597059142, 250000);
Group25.FdChildren.Add(GeoViewpoint31);
GeoViewpoint32 := TSafeGeoViewpointNode.Create;
end;

procedure InitCaliforniaCampusesPart2;
begin
GeoViewpoint32.X3DName := 'View07';
GeoViewpoint32.Description := 'University of California Santa Barbara';
GeoViewpoint32.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint32.Position := Vector3(34.41124450961521, -119.8479940053906, 250000);
Group25.FdChildren.Add(GeoViewpoint32);
GeoViewpoint33 := TSafeGeoViewpointNode.Create;
GeoViewpoint33.X3DName := 'View08';
GeoViewpoint33.Description := 'University of California Los Angeles';
GeoViewpoint33.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint33.Position := Vector3(34.07224474392262, -118.4408472225642, 250000);
Group25.FdChildren.Add(GeoViewpoint33);
GeoViewpoint34 := TSafeGeoViewpointNode.Create;
GeoViewpoint34.X3DName := 'View09';
GeoViewpoint34.Description := 'University of California Irvine';
GeoViewpoint34.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint34.Position := Vector3(33.64623283675919, -117.8427064139082, 250000);
Group25.FdChildren.Add(GeoViewpoint34);
GeoViewpoint35 := TSafeGeoViewpointNode.Create;
GeoViewpoint35.X3DName := 'View10';
GeoViewpoint35.Description := 'University of California Riverside';
GeoViewpoint35.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint35.Position := Vector3(33.97350567066717, -117.3281649569839, 250000);
Group25.FdChildren.Add(GeoViewpoint35);
GeoViewpoint36 := TSafeGeoViewpointNode.Create;
GeoViewpoint36.X3DName := 'View11';
GeoViewpoint36.Description := 'University of California San Diego';
GeoViewpoint36.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint36.Position := Vector3(32.87612136607509, -117.2367298240259, 250000);
Group25.FdChildren.Add(GeoViewpoint36);
GeoViewpoint37 := TSafeGeoViewpointNode.Create;
GeoViewpoint37.X3DName := 'View12';
GeoViewpoint37.Description := 'Humboldt State University';
GeoViewpoint37.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint37.Position := Vector3(40.87630235623448, -124.0785789217266, 250000);
Group25.FdChildren.Add(GeoViewpoint37);
GeoViewpoint38 := TSafeGeoViewpointNode.Create;
GeoViewpoint38.X3DName := 'View13';
GeoViewpoint38.Description := 'California State University, Chico';
GeoViewpoint38.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint38.Position := Vector3(39.73031527724385, -121.8453722745223, 250000);
end;

procedure InitCaliforniaCampusesPart3;
begin
Group25.FdChildren.Add(GeoViewpoint38);
GeoViewpoint39 := TSafeGeoViewpointNode.Create;
GeoViewpoint39.X3DName := 'View14';
GeoViewpoint39.Description := 'California State University Sacramento';
GeoViewpoint39.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint39.Position := Vector3(38.5626517618963, -121.4244636520556, 250000);
Group25.FdChildren.Add(GeoViewpoint39);
GeoViewpoint40 := TSafeGeoViewpointNode.Create;
GeoViewpoint40.X3DName := 'View15';
GeoViewpoint40.Description := 'Sonoma State University';
GeoViewpoint40.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint40.Position := Vector3(38.33922929793606, -122.6744333530031, 250000);
Group25.FdChildren.Add(GeoViewpoint40);
GeoViewpoint41 := TSafeGeoViewpointNode.Create;
GeoViewpoint41.X3DName := 'View16';
GeoViewpoint41.Description := 'California Maritime Academy';
GeoViewpoint41.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint41.Position := Vector3(38.06907065059484, -122.2309147135222, 250000);
Group25.FdChildren.Add(GeoViewpoint41);
GeoViewpoint42 := TSafeGeoViewpointNode.Create;
GeoViewpoint42.X3DName := 'View17';
GeoViewpoint42.Description := 'San Francisco State University';
GeoViewpoint42.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint42.Position := Vector3(37.722876, -122.4781512190666, 250000);
Group25.FdChildren.Add(GeoViewpoint42);
GeoViewpoint43 := TSafeGeoViewpointNode.Create;
GeoViewpoint43.X3DName := 'View18';
GeoViewpoint43.Description := 'California State University, East Bay';
GeoViewpoint43.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint43.Position := Vector3(37.65707914139907, -122.0569190659761, 250000);
Group25.FdChildren.Add(GeoViewpoint43);
GeoViewpoint44 := TSafeGeoViewpointNode.Create;
GeoViewpoint44.X3DName := 'View19';
GeoViewpoint44.Description := 'California State University Stanislaus';
GeoViewpoint44.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint44.Position := Vector3(37.52552478005697, -120.8563508560606, 250000);
Group25.FdChildren.Add(GeoViewpoint44);
GeoViewpoint45 := TSafeGeoViewpointNode.Create;
GeoViewpoint45.X3DName := 'View20';
GeoViewpoint45.Description := 'San Jose State University';
end;

procedure InitCaliforniaCampusesPart4;
begin
GeoViewpoint45.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint45.Position := Vector3(37.33580940527095, -121.8815343755784, 250000);
Group25.FdChildren.Add(GeoViewpoint45);
GeoViewpoint46 := TSafeGeoViewpointNode.Create;
GeoViewpoint46.X3DName := 'View21';
GeoViewpoint46.Description := 'California State University, Monterey Bay';
GeoViewpoint46.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint46.Position := Vector3(36.6538071781493, -121.7984465276711, 250000);
Group25.FdChildren.Add(GeoViewpoint46);
GeoViewpoint47 := TSafeGeoViewpointNode.Create;
GeoViewpoint47.X3DName := 'View22';
GeoViewpoint47.Description := 'Fresno State University';
GeoViewpoint47.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint47.Position := Vector3(36.812166, -119.7451552005852, 250000);
Group25.FdChildren.Add(GeoViewpoint47);
GeoViewpoint48 := TSafeGeoViewpointNode.Create;
GeoViewpoint48.X3DName := 'View23';
GeoViewpoint48.Description := 'California State University, Bakersfield';
GeoViewpoint48.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint48.Position := Vector3(35.350804, -119.1043226128032, 250000);
Group25.FdChildren.Add(GeoViewpoint48);
GeoViewpoint49 := TSafeGeoViewpointNode.Create;
GeoViewpoint49.X3DName := 'View24';
GeoViewpoint49.Description := 'California Polytechnic State University';
GeoViewpoint49.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint49.Position := Vector3(35.30115692599171, -120.6595761796351, 250000);
Group25.FdChildren.Add(GeoViewpoint49);
GeoViewpoint50 := TSafeGeoViewpointNode.Create;
GeoViewpoint50.X3DName := 'View25';
GeoViewpoint50.Description := 'California State University, Channel Islands';
GeoViewpoint50.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint50.Position := Vector3(34.1624126428852, -119.0425264841287, 250000);
Group25.FdChildren.Add(GeoViewpoint50);
GeoViewpoint51 := TSafeGeoViewpointNode.Create;
GeoViewpoint51.X3DName := 'View26';
GeoViewpoint51.Description := 'California State University, Northridge';
GeoViewpoint51.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint51.Position := Vector3(34.23959265263849, -118.5284272400904, 250000);
Group25.FdChildren.Add(GeoViewpoint51);
GeoViewpoint52 := TSafeGeoViewpointNode.Create;
end;

procedure InitCaliforniaCampusesPart5;
begin
GeoViewpoint52.X3DName := 'View27';
GeoViewpoint52.Description := 'California State University, Los Angeles';
GeoViewpoint52.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint52.Position := Vector3(34.06645996626264, -118.1682050902557, 250000);
Group25.FdChildren.Add(GeoViewpoint52);
GeoViewpoint53 := TSafeGeoViewpointNode.Create;
GeoViewpoint53.X3DName := 'View28';
GeoViewpoint53.Description := 'California State Polytechnic University, Pomona';
GeoViewpoint53.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint53.Position := Vector3(34.05727150000314, -117.8215320234812, 250000);
Group25.FdChildren.Add(GeoViewpoint53);
GeoViewpoint54 := TSafeGeoViewpointNode.Create;
GeoViewpoint54.X3DName := 'View29';
GeoViewpoint54.Description := 'California State University, San Bernardino';
GeoViewpoint54.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint54.Position := Vector3(34.18180116432101, -117.3243676664719, 250000);
Group25.FdChildren.Add(GeoViewpoint54);
GeoViewpoint55 := TSafeGeoViewpointNode.Create;
GeoViewpoint55.X3DName := 'View30';
GeoViewpoint55.Description := 'California State University, Fullerton';
GeoViewpoint55.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint55.Position := Vector3(33.882522, -117.8868367869023, 250000);
Group25.FdChildren.Add(GeoViewpoint55);
GeoViewpoint56 := TSafeGeoViewpointNode.Create;
GeoViewpoint56.X3DName := 'View31';
GeoViewpoint56.Description := 'California State University Dominguez Hills';
GeoViewpoint56.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint56.Position := Vector3(33.86463396857103, -118.2553596272055, 250000);
Group25.FdChildren.Add(GeoViewpoint56);
GeoViewpoint57 := TSafeGeoViewpointNode.Create;
GeoViewpoint57.X3DName := 'View32';
GeoViewpoint57.Description := 'California State University, Long Beach';
GeoViewpoint57.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint57.Position := Vector3(33.78196696470824, -118.112678253688, 250000);
Group25.FdChildren.Add(GeoViewpoint57);
GeoViewpoint58 := TSafeGeoViewpointNode.Create;
GeoViewpoint58.X3DName := 'View33';
GeoViewpoint58.Description := 'California State University, San Marcos';
GeoViewpoint58.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint58.Position := Vector3(33.12837619265174, -117.1600194071002, 250000);
end;

procedure InitCaliforniaCampusesPart6;
begin
Group25.FdChildren.Add(GeoViewpoint58);
GeoViewpoint59 := TSafeGeoViewpointNode.Create;
GeoViewpoint59.X3DName := 'View34';
GeoViewpoint59.Description := 'San Diego State University';
GeoViewpoint59.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint59.Position := Vector3(32.77593126586385, -117.0722876242553, 250000);
Group25.FdChildren.Add(GeoViewpoint59);
GeoViewpoint60 := TSafeGeoViewpointNode.Create;
GeoViewpoint60.X3DName := 'View35';
GeoViewpoint60.Description := 'CENIC';
GeoViewpoint60.Orientation := Vector4(1, 0, 0, -1.57);
GeoViewpoint60.Position := Vector3(33.879947, -118.027903, 250000);
Group25.FdChildren.Add(GeoViewpoint60);
Group20.FdChildren.Add(Group25);
{ ==================== }
X3DExternalPrototype61 := TX3DExternalPrototype.Create;
X3DExternalPrototype61.X3DName := 'CrossHair';
X3DExternalPrototype61.UrlList.Send(['../../Savage/Tools/HeadsUpDisplays/CrossHairPrototype.x3d#CrossHair', 'https://savage.nps.edu/Savage/Tools/HeadsUpDisplays/CrossHairPrototype.x3d#CrossHair', '../../Savage/Tools/HeadsUpDisplays/CrossHairPrototype.wrl#CrossHair', 'https://savage.nps.edu/Savage/Tools/HeadsUpDisplays/CrossHairPrototype.wrl#CrossHair']);
FieldVal62 := TSFBool.CreateUndefined(nil, False, 'enabled');
FieldDecl62 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl62.FieldOrEvent := FieldVal62;
FieldVal62.ParentInterfaceDeclaration := FieldDecl62;
X3DExternalPrototype61.InterfaceDeclarations.Add(FieldDecl62);
FieldVal63 := TSFBool.CreateEvent(nil, 'set_enabled', True);
FieldDecl63 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl63.FieldOrEvent := FieldVal63;
FieldVal63.ParentInterfaceDeclaration := FieldDecl63;
X3DExternalPrototype61.InterfaceDeclarations.Add(FieldDecl63);
FieldVal64 := TSFColor.CreateUndefined(nil, True, 'markerColor');
FieldDecl64 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl64.FieldOrEvent := FieldVal64;
FieldVal64.ParentInterfaceDeclaration := FieldDecl64;
X3DExternalPrototype61.InterfaceDeclarations.Add(FieldDecl64);
FieldVal65 := TSFVec3f.CreateUndefined(nil, True, 'scale');
FieldDecl65 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl65.FieldOrEvent := FieldVal65;
FieldVal65.ParentInterfaceDeclaration := FieldDecl65;
X3DExternalPrototype61.InterfaceDeclarations.Add(FieldDecl65);
FieldVal66 := TSFVec3f.CreateUndefined(nil, True, 'positionOffsetFromCamera');
FieldDecl66 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitCaliforniaCampusesPart7;
begin
FieldDecl66.FieldOrEvent := FieldVal66;
FieldVal66.ParentInterfaceDeclaration := FieldDecl66;
X3DExternalPrototype61.InterfaceDeclarations.Add(FieldDecl66);
if X3D0.BaseUrl <> '' then X3DExternalPrototype61.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype61.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype61.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype61);
ProtoInstance67 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype61);
ProtoInstance67.X3DName := 'CrossHairInstance';
if (ProtoInstance67 <> nil) and (ProtoInstance67.Field('enabled') <> nil) then (ProtoInstance67.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance67 <> nil) and (ProtoInstance67.Field('markerColor') <> nil) then (ProtoInstance67.Field('markerColor') as TSFColor).Value := Vector3(0.1, 0.8, 0.1);
if (ProtoInstance67 <> nil) and (ProtoInstance67.Field('scale') <> nil) then (ProtoInstance67.Field('scale') as TSFVec3f).Value := Vector3(0.5, 0.5, 0.5);
if (ProtoInstance67 <> nil) and (ProtoInstance67.Field('positionOffsetFromCamera') <> nil) then (ProtoInstance67.Field('positionOffsetFromCamera') as TSFVec3f).Value := Vector3(0, 0, -5);
ProtoInstance67Inst := nil;
if ProtoInstance67 <> nil then
  try
    ProtoInstance67Inst := ProtoInstance67.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance67);
      ProtoInstance67Inst := nil;
    end;
  end;
if ProtoInstance67Inst <> nil then Group20.FdChildren.Add(ProtoInstance67Inst);
{ ==================== }
X3DExternalPrototype72 := TX3DExternalPrototype.Create;
X3DExternalPrototype72.X3DName := 'HeadsUpDisplay';
X3DExternalPrototype72.UrlList.Send(['../../../X3dForWebAuthors/Chapter14Prototypes/HeadsUpDisplayPrototype.x3d#HeadsUpDisplay', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/HeadsUpDisplayPrototype.x3d#HeadsUpDisplay', '../../../X3dForWebAuthors/Chapter14Prototypes/HeadsUpDisplayPrototype.wrl#HeadsUpDisplay', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/HeadsUpDisplayPrototype.wrl#HeadsUpDisplay']);
FieldVal73 := TMFNode.CreateUndefined(nil, True, 'children');
FieldDecl73 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl73.FieldOrEvent := FieldVal73;
FieldVal73.ParentInterfaceDeclaration := FieldDecl73;
X3DExternalPrototype72.InterfaceDeclarations.Add(FieldDecl73);
FieldVal74 := TSFVec3f.CreateUndefined(nil, True, 'screenOffset');
FieldDecl74 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl74.FieldOrEvent := FieldVal74;
FieldVal74.ParentInterfaceDeclaration := FieldDecl74;
X3DExternalPrototype72.InterfaceDeclarations.Add(FieldDecl74);
FieldVal75 := TSFVec3f.CreateEvent(nil, 'position_changed', False);
FieldDecl75 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl75.FieldOrEvent := FieldVal75;
FieldVal75.ParentInterfaceDeclaration := FieldDecl75;
X3DExternalPrototype72.InterfaceDeclarations.Add(FieldDecl75);
FieldVal76 := TSFRotation.CreateEvent(nil, 'orientation_changed', False);
FieldDecl76 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl76.FieldOrEvent := FieldVal76;
FieldVal76.ParentInterfaceDeclaration := FieldDecl76;
X3DExternalPrototype72.InterfaceDeclarations.Add(FieldDecl76);
if X3D0.BaseUrl <> '' then X3DExternalPrototype72.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype72.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype72.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
end;

procedure InitCaliforniaCampusesPart8;
begin
X3D0.AddPrototype(X3DExternalPrototype72);
{ ==================== }
X3DExternalPrototype77 := TX3DExternalPrototype.Create;
X3DExternalPrototype77.X3DName := 'ViewpointSequencer';
X3DExternalPrototype77.UrlList.Send(['../../Savage/Tools/Animation/ViewpointSequencerPrototype.x3d#ViewpointSequencer', 'https://savage.nps.edu/Savage/Tools/Animation/ViewpointSequencerPrototype.x3d#ViewpointSequencer', '../../Savage/Tools/Animation/ViewpointSequencerPrototype.wrl#ViewpointSequencer', 'https://savage.nps.edu/Savage/Tools/Animation/ViewpointSequencerPrototype.wrl#ViewpointSequencer']);
FieldVal78 := TMFNode.CreateUndefined(nil, False, 'viewpoints');
FieldDecl78 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl78.FieldOrEvent := FieldVal78;
FieldVal78.ParentInterfaceDeclaration := FieldDecl78;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl78);
FieldVal79 := TSFTime.CreateUndefined(nil, True, 'interval');
FieldDecl79 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl79.FieldOrEvent := FieldVal79;
FieldVal79.ParentInterfaceDeclaration := FieldDecl79;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl79);
FieldVal80 := TSFBool.CreateUndefined(nil, True, 'enabled');
FieldDecl80 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl80.FieldOrEvent := FieldVal80;
FieldVal80.ParentInterfaceDeclaration := FieldDecl80;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl80);
FieldVal81 := TSFBool.CreateEvent(nil, 'set_enabled', True);
FieldDecl81 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl81.FieldOrEvent := FieldVal81;
FieldVal81.ParentInterfaceDeclaration := FieldDecl81;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl81);
FieldVal82 := TSFBool.CreateEvent(nil, 'previous', True);
FieldDecl82 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl82.FieldOrEvent := FieldVal82;
FieldVal82.ParentInterfaceDeclaration := FieldDecl82;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl82);
FieldVal83 := TSFBool.CreateEvent(nil, 'next', True);
FieldDecl83 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl83.FieldOrEvent := FieldVal83;
FieldVal83.ParentInterfaceDeclaration := FieldDecl83;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl83);
FieldVal84 := TMFString.CreateUndefined(nil, True, 'toggleMessage');
FieldDecl84 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl84.FieldOrEvent := FieldVal84;
FieldVal84.ParentInterfaceDeclaration := FieldDecl84;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl84);
end;

procedure InitCaliforniaCampusesPart9;
begin
FieldVal85 := TSFFloat.CreateUndefined(nil, False, 'toggleMessageFontSize');
FieldDecl85 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl85.FieldOrEvent := FieldVal85;
FieldVal85.ParentInterfaceDeclaration := FieldDecl85;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl85);
FieldVal86 := TSFColor.CreateUndefined(nil, True, 'toggleMessageColor');
FieldDecl86 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl86.FieldOrEvent := FieldVal86;
FieldVal86.ParentInterfaceDeclaration := FieldDecl86;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl86);
FieldVal87 := TSFBool.CreateUndefined(nil, True, 'traceEnabled');
FieldDecl87 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl87.FieldOrEvent := FieldVal87;
FieldVal87.ParentInterfaceDeclaration := FieldDecl87;
X3DExternalPrototype77.InterfaceDeclarations.Add(FieldDecl87);
if X3D0.BaseUrl <> '' then X3DExternalPrototype77.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype77.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype77.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype77);
ProtoInstance88 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype77);
ProtoInstance88.X3DName := 'ViewpointTour';
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('interval') <> nil) then (ProtoInstance88.Field('interval') as TSFTime).Value := 30;
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('enabled') <> nil) then (ProtoInstance88.Field('enabled') as TSFBool).Value := True;
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('toggleMessage') <> nil) then (ProtoInstance88.Field('toggleMessage') as TMFString).Send(['ViewpointSequencer tour']);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Clear;
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint26);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint27);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint28);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint29);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint30);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint31);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint32);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint33);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint34);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint35);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint36);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint37);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint38);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint39);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint40);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint41);
end;

procedure InitCaliforniaCampusesPart10;
begin
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint42);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint43);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint44);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint45);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint46);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint47);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint48);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint49);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint50);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint51);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint52);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint53);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint54);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint55);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint56);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint57);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint58);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint59);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(GeoViewpoint60);
Viewpoint128 := TViewpointNode.Create;
Viewpoint128.X3DName := 'View4';
Viewpoint128.Description := 'View four (-X axis)';
Viewpoint128.Orientation := Vector4(0, 1, 0, -1.57);
Viewpoint128.Position := Vector3(-10, 0, 0);
if (ProtoInstance88 <> nil) and (ProtoInstance88.Field('viewpoints') <> nil) then (ProtoInstance88.Field('viewpoints') as TMFNode).Add(Viewpoint128);
{ initially enabled is off, scene provides selectable text to activate }
ProtoInstance88Inst := nil;
if ProtoInstance88 <> nil then
  try
    ProtoInstance88Inst := ProtoInstance88.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance88);
      ProtoInstance88Inst := nil;
    end;
  end;
if ProtoInstance88Inst <> nil then Group20.FdChildren.Add(ProtoInstance88Inst);
{ ==================== }
GeoLocation129 := TGeoLocationNode.Create;
GeoLocation129.GeoCoords := Vector3Double(36.595599, -121.877148, 624990);
Billboard130 := TBillboardNode.Create;
Billboard130.AxisOfRotation := Vector3(0, 0, 0);
Shape131 := TShapeNode.Create;
Text132 := TTextNode.Create;
Text132.SetText(['ViewpointSequencer tour']);
FontStyle133 := TFontStyleNode.Create;
FontStyle133.Justify := fjMiddle;
FontStyle133.JustifyMinor := fjMiddle;
Text132.FontStyle := FontStyle133;
end;

procedure InitCaliforniaCampusesPart11;
begin
Shape131.Geometry := Text132;
Appearance134 := TAppearanceNode.Create;
Material135 := TMaterialNode.Create;
Material135.AmbientIntensity := 0.25;
Material135.DiffuseColor := Vector3(0.795918, 0.505869, 0.093315);
Material135.Shininess := 0.39;
Material135.SpecularColor := Vector3(0.923469, 0.428866, 0.006369);
Appearance134.Material := Material135;
Shape131.Appearance := Appearance134;
Billboard130.FdChildren.Add(Shape131);
GeoLocation129.FdChildren.Add(Billboard130);
TouchSensor136 := TTouchSensorNode.Create;
TouchSensor136.X3DName := 'TourTouch';
TouchSensor136.Description := 'Touch text to turn tour on/off';
GeoLocation129.FdChildren.Add(TouchSensor136);
BooleanToggle137 := TBooleanToggleNode.Create;
BooleanToggle137.X3DName := 'TourToggle';
GeoLocation129.FdChildren.Add(BooleanToggle137);
{ ROUTE TourTouch.isActive TO TourToggle.set_boolean }
SafeAddRoute(GeoLocation129, TouchSensor136.EventIsActive, BooleanToggle137.EventSet_boolean);
{ ROUTE TourToggle.toggle TO ViewpointTour.set_enabled }
if ProtoInstance88 <> nil then SafeAddRoute(GeoLocation129, BooleanToggle137.FdToggle.EventOut, ProtoInstance88.FieldOrEvent('set_enabled'));
Group20.FdChildren.Add(GeoLocation129);
{ ==================== }
X3DExternalPrototype140 := TX3DExternalPrototype.Create;
X3DExternalPrototype140.X3DName := 'ViewPositionOrientation';
X3DExternalPrototype140.UrlList.Send(['../../Savage/Tools/Authoring/ViewPositionOrientationPrototype.x3d#ViewPositionOrientation', 'https://savage.nps.edu/Savage/Tools/Authoring/ViewPositionOrientationPrototype.x3d#ViewPositionOrientation', '../../Savage/Tools/Authoring/ViewPositionOrientationPrototype.wrl#ViewPositionOrientation', 'https://savage.nps.edu/Savage/Tools/Authoring/ViewPositionOrientationPrototype.wrl#ViewPositionOrientation']);
FieldVal141 := TSFBool.CreateUndefined(nil, True, 'enabled');
FieldDecl141 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl141.FieldOrEvent := FieldVal141;
FieldVal141.ParentInterfaceDeclaration := FieldDecl141;
X3DExternalPrototype140.InterfaceDeclarations.Add(FieldDecl141);
FieldVal142 := TSFBool.CreateUndefined(nil, False, 'traceEnabled');
FieldDecl142 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl142.FieldOrEvent := FieldVal142;
FieldVal142.ParentInterfaceDeclaration := FieldDecl142;
X3DExternalPrototype140.InterfaceDeclarations.Add(FieldDecl142);
FieldVal143 := TSFBool.CreateEvent(nil, 'set_traceEnabled', True);
FieldDecl143 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl143.FieldOrEvent := FieldVal143;
end;

procedure InitCaliforniaCampusesPart12;
begin
FieldVal143.ParentInterfaceDeclaration := FieldDecl143;
X3DExternalPrototype140.InterfaceDeclarations.Add(FieldDecl143);
FieldVal144 := TSFVec3f.CreateEvent(nil, 'position_changed', False);
FieldDecl144 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl144.FieldOrEvent := FieldVal144;
FieldVal144.ParentInterfaceDeclaration := FieldDecl144;
X3DExternalPrototype140.InterfaceDeclarations.Add(FieldDecl144);
FieldVal145 := TSFRotation.CreateEvent(nil, 'orientation_changed', False);
FieldDecl145 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl145.FieldOrEvent := FieldVal145;
FieldVal145.ParentInterfaceDeclaration := FieldDecl145;
X3DExternalPrototype140.InterfaceDeclarations.Add(FieldDecl145);
FieldVal146 := TMFString.CreateEvent(nil, 'outputViewpointString', False);
FieldDecl146 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl146.FieldOrEvent := FieldVal146;
FieldVal146.ParentInterfaceDeclaration := FieldDecl146;
X3DExternalPrototype140.InterfaceDeclarations.Add(FieldDecl146);
if X3D0.BaseUrl <> '' then X3DExternalPrototype140.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype140.BaseUrl := 'castle-data:/';
try
  X3DExternalPrototype140.LoadReferenced(X3D0.ForceVersion);
except
  on E: Exception do
    WriteLnWarning('EXTERNPROTO', E.Message);
end;
X3D0.AddPrototype(X3DExternalPrototype140);
ProtoInstance147 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype140);
ProtoInstance147.X3DName := 'ExampleViewPositionOrientation';
if (ProtoInstance147 <> nil) and (ProtoInstance147.Field('enabled') <> nil) then (ProtoInstance147.Field('enabled') as TSFBool).Value := False;
ProtoInstance147Inst := nil;
if ProtoInstance147 <> nil then
  try
    ProtoInstance147Inst := ProtoInstance147.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance147);
      ProtoInstance147Inst := nil;
    end;
  end;
if ProtoInstance147Inst <> nil then Group20.FdChildren.Add(ProtoInstance147Inst);
{ ==================== }
X3D0.AddChildren([Group20]);
end;

function CreateCaliforniaCampuses: TX3DRootNode;
begin
  EnableBlockingDownloads := True;
  InitCaliforniaCampusesPart0;
  InitCaliforniaCampusesPart1;
  InitCaliforniaCampusesPart2;
  InitCaliforniaCampusesPart3;
  InitCaliforniaCampusesPart4;
  InitCaliforniaCampusesPart5;
  InitCaliforniaCampusesPart6;
  InitCaliforniaCampusesPart7;
  InitCaliforniaCampusesPart8;
  InitCaliforniaCampusesPart9;
  InitCaliforniaCampusesPart10;
  InitCaliforniaCampusesPart11;
  InitCaliforniaCampusesPart12;
  Result := X3D0;
end;

begin
end.
