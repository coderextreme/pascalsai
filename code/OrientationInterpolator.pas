unit OrientationInterpolator;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateOrientationInterpolator: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group6: TGroupNode;
  WorldInfo7: TWorldInfoNode;

procedure InitOrientationInterpolatorPart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Interactive';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Components['HAnim'] := 1;
X3D0.Meta['title'] := 'OrientationInterpolator.x3d';
X3D0.Meta['creator'] := 'John Carlson';
X3D0.Meta['created'] := '29 December 2025';
Group6 := TGroupNode.Create;
WorldInfo7 := TWorldInfoNode.Create;
WorldInfo7.Title := 'OrientationInterpolator.x3d';
Group6.FdChildren.Add(WorldInfo7);
X3D0.AddChildren([Group6]);
end;

function CreateOrientationInterpolator: TX3DRootNode;
begin
  InitOrientationInterpolatorPart0;
  Result := X3D0;
end;

begin
end.
