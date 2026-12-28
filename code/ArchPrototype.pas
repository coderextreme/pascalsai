unit ArchPrototype;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateArchPrototype: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, CastleLog;

procedure SafeAddRoute(const Parent: TX3DNode; const Source, Destination: TX3DFieldOrEvent);
begin
  if (Parent = nil) or (Source = nil) or (Destination = nil) then
  begin
    WriteLnWarning('ROUTE', 'Skipping route with nil endpoint or parent');
    Exit;
  end;
  if (Source.ParentNode = nil) or (Destination.ParentNode = nil) then
  begin
    WriteLnWarning('ROUTE', 'Skipping route with detached endpoint');
    Exit;
  end;
  Parent.AddRoute(Source, Destination);
end;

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
  Group15: TGroupNode;
  WorldInfo16: TWorldInfoNode;
  ProtoDeclare17: TX3DPrototype;
  FieldDecl19: TX3DInterfaceDeclaration;
  FieldVal19: TSFColor;
  FieldDecl20: TX3DInterfaceDeclaration;
  FieldVal20: TSFColor;
  FieldDecl21: TX3DInterfaceDeclaration;
  FieldVal21: TSFFloat;
  FieldDecl22: TX3DInterfaceDeclaration;
  FieldVal22: TSFFloat;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFFloat;
  FieldDecl24: TX3DInterfaceDeclaration;
  FieldVal24: TSFFloat;
  FieldDecl25: TX3DInterfaceDeclaration;
  FieldVal25: TSFFloat;
  FieldDecl26: TX3DInterfaceDeclaration;
  FieldVal26: TSFFloat;
  FieldDecl27: TX3DInterfaceDeclaration;
  FieldVal27: TSFBool;
  FieldDecl28: TX3DInterfaceDeclaration;
  FieldVal28: TSFFloat;
  FieldDecl29: TX3DInterfaceDeclaration;
  FieldVal29: TSFBool;
  FieldDecl30: TX3DInterfaceDeclaration;
  FieldVal30: TSFBool;
  FieldDecl31: TX3DInterfaceDeclaration;
  FieldVal31: TSFBool;
  FieldDecl32: TX3DInterfaceDeclaration;
  FieldVal32: TSFBool;
  Transform34: TTransformNode;
  Shape35: TShapeNode;
  IndexedFaceSet36: TIndexedFaceSetNode;
  Coordinate37: TCoordinateNode;
  Appearance38: TAppearanceNode;
  Material39: TMaterialNode;
  Script40: TScriptNode;
  FieldVal41: TSFFloat;
  FieldVal42: TSFFloat;
  FieldVal43: TSFFloat;
  FieldVal44: TSFFloat;
  FieldVal45: TSFFloat;
  FieldVal46: TSFFloat;
  FieldVal47: TSFBool;
  FieldVal48: TSFFloat;
  FieldVal49: TSFBool;
  FieldVal50: TSFBool;
  FieldVal51: TSFBool;
  FieldVal52: TSFBool;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  ProtoInstance59: TX3DPrototypeNode;
  ProtoInstance59Inst: TX3DNode;
  Shape68: TShapeNode;
  Text69: TTextNode;
  FontStyle70: TFontStyleNode;
  Appearance71: TAppearanceNode;
  Material72: TMaterialNode;
  Inline73: TInlineNode;

procedure InitArchPrototypePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 3;
X3D0.ForceVersion.Minor := 3;
X3D0.Meta['title'] := 'ArchPrototype.x3d';
X3D0.Meta['description'] := 'Create an arch. Can modify general parameters: clearSpanWidth, riseHeight, depth, topAbutmentHeight, pierWidth, pierHeight. See the reference file ArchModelingDiagrams.pdf to find further information. See also ArchPrototypeScript_more_readable.js. Possibility to create shapes related to arch: ArchHalf; IntradosOnly; ArchFilled; ArchHalfFilled; Lintel. See the reference file ArchModelingDiagrams.pdf to find further information.';
X3D0.Meta['creator'] := 'Michele Foti, Don Brutzman';
X3D0.Meta['created'] := '15 December 2014';
X3D0.Meta['modified'] := '16 June 2020';
X3D0.Meta['TODO'] := 'debug local ProtoInstance';
X3D0.Meta['TODO'] := 'add test ArchPrototypeExample';
X3D0.Meta['TODO'] := 'Xj3D Player Issue, bogus error on line 243 of script regarding assignment to MFInt32 value';
X3D0.Meta['reference'] := 'ArchModelingDiagrams.pdf';
X3D0.Meta['reference'] := 'https://en.wikipedia.org/wiki/Arch';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/Buildings/ArchPrototype.x3d';
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group15 := TGroupNode.Create;
WorldInfo16 := TWorldInfoNode.Create;
WorldInfo16.Title := 'ArchPrototype.x3d';
Group15.FdChildren.Add(WorldInfo16);
ProtoDeclare17 := CreateEmptyPrototype('ArchPrototype');
ProtoDeclare17.X3DName := 'ArchPrototype';
FieldVal19 := TSFColor.Create(nil, True, 'diffuseColor', Vector3(0.2, 0.8, 0.8));
FieldDecl19 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl19.FieldOrEvent := FieldVal19;
FieldVal19.ParentInterfaceDeclaration := FieldDecl19;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl19);
FieldVal20 := TSFColor.Create(nil, True, 'emissiveColor', Vector3(0.2, 0.8, 0.8));
FieldDecl20 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl20.FieldOrEvent := FieldVal20;
FieldVal20.ParentInterfaceDeclaration := FieldDecl20;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl20);
FieldVal21 := TSFFloat.Create(nil, False, 'clearSpanWidth', 4);
FieldDecl21 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl21.FieldOrEvent := FieldVal21;
FieldVal21.ParentInterfaceDeclaration := FieldDecl21;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl21);
FieldVal22 := TSFFloat.Create(nil, False, 'riseHeight', 2);
FieldDecl22 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitArchPrototypePart1;
begin
FieldDecl22.FieldOrEvent := FieldVal22;
FieldVal22.ParentInterfaceDeclaration := FieldDecl22;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl22);
FieldVal23 := TSFFloat.Create(nil, False, 'depth', 3);
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl23);
FieldVal24 := TSFFloat.Create(nil, False, 'topAbutmentHeight', 0.5);
FieldDecl24 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl24.FieldOrEvent := FieldVal24;
FieldVal24.ParentInterfaceDeclaration := FieldDecl24;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl24);
FieldVal25 := TSFFloat.Create(nil, False, 'pierWidth', 0.5);
FieldDecl25 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl25.FieldOrEvent := FieldVal25;
FieldVal25.ParentInterfaceDeclaration := FieldDecl25;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl25);
FieldVal26 := TSFFloat.Create(nil, False, 'pierHeight', 1);
FieldDecl26 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl26.FieldOrEvent := FieldVal26;
FieldVal26.ParentInterfaceDeclaration := FieldDecl26;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl26);
FieldVal27 := TSFBool.Create(nil, False, 'archHalf', False);
FieldDecl27 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl27.FieldOrEvent := FieldVal27;
FieldVal27.ParentInterfaceDeclaration := FieldDecl27;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl27);
FieldVal28 := TSFFloat.Create(nil, False, 'archHalfExtensionWidth', 0);
FieldDecl28 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl28.FieldOrEvent := FieldVal28;
FieldVal28.ParentInterfaceDeclaration := FieldDecl28;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl28);
FieldVal29 := TSFBool.Create(nil, False, 'onlyIntrados', False);
FieldDecl29 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl29.FieldOrEvent := FieldVal29;
FieldVal29.ParentInterfaceDeclaration := FieldDecl29;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl29);
FieldVal30 := TSFBool.Create(nil, False, 'archFilled', False);
FieldDecl30 := TX3DInterfaceDeclaration.Create(nil);
end;

procedure InitArchPrototypePart2;
begin
FieldDecl30.FieldOrEvent := FieldVal30;
FieldVal30.ParentInterfaceDeclaration := FieldDecl30;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl30);
FieldVal31 := TSFBool.Create(nil, False, 'archHalfFilled', False);
FieldDecl31 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl31.FieldOrEvent := FieldVal31;
FieldVal31.ParentInterfaceDeclaration := FieldDecl31;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl31);
FieldVal32 := TSFBool.Create(nil, False, 'lintel', False);
FieldDecl32 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl32.FieldOrEvent := FieldVal32;
FieldVal32.ParentInterfaceDeclaration := FieldDecl32;
ProtoDeclare17.InterfaceDeclarations.Add(FieldDecl32);
{ First node determines node type of this prototype }
{ IndexedFaceset creates arch }
Transform34 := TTransformNode.Create;
Transform34.X3DName := 'ArchTransform';
Shape35 := TShapeNode.Create;
Shape35.X3DName := 'Arch';
{ note that convex='false' (meaning concave geometry) is crucial for this IFS of a geometric chord to render properly }
IndexedFaceSet36 := TIndexedFaceSetNode.Create;
IndexedFaceSet36.X3DName := 'ArchIndex';
IndexedFaceSet36.Convex := False;
IndexedFaceSet36.Solid := False;
Coordinate37 := TCoordinateNode.Create;
Coordinate37.X3DName := 'ArchChord';
IndexedFaceSet36.Coord := Coordinate37;
Shape35.Geometry := IndexedFaceSet36;
Appearance38 := TAppearanceNode.Create;
Material39 := TMaterialNode.Create;
Material39.X3DName := 'MaterialNode';
Material39.FieldOrEvent('emissiveColor', True).IsClauseNamesAdd('emissiveColor');
Material39.FieldOrEvent('diffuseColor', True).IsClauseNamesAdd('diffuseColor');
Appearance38.Material := Material39;
Shape35.Appearance := Appearance38;
Transform34.FdChildren.Add(Shape35);
ProtoDeclare17.Node.FdChildren.Add(Transform34);
{ Subsequent nodes do not render, but still must be a valid X3D subgraph }
{ This embedded Script provides the X3D author with additional visibility and control over prototype inputs and outputs }
Script40 := TScriptNode.Create;
end;

procedure InitArchPrototypePart3;
begin
Script40.X3DName := 'ArchPrototypeScript';
Script40.SetUrl(['ArchPrototypeScript.js', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/Buildings/ArchPrototypeScript.js']);
{ INPUT PARAMETERS }
{ General parameters }
{ Parameters to create to create shapes related to arch: put true to apply }
{ OUTPUT PARAMETERS }
FieldVal41 := TSFFloat.CreateUndefined(Script40, False, 'clearSpanWidth');
Script40.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.CreateUndefined(Script40, False, 'riseHeight');
Script40.AddCustomFieldOrEvent(FieldVal42);
FieldVal43 := TSFFloat.CreateUndefined(Script40, False, 'depth');
Script40.AddCustomFieldOrEvent(FieldVal43);
FieldVal44 := TSFFloat.CreateUndefined(Script40, False, 'topAbutmentHeight');
Script40.AddCustomFieldOrEvent(FieldVal44);
FieldVal45 := TSFFloat.CreateUndefined(Script40, False, 'pierWidth');
Script40.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFFloat.CreateUndefined(Script40, False, 'pierHeight');
Script40.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFBool.CreateUndefined(Script40, False, 'archHalf');
Script40.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFFloat.CreateUndefined(Script40, False, 'archHalfExtensionWidth');
Script40.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFBool.CreateUndefined(Script40, False, 'onlyIntrados');
Script40.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFBool.CreateUndefined(Script40, False, 'archFilled');
Script40.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFBool.CreateUndefined(Script40, False, 'archHalfFilled');
Script40.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFBool.CreateUndefined(Script40, False, 'lintel');
Script40.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFVec3f.CreateEvent(Script40, 'computedScale', False);
Script40.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TMFVec3f.CreateEvent(Script40, 'pointOut', False);
Script40.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TMFInt32.CreateEvent(Script40, 'indexOut', False);
Script40.AddCustomFieldOrEvent(FieldVal55);
Script40.FieldOrEvent('clearSpanWidth', True).IsClauseNamesAdd('clearSpanWidth');
Script40.FieldOrEvent('riseHeight', True).IsClauseNamesAdd('riseHeight');
Script40.FieldOrEvent('depth', True).IsClauseNamesAdd('depth');
Script40.FieldOrEvent('pierWidth', True).IsClauseNamesAdd('pierWidth');
end;

procedure InitArchPrototypePart4;
begin
Script40.FieldOrEvent('topAbutmentHeight', True).IsClauseNamesAdd('topAbutmentHeight');
Script40.FieldOrEvent('pierHeight', True).IsClauseNamesAdd('pierHeight');
Script40.FieldOrEvent('archHalf', True).IsClauseNamesAdd('archHalf');
Script40.FieldOrEvent('archHalfExtensionWidth', True).IsClauseNamesAdd('archHalfExtensionWidth');
Script40.FieldOrEvent('onlyIntrados', True).IsClauseNamesAdd('onlyIntrados');
Script40.FieldOrEvent('archFilled', True).IsClauseNamesAdd('archFilled');
Script40.FieldOrEvent('archHalfFilled', True).IsClauseNamesAdd('archHalfFilled');
Script40.FieldOrEvent('lintel', True).IsClauseNamesAdd('lintel');
ProtoDeclare17.Node.FdChildren.Add(Script40);
{ ROUTE ArchPrototypeScript.computedScale TO ArchTransform.scale }
SafeAddRoute(ProtoDeclare17.Node, FieldVal53, Transform34.FdScale.EventIn);
{ ROUTE ArchPrototypeScript.pointOut TO ArchChord.point }
SafeAddRoute(ProtoDeclare17.Node, FieldVal54, Coordinate37.FdPoint.EventIn);
{ ROUTE ArchPrototypeScript.indexOut TO ArchIndex.set_coordIndex }
SafeAddRoute(ProtoDeclare17.Node, FieldVal55, IndexedFaceSet36.EventSet_coordIndex);
X3D0.AddPrototype(ProtoDeclare17);
ProtoInstance59 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare17);
ProtoInstance59.X3DName := 'ArchInstance';
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('diffuseColor') <> nil) then (ProtoInstance59.Field('diffuseColor') as TSFColor).Value := Vector3(0.5, 0.3, 0.6);
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('emissiveColor') <> nil) then (ProtoInstance59.Field('emissiveColor') as TSFColor).Value := Vector3(0.5, 0.3, 0.6);
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('clearSpanWidth') <> nil) then (ProtoInstance59.Field('clearSpanWidth') as TSFFloat).Value := 5;
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('riseHeight') <> nil) then (ProtoInstance59.Field('riseHeight') as TSFFloat).Value := 2.5;
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('depth') <> nil) then (ProtoInstance59.Field('depth') as TSFFloat).Value := 2;
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('topAbutmentHeight') <> nil) then (ProtoInstance59.Field('topAbutmentHeight') as TSFFloat).Value := 0.6;
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('pierWidth') <> nil) then (ProtoInstance59.Field('pierWidth') as TSFFloat).Value := 1;
if (ProtoInstance59 <> nil) and (ProtoInstance59.Field('pierHeight') <> nil) then (ProtoInstance59.Field('pierHeight') as TSFFloat).Value := 2;
ProtoInstance59Inst := nil;
if ProtoInstance59 <> nil then
  try
    ProtoInstance59Inst := ProtoInstance59.Instantiate;
  except
    on E: EX3DPrototypeInstantiateError do
    begin
      WriteLnWarning('ProtoInstance', E.Message);
      FreeAndNil(ProtoInstance59);
      ProtoInstance59Inst := nil;
    end;
  end;
if ProtoInstance59Inst <> nil then Group15.FdChildren.Add(ProtoInstance59Inst);
Shape68 := TShapeNode.Create;
Text69 := TTextNode.Create;
Text69.SetText(['TODO: internal and external', 'prototype tests', 'ArchPrototype.x3d']);
FontStyle70 := TFontStyleNode.Create;
FontStyle70.Family := ffSans;
FontStyle70.Justify := fjMiddle;
FontStyle70.JustifyMinor := fjMiddle;
FontStyle70.Style := fsBold;
Text69.FontStyle := FontStyle70;
Shape68.Geometry := Text69;
Appearance71 := TAppearanceNode.Create;
Material72 := TMaterialNode.Create;
end;

procedure InitArchPrototypePart5;
begin
Material72.DiffuseColor := Vector3(0.9, 0.9, 0.9);
Appearance71.Material := Material72;
Shape68.Appearance := Appearance71;
Group15.FdChildren.Add(Shape68);
{ Add any ROUTEs here that connect ProtoInstance to/from prior nodes in Scene (and outside of ProtoDeclare) }
Inline73 := TInlineNode.Create;
Inline73.X3DName := 'CoordinateAxes';
Inline73.SetUrl(['../../X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.x3d', '../../../Savage/Tools/Authoring/CoordinateAxes.x3d', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.x3d', '../../X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.wrl', '../../../Savage/Tools/Authoring/CoordinateAxes.wrl', 'https://www.web3d.org/x3d/content/examples/X3dForWebAuthors/Chapter03Grouping/CoordinateAxes.wrl', 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/CoordinateAxes.x3d', 'https://www.web3d.org/x3d/content/examples/Savage/Tools/Authoring/CoordinateAxes.wrl']);
Group15.FdChildren.Add(Inline73);
X3D0.AddChildren([Group15]);
end;

function CreateArchPrototype: TX3DRootNode;
begin
  InitArchPrototypePart0;
  InitArchPrototypePart1;
  InitArchPrototypePart2;
  InitArchPrototypePart3;
  InitArchPrototypePart4;
  InitArchPrototypePart5;
  Result := X3D0;
end;

begin
end.
