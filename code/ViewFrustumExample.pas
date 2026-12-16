unit ViewFrustumExample;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateViewFrustumExample: TX3DRootNode;

implementation

uses CastleVectors, CastleDownload;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  X3DExternalPrototype16: TX3DExternalPrototype;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TSFNode;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFNode;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFBool;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFColor;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFColor;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFFloat;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFFloat;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFBool;
  WorldInfo25: TWorldInfoNode;
  Viewpoint26: TViewpointNode;
  Viewpoint27: TViewpointNode;
  Viewpoint28: TViewpointNode;
  Viewpoint29: TViewpointNode;
  NavigationInfo30: TNavigationInfoNode;
  ProtoInstance31: TX3DPrototypeNode;
  Viewpoint33: TViewpointNode;
  NavigationInfo35: TNavigationInfoNode;
  ProtoInstance31Inst: TX3DNode;
  Inline41: TInlineNode;
  Transform42: TTransformNode;
  Inline43: TInlineNode;

procedure InitViewFrustumExamplePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ViewFrustumExample.x3d';
X3D0.Meta['description'] := 'Display view frustum associated with a given pair of Viewpoint and NavigationInfo nodes, illustrating ProtoInstance reuse of a separately declared prototype.';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['translated'] := '16 August 2008';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:11:27 GMT';
X3D0.Meta['reference'] := 'ViewFrustumPrototype.x3d';
X3D0.Meta['drawing'] := 'ViewFrustumComputation.png';
X3D0.Meta['Image'] := 'ViewFrustumOverheadView.png';
X3D0.Meta['Image'] := 'ViewFrustumObliqueView.png';
X3D0.Meta['Image'] := 'ViewpointCalculator.png';
X3D0.Meta['Image'] := 'ViewpointCalculatorComposed.png';
X3D0.Meta['subject'] := 'view culling frustum';
X3D0.Meta['identifier'] := 'https://X3dGraphics.com/examples/X3dForWebAuthors/Chapter14Prototypes/ViewFrustumExample.x3d';
Group15 := TGroupNode.Create;
X3DExternalPrototype16 := TX3DExternalPrototype.Create;
X3DExternalPrototype16.X3DName := 'ViewFrustum';
X3DExternalPrototype16.UrlList.Send(['ViewFrustumPrototype.x3d#ViewFrustum']);
FieldVal17 := TSFNode.CreateUndefined(nil, False, 'ViewpointNode');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFNode.CreateUndefined(nil, False, 'NavigationInfoNode');
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFBool.CreateUndefined(nil, True, 'visible');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFColor.CreateUndefined(nil, True, 'lineColor');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
end;

procedure InitViewFrustumExamplePart1;
begin
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFColor.CreateUndefined(nil, True, 'frustumColor');
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFFloat.CreateUndefined(nil, True, 'transparency');
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFFloat.CreateUndefined(nil, True, 'aspectRatio');
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFBool.CreateUndefined(nil, False, 'trace');
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
X3DExternalPrototype16.InterfaceDeclarations.Add(FieldDecl24);
if X3D0.BaseUrl <> '' then X3DExternalPrototype16.BaseUrl := X3D0.BaseUrl else X3DExternalPrototype16.BaseUrl := 'castle-data:/';
X3DExternalPrototype16.LoadReferenced(X3D0.ForceVersion);
X3D0.AddPrototype(X3DExternalPrototype16);
WorldInfo25 := TWorldInfoNode.Create;
WorldInfo25.Title := 'ViewFrustumExample.x3d';
Group15.FdChildren.Add(WorldInfo25);
Viewpoint26 := TViewpointNode.Create;
Viewpoint26.Description := 'ViewFrustum from above, looking down';
Viewpoint26.Position := Vector3(0, 40, 0);
Viewpoint26.Orientation := Vector4(1, 0, 0, -1.57);
Group15.FdChildren.Add(Viewpoint26);
Viewpoint27 := TViewpointNode.Create;
Viewpoint27.Description := 'ViewFrustum from point of view';
Group15.FdChildren.Add(Viewpoint27);
Viewpoint28 := TViewpointNode.Create;
Viewpoint28.Description := 'ViewFrustum behind point of view';
Viewpoint28.Position := Vector3(0, 0, 15);
Group15.FdChildren.Add(Viewpoint28);
Viewpoint29 := TViewpointNode.Create;
end;

procedure InitViewFrustumExamplePart2;
begin
Viewpoint29.Description := 'ViewFrustum oblique side view';
Viewpoint29.Position := Vector3(-5, 5, 20);
Viewpoint29.Orientation := Vector4(0.8005, 0.5926, 0.0898, -0.3743);
Group15.FdChildren.Add(Viewpoint29);
NavigationInfo30 := TNavigationInfoNode.Create;
NavigationInfo30.SetType(['EXAMINE', 'FLY', 'ANY']);
Group15.FdChildren.Add(NavigationInfo30);
ProtoInstance31 := TX3DPrototypeNode.CreatePrototypeNode('', '', X3DExternalPrototype16);
Viewpoint33 := TViewpointNode.Create;
Viewpoint33.Description := 'ViewFrustum ViewpointNode';
if ProtoInstance31.Field('ViewpointNode') <> nil then (ProtoInstance31.Field('ViewpointNode') as TSFNode).Value := Viewpoint33;
NavigationInfo35 := TNavigationInfoNode.Create;
NavigationInfo35.VisibilityLimit := 15;
if ProtoInstance31.Field('NavigationInfoNode') <> nil then (ProtoInstance31.Field('NavigationInfoNode') as TSFNode).Value := NavigationInfo35;
if ProtoInstance31.Field('visible') <> nil then (ProtoInstance31.Field('visible') as TSFBool).Value := True;
if ProtoInstance31.Field('lineColor') <> nil then (ProtoInstance31.Field('lineColor') as TSFColor).Value := Vector3(0.9, 0.9, 0.9);
if ProtoInstance31.Field('frustumColor') <> nil then (ProtoInstance31.Field('frustumColor') as TSFColor).Value := Vector3(0.8, 0.8, 0.8);
if ProtoInstance31.Field('transparency') <> nil then (ProtoInstance31.Field('transparency') as TSFFloat).Value := 0.75;
if ProtoInstance31.Field('trace') <> nil then (ProtoInstance31.Field('trace') as TSFBool).Value := True;
ProtoInstance31Inst := ProtoInstance31.Instantiate;
Group15.FdChildren.Add(ProtoInstance31Inst);
Inline41 := TInlineNode.Create;
Inline41.X3DName := 'GridXZ';
Inline41.SetUrl(['GridXZ_20x20Fixed.x3d']);
Group15.FdChildren.Add(Inline41);
Transform42 := TTransformNode.Create;
Transform42.Scale := Vector3(5, 5, 5);
Inline43 := TInlineNode.Create;
Inline43.X3DName := 'CoordinateAxes';
Inline43.SetUrl(['CoordinateAxes.x3d']);
Transform42.FdChildren.Add(Inline43);
Group15.FdChildren.Add(Transform42);
X3D0.AddChildren([Group15]);
end;

function CreateViewFrustumExample: TX3DRootNode;
begin
  EnableBlockingDownloads := True;
  InitViewFrustumExamplePart0;
  InitViewFrustumExamplePart1;
  InitViewFrustumExamplePart2;
  Result := X3D0;
end;

begin
end.
