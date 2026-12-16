unit MainStage;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateMainStage: TX3DRootNode;

implementation

uses CastleVectors, Math;

var
  X3D0: TX3DRootNode;
  Group11: TGroupNode;
  WorldInfo12: TWorldInfoNode;
  NavigationInfo13: TNavigationInfoNode;
  DirectionalLight14: TDirectionalLightNode;
  DirectionalLight15: TDirectionalLightNode;
  DirectionalLight16: TDirectionalLightNode;
  Viewpoint17: TViewpointNode;
  Viewpoint18: TViewpointNode;
  Viewpoint19: TViewpointNode;
  Viewpoint20: TViewpointNode;
  Viewpoint21: TViewpointNode;
  Viewpoint22: TViewpointNode;
  Group23: TGroupNode;
  Transform24: TTransformNode;
  Inline25: TInlineNode;
  Transform26: TTransformNode;
  Shape27: TShapeNode;
  Appearance28: TAppearanceNode;
  Material29: TMaterialNode;
  Box30: TBoxNode;
  Transform31: TTransformNode;
  Shape32: TShapeNode;
  Appearance33: TAppearanceNode;
  Material34: TMaterialNode;
  IndexedLineSet35: TIndexedLineSetNode;
  Coordinate36: TCoordinateNode;
  Transform37: TTransformNode;
  Shape38: TShapeNode;
  Transform41: TTransformNode;
  Shape42: TShapeNode;
  Transform45: TTransformNode;
  Shape46: TShapeNode;
  Transform49: TTransformNode;
  Shape50: TShapeNode;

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

procedure InitMainStagePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['HAnim'] := 1;
X3D0.Meta['title'] := 'MainStage.x3d';
X3D0.Meta['description'] := 'Main stage for HAnim scene Winter and Spring.';
X3D0.Meta['creator'] := 'Joe Williams';
X3D0.Meta['translator'] := 'Joe Williams and Don Brutzman';
X3D0.Meta['created'] := '25 May 2023';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:02:53 GMT';
X3D0.Meta['reference'] := 'originals/0MainStageScene0525.x3dv';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/WinterAndSpring/MainStage.x3d';
Group11 := TGroupNode.Create;
WorldInfo12 := TWorldInfoNode.Create;
WorldInfo12.Title := 'MainStage.x3d';
Group11.FdChildren.Add(WorldInfo12);
NavigationInfo13 := TNavigationInfoNode.Create;
NavigationInfo13.Headlight := False;
Group11.FdChildren.Add(NavigationInfo13);
DirectionalLight14 := TDirectionalLightNode.Create;
DirectionalLight14.Global := True;
DirectionalLight14.AmbientIntensity := 1;
DirectionalLight14.Direction := Vector3(-0.5, -0.5, -0.5);
Group11.FdChildren.Add(DirectionalLight14);
DirectionalLight15 := TDirectionalLightNode.Create;
DirectionalLight15.Global := True;
DirectionalLight15.AmbientIntensity := 1;
DirectionalLight15.Direction := Vector3(-1, -1, -1);
Group11.FdChildren.Add(DirectionalLight15);
DirectionalLight16 := TDirectionalLightNode.Create;
DirectionalLight16.Global := True;
DirectionalLight16.Intensity := 0.5;
DirectionalLight16.AmbientIntensity := 1;
DirectionalLight16.Direction := Vector3(1, 1, -1);
Group11.FdChildren.Add(DirectionalLight16);
Viewpoint17 := TViewpointNode.Create;
Viewpoint17.X3DName := 'Scene_StageFrontViewFar';
Viewpoint17.Description := 'hanim_Stage Front View';
Viewpoint17.Position := Vector3(0, 4, 10);
end;

procedure InitMainStagePart1;
begin
Viewpoint17.Orientation := Vector4(1, 0, 0, -0.449999988);
Group11.FdChildren.Add(Viewpoint17);
Viewpoint18 := TViewpointNode.Create;
Viewpoint18.X3DName := 'Scene_InclinedView';
Viewpoint18.Description := 'hanim_Inclined View';
Viewpoint18.Position := Vector3(2.62, 1.05, 4.06);
Viewpoint18.Orientation := Vector4(-0.112999998, 0.992999971, 0.034699999, 0.671000004);
Group11.FdChildren.Add(Viewpoint18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.X3DName := 'Scene_StageFrontView';
Viewpoint19.Description := 'hanim_Stage Front View';
Viewpoint19.Position := Vector3(0, 1, 5);
Group11.FdChildren.Add(Viewpoint19);
Viewpoint20 := TViewpointNode.Create;
Viewpoint20.X3DName := 'Scene_FeetStageBottomView';
Viewpoint20.Description := 'hanim_feet View';
Viewpoint20.Position := Vector3(0, -10, 0);
Viewpoint20.Orientation := Vector4(1, 0, 0, 1.570000052);
Group11.FdChildren.Add(Viewpoint20);
Viewpoint21 := TViewpointNode.Create;
Viewpoint21.X3DName := 'Scene_HeadTopView';
Viewpoint21.Description := 'hanim_Head Top View';
Viewpoint21.Position := Vector3(0, 15, 0);
Viewpoint21.Orientation := Vector4(1, 0, 0, -1.570000052);
Group11.FdChildren.Add(Viewpoint21);
Viewpoint22 := TViewpointNode.Create;
Viewpoint22.X3DName := 'Scene_TopFrontCloseView';
Viewpoint22.Description := 'hanim_Head Top View';
Viewpoint22.Position := Vector3(0, 8, 3);
Viewpoint22.Orientation := Vector4(1, 0, 0, -1.100000024);
Group11.FdChildren.Add(Viewpoint22);
Group23 := TGroupNode.Create;
Group23.X3DName := 'HAnimStage';
Transform24 := TTransformNode.Create;
Transform24.X3DName := 'cordsysfloor';
Transform24.Scale := Vector3(0.175, 0.175, 0.175);
Inline25 := TInlineNode.Create;
Inline25.SetUrl(['JointCoordinateAxes.x3dv']);
Transform24.FdChildren.Add(Inline25);
Group23.FdChildren.Add(Transform24);
end;

procedure InitMainStagePart2;
begin
Transform26 := TTransformNode.Create;
Transform26.X3DName := 'StageGeometry';
Transform26.Translation := Vector3(0, -0.01, 0);
Transform26.Scale := Vector3(1, 0.01, 1);
Shape27 := TShapeNode.Create;
Appearance28 := TAppearanceNode.Create;
Material29 := TMaterialNode.Create;
Material29.Transparency := 0.6;
Appearance28.Material := Material29;
Shape27.Appearance := Appearance28;
Box30 := TBoxNode.Create;
Box30.Size := Vector3(9, 1, 9);
Shape27.Geometry := Box30;
Transform26.FdChildren.Add(Shape27);
Transform31 := TTransformNode.Create;
Transform31.X3DName := 'Circle0';
Shape32 := TShapeNode.Create;
Appearance33 := TAppearanceNode.Create;
Appearance33.X3DName := 'LineColor';
Material34 := TMaterialNode.Create;
Material34.AmbientIntensity := 1;
Material34.DiffuseColor := Vector3(0.7, 0, 0.9);
Material34.SpecularColor := Vector3(0, 0, 1);
Material34.EmissiveColor := Vector3(0.45, 0.45, 1);
Material34.Shininess := 1;
Appearance33.Material := Material34;
Shape32.Appearance := Appearance33;
IndexedLineSet35 := TIndexedLineSetNode.Create;
IndexedLineSet35.X3DName := 'Orbit1';
IndexedLineSet35.SetCoordIndex([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, -1]);
Coordinate36 := TCoordinateNode.Create;
Coordinate36.SetPoint([Vector3(1, 0, 0), Vector3(0.995, 0, -0.105), Vector3(0.979, 0, -0.208), Vector3(0.951, 0, -0.309), Vector3(0.914, 0, -0.407), Vector3(0.866, 0, -0.5), Vector3(0.809, 0, -0.588), Vector3(0.743, 0, -0.669), Vector3(0.669, 0, -0.743), Vector3(0.588, 0, -0.809), Vector3(0.5, 0, -0.866), Vector3(0.407, 0, -0.914), Vector3(0.309, 0, -0.951), Vector3(0.208, 0, -0.978), Vector3(0.105, 0, -0.995), Vector3(0, 0, -1), Vector3(-0.105, 0, -0.994522), Vector3(-0.208, 0, -0.978), Vector3(-0.309, 0, -0.951), Vector3(-0.407, 0, -0.914), Vector3(-0.5, 0, -0.866), Vector3(-0.588, 0, -0.809), Vector3(-0.669, 0, -0.743), Vector3(-0.743, 0, -0.669), Vector3(-0.809, 0, -0.588), Vector3(-0.866, 0, -0.5), Vector3(-0.914, 0, -0.407), Vector3(-0.951, 0, -0.309), Vector3(-0.978, 0, -0.208), Vector3(-0.995, 0, -0.105), Vector3(-1, 0, 0), Vector3(-0.995, 0, 0.105), Vector3(-0.978, 0, 0.208), Vector3(-0.951, 0, 0.309), Vector3(-0.914, 0, 0.407), Vector3(-0.866, 0, 0.5), Vector3(-0.809, 0, 0.588), Vector3(-0.743, 0, 0.669), Vector3(-0.669, 0, 0.743), Vector3(-0.588, 0, 0.809), Vector3(-0.5, 0, 0.866), Vector3(-0.407, 0, 0.914), Vector3(-0.309, 0, 0.951), Vector3(-0.208, 0, 0.978), Vector3(-0.105, 0, 0.995), Vector3(0, 0, 1), Vector3(0.105, 0, 0.995), Vector3(0.208, 0, 0.978), Vector3(0.309, 0, 0.951), Vector3(0.407, 0, 0.914), Vector3(0.5, 0, 0.866), Vector3(0.588, 0, 0.809), Vector3(0.669, 0, 0.743), Vector3(0.743, 0, 0.669), Vector3(0.809, 0, 0.588), Vector3(0.866, 0, 0.5), Vector3(0.914, 0, 0.407), Vector3(0.951, 0, 0.309), Vector3(0.978, 0, 0.208), Vector3(0.995, 0, 0.104), Vector3(1, 0, 0)]);
IndexedLineSet35.Coord := Coordinate36;
AddLinePickGeometry(Transform31, IndexedLineSet35);
Shape32.Geometry := IndexedLineSet35;
Transform31.FdChildren.Add(Shape32);
Transform26.FdChildren.Add(Transform31);
Transform37 := TTransformNode.Create;
Transform37.X3DName := 'Circle1';
Transform37.Scale := Vector3(0.5, 1, 0.5);
end;

procedure InitMainStagePart3;
begin
Shape38 := TShapeNode.Create;
Shape38.Appearance := Appearance33;
Shape38.Geometry := IndexedLineSet35;
Transform37.FdChildren.Add(Shape38);
Transform26.FdChildren.Add(Transform37);
Transform41 := TTransformNode.Create;
Transform41.X3DName := 'Circle2';
Transform41.Scale := Vector3(0.25, 1, 0.25);
Shape42 := TShapeNode.Create;
Shape42.Appearance := Appearance33;
Shape42.Geometry := IndexedLineSet35;
Transform41.FdChildren.Add(Shape42);
Transform26.FdChildren.Add(Transform41);
Transform45 := TTransformNode.Create;
Transform45.X3DName := 'Circle3';
Transform45.Scale := Vector3(2, 1, 2);
Shape46 := TShapeNode.Create;
Shape46.Appearance := Appearance33;
Shape46.Geometry := IndexedLineSet35;
Transform45.FdChildren.Add(Shape46);
Transform26.FdChildren.Add(Transform45);
Transform49 := TTransformNode.Create;
Transform49.X3DName := 'Circle4';
Transform49.Scale := Vector3(3, 1, 3);
Shape50 := TShapeNode.Create;
Shape50.Appearance := Appearance33;
Shape50.Geometry := IndexedLineSet35;
Transform49.FdChildren.Add(Shape50);
Transform26.FdChildren.Add(Transform49);
Group23.FdChildren.Add(Transform26);
Group11.FdChildren.Add(Group23);
X3D0.AddChildren([Group11]);
end;

function CreateMainStage: TX3DRootNode;
begin
  InitMainStagePart0;
  InitMainStagePart1;
  InitMainStagePart2;
  InitMainStagePart3;
  Result := X3D0;
end;

begin
end.
