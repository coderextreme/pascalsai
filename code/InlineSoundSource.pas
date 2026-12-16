unit InlineSoundSource;

{$ifdef FPC}{$mode objfpc}{$H+}{$endif}

interface

uses opensslsockets, X3DNodes, X3DFields, CastleColors, CastleInternalNodesUnsupported;

function CreateInlineSoundSource: TX3DRootNode;

implementation

uses CastleVectors;

var
  X3D0: TX3DRootNode;
  Group12: TGroupNode;
  WorldInfo13: TWorldInfoNode;
  NavigationInfo14: TNavigationInfoNode;
  Background15: TBackgroundNode;
  Viewpoint16: TViewpointNode;
  Inline17: TInlineNode;

procedure InitInlineSoundSourcePart0;
begin
X3D0 := TX3DRootNode.Create;
X3D0.Profile := 'Full';
X3D0.ForceVersion.Major := 4;
X3D0.ForceVersion.Minor := 1;
X3D0.Meta['title'] := 'InlineSoundSource.x3d';
X3D0.Meta['description'] := 'This demo is the same as the Single Audio Demo, with the difference that it uses the Inline grouping node. Namely, the scene is an X3D file and all nodes are loaded by Inline node via the "url" of X3D file.';
X3D0.Meta['info'] := 'This work presents an innovative solution of the spatial sound in X3DOM framework, that based on a combinational methodology. Specifically, we suggested the enrichment of X3DOM with spatial sound features, using both the X3D sound nodes and the structure of Web Audio API.';
X3D0.Meta['creator'] := 'Efi Lakka, Athanasios Malamos, Dick Puk, Don Brutzman';
X3D0.Meta['created'] := '28 October 2020';
X3D0.Meta['modified'] := 'Tue, 15 Dec 2026 14:16:55 GMT';
X3D0.Meta['reference'] := 'CHANGELOG.txt';
X3D0.Meta['TODO'] := 'credit for audio files';
X3D0.Meta['reference'] := 'https://medialab.hmu.gr/minipages/x3domAudio';
X3D0.Meta['identifier'] := 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/InlineSoundSource.x3d';
Group12 := TGroupNode.Create;
WorldInfo13 := TWorldInfoNode.Create;
WorldInfo13.Title := 'InlineSoundSource.x3d';
Group12.FdChildren.Add(WorldInfo13);
NavigationInfo14 := TNavigationInfoNode.Create;
NavigationInfo14.X3DName := 'NAV';
Group12.FdChildren.Add(NavigationInfo14);
Background15 := TBackgroundNode.Create;
Background15.SetFrontUrl(['images/generic/FR1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/FR1.png']);
Background15.SetBackUrl(['images/generic/BK1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/BK1.png']);
Background15.SetLeftUrl(['images/generic/LF1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/LF1.png']);
Background15.SetRightUrl(['images/generic/RT1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/RT1.png']);
Background15.SetTopUrl(['images/generic/UP1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/UP1.png']);
Background15.SetBottomUrl(['images/generic/DN1.png', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/images/generic/DN1.png']);
Group12.FdChildren.Add(Background15);
Viewpoint16 := TViewpointNode.Create;
Viewpoint16.X3DName := 'CamerInlineSoundSource';
Viewpoint16.Description := 'Camera InlineSoundSource';
Viewpoint16.Position := Vector3(0, 2000, 3500);
Viewpoint16.Orientation := Vector4(1, 0, 0, -0.523599);
Viewpoint16.NearDistance := 1;
Viewpoint16.FarDistance := 0;
Group12.FdChildren.Add(Viewpoint16);
Inline17 := TInlineNode.Create;
Inline17.X3DName := 'InlineModel';
Inline17.SetUrl(['SingleAudio.x3d', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/SingleAudio.x3d', 'SingleAudio.wrl', 'https://www.web3d.org/x3d/content/examples/X3dForAdvancedModeling/AudioSpatialSound/SingleAudio.wrl']);
end;

procedure InitInlineSoundSourcePart1;
begin
Group12.FdChildren.Add(Inline17);
X3D0.AddChildren([Group12]);
end;

function CreateInlineSoundSource: TX3DRootNode;
begin
  InitInlineSoundSourcePart0;
  InitInlineSoundSourcePart1;
  Result := X3D0;
end;

begin
end.
