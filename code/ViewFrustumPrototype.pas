unit ViewFrustumPrototype;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateViewFrustumPrototype: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, X3DTime, Math;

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
  Group13: TGroupNode;
  ProtoDeclare14: TX3DPrototype;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TSFNode;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TSFNode;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFBool;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFColor;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFColor;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFFloat;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFFloat;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFBool;
  Switch25: TSwitchNode;
  Transform26: TTransformNode;
  Transform27: TTransformNode;
  Shape28: TShapeNode;
  Appearance29: TAppearanceNode;
  Material30: TMaterialNode;
  IndexedLineSet31: TIndexedLineSetNode;
  Coordinate32: TCoordinateNode;
  Shape33: TShapeNode;
  Appearance34: TAppearanceNode;
  Material35: TMaterialNode;
  Extrusion36: TExtrusionNode;
  Shape37: TShapeNode;
  Sphere39: TSphereNode;
  Script40: TScriptNode;
  FieldVal41: TSFBool;
  FieldVal42: TX3DEvent;
  FieldVal43: TSFNode;
  FieldVal44: TSFNode;
  FieldVal45: TSFNode;
  FieldVal47: TSFNode;
  FieldVal49: TX3DEvent;
  FieldVal50: TSFFloat;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  FieldVal56: TSFBool;
  WorldInfo63: TWorldInfoNode;
  Anchor64: TAnchorNode;
  Shape65: TShapeNode;
  Appearance66: TAppearanceNode;
  Material67: TMaterialNode;
  Text68: TTextNode;
  FontStyle69: TFontStyleNode;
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
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ViewFrustumPrototype.x3d';
X3D0.Meta['description'] := 'Define a view frustum associated with a given pair of Viewpoint and NavigationInfo nodes, provided as a reusable prototype.';
X3D0.Meta['creator'] := 'Don Brutzman';
X3D0.Meta['translated'] := '16 August 2008';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:11:33 GMT';
X3D0.Meta['reference'] := 'ViewFrustumExample.x3d';
X3D0.Meta['drawing'] := 'ViewFrustumComputation.png';
X3D0.Meta['Image'] := 'ViewFrustumOverheadView.png';
X3D0.Meta['Image'] := 'ViewFrustumObliqueView.png';
X3D0.Meta['subject'] := 'view culling frustum';
X3D0.Meta['identifier'] := 'https://X3dGraphics.com/examples/X3dForWebAuthors/Chapter14Prototypes/ViewFrustumPrototype.x3d';
Group13 := TGroupNode.Create;
ProtoDeclare14 := CreateEmptyPrototype('ViewFrustum');
ProtoDeclare14.X3DName := 'ViewFrustum';
FieldVal16 := TSFNode.CreateUndefined(nil, False, 'ViewpointNode');
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl16);
FieldVal17 := TSFNode.CreateUndefined(nil, False, 'NavigationInfoNode');
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFBool.Create(nil, True, 'visible', True);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFColor.Create(nil, True, 'lineColor', Vector3(0.9, 0.9, 0.9));
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFColor.Create(nil, True, 'frustumColor', Vector3(0.8, 0.8, 0.8));
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitViewFrustumPrototypePart1;
begin
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.Create(nil, True, 'transparency', 0.5);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFFloat.Create(nil, True, 'aspectRatio', 0.75);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFBool.CreateUndefined(nil, False, 'trace');
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl23);
Switch25 := TSwitchNode.Create;
Switch25.X3DName := 'VisibilitySwitch';
Transform26 := TTransformNode.Create;
Transform26.X3DName := 'PositionTransform';
Transform26.Rotation := Vector4(0, 1, 0, 3.14159);
Transform27 := TTransformNode.Create;
Transform27.X3DName := 'OrientationTransform';
Shape28 := TShapeNode.Create;
Appearance29 := TAppearanceNode.Create;
Material30 := TMaterialNode.Create;
Material30.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('lineColor');
Appearance29.Material := Material30;
Shape28.Appearance := Appearance29;
IndexedLineSet31 := TIndexedLineSetNode.Create;
IndexedLineSet31.X3DName := 'FrustumLines';
IndexedLineSet31.SetCoordIndex([0, 1, 2, 3, 0, -1, 4, 5, 6, 7, 4, -1, 0, 4, -1, 1, 5, -1, 2, 6, -1, 3, 7, -1]);
Coordinate32 := TCoordinateNode.Create;
Coordinate32.X3DName := 'FrustumCoordinate';
Coordinate32.SetPoint([Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0)]);
IndexedLineSet31.Coord := Coordinate32;
AddLinePickGeometry(Transform27, IndexedLineSet31);
Shape28.Geometry := IndexedLineSet31;
end;

procedure InitViewFrustumPrototypePart2;
begin
Transform27.FdChildren.Add(Shape28);
Shape33 := TShapeNode.Create;
Appearance34 := TAppearanceNode.Create;
Appearance34.X3DName := 'FrustumAppearance';
Material35 := TMaterialNode.Create;
Material35.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('frustumColor');
Material35.FieldOrEvent('transparency', True).IsClauseNamesAdd('transparency');
Appearance34.Material := Material35;
Shape33.Appearance := Appearance34;
Extrusion36 := TExtrusionNode.Create;
Extrusion36.X3DName := 'FrustumExtrusion';
Shape33.Geometry := Extrusion36;
Transform27.FdChildren.Add(Shape33);
Shape37 := TShapeNode.Create;
Shape37.Appearance := Appearance34;
Sphere39 := TSphereNode.Create;
Sphere39.Radius := 0.08;
Shape37.Geometry := Sphere39;
Transform27.FdChildren.Add(Shape37);
Transform26.FdChildren.Add(Transform27);
Switch25.FdChildren.Add(Transform26);
ProtoDeclare14.Node.FdChildren.Add(Switch25);
Script40 := TScriptNode.Create;
Script40.X3DName := 'GeometryComputationScript';
Script40.SetUrl(['ViewFrustumPrototypeScript.js']);
Script40.DirectOutput := True;
FieldVal41 := TSFBool.CreateUndefined(Script40, True, 'visible');
Script40.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFInt32.CreateEvent(Script40, 'visibilitySwitchSelection', False);
Script40.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFNode.CreateUndefined(Script40, False, 'ViewpointNode');
Script40.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFNode.CreateUndefined(Script40, False, 'NavigationInfoNode');
Script40.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFNode.CreateUndefined(Script40, False, 'FrustumCoordinate');
Script40.AddCustomFieldOrEvent(FieldVal45);
FieldVal45.Value := Coordinate32;
FieldVal47 := TSFNode.CreateUndefined(Script40, False, 'FrustumExtrusion');
Script40.AddCustomFieldOrEvent(FieldVal47);
FieldVal47.Value := Extrusion36;
end;

procedure InitViewFrustumPrototypePart3;
begin
FieldVal49 := TSFBool.CreateEvent(Script40, 'recompute', True);
Script40.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.CreateUndefined(Script40, True, 'aspectRatio');
Script40.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFVec3f.CreateEvent(Script40, 'position_changed', False);
Script40.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFRotation.CreateEvent(Script40, 'orientation_changed', False);
Script40.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TMFVec3f.CreateEvent(Script40, 'spine_changed', False);
Script40.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TMFVec2f.CreateEvent(Script40, 'scale_changed', False);
Script40.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TMFVec3f.CreateEvent(Script40, 'point_changed', False);
Script40.AddCustomFieldOrEvent(FieldVal55);
FieldVal56 := TSFBool.CreateUndefined(Script40, False, 'trace');
Script40.AddCustomFieldOrEvent(FieldVal56);
Script40.FieldOrEvent('visible', True).IsClauseNamesAdd('visible');
Script40.FieldOrEvent('ViewpointNode', True).IsClauseNamesAdd('ViewpointNode');
Script40.FieldOrEvent('NavigationInfoNode', True).IsClauseNamesAdd('NavigationInfoNode');
Script40.FieldOrEvent('aspectRatio', True).IsClauseNamesAdd('aspectRatio');
Script40.FieldOrEvent('trace', True).IsClauseNamesAdd('trace');
ProtoDeclare14.Node.FdChildren.Add(Script40);
{ ROUTE GeometryComputationScript.visibilitySwitchSelection TO VisibilitySwitch.set_whichChoice }
ProtoDeclare14.Node.AddRoute(FieldVal42, Switch25.FdWhichChoice.EventIn);
{ ROUTE GeometryComputationScript.position_changed TO PositionTransform.set_translation }
ProtoDeclare14.Node.AddRoute(FieldVal51, Transform26.FdTranslation.EventIn);
{ ROUTE GeometryComputationScript.orientation_changed TO OrientationTransform.set_rotation }
ProtoDeclare14.Node.AddRoute(FieldVal52, Transform27.FdRotation.EventIn);
{ ROUTE GeometryComputationScript.spine_changed TO FrustumExtrusion.set_spine }
ProtoDeclare14.Node.AddRoute(FieldVal53, Extrusion36.EventSet_spine);
{ ROUTE GeometryComputationScript.scale_changed TO FrustumExtrusion.set_scale }
ProtoDeclare14.Node.AddRoute(FieldVal54, Extrusion36.EventSet_scale);
{ ROUTE GeometryComputationScript.point_changed TO FrustumCoordinate.set_point }
ProtoDeclare14.Node.AddRoute(FieldVal55, Coordinate32.FdPoint.EventIn);
X3D0.AddPrototype(ProtoDeclare14);
WorldInfo63 := TWorldInfoNode.Create;
WorldInfo63.Title := 'ViewFrustumPrototype.x3d';
Group13.FdChildren.Add(WorldInfo63);
Anchor64 := TAnchorNode.Create;
Anchor64.Description := 'ViewFrustum Example';
end;

procedure InitViewFrustumPrototypePart4;
begin
Anchor64.SetUrl(['ViewFrustumExample.x3d']);
Shape65 := TShapeNode.Create;
Appearance66 := TAppearanceNode.Create;
Material67 := TMaterialNode.Create;
Material67.DiffuseColor := Vector3(0.8, 0.4, 0);
Appearance66.Material := Material67;
Shape65.Appearance := Appearance66;
Text68 := TTextNode.Create;
Text68.SetText(['ViewFrustumPrototype.x3d', 'is a Prototype declaration file.', 'For an example scene using the prototype,', 'click this text and view', 'ViewFrustumExample.x3d']);
FontStyle69 := TFontStyleNode.Create;
FontStyle69.Size := 0.8;
FontStyle69.Justify := fjMiddle;
FontStyle69.JustifyMinor := fjMiddle;
Text68.FontStyle := FontStyle69;
Shape65.Geometry := Text68;
Anchor64.FdChildren.Add(Shape65);
Group13.FdChildren.Add(Anchor64);
X3D0.AddChildren([Group13]);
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
