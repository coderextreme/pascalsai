unit rubikPly;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreaterubikPly: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, Math, CastleLog;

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
  Group7: TGroupNode;
  NavigationInfo8: TNavigationInfoNode;
  Viewpoint9: TViewpointNode;
  ProtoDeclare10: TX3DPrototype;
  FieldDecl12: TX3DInterfaceDeclaration;
  FieldVal12: TSFVec3f;
  FieldDecl13: TX3DInterfaceDeclaration;
  FieldVal13: TMFNode;
  Shape14: TShapeNode;
  Sphere15: TSphereNode;
  Appearance16: TAppearanceNode;
  Material17: TMaterialNode;
  Transform19: TTransformNode;
  ProtoDeclare20: TX3DPrototype;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFVec3f;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TMFNode;
  Shape24: TShapeNode;
  Sphere25: TSphereNode;
  Appearance26: TAppearanceNode;
  Material27: TMaterialNode;
  Transform29: TTransformNode;
  ProtoInstance30: TX3DPrototypeNode;
  ProtoInstance30Inst: TX3DNode;
  ProtoInstance32: TX3DPrototypeNode;
  ProtoInstance32Inst: TX3DNode;
  ProtoInstance34: TX3DPrototypeNode;
  ProtoInstance34Inst: TX3DNode;
  ProtoDeclare36: TX3DPrototype;
  FieldDecl38: TX3DInterfaceDeclaration;
  FieldVal38: TSFVec3f;
  FieldDecl39: TX3DInterfaceDeclaration;
  FieldVal39: TMFNode;
  Shape40: TShapeNode;
  Sphere41: TSphereNode;
  Appearance42: TAppearanceNode;
  Material43: TMaterialNode;
  Transform45: TTransformNode;
  ProtoInstance46: TX3DPrototypeNode;
  ProtoInstance46Inst: TX3DNode;
  ProtoInstance48: TX3DPrototypeNode;
  ProtoInstance48Inst: TX3DNode;
  ProtoInstance50: TX3DPrototypeNode;
  ProtoInstance50Inst: TX3DNode;
  ProtoDeclare52: TX3DPrototype;
  FieldDecl54: TX3DInterfaceDeclaration;
  FieldVal54: TSFVec3f;
  FieldDecl55: TX3DInterfaceDeclaration;
  FieldVal55: TMFNode;
  Shape56: TShapeNode;
  Sphere57: TSphereNode;
  Appearance58: TAppearanceNode;
  Material59: TMaterialNode;
  Transform61: TTransformNode;
  ProtoInstance62: TX3DPrototypeNode;
  ProtoInstance62Inst: TX3DNode;
  ProtoInstance64: TX3DPrototypeNode;
  ProtoInstance64Inst: TX3DNode;
  ProtoInstance66: TX3DPrototypeNode;
  ProtoInstance66Inst: TX3DNode;
  ProtoInstance68: TX3DPrototypeNode;
  Group71: TGroupNode;
  Shape72: TShapeNode;
  IndexedFaceSet73: TIndexedFaceSetNode;
  Coordinate74: TCoordinateNode;
  Color75: TColorNode;
  Shape76: TShapeNode;
  IndexedLineSet77: TIndexedLineSetNode;
  Coordinate78: TCoordinateNode;
  Color79: TColorNode;
  ProtoInstance68Inst: TX3DNode;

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
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'rubikFurnace.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/rubikFurnace.x3d';
X3D0.Meta['description'] := 'a green rubik cube';
Group7 := TGroupNode.Create;
NavigationInfo8 := TNavigationInfoNode.Create;
NavigationInfo8.SetType(['ANY', 'EXAMINE', 'WALK', 'FLY', 'LOOKAT']);
Group7.FdChildren.Add(NavigationInfo8);
Viewpoint9 := TViewpointNode.Create;
Viewpoint9.Description := 'Rubiks Cube on Fire';
Viewpoint9.Position := Vector3(0, 0, 12);
Group7.FdChildren.Add(Viewpoint9);
ProtoDeclare10 := CreateEmptyPrototype('anyShape');
ProtoDeclare10.X3DName := 'anyShape';
FieldVal12 := TSFVec3f.Create(nil, True, 'xtranslation', Vector3(0, 0, 0));
FieldDecl12 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl12.FieldOrEvent := FieldVal12;
FieldVal12.ParentInterfaceDeclaration := FieldDecl12;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl12);
FieldVal13 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl13 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl13.FieldOrEvent := FieldVal13;
FieldVal13.ParentInterfaceDeclaration := FieldDecl13;
ProtoDeclare10.InterfaceDeclarations.Add(FieldDecl13);
Shape14 := TShapeNode.Create;
Sphere15 := TSphereNode.Create;
Shape14.Geometry := Sphere15;
Appearance16 := TAppearanceNode.Create;
Material17 := TMaterialNode.Create;
Material17.DiffuseColor := Vector3(1, 1, 1);
Appearance16.Material := Material17;
Shape14.Appearance := Appearance16;
FieldVal13.Add(Shape14);
Transform19 := TTransformNode.Create;
Transform19.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
end;

procedure InitrubikPlyPart1;
begin
Transform19.FieldOrEvent('children', True).IsClauseNamesAdd('myShape');
ProtoDeclare10.Node.FdChildren.Add(Transform19);
X3D0.AddPrototype(ProtoDeclare10);
ProtoDeclare20 := CreateEmptyPrototype('three');
ProtoDeclare20.X3DName := 'three';
FieldVal22 := TSFVec3f.Create(nil, True, 'ytranslation', Vector3(0, 0, 0));
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare20.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare20.InterfaceDeclarations.Add(FieldDecl23);
Shape24 := TShapeNode.Create;
Sphere25 := TSphereNode.Create;
Shape24.Geometry := Sphere25;
Appearance26 := TAppearanceNode.Create;
Material27 := TMaterialNode.Create;
Material27.DiffuseColor := Vector3(1, 1, 1);
Appearance26.Material := Material27;
Shape24.Appearance := Appearance26;
FieldVal23.Add(Shape24);
Transform29 := TTransformNode.Create;
Transform29.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoInstance30 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance30 <> nil) and (ProtoInstance30.Field('xtranslation') <> nil) then (ProtoInstance30.Field('xtranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance30.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance30Inst := nil;
if ProtoInstance30 <> nil then
  try
    ProtoInstance30Inst := ProtoInstance30.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance30);
      ProtoInstance30Inst := nil;
    end;
  end;
if ProtoInstance30Inst <> nil then Transform29.FdChildren.Add(ProtoInstance30Inst);
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance32 <> nil) and (ProtoInstance32.Field('xtranslation') <> nil) then (ProtoInstance32.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance32.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance32Inst := nil;
if ProtoInstance32 <> nil then
  try
    ProtoInstance32Inst := ProtoInstance32.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance32);
      ProtoInstance32Inst := nil;
    end;
  end;
if ProtoInstance32Inst <> nil then Transform29.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance34 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare10);
if (ProtoInstance34 <> nil) and (ProtoInstance34.Field('xtranslation') <> nil) then (ProtoInstance34.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance34.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance34Inst := nil;
if ProtoInstance34 <> nil then
  try
    ProtoInstance34Inst := ProtoInstance34.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance34);
      ProtoInstance34Inst := nil;
    end;
  end;
end;

procedure InitrubikPlyPart2;
begin
if ProtoInstance34Inst <> nil then Transform29.FdChildren.Add(ProtoInstance34Inst);
ProtoDeclare20.Node.FdChildren.Add(Transform29);
X3D0.AddPrototype(ProtoDeclare20);
ProtoDeclare36 := CreateEmptyPrototype('nine');
ProtoDeclare36.X3DName := 'nine';
FieldVal38 := TSFVec3f.Create(nil, True, 'ztranslation', Vector3(0, 0, 0));
FieldDecl38 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl38.FieldOrEvent := FieldVal38;
FieldVal38.ParentInterfaceDeclaration := FieldDecl38;
ProtoDeclare36.InterfaceDeclarations.Add(FieldDecl38);
FieldVal39 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl39 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl39.FieldOrEvent := FieldVal39;
FieldVal39.ParentInterfaceDeclaration := FieldDecl39;
ProtoDeclare36.InterfaceDeclarations.Add(FieldDecl39);
Shape40 := TShapeNode.Create;
Sphere41 := TSphereNode.Create;
Shape40.Geometry := Sphere41;
Appearance42 := TAppearanceNode.Create;
Material43 := TMaterialNode.Create;
Material43.DiffuseColor := Vector3(1, 1, 1);
Appearance42.Material := Material43;
Shape40.Appearance := Appearance42;
FieldVal39.Add(Shape40);
Transform45 := TTransformNode.Create;
Transform45.FieldOrEvent('translation', True).IsClauseNamesAdd('ztranslation');
ProtoInstance46 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
if (ProtoInstance46 <> nil) and (ProtoInstance46.Field('ytranslation') <> nil) then (ProtoInstance46.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance46.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance46Inst := nil;
if ProtoInstance46 <> nil then
  try
    ProtoInstance46Inst := ProtoInstance46.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance46);
      ProtoInstance46Inst := nil;
    end;
  end;
if ProtoInstance46Inst <> nil then Transform45.FdChildren.Add(ProtoInstance46Inst);
ProtoInstance48 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
if (ProtoInstance48 <> nil) and (ProtoInstance48.Field('ytranslation') <> nil) then (ProtoInstance48.Field('ytranslation') as TSFVec3f).Value := Vector3(0, 2, 0);
ProtoInstance48.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance48Inst := nil;
if ProtoInstance48 <> nil then
  try
    ProtoInstance48Inst := ProtoInstance48.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance48);
      ProtoInstance48Inst := nil;
    end;
  end;
if ProtoInstance48Inst <> nil then Transform45.FdChildren.Add(ProtoInstance48Inst);
ProtoInstance50 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare20);
if (ProtoInstance50 <> nil) and (ProtoInstance50.Field('ytranslation') <> nil) then (ProtoInstance50.Field('ytranslation') as TSFVec3f).Value := Vector3(0, -2, 0);
ProtoInstance50.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance50Inst := nil;
if ProtoInstance50 <> nil then
  try
    ProtoInstance50Inst := ProtoInstance50.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance50);
      ProtoInstance50Inst := nil;
    end;
  end;
end;

procedure InitrubikPlyPart3;
begin
if ProtoInstance50Inst <> nil then Transform45.FdChildren.Add(ProtoInstance50Inst);
ProtoDeclare36.Node.FdChildren.Add(Transform45);
X3D0.AddPrototype(ProtoDeclare36);
ProtoDeclare52 := CreateEmptyPrototype('twentyseven');
ProtoDeclare52.X3DName := 'twentyseven';
FieldVal54 := TSFVec3f.Create(nil, True, 'ttranslation', Vector3(0, 0, 0));
FieldDecl54 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl54.FieldOrEvent := FieldVal54;
FieldVal54.ParentInterfaceDeclaration := FieldDecl54;
ProtoDeclare52.InterfaceDeclarations.Add(FieldDecl54);
FieldVal55 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl55 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl55.FieldOrEvent := FieldVal55;
FieldVal55.ParentInterfaceDeclaration := FieldDecl55;
ProtoDeclare52.InterfaceDeclarations.Add(FieldDecl55);
Shape56 := TShapeNode.Create;
Sphere57 := TSphereNode.Create;
Shape56.Geometry := Sphere57;
Appearance58 := TAppearanceNode.Create;
Material59 := TMaterialNode.Create;
Material59.DiffuseColor := Vector3(1, 1, 1);
Appearance58.Material := Material59;
Shape56.Appearance := Appearance58;
FieldVal55.Add(Shape56);
Transform61 := TTransformNode.Create;
Transform61.FieldOrEvent('translation', True).IsClauseNamesAdd('ttranslation');
ProtoInstance62 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare36);
if (ProtoInstance62 <> nil) and (ProtoInstance62.Field('ztranslation') <> nil) then (ProtoInstance62.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
ProtoInstance62.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance62Inst := nil;
if ProtoInstance62 <> nil then
  try
    ProtoInstance62Inst := ProtoInstance62.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance62);
      ProtoInstance62Inst := nil;
    end;
  end;
if ProtoInstance62Inst <> nil then Transform61.FdChildren.Add(ProtoInstance62Inst);
ProtoInstance64 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare36);
if (ProtoInstance64 <> nil) and (ProtoInstance64.Field('ztranslation') <> nil) then (ProtoInstance64.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, 2);
ProtoInstance64.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance64Inst := nil;
if ProtoInstance64 <> nil then
  try
    ProtoInstance64Inst := ProtoInstance64.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance64);
      ProtoInstance64Inst := nil;
    end;
  end;
if ProtoInstance64Inst <> nil then Transform61.FdChildren.Add(ProtoInstance64Inst);
ProtoInstance66 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare36);
if (ProtoInstance66 <> nil) and (ProtoInstance66.Field('ztranslation') <> nil) then (ProtoInstance66.Field('ztranslation') as TSFVec3f).Value := Vector3(0, 0, -2);
ProtoInstance66.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance66Inst := nil;
if ProtoInstance66 <> nil then
  try
    ProtoInstance66Inst := ProtoInstance66.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance66);
      ProtoInstance66Inst := nil;
    end;
  end;
end;

procedure InitrubikPlyPart4;
begin
if ProtoInstance66Inst <> nil then Transform61.FdChildren.Add(ProtoInstance66Inst);
ProtoDeclare52.Node.FdChildren.Add(Transform61);
X3D0.AddPrototype(ProtoDeclare52);
ProtoInstance68 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare52);
if (ProtoInstance68 <> nil) and (ProtoInstance68.Field('ttranslation') <> nil) then (ProtoInstance68.Field('ttranslation') as TSFVec3f).Value := Vector3(0, 0, 0);
Group71 := TGroupNode.Create;
Shape72 := TShapeNode.Create;
IndexedFaceSet73 := TIndexedFaceSetNode.Create;
IndexedFaceSet73.Convex := False;
IndexedFaceSet73.SetCoordIndex([0, 1, 2, -1, 0, 2, 3, -1, 7, 6, 5, 4, -1, 0, 4, 5, 1, -1, 1, 5, 6, 2, -1, 2, 6, 7, 3, -1, 3, 7, 4, 0]);
IndexedFaceSet73.SetColorIndex([0, 1, 2, -1, 0, 2, 3, -1, 7, 6, 5, 4, -1, 0, 4, 5, 1, -1, 1, 5, 6, 2, -1, 2, 6, 7, 3, -1, 3, 7, 4, 0]);
Coordinate74 := TCoordinateNode.Create;
Coordinate74.SetPoint([Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)]);
IndexedFaceSet73.Coord := Coordinate74;
Color75 := TColorNode.Create;
Color75.SetColor([Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1)]);
IndexedFaceSet73.Color := Color75;
Shape72.Geometry := IndexedFaceSet73;
Group71.FdChildren.Add(Shape72);
Shape76 := TShapeNode.Create;
IndexedLineSet77 := TIndexedLineSetNode.Create;
IndexedLineSet77.SetCoordIndex([0, 1, -1, 1, 2, -1, 2, 3, -1, 3, 0, -1, 2, 0, -1]);
Coordinate78 := TCoordinateNode.Create;
Coordinate78.SetPoint([Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)]);
IndexedLineSet77.Coord := Coordinate78;
Color79 := TColorNode.Create;
Color79.SetColor([Vector3(1, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 1), Vector3(0, 0, 0)]);
IndexedLineSet77.Color := Color79;
AddLinePickGeometry(Group71, IndexedLineSet77);
Shape76.Geometry := IndexedLineSet77;
Group71.FdChildren.Add(Shape76);
if (ProtoInstance68 <> nil) and (ProtoInstance68.Field('myShape') <> nil) then (ProtoInstance68.Field('myShape') as TMFNode).Clear;
if (ProtoInstance68 <> nil) and (ProtoInstance68.Field('myShape') <> nil) then (ProtoInstance68.Field('myShape') as TMFNode).Add(Group71);
ProtoInstance68Inst := nil;
if ProtoInstance68 <> nil then
  try
    ProtoInstance68Inst := ProtoInstance68.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance68);
      ProtoInstance68Inst := nil;
    end;
  end;
if ProtoInstance68Inst <> nil then Group7.FdChildren.Add(ProtoInstance68Inst);
X3D0.AddChildren([Group7]);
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
