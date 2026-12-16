unit rubikPly;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreaterubikPly: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math;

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
  Group6: TGroupNode;
  ProtoDeclare7: TX3DPrototype;
  FieldDecl9: TX3DInterfaceDeclaration;
  FieldVal9: TSFVec3f;
  FieldDecl10: TX3DInterfaceDeclaration;
  FieldVal10: TMFNode;
  Shape11: TShapeNode;
  Appearance12: TAppearanceNode;
  Material13: TMaterialNode;
  Sphere14: TSphereNode;
  Transform16: TTransformNode;
  ProtoDeclare17: TX3DPrototype;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFVec3f;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TMFNode;
  Shape21: TShapeNode;
  Appearance22: TAppearanceNode;
  Material23: TMaterialNode;
  Sphere24: TSphereNode;
  Transform26: TTransformNode;
  ProtoInstance27: TX3DPrototypeNode;
  ProtoInstance27Inst: TX3DNode;
  ProtoInstance28: TX3DPrototypeNode;
  ProtoInstance28Inst: TX3DNode;
  ProtoInstance30: TX3DPrototypeNode;
  ProtoInstance30Inst: TX3DNode;
  ProtoDeclare32: TX3DPrototype;
  FieldDecl34: TX3DInterfaceDeclaration;
  FieldVal34: TSFVec3f;
  FieldDecl35: TX3DInterfaceDeclaration;
  FieldVal35: TMFNode;
  Shape36: TShapeNode;
  Appearance37: TAppearanceNode;
  Material38: TMaterialNode;
  Sphere39: TSphereNode;
  Transform41: TTransformNode;
  ProtoInstance42: TX3DPrototypeNode;
  ProtoInstance42Inst: TX3DNode;
  ProtoInstance43: TX3DPrototypeNode;
  ProtoInstance43Inst: TX3DNode;
  ProtoInstance45: TX3DPrototypeNode;
  ProtoInstance45Inst: TX3DNode;
  ProtoDeclare47: TX3DPrototype;
  FieldDecl49: TX3DInterfaceDeclaration;
  FieldVal49: TSFVec3f;
  FieldDecl50: TX3DInterfaceDeclaration;
  FieldVal50: TMFNode;
  Shape51: TShapeNode;
  Appearance52: TAppearanceNode;
  Material53: TMaterialNode;
  Sphere54: TSphereNode;
  Transform56: TTransformNode;
  ProtoInstance57: TX3DPrototypeNode;
  ProtoInstance57Inst: TX3DNode;
  ProtoInstance58: TX3DPrototypeNode;
  ProtoInstance58Inst: TX3DNode;
  ProtoInstance60: TX3DPrototypeNode;
  ProtoInstance60Inst: TX3DNode;
  NavigationInfo62: TNavigationInfoNode;
  Viewpoint63: TViewpointNode;
  ProtoInstance64: TX3DPrototypeNode;
  Group66: TGroupNode;
  Shape67: TShapeNode;
  IndexedFaceSet68: TIndexedFaceSetNode;
  Color69: TColorNode;
  Coordinate70: TCoordinateNode;
  Shape71: TShapeNode;
  IndexedLineSet72: TIndexedLineSetNode;
  Color73: TColorNode;
  Coordinate74: TCoordinateNode;
  ProtoInstance64Inst: TX3DNode;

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

procedure InitrubikPlyPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'rubikFurnace.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
ProtoDeclare7 := CreateEmptyPrototype('anyShape');
ProtoDeclare7.X3DName := 'anyShape';
FieldVal9 := TSFVec3f.CreateUndefined(nil, True, 'xtranslation');
FieldDecl9 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl9.FieldOrEvent := FieldVal9;
FieldVal9.ParentInterfaceDeclaration := FieldDecl9;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl9);
FieldVal10 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl10 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl10.FieldOrEvent := FieldVal10;
FieldVal10.ParentInterfaceDeclaration := FieldDecl10;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl10);
Shape11 := TShapeNode.Create;
Shape11.X3DName := '_1';
Appearance12 := TAppearanceNode.Create;
Material13 := TMaterialNode.Create;
Material13.DiffuseColor := Vector3(1, 1, 1);
Appearance12.Material := Material13;
Shape11.Appearance := Appearance12;
Sphere14 := TSphereNode.Create;
Shape11.Geometry := Sphere14;
FieldVal10.Add(Shape11);
Transform16 := TTransformNode.Create;
Transform16.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
Transform16.FieldOrEvent('children', True).IsClauseNamesAdd('myShape');
ProtoDeclare7.Node.FdChildren.Add(Transform16);
X3D0.AddPrototype(ProtoDeclare7);
ProtoDeclare17 := CreateEmptyPrototype('three');
ProtoDeclare17.X3DName := 'three';
FieldVal19 := TSFVec3f.CreateUndefined(nil, True, 'ytranslation');
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitrubikPlyPart1;
begin
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl20);
Shape21 := TShapeNode.Create;
Shape21.X3DName := '_2';
Appearance22 := TAppearanceNode.Create;
Material23 := TMaterialNode.Create;
Material23.DiffuseColor := Vector3(1, 1, 1);
Appearance22.Material := Material23;
Shape21.Appearance := Appearance22;
Sphere24 := TSphereNode.Create;
Shape21.Geometry := Sphere24;
FieldVal20.Add(Shape21);
Transform26 := TTransformNode.Create;
ProtoInstance27 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance27.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance27Inst := ProtoInstance27.Instantiate;
Transform26.FdChildren.Add(ProtoInstance27Inst);
ProtoInstance28 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
if ProtoInstance28.Field('xtranslation') <> nil then (ProtoInstance28.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance28.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance28Inst := ProtoInstance28.Instantiate;
Transform26.FdChildren.Add(ProtoInstance28Inst);
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
if ProtoInstance30.Field('xtranslation') <> nil then (ProtoInstance30.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance30.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance30Inst := ProtoInstance30.Instantiate;
Transform26.FdChildren.Add(ProtoInstance30Inst);
Transform26.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoDeclare17.Node.FdChildren.Add(Transform26);
X3D0.AddPrototype(ProtoDeclare17);
ProtoDeclare32 := CreateEmptyPrototype('nine');
ProtoDeclare32.X3DName := 'nine';
FieldVal34 := TSFVec3f.CreateUndefined(nil, True, 'ztranslation');
FieldDecl34 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitrubikPlyPart2;
begin
FieldDecl34.FieldOrEvent := FieldVal34;
FieldVal34.ParentInterfaceDeclaration := FieldDecl34;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl34);
FieldVal35 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl35 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl35.FieldOrEvent := FieldVal35;
FieldVal35.ParentInterfaceDeclaration := FieldDecl35;
ProtoDeclare32.InterfaceDeclarations.Add(FieldDecl35);
Shape36 := TShapeNode.Create;
Shape36.X3DName := '_3';
Appearance37 := TAppearanceNode.Create;
Material38 := TMaterialNode.Create;
Material38.DiffuseColor := Vector3(1, 1, 1);
Appearance37.Material := Material38;
Shape36.Appearance := Appearance37;
Sphere39 := TSphereNode.Create;
Shape36.Geometry := Sphere39;
FieldVal35.Add(Shape36);
Transform41 := TTransformNode.Create;
ProtoInstance42 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance42.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance42Inst := ProtoInstance42.Instantiate;
Transform41.FdChildren.Add(ProtoInstance42Inst);
ProtoInstance43 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
if ProtoInstance43.Field('ytranslation') <> nil then (ProtoInstance43.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 2, 0);
ProtoInstance43.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance43Inst := ProtoInstance43.Instantiate;
Transform41.FdChildren.Add(ProtoInstance43Inst);
ProtoInstance45 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
if ProtoInstance45.Field('ytranslation') <> nil then (ProtoInstance45.Field('ytranslation') as TSFVec3f).Value := Vector3(0, -2, 0);
ProtoInstance45.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance45Inst := ProtoInstance45.Instantiate;
Transform41.FdChildren.Add(ProtoInstance45Inst);
Transform41.FieldOrEvent('translation', True).IsClauseNamesAdd('ztranslation');
ProtoDeclare32.Node.FdChildren.Add(Transform41);
X3D0.AddPrototype(ProtoDeclare32);
ProtoDeclare47 := CreateEmptyPrototype('twentyseven');
ProtoDeclare47.X3DName := 'twentyseven';
FieldVal49 := TSFVec3f.CreateUndefined(nil, True, 'ttranslation');
FieldDecl49 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitrubikPlyPart3;
begin
FieldDecl49.FieldOrEvent := FieldVal49;
FieldVal49.ParentInterfaceDeclaration := FieldDecl49;
ProtoDeclare47.InterfaceDeclarations.Add(FieldDecl49);
FieldVal50 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl50 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl50.FieldOrEvent := FieldVal50;
FieldVal50.ParentInterfaceDeclaration := FieldDecl50;
ProtoDeclare47.InterfaceDeclarations.Add(FieldDecl50);
Shape51 := TShapeNode.Create;
Shape51.X3DName := '_4';
Appearance52 := TAppearanceNode.Create;
Material53 := TMaterialNode.Create;
Material53.DiffuseColor := Vector3(1, 1, 1);
Appearance52.Material := Material53;
Shape51.Appearance := Appearance52;
Sphere54 := TSphereNode.Create;
Shape51.Geometry := Sphere54;
FieldVal50.Add(Shape51);
Transform56 := TTransformNode.Create;
ProtoInstance57 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare32);
ProtoInstance57.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance57Inst := ProtoInstance57.Instantiate;
Transform56.FdChildren.Add(ProtoInstance57Inst);
ProtoInstance58 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare32);
if ProtoInstance58.Field('ztranslation') <> nil then (ProtoInstance58.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 2);
ProtoInstance58.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance58Inst := ProtoInstance58.Instantiate;
Transform56.FdChildren.Add(ProtoInstance58Inst);
ProtoInstance60 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare32);
if ProtoInstance60.Field('ztranslation') <> nil then (ProtoInstance60.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, -2);
ProtoInstance60.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance60Inst := ProtoInstance60.Instantiate;
Transform56.FdChildren.Add(ProtoInstance60Inst);
Transform56.FieldOrEvent('translation', True).IsClauseNamesAdd('ttranslation');
ProtoDeclare47.Node.FdChildren.Add(Transform56);
X3D0.AddPrototype(ProtoDeclare47);
NavigationInfo62 := TNavigationInfoNode.Create;
NavigationInfo62.SetType(['ANY', 'EXAMINE', 'WALK', 'FLY', 'LOOKAT']);
Group6.FdChildren.Add(NavigationInfo62);
Viewpoint63 := TViewpointNode.Create;
end;

procedure InitrubikPlyPart4;
begin
Viewpoint63.Description := 'Rubiks Cube on Fire';
Viewpoint63.Position := Vector3(0, 0, 12);
Group6.FdChildren.Add(Viewpoint63);
ProtoInstance64 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare47);
Group66 := TGroupNode.Create;
Group66.X3DName := '_5';
Shape67 := TShapeNode.Create;
IndexedFaceSet68 := TIndexedFaceSetNode.Create;
IndexedFaceSet68.Convex := False;
IndexedFaceSet68.SetColorIndex([0, 1, 2, -1, 0, 2, 3, -1, 7, 6, 5, 4, -1, 0, 4, 5, 1, -1, 1, 5, 6, 2, -1, 2, 6, 7, 3, -1, 3, 7, 4, 0]);
IndexedFaceSet68.SetCoordIndex([0, 1, 2, -1, 0, 2, 3, -1, 7, 6, 5, 4, -1, 0, 4, 5, 1, -1, 1, 5, 6, 2, -1, 2, 6, 7, 3, -1, 3, 7, 4, 0, -1]);
Color69 := TColorNode.Create;
Color69.SetColor([Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1)]);
IndexedFaceSet68.Color := Color69;
Coordinate70 := TCoordinateNode.Create;
Coordinate70.SetPoint([Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)]);
IndexedFaceSet68.Coord := Coordinate70;
Shape67.Geometry := IndexedFaceSet68;
Group66.FdChildren.Add(Shape67);
Shape71 := TShapeNode.Create;
IndexedLineSet72 := TIndexedLineSetNode.Create;
IndexedLineSet72.SetCoordIndex([0, 1, -1, 1, 2, -1, 2, 3, -1, 3, 0, -1, 2, 0, -1]);
Color73 := TColorNode.Create;
Color73.SetColor([Vector3(1, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 1), Vector3(0, 0, 0)]);
IndexedLineSet72.Color := Color73;
Coordinate74 := TCoordinateNode.Create;
Coordinate74.SetPoint([Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)]);
IndexedLineSet72.Coord := Coordinate74;
AddLinePickGeometry(Group66, IndexedLineSet72);
Shape71.Geometry := IndexedLineSet72;
Group66.FdChildren.Add(Shape71);
if ProtoInstance64.Field('myShape') <> nil then (ProtoInstance64.Field('myShape') as TMFNode).Clear;
if ProtoInstance64.Field('myShape') <> nil then (ProtoInstance64.Field('myShape') as TMFNode).Add(Group66);
ProtoInstance64Inst := ProtoInstance64.Instantiate;
Group6.FdChildren.Add(ProtoInstance64Inst);
X3D0.AddChildren([Group6]);
end;

function CreaterubikPly: TX3DRootNode;
begin
  InitrubikPlyPart0;
  InitrubikPlyPart1;
  InitrubikPlyPart2;
  InitrubikPlyPart3;
  InitrubikPlyPart4;
  Result := X3D0;
end;

begin
end.
