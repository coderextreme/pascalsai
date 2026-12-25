unit JohnJoint2;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateJohnJoint2: TX3DRootNode;

implementation

uses CastleVectors, Math;

var
  X3D0: TX3DRootNode;
  Group11: TGroupNode;
  Transform12: TTransformNode;
  Shape13: TShapeNode;
  IndexedLineSet14: TIndexedLineSetNode;
  Coordinate15: TCoordinateNode;
  Color16: TColorNode;
  Group17: TGroupNode;
  Transform18: TTransformNode;
  Transform19: TTransformNode;
  Shape20: TShapeNode;
  Sphere21: TSphereNode;
  Appearance22: TAppearanceNode;
  Material23: TMaterialNode;
  Transform24: TTransformNode;
  Shape25: TShapeNode;
  LineSet26: TLineSetNode;
  ColorRGBA27: TColorRGBANode;
  Coordinate28: TCoordinateNode;
  NavigationInfo29: TNavigationInfoNode;
  Viewpoint30: TViewpointNode;
  HAnimHumanoid31: THAnimHumanoidNode;
  HAnimJoint32: THAnimJointNode;
  HAnimJoint33: THAnimJointNode;
  HAnimJoint34: THAnimJointNode;
  HAnimJoint35: THAnimJointNode;
  HAnimJoint36: THAnimJointNode;
  HAnimJoint37: THAnimJointNode;
  HAnimJoint38: THAnimJointNode;
  HAnimJoint39: THAnimJointNode;
  HAnimJoint40: THAnimJointNode;
  HAnimJoint41: THAnimJointNode;
  HAnimJoint42: THAnimJointNode;
  HAnimJoint43: THAnimJointNode;
  HAnimJoint44: THAnimJointNode;
  HAnimJoint45: THAnimJointNode;
  HAnimJoint46: THAnimJointNode;
  HAnimJoint47: THAnimJointNode;
  HAnimJoint48: THAnimJointNode;
  HAnimJoint49: THAnimJointNode;
  HAnimJoint50: THAnimJointNode;
  HAnimJoint51: THAnimJointNode;
  HAnimJoint52: THAnimJointNode;
  HAnimJoint53: THAnimJointNode;
  HAnimJoint54: THAnimJointNode;
  HAnimJoint55: THAnimJointNode;
  HAnimJoint56: THAnimJointNode;
  HAnimJoint57: THAnimJointNode;
  HAnimJoint58: THAnimJointNode;
  HAnimJoint59: THAnimJointNode;
  HAnimJoint60: THAnimJointNode;
  HAnimJoint61: THAnimJointNode;
  HAnimJoint62: THAnimJointNode;
  HAnimJoint63: THAnimJointNode;
  HAnimJoint64: THAnimJointNode;
  HAnimJoint65: THAnimJointNode;
  HAnimJoint66: THAnimJointNode;
  HAnimJoint67: THAnimJointNode;
  HAnimJoint68: THAnimJointNode;
  HAnimJoint69: THAnimJointNode;
  HAnimJoint70: THAnimJointNode;
  HAnimJoint71: THAnimJointNode;
  HAnimJoint72: THAnimJointNode;
  HAnimJoint73: THAnimJointNode;
  HAnimJoint74: THAnimJointNode;
  HAnimJoint75: THAnimJointNode;
  HAnimJoint76: THAnimJointNode;
  HAnimJoint77: THAnimJointNode;
  HAnimJoint78: THAnimJointNode;
  HAnimJoint79: THAnimJointNode;
  HAnimJoint80: THAnimJointNode;
  HAnimJoint81: THAnimJointNode;
  HAnimJoint82: THAnimJointNode;
  HAnimJoint83: THAnimJointNode;
  HAnimJoint84: THAnimJointNode;
  HAnimJoint85: THAnimJointNode;
  HAnimJoint86: THAnimJointNode;
  HAnimJoint87: THAnimJointNode;
  HAnimJoint88: THAnimJointNode;
  HAnimJoint89: THAnimJointNode;
  HAnimJoint90: THAnimJointNode;
  HAnimJoint91: THAnimJointNode;
  HAnimJoint92: THAnimJointNode;
  HAnimJoint93: THAnimJointNode;
  HAnimJoint94: THAnimJointNode;
  HAnimJoint95: THAnimJointNode;
  HAnimJoint96: THAnimJointNode;
  HAnimJoint97: THAnimJointNode;
  HAnimJoint98: THAnimJointNode;
  HAnimJoint99: THAnimJointNode;
  HAnimJoint100: THAnimJointNode;
  HAnimJoint101: THAnimJointNode;
  HAnimJoint102: THAnimJointNode;
  HAnimJoint103: THAnimJointNode;
  HAnimJoint104: THAnimJointNode;
  HAnimJoint105: THAnimJointNode;
  HAnimJoint106: THAnimJointNode;
  HAnimJoint107: THAnimJointNode;
  HAnimJoint108: THAnimJointNode;
  HAnimJoint109: THAnimJointNode;
  HAnimJoint110: THAnimJointNode;
  HAnimJoint111: THAnimJointNode;
  HAnimJoint112: THAnimJointNode;
  HAnimJoint113: THAnimJointNode;
  HAnimJoint114: THAnimJointNode;
  HAnimJoint115: THAnimJointNode;
  HAnimJoint116: THAnimJointNode;
  HAnimJoint117: THAnimJointNode;
  HAnimJoint118: THAnimJointNode;
  HAnimJoint119: THAnimJointNode;
  HAnimJoint120: THAnimJointNode;
  HAnimJoint121: THAnimJointNode;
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
  HAnimJoint138: THAnimJointNode;
  HAnimJoint139: THAnimJointNode;
  HAnimJoint140: THAnimJointNode;
  HAnimJoint141: THAnimJointNode;
  HAnimJoint142: THAnimJointNode;
  HAnimJoint143: THAnimJointNode;
  HAnimJoint144: THAnimJointNode;
  HAnimJoint145: THAnimJointNode;
  HAnimJoint146: THAnimJointNode;
  HAnimJoint147: THAnimJointNode;
  HAnimJoint148: THAnimJointNode;
  HAnimJoint149: THAnimJointNode;
  HAnimJoint150: THAnimJointNode;
  HAnimJoint151: THAnimJointNode;
  HAnimJoint152: THAnimJointNode;
  HAnimJoint153: THAnimJointNode;
  HAnimJoint154: THAnimJointNode;
  HAnimJoint155: THAnimJointNode;
  HAnimJoint156: THAnimJointNode;
  HAnimJoint157: THAnimJointNode;
  HAnimJoint158: THAnimJointNode;
  HAnimJoint159: THAnimJointNode;
  HAnimJoint160: THAnimJointNode;
  HAnimJoint161: THAnimJointNode;
  HAnimJoint162: THAnimJointNode;
  HAnimJoint163: THAnimJointNode;
  HAnimJoint164: THAnimJointNode;
  HAnimJoint165: THAnimJointNode;
  HAnimJoint166: THAnimJointNode;
  HAnimJoint167: THAnimJointNode;
  HAnimJoint168: THAnimJointNode;
  HAnimJoint169: THAnimJointNode;
  HAnimJoint170: THAnimJointNode;
  HAnimJoint171: THAnimJointNode;
  HAnimJoint172: THAnimJointNode;
  HAnimJoint173: THAnimJointNode;
  HAnimJoint174: THAnimJointNode;
  HAnimJoint175: THAnimJointNode;
  HAnimJoint176: THAnimJointNode;
  HAnimJoint177: THAnimJointNode;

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

procedure InitJohnJoint2Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['HAnim'] := 1;
X3D0.Meta['title'] := 'JohnJoint2.x3d';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/JohnJoint2.x3d';
X3D0.Meta['description'] := 'An attempt at a standard LOA-4 skeleton';
X3D0.Meta['generator'] := 'h2.pl';
X3D0.Meta['modified'] := '14 Jan 2023';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := '9 November 2020';
X3D0.Meta['license'] := '../license.html';
Group11 := TGroupNode.Create;
Transform12 := TTransformNode.Create;
{ DEF for markerfor XYZ axes }
Shape13 := TShapeNode.Create;
Shape13.X3DName := 'AxisLinesShape';
{ RGB lines showing XYZ axes }
IndexedLineSet14 := TIndexedLineSetNode.Create;
IndexedLineSet14.SetColorIndex([0, 1, 2]);
IndexedLineSet14.ColorPerVertex := False;
IndexedLineSet14.SetCoordIndex([0, 1, -1, 0, 2, -1, 0, 3, -1]);
Coordinate15 := TCoordinateNode.Create;
Coordinate15.SetPoint([Vector3(0, 0, 0), Vector3(0.1, 0, 0), Vector3(0, 0.1, 0), Vector3(0, 0, 0.1)]);
IndexedLineSet14.Coord := Coordinate15;
Color16 := TColorNode.Create;
Color16.SetColor([Vector3(1, 0, 0), Vector3(0, 0.6, 0), Vector3(0, 0, 1)]);
IndexedLineSet14.Color := Color16;
AddLinePickGeometry(Transform12, IndexedLineSet14);
Shape13.Geometry := IndexedLineSet14;
Transform12.FdChildren.Add(Shape13);
Group11.FdChildren.Add(Transform12);
Group17 := TGroupNode.Create;
{ DEFS for markers of skeleton joints, segments, and sites }
Transform18 := TTransformNode.Create;
{ <Transform translation='0 2 0'> }
{ <Shape DEF='HAnimRootShape'> }
{ <Sphere radius='0.02' /> }
{ <Appearance> }
end;

procedure InitJohnJoint2Part1;
begin
{ <Material DEF='HAnimRootMaterial' diffuseColor='0.8 0 0' transparency='0.3'/> }
{ </Appearance> }
{ </Shape> }
{ </Transform> }
Transform19 := TTransformNode.Create;
Transform19.Translation := Vector3(0, 2.1, 0);
Shape20 := TShapeNode.Create;
Shape20.X3DName := 'HAnimJointShape';
Sphere21 := TSphereNode.Create;
Sphere21.Radius := 0.02;
Shape20.Geometry := Sphere21;
Appearance22 := TAppearanceNode.Create;
Material23 := TMaterialNode.Create;
Material23.X3DName := 'HAnimJointMaterial';
Material23.DiffuseColor := Vector3(0, 0, 0.8);
Material23.Transparency := 0.3;
Appearance22.Material := Material23;
Shape20.Appearance := Appearance22;
Transform19.FdChildren.Add(Shape20);
Transform18.FdChildren.Add(Transform19);
Transform24 := TTransformNode.Create;
Transform24.Translation := Vector3(0, 2.05, 0);
Shape25 := TShapeNode.Create;
Shape25.X3DName := 'HAnimSegmentLine';
LineSet26 := TLineSetNode.Create;
LineSet26.SetVertexCount([2]);
ColorRGBA27 := TColorRGBANode.Create;
ColorRGBA27.X3DName := 'HAnimSegmentLineColorRGBA';
ColorRGBA27.SetColor([Vector4(1, 1, 0, 1), Vector4(1, 1, 0, 0.1)]);
LineSet26.Color := ColorRGBA27;
Coordinate28 := TCoordinateNode.Create;
Coordinate28.SetPoint([Vector3(-0.05, 0, 0), Vector3(0.05, 0, 0)]);
LineSet26.Coord := Coordinate28;
AddLinePickGeometry(Transform24, LineSet26);
Shape25.Geometry := LineSet26;
Transform24.FdChildren.Add(Shape25);
Transform18.FdChildren.Add(Transform24);
{ <Transform translation='0 2.1 0'> }
{ <Shape DEF='HAnimSiteShape'> }
{ <IndexedFaceSet DEF='DiamondIFS' creaseAngle='0.5' solid='false' coordIndex='0 1 2 -1 0 2 3 -1 0 3 4 -1 0 4 1 -1 5 2 1 -1 5 3 2 -1 5 4 3 -1 5 1 4 -1'> }
end;

procedure InitJohnJoint2Part2;
begin
{ <ColorRGBA DEF='HAnimSiteColorRGBA' color='1 1 0 1 1 1 0 0.1'/> }
{ <Coordinate point='0 0.01 0 -0.01 0 0 0 0 0.01 0.01 0 0 0 0 -0.01 0 -0.01 0'/> }
{ </IndexedFaceSet> }
{ <Appearance> }
{ <Material diffuseColor='1 1 0' transparency='0.3'/> }
{ </Appearance> }
{ </Shape> }
{ </Transform> }
Group17.FdChildren.Add(Transform18);
Group11.FdChildren.Add(Group17);
NavigationInfo29 := TNavigationInfoNode.Create;
NavigationInfo29.Speed := 1.5;
Group11.FdChildren.Add(NavigationInfo29);
Viewpoint30 := TViewpointNode.Create;
Viewpoint30.Description := 'default';
Group11.FdChildren.Add(Viewpoint30);
HAnimHumanoid31 := THAnimHumanoidNode.Create;
HAnimHumanoid31.FdName.Value := 'HAnim';
HAnimHumanoid31.X3DName := 'hanim_HAnim';
HAnimHumanoid31.SetInfo(['humanoidVersion=2.0']);
HAnimHumanoid31.Version := '2.0';
HAnimJoint32 := THAnimJointNode.Create;
HAnimJoint32.FdName.Value := 'humanoid_root';
HAnimJoint32.X3DName := 'hanim_humanoid_root';
HAnimJoint32.Center := Vector3(0, 0.824, 0.0277);
HAnimJoint33 := THAnimJointNode.Create;
HAnimJoint33.FdName.Value := 'sacroiliac';
HAnimJoint33.X3DName := 'hanim_sacroiliac';
HAnimJoint33.Center := Vector3(0, 0.9149, 0.0016);
HAnimJoint34 := THAnimJointNode.Create;
HAnimJoint34.FdName.Value := 'l_hip';
HAnimJoint34.X3DName := 'hanim_l_hip';
HAnimJoint34.Center := Vector3(0.0961, 0.9124, -0.0001);
HAnimJoint35 := THAnimJointNode.Create;
HAnimJoint35.FdName.Value := 'l_knee';
HAnimJoint35.X3DName := 'hanim_l_knee';
HAnimJoint35.Center := Vector3(0.104, 0.4867, 0.0308);
HAnimJoint36 := THAnimJointNode.Create;
HAnimJoint36.FdName.Value := 'l_talocrural';
HAnimJoint36.X3DName := 'hanim_l_talocrural';
end;

procedure InitJohnJoint2Part3;
begin
HAnimJoint36.Center := Vector3(0.1101, 0.0656, -0.0736);
HAnimJoint37 := THAnimJointNode.Create;
HAnimJoint37.FdName.Value := 'l_talocalcaneonavicular';
HAnimJoint37.X3DName := 'hanim_l_talocalcaneonavicular';
HAnimJoint37.Center := Vector3(0, 1, 0);
HAnimJoint38 := THAnimJointNode.Create;
HAnimJoint38.FdName.Value := 'l_cuneonavicular_1';
HAnimJoint38.X3DName := 'hanim_l_cuneonavicular_1';
HAnimJoint38.Center := Vector3(0, 1, 0);
HAnimJoint39 := THAnimJointNode.Create;
HAnimJoint39.FdName.Value := 'l_tarsometatarsal_1';
HAnimJoint39.X3DName := 'hanim_l_tarsometatarsal_1';
HAnimJoint39.Center := Vector3(0, 1, 0);
HAnimJoint40 := THAnimJointNode.Create;
HAnimJoint40.FdName.Value := 'l_metatarsophalangeal_1';
HAnimJoint40.X3DName := 'hanim_l_metatarsophalangeal_1';
HAnimJoint40.Center := Vector3(0, 1, 0);
HAnimJoint41 := THAnimJointNode.Create;
HAnimJoint41.FdName.Value := 'l_tarsal_interphalangeal_1';
HAnimJoint41.X3DName := 'hanim_l_tarsal_interphalangeal_1';
HAnimJoint41.Center := Vector3(0, 1, 0);
HAnimJoint40.FdChildren.Add(HAnimJoint41);
HAnimJoint39.FdChildren.Add(HAnimJoint40);
HAnimJoint38.FdChildren.Add(HAnimJoint39);
HAnimJoint37.FdChildren.Add(HAnimJoint38);
HAnimJoint42 := THAnimJointNode.Create;
HAnimJoint42.FdName.Value := 'l_cuneonavicular_2';
HAnimJoint42.X3DName := 'hanim_l_cuneonavicular_2';
HAnimJoint42.Center := Vector3(0, 1, 0);
HAnimJoint43 := THAnimJointNode.Create;
HAnimJoint43.FdName.Value := 'l_tarsometatarsal_2';
HAnimJoint43.X3DName := 'hanim_l_tarsometatarsal_2';
HAnimJoint43.Center := Vector3(0, 1, 0);
HAnimJoint44 := THAnimJointNode.Create;
HAnimJoint44.FdName.Value := 'l_metatarsophalangeal_2';
HAnimJoint44.X3DName := 'hanim_l_metatarsophalangeal_2';
HAnimJoint44.Center := Vector3(0, 1, 0);
HAnimJoint45 := THAnimJointNode.Create;
HAnimJoint45.FdName.Value := 'l_tarsal_proximal_interphalangeal_2';
HAnimJoint45.X3DName := 'hanim_l_tarsal_proximal_interphalangeal_2';
end;

procedure InitJohnJoint2Part4;
begin
HAnimJoint45.Center := Vector3(0, 1, 0);
HAnimJoint46 := THAnimJointNode.Create;
HAnimJoint46.FdName.Value := 'l_tarsal_distal_interphalangeal_2';
HAnimJoint46.X3DName := 'hanim_l_tarsal_distal_interphalangeal_2';
HAnimJoint46.Center := Vector3(0, 1, 0);
HAnimJoint45.FdChildren.Add(HAnimJoint46);
HAnimJoint44.FdChildren.Add(HAnimJoint45);
HAnimJoint43.FdChildren.Add(HAnimJoint44);
HAnimJoint42.FdChildren.Add(HAnimJoint43);
HAnimJoint37.FdChildren.Add(HAnimJoint42);
HAnimJoint47 := THAnimJointNode.Create;
HAnimJoint47.FdName.Value := 'l_cuneonavicular_3';
HAnimJoint47.X3DName := 'hanim_l_cuneonavicular_3';
HAnimJoint47.Center := Vector3(0, 1, 0);
HAnimJoint48 := THAnimJointNode.Create;
HAnimJoint48.FdName.Value := 'l_tarsometatarsal_3';
HAnimJoint48.X3DName := 'hanim_l_tarsometatarsal_3';
HAnimJoint48.Center := Vector3(0, 1, 0);
HAnimJoint49 := THAnimJointNode.Create;
HAnimJoint49.FdName.Value := 'l_metatarsophalangeal_3';
HAnimJoint49.X3DName := 'hanim_l_metatarsophalangeal_3';
HAnimJoint49.Center := Vector3(0, 1, 0);
HAnimJoint50 := THAnimJointNode.Create;
HAnimJoint50.FdName.Value := 'l_tarsal_proximal_interphalangeal_3';
HAnimJoint50.X3DName := 'hanim_l_tarsal_proximal_interphalangeal_3';
HAnimJoint50.Center := Vector3(0, 1, 0);
HAnimJoint51 := THAnimJointNode.Create;
HAnimJoint51.FdName.Value := 'l_tarsal_distal_interphalangeal_3';
HAnimJoint51.X3DName := 'hanim_l_tarsal_distal_interphalangeal_3';
HAnimJoint51.Center := Vector3(0, 1, 0);
HAnimJoint50.FdChildren.Add(HAnimJoint51);
HAnimJoint49.FdChildren.Add(HAnimJoint50);
HAnimJoint48.FdChildren.Add(HAnimJoint49);
HAnimJoint47.FdChildren.Add(HAnimJoint48);
HAnimJoint37.FdChildren.Add(HAnimJoint47);
HAnimJoint36.FdChildren.Add(HAnimJoint37);
HAnimJoint52 := THAnimJointNode.Create;
HAnimJoint52.FdName.Value := 'l_calcaneocuboid';
HAnimJoint52.X3DName := 'hanim_l_calcaneocuboid';
HAnimJoint52.Center := Vector3(0, 1, 0);
end;

procedure InitJohnJoint2Part5;
begin
HAnimJoint53 := THAnimJointNode.Create;
HAnimJoint53.FdName.Value := 'l_transversetarsal';
HAnimJoint53.X3DName := 'hanim_l_transversetarsal';
HAnimJoint53.Center := Vector3(0, 1, 0);
HAnimJoint54 := THAnimJointNode.Create;
HAnimJoint54.FdName.Value := 'l_tarsometatarsal_4';
HAnimJoint54.X3DName := 'hanim_l_tarsometatarsal_4';
HAnimJoint54.Center := Vector3(0, 1, 0);
HAnimJoint55 := THAnimJointNode.Create;
HAnimJoint55.FdName.Value := 'l_metatarsophalangeal_4';
HAnimJoint55.X3DName := 'hanim_l_metatarsophalangeal_4';
HAnimJoint55.Center := Vector3(0, 1, 0);
HAnimJoint56 := THAnimJointNode.Create;
HAnimJoint56.FdName.Value := 'l_tarsal_proximal_interphalangeal_4';
HAnimJoint56.X3DName := 'hanim_l_tarsal_proximal_interphalangeal_4';
HAnimJoint56.Center := Vector3(0, 1, 0);
HAnimJoint57 := THAnimJointNode.Create;
HAnimJoint57.FdName.Value := 'l_tarsal_distal_interphalangeal_4';
HAnimJoint57.X3DName := 'hanim_l_tarsal_distal_interphalangeal_4';
HAnimJoint57.Center := Vector3(0, 1, 0);
HAnimJoint56.FdChildren.Add(HAnimJoint57);
HAnimJoint55.FdChildren.Add(HAnimJoint56);
HAnimJoint54.FdChildren.Add(HAnimJoint55);
HAnimJoint53.FdChildren.Add(HAnimJoint54);
HAnimJoint58 := THAnimJointNode.Create;
HAnimJoint58.FdName.Value := 'l_tarsometatarsal_5';
HAnimJoint58.X3DName := 'hanim_l_tarsometatarsal_5';
HAnimJoint58.Center := Vector3(0, 1, 0);
HAnimJoint59 := THAnimJointNode.Create;
HAnimJoint59.FdName.Value := 'l_metatarsophalangeal_5';
HAnimJoint59.X3DName := 'hanim_l_metatarsophalangeal_5';
HAnimJoint59.Center := Vector3(0, 1, 0);
HAnimJoint60 := THAnimJointNode.Create;
HAnimJoint60.FdName.Value := 'l_tarsal_proximal_interphalangeal_5';
HAnimJoint60.X3DName := 'hanim_l_tarsal_proximal_interphalangeal_5';
HAnimJoint60.Center := Vector3(0, 1, 0);
HAnimJoint61 := THAnimJointNode.Create;
HAnimJoint61.FdName.Value := 'l_tarsal_distal_interphalangeal_5';
HAnimJoint61.X3DName := 'hanim_l_tarsal_distal_interphalangeal_5';
HAnimJoint61.Center := Vector3(0, 1, 0);
end;

procedure InitJohnJoint2Part6;
begin
HAnimJoint60.FdChildren.Add(HAnimJoint61);
HAnimJoint59.FdChildren.Add(HAnimJoint60);
HAnimJoint58.FdChildren.Add(HAnimJoint59);
HAnimJoint53.FdChildren.Add(HAnimJoint58);
HAnimJoint52.FdChildren.Add(HAnimJoint53);
HAnimJoint36.FdChildren.Add(HAnimJoint52);
HAnimJoint35.FdChildren.Add(HAnimJoint36);
HAnimJoint34.FdChildren.Add(HAnimJoint35);
HAnimJoint33.FdChildren.Add(HAnimJoint34);
HAnimJoint62 := THAnimJointNode.Create;
HAnimJoint62.FdName.Value := 'r_hip';
HAnimJoint62.X3DName := 'hanim_r_hip';
HAnimJoint62.Center := Vector3(-0.095, 0.9171, 0.0029);
HAnimJoint63 := THAnimJointNode.Create;
HAnimJoint63.FdName.Value := 'r_knee';
HAnimJoint63.X3DName := 'hanim_r_knee';
HAnimJoint63.Center := Vector3(-0.0867, 0.4913, 0.0318);
HAnimJoint64 := THAnimJointNode.Create;
HAnimJoint64.FdName.Value := 'r_talocrural';
HAnimJoint64.X3DName := 'hanim_r_talocrural';
HAnimJoint64.Center := Vector3(-0.0801, 0.0712, -0.0766);
HAnimJoint65 := THAnimJointNode.Create;
HAnimJoint65.FdName.Value := 'r_talocalcaneonavicular';
HAnimJoint65.X3DName := 'hanim_r_talocalcaneonavicular';
HAnimJoint65.Center := Vector3(0, 1, 0);
HAnimJoint66 := THAnimJointNode.Create;
HAnimJoint66.FdName.Value := 'r_cuneonavicular_1';
HAnimJoint66.X3DName := 'hanim_r_cuneonavicular_1';
HAnimJoint66.Center := Vector3(0, 1, 0);
HAnimJoint67 := THAnimJointNode.Create;
HAnimJoint67.FdName.Value := 'r_tarsometatarsal_1';
HAnimJoint67.X3DName := 'hanim_r_tarsometatarsal_1';
HAnimJoint67.Center := Vector3(0, 1, 0);
HAnimJoint68 := THAnimJointNode.Create;
HAnimJoint68.FdName.Value := 'r_metatarsophalangeal_1';
HAnimJoint68.X3DName := 'hanim_r_metatarsophalangeal_1';
HAnimJoint68.Center := Vector3(0, 1, 0);
HAnimJoint69 := THAnimJointNode.Create;
HAnimJoint69.FdName.Value := 'r_tarsal_interphalangeal_1';
HAnimJoint69.X3DName := 'hanim_r_tarsal_interphalangeal_1';
end;

procedure InitJohnJoint2Part7;
begin
HAnimJoint69.Center := Vector3(0, 1, 0);
HAnimJoint68.FdChildren.Add(HAnimJoint69);
HAnimJoint67.FdChildren.Add(HAnimJoint68);
HAnimJoint66.FdChildren.Add(HAnimJoint67);
HAnimJoint65.FdChildren.Add(HAnimJoint66);
HAnimJoint70 := THAnimJointNode.Create;
HAnimJoint70.FdName.Value := 'r_cuneonavicular_2';
HAnimJoint70.X3DName := 'hanim_r_cuneonavicular_2';
HAnimJoint70.Center := Vector3(0, 1, 0);
HAnimJoint71 := THAnimJointNode.Create;
HAnimJoint71.FdName.Value := 'r_tarsometatarsal_2';
HAnimJoint71.X3DName := 'hanim_r_tarsometatarsal_2';
HAnimJoint71.Center := Vector3(0, 1, 0);
HAnimJoint72 := THAnimJointNode.Create;
HAnimJoint72.FdName.Value := 'r_metatarsophalangeal_2';
HAnimJoint72.X3DName := 'hanim_r_metatarsophalangeal_2';
HAnimJoint72.Center := Vector3(0, 1, 0);
HAnimJoint73 := THAnimJointNode.Create;
HAnimJoint73.FdName.Value := 'r_tarsal_proximal_interphalangeal_2';
HAnimJoint73.X3DName := 'hanim_r_tarsal_proximal_interphalangeal_2';
HAnimJoint73.Center := Vector3(0, 1, 0);
HAnimJoint74 := THAnimJointNode.Create;
HAnimJoint74.FdName.Value := 'r_tarsal_distal_interphalangeal_2';
HAnimJoint74.X3DName := 'hanim_r_tarsal_distal_interphalangeal_2';
HAnimJoint74.Center := Vector3(0, 1, 0);
HAnimJoint73.FdChildren.Add(HAnimJoint74);
HAnimJoint72.FdChildren.Add(HAnimJoint73);
HAnimJoint71.FdChildren.Add(HAnimJoint72);
HAnimJoint70.FdChildren.Add(HAnimJoint71);
HAnimJoint65.FdChildren.Add(HAnimJoint70);
HAnimJoint75 := THAnimJointNode.Create;
HAnimJoint75.FdName.Value := 'r_cuneonavicular_3';
HAnimJoint75.X3DName := 'hanim_r_cuneonavicular_3';
HAnimJoint75.Center := Vector3(0, 1, 0);
HAnimJoint76 := THAnimJointNode.Create;
HAnimJoint76.FdName.Value := 'r_tarsometatarsal_3';
HAnimJoint76.X3DName := 'hanim_r_tarsometatarsal_3';
HAnimJoint76.Center := Vector3(0, 1, 0);
HAnimJoint77 := THAnimJointNode.Create;
HAnimJoint77.FdName.Value := 'r_metatarsophalangeal_3';
end;

procedure InitJohnJoint2Part8;
begin
HAnimJoint77.X3DName := 'hanim_r_metatarsophalangeal_3';
HAnimJoint77.Center := Vector3(0, 1, 0);
HAnimJoint78 := THAnimJointNode.Create;
HAnimJoint78.FdName.Value := 'r_tarsal_proximal_interphalangeal_3';
HAnimJoint78.X3DName := 'hanim_r_tarsal_proximal_interphalangeal_3';
HAnimJoint78.Center := Vector3(0, 1, 0);
HAnimJoint79 := THAnimJointNode.Create;
HAnimJoint79.FdName.Value := 'r_tarsal_distal_interphalangeal_3';
HAnimJoint79.X3DName := 'hanim_r_tarsal_distal_interphalangeal_3';
HAnimJoint79.Center := Vector3(0, 1, 0);
HAnimJoint78.FdChildren.Add(HAnimJoint79);
HAnimJoint77.FdChildren.Add(HAnimJoint78);
HAnimJoint76.FdChildren.Add(HAnimJoint77);
HAnimJoint75.FdChildren.Add(HAnimJoint76);
HAnimJoint65.FdChildren.Add(HAnimJoint75);
HAnimJoint64.FdChildren.Add(HAnimJoint65);
HAnimJoint80 := THAnimJointNode.Create;
HAnimJoint80.FdName.Value := 'r_calcaneocuboid';
HAnimJoint80.X3DName := 'hanim_r_calcaneocuboid';
HAnimJoint80.Center := Vector3(0, 1, 0);
HAnimJoint81 := THAnimJointNode.Create;
HAnimJoint81.FdName.Value := 'r_transversetarsal';
HAnimJoint81.X3DName := 'hanim_r_transversetarsal';
HAnimJoint81.Center := Vector3(0, 1, 0);
HAnimJoint82 := THAnimJointNode.Create;
HAnimJoint82.FdName.Value := 'r_tarsometatarsal_4';
HAnimJoint82.X3DName := 'hanim_r_tarsometatarsal_4';
HAnimJoint82.Center := Vector3(0, 1, 0);
HAnimJoint83 := THAnimJointNode.Create;
HAnimJoint83.FdName.Value := 'r_metatarsophalangeal_4';
HAnimJoint83.X3DName := 'hanim_r_metatarsophalangeal_4';
HAnimJoint83.Center := Vector3(0, 1, 0);
HAnimJoint84 := THAnimJointNode.Create;
HAnimJoint84.FdName.Value := 'r_tarsal_proximal_interphalangeal_4';
HAnimJoint84.X3DName := 'hanim_r_tarsal_proximal_interphalangeal_4';
HAnimJoint84.Center := Vector3(0, 1, 0);
HAnimJoint85 := THAnimJointNode.Create;
HAnimJoint85.FdName.Value := 'r_tarsal_distal_interphalangeal_4';
HAnimJoint85.X3DName := 'hanim_r_tarsal_distal_interphalangeal_4';
HAnimJoint85.Center := Vector3(0, 1, 0);
end;

procedure InitJohnJoint2Part9;
begin
HAnimJoint84.FdChildren.Add(HAnimJoint85);
HAnimJoint83.FdChildren.Add(HAnimJoint84);
HAnimJoint82.FdChildren.Add(HAnimJoint83);
HAnimJoint81.FdChildren.Add(HAnimJoint82);
HAnimJoint86 := THAnimJointNode.Create;
HAnimJoint86.FdName.Value := 'r_tarsometatarsal_5';
HAnimJoint86.X3DName := 'hanim_r_tarsometatarsal_5';
HAnimJoint86.Center := Vector3(0, 1, 0);
HAnimJoint87 := THAnimJointNode.Create;
HAnimJoint87.FdName.Value := 'r_metatarsophalangeal_5';
HAnimJoint87.X3DName := 'hanim_r_metatarsophalangeal_5';
HAnimJoint87.Center := Vector3(0, 1, 0);
HAnimJoint88 := THAnimJointNode.Create;
HAnimJoint88.FdName.Value := 'r_tarsal_proximal_interphalangeal_5';
HAnimJoint88.X3DName := 'hanim_r_tarsal_proximal_interphalangeal_5';
HAnimJoint88.Center := Vector3(0, 1, 0);
HAnimJoint89 := THAnimJointNode.Create;
HAnimJoint89.FdName.Value := 'r_tarsal_distal_interphalangeal_5';
HAnimJoint89.X3DName := 'hanim_r_tarsal_distal_interphalangeal_5';
HAnimJoint89.Center := Vector3(0, 1, 0);
HAnimJoint88.FdChildren.Add(HAnimJoint89);
HAnimJoint87.FdChildren.Add(HAnimJoint88);
HAnimJoint86.FdChildren.Add(HAnimJoint87);
HAnimJoint81.FdChildren.Add(HAnimJoint86);
HAnimJoint80.FdChildren.Add(HAnimJoint81);
HAnimJoint64.FdChildren.Add(HAnimJoint80);
HAnimJoint63.FdChildren.Add(HAnimJoint64);
HAnimJoint62.FdChildren.Add(HAnimJoint63);
HAnimJoint33.FdChildren.Add(HAnimJoint62);
HAnimJoint32.FdChildren.Add(HAnimJoint33);
HAnimJoint90 := THAnimJointNode.Create;
HAnimJoint90.FdName.Value := 'vl5';
HAnimJoint90.X3DName := 'hanim_vl5';
HAnimJoint90.Center := Vector3(0.0028, 1.0568, -0.0776);
HAnimJoint91 := THAnimJointNode.Create;
HAnimJoint91.FdName.Value := 'vl4';
HAnimJoint91.X3DName := 'hanim_vl4';
HAnimJoint91.Center := Vector3(0.0035, 1.0925, -0.0787);
HAnimJoint92 := THAnimJointNode.Create;
HAnimJoint92.FdName.Value := 'vl3';
end;

procedure InitJohnJoint2Part10;
begin
HAnimJoint92.X3DName := 'hanim_vl3';
HAnimJoint92.Center := Vector3(0.0041, 1.1276, -0.0796);
HAnimJoint93 := THAnimJointNode.Create;
HAnimJoint93.FdName.Value := 'vl2';
HAnimJoint93.X3DName := 'hanim_vl2';
HAnimJoint93.Center := Vector3(0.0045, 1.1546, -0.08);
HAnimJoint94 := THAnimJointNode.Create;
HAnimJoint94.FdName.Value := 'vl1';
HAnimJoint94.X3DName := 'hanim_vl1';
HAnimJoint94.Center := Vector3(0.0048, 1.1912, -0.0805);
HAnimJoint95 := THAnimJointNode.Create;
HAnimJoint95.FdName.Value := 'vt12';
HAnimJoint95.X3DName := 'hanim_vt12';
HAnimJoint95.Center := Vector3(0.0051, 1.2278, -0.0808);
HAnimJoint96 := THAnimJointNode.Create;
HAnimJoint96.FdName.Value := 'vt11';
HAnimJoint96.X3DName := 'hanim_vt11';
HAnimJoint96.Center := Vector3(0.0053, 1.2679, -0.081);
HAnimJoint97 := THAnimJointNode.Create;
HAnimJoint97.FdName.Value := 'vt10';
HAnimJoint97.X3DName := 'hanim_vt10';
HAnimJoint97.Center := Vector3(0.0056, 1.2848, -0.0822);
HAnimJoint98 := THAnimJointNode.Create;
HAnimJoint98.FdName.Value := 'vt9';
HAnimJoint98.X3DName := 'hanim_vt9';
HAnimJoint98.Center := Vector3(0.0057, 1.3126, -0.0838);
HAnimJoint99 := THAnimJointNode.Create;
HAnimJoint99.FdName.Value := 'vt8';
HAnimJoint99.X3DName := 'hanim_vt8';
HAnimJoint99.Center := Vector3(0.0057, 1.3382, -0.0845);
HAnimJoint100 := THAnimJointNode.Create;
HAnimJoint100.FdName.Value := 'vt7';
HAnimJoint100.X3DName := 'hanim_vt7';
HAnimJoint100.Center := Vector3(0.0058, 1.3625, -0.0833);
HAnimJoint101 := THAnimJointNode.Create;
HAnimJoint101.FdName.Value := 'vt6';
HAnimJoint101.X3DName := 'hanim_vt6';
HAnimJoint101.Center := Vector3(0.0059, 1.3866, -0.08);
HAnimJoint102 := THAnimJointNode.Create;
HAnimJoint102.FdName.Value := 'vt5';
end;

procedure InitJohnJoint2Part11;
begin
HAnimJoint102.X3DName := 'hanim_vt5';
HAnimJoint102.Center := Vector3(0.006, 1.4102, -0.0745);
HAnimJoint103 := THAnimJointNode.Create;
HAnimJoint103.FdName.Value := 'vt4';
HAnimJoint103.X3DName := 'hanim_vt4';
HAnimJoint103.Center := Vector3(0.0061, 1.432, -0.0675);
HAnimJoint104 := THAnimJointNode.Create;
HAnimJoint104.FdName.Value := 'vt3';
HAnimJoint104.X3DName := 'hanim_vt3';
HAnimJoint104.Center := Vector3(0.0062, 1.4583, -0.057);
HAnimJoint105 := THAnimJointNode.Create;
HAnimJoint105.FdName.Value := 'vt2';
HAnimJoint105.X3DName := 'hanim_vt2';
HAnimJoint105.Center := Vector3(0.0063, 1.4761, -0.0484);
HAnimJoint106 := THAnimJointNode.Create;
HAnimJoint106.FdName.Value := 'vt1';
HAnimJoint106.X3DName := 'hanim_vt1';
HAnimJoint106.Center := Vector3(0.0065, 1.4951, -0.0387);
HAnimJoint107 := THAnimJointNode.Create;
HAnimJoint107.FdName.Value := 'vc7';
HAnimJoint107.X3DName := 'hanim_vc7';
HAnimJoint107.Center := Vector3(0.0066, 1.5132, -0.0301);
HAnimJoint108 := THAnimJointNode.Create;
HAnimJoint108.FdName.Value := 'vc6';
HAnimJoint108.X3DName := 'hanim_vc6';
HAnimJoint108.Center := Vector3(0.0066, 1.5357, -0.0143);
HAnimJoint109 := THAnimJointNode.Create;
HAnimJoint109.FdName.Value := 'vc5';
HAnimJoint109.X3DName := 'hanim_vc5';
HAnimJoint109.Center := Vector3(0.0066, 1.552, -0.0082);
HAnimJoint110 := THAnimJointNode.Create;
HAnimJoint110.FdName.Value := 'vc4';
HAnimJoint110.X3DName := 'hanim_vc4';
HAnimJoint110.Center := Vector3(0.0066, 1.5662, -0.0084);
HAnimJoint111 := THAnimJointNode.Create;
HAnimJoint111.FdName.Value := 'vc3';
HAnimJoint111.X3DName := 'hanim_vc3';
HAnimJoint111.Center := Vector3(0.0066, 1.58, -0.0103);
HAnimJoint112 := THAnimJointNode.Create;
HAnimJoint112.FdName.Value := 'vc2';
end;

procedure InitJohnJoint2Part12;
begin
HAnimJoint112.X3DName := 'hanim_vc2';
HAnimJoint112.Center := Vector3(0.0066, 1.5928, -0.0103);
HAnimJoint113 := THAnimJointNode.Create;
HAnimJoint113.FdName.Value := 'vc1';
HAnimJoint113.X3DName := 'hanim_vc1';
HAnimJoint113.Center := Vector3(0.0066, 1.6144, -0.0034);
HAnimJoint114 := THAnimJointNode.Create;
HAnimJoint114.FdName.Value := 'skullbase';
HAnimJoint114.X3DName := 'hanim_skullbase';
HAnimJoint114.Center := Vector3(0.0044, 1.6209, 0.0236);
HAnimJoint115 := THAnimJointNode.Create;
HAnimJoint115.FdName.Value := 'l_eyelid_joint';
HAnimJoint115.X3DName := 'hanim_l_eyelid_joint';
HAnimJoint115.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint115);
HAnimJoint116 := THAnimJointNode.Create;
HAnimJoint116.FdName.Value := 'r_eyelid_joint';
HAnimJoint116.X3DName := 'hanim_r_eyelid_joint';
HAnimJoint116.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint116);
HAnimJoint117 := THAnimJointNode.Create;
HAnimJoint117.FdName.Value := 'l_eyeball_joint';
HAnimJoint117.X3DName := 'hanim_l_eyeball_joint';
HAnimJoint117.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint117);
HAnimJoint118 := THAnimJointNode.Create;
HAnimJoint118.FdName.Value := 'r_eyeball_joint';
HAnimJoint118.X3DName := 'hanim_r_eyeball_joint';
HAnimJoint118.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint118);
HAnimJoint119 := THAnimJointNode.Create;
HAnimJoint119.FdName.Value := 'l_eyebrow_joint';
HAnimJoint119.X3DName := 'hanim_l_eyebrow_joint';
HAnimJoint119.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint119);
HAnimJoint120 := THAnimJointNode.Create;
HAnimJoint120.FdName.Value := 'r_eyebrow_joint';
HAnimJoint120.X3DName := 'hanim_r_eyebrow_joint';
HAnimJoint120.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint120);
end;

procedure InitJohnJoint2Part13;
begin
HAnimJoint121 := THAnimJointNode.Create;
HAnimJoint121.FdName.Value := 'temporomandibular';
HAnimJoint121.X3DName := 'hanim_temporomandibular';
HAnimJoint121.Center := Vector3(0, 1, 0);
HAnimJoint114.FdChildren.Add(HAnimJoint121);
HAnimJoint113.FdChildren.Add(HAnimJoint114);
HAnimJoint112.FdChildren.Add(HAnimJoint113);
HAnimJoint111.FdChildren.Add(HAnimJoint112);
HAnimJoint110.FdChildren.Add(HAnimJoint111);
HAnimJoint109.FdChildren.Add(HAnimJoint110);
HAnimJoint108.FdChildren.Add(HAnimJoint109);
HAnimJoint107.FdChildren.Add(HAnimJoint108);
HAnimJoint106.FdChildren.Add(HAnimJoint107);
HAnimJoint122 := THAnimJointNode.Create;
HAnimJoint122.FdName.Value := 'l_sternoclavicular';
HAnimJoint122.X3DName := 'hanim_l_sternoclavicular';
HAnimJoint122.Center := Vector3(0.082, 1.4488, -0.0353);
HAnimJoint123 := THAnimJointNode.Create;
HAnimJoint123.FdName.Value := 'l_acromioclavicular';
HAnimJoint123.X3DName := 'hanim_l_acromioclavicular';
HAnimJoint123.Center := Vector3(0.0962, 1.4269, -0.0424);
HAnimJoint124 := THAnimJointNode.Create;
HAnimJoint124.FdName.Value := 'l_shoulder';
HAnimJoint124.X3DName := 'hanim_l_shoulder';
HAnimJoint124.Center := Vector3(0.2029, 1.4376, -0.0387);
HAnimJoint125 := THAnimJointNode.Create;
HAnimJoint125.FdName.Value := 'l_elbow';
HAnimJoint125.X3DName := 'hanim_l_elbow';
HAnimJoint125.Center := Vector3(0.2014, 1.1357, -0.0682);
HAnimJoint126 := THAnimJointNode.Create;
HAnimJoint126.FdName.Value := 'l_radiocarpal';
HAnimJoint126.X3DName := 'hanim_l_radiocarpal';
HAnimJoint126.Center := Vector3(0.1984, 0.8663, -0.0583);
HAnimJoint127 := THAnimJointNode.Create;
HAnimJoint127.FdName.Value := 'l_midcarpal_1';
HAnimJoint127.X3DName := 'hanim_l_midcarpal_1';
HAnimJoint127.Center := Vector3(0, 1, 0);
HAnimJoint128 := THAnimJointNode.Create;
HAnimJoint128.FdName.Value := 'l_carpometacarpal_1';
HAnimJoint128.X3DName := 'hanim_l_carpometacarpal_1';
end;

procedure InitJohnJoint2Part14;
begin
HAnimJoint128.Center := Vector3(0.1924, 0.8472, -0.0534);
HAnimJoint129 := THAnimJointNode.Create;
HAnimJoint129.FdName.Value := 'l_metacarpophalangeal_1';
HAnimJoint129.X3DName := 'hanim_l_metacarpophalangeal_1';
HAnimJoint129.Center := Vector3(0.1951, 0.8226, 0.0246);
HAnimJoint130 := THAnimJointNode.Create;
HAnimJoint130.FdName.Value := 'l_carpal_interphalangeal_1';
HAnimJoint130.X3DName := 'hanim_l_carpal_interphalangeal_1';
HAnimJoint130.Center := Vector3(0.1955, 0.8159, 0.0464);
HAnimJoint129.FdChildren.Add(HAnimJoint130);
HAnimJoint128.FdChildren.Add(HAnimJoint129);
HAnimJoint127.FdChildren.Add(HAnimJoint128);
HAnimJoint126.FdChildren.Add(HAnimJoint127);
HAnimJoint131 := THAnimJointNode.Create;
HAnimJoint131.FdName.Value := 'l_midcarpal_2';
HAnimJoint131.X3DName := 'hanim_l_midcarpal_2';
HAnimJoint131.Center := Vector3(0, 1, 0);
HAnimJoint132 := THAnimJointNode.Create;
HAnimJoint132.FdName.Value := 'l_carpometacarpal_2';
HAnimJoint132.X3DName := 'hanim_l_carpometacarpal_2';
HAnimJoint132.Center := Vector3(0.1983, 0.8024, -0.028);
HAnimJoint133 := THAnimJointNode.Create;
HAnimJoint133.FdName.Value := 'l_metacarpophalangeal_2';
HAnimJoint133.X3DName := 'hanim_l_metacarpophalangeal_2';
HAnimJoint133.Center := Vector3(0.1983, 0.7815, -0.028);
HAnimJoint134 := THAnimJointNode.Create;
HAnimJoint134.FdName.Value := 'l_carpal_proximal_interphalangeal_2';
HAnimJoint134.X3DName := 'hanim_l_carpal_proximal_interphalangeal_2';
HAnimJoint134.Center := Vector3(0.2017, 0.7363, -0.0248);
HAnimJoint135 := THAnimJointNode.Create;
HAnimJoint135.FdName.Value := 'l_carpal_distal_interphalangeal_2';
HAnimJoint135.X3DName := 'hanim_l_carpal_distal_interphalangeal_2';
HAnimJoint135.Center := Vector3(0.2028, 0.7139, -0.0236);
HAnimJoint134.FdChildren.Add(HAnimJoint135);
HAnimJoint133.FdChildren.Add(HAnimJoint134);
HAnimJoint132.FdChildren.Add(HAnimJoint133);
HAnimJoint131.FdChildren.Add(HAnimJoint132);
HAnimJoint126.FdChildren.Add(HAnimJoint131);
HAnimJoint136 := THAnimJointNode.Create;
HAnimJoint136.FdName.Value := 'l_midcarpal_3';
end;

procedure InitJohnJoint2Part15;
begin
HAnimJoint136.X3DName := 'hanim_l_midcarpal_3';
HAnimJoint136.Center := Vector3(0, 1, 0);
HAnimJoint137 := THAnimJointNode.Create;
HAnimJoint137.FdName.Value := 'l_carpometacarpal_3';
HAnimJoint137.X3DName := 'hanim_l_carpometacarpal_3';
HAnimJoint137.Center := Vector3(0.1987, 0.8029, -0.053);
HAnimJoint138 := THAnimJointNode.Create;
HAnimJoint138.FdName.Value := 'l_metacarpophalangeal_3';
HAnimJoint138.X3DName := 'hanim_l_metacarpophalangeal_3';
HAnimJoint138.Center := Vector3(0.1987, 0.7818, -0.053);
HAnimJoint139 := THAnimJointNode.Create;
HAnimJoint139.FdName.Value := 'l_carpal_proximal_interphalangeal_3';
HAnimJoint139.X3DName := 'hanim_l_carpal_proximal_interphalangeal_3';
HAnimJoint139.Center := Vector3(0.2013, 0.7273, -0.0503);
HAnimJoint140 := THAnimJointNode.Create;
HAnimJoint140.FdName.Value := 'l_carpal_distal_interphalangeal_3';
HAnimJoint140.X3DName := 'hanim_l_carpal_distal_interphalangeal_3';
HAnimJoint140.Center := Vector3(0.2026, 0.7011, -0.0494);
HAnimJoint139.FdChildren.Add(HAnimJoint140);
HAnimJoint138.FdChildren.Add(HAnimJoint139);
HAnimJoint137.FdChildren.Add(HAnimJoint138);
HAnimJoint136.FdChildren.Add(HAnimJoint137);
HAnimJoint126.FdChildren.Add(HAnimJoint136);
HAnimJoint141 := THAnimJointNode.Create;
HAnimJoint141.FdName.Value := 'l_midcarpal_4_5';
HAnimJoint141.X3DName := 'hanim_l_midcarpal_4_5';
HAnimJoint141.Center := Vector3(0, 1, 0);
HAnimJoint142 := THAnimJointNode.Create;
HAnimJoint142.FdName.Value := 'l_carpometacarpal_4';
HAnimJoint142.X3DName := 'hanim_l_carpometacarpal_4';
HAnimJoint142.Center := Vector3(0.1956, 0.8019, -0.0794);
HAnimJoint143 := THAnimJointNode.Create;
HAnimJoint143.FdName.Value := 'l_metacarpophalangeal_4';
HAnimJoint143.X3DName := 'hanim_l_metacarpophalangeal_4';
HAnimJoint143.Center := Vector3(0.1956, 0.7815, -0.0794);
HAnimJoint144 := THAnimJointNode.Create;
HAnimJoint144.FdName.Value := 'l_carpal_proximal_interphalangeal_4';
HAnimJoint144.X3DName := 'hanim_l_carpal_proximal_interphalangeal_4';
HAnimJoint144.Center := Vector3(0.1973, 0.7287, -0.0777);
HAnimJoint145 := THAnimJointNode.Create;
end;

procedure InitJohnJoint2Part16;
begin
HAnimJoint145.FdName.Value := 'l_carpal_distal_interphalangeal_4';
HAnimJoint145.X3DName := 'hanim_l_carpal_distal_interphalangeal_4';
HAnimJoint145.Center := Vector3(0.1983, 0.7045, -0.0767);
HAnimJoint144.FdChildren.Add(HAnimJoint145);
HAnimJoint143.FdChildren.Add(HAnimJoint144);
HAnimJoint142.FdChildren.Add(HAnimJoint143);
HAnimJoint141.FdChildren.Add(HAnimJoint142);
HAnimJoint146 := THAnimJointNode.Create;
HAnimJoint146.FdName.Value := 'l_carpometacarpal_5';
HAnimJoint146.X3DName := 'hanim_l_carpometacarpal_5';
HAnimJoint146.Center := Vector3(0.1925, 0.8066, -0.1036);
HAnimJoint147 := THAnimJointNode.Create;
HAnimJoint147.FdName.Value := 'l_metacarpophalangeal_5';
HAnimJoint147.X3DName := 'hanim_l_metacarpophalangeal_5';
HAnimJoint147.Center := Vector3(0.1925, 0.7866, -0.1036);
HAnimJoint148 := THAnimJointNode.Create;
HAnimJoint148.FdName.Value := 'l_carpal_proximal_interphalangeal_5';
HAnimJoint148.X3DName := 'hanim_l_carpal_proximal_interphalangeal_5';
HAnimJoint148.Center := Vector3(0.1938, 0.7452, -0.1024);
HAnimJoint149 := THAnimJointNode.Create;
HAnimJoint149.FdName.Value := 'l_carpal_distal_interphalangeal_5';
HAnimJoint149.X3DName := 'hanim_l_carpal_distal_interphalangeal_5';
HAnimJoint149.Center := Vector3(0.1948, 0.7277, -0.1017);
HAnimJoint148.FdChildren.Add(HAnimJoint149);
HAnimJoint147.FdChildren.Add(HAnimJoint148);
HAnimJoint146.FdChildren.Add(HAnimJoint147);
HAnimJoint141.FdChildren.Add(HAnimJoint146);
HAnimJoint126.FdChildren.Add(HAnimJoint141);
HAnimJoint125.FdChildren.Add(HAnimJoint126);
HAnimJoint124.FdChildren.Add(HAnimJoint125);
HAnimJoint123.FdChildren.Add(HAnimJoint124);
HAnimJoint122.FdChildren.Add(HAnimJoint123);
HAnimJoint106.FdChildren.Add(HAnimJoint122);
HAnimJoint150 := THAnimJointNode.Create;
HAnimJoint150.FdName.Value := 'r_sternoclavicular';
HAnimJoint150.X3DName := 'hanim_r_sternoclavicular';
HAnimJoint150.Center := Vector3(-0.0694, 1.46, -0.033);
HAnimJoint151 := THAnimJointNode.Create;
HAnimJoint151.FdName.Value := 'r_acromioclavicular';
HAnimJoint151.X3DName := 'hanim_r_acromioclavicular';
end;

procedure InitJohnJoint2Part17;
begin
HAnimJoint151.Center := Vector3(-0.0836, 1.4281, -0.0401);
HAnimJoint152 := THAnimJointNode.Create;
HAnimJoint152.FdName.Value := 'r_shoulder';
HAnimJoint152.X3DName := 'hanim_r_shoulder';
HAnimJoint152.Center := Vector3(-0.1907, 1.4407, -0.0325);
HAnimJoint153 := THAnimJointNode.Create;
HAnimJoint153.FdName.Value := 'r_elbow';
HAnimJoint153.X3DName := 'hanim_r_elbow';
HAnimJoint153.Center := Vector3(-0.1949, 1.1388, -0.062);
HAnimJoint154 := THAnimJointNode.Create;
HAnimJoint154.FdName.Value := 'r_radiocarpal';
HAnimJoint154.X3DName := 'hanim_r_radiocarpal';
HAnimJoint154.Center := Vector3(-0.1959, 0.8694, -0.0521);
HAnimJoint155 := THAnimJointNode.Create;
HAnimJoint155.FdName.Value := 'r_midcarpal_1';
HAnimJoint155.X3DName := 'hanim_r_midcarpal_1';
HAnimJoint155.Center := Vector3(0, 1, 0);
HAnimJoint156 := THAnimJointNode.Create;
HAnimJoint156.FdName.Value := 'r_carpometacarpal_1';
HAnimJoint156.X3DName := 'hanim_r_carpometacarpal_1';
HAnimJoint156.Center := Vector3(-0.1899, 0.8502, -0.0473);
HAnimJoint157 := THAnimJointNode.Create;
HAnimJoint157.FdName.Value := 'r_metacarpophalangeal_1';
HAnimJoint157.X3DName := 'hanim_r_metacarpophalangeal_1';
HAnimJoint157.Center := Vector3(-0.1874, 0.8256, 0.0306);
HAnimJoint158 := THAnimJointNode.Create;
HAnimJoint158.FdName.Value := 'r_carpal_interphalangeal_1';
HAnimJoint158.X3DName := 'hanim_r_carpal_interphalangeal_1';
HAnimJoint158.Center := Vector3(-0.1864, 0.819, 0.0506);
HAnimJoint157.FdChildren.Add(HAnimJoint158);
HAnimJoint156.FdChildren.Add(HAnimJoint157);
HAnimJoint155.FdChildren.Add(HAnimJoint156);
HAnimJoint154.FdChildren.Add(HAnimJoint155);
HAnimJoint159 := THAnimJointNode.Create;
HAnimJoint159.FdName.Value := 'r_midcarpal_2';
HAnimJoint159.X3DName := 'hanim_r_midcarpal_2';
HAnimJoint159.Center := Vector3(0, 1, 0);
HAnimJoint160 := THAnimJointNode.Create;
HAnimJoint160.FdName.Value := 'r_carpometacarpal_2';
HAnimJoint160.X3DName := 'hanim_r_carpometacarpal_2';
end;

procedure InitJohnJoint2Part18;
begin
HAnimJoint160.Center := Vector3(-0.1961, 0.8055, -0.0218);
HAnimJoint161 := THAnimJointNode.Create;
HAnimJoint161.FdName.Value := 'r_metacarpophalangeal_2';
HAnimJoint161.X3DName := 'hanim_r_metacarpophalangeal_2';
HAnimJoint161.Center := Vector3(-0.1961, 0.7846, -0.0218);
HAnimJoint162 := THAnimJointNode.Create;
HAnimJoint162.FdName.Value := 'r_carpal_proximal_interphalangeal_2';
HAnimJoint162.X3DName := 'hanim_r_carpal_proximal_interphalangeal_2';
HAnimJoint162.Center := Vector3(-0.1954, 0.7393, -0.0185);
HAnimJoint163 := THAnimJointNode.Create;
HAnimJoint163.FdName.Value := 'r_carpal_distal_interphalangeal_2';
HAnimJoint163.X3DName := 'hanim_r_carpal_distal_interphalangeal_2';
HAnimJoint163.Center := Vector3(-0.1945, 0.7169, -0.0173);
HAnimJoint162.FdChildren.Add(HAnimJoint163);
HAnimJoint161.FdChildren.Add(HAnimJoint162);
HAnimJoint160.FdChildren.Add(HAnimJoint161);
HAnimJoint159.FdChildren.Add(HAnimJoint160);
HAnimJoint154.FdChildren.Add(HAnimJoint159);
HAnimJoint164 := THAnimJointNode.Create;
HAnimJoint164.FdName.Value := 'r_midcarpal_3';
HAnimJoint164.X3DName := 'hanim_r_midcarpal_3';
HAnimJoint164.Center := Vector3(0, 1, 0);
HAnimJoint165 := THAnimJointNode.Create;
HAnimJoint165.FdName.Value := 'r_carpometacarpal_3';
HAnimJoint165.X3DName := 'hanim_r_carpometacarpal_3';
HAnimJoint165.Center := Vector3(-0.1972, 0.806, -0.0468);
HAnimJoint166 := THAnimJointNode.Create;
HAnimJoint166.FdName.Value := 'r_metacarpophalangeal_3';
HAnimJoint166.X3DName := 'hanim_r_metacarpophalangeal_3';
HAnimJoint166.Center := Vector3(-0.1972, 0.7849, -0.0468);
HAnimJoint167 := THAnimJointNode.Create;
HAnimJoint167.FdName.Value := 'r_carpal_proximal_interphalangeal_3';
HAnimJoint167.X3DName := 'hanim_r_carpal_proximal_interphalangeal_3';
HAnimJoint167.Center := Vector3(-0.195, 0.7304, -0.0441);
HAnimJoint168 := THAnimJointNode.Create;
HAnimJoint168.FdName.Value := 'r_carpal_distal_interphalangeal_3';
HAnimJoint168.X3DName := 'hanim_r_carpal_distal_interphalangeal_3';
HAnimJoint168.Center := Vector3(-0.1939, 0.7042, -0.0432);
HAnimJoint167.FdChildren.Add(HAnimJoint168);
HAnimJoint166.FdChildren.Add(HAnimJoint167);
end;

procedure InitJohnJoint2Part19;
begin
HAnimJoint165.FdChildren.Add(HAnimJoint166);
HAnimJoint164.FdChildren.Add(HAnimJoint165);
HAnimJoint154.FdChildren.Add(HAnimJoint164);
HAnimJoint169 := THAnimJointNode.Create;
HAnimJoint169.FdName.Value := 'r_midcarpal_4_5';
HAnimJoint169.X3DName := 'hanim_r_midcarpal_4_5';
HAnimJoint169.Center := Vector3(0, 1, 0);
HAnimJoint170 := THAnimJointNode.Create;
HAnimJoint170.FdName.Value := 'r_carpometacarpal_4';
HAnimJoint170.X3DName := 'hanim_r_carpometacarpal_4';
HAnimJoint170.Center := Vector3(-0.1951, 0.8049, -0.0732);
HAnimJoint171 := THAnimJointNode.Create;
HAnimJoint171.FdName.Value := 'r_metacarpophalangeal_4';
HAnimJoint171.X3DName := 'hanim_r_metacarpophalangeal_4';
HAnimJoint171.Center := Vector3(-0.1951, 0.7845, -0.0732);
HAnimJoint172 := THAnimJointNode.Create;
HAnimJoint172.FdName.Value := 'r_carpal_proximal_interphalangeal_4';
HAnimJoint172.X3DName := 'hanim_r_carpal_proximal_interphalangeal_4';
HAnimJoint172.Center := Vector3(-0.192, 0.7318, -0.0716);
HAnimJoint173 := THAnimJointNode.Create;
HAnimJoint173.FdName.Value := 'r_carpal_distal_interphalangeal_4';
HAnimJoint173.X3DName := 'hanim_r_carpal_distal_interphalangeal_4';
HAnimJoint173.Center := Vector3(-0.1908, 0.7077, -0.0706);
HAnimJoint172.FdChildren.Add(HAnimJoint173);
HAnimJoint171.FdChildren.Add(HAnimJoint172);
HAnimJoint170.FdChildren.Add(HAnimJoint171);
HAnimJoint169.FdChildren.Add(HAnimJoint170);
HAnimJoint174 := THAnimJointNode.Create;
HAnimJoint174.FdName.Value := 'r_carpometacarpal_5';
HAnimJoint174.X3DName := 'hanim_r_carpometacarpal_5';
HAnimJoint174.Center := Vector3(-0.1926, 0.8096, -0.0975);
HAnimJoint175 := THAnimJointNode.Create;
HAnimJoint175.FdName.Value := 'r_metacarpophalangeal_5';
HAnimJoint175.X3DName := 'hanim_r_metacarpophalangeal_5';
HAnimJoint175.Center := Vector3(-0.1926, 0.7896, -0.0975);
HAnimJoint176 := THAnimJointNode.Create;
HAnimJoint176.FdName.Value := 'r_carpal_proximal_interphalangeal_5';
HAnimJoint176.X3DName := 'hanim_r_carpal_proximal_interphalangeal_5';
HAnimJoint176.Center := Vector3(-0.1902, 0.7483, -0.0963);
HAnimJoint177 := THAnimJointNode.Create;
end;

procedure InitJohnJoint2Part20;
begin
HAnimJoint177.FdName.Value := 'r_carpal_distal_interphalangeal_5';
HAnimJoint177.X3DName := 'hanim_r_carpal_distal_interphalangeal_5';
HAnimJoint177.Center := Vector3(-0.1908, 0.754, -0.096);
HAnimJoint176.FdChildren.Add(HAnimJoint177);
HAnimJoint175.FdChildren.Add(HAnimJoint176);
HAnimJoint174.FdChildren.Add(HAnimJoint175);
HAnimJoint169.FdChildren.Add(HAnimJoint174);
HAnimJoint154.FdChildren.Add(HAnimJoint169);
HAnimJoint153.FdChildren.Add(HAnimJoint154);
HAnimJoint152.FdChildren.Add(HAnimJoint153);
HAnimJoint151.FdChildren.Add(HAnimJoint152);
HAnimJoint150.FdChildren.Add(HAnimJoint151);
HAnimJoint106.FdChildren.Add(HAnimJoint150);
HAnimJoint105.FdChildren.Add(HAnimJoint106);
HAnimJoint104.FdChildren.Add(HAnimJoint105);
HAnimJoint103.FdChildren.Add(HAnimJoint104);
HAnimJoint102.FdChildren.Add(HAnimJoint103);
HAnimJoint101.FdChildren.Add(HAnimJoint102);
HAnimJoint100.FdChildren.Add(HAnimJoint101);
HAnimJoint99.FdChildren.Add(HAnimJoint100);
HAnimJoint98.FdChildren.Add(HAnimJoint99);
HAnimJoint97.FdChildren.Add(HAnimJoint98);
HAnimJoint96.FdChildren.Add(HAnimJoint97);
HAnimJoint95.FdChildren.Add(HAnimJoint96);
HAnimJoint94.FdChildren.Add(HAnimJoint95);
HAnimJoint93.FdChildren.Add(HAnimJoint94);
HAnimJoint92.FdChildren.Add(HAnimJoint93);
HAnimJoint91.FdChildren.Add(HAnimJoint92);
HAnimJoint90.FdChildren.Add(HAnimJoint91);
HAnimJoint32.FdChildren.Add(HAnimJoint90);
HAnimHumanoid31.FdSkeleton.Add(HAnimJoint32);
Group11.FdChildren.Add(HAnimHumanoid31);
X3D0.AddChildren([Group11]);
end;

function CreateJohnJoint2: TX3DRootNode;
begin
  InitJohnJoint2Part0;
  InitJohnJoint2Part1;
  InitJohnJoint2Part2;
  InitJohnJoint2Part3;
  InitJohnJoint2Part4;
  InitJohnJoint2Part5;
  InitJohnJoint2Part6;
  InitJohnJoint2Part7;
  InitJohnJoint2Part8;
  InitJohnJoint2Part9;
  InitJohnJoint2Part10;
  InitJohnJoint2Part11;
  InitJohnJoint2Part12;
  InitJohnJoint2Part13;
  InitJohnJoint2Part14;
  InitJohnJoint2Part15;
  InitJohnJoint2Part16;
  InitJohnJoint2Part17;
  InitJohnJoint2Part18;
  InitJohnJoint2Part19;
  InitJohnJoint2Part20;
  HAnimHumanoid31.FixJoints;
  HAnimHumanoid31.ApplyRestPose;
  Result := X3D0;
end;

begin
end.
