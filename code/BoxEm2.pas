unit BoxEm2;

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateBoxEm2: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors;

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
  Group9: TGroupNode;
  NavigationInfo10: TNavigationInfoNode;
  Viewpoint11: TViewpointNode;
  ProtoDeclare12: TX3DPrototype;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TSFVec3f;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TMFNode;
  Shape16: TShapeNode;
  Sphere17: TSphereNode;
  Appearance18: TAppearanceNode;
  Material19: TMaterialNode;
  Transform21: TTransformNode;
  ProtoDeclare22: TX3DPrototype;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFVec3f;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TMFNode;
  Shape26: TShapeNode;
  Cylinder27: TCylinderNode;
  Appearance28: TAppearanceNode;
  Material29: TMaterialNode;
  Transform31: TTransformNode;
  ProtoInstance32: TX3DPrototypeNode;
  ProtoInstance32Inst: TX3DNode;
  ProtoInstance33: TX3DPrototypeNode;
  ProtoInstance33Inst: TX3DNode;
  ProtoInstance35: TX3DPrototypeNode;
  ProtoInstance35Inst: TX3DNode;
  ProtoInstance37: TX3DPrototypeNode;
  Shape39: TShapeNode;
  Box40: TBoxNode;
  Appearance41: TAppearanceNode;
  Material42: TMaterialNode;
  ProtoInstance37Inst: TX3DNode;
  Transform43: TTransformNode;

procedure InitBoxEm2Part0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'BoxEm2.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['modified'] := 'Dec 7 2026';
X3D0.Meta['generator'] := 'manual';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/BoxEm2.x3d';
X3D0.Meta['description'] := '4 green boxes in space, one centered over the other 3';
X3D0.Meta['reference'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/rubik.x3d';
Group9 := TGroupNode.Create;
NavigationInfo10 := TNavigationInfoNode.Create;
NavigationInfo10.SetType(['EXAMINE']);
Group9.FdChildren.Add(NavigationInfo10);
Viewpoint11 := TViewpointNode.Create;
Viewpoint11.Description := 'Cubes on Ice';
Viewpoint11.Position := Vector3(0, 0, 12);
Group9.FdChildren.Add(Viewpoint11);
ProtoDeclare12 := CreateEmptyPrototype('anyShape');
ProtoDeclare12.X3DName := 'anyShape';
FieldVal14 := TSFVec3f.Create(nil, True, 'xtranslation', Vector3(0, 0, 0));
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl14);
FieldVal15 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl15);
Shape16 := TShapeNode.Create;
Sphere17 := TSphereNode.Create;
Shape16.Geometry := Sphere17;
Appearance18 := TAppearanceNode.Create;
Material19 := TMaterialNode.Create;
Material19.DiffuseColor := Vector3(1, 1, 1);
Appearance18.Material := Material19;
Shape16.Appearance := Appearance18;
FieldVal15.Add(Shape16);
end;

procedure InitBoxEm2Part1;
begin
Transform21 := TTransformNode.Create;
Transform21.FieldOrEvent('translation', True).IsClauseNamesAdd('xtranslation');
Transform21.FieldOrEvent('children', True).IsClauseNamesAdd('myShape');
ProtoDeclare12.Node.FdChildren.Add(Transform21);
X3D0.AddPrototype(ProtoDeclare12);
ProtoDeclare22 := CreateEmptyPrototype('three');
ProtoDeclare22.X3DName := 'three';
FieldVal24 := TSFVec3f.Create(nil, True, 'ytranslation', Vector3(0, 0, 0));
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare22.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare22.InterfaceDeclarations.Add(FieldDecl25);
Shape26 := TShapeNode.Create;
Cylinder27 := TCylinderNode.Create;
Shape26.Geometry := Cylinder27;
Appearance28 := TAppearanceNode.Create;
Material29 := TMaterialNode.Create;
Material29.DiffuseColor := Vector3(1, 1, 1);
Appearance28.Material := Material29;
Shape26.Appearance := Appearance28;
FieldVal25.Add(Shape26);
Transform31 := TTransformNode.Create;
Transform31.FieldOrEvent('translation', True).IsClauseNamesAdd('ytranslation');
ProtoInstance32 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance32.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance32Inst := ProtoInstance32.Instantiate;
Transform31.FdChildren.Add(ProtoInstance32Inst);
ProtoInstance33 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
if ProtoInstance33.Field('xtranslation') <> nil then (ProtoInstance33.Field('xtranslation') as TSFVec3f).Value := Vector3(2, 0, 0);
ProtoInstance33.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
ProtoInstance33Inst := ProtoInstance33.Instantiate;
Transform31.FdChildren.Add(ProtoInstance33Inst);
ProtoInstance35 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
if ProtoInstance35.Field('xtranslation') <> nil then (ProtoInstance35.Field('xtranslation') as TSFVec3f).Value := Vector3(-2, 0, 0);
ProtoInstance35.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
end;

procedure InitBoxEm2Part2;
begin
ProtoInstance35Inst := ProtoInstance35.Instantiate;
Transform31.FdChildren.Add(ProtoInstance35Inst);
ProtoDeclare22.Node.FdChildren.Add(Transform31);
X3D0.AddPrototype(ProtoDeclare22);
ProtoInstance37 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare22);
ProtoInstance37.X3DName := 'threepi';
Shape39 := TShapeNode.Create;
Shape39.X3DName := 'box';
Box40 := TBoxNode.Create;
Box40.Size := Vector3(1, 1, 1);
Shape39.Geometry := Box40;
Appearance41 := TAppearanceNode.Create;
Material42 := TMaterialNode.Create;
Material42.DiffuseColor := Vector3(0, 1, 0);
Appearance41.Material := Material42;
Shape39.Appearance := Appearance41;
if ProtoInstance37.Field('myShape') <> nil then (ProtoInstance37.Field('myShape') as TMFNode).Clear;
if ProtoInstance37.Field('myShape') <> nil then (ProtoInstance37.Field('myShape') as TMFNode).Add(Shape39);
ProtoInstance37Inst := ProtoInstance37.Instantiate;
Group9.FdChildren.Add(ProtoInstance37Inst);
Transform43 := TTransformNode.Create;
Transform43.Translation := Vector3(0, 2, 0);
Transform43.FdChildren.Add(Shape39);
Group9.FdChildren.Add(Transform43);
X3D0.AddChildren([Group9]);
end;

function CreateBoxEm2: TX3DRootNode;
begin
  InitBoxEm2Part0;
  InitBoxEm2Part1;
  InitBoxEm2Part2;
  Result := X3D0;
end;

begin
end.
