unit MainStage;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateMainStage: TX3DRootNode;

implementation

uses CastleVectors, Math;

var
  X3D0: TX3DRootNode;
  Group13: TGroupNode;
  WorldInfo14: TWorldInfoNode;
  NavigationInfo15: TNavigationInfoNode;
  DirectionalLight16: TDirectionalLightNode;
  DirectionalLight17: TDirectionalLightNode;
  DirectionalLight18: TDirectionalLightNode;
  Viewpoint19: TViewpointNode;
  Viewpoint20: TViewpointNode;
  Viewpoint21: TViewpointNode;
  Viewpoint22: TViewpointNode;
  Viewpoint23: TViewpointNode;
  Viewpoint24: TViewpointNode;
  Group25: TGroupNode;
  Transform26: TTransformNode;
  Inline27: TInlineNode;
  Transform28: TTransformNode;
  Shape29: TShapeNode;
  Appearance30: TAppearanceNode;
  Material31: TMaterialNode;
  Box32: TBoxNode;
  Transform33: TTransformNode;
  Shape34: TShapeNode;
  Appearance35: TAppearanceNode;
  Material36: TMaterialNode;
  IndexedLineSet37: TIndexedLineSetNode;
  Coordinate38: TCoordinateNode;
  Transform39: TTransformNode;
  Shape40: TShapeNode;
  Transform43: TTransformNode;
  Shape44: TShapeNode;
  Transform47: TTransformNode;
  Shape48: TShapeNode;
  Transform51: TTransformNode;
  Shape52: TShapeNode;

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
X3D0.ForceVersion.Minor := 0;
X3D0.Components['HAnim'] := 1;
X3D0.Meta['title'] := 'MainStage.x3d';
X3D0.Meta['description'] := 'Main stage for HAnim scene Winter and Spring.';
X3D0.Meta['creator'] := 'Joe Williams';
X3D0.Meta['translator'] := 'Joe Williams and Don Brutzman';
X3D0.Meta['created'] := '25 May 2023';
X3D0.Meta['modified'] := '27 May 2023';
X3D0.Meta['reference'] := 'originals/0MainStageScene0525.x3dv';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/HumanoidAnimation/WinterAndSpring/MainStage.x3d';
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group13 := TGroupNode.Create;
WorldInfo14 := TWorldInfoNode.Create;
WorldInfo14.Title := 'MainStage.x3d';
Group13.FdChildren.Add(WorldInfo14);
NavigationInfo15 := TNavigationInfoNode.Create;
NavigationInfo15.Headlight := False;
Group13.FdChildren.Add(NavigationInfo15);
DirectionalLight16 := TDirectionalLightNode.Create;
DirectionalLight16.AmbientIntensity := 1;
DirectionalLight16.Direction := Vector3(-0.5, -0.5, -0.5);
DirectionalLight16.Global := True;
Group13.FdChildren.Add(DirectionalLight16);
DirectionalLight17 := TDirectionalLightNode.Create;
DirectionalLight17.AmbientIntensity := 1;
DirectionalLight17.Direction := Vector3(-1, -1, -1);
DirectionalLight17.Global := True;
Group13.FdChildren.Add(DirectionalLight17);
DirectionalLight18 := TDirectionalLightNode.Create;
DirectionalLight18.AmbientIntensity := 1;
DirectionalLight18.Direction := Vector3(1, 1, -1);
DirectionalLight18.Global := True;
DirectionalLight18.Intensity := 0.5;
Group13.FdChildren.Add(DirectionalLight18);
Viewpoint19 := TViewpointNode.Create;
Viewpoint19.X3DName := 'Scene_StageFrontViewFar';
end;

procedure InitMainStagePart1;
begin
Viewpoint19.Description := 'hanim_Stage Front View';
Viewpoint19.Orientation := Vector4(1, 0, 0, -0.449999988);
Viewpoint19.Position := Vector3(0, 4, 10);
Group13.FdChildren.Add(Viewpoint19);
Viewpoint20 := TViewpointNode.Create;
Viewpoint20.X3DName := 'Scene_InclinedView';
Viewpoint20.Description := 'hanim_Inclined View';
Viewpoint20.Orientation := Vector4(-0.112999998, 0.992999971, 0.034699999, 0.671000004);
Viewpoint20.Position := Vector3(2.619999886, 1.049999952, 4.059999943);
Group13.FdChildren.Add(Viewpoint20);
Viewpoint21 := TViewpointNode.Create;
Viewpoint21.X3DName := 'Scene_StageFrontView';
Viewpoint21.Description := 'hanim_Stage Front View';
Viewpoint21.Position := Vector3(0, 1, 5);
Group13.FdChildren.Add(Viewpoint21);
Viewpoint22 := TViewpointNode.Create;
Viewpoint22.X3DName := 'Scene_FeetStageBottomView';
Viewpoint22.Description := 'hanim_feet View';
Viewpoint22.Orientation := Vector4(1, 0, 0, 1.570000052);
Viewpoint22.Position := Vector3(0, -10, 0);
Group13.FdChildren.Add(Viewpoint22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.X3DName := 'Scene_HeadTopView';
Viewpoint23.Description := 'hanim_Head Top View';
Viewpoint23.Orientation := Vector4(1, 0, 0, -1.570000052);
Viewpoint23.Position := Vector3(0, 15, 0);
Group13.FdChildren.Add(Viewpoint23);
Viewpoint24 := TViewpointNode.Create;
Viewpoint24.X3DName := 'Scene_TopFrontCloseView';
Viewpoint24.Description := 'hanim_Head Top View';
Viewpoint24.Orientation := Vector4(1, 0, 0, -1.100000024);
Viewpoint24.Position := Vector3(0, 8, 3);
Group13.FdChildren.Add(Viewpoint24);
Group25 := TGroupNode.Create;
Group25.X3DName := 'HAnimStage';
Transform26 := TTransformNode.Create;
Transform26.X3DName := 'cordsysfloor';
Transform26.Scale := Vector3(0.174999997, 0.174999997, 0.174999997);
Inline27 := TInlineNode.Create;
Inline27.SetUrl(['JointCoordinateAxes.x3dv']);
end;

procedure InitMainStagePart2;
begin
Transform26.FdChildren.Add(Inline27);
Group25.FdChildren.Add(Transform26);
Transform28 := TTransformNode.Create;
Transform28.X3DName := 'StageGeometry';
Transform28.Scale := Vector3(1, 0.01, 1);
Transform28.Translation := Vector3(0, -0.01, 0);
Shape29 := TShapeNode.Create;
Appearance30 := TAppearanceNode.Create;
Material31 := TMaterialNode.Create;
Material31.Transparency := 0.6;
Appearance30.Material := Material31;
Shape29.Appearance := Appearance30;
Box32 := TBoxNode.Create;
Box32.Size := Vector3(9, 1, 9);
Shape29.Geometry := Box32;
Transform28.FdChildren.Add(Shape29);
Transform33 := TTransformNode.Create;
Transform33.X3DName := 'Circle0';
Shape34 := TShapeNode.Create;
Appearance35 := TAppearanceNode.Create;
Appearance35.X3DName := 'LineColor';
Material36 := TMaterialNode.Create;
Material36.AmbientIntensity := 1;
Material36.DiffuseColor := Vector3(0.699999988, 0, 0.899999976);
Material36.EmissiveColor := Vector3(0.449999988, 0.449999988, 1);
Material36.Shininess := 1;
Material36.SpecularColor := Vector3(0, 0, 1);
Appearance35.Material := Material36;
Shape34.Appearance := Appearance35;
IndexedLineSet37 := TIndexedLineSetNode.Create;
IndexedLineSet37.X3DName := 'Orbit1';
IndexedLineSet37.SetCoordIndex([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, -1]);
Coordinate38 := TCoordinateNode.Create;
Coordinate38.FdPoint.Items.Clear;
Coordinate38.FdPoint.Items.Capacity := 61;
Coordinate38.FdPoint.Items.Add(Vector3(1, 0, 0));
Coordinate38.FdPoint.Items.Add(Vector3(0.995000005, 0, -0.104999997));
Coordinate38.FdPoint.Items.Add(Vector3(0.978999972, 0, -0.208000004));
Coordinate38.FdPoint.Items.Add(Vector3(0.950999975, 0, -0.308999985));
Coordinate38.FdPoint.Items.Add(Vector3(0.913999975, 0, -0.407000005));
end;

procedure InitMainStagePart3;
begin
Coordinate38.FdPoint.Items.Add(Vector3(0.865999997, 0, -0.5));
Coordinate38.FdPoint.Items.Add(Vector3(0.809000015, 0, -0.588));
Coordinate38.FdPoint.Items.Add(Vector3(0.742999971, 0, -0.66900003));
Coordinate38.FdPoint.Items.Add(Vector3(0.66900003, 0, -0.742999971));
Coordinate38.FdPoint.Items.Add(Vector3(0.588, 0, -0.809000015));
Coordinate38.FdPoint.Items.Add(Vector3(0.5, 0, -0.865999997));
Coordinate38.FdPoint.Items.Add(Vector3(0.407000005, 0, -0.913999975));
Coordinate38.FdPoint.Items.Add(Vector3(0.308999985, 0, -0.950999975));
Coordinate38.FdPoint.Items.Add(Vector3(0.208000004, 0, -0.977999985));
Coordinate38.FdPoint.Items.Add(Vector3(0.104999997, 0, -0.995000005));
Coordinate38.FdPoint.Items.Add(Vector3(0, 0, -1));
Coordinate38.FdPoint.Items.Add(Vector3(-0.104999997, 0, -0.994521976));
Coordinate38.FdPoint.Items.Add(Vector3(-0.208000004, 0, -0.977999985));
Coordinate38.FdPoint.Items.Add(Vector3(-0.308999985, 0, -0.950999975));
Coordinate38.FdPoint.Items.Add(Vector3(-0.407000005, 0, -0.913999975));
Coordinate38.FdPoint.Items.Add(Vector3(-0.5, 0, -0.865999997));
Coordinate38.FdPoint.Items.Add(Vector3(-0.588, 0, -0.809000015));
Coordinate38.FdPoint.Items.Add(Vector3(-0.66900003, 0, -0.742999971));
Coordinate38.FdPoint.Items.Add(Vector3(-0.742999971, 0, -0.66900003));
Coordinate38.FdPoint.Items.Add(Vector3(-0.809000015, 0, -0.588));
Coordinate38.FdPoint.Items.Add(Vector3(-0.865999997, 0, -0.5));
Coordinate38.FdPoint.Items.Add(Vector3(-0.913999975, 0, -0.407000005));
Coordinate38.FdPoint.Items.Add(Vector3(-0.950999975, 0, -0.308999985));
Coordinate38.FdPoint.Items.Add(Vector3(-0.977999985, 0, -0.208000004));
Coordinate38.FdPoint.Items.Add(Vector3(-0.995000005, 0, -0.104999997));
Coordinate38.FdPoint.Items.Add(Vector3(-1, 0, 0));
Coordinate38.FdPoint.Items.Add(Vector3(-0.995000005, 0, 0.104999997));
Coordinate38.FdPoint.Items.Add(Vector3(-0.977999985, 0, 0.208000004));
Coordinate38.FdPoint.Items.Add(Vector3(-0.950999975, 0, 0.308999985));
Coordinate38.FdPoint.Items.Add(Vector3(-0.913999975, 0, 0.407000005));
Coordinate38.FdPoint.Items.Add(Vector3(-0.865999997, 0, 0.5));
Coordinate38.FdPoint.Items.Add(Vector3(-0.809000015, 0, 0.588));
Coordinate38.FdPoint.Items.Add(Vector3(-0.742999971, 0, 0.66900003));
Coordinate38.FdPoint.Items.Add(Vector3(-0.66900003, 0, 0.742999971));
Coordinate38.FdPoint.Items.Add(Vector3(-0.588, 0, 0.809000015));
Coordinate38.FdPoint.Items.Add(Vector3(-0.5, 0, 0.865999997));
Coordinate38.FdPoint.Items.Add(Vector3(-0.407000005, 0, 0.913999975));
Coordinate38.FdPoint.Items.Add(Vector3(-0.308999985, 0, 0.950999975));
Coordinate38.FdPoint.Items.Add(Vector3(-0.208000004, 0, 0.977999985));
Coordinate38.FdPoint.Items.Add(Vector3(-0.104999997, 0, 0.995000005));
end;

procedure InitMainStagePart4;
begin
Coordinate38.FdPoint.Items.Add(Vector3(0, 0, 1));
Coordinate38.FdPoint.Items.Add(Vector3(0.104999997, 0, 0.995000005));
Coordinate38.FdPoint.Items.Add(Vector3(0.208000004, 0, 0.977999985));
Coordinate38.FdPoint.Items.Add(Vector3(0.308999985, 0, 0.950999975));
Coordinate38.FdPoint.Items.Add(Vector3(0.407000005, 0, 0.913999975));
Coordinate38.FdPoint.Items.Add(Vector3(0.5, 0, 0.865999997));
Coordinate38.FdPoint.Items.Add(Vector3(0.588, 0, 0.809000015));
Coordinate38.FdPoint.Items.Add(Vector3(0.66900003, 0, 0.742999971));
Coordinate38.FdPoint.Items.Add(Vector3(0.742999971, 0, 0.66900003));
Coordinate38.FdPoint.Items.Add(Vector3(0.809000015, 0, 0.588));
Coordinate38.FdPoint.Items.Add(Vector3(0.865999997, 0, 0.5));
Coordinate38.FdPoint.Items.Add(Vector3(0.913999975, 0, 0.407000005));
Coordinate38.FdPoint.Items.Add(Vector3(0.950999975, 0, 0.308999985));
Coordinate38.FdPoint.Items.Add(Vector3(0.977999985, 0, 0.208000004));
Coordinate38.FdPoint.Items.Add(Vector3(0.995000005, 0, 0.104000002));
Coordinate38.FdPoint.Items.Add(Vector3(1, 0, 0));
IndexedLineSet37.Coord := Coordinate38;
AddLinePickGeometry(Transform33, IndexedLineSet37);
Shape34.Geometry := IndexedLineSet37;
Transform33.FdChildren.Add(Shape34);
Transform28.FdChildren.Add(Transform33);
Transform39 := TTransformNode.Create;
Transform39.X3DName := 'Circle1';
Transform39.Scale := Vector3(0.5, 1, 0.5);
Shape40 := TShapeNode.Create;
Shape40.Appearance := Appearance35;
Shape40.Geometry := IndexedLineSet37;
Transform39.FdChildren.Add(Shape40);
Transform28.FdChildren.Add(Transform39);
Transform43 := TTransformNode.Create;
Transform43.X3DName := 'Circle2';
Transform43.Scale := Vector3(0.25, 1, 0.25);
Shape44 := TShapeNode.Create;
Shape44.Appearance := Appearance35;
Shape44.Geometry := IndexedLineSet37;
Transform43.FdChildren.Add(Shape44);
Transform28.FdChildren.Add(Transform43);
Transform47 := TTransformNode.Create;
Transform47.X3DName := 'Circle3';
Transform47.Scale := Vector3(2, 1, 2);
end;

procedure InitMainStagePart5;
begin
Shape48 := TShapeNode.Create;
Shape48.Appearance := Appearance35;
Shape48.Geometry := IndexedLineSet37;
Transform47.FdChildren.Add(Shape48);
Transform28.FdChildren.Add(Transform47);
Transform51 := TTransformNode.Create;
Transform51.X3DName := 'Circle4';
Transform51.Scale := Vector3(3, 1, 3);
Shape52 := TShapeNode.Create;
Shape52.Appearance := Appearance35;
Shape52.Geometry := IndexedLineSet37;
Transform51.FdChildren.Add(Shape52);
Transform28.FdChildren.Add(Transform51);
Group25.FdChildren.Add(Transform28);
Group13.FdChildren.Add(Group25);
X3D0.AddChildren([Group13]);
end;

function CreateMainStage: TX3DRootNode;
begin
  InitMainStagePart0;
  InitMainStagePart1;
  InitMainStagePart2;
  InitMainStagePart3;
  InitMainStagePart4;
  InitMainStagePart5;
  Result := X3D0;
end;

begin
end.
