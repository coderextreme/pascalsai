unit ViewFrustumPrototype;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateViewFrustumPrototype: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, X3DTime, Math, CastleLog;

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

type
  TViewFrustumPrototypeExtrusionHelper = class
  public
    procedure BindNode(Node: TX3DNode);
    procedure SpineReceive(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
  end;

var
  X3D0: TX3DRootNode;
  Group15: TGroupNode;
  WorldInfo16: TWorldInfoNode;
  ProtoDeclare17: TX3DPrototype;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFNode;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFNode;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFBool;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFColor;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFColor;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFFloat;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFFloat;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFBool;
  Switch28: TSwitchNode;
  Transform29: TTransformNode;
  Transform30: TTransformNode;
  Shape31: TShapeNode;
  IndexedLineSet32: TIndexedLineSetNode;
  Coordinate33: TCoordinateNode;
  Appearance34: TAppearanceNode;
  Material35: TMaterialNode;
  Shape36: TShapeNode;
  Extrusion37: TExtrusionNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Shape40: TShapeNode;
  Sphere41: TSphereNode;
  Script43: TScriptNode;
  FieldVal44: TSFBool;
  FieldVal45: TX3DEvent;
  FieldVal46: TSFNode;
  FieldVal47: TSFNode;
  FieldVal48: TSFNode;
  FieldVal50: TSFNode;
  FieldVal52: TX3DEvent;
  FieldVal53: TSFFloat;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TX3DEvent;
  FieldVal57: TX3DEvent;
  FieldVal58: TX3DEvent;
  FieldVal59: TSFBool;
  Anchor66: TAnchorNode;
  Shape67: TShapeNode;
  Appearance68: TAppearanceNode;
  Material69: TMaterialNode;
  Text70: TTextNode;
  FontStyle71: TFontStyleNode;
  CompiledViewFrustumPrototypeExtrusionHelper: TViewFrustumPrototypeExtrusionHelper;

procedure TViewFrustumPrototypeExtrusionHelper.BindNode(Node: TX3DNode);
begin
  (Node as TExtrusionNode).EventSet_spine.AddNotification({$ifdef FPC}@{$endif}SpineReceive);
end;

procedure TViewFrustumPrototypeExtrusionHelper.SpineReceive(const Event: TX3DEvent; const Value: TX3DField; const Time: TX3DTime);
var
  Ext: TExtrusionNode;
  NewSpine: TMFVec3f;
begin
  Ext := Event.ParentNode as TExtrusionNode;
  NewSpine := Value as TMFVec3f;
  if not Ext.FdSpine.Equals(NewSpine) then
  begin
    Ext.FdSpine.AssignValue(NewSpine);
    Ext.FdSpine.Changed;
  end;
end;

procedure AddLinePickGeometry(const AParent: TX3DNode; const AGeometry: TX3DNode);
var
  CoordNode: TCoordinateNode;
  Pts: TMFVec3f;
  VC, CoordIdx: TMFInt32;
  PtIdx, Seg, Cnt, S, Idx1, Idx2, I: Integer;
  ParentGroup: TAbstractGroupingNode;

  procedure AddProxyCylinder(const Pt1, Pt2: TVector3);
  var
    D, M, RAxis: TVector3;
    L, ALen, CA, RAng: Single;
    R: TVector4;
    TN: TTransformNode;
    SN: TShapeNode;
    CN: TCylinderNode;
    AN: TAppearanceNode;
    MN: TMaterialNode;
  begin
    D := Pt2 - Pt1;
    L := Sqrt(Sqr(D.X) + Sqr(D.Y) + Sqr(D.Z));
    if L < 0.0001 then Exit;
    D := Vector3(D.X / L, D.Y / L, D.Z / L);
    M := Vector3((Pt1.X + Pt2.X) * 0.5, (Pt1.Y + Pt2.Y) * 0.5, (Pt1.Z + Pt2.Z) * 0.5);

    if D.Y > 0.9999 then
      R := Vector4(0, 1, 0, 0)
    else if D.Y < -0.9999 then
      R := Vector4(1, 0, 0, Pi)
    else
    begin
      RAxis := Vector3(D.Z, 0, -D.X);
      ALen := Sqrt(Sqr(RAxis.X) + Sqr(RAxis.Y) + Sqr(RAxis.Z));
      if ALen > 0.0001 then
        RAxis := Vector3(RAxis.X / ALen, RAxis.Y / ALen, RAxis.Z / ALen)
      else
        RAxis := Vector3(1, 0, 0);
      CA := D.Y;
      if CA > 1.0 then CA := 1.0 else if CA < -1.0 then CA := -1.0;
      RAng := ArcCos(CA);
      R := Vector4(RAxis.X, RAxis.Y, RAxis.Z, RAng);
    end;

    TN := TTransformNode.Create;
    TN.FdTranslation.Value := M;
    TN.FdRotation.Value := R;

    SN := TShapeNode.Create;
    CN := TCylinderNode.Create;
    CN.FdRadius.Value := 0.025;
    CN.FdHeight.Value := L;
    SN.FdGeometry.Value := CN;

    AN := TAppearanceNode.Create;
    MN := TMaterialNode.Create;
    MN.FdTransparency.Value := 0.99;
    AN.FdMaterial.Value := MN;
    SN.FdAppearance.Value := AN;

    TN.FdChildren.Add(SN);
    ParentGroup.FdChildren.Add(TN);
  end;

begin
  if (AParent = nil) or (AGeometry = nil) then Exit;
  if not (AParent is TAbstractGroupingNode) then Exit;
  ParentGroup := AParent as TAbstractGroupingNode;

  if AGeometry is TLineSetNode then
  begin
    if TLineSetNode(AGeometry).FdCoord.Value = nil then Exit;
    if not (TLineSetNode(AGeometry).FdCoord.Value is TCoordinateNode) then Exit;
    CoordNode := TCoordinateNode(TLineSetNode(AGeometry).FdCoord.Value);
    Pts := CoordNode.FdPoint;
    if Pts.Count < 2 then Exit;

    VC := TLineSetNode(AGeometry).FdVertexCount;
    PtIdx := 0;
    if VC.Count > 0 then
    begin
      for Seg := 0 to VC.Count - 1 do
      begin
        Cnt := VC.Items[Seg];
        if Cnt >= 2 then
        begin
          for S := 0 to Cnt - 2 do
            if PtIdx + S + 1 < Pts.Count then
              AddProxyCylinder(Pts.Items[PtIdx + S], Pts.Items[PtIdx + S + 1]);
        end;
        Inc(PtIdx, Cnt);
      end;
    end
    else
    begin
      for S := 0 to Pts.Count - 2 do
        AddProxyCylinder(Pts.Items[S], Pts.Items[S + 1]);
    end;
  end
  else if AGeometry is TIndexedLineSetNode then
  begin
    if TIndexedLineSetNode(AGeometry).FdCoord.Value = nil then Exit;
    if not (TIndexedLineSetNode(AGeometry).FdCoord.Value is TCoordinateNode) then Exit;
    CoordNode := TCoordinateNode(TIndexedLineSetNode(AGeometry).FdCoord.Value);
    Pts := CoordNode.FdPoint;
    if Pts.Count < 2 then Exit;

    CoordIdx := TIndexedLineSetNode(AGeometry).FdCoordIndex;
    I := 0;
    while I < CoordIdx.Count - 1 do
    begin
      Idx1 := CoordIdx.Items[I];
      if Idx1 = -1 then
      begin
        Inc(I);
        Continue;
      end;
      Idx2 := CoordIdx.Items[I + 1];
      if Idx2 = -1 then
      begin
        Inc(I, 2);
        Continue;
      end;
      if (Idx1 >= 0) and (Idx1 < Pts.Count) and (Idx2 >= 0) and (Idx2 < Pts.Count) then
        AddProxyCylinder(Pts.Items[Idx1], Pts.Items[Idx2]);
      Inc(I);
    end;
  end;
end;

procedure InitViewFrustumPrototypePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
X3D0.Meta['title'] := 'ViewFrustumPrototype.x3d';
X3D0.Meta['description'] := 'Define a view frustum associated with a given pair of Viewpoint and NavigationInfo nodes, provided as a reusable prototype.';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['translated'] := '16 August 2008';
X3D0.Meta['modified'] := '27 November 2024';
X3D0.Meta['reference'] := 'ViewFrustumExample.x3d';
X3D0.Meta['drawing'] := 'ViewFrustumComputation.png';
X3D0.Meta['Image'] := 'ViewFrustumOverheadView.png';
X3D0.Meta['Image'] := 'ViewFrustumObliqueView.png';
X3D0.Meta['subject'] := 'view culling frustum';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ViewFrustumPrototype.x3d';
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group15 := TGroupNode.Create;
WorldInfo16 := TWorldInfoNode.Create;
WorldInfo16.Title := 'ViewFrustumPrototype.x3d';
Group15.FdChildren.Add(WorldInfo16);
ProtoDeclare17 := CreateEmptyPrototype('ViewFrustum');
ProtoDeclare17.X3DName := 'ViewFrustum';
FieldVal19 := TSFNode.CreateUndefined(nil, False, 'ViewpointNode');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFNode.CreateUndefined(nil, False, 'NavigationInfoNode');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFBool.Create(nil, True, 'visible', True);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFColor.Create(nil, True, 'lineColor', Vector3(0.9, 0.9, 0.9));
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitViewFrustumPrototypePart1;
begin
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFColor.Create(nil, True, 'frustumColor', Vector3(0.8, 0.8, 0.8));
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFFloat.Create(nil, True, 'transparency', 0.5);
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFFloat.Create(nil, True, 'aspectRatio', 0.75);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFBool.Create(nil, False, 'trace', False);
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl26);
Switch28 := TSwitchNode.Create;
Switch28.X3DName := 'VisibilitySwitch';
Switch28.WhichChoice := -1;
Transform29 := TTransformNode.Create;
Transform29.X3DName := 'PositionTransform';
Transform29.Rotation := Vector4(0, 1, 0, 3.14159);
Transform30 := TTransformNode.Create;
Transform30.X3DName := 'OrientationTransform';
Shape31 := TShapeNode.Create;
IndexedLineSet32 := TIndexedLineSetNode.Create;
IndexedLineSet32.X3DName := 'FrustumLines';
IndexedLineSet32.SetCoordIndex([0, 1, 2, 3, 0, -1, 4, 5, 6, 7, 4, -1, 0, 4, -1, 1, 5, -1, 2, 6, -1, 3, 7, -1]);
Coordinate33 := TCoordinateNode.Create;
Coordinate33.X3DName := 'FrustumCoordinate';
Coordinate33.SetPoint([Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0)]);
IndexedLineSet32.Coord := Coordinate33;
AddLinePickGeometry(Transform30, IndexedLineSet32);
end;

procedure InitViewFrustumPrototypePart2;
begin
Shape31.Geometry := IndexedLineSet32;
Appearance34 := TAppearanceNode.Create;
Material35 := TMaterialNode.Create;
Material35.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('lineColor');
Appearance34.Material := Material35;
Shape31.Appearance := Appearance34;
Transform30.FdChildren.Add(Shape31);
Shape36 := TShapeNode.Create;
Extrusion37 := TExtrusionNode.Create;
Extrusion37.X3DName := 'FrustumExtrusion';
Shape36.Geometry := Extrusion37;
Appearance38 := TAppearanceNode.Create;
Appearance38.X3DName := 'FrustumAppearance';
Material39 := TMaterialNode.Create;
Material39.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('frustumColor');
Material39.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
Appearance38.Material := Material39;
Shape36.Appearance := Appearance38;
Transform30.FdChildren.Add(Shape36);
Shape40 := TShapeNode.Create;
Sphere41 := TSphereNode.Create;
Sphere41.Radius := 0.08;
Shape40.Geometry := Sphere41;
Shape40.Appearance := Appearance38;
Transform30.FdChildren.Add(Shape40);
Transform29.FdChildren.Add(Transform30);
Switch28.FdChildren.Add(Transform29);
ProtoDeclare17.Node.FdChildren.Add(Switch28);
Script43 := TScriptNode.Create;
Script43.X3DName := 'GeometryComputationScript';
Script43.DirectOutput := True;
Script43.SetUrl(['ViewFrustumPrototypeScript.js', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ViewFrustumPrototypeScript.js']);
FieldVal44 := TSFBool.CreateUndefined(Script43, True, 'visible');
Script43.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFInt32.CreateEvent(Script43, 'visibilitySwitchSelection', False);
Script43.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFNode.CreateUndefined(Script43, False, 'ViewpointNode');
Script43.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFNode.CreateUndefined(Script43, False, 'NavigationInfoNode');
Script43.AddCustomFieldOrEvent(FieldVal47);
end;

procedure InitViewFrustumPrototypePart3;
begin
FieldVal48 := TSFNode.CreateUndefined(Script43, False, 'FrustumCoordinate');
Script43.AddCustomFieldOrEvent(FieldVal48);
FieldVal48.Value := Coordinate33;
FieldVal50 := TSFNode.CreateUndefined(Script43, False, 'FrustumExtrusion');
Script43.AddCustomFieldOrEvent(FieldVal50);
FieldVal50.Value := Extrusion37;
FieldVal52 := TSFBool.CreateEvent(Script43, 'recompute', True);
Script43.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateUndefined(Script43, True, 'aspectRatio');
Script43.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFVec3f.CreateEvent(Script43, 'position_changed', False);
Script43.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFRotation.CreateEvent(Script43, 'orientation_changed', False);
Script43.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TMFVec3f.CreateEvent(Script43, 'spine_changed', False);
Script43.AddCustomFieldOrEvent(FieldVal56);
FieldVal57 := TMFVec2f.CreateEvent(Script43, 'scale_changed', False);
Script43.AddCustomFieldOrEvent(FieldVal57);
FieldVal58 := TMFVec3f.CreateEvent(Script43, 'point_changed', False);
Script43.AddCustomFieldOrEvent(FieldVal58);
FieldVal59 := TSFBool.CreateUndefined(Script43, False, 'trace');
Script43.AddCustomFieldOrEvent(FieldVal59);
Script43.FieldOrEvent('visible', True).IsClauseNamesAdd('visible');
Script43.FieldOrEvent('ViewpointNode', True).IsClauseNamesAdd('ViewpointNode');
Script43.FieldOrEvent('NavigationInfoNode', True).IsClauseNamesAdd('NavigationInfoNode');
Script43.FieldOrEvent('aspectRatio', True).IsClauseNamesAdd('aspectRatio');
Script43.FieldOrEvent('trace', True).IsClauseNamesAdd('trace');
ProtoDeclare17.Node.FdChildren.Add(Script43);
{ ROUTE GeometryComputationScript.visibilitySwitchSelection TO VisibilitySwitch.whichChoice }
SafeAddRoute(ProtoDeclare17.Node, FieldVal45, Switch28.FdWhichChoice.EventIn);
{ ROUTE GeometryComputationScript.position_changed TO PositionTransform.translation }
SafeAddRoute(ProtoDeclare17.Node, FieldVal54, Transform29.FdTranslation.EventIn);
{ ROUTE GeometryComputationScript.orientation_changed TO OrientationTransform.rotation }
SafeAddRoute(ProtoDeclare17.Node, FieldVal55, Transform30.FdRotation.EventIn);
{ ROUTE GeometryComputationScript.spine_changed TO FrustumExtrusion.set_spine }
SafeAddRoute(ProtoDeclare17.Node, FieldVal56, Extrusion37.EventSet_spine);
{ ROUTE GeometryComputationScript.scale_changed TO FrustumExtrusion.set_scale }
SafeAddRoute(ProtoDeclare17.Node, FieldVal57, Extrusion37.EventSet_scale);
{ ROUTE GeometryComputationScript.point_changed TO FrustumCoordinate.point }
SafeAddRoute(ProtoDeclare17.Node, FieldVal58, Coordinate33.FdPoint.EventIn);
end;

procedure InitViewFrustumPrototypePart4;
begin
X3D0.AddPrototype(ProtoDeclare17);
{ Example use is in separate scene }
Anchor66 := TAnchorNode.Create;
Anchor66.Description := 'ViewFrustum Example';
Anchor66.SetUrl(['ViewFrustumExample.x3d', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ViewFrustumExample.x3d', 'ViewFrustumExample.wrl', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter14Prototypes/ViewFrustumExample.wrl']);
Shape67 := TShapeNode.Create;
Appearance68 := TAppearanceNode.Create;
Material69 := TMaterialNode.Create;
Material69.DiffuseColor := Vector3(0.8, 0.4, 0);
Appearance68.Material := Material69;
Shape67.Appearance := Appearance68;
Text70 := TTextNode.Create;
Text70.SetText(['ViewFrustumPrototype.x3d', 'is a Prototype declaration file.', 'For an example scene using the prototype,', 'click this text and view', 'ViewFrustumExample.x3d']);
FontStyle71 := TFontStyleNode.Create;
FontStyle71.Justify := fjMiddle;
FontStyle71.JustifyMinor := fjMiddle;
FontStyle71.Size := 0.8;
Text70.FontStyle := FontStyle71;
Shape67.Geometry := Text70;
Anchor66.FdChildren.Add(Shape67);
Group15.FdChildren.Add(Anchor66);
X3D0.AddChildren([Group15]);
end;

function CreateViewFrustumPrototype: TX3DRootNode;
begin
  InitViewFrustumPrototypePart0;
  InitViewFrustumPrototypePart1;
  InitViewFrustumPrototypePart2;
  InitViewFrustumPrototypePart3;
  InitViewFrustumPrototypePart4;
  FreeAndNil(CompiledViewFrustumPrototypeExtrusionHelper);
  CompiledViewFrustumPrototypeExtrusionHelper := TViewFrustumPrototypeExtrusionHelper.Create;
  X3D0.EnumerateNodes(TExtrusionNode, {$ifdef FPC}@{$endif}CompiledViewFrustumPrototypeExtrusionHelper.BindNode, False);
  Result := X3D0;
end;

finalization
  FreeAndNil(CompiledViewFrustumPrototypeExtrusionHelper);
end.
