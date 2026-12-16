unit personal;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function Createpersonal: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group5: TGroupNode;
  Viewpoint6: TViewpointNode;
  Switch7: TSwitchNode;
  Inline8: TInlineNode;

procedure InitpersonalPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'personal.x3d';
X3D0.Meta['identifier'] := 'https://someAddress/somePath/personal.x3d';
X3D0.Meta['description'] := 'John''s Portfolio';
Group5 := TGroupNode.Create;
Viewpoint6 := TViewpointNode.Create;
Viewpoint6.Description := 'Tour Views';
Viewpoint6.Position := Vector3(0, 0, 12);
Group5.FdChildren.Add(Viewpoint6);
Switch7 := TSwitchNode.Create;
Switch7.X3DName := 'SceneSwitcher';
Switch7.WhichChoice := 0;
Inline8 := TInlineNode.Create;
Inline8.SetUrl(['../data/force-tidy.x3d', 'https://coderextreme.net/X3DJSONLD/src/main/data/force-tidy.x3d']);
Switch7.FdChildren.Add(Inline8);
Group5.FdChildren.Add(Switch7);
X3D0.AddChildren([Group5]);
end;

function Createpersonal: TX3DRootNode;
begin
  InitpersonalPart0;
  Result := X3D0;
end;

begin
end.
