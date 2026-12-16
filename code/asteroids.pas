unit asteroids;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createasteroids: TX3DRootNode;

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
  ProtoInstance14: TX3DPrototypeNode;
  ProtoInstance14Inst: TX3DNode;

procedure InitasteroidsPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'asteroids.x3d';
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
ProtoInstance14 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare7);
ProtoInstance14Inst := ProtoInstance14.Instantiate;
Group6.FdChildren.Add(ProtoInstance14Inst);
X3D0.AddChildren([Group6]);
end;

function Createasteroids: TX3DRootNode;
begin
  InitasteroidsPart0;
  Result := X3D0;
end;

begin
end.
