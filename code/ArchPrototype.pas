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
  Group13: TGroupNode;
  ProtoDeclare14: TX3DPrototype;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TSFColor;
  FieldDecl17: TX3DInterfaceDeclaration;
  FieldVal17: TSFColor;
  FieldDecl18: TX3DInterfaceDeclaration;
  FieldVal18: TSFFloat;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFFloat;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFFloat;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFFloat;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFFloat;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFFloat;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFBool;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFFloat;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFBool;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TSFBool;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TSFBool;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TSFBool;
  Transform31: TTransformNode;
  Shape32: TShapeNode;
  Appearance33: TAppearanceNode;
  Material34: TMaterialNode;
  IndexedFaceSet35: TIndexedFaceSetNode;
  Coordinate36: TCoordinateNode;
  Script37: TScriptNode;
  FieldVal38: TSFFloat;
  FieldVal39: TSFFloat;
  FieldVal40: TSFFloat;
  FieldVal41: TSFFloat;
  FieldVal42: TSFFloat;
  FieldVal43: TSFFloat;
  FieldVal44: TSFBool;
  FieldVal45: TSFFloat;
  FieldVal46: TSFBool;
  FieldVal47: TSFBool;
  FieldVal48: TSFBool;
  FieldVal49: TSFBool;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  WorldInfo56: TWorldInfoNode;
  ProtoInstance57: TX3DPrototypeNode;
  ProtoInstance57Inst: TX3DNode;
  Shape66: TShapeNode;
  Appearance67: TAppearanceNode;
  Material68: TMaterialNode;
  Text69: TTextNode;
  FontStyle70: TFontStyleNode;
  Inline71: TInlineNode;

procedure InitArchPrototypePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'ArchPrototype.x3d';
X3D0.Meta['description'] := 'Create an arch. Can modify general parameters: clearSpanWidth, riseHeight, depth, topAbutmentHeight, pierWidth, pierHeight. See the reference file ArchModelingDiagrams.pdf to find further information. See also ArchPrototypeScript_more_readable.js. Possibility to create shapes related to arch: ArchHalf; IntradosOnly; ArchFilled; ArchHalfFilled; Lintel. See the reference file ArchModelingDiagrams.pdf to find further information.';
X3D0.Meta['creator'] := 'Michele Foti, Don Brutzman';
X3D0.Meta['created'] := '15 December 2014';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:15:23 GMT';
X3D0.Meta['TODO'] := 'debug local ProtoInstance';
X3D0.Meta['TODO'] := 'add test ArchPrototypeExample';
X3D0.Meta['TODO'] := 'Xj3D Player Issue, bogus error on line 243 of script regarding assignment to MFInt32 value';
X3D0.Meta['reference'] := 'ArchModelingDiagrams.pdf';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Arch';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/Buildings/ArchPrototype.x3d';
Group13 := TGroupNode.Create;
ProtoDeclare14 := CreateEmptyPrototype('ArchPrototype');
ProtoDeclare14.X3DName := 'ArchPrototype';
FieldVal16 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(0.2, 0.8, 0.8));
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl16);
FieldVal17 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.2, 0.8, 0.8));
FieldDecl17 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl17.FieldOrEvent := FieldVal17;
FieldVal17.ParentInterfaceDeclaration := FieldDecl17;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl17);
FieldVal18 := TSFFloat.Create(nil, False, 'clearSpanWidth', 4);
FieldDecl18 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl18.FieldOrEvent := FieldVal18;
FieldVal18.ParentInterfaceDeclaration := FieldDecl18;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl18);
FieldVal19 := TSFFloat.Create(nil, False, 'riseHeight', 2);
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFFloat.Create(nil, False, 'depth', 3);
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitArchPrototypePart1;
begin
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.Create(nil, False, 'topAbutmentHeight', 0.5);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFFloat.Create(nil, False, 'pierWidth', 0.5);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFFloat.Create(nil, False, 'pierHeight', 1);
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFBool.CreateUndefined(nil, False, 'archHalf');
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFFloat.CreateUndefined(nil, False, 'archHalfExtensionWidth');
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFBool.CreateUndefined(nil, False, 'onlyIntrados');
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFBool.CreateUndefined(nil, False, 'archFilled');
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFBool.CreateUndefined(nil, False, 'archHalfFilled');
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitArchPrototypePart2;
begin
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl28);
FieldVal29 := TSFBool.CreateUndefined(nil, False, 'lintel');
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare14.InterfaceDeclarations.Add(FieldDecl29);
Transform31 := TTransformNode.Create;
Transform31.X3DName := 'ArchTransform';
Shape32 := TShapeNode.Create;
Shape32.X3DName := 'Arch';
Appearance33 := TAppearanceNode.Create;
Material34 := TMaterialNode.Create;
Material34.X3DName := 'MaterialNode';
Material34.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Material34.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Appearance33.Material := Material34;
Shape32.Appearance := Appearance33;
IndexedFaceSet35 := TIndexedFaceSetNode.Create;
IndexedFaceSet35.X3DName := 'ArchIndex';
IndexedFaceSet35.Solid := False;
IndexedFaceSet35.Convex := False;
Coordinate36 := TCoordinateNode.Create;
Coordinate36.X3DName := 'ArchChord';
IndexedFaceSet35.Coord := Coordinate36;
Shape32.Geometry := IndexedFaceSet35;
Transform31.FdChildren.Add(Shape32);
ProtoDeclare14.Node.FdChildren.Add(Transform31);
Script37 := TScriptNode.Create;
Script37.X3DName := 'ArchPrototypeScript';
Script37.SetUrl(['ArchPrototypeScript.js', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/Buildings/ArchPrototypeScript.js']);
FieldVal38 := TSFFloat.CreateUndefined(Script37, False, 'clearSpanWidth');
Script37.AddCustomFieldOrEvent(FieldVal38);
FieldVal39 := TSFFloat.CreateUndefined(Script37, False, 'riseHeight');
Script37.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.CreateUndefined(Script37, False, 'depth');
Script37.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.CreateUndefined(Script37, False, 'topAbutmentHeight');
Script37.AddCustomFieldOrEvent(FieldVal41);
end;

procedure InitArchPrototypePart3;
begin
FieldVal42 := TSFFloat.CreateUndefined(Script37, False, 'pierWidth');
Script37.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.CreateUndefined(Script37, False, 'pierHeight');
Script37.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFBool.CreateUndefined(Script37, False, 'archHalf');
Script37.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.CreateUndefined(Script37, False, 'archHalfExtensionWidth');
Script37.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFBool.CreateUndefined(Script37, False, 'onlyIntrados');
Script37.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFBool.CreateUndefined(Script37, False, 'archFilled');
Script37.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFBool.CreateUndefined(Script37, False, 'archHalfFilled');
Script37.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFBool.CreateUndefined(Script37, False, 'lintel');
Script37.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFVec3f.CreateEvent(Script37, 'computedScale', False);
Script37.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TMFVec3f.CreateEvent(Script37, 'pointOut', False);
Script37.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TMFInt32.CreateEvent(Script37, 'indexOut', False);
Script37.AddCustomFieldOrEvent(FieldVal52);
Script37.FieldOrEvent('clearSpanWidth', True).IsClauseNamesAdd('clearSpanWidth');
Script37.FieldOrEvent('riseHeight', True).IsClauseNamesAdd('riseHeight');
Script37.FieldOrEvent('depth', True).IsClauseNamesAdd('depth');
Script37.FieldOrEvent('topAbutmentHeight', True).IsClauseNamesAdd('topAbutmentHeight');
Script37.FieldOrEvent('pierWidth', True).IsClauseNamesAdd('pierWidth');
Script37.FieldOrEvent('pierHeight', True).IsClauseNamesAdd('pierHeight');
Script37.FieldOrEvent('archHalf', True).IsClauseNamesAdd('archHalf');
Script37.FieldOrEvent('archHalfExtensionWidth', True).IsClauseNamesAdd('archHalfExtensionWidth');
Script37.FieldOrEvent('onlyIntrados', True).IsClauseNamesAdd('onlyIntrados');
Script37.FieldOrEvent('archFilled', True).IsClauseNamesAdd('archFilled');
Script37.FieldOrEvent('archHalfFilled', True).IsClauseNamesAdd('archHalfFilled');
Script37.FieldOrEvent('lintel', True).IsClauseNamesAdd('lintel');
ProtoDeclare14.Node.FdChildren.Add(Script37);
{ ROUTE ArchPrototypeScript.computedScale TO ArchTransform.set_scale }
ProtoDeclare14.Node.AddRoute(FieldVal50, Transform31.FdScale.EventIn);
{ ROUTE ArchPrototypeScript.pointOut TO ArchChord.set_point }
ProtoDeclare14.Node.AddRoute(FieldVal51, Coordinate36.FdPoint.EventIn);
{ ROUTE ArchPrototypeScript.indexOut TO ArchIndex.set_coordIndex }
end;

procedure InitArchPrototypePart4;
begin
ProtoDeclare14.Node.AddRoute(FieldVal52, IndexedFaceSet35.EventSet_coordIndex);
X3D0.AddPrototype(ProtoDeclare14);
WorldInfo56 := TWorldInfoNode.Create;
WorldInfo56.Title := 'ArchPrototype.x3d';
Group13.FdChildren.Add(WorldInfo56);
ProtoInstance57 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare14);
ProtoInstance57.X3DName := 'ArchInstance';
if ProtoInstance57.Field('diffuseColor') <> nil then (ProtoInstance57.Field('diffuseColor') as TSFColor).Value := Vector3(0.5, 0.3, 0.6);
if ProtoInstance57.Field('emissiveColor') <> nil then (ProtoInstance57.Field('emissiveColor') as TSFColor).Value := Vector3(0.5, 0.3, 0.6);
if ProtoInstance57.Field('clearSpanWidth') <> nil then (ProtoInstance57.Field('clearSpanWidth') as TSFFloat).Value := 5;
if ProtoInstance57.Field('riseHeight') <> nil then (ProtoInstance57.Field('riseHeight') as TSFFloat).Value := 2.5;
if ProtoInstance57.Field('depth') <> nil then (ProtoInstance57.Field('depth') as TSFFloat).Value := 2;
if ProtoInstance57.Field('topAbutmentHeight') <> nil then (ProtoInstance57.Field('topAbutmentHeight') as TSFFloat).Value := 0.6;
if ProtoInstance57.Field('pierWidth') <> nil then (ProtoInstance57.Field('pierWidth') as TSFFloat).Value := 1;
if ProtoInstance57.Field('pierHeight') <> nil then (ProtoInstance57.Field('pierHeight') as TSFFloat).Value := 2;
ProtoInstance57Inst := ProtoInstance57.Instantiate;
Group13.FdChildren.Add(ProtoInstance57Inst);
Shape66 := TShapeNode.Create;
Appearance67 := TAppearanceNode.Create;
Material68 := TMaterialNode.Create;
Material68.DiffuseColor := Vector3(0.9, 0.9, 0.9);
Appearance67.Material := Material68;
Shape66.Appearance := Appearance67;
Text69 := TTextNode.Create;
Text69.SetText(['TODO: internal and external', 'prototype tests', 'ArchPrototype.x3d']);
FontStyle70 := TFontStyleNode.Create;
FontStyle70.Family := ffSans;
FontStyle70.Style := fsBold;
FontStyle70.Justify := fjMiddle;
FontStyle70.JustifyMinor := fjMiddle;
Text69.FontStyle := FontStyle70;
Shape66.Geometry := Text69;
Group13.FdChildren.Add(Shape66);
Inline71 := TInlineNode.Create;
Inline71.X3DName := 'CoordinateAxes';
Inline71.Global := True;
Inline71.SetUrl(['../../X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.x3d', '../../../Savage/Tools/Authoring/CoordinateAxes.x3d', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.x3d', '../../X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.wrl', '../../../Savage/Tools/Authoring/CoordinateAxes.wrl', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.wrl', 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/CoordinateAxes.x3d', 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/CoordinateAxes.wrl']);
Group13.FdChildren.Add(Inline71);
X3D0.AddChildren([Group13]);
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
