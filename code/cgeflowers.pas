unit cgeflowers;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createcgeflowers: TX3DRootNode;

implementation

uses Classes, SysUtils, X3DLoad, CastleVectors, CastleRenderOptions;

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
  Group12: TGroupNode;
  ProtoDeclare13: TX3DPrototype;
  FieldDecl15: TX3DInterfaceDeclaration;
  FieldVal15: TMFString;
  FieldDecl16: TX3DInterfaceDeclaration;
  FieldVal16: TMFString;
  Transform18: TTransformNode;
  Shape19: TShapeNode;
  Appearance20: TAppearanceNode;
  Material21: TMaterialNode;
  ComposedCubeMapTexture22: TComposedCubeMapTextureNode;
  ImageTexture23: TImageTextureNode;
  ImageTexture24: TImageTextureNode;
  ImageTexture25: TImageTextureNode;
  ImageTexture26: TImageTextureNode;
  ImageTexture27: TImageTextureNode;
  ImageTexture28: TImageTextureNode;
  ComposedShader29: TComposedShaderNode;
  ShaderPart30: TShaderPartNode;
  ShaderPart31: TShaderPartNode;
  FieldVal32: TX3DEvent;
  FieldVal33: TSFVec3f;
  FieldVal34: TX3DEvent;
  FieldVal35: TX3DEvent;
  FieldVal36: TX3DEvent;
  FieldVal37: TX3DEvent;
  FieldVal38: TX3DEvent;
  FieldVal39: TX3DEvent;
  FieldVal40: TX3DEvent;
  FieldVal41: TX3DEvent;
  FieldVal42: TX3DEvent;
  Sphere43: TSphereNode;
  Script44: TScriptNode;
  FieldVal45: TSFVec3f;
  FieldVal46: TSFInt32;
  FieldVal47: TSFInt32;
  FieldVal48: TX3DEvent;
  FieldVal49: TX3DEvent;
  FieldVal50: TX3DEvent;
  FieldVal51: TX3DEvent;
  FieldVal52: TX3DEvent;
  FieldVal53: TX3DEvent;
  FieldVal54: TX3DEvent;
  FieldVal55: TX3DEvent;
  TimeSensor56: TTimeSensorNode;
  NavigationInfo65: TNavigationInfoNode;
  Background66: TBackgroundNode;
  Group67: TGroupNode;
  ProtoInstance68: TX3DPrototypeNode;
  ProtoInstance68Inst: TX3DNode;
  ProtoInstance71: TX3DPrototypeNode;
  ProtoInstance71Inst: TX3DNode;
  ProtoInstance74: TX3DPrototypeNode;
  ProtoInstance74Inst: TX3DNode;
  Group77: TGroupNode;
  ProtoInstance78: TX3DPrototypeNode;
  ProtoInstance78Inst: TX3DNode;
  ProtoInstance81: TX3DPrototypeNode;
  ProtoInstance81Inst: TX3DNode;
  ProtoInstance84: TX3DPrototypeNode;
  ProtoInstance84Inst: TX3DNode;
  Group87: TGroupNode;
  ProtoInstance88: TX3DPrototypeNode;
  ProtoInstance88Inst: TX3DNode;
  ProtoInstance91: TX3DPrototypeNode;
  ProtoInstance91Inst: TX3DNode;
  ProtoInstance94: TX3DPrototypeNode;
  ProtoInstance94Inst: TX3DNode;
  Group97: TGroupNode;
  ProtoInstance98: TX3DPrototypeNode;
  ProtoInstance98Inst: TX3DNode;
  ProtoInstance101: TX3DPrototypeNode;
  ProtoInstance101Inst: TX3DNode;
  ProtoInstance104: TX3DPrototypeNode;
  ProtoInstance104Inst: TX3DNode;
  Group107: TGroupNode;
  ProtoInstance108: TX3DPrototypeNode;
  ProtoInstance108Inst: TX3DNode;
  ProtoInstance111: TX3DPrototypeNode;
  ProtoInstance111Inst: TX3DNode;
  ProtoInstance114: TX3DPrototypeNode;
  ProtoInstance114Inst: TX3DNode;

procedure InitcgeflowersPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interchange';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Core'] := 2;
X3D0.Components['CubeMapTexturing'] := 1;
X3D0.Components['Grouping'] := 2;
X3D0.Components['Scripting'] := 1;
X3D0.Components['Shaders'] := 1;
X3D0.Meta['title'] := 'cgeflowers.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := 'Nov 13 2022';
X3D0.Meta['description'] := '3 Composed Shaders';
X3D0.Meta['identifier'] := 'https://coderextreme.net/X3DJSONLD/src/main/data/cgeflowers.x3d';
Group12 := TGroupNode.Create;
ProtoDeclare13 := CreateEmptyPrototype('FlowerProto');
ProtoDeclare13.X3DName := 'FlowerProto';
FieldVal15 := TMFString.Create(nil, True, 'vertex', ['../shaders/x_ite_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite_flowers_chromatic.vs']);
FieldDecl15 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl15.FieldOrEvent := FieldVal15;
FieldVal15.ParentInterfaceDeclaration := FieldDecl15;
ProtoDeclare13.InterfaceDeclarations.Add(FieldDecl15);
FieldVal16 := TMFString.Create(nil, True, 'fragment', ['../shaders/x_ite.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/x_ite.fs']);
FieldDecl16 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl16.FieldOrEvent := FieldVal16;
FieldVal16.ParentInterfaceDeclaration := FieldDecl16;
ProtoDeclare13.InterfaceDeclarations.Add(FieldDecl16);
Transform18 := TTransformNode.Create;
Transform18.X3DName := 'transform';
Shape19 := TShapeNode.Create;
Appearance20 := TAppearanceNode.Create;
Material21 := TMaterialNode.Create;
Material21.DiffuseColor := Vector3(0.7, 0.7, 0.7);
Material21.SpecularColor := Vector3(0.5, 0.5, 0.5);
Appearance20.Material := Material21;
ComposedCubeMapTexture22 := TComposedCubeMapTextureNode.Create;
ComposedCubeMapTexture22.X3DName := 'texture';
ImageTexture23 := TImageTextureNode.Create;
ImageTexture23.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
ComposedCubeMapTexture22.Front := ImageTexture23;
end;

procedure InitcgeflowersPart1;
begin
ImageTexture24 := TImageTextureNode.Create;
ImageTexture24.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
ComposedCubeMapTexture22.Back := ImageTexture24;
ImageTexture25 := TImageTextureNode.Create;
ImageTexture25.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
ComposedCubeMapTexture22.Left := ImageTexture25;
ImageTexture26 := TImageTextureNode.Create;
ImageTexture26.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
ComposedCubeMapTexture22.Right := ImageTexture26;
ImageTexture27 := TImageTextureNode.Create;
ImageTexture27.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
ComposedCubeMapTexture22.Top := ImageTexture27;
ImageTexture28 := TImageTextureNode.Create;
ImageTexture28.SetUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
ComposedCubeMapTexture22.Bottom := ImageTexture28;
Appearance20.Texture := ComposedCubeMapTexture22;
ComposedShader29 := TComposedShaderNode.Create;
ComposedShader29.X3DName := 'shader';
ComposedShader29.Language := slGLSL;
ShaderPart30 := TShaderPartNode.Create;
ShaderPart30.FieldOrEvent('url', True).IsClauseNamesAdd('vertex');
ComposedShader29.FdParts.Add(ShaderPart30);
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.ShaderType := stFragment;
ShaderPart31.FieldOrEvent('url', True).IsClauseNamesAdd('fragment');
ComposedShader29.FdParts.Add(ShaderPart31);
FieldVal32 := TSFNode.CreateEvent(ComposedShader29, 'cube', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal32);
FieldVal33 := TSFVec3f.Create(ComposedShader29, False, 'chromaticDispertion', Vector3(0.98, 1, 1.033));
ComposedShader29.AddCustomFieldOrEvent(FieldVal33);
FieldVal34 := TSFFloat.CreateEvent(ComposedShader29, 'bias', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal34);
FieldVal35 := TSFFloat.CreateEvent(ComposedShader29, 'scale', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal35);
FieldVal36 := TSFFloat.CreateEvent(ComposedShader29, 'power', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal36);
FieldVal37 := TSFFloat.CreateEvent(ComposedShader29, 'a', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal37);
FieldVal38 := TSFFloat.CreateEvent(ComposedShader29, 'b', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal38);
end;

procedure InitcgeflowersPart2;
begin
FieldVal39 := TSFFloat.CreateEvent(ComposedShader29, 'c', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal39);
FieldVal40 := TSFFloat.CreateEvent(ComposedShader29, 'd', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal40);
FieldVal41 := TSFFloat.CreateEvent(ComposedShader29, 'tdelta', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal41);
FieldVal42 := TSFFloat.CreateEvent(ComposedShader29, 'pdelta', True);
ComposedShader29.AddCustomFieldOrEvent(FieldVal42);
Appearance20.FdShaders.Add(ComposedShader29);
Shape19.Appearance := Appearance20;
Sphere43 := TSphereNode.Create;
Shape19.Geometry := Sphere43;
Transform18.FdChildren.Add(Shape19);
Script44 := TScriptNode.Create;
Script44.X3DName := 'Animate';
Script44.FdUrl.Items.Clear;
Script44.FdUrl.Items.Capacity := 1;
Script44.FdUrl.Items.Add('castlescript:' + LineEnding +
  '' + LineEnding +
  '{ CastleScript cannot call user-defined functions, only built-ins,' + LineEnding +
  '  so everything is inlined into the two event handlers. }' + LineEnding +
  '' + LineEnding +
  'function initialize(timestamp)' + LineEnding +
  '  (' + LineEnding +
  '  translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '  velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)' + LineEnding +
  '  )' + LineEnding +
  '' + LineEnding +
  'function set_fraction(value, timestamp)' + LineEnding +
  '  (' + LineEnding +
  '  { move, bouncing back to a fresh start when out of the +-10 box }' + LineEnding +
  '  translation := translation + velocity;' + LineEnding +
  '  j := 0;' + LineEnding +
  '  while(j < 3,' + LineEnding +
  '    (' + LineEnding +
  '    if(abs(vector_get(translation, 0)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '    if(abs(vector_get(translation, 1)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '    if(abs(vector_get(translation, 2)) > 10,' + LineEnding +
  '      (translation := vector(0.0, 0.0, 0.0);' + LineEnding +
  '         velocity := vector(random() - 0.5, random() - 0.5, random() - 0.5)),' + LineEnding +
  '      velocity := vector(' + LineEnding +
  '        vector_get(velocity, 0) + random() * 0.2 - 0.1,' + LineEnding +
  '        vector_get(velocity, 1) + random() * 0.2 - 0.1,' + LineEnding +
  '        vector_get(velocity, 2) + random() * 0.2 - 0.1))));' + LineEnding +
  '    j := j + 1' + LineEnding +
  '    )' + LineEnding +
  '  );' + LineEnding +
  '' + LineEnding +
  '  { animate the shader parameters }' + LineEnding +
  '  choice := floor(random() * 4);' + LineEnding +
  '  if(choice = 0, a := a + random() * 0.2 - 0.1,' + LineEnding +
  '  if(choice = 1, b := b + random() * 0.2 - 0.1,' + LineEnding +
  '  if(choice = 2, c := c + random() * 2 - 1,' + LineEnding +
  '                 d := d + random() * 2 - 1)));' + LineEnding +
  '  tdelta := tdelta + 0.5;' + LineEnding +
  '  pdelta := pdelta + 0.5;' + LineEnding +
  '  when(a > 1, a := 0.5);' + LineEnding +
  '  when(b > 1, b := 0.5);' + LineEnding +
  '  when(c < 1, c := 4);' + LineEnding +
  '  when(d < 1, d := 4);' + LineEnding +
  '  when(c > 10, c := 4);' + LineEnding +
  '  when(d > 10, d := 4)' + LineEnding +
  '  )' + LineEnding +
  '' + LineEnding +
  '');
FieldVal45 := TSFVec3f.CreateUndefined(Script44, True, 'translation');
Script44.AddCustomFieldOrEvent(FieldVal45);
FieldVal46 := TSFInt32.CreateUndefined(Script44, False, 'choice');
Script44.AddCustomFieldOrEvent(FieldVal46);
FieldVal47 := TSFInt32.CreateUndefined(Script44, False, 'j');
Script44.AddCustomFieldOrEvent(FieldVal47);
FieldVal48 := TSFVec3f.CreateEvent(Script44, 'velocity', False);
Script44.AddCustomFieldOrEvent(FieldVal48);
FieldVal49 := TSFFloat.CreateEvent(Script44, 'set_fraction', True);
Script44.AddCustomFieldOrEvent(FieldVal49);
FieldVal50 := TSFFloat.CreateEvent(Script44, 'a', False);
Script44.AddCustomFieldOrEvent(FieldVal50);
FieldVal51 := TSFFloat.CreateEvent(Script44, 'b', False);
Script44.AddCustomFieldOrEvent(FieldVal51);
FieldVal52 := TSFFloat.CreateEvent(Script44, 'c', False);
Script44.AddCustomFieldOrEvent(FieldVal52);
FieldVal53 := TSFFloat.CreateEvent(Script44, 'd', False);
Script44.AddCustomFieldOrEvent(FieldVal53);
FieldVal54 := TSFFloat.CreateEvent(Script44, 'tdelta', False);
Script44.AddCustomFieldOrEvent(FieldVal54);
FieldVal55 := TSFFloat.CreateEvent(Script44, 'pdelta', False);
Script44.AddCustomFieldOrEvent(FieldVal55);
end;

procedure InitcgeflowersPart3;
begin
Transform18.FdChildren.Add(Script44);
TimeSensor56 := TTimeSensorNode.Create;
TimeSensor56.X3DName := 'TourTime';
TimeSensor56.CycleInterval := 5;
TimeSensor56.Loop := True;
Transform18.FdChildren.Add(TimeSensor56);
ProtoDeclare13.Node.FdChildren.Add(Transform18);
{ ROUTE TourTime.fraction_changed TO Animate.set_fraction }
ProtoDeclare13.Node.AddRoute(TimeSensor56.AnyEvent('fraction_changed', True), FieldVal49);
{ ROUTE Animate.translation_changed TO transform.set_translation }
ProtoDeclare13.Node.AddRoute(FieldVal45.EventOut, Transform18.FdTranslation.EventIn);
{ ROUTE Animate.a TO shader.a }
ProtoDeclare13.Node.AddRoute(FieldVal50, FieldVal37);
{ ROUTE Animate.b TO shader.b }
ProtoDeclare13.Node.AddRoute(FieldVal51, FieldVal38);
{ ROUTE Animate.c TO shader.c }
ProtoDeclare13.Node.AddRoute(FieldVal52, FieldVal39);
{ ROUTE Animate.d TO shader.d }
ProtoDeclare13.Node.AddRoute(FieldVal53, FieldVal40);
{ ROUTE Animate.tdelta TO shader.tdelta }
ProtoDeclare13.Node.AddRoute(FieldVal54, FieldVal41);
{ ROUTE Animate.pdelta TO shader.pdelta }
ProtoDeclare13.Node.AddRoute(FieldVal55, FieldVal42);
X3D0.AddPrototype(ProtoDeclare13);
NavigationInfo65 := TNavigationInfoNode.Create;
Group12.FdChildren.Add(NavigationInfo65);
Background66 := TBackgroundNode.Create;
Background66.SetFrontUrl(['../resources/images/all_probes/stpeters_cross/stpeters_front.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_front.png']);
Background66.SetBackUrl(['../resources/images/all_probes/stpeters_cross/stpeters_back.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_back.png']);
Background66.SetLeftUrl(['../resources/images/all_probes/stpeters_cross/stpeters_left.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_left.png']);
Background66.SetRightUrl(['../resources/images/all_probes/stpeters_cross/stpeters_right.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_right.png']);
Background66.SetTopUrl(['../resources/images/all_probes/stpeters_cross/stpeters_top.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_top.png']);
Background66.SetBottomUrl(['../resources/images/all_probes/stpeters_cross/stpeters_bottom.png', 'https://coderextreme.net/X3DJSONLD/src/main/resources/images/all_probes/stpeters_cross/stpeters_bottom.png']);
Group12.FdChildren.Add(Background66);
Group67 := TGroupNode.Create;
ProtoInstance68 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance68.Field('vertex') <> nil then (ProtoInstance68.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance68.Field('fragment') <> nil then (ProtoInstance68.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance68Inst := ProtoInstance68.Instantiate;
Group67.FdChildren.Add(ProtoInstance68Inst);
end;

procedure InitcgeflowersPart4;
begin
ProtoInstance71 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance71.Field('vertex') <> nil then (ProtoInstance71.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance71.Field('fragment') <> nil then (ProtoInstance71.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance71Inst := ProtoInstance71.Instantiate;
Group67.FdChildren.Add(ProtoInstance71Inst);
ProtoInstance74 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance74.Field('vertex') <> nil then (ProtoInstance74.Field('vertex') as TMFString).Send(['../shaders/x_ite_flowers_chromatic.vs']);
if ProtoInstance74.Field('fragment') <> nil then (ProtoInstance74.Field('fragment') as TMFString).Send(['../shaders/x_ite.fs']);
ProtoInstance74Inst := ProtoInstance74.Instantiate;
Group67.FdChildren.Add(ProtoInstance74Inst);
Group12.FdChildren.Add(Group67);
Group77 := TGroupNode.Create;
ProtoInstance78 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance78.Field('vertex') <> nil then (ProtoInstance78.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance78.Field('fragment') <> nil then (ProtoInstance78.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance78Inst := ProtoInstance78.Instantiate;
Group77.FdChildren.Add(ProtoInstance78Inst);
ProtoInstance81 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance81.Field('vertex') <> nil then (ProtoInstance81.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance81.Field('fragment') <> nil then (ProtoInstance81.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance81Inst := ProtoInstance81.Instantiate;
Group77.FdChildren.Add(ProtoInstance81Inst);
ProtoInstance84 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance84.Field('vertex') <> nil then (ProtoInstance84.Field('vertex') as TMFString).Send(['../shaders/x3dom_flowers_chromatic.vs']);
if ProtoInstance84.Field('fragment') <> nil then (ProtoInstance84.Field('fragment') as TMFString).Send(['../shaders/common.fs']);
ProtoInstance84Inst := ProtoInstance84.Instantiate;
Group77.FdChildren.Add(ProtoInstance84Inst);
Group12.FdChildren.Add(Group77);
Group87 := TGroupNode.Create;
ProtoInstance88 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance88.Field('vertex') <> nil then (ProtoInstance88.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance88.Field('fragment') <> nil then (ProtoInstance88.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance88Inst := ProtoInstance88.Instantiate;
Group87.FdChildren.Add(ProtoInstance88Inst);
ProtoInstance91 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance91.Field('vertex') <> nil then (ProtoInstance91.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance91.Field('fragment') <> nil then (ProtoInstance91.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance91Inst := ProtoInstance91.Instantiate;
Group87.FdChildren.Add(ProtoInstance91Inst);
ProtoInstance94 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
end;

procedure InitcgeflowersPart5;
begin
if ProtoInstance94.Field('vertex') <> nil then (ProtoInstance94.Field('vertex') as TMFString).Send(['../shaders/gl_flowers_plain.vs']);
if ProtoInstance94.Field('fragment') <> nil then (ProtoInstance94.Field('fragment') as TMFString).Send(['../shaders/plain.fs']);
ProtoInstance94Inst := ProtoInstance94.Instantiate;
Group87.FdChildren.Add(ProtoInstance94Inst);
Group12.FdChildren.Add(Group87);
Group97 := TGroupNode.Create;
ProtoInstance98 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance98.Field('vertex') <> nil then (ProtoInstance98.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance98.Field('fragment') <> nil then (ProtoInstance98.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance98Inst := ProtoInstance98.Instantiate;
Group97.FdChildren.Add(ProtoInstance98Inst);
ProtoInstance101 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance101.Field('vertex') <> nil then (ProtoInstance101.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance101.Field('fragment') <> nil then (ProtoInstance101.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance101Inst := ProtoInstance101.Instantiate;
Group97.FdChildren.Add(ProtoInstance101Inst);
ProtoInstance104 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance104.Field('vertex') <> nil then (ProtoInstance104.Field('vertex') as TMFString).Send(['../shaders/pc_flowers.vs']);
if ProtoInstance104.Field('fragment') <> nil then (ProtoInstance104.Field('fragment') as TMFString).Send(['../shaders/pc_flowers.fs']);
ProtoInstance104Inst := ProtoInstance104.Instantiate;
Group97.FdChildren.Add(ProtoInstance104Inst);
Group12.FdChildren.Add(Group97);
Group107 := TGroupNode.Create;
ProtoInstance108 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance108.Field('vertex') <> nil then (ProtoInstance108.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance108.Field('fragment') <> nil then (ProtoInstance108.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance108Inst := ProtoInstance108.Instantiate;
Group107.FdChildren.Add(ProtoInstance108Inst);
ProtoInstance111 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance111.Field('vertex') <> nil then (ProtoInstance111.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance111.Field('fragment') <> nil then (ProtoInstance111.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance111Inst := ProtoInstance111.Instantiate;
Group107.FdChildren.Add(ProtoInstance111Inst);
ProtoInstance114 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare13);
if ProtoInstance114.Field('vertex') <> nil then (ProtoInstance114.Field('vertex') as TMFString).Send(['../shaders/castle_flowers_chromatic.vs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle_flowers_chromatic.vs']);
if ProtoInstance114.Field('fragment') <> nil then (ProtoInstance114.Field('fragment') as TMFString).Send(['../shaders/castle.fs', 'https://coderextreme.net/X3DJSONLD/src/main/shaders/castle.fs']);
ProtoInstance114Inst := ProtoInstance114.Instantiate;
Group107.FdChildren.Add(ProtoInstance114Inst);
Group12.FdChildren.Add(Group107);
X3D0.AddChildren([Group12]);
end;

function Createcgeflowers: TX3DRootNode;
begin
  InitcgeflowersPart0;
  InitcgeflowersPart1;
  InitcgeflowersPart2;
  InitcgeflowersPart3;
  InitcgeflowersPart4;
  InitcgeflowersPart5;
  Result := X3D0;
end;

begin
end.
