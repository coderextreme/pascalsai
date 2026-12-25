unit InlineSoundSource;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateInlineSoundSource: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group14: TGroupNode;
  WorldInfo15: TWorldInfoNode;
  NavigationInfo16: TNavigationInfoNode;
  Background17: TBackgroundNode;
  Viewpoint18: TViewpointNode;
  Inline19: TInlineNode;

procedure InitInlineSoundSourcePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 0;
X3D0.Meta['title'] := 'InlineSoundSource.x3d';
X3D0.Meta['description'] := 'This demo is the same as the Single Audio Demo, with the difference that it uses the Inline grouping node. Namely, the scene is an X3D file and all nodes are loaded by Inline node via the "url" of X3D file.';
X3D0.Meta['info'] := 'This work presents an innovative solution of the spatial sound in X3DOM framework, that based on a combinational methodology. Specifically, we suggested the enrichment of X3DOM with spatial sound features, using both the X3D sound nodes and the structure of Web Audio API.';
X3D0.Meta['creator'] := 'Efi Lakka, Athanasios Malamos, Dick Puk, Don Brutzman';
X3D0.Meta['created'] := '28 October 2020';
X3D0.Meta['modified'] := '24 July 2026';
X3D0.Meta['reference'] := 'CHANGELOG.txt';
X3D0.Meta['TODO'] := 'credit for audio files';
X3D0.Meta['reference'] := 'https://medialab.hmu.gr/minipages/x3domAudio';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/InlineSoundSource.x3d';
X3D0.Meta['generator'] := 'X3D-Edit 4.0, https://www.web3d.org/x3d/tools/X3D-Edit';
X3D0.Meta['license'] := '../license.html';
Group14 := TGroupNode.Create;
WorldInfo15 := TWorldInfoNode.Create;
WorldInfo15.Title := 'InlineSoundSource.x3d';
Group14.FdChildren.Add(WorldInfo15);
NavigationInfo16 := TNavigationInfoNode.Create;
NavigationInfo16.X3DName := 'NAV';
Group14.FdChildren.Add(NavigationInfo16);
Background17 := TBackgroundNode.Create;
Background17.SetBackUrl(['images/generic/BK1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/BK1.png']);
Background17.SetBottomUrl(['images/generic/DN1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/DN1.png']);
Background17.SetFrontUrl(['images/generic/FR1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/FR1.png']);
Background17.SetLeftUrl(['images/generic/LF1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/LF1.png']);
Background17.SetRightUrl(['images/generic/RT1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/RT1.png']);
Background17.SetTopUrl(['images/generic/UP1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/UP1.png']);
Group14.FdChildren.Add(Background17);
Viewpoint18 := TViewpointNode.Create;
Viewpoint18.X3DName := 'CamerInlineSoundSource';
Viewpoint18.Description := 'Camera InlineSoundSource';
Viewpoint18.FarDistance := 0;
Viewpoint18.NearDistance := 1;
Viewpoint18.Orientation := Vector4(1, 0, 0, -0.523599);
Viewpoint18.Position := Vector3(0, 2000, 3500);
Group14.FdChildren.Add(Viewpoint18);
Inline19 := TInlineNode.Create;
end;

procedure InitInlineSoundSourcePart1;
begin
Inline19.X3DName := 'InlineModel';
Inline19.SetUrl(['SingleAudio.x3d', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/SingleAudio.x3d', 'SingleAudio.wrl', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/SingleAudio.wrl']);
Group14.FdChildren.Add(Inline19);
X3D0.AddChildren([Group14]);
end;

function CreateInlineSoundSource: TX3DRootNode;
begin
  InitInlineSoundSourcePart0;
  InitInlineSoundSourcePart1;
  Result := X3D0;
end;

begin
end.
