unit ArchPrototype;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateArchPrototype: TX3DRootNode;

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
  Group11: TGroupNode;
  ProtoDeclare12: TX3DPrototype;
  FieldDecl14: TX3DInterfaceDeclaration;
  FieldVal14: TSFColor;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TSFColor;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TSFFloat;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TSFFloat;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFFloat;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFFloat;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFFloat;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFFloat;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFBool;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFFloat;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFBool;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFBool;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFBool;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TSFBool;
  Transform29: TTransformNode;
  Shape30: TShapeNode;
  Appearance31: TAppearanceNode;
  Material32: TMaterialNode;
  IndexedFaceSet33: TIndexedFaceSetNode;
  Coordinate34: TCoordinateNode;
  Script35: TScriptNode;
  FieldVal36: TSFFloat;
  FieldVal37: TSFFloat;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  FieldVal41: TSFFloat;
  FieldVal42: TSFBool;
  FieldVal43: TSFFloat;
  FieldVal44: TSFBool;
  FieldVal45: TSFBool;
  FieldVal46: TSFBool;
  FieldVal47: TSFBool;
  FieldVal48: TX3DEvent;
  FieldVal49: TX3DEvent;
  FieldVal50: TX3DEvent;
  ProtoInstance54: TX3DPrototypeNode;
  ProtoInstance54Inst: TX3DNode;
  Inline63: TInlineNode;

procedure InitArchPrototypePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ArchPrototype.x3d';
X3D0.Meta['description'] := 'Create an arch. Can modify general parameters: clearSpanWidth, riseHeight, depth, topAbutmentHeight, pierWidth, pierHeight. See the reference file ArchModelingDiagrams.pdf to find further information. See also ArchPrototypeScript_more_readable.js.';
X3D0.Meta['description'] := 'Possibility to create shapes related to arch: ArchHalf; IntradosOnly; ArchFilled; ArchHalfFilled; Lintel. See the reference file ArchModelingDiagrams.pdf to find further information.';
X3D0.Meta['creator'] := 'Michele Foti, Don Brutzman';
X3D0.Meta['created'] := '15 December 2014';
X3D0.Meta['modified'] := 'Sat, 12 Dec 2026 17:53:27 GMT';
X3D0.Meta['reference'] := 'ArchModelingDiagrams.pdf';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Arch';
X3D0.Meta['identifier'] := 'http://X3dGraphics.com/examples/X3dForAdvancedModeling/Buildings/ArchPrototype.x3d';
Group11 := TGroupNode.Create;
ProtoDeclare12 := CreateEmptyPrototype('ArchPrototype');
ProtoDeclare12.X3DName := 'ArchPrototype';
FieldVal14 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(0.2, 0.8, 0.8));
FieldDecl14 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl14.FieldOrEvent := FieldVal14;
FieldVal14.ParentInterfaceDeclaration := FieldDecl14;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl14);
FieldVal15 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.2, 0.8, 0.8));
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl15);
FieldVal16 := TSFFloat.Create(nil, False, 'clearSpanWidth', 4);
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl16);
FieldVal17 := TSFFloat.Create(nil, False, 'riseHeight', 2);
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFFloat.Create(nil, False, 'depth', 3);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
end;

procedure InitArchPrototypePart1;
begin
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFFloat.Create(nil, False, 'topAbutmentHeight', 0.5);
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFFloat.Create(nil, False, 'pierWidth', 0.5);
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.Create(nil, False, 'pierHeight', 1);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFBool.CreateUndefined(nil, False, 'archHalf');
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFFloat.CreateUndefined(nil, False, 'archHalfExtensionWidth');
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFBool.CreateUndefined(nil, False, 'onlyIntrados');
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFBool.CreateUndefined(nil, False, 'archFilled');
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFBool.CreateUndefined(nil, False, 'archHalfFilled');
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
end;

procedure InitArchPrototypePart2;
begin
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFBool.CreateUndefined(nil, False, 'lintel');
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare12.InterfaceDeclarations.Add(FieldDecl27);
Transform29 := TTransformNode.Create;
Transform29.X3DName := 'ArchTransform';
Shape30 := TShapeNode.Create;
Shape30.X3DName := 'Arch';
Appearance31 := TAppearanceNode.Create;
Material32 := TMaterialNode.Create;
Material32.X3DName := 'MaterialNode';
Material32.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material32.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Appearance31.Material := Material32;
Shape30.Appearance := Appearance31;
IndexedFaceSet33 := TIndexedFaceSetNode.Create;
IndexedFaceSet33.X3DName := 'ArchIndex';
IndexedFaceSet33.Solid := False;
IndexedFaceSet33.Convex := False;
Coordinate34 := TCoordinateNode.Create;
Coordinate34.X3DName := 'ArchChord';
IndexedFaceSet33.Coord := Coordinate34;
Shape30.Geometry := IndexedFaceSet33;
Transform29.FdChildren.Add(Shape30);
ProtoDeclare12.Node.FdChildren.Add(Transform29);
Script35 := TScriptNode.Create;
Script35.X3DName := 'ArchPrototypeScript';
Script35.SetUrl(['../node/ArchPrototypeScript.js']);
FieldVal36 := TSFFloat.CreateUndefined(Script35, False, 'clearSpanWidth');
Script35.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.CreateUndefined(Script35, False, 'riseHeight');
Script35.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.CreateUndefined(Script35, False, 'depth');
Script35.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.CreateUndefined(Script35, False, 'topAbutmentHeight');
Script35.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.CreateUndefined(Script35, False, 'pierWidth');
Script35.AddCustomFieldOrEvent(FieldVal40);
end;

procedure InitArchPrototypePart3;
begin
FieldVal41 := TSFFloat.CreateUndefined(Script35, False, 'pierHeight');
Script35.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFBool.CreateUndefined(Script35, False, 'archHalf');
Script35.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.CreateUndefined(Script35, False, 'archHalfExtensionWidth');
Script35.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFBool.CreateUndefined(Script35, False, 'onlyIntrados');
Script35.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFBool.CreateUndefined(Script35, False, 'archFilled');
Script35.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFBool.CreateUndefined(Script35, False, 'archHalfFilled');
Script35.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFBool.CreateUndefined(Script35, False, 'lintel');
Script35.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFVec3f.CreateEvent(Script35, 'computedScale', False);
Script35.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TMFVec3f.CreateEvent(Script35, 'pointOut', False);
Script35.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TMFInt32.CreateEvent(Script35, 'indexOut', False);
Script35.AddCustomFieldOrEvent(FieldVal50);
Script35.FieldOrEvent('clearSpanWidth', True).IsClauseNamesAdd('clearSpanWidth');
Script35.FieldOrEvent('riseHeight', True).IsClauseNamesAdd('riseHeight');
Script35.FieldOrEvent('depth', True).IsClauseNamesAdd('depth');
Script35.FieldOrEvent('topAbutmentHeight', True).IsClauseNamesAdd('topAbutmentHeight');
Script35.FieldOrEvent('pierWidth', True).IsClauseNamesAdd('pierWidth');
Script35.FieldOrEvent('pierHeight', True).IsClauseNamesAdd('pierHeight');
Script35.FieldOrEvent('archHalf', True).IsClauseNamesAdd('archHalf');
Script35.FieldOrEvent('archHalfExtensionWidth', True).IsClauseNamesAdd('archHalfExtensionWidth');
Script35.FieldOrEvent('onlyIntrados', True).IsClauseNamesAdd('onlyIntrados');
Script35.FieldOrEvent('archFilled', True).IsClauseNamesAdd('archFilled');
Script35.FieldOrEvent('archHalfFilled', True).IsClauseNamesAdd('archHalfFilled');
Script35.FieldOrEvent('lintel', True).IsClauseNamesAdd('lintel');
ProtoDeclare12.Node.FdChildren.Add(Script35);
{ ROUTE ArchPrototypeScript.computedScale TO ArchTransform.set_scale }
ProtoDeclare12.Node.AddRoute(FieldVal48, Transform29.FdScale.EventIn);
{ ROUTE ArchPrototypeScript.pointOut TO ArchChord.set_point }
ProtoDeclare12.Node.AddRoute(FieldVal49, Coordinate34.FdPoint.EventIn);
{ ROUTE ArchPrototypeScript.indexOut TO ArchIndex.set_coordIndex }
ProtoDeclare12.Node.AddRoute(FieldVal50, IndexedFaceSet33.EventSet_coordIndex);
X3D0.AddPrototype(ProtoDeclare12);
end;

procedure InitArchPrototypePart4;
begin
ProtoInstance54 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare12);
ProtoInstance54.X3DName := 'ArchInstance';
if ProtoInstance54.Field('diffuseColor') <> nil then (ProtoInstance54.Field('diffuseColor') as TSFColor).Value := Vector3(0.5, 0.3, 0.6);
if ProtoInstance54.Field('emissiveColor') <> nil then (ProtoInstance54.Field('emissiveColor') as TSFColor).Value := Vector3(0.5, 0.3, 0.6);
if ProtoInstance54.Field('clearSpanWidth') <> nil then (ProtoInstance54.Field('clearSpanWidth') as TSFFloat).Value := 5;
if ProtoInstance54.Field('riseHeight') <> nil then (ProtoInstance54.Field('riseHeight') as TSFFloat).Value := 2.5;
if ProtoInstance54.Field('depth') <> nil then (ProtoInstance54.Field('depth') as TSFFloat).Value := 2;
if ProtoInstance54.Field('topAbutmentHeight') <> nil then (ProtoInstance54.Field('topAbutmentHeight') as TSFFloat).Value := 0.6;
if ProtoInstance54.Field('pierWidth') <> nil then (ProtoInstance54.Field('pierWidth') as TSFFloat).Value := 1;
if ProtoInstance54.Field('pierHeight') <> nil then (ProtoInstance54.Field('pierHeight') as TSFFloat).Value := 2;
ProtoInstance54Inst := ProtoInstance54.Instantiate;
Group11.FdChildren.Add(ProtoInstance54Inst);
Inline63 := TInlineNode.Create;
Inline63.X3DName := 'CoordinateAxes';
Inline63.SetUrl(['../data/CoordinateAxes.x3d']);
Group11.FdChildren.Add(Inline63);
X3D0.AddChildren([Group11]);
end;

function CreateArchPrototype: TX3DRootNode;
begin
  InitArchPrototypePart0;
  InitArchPrototypePart1;
  InitArchPrototypePart2;
  InitArchPrototypePart3;
  InitArchPrototypePart4;
  Result := X3D0;
end;

begin
end.
