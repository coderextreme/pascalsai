unit MyLayerSet;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateMyLayerSet: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group10: TGroupNode;
  LayerSet11: TLayerSetNode;
  Layer12: TLayerNode;
  Background13: TBackgroundNode;
  NavigationInfo14: TNavigationInfoNode;
  Viewpoint15: TViewpointNode;
  Transform16: TTransformNode;
  Shape17: TShapeNode;
  Appearance18: TAppearanceNode;
  Material19: TMaterialNode;
  Box20: TBoxNode;
  Layer21: TLayerNode;
  NavigationInfo22: TNavigationInfoNode;
  Viewpoint23: TViewpointNode;
  Transform24: TTransformNode;
  Shape25: TShapeNode;
  Appearance26: TAppearanceNode;
  Material27: TMaterialNode;
  Text28: TTextNode;
  FontStyle29: TFontStyleNode;

procedure InitMyLayerSetPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Components['Grouping'] := 1;
X3D0.Components['EnvironmentalSensor'] := 1;
X3D0.Components['Text'] := 1;
X3D0.Components['Layering'] := 1;
X3D0.Meta['title'] := 'MyLayerSet.x3d';
X3D0.Meta['description'] := 'A ProximitySensor keeps the Text locked in front of the viewer, centered over the Box. Mouse or trackpad navigation rotates the Box; the Text does not rotate.';
X3D0.Meta['created'] := '27 October 2026';
X3D0.Meta['creator'] := 'John Carlson';
Group10 := TGroupNode.Create;
LayerSet11 := TLayerSetNode.Create;
LayerSet11.ActiveLayer := 1;
LayerSet11.SetOrder([1, 2]);
{ Layer 0: Base 3D Model }
{ Layer 1: Foreground HUD Layer }
Layer12 := TLayerNode.Create;
Layer12.X3DName := 'Layer0';
Layer12.Pickable := True;
Layer12.SetObjectType(['ALL']);
Background13 := TBackgroundNode.Create;
Background13.SetSkyColor([Vector3(0.1, 0.1, 0.15)]);
Layer12.FdChildren.Add(Background13);
NavigationInfo14 := TNavigationInfoNode.Create;
Layer12.FdChildren.Add(NavigationInfo14);
Viewpoint15 := TViewpointNode.Create;
Viewpoint15.X3DName := 'VP_XITE';
Viewpoint15.Position := Vector3(0, 0, 8);
Viewpoint15.Description := 'MainVP';
Layer12.FdChildren.Add(Viewpoint15);
Transform16 := TTransformNode.Create;
Transform16.X3DName := 'BoxGeom';
Shape17 := TShapeNode.Create;
Appearance18 := TAppearanceNode.Create;
Material19 := TMaterialNode.Create;
Material19.DiffuseColor := Vector3(0.2, 0.7, 0.9);
Appearance18.Material := Material19;
Shape17.Appearance := Appearance18;
end;

procedure InitMyLayerSetPart1;
begin
Box20 := TBoxNode.Create;
Box20.Size := Vector3(1.5, 1.5, 1.5);
Shape17.Geometry := Box20;
Transform16.FdChildren.Add(Shape17);
Layer12.FdChildren.Add(Transform16);
LayerSet11.FdLayers.Add(Layer12);
Layer21 := TLayerNode.Create;
Layer21.X3DName := 'Layer1';
Layer21.Pickable := True;
Layer21.SetObjectType(['ALL']);
NavigationInfo22 := TNavigationInfoNode.Create;
NavigationInfo22.SetType(['NONE']);
Layer21.FdChildren.Add(NavigationInfo22);
Viewpoint23 := TViewpointNode.Create;
Viewpoint23.X3DName := 'VP_Layer1';
Viewpoint23.Position := Vector3(0, 0, 8);
Viewpoint23.Description := 'Layer1VP';
Layer21.FdChildren.Add(Viewpoint23);
Transform24 := TTransformNode.Create;
Transform24.Translation := Vector3(0, 0, 0.8);
Shape25 := TShapeNode.Create;
Appearance26 := TAppearanceNode.Create;
Material27 := TMaterialNode.Create;
Material27.DiffuseColor := Vector3(1, 1, 1);
Material27.EmissiveColor := Vector3(1, 1, 1);
Appearance26.Material := Material27;
Shape25.Appearance := Appearance26;
Text28 := TTextNode.Create;
Text28.SetText(['Layer 1', 'Overlay Text']);
FontStyle29 := TFontStyleNode.Create;
FontStyle29.Family := ffSans;
FontStyle29.Spacing := 0.95;
FontStyle29.Justify := fjMiddle;
FontStyle29.JustifyMinor := fjMiddle;
FontStyle29.Size := 0.45;
Text28.FontStyle := FontStyle29;
Shape25.Geometry := Text28;
Transform24.FdChildren.Add(Shape25);
Layer21.FdChildren.Add(Transform24);
LayerSet11.FdLayers.Add(Layer21);
end;

procedure InitMyLayerSetPart2;
begin
Group10.FdChildren.Add(LayerSet11);
X3D0.AddChildren([Group10]);
end;

function CreateMyLayerSet: TX3DRootNode;
begin
  InitMyLayerSetPart0;
  InitMyLayerSetPart1;
  InitMyLayerSetPart2;
  Result := X3D0;
end;

begin
end.
