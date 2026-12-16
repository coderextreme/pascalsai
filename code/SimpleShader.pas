unit SimpleShader;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateSimpleShader: TX3DRootNode;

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
  Group20: TGroupNode;
  ProtoDeclare21: TX3DPrototype;
  FieldDecl23: TX3DInterfaceDeclaration;
  FieldVal23: TSFVec3f;
  Transform25: TTransformNode;
  Shape26: TShapeNode;
  Appearance27: TAppearanceNode;
  Material28: TMaterialNode;
  ComposedShader29: TComposedShaderNode;
  ShaderPart30: TShaderPartNode;
  ShaderPart31: TShaderPartNode;
  FieldVal32: TSFVec3f;
  ComposedShader33: TComposedShaderNode;
  ShaderPart34: TShaderPartNode;
  ShaderPart35: TShaderPartNode;
  FieldVal36: TSFVec3f;
  Sphere37: TSphereNode;
  WorldInfo38: TWorldInfoNode;
  MetadataSet39: TMetadataSetNode;
  MetadataSet40: TMetadataSetNode;
  MetadataSet41: TMetadataSetNode;
  MetadataSet42: TMetadataSetNode;
  MetadataString43: TMetadataStringNode;
  MetadataSet44: TMetadataSetNode;
  MetadataDouble45: TMetadataDoubleNode;
  MetadataDouble46: TMetadataDoubleNode;
  MetadataDouble47: TMetadataDoubleNode;
  ProtoInstance48: TX3DPrototypeNode;
  ProtoInstance48Inst: TX3DNode;

procedure InitSimpleShaderPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['Shaders'] := 1;
X3D0.Meta['title'] := 'SimpleShader.x3d';
X3D0.Meta['description'] := 'Simple shader example';
X3D0.Meta['creator'] := 'John Stewart';
X3D0.Meta['translator'] := 'Holger Seelig, John Carlson, Don Brutzman and Jeff Malnick';
X3D0.Meta['created'] := '26 May 2009';
X3D0.Meta['translated'] := '15 October 2009';
X3D0.Meta['modified'] := 'Fri, 11 Dec 2026 15:07:58 GMT';
X3D0.Meta['reference'] := 'http://www.opengl.org/wiki/Fragment_Shader';
X3D0.Meta['reference'] := 'http://www.opengl.org/wiki/http://www.opengl.org/wiki/Vertex_Shader';
X3D0.Meta['reference'] := 'https://www.web3d.org/x3d/wiki/index.php/X3D_Plugfest';
X3D0.Meta['subject'] := 'X3D shader example';
X3D0.Meta['reference'] := 'originals/simpleShader.x3dv';
X3D0.Meta['reference'] := 'ShaderTutorialInstantReality.pdf';
X3D0.Meta['generator'] := 'x3d-tidy V3.2.7, https://www.npmjs.com/package/x3d-tidy';
X3D0.Meta['generator'] := 'Titania V3.0.3, http://titania.create3000.de';
X3D0.Meta['generator'] := 'X3D-Edit 3.3, https://savage.nps.edu/X3D-Edit';
X3D0.Meta['info'] := 'World of Titania';
Group20 := TGroupNode.Create;
ProtoDeclare21 := CreateEmptyPrototype('myPrototype');
ProtoDeclare21.X3DName := 'myPrototype';
FieldVal23 := TSFVec3f.Create(nil, False, 'myInputRange', Vector3(0.95, 0.44, 0.22));
FieldDecl23 := TX3DInterfaceDeclaration.Create(nil);
FieldDecl23.FieldOrEvent := FieldVal23;
FieldVal23.ParentInterfaceDeclaration := FieldDecl23;
ProtoDeclare21.InterfaceDeclarations.Add(FieldDecl23);
Transform25 := TTransformNode.Create;
Transform25.X3DName := 'TR';
Shape26 := TShapeNode.Create;
Appearance27 := TAppearanceNode.Create;
Material28 := TMaterialNode.Create;
Material28.DiffuseColor := Vector3(0.5, 0.5, 0.9);
Appearance27.Material := Material28;
ComposedShader29 := TComposedShaderNode.Create;
ComposedShader29.Language := slGLSL;
ShaderPart30 := TShaderPartNode.Create;
end;

procedure InitSimpleShaderPart1;
begin
ComposedShader29.FdParts.Add(ShaderPart30);
ShaderPart31 := TShaderPartNode.Create;
ShaderPart31.ShaderType := stFragment;
ComposedShader29.FdParts.Add(ShaderPart31);
FieldVal32 := TSFVec3f.CreateUndefined(ComposedShader29, False, 'decis');
ComposedShader29.AddCustomFieldOrEvent(FieldVal32);
ComposedShader29.FieldOrEvent('decis', True).IsClauseNamesAdd('myInputRange');
Appearance27.FdShaders.Add(ComposedShader29);
ComposedShader33 := TComposedShaderNode.Create;
ComposedShader33.X3DName := 'Cobweb';
ComposedShader33.Language := slGLSL;
ShaderPart34 := TShaderPartNode.Create;
ComposedShader33.FdParts.Add(ShaderPart34);
ShaderPart35 := TShaderPartNode.Create;
ShaderPart35.ShaderType := stFragment;
ComposedShader33.FdParts.Add(ShaderPart35);
FieldVal36 := TSFVec3f.Create(ComposedShader33, False, 'decis', Vector3(0.95, 0.77, 0.44));
ComposedShader33.AddCustomFieldOrEvent(FieldVal36);
Appearance27.FdShaders.Add(ComposedShader33);
Shape26.Appearance := Appearance27;
Sphere37 := TSphereNode.Create;
Sphere37.Radius := 1.75;
Shape26.Geometry := Sphere37;
Transform25.FdChildren.Add(Shape26);
ProtoDeclare21.Node.FdChildren.Add(Transform25);
X3D0.AddPrototype(ProtoDeclare21);
WorldInfo38 := TWorldInfoNode.Create;
WorldInfo38.Title := 'SimpleShader';
MetadataSet39 := TMetadataSetNode.Create;
MetadataSet39.X3DName := 'Titania';
MetadataSet39.X3DName := 'Titania';
MetadataSet39.Reference := 'http://titania.create3000.de';
MetadataSet40 := TMetadataSetNode.Create;
MetadataSet40.X3DName := 'Selection';
MetadataSet40.X3DName := 'Selection';
MetadataSet40.Reference := 'http://titania.create3000.de';
MetadataSet41 := TMetadataSetNode.Create;
MetadataSet41.X3DName := 'nodes';
MetadataSet41.X3DName := 'nodes';
MetadataSet41.Reference := 'http://titania.create3000.de';
end;

procedure InitSimpleShaderPart2;
begin
MetadataSet40.FdValue.Add(MetadataSet41);
MetadataSet39.FdValue.Add(MetadataSet40);
MetadataSet42 := TMetadataSetNode.Create;
MetadataSet42.X3DName := 'NavigationInfo';
MetadataSet42.X3DName := 'NavigationInfo';
MetadataSet42.Reference := 'http://titania.create3000.de';
MetadataString43 := TMetadataStringNode.Create;
MetadataString43.X3DName := 'type';
MetadataString43.X3DName := 'type';
MetadataString43.Reference := 'http://titania.create3000.de';
MetadataString43.SetValue(['EXAMINE']);
MetadataSet42.FdValue.Add(MetadataString43);
MetadataSet39.FdValue.Add(MetadataSet42);
MetadataSet44 := TMetadataSetNode.Create;
MetadataSet44.X3DName := 'Viewpoint';
MetadataSet44.X3DName := 'Viewpoint';
MetadataSet44.Reference := 'http://titania.create3000.de';
MetadataDouble45 := TMetadataDoubleNode.Create;
MetadataDouble45.X3DName := 'position';
MetadataDouble45.X3DName := 'position';
MetadataDouble45.Reference := 'http://titania.create3000.de';
MetadataDouble45.SetValue([6.24067728185014, 0.00250837343276661, 2.92117542307615]);
MetadataSet44.FdValue.Add(MetadataDouble45);
MetadataDouble46 := TMetadataDoubleNode.Create;
MetadataDouble46.X3DName := 'orientation';
MetadataDouble46.X3DName := 'orientation';
MetadataDouble46.Reference := 'http://titania.create3000.de';
MetadataDouble46.SetValue([-0.110173424710488, 0.990158061907379, -0.0863065984000336, 1.21146676119191]);
MetadataSet44.FdValue.Add(MetadataDouble46);
MetadataDouble47 := TMetadataDoubleNode.Create;
MetadataDouble47.X3DName := 'centerOfRotation';
MetadataDouble47.X3DName := 'centerOfRotation';
MetadataDouble47.Reference := 'http://titania.create3000.de';
MetadataDouble47.SetValue([-0.808320198626341, -0.358072370409949, 0.22817191560906]);
MetadataSet44.FdValue.Add(MetadataDouble47);
MetadataSet39.FdValue.Add(MetadataSet44);
WorldInfo38.FdMetadata.Value := MetadataSet39;
Group20.FdChildren.Add(WorldInfo38);
ProtoInstance48 := TX3DPrototypeNode.CreatePrototypeNode('', '', ProtoDeclare21);
ProtoInstance48Inst := ProtoInstance48.Instantiate;
end;

procedure InitSimpleShaderPart3;
begin
Group20.FdChildren.Add(ProtoInstance48Inst);
X3D0.AddChildren([Group20]);
end;

function CreateSimpleShader: TX3DRootNode;
begin
  InitSimpleShaderPart0;
  InitSimpleShaderPart1;
  InitSimpleShaderPart2;
  InitSimpleShaderPart3;
  Result := X3D0;
end;

begin
end.
