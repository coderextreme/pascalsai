unit asmallbox;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createasmallbox: TX3DRootNode;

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
  Group6: TGroupNode;
  ProtoDeclare7: TX3DPrototype;
  FieldDecl9: TX3DInterfaceDeclaration;
  FieldVal9: TMFNode;
  Shape10: TShapeNode;
  Sphere11: TSphereNode;
  Transform13: TTransformNode;
  ProtoDeclare14: TX3DPrototype;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TMFNode;
  Shape17: TShapeNode;
  Cylinder18: TCylinderNode;
  Transform20: TTransformNode;
  ProtoInstance21: TX3DPrototypeNode;
  ProtoInstance21Inst: TX3DNode;
  ProtoInstance22: TX3DPrototypeNode;
  Shape24: TShapeNode;
  Box25: TBoxNode;
  ProtoInstance22Inst: TX3DNode;

procedure InitasmallboxPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'asmallbox.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'manual';
Group6 := TGroupNode.Create;
ProtoDeclare7 := CreateEmptyPrototype('anyShape');
ProtoDeclare7.X3DName := 'anyShape';
FieldVal9 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl9 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl9.FieldOrEvent := FieldVal9;
FieldVal9.ParentInterfaceDeclaration := FieldDecl9;
ProtoDeclare7.InterfaceDeclarations.Add(FieldDecl9);
Shape10 := TShapeNode.Create;
Shape10.X3DName := '_1';
Sphere11 := TSphereNode.Create;
Shape10.Geometry := Sphere11;
FieldVal9.Add(Shape10);
Transform13 := TTransformNode.Create;
Transform13.FieldOrEvent('children', True).IsClauseNamesAdd('myShape');
ProtoDeclare7.Node.FdChildren.Add(Transform13);
X3D0.AddPrototype(ProtoDeclare7);
ProtoDeclare14 := CreateEmptyPrototype('one');
ProtoDeclare14.X3DName := 'one';
FieldVal16 := TMFNode.CreateUndefined(nil, True, 'myShape');
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl16);
Shape17 := TShapeNode.Create;
Shape17.X3DName := '_2';
Cylinder18 := TCylinderNode.Create;
Shape17.Geometry := Cylinder18;
FieldVal16.Add(Shape17);
Transform20 := TTransformNode.Create;
ProtoInstance21 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance21.FieldOrEvent('myShape', True).IsClauseNamesAdd('myShape');
end;

procedure InitasmallboxPart1;
begin
ProtoInstance21Inst := ProtoInstance21.Instantiate;
Transform20.FdChildren.Add(ProtoInstance21Inst);
ProtoDeclare14.Node.FdChildren.Add(Transform20);
X3D0.AddPrototype(ProtoDeclare14);
ProtoInstance22 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
Shape24 := TShapeNode.Create;
Shape24.X3DName := '_3';
Box25 := TBoxNode.Create;
Shape24.Geometry := Box25;
if ProtoInstance22.Field('myShape') <> nil then (ProtoInstance22.Field('myShape') as TMFNode).Clear;
if ProtoInstance22.Field('myShape') <> nil then (ProtoInstance22.Field('myShape') as TMFNode).Add(Shape24);
ProtoInstance22Inst := ProtoInstance22.Instantiate;
Group6.FdChildren.Add(ProtoInstance22Inst);
X3D0.AddChildren([Group6]);
end;

function Createasmallbox: TX3DRootNode;
begin
  InitasmallboxPart0;
  InitasmallboxPart1;
  Result := X3D0;
end;

begin
end.
