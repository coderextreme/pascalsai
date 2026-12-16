unit AllenBox;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateAllenBox: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group5: TGroupNode;
  WorldInfo6: TWorldInfoNode;
  NavigationInfo7: TNavigationInfoNode;
  Transform8: TTransformNode;
  Shape9: TShapeNode;
  Appearance10: TAppearanceNode;
  Material11: TMaterialNode;
  Box12: TBoxNode;

procedure InitAllenBoxPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Immersive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'AllenBox.x3d';
X3D0.Meta['creator'] := 'Allen Box';
X3D0.Meta['created'] := '8 July 2025';
Group5 := TGroupNode.Create;
WorldInfo6 := TWorldInfoNode.Create;
WorldInfo6.Title := 'AllenBox.x3d';
Group5.FdChildren.Add(WorldInfo6);
NavigationInfo7 := TNavigationInfoNode.Create;
NavigationInfo7.SetType(['EXAMINE']);
NavigationInfo7.SetAvatarSize([0.15, 1.53, 0.75]);
NavigationInfo7.Speed := 0.5;
Group5.FdChildren.Add(NavigationInfo7);
Transform8 := TTransformNode.Create;
Transform8.X3DName := 'Floor';
Transform8.Translation := Vector3(0, -0.0125, 0);
Transform8.Scale := Vector3(1, 0.0125, 1);
Shape9 := TShapeNode.Create;
Appearance10 := TAppearanceNode.Create;
Material11 := TMaterialNode.Create;
Appearance10.Material := Material11;
Shape9.Appearance := Appearance10;
Box12 := TBoxNode.Create;
Shape9.Geometry := Box12;
Transform8.FdChildren.Add(Shape9);
Group5.FdChildren.Add(Transform8);
X3D0.AddChildren([Group5]);
end;

function CreateAllenBox: TX3DRootNode;
begin
  InitAllenBoxPart0;
  Result := X3D0;
end;

begin
end.
