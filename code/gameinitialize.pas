{ This unit is cross-platform.
  It will be used by the platform-specific program or library file.

  Feel free to use this code as a starting point for your own projects.
  This template code is in public domain, unlike most other CGE code which
  is covered by BSD or LGPL (see https://castle-engine.io/license). }
unit GameInitialize;

interface

implementation

uses Classes, SysUtils,
  CastleWindow, CastleLog, CastleUIControls, CastleScene, CastleSceneCore, CastleDownload,
  CastleViewport, CastleCameras, CastleVectors, CastleColors, CastleControls,
  CastleKeysMouse, X3DNodes, CastleTransform,

abox,
AllBonesLOA5SkeletonsInlineAnimation,
AllenBox,
AllenDutton,
allflowers,
app,
arc1,
arc2,
arc3,
arc4,
ArchHalf,
ArchPrototype,
arcold,
arc,
ArtDecoExamples,
ArtDecoPrototypes,
asmallbox,
asphere,
asteroids,
BackToCoordinate,
ballcge,
ball,
ballx3dom,
ballx_ite,
blenderSkeleton,
bobblespheres,
// boxprototype,
browser,
bubble,
Bubbles,
bub,
bubs2,
bubs3,
bubs,
// bumpyfreewrljsonverse,
bumpyfreewrl,
bumpyfreewrlsliders,
// bumpyreducedurl,
bumpyx_ite,
// bumpyx_itesliders,
bumpyx_itesliders_sai,
Bushes,
CADPartChildNoTransformation,
CadTeapot,
CaliforniaCampuses,
CameraPrototypes,
CameraShape,
Cane,
CanonicalFacialAnimationComparisonScripts,
CatByMuru,
cgeflowers,
cgeparticleflowers,
CleanedMultiFacialAnimationMenu,
CleanedWink,
CleanedYouClocks,
CleatClamp_MeshLabLauncherTidy,
CleatClamp_MeshLab,
CleatClamp,
// Connectors,
CoordinateAxes,
DesignPatternsApparelMedicalSkinLayers,
DonHumanoidNoSegSite,
DonHumanoid,
ExtrusionHeart,
FacialAnimationComparisonScripts,
Filters,
fl7,
flipp,
flow7,
flower3,
flower,
flowerprotofreewrl,
flowerproto,
flowers2,
flowers4,
flowers7,
flowers,
forcenode,
force,
force_tidy,
fors2,
fors,
freewrlflowers,
fwparticleflowers,
gears,
geobubbles,
geo,
glflowers,
gridBack,
GridXZ_20x20Fixed,
HalloweenPumpkinLanternKnight,
HAnimBehaviorPrototypes,
HAnimGimbalJointController22,
HAnimGimbalJointController23,
HAnimModelFootLeft,
HAnimModelFootRight,
HAnimModelHandLeft,
HAnimModelHandRight,
HAnimPoseExample,
HAnimPoseExternProtoDeclare,
// HAnimPosePrototype,
HelloWorldCommented,
HelloWorldMinimal,
HelloWorldNoXmlNoDoctype,
HelloWorld,
Humanoid0,
Humanoid1NoSegSite,
Humanoid1,
Humanoid2NoSegSite,
Humanoid2,
Humanoid3NoSegSite,
Humanoid3,
Humanoid4_1,
Humanoid4NoSegSite,
Humanoid4,
IcosahedronSubdivisionLevel5,
ifscube,
ifscubeworks,
IFS,
indexedfacesetPixeltexture_entire,
indexedfacesetPixeltexture_part,
indexedfacesetPixeltexture_plus,
indexedfacesetPixeltexture_whole,
InlineSoundSource,
Jin20fSegmented,
JinBlink,
JinBrowLowerer,
JinCheekPuffer,
JinCheekRaiser,
JinChinRaiser,
JinConcat11c,
JinDimpler,
JinEyesClosed,
JinHumanoidMinus1,
JinHumanoidMinus2,
JinInnerBrowRaiser,
JinJawDrop,
JinLidDroop,
JinLidTightener,
JinLipCornerDepressor,
JinLipCornerPuller,
JinLipFunneler,
JinLipPressor,
JinLipPuckerer,
JinLipsPart,
JinLipStretcher,
JinLipSuck,
JinLipTightener,
JinLOA1,
JinLOA1RigidBody,
JinLOA4_1,
JinLOA4_3,
JinLOA4_4,
JinLOA4_5,
JinLOA4_6,
JinLOA4Animated,
JinLOA4,
JinLOA4_scaled1_Final,
JinLOA4scaled1joe06c,
JinLowerLipDepressor,
JinMouthStretch,
JinNasolabialDeepener,
JinNoseWrinkler,
JinOuterBrowRaiser,
JinScaledV2L1LOA4Markers11eJoe2Demo5SkinNoSkin2,
JinScaledV2L1LOA4Markers11eJoe2Demo5SkinNoSkin3,
JinScaledV2L1LOA4OnlyMarkers11g,
JinScaledV2L1LOA4Sites07f,
JinScaledV2L1LOA4Sites08e,
JinScaledV2L1LOA4Sites10h,
JinSkeletonAndOneMeshToBeScaled4,
JinSlit,
JinSquint,
JinUpperLidRaiser,
JinUpperLipRaiser,
JinWink,
JoeDemo5JoeSkin5a,
JoeDemo5JoeSkin5_Final,
JoeExample,
JoeHAnimKick1a_Final,
JoeKickAnimation,
JoeKick,
JoeSkeletonSkinSite,
JoeSkeletonSkinSiteSaluteWalk,
JoeSkinTexcoordDisplacerKick,
JoeSkinTexcoordDisplacerKickUpdate2,
JohnJoint20,
JohnJoint2,
JohnJoint,
JointCoordinateAxes,
jumpcut_loadurl,
KoreanCharacter01Jin,
KoreanCharacter02Chul,
KoreanCharacter03Hyun,
KoreanCharacter04Young,
KoreanCharacter05Ju,
KoreanCharacter06Ga,
KoreanCharacter07No,
KoreanCharacter08Da,
KoreanCharacter09Ru,
KoreanCharacter10Mi,
KoreanCharacter11Min,
KoreanCharacter12Sun,
KoreanCharacterMotionAnnexB01Jin,
KoreanCharacterMotionAnnexC01Jin,
KoreanCharacterMotionAnnexD01Jin,
Leif5Final,
Leif8Final,
Lily5Final,
Lily8Final,
LOA1_JumpAnimation,
LOA1_KneelAnimation,
LOA1_RunAnimation,
LOA1_StandAnimation,
LOA1_StopAnimation,
LOA1_SwimmingFlutterKickAnimation,
LOA1_WalkAnimation,
Lottery,
MainStage,
ManyClocks,
Marine,
MaskAndSnorkel,
MenuJin,
Menu,
mirror2,
mirror,
mobiusCarlson,
mobiusDon,
mobius,
MultiFacialAnimationMenu,
MultiTextureDesignPattern,
// MultiTextureTeapot,
MyBounce,
myextrusion,
MyLayerSet,
New2TemplateNoBoxes,
New2Template,
noweb3d,
ObliqueStrategies,
OrientationInterpolator,
particleballs,
particleflowers,
Pathway,
personal,
plainflowers,
PoseCollection,
pp3,
qq3,
rgb_alpha,
RotationTests,
RouteJin,
rubikFurnace,
rubikOnFire,
rubik,
rubikPly,
ScubaTank,
SheenCloth,
SimpleShader,
SingleMenuJin,
sliders,
x_itesliders,
freewrlsliders,
SmokeTestProgramOutputCanonical,
SmokeTestProgramOutput_CommandLine,
SmokeTestProgramOutput_CommandLineUnzipped,
// SmokeTestProgramOutput_JavaExport,
SmokeTestProgramOutput_MeshLabImport,
SmokeTestProgramOutput,
SmokeTestProgramOutput_ReloadedDOM,
SmokeTestProgramOutputTidy_CommandLine,
SmokeTestProgramOutputTidy,
SpatialAudioCameraAnimation,
sphereflowers,
SplitChannels,
SquawLOD023,
StandardHumanoidNoSegSite,
StandardHumanoid,
StringArrayEncodingExamples,
Teapot,
// temp_exiInputTransformed,
text3shapes,
TextExamples,
ThreeDTexture,
ThreeInARow,
Tongue,
TouchMe,
TransformKids,
Trebuchet,
Tufani5Final,
Tufani8Final,
TufaniAnimated,
variationalflowers,
ViewFrustumExample,
ViewFrustumPrototype,
x3dconnector,
x3dconnectorProto,
x3domflowers
// YehudiMenuJin

  {$region 'Castle Initialization Uses'}
  // The content here may be automatically updated by CGE editor.
  ,GameViewPSAI
  {$endregion 'Castle Initialization Uses'};

const
  { Shadow volumes are finicky; set false to check plain lighting first. }
  UseShadows = false;
  { Seconds each scene stays on screen before advancing. }
  SceneViewDuration = 10.0;

type
  TCreateRootFunc = function: TX3DRootNode;
  TRegisterScriptsProc = procedure(const Scene: TCastleSceneCore);
  { Unhooks script notifications; MUST run while the scene is still alive. }
  TDetachScriptsProc = procedure;

  TSceneEntry = record
    Name: String;
    CreateRoot: TCreateRootFunc;
    RegisterScripts: TRegisterScriptsProc;
    DetachScripts: TDetachScriptsProc;
  end;

  TSceneSlideshow = class(TCastleUserInterface)
  private
    FEntries: array of TSceneEntry;
    FCurrentIndex: Integer;
    FElapsed: Single;
    FPaused: Boolean;
    FCurrentScene: TCastleScene;
    FCurrentDetach: TDetachScriptsProc;
    FViewport: TCastleViewport;
    FLabel: TCastleLabel;
    procedure AddEntry(const AName: String; const ACreate: TCreateRootFunc;
      const ARegister: TRegisterScriptsProc = nil;
      const ADetach: TDetachScriptsProc = nil);
    procedure BuildPlaylist;
    procedure ShowIndex(const Index: Integer);
    procedure UpdateLabel;
  public
    constructor Create(AOwner: TComponent; const AViewport: TCastleViewport;
      const ALabel: TCastleLabel); reintroduce;
    procedure Update(const SecondsPassed: Single; var HandleInput: Boolean); override;
    function Press(const Event: TInputPressRelease): Boolean; override;
  end;

var
  Window: TCastleWindow;
  Viewport: TCastleViewport;
  Light: TCastleDirectionalLight;
  Ground: TCastleBox;
  SceneLabel: TCastleLabel;
  Slideshow: TSceneSlideshow;

{ TSceneSlideshow ----------------------------------------------------------- }

constructor TSceneSlideshow.Create(AOwner: TComponent;
  const AViewport: TCastleViewport; const ALabel: TCastleLabel);
begin
  inherited Create(AOwner);
  { Keep 0x0 so mouse drag/wheel always goes to the Viewport underneath. }
  FullSize := False;
  Width := 0;
  Height := 0;
  FViewport := AViewport;
  FLabel := ALabel;
  FCurrentIndex := -1;
  FElapsed := 0.0;
  FPaused := False;
  FCurrentScene := nil;
  FCurrentDetach := nil;
  BuildPlaylist;
end;

procedure TSceneSlideshow.AddEntry(const AName: String;
  const ACreate: TCreateRootFunc; const ARegister: TRegisterScriptsProc;
  const ADetach: TDetachScriptsProc);
var
  Idx: Integer;
begin
  Idx := Length(FEntries);
  SetLength(FEntries, Idx + 1);
  FEntries[Idx].Name := AName;
  FEntries[Idx].CreateRoot := ACreate;
  FEntries[Idx].RegisterScripts := ARegister;
  FEntries[Idx].DetachScripts := ADetach;
end;

procedure TSceneSlideshow.BuildPlaylist;
begin
{
AddEntry('geobubbles', @Creategeobubbles, @RegistergeobubblesScripts, @DetachgeobubblesScripts);
AddEntry('glflowers', @Createglflowers);
AddEntry('plainflowers', @Createplainflowers);
AddEntry('SmokeTestProgramOutputCanonical', @CreateSmokeTestProgramOutputCanonical, @RegisterSmokeTestProgramOutputCanonicalScripts, @DetachSmokeTestProgramOutputCanonicalScripts);
AddEntry('x3domflowers', @Createx3domflowers);
AddEntry('abox', @Createabox);
AddEntry('AllBonesLOA5SkeletonsInlineAnimation', @CreateAllBonesLOA5SkeletonsInlineAnimation);
AddEntry('AllenBox', @CreateAllenBox);
AddEntry('AllenDutton', @CreateAllenDutton);
AddEntry('allflowers', @Createallflowers, @RegisterallflowersScripts, @DetachallflowersScripts);
AddEntry('app', @Createapp);
AddEntry('arc1', @Createarc1, @Registerarc1Scripts, @Detacharc1Scripts);
AddEntry('arc2', @Createarc2, @Registerarc2Scripts, @Detacharc2Scripts);
AddEntry('arc3', @Createarc3, @Registerarc3Scripts, @Detacharc3Scripts);
AddEntry('arc4', @Createarc4, @Registerarc4Scripts, @Detacharc4Scripts);
AddEntry('ArchHalf', @CreateArchHalf);
AddEntry('ArchPrototype', @CreateArchPrototype);
AddEntry('arcold', @Createarcold, @RegisterarcoldScripts, @DetacharcoldScripts);
AddEntry('arc', @Createarc, @RegisterarcScripts, @DetacharcScripts);
AddEntry('ArtDecoExamples', @CreateArtDecoExamples);
AddEntry('ArtDecoPrototypes', @CreateArtDecoPrototypes);
AddEntry('asmallbox', @Createasmallbox);
AddEntry('asphere', @Createasphere);
AddEntry('asteroids', @Createasteroids);
AddEntry('BackToCoordinate', @CreateBackToCoordinate);
AddEntry('ballcge', @Createballcge);
AddEntry('ball', @Createball);
AddEntry('ballx3dom', @Createballx3dom);
AddEntry('ballx_ite', @Createballx_ite);
AddEntry('blenderSkeleton', @CreateblenderSkeleton);
AddEntry('bobblespheres', @Createbobblespheres, @RegisterbobblespheresScripts, @DetachbobblespheresScripts);
// AddEntry('BoxEm', @CreateBoxEm);
AddEntry('browser', @Createbrowser, @RegisterbrowserScripts, @DetachbrowserScripts);
AddEntry('bubble', @Createbubble, @RegisterbubbleScripts, @DetachbubbleScripts);
AddEntry('Bubbles', @CreateBubbles);
AddEntry('bub', @Createbub, @RegisterbubScripts, @DetachbubScripts);
AddEntry('bubs2', @Createbubs2, @Registerbubs2Scripts, @Detachbubs2Scripts);
AddEntry('bubs3', @Createbubs3, @Registerbubs3Scripts, @Detachbubs3Scripts);
AddEntry('bubs', @Createbubs, @RegisterbubsScripts, @DetachbubsScripts);
// AddEntry('bumpyfreewrljsonverse', @Createbumpyfreewrljsonverse, @RegisterbumpyfreewrljsonverseScripts, @DetachbumpyfreewrljsonverseScripts);
AddEntry('bumpyfreewrl', @Createbumpyfreewrl);
AddEntry('bumpyfreewrlsliders', @Createbumpyfreewrlsliders, @RegisterbumpyfreewrlslidersScripts, @DetachbumpyfreewrlslidersScripts);
// AddEntry('bumpyreducedurl', @Createbumpyreducedurl, @RegisterbumpyreducedurlScripts, @DetachbumpyreducedurlScripts);
AddEntry('bumpyx_ite', @Createbumpyx_ite);
// AddEntry('bumpyx_itesliders', @Createbumpyx_itesliders, @Registerbumpyx_iteslidersScripts, @Detachbumpyx_iteslidersScripts);
AddEntry('bumpyx_itesliders_sai', @Createbumpyx_itesliders_sai, @Registerbumpyx_itesliders_saiScripts, @Detachbumpyx_itesliders_saiScripts);
AddEntry('Bushes', @CreateBushes);
AddEntry('CADPartChildNoTransformation', @CreateCADPartChildNoTransformation);
AddEntry('CadTeapot', @CreateCadTeapot);
AddEntry('CaliforniaCampuses', @CreateCaliforniaCampuses);
AddEntry('CameraPrototypes', @CreateCameraPrototypes, @RegisterCameraPrototypesScripts, @DetachCameraPrototypesScripts);
AddEntry('CameraShape', @CreateCameraShape);
AddEntry('Cane', @CreateCane);
AddEntry('CanonicalFacialAnimationComparisonScripts', @CreateCanonicalFacialAnimationComparisonScripts, @RegisterCanonicalFacialAnimationComparisonScriptsScripts, @DetachCanonicalFacialAnimationComparisonScriptsScripts);
AddEntry('CatByMuru', @CreateCatByMuru);
AddEntry('cgeflowers', @Createcgeflowers);
AddEntry('cgeparticleflowers', @Createcgeparticleflowers, @RegistercgeparticleflowersScripts, @DetachcgeparticleflowersScripts);
AddEntry('CleanedMultiFacialAnimationMenu', @CreateCleanedMultiFacialAnimationMenu, @RegisterCleanedMultiFacialAnimationMenuScripts, @DetachCleanedMultiFacialAnimationMenuScripts);
AddEntry('CleanedWink', @CreateCleanedWink);
AddEntry('CleanedYouClocks', @CreateCleanedYouClocks);
AddEntry('CleatClamp_MeshLabLauncherTidy', @CreateCleatClamp_MeshLabLauncherTidy);
AddEntry('CleatClamp_MeshLab', @CreateCleatClamp_MeshLab);
AddEntry('CleatClamp', @CreateCleatClamp);
// AddEntry('Connectors', @CreateConnectors, @RegisterConnectorsScripts, @DetachConnectorsScripts);
AddEntry('CoordinateAxes', @CreateCoordinateAxes);
AddEntry('DesignPatternsApparelMedicalSkinLayers', @CreateDesignPatternsApparelMedicalSkinLayers);
AddEntry('DonHumanoidNoSegSite', @CreateDonHumanoidNoSegSite);
AddEntry('DonHumanoid', @CreateDonHumanoid);
AddEntry('ExtrusionHeart', @CreateExtrusionHeart);
AddEntry('FacialAnimationComparisonScripts', @CreateFacialAnimationComparisonScripts, @RegisterFacialAnimationComparisonScriptsScripts, @DetachFacialAnimationComparisonScriptsScripts);
AddEntry('Filters', @CreateFilters);
AddEntry('fl7', @Createfl7, @Registerfl7Scripts, @Detachfl7Scripts);
AddEntry('flipp', @Createflipp);
AddEntry('flow7', @Createflow7, @Registerflow7Scripts, @Detachflow7Scripts);
AddEntry('flower3', @Createflower3, @Registerflower3Scripts, @Detachflower3Scripts);
AddEntry('flower', @Createflower, @RegisterflowerScripts, @DetachflowerScripts);
AddEntry('flowerprotofreewrl', @Createflowerprotofreewrl, @RegisterflowerprotofreewrlScripts, @DetachflowerprotofreewrlScripts);
AddEntry('flowerproto', @Createflowerproto, @RegisterflowerprotoScripts, @DetachflowerprotoScripts);
AddEntry('flowers2', @Createflowers2, @Registerflowers2Scripts, @Detachflowers2Scripts);
AddEntry('flowers4', @Createflowers4, @Registerflowers4Scripts, @Detachflowers4Scripts);
AddEntry('flowers7', @Createflowers7, @Registerflowers7Scripts, @Detachflowers7Scripts);
AddEntry('flowers', @Createflowers, @RegisterflowersScripts, @DetachflowersScripts);
AddEntry('forcenode', @Createforcenode, @RegisterforcenodeScripts, @DetachforcenodeScripts);
AddEntry('force', @Createforce, @RegisterforceScripts, @DetachforceScripts);
AddEntry('force_tidy', @Createforce_tidy, @Registerforce_tidyScripts, @Detachforce_tidyScripts);
AddEntry('fors2', @Createfors2, @Registerfors2Scripts, @Detachfors2Scripts);
AddEntry('fors', @Createfors, @RegisterforsScripts, @DetachforsScripts);
AddEntry('freewrlflowers', @Createfreewrlflowers);
AddEntry('fwparticleflowers', @Createfwparticleflowers, @RegisterfwparticleflowersScripts, @DetachfwparticleflowersScripts);
AddEntry('gears', @Creategears);
AddEntry('geobubbles', @Creategeobubbles, @RegistergeobubblesScripts, @DetachgeobubblesScripts);
AddEntry('geo', @Creategeo);
AddEntry('glflowers', @Createglflowers);
AddEntry('gridBack', @CreategridBack);
AddEntry('GridXZ_20x20Fixed', @CreateGridXZ_20x20Fixed);
AddEntry('HalloweenPumpkinLanternKnight', @CreateHalloweenPumpkinLanternKnight);
AddEntry('HAnimBehaviorPrototypes', @CreateHAnimBehaviorPrototypes);
}
AddEntry('HAnimGimbalJointController22', @CreateHAnimGimbalJointController22, @RegisterHAnimGimbalJointController22Scripts, @DetachHAnimGimbalJointController22Scripts);
AddEntry('HAnimGimbalJointController23', @CreateHAnimGimbalJointController23, @RegisterHAnimGimbalJointController23Scripts, @DetachHAnimGimbalJointController23Scripts);
AddEntry('HAnimModelFootLeft', @CreateHAnimModelFootLeft);
AddEntry('HAnimModelFootRight', @CreateHAnimModelFootRight);
AddEntry('HAnimModelHandLeft', @CreateHAnimModelHandLeft);
AddEntry('HAnimModelHandRight', @CreateHAnimModelHandRight);
AddEntry('HAnimPoseExample', @CreateHAnimPoseExample);
AddEntry('HAnimPoseExternProtoDeclare', @CreateHAnimPoseExternProtoDeclare);
// AddEntry('HAnimPosePrototype', @CreateHAnimPosePrototype);
AddEntry('HelloWorldCommented', @CreateHelloWorldCommented);
AddEntry('HelloWorldMinimal', @CreateHelloWorldMinimal);
AddEntry('HelloWorldNoXmlNoDoctype', @CreateHelloWorldNoXmlNoDoctype);
AddEntry('HelloWorld', @CreateHelloWorld);
AddEntry('Humanoid0', @CreateHumanoid0);
AddEntry('Humanoid1NoSegSite', @CreateHumanoid1NoSegSite);
AddEntry('Humanoid1', @CreateHumanoid1);
AddEntry('Humanoid2NoSegSite', @CreateHumanoid2NoSegSite);
AddEntry('Humanoid2', @CreateHumanoid2);
AddEntry('Humanoid3NoSegSite', @CreateHumanoid3NoSegSite);
AddEntry('Humanoid3', @CreateHumanoid3);
AddEntry('Humanoid4_1', @CreateHumanoid4_1);
AddEntry('Humanoid4NoSegSite', @CreateHumanoid4NoSegSite);
AddEntry('Humanoid4', @CreateHumanoid4);
AddEntry('IcosahedronSubdivisionLevel5', @CreateIcosahedronSubdivisionLevel5);
AddEntry('ifscube', @Createifscube);
AddEntry('ifscubeworks', @Createifscubeworks);
AddEntry('IFS', @CreateIFS);
AddEntry('indexedfacesetPixeltexture_entire', @CreateindexedfacesetPixeltexture_entire);
AddEntry('indexedfacesetPixeltexture_part', @CreateindexedfacesetPixeltexture_part);
AddEntry('indexedfacesetPixeltexture_plus', @CreateindexedfacesetPixeltexture_plus);
AddEntry('indexedfacesetPixeltexture_whole', @CreateindexedfacesetPixeltexture_whole);
AddEntry('InlineSoundSource', @CreateInlineSoundSource);
AddEntry('Jin20fSegmented', @CreateJin20fSegmented);
AddEntry('JinBlink', @CreateJinBlink);
AddEntry('JinBrowLowerer', @CreateJinBrowLowerer);
AddEntry('JinCheekPuffer', @CreateJinCheekPuffer);
AddEntry('JinCheekRaiser', @CreateJinCheekRaiser);
AddEntry('JinChinRaiser', @CreateJinChinRaiser);
AddEntry('JinConcat11c', @CreateJinConcat11c);
AddEntry('JinDimpler', @CreateJinDimpler);
AddEntry('JinEyesClosed', @CreateJinEyesClosed);
AddEntry('JinHumanoidMinus1', @CreateJinHumanoidMinus1);
AddEntry('JinHumanoidMinus2', @CreateJinHumanoidMinus2);
AddEntry('JinInnerBrowRaiser', @CreateJinInnerBrowRaiser);
AddEntry('JinJawDrop', @CreateJinJawDrop);
AddEntry('JinLidDroop', @CreateJinLidDroop);
AddEntry('JinLidTightener', @CreateJinLidTightener);
AddEntry('JinLipCornerDepressor', @CreateJinLipCornerDepressor);
AddEntry('JinLipCornerPuller', @CreateJinLipCornerPuller);
AddEntry('JinLipFunneler', @CreateJinLipFunneler);
AddEntry('JinLipPressor', @CreateJinLipPressor);
AddEntry('JinLipPuckerer', @CreateJinLipPuckerer);
AddEntry('JinLipsPart', @CreateJinLipsPart);
AddEntry('JinLipStretcher', @CreateJinLipStretcher);
AddEntry('JinLipSuck', @CreateJinLipSuck);
AddEntry('JinLipTightener', @CreateJinLipTightener);
AddEntry('JinLOA1', @CreateJinLOA1);
AddEntry('JinLOA1RigidBody', @CreateJinLOA1RigidBody);
AddEntry('JinLOA4_1', @CreateJinLOA4_1);
AddEntry('JinLOA4_3', @CreateJinLOA4_3);
AddEntry('JinLOA4_4', @CreateJinLOA4_4);
AddEntry('JinLOA4_5', @CreateJinLOA4_5);
AddEntry('JinLOA4_6', @CreateJinLOA4_6);
AddEntry('JinLOA4Animated', @CreateJinLOA4Animated);
AddEntry('JinLOA4', @CreateJinLOA4);
AddEntry('JinLOA4_scaled1_Final', @CreateJinLOA4_scaled1_Final);
AddEntry('JinLOA4scaled1joe06c', @CreateJinLOA4scaled1joe06c);
AddEntry('JinLowerLipDepressor', @CreateJinLowerLipDepressor);
AddEntry('JinMouthStretch', @CreateJinMouthStretch);
AddEntry('JinNasolabialDeepener', @CreateJinNasolabialDeepener);
AddEntry('JinNoseWrinkler', @CreateJinNoseWrinkler);
AddEntry('JinOuterBrowRaiser', @CreateJinOuterBrowRaiser);
AddEntry('JinScaledV2L1LOA4Markers11eJoe2Demo5SkinNoSkin2', @CreateJinScaledV2L1LOA4Markers11eJoe2Demo5SkinNoSkin2);
AddEntry('JinScaledV2L1LOA4Markers11eJoe2Demo5SkinNoSkin3', @CreateJinScaledV2L1LOA4Markers11eJoe2Demo5SkinNoSkin3);
AddEntry('JinScaledV2L1LOA4OnlyMarkers11g', @CreateJinScaledV2L1LOA4OnlyMarkers11g);
AddEntry('JinScaledV2L1LOA4Sites07f', @CreateJinScaledV2L1LOA4Sites07f);
AddEntry('JinScaledV2L1LOA4Sites08e', @CreateJinScaledV2L1LOA4Sites08e);
AddEntry('JinScaledV2L1LOA4Sites10h', @CreateJinScaledV2L1LOA4Sites10h);
AddEntry('JinSkeletonAndOneMeshToBeScaled4', @CreateJinSkeletonAndOneMeshToBeScaled4);
AddEntry('JinSlit', @CreateJinSlit);
AddEntry('JinSquint', @CreateJinSquint);
AddEntry('JinUpperLidRaiser', @CreateJinUpperLidRaiser);
AddEntry('JinUpperLipRaiser', @CreateJinUpperLipRaiser);
AddEntry('JinWink', @CreateJinWink);
AddEntry('JoeDemo5JoeSkin5a', @CreateJoeDemo5JoeSkin5a);
AddEntry('JoeDemo5JoeSkin5_Final', @CreateJoeDemo5JoeSkin5_Final);
AddEntry('JoeExample', @CreateJoeExample, @RegisterJoeExampleScripts, @DetachJoeExampleScripts);
AddEntry('JoeHAnimKick1a_Final', @CreateJoeHAnimKick1a_Final);
AddEntry('JoeKickAnimation', @CreateJoeKickAnimation);
AddEntry('JoeKick', @CreateJoeKick);
AddEntry('JoeSkeletonSkinSite', @CreateJoeSkeletonSkinSite);
AddEntry('JoeSkeletonSkinSiteSaluteWalk', @CreateJoeSkeletonSkinSiteSaluteWalk);
AddEntry('JoeSkinTexcoordDisplacerKick', @CreateJoeSkinTexcoordDisplacerKick);
AddEntry('JoeSkinTexcoordDisplacerKickUpdate2', @CreateJoeSkinTexcoordDisplacerKickUpdate2);
AddEntry('JohnJoint20', @CreateJohnJoint20);
AddEntry('JohnJoint2', @CreateJohnJoint2);
AddEntry('JohnJoint', @CreateJohnJoint);
AddEntry('JointCoordinateAxes', @CreateJointCoordinateAxes);
AddEntry('jumpcut_loadurl', @Createjumpcut_loadurl);
AddEntry('KoreanCharacter01Jin', @CreateKoreanCharacter01Jin);
AddEntry('KoreanCharacter02Chul', @CreateKoreanCharacter02Chul);
AddEntry('KoreanCharacter03Hyun', @CreateKoreanCharacter03Hyun);
AddEntry('KoreanCharacter04Young', @CreateKoreanCharacter04Young);
AddEntry('KoreanCharacter05Ju', @CreateKoreanCharacter05Ju);
AddEntry('KoreanCharacter06Ga', @CreateKoreanCharacter06Ga);
AddEntry('KoreanCharacter07No', @CreateKoreanCharacter07No);
AddEntry('KoreanCharacter08Da', @CreateKoreanCharacter08Da);
AddEntry('KoreanCharacter09Ru', @CreateKoreanCharacter09Ru);
AddEntry('KoreanCharacter10Mi', @CreateKoreanCharacter10Mi);
AddEntry('KoreanCharacter11Min', @CreateKoreanCharacter11Min);
AddEntry('KoreanCharacter12Sun', @CreateKoreanCharacter12Sun);
AddEntry('KoreanCharacterMotionAnnexB01Jin', @CreateKoreanCharacterMotionAnnexB01Jin);
AddEntry('KoreanCharacterMotionAnnexC01Jin', @CreateKoreanCharacterMotionAnnexC01Jin);
AddEntry('KoreanCharacterMotionAnnexD01Jin', @CreateKoreanCharacterMotionAnnexD01Jin);
AddEntry('Leif5Final', @CreateLeif5Final);
AddEntry('Leif8Final', @CreateLeif8Final);
AddEntry('Lily5Final', @CreateLily5Final);
AddEntry('Lily8Final', @CreateLily8Final);
AddEntry('LOA1_JumpAnimation', @CreateLOA1_JumpAnimation);
AddEntry('LOA1_KneelAnimation', @CreateLOA1_KneelAnimation);
AddEntry('LOA1_RunAnimation', @CreateLOA1_RunAnimation);
AddEntry('LOA1_StandAnimation', @CreateLOA1_StandAnimation);
AddEntry('LOA1_StopAnimation', @CreateLOA1_StopAnimation);
AddEntry('LOA1_SwimmingFlutterKickAnimation', @CreateLOA1_SwimmingFlutterKickAnimation);
AddEntry('LOA1_WalkAnimation', @CreateLOA1_WalkAnimation);
AddEntry('Lottery', @CreateLottery, @RegisterLotteryScripts, @DetachLotteryScripts);
AddEntry('MainStage', @CreateMainStage);
AddEntry('ManyClocks', @CreateManyClocks);
AddEntry('Marine', @CreateMarine);
AddEntry('MaskAndSnorkel', @CreateMaskAndSnorkel);
AddEntry('MenuJin', @CreateMenuJin, @RegisterMenuJinScripts, @DetachMenuJinScripts);
AddEntry('Menu', @CreateMenu, @RegisterMenuScripts, @DetachMenuScripts);
AddEntry('mirror2', @Createmirror2, @Registermirror2Scripts, @Detachmirror2Scripts);
AddEntry('mirror', @Createmirror, @RegistermirrorScripts, @DetachmirrorScripts);
AddEntry('mobiusCarlson', @CreatemobiusCarlson);
AddEntry('mobiusDon', @CreatemobiusDon);
AddEntry('mobius', @Createmobius);
AddEntry('MultiFacialAnimationMenu', @CreateMultiFacialAnimationMenu, @RegisterMultiFacialAnimationMenuScripts, @DetachMultiFacialAnimationMenuScripts);
AddEntry('MultiTextureDesignPattern', @CreateMultiTextureDesignPattern);
// AddEntry('MultiTextureTeapot', @CreateMultiTextureTeapot);
AddEntry('MyBounce', @CreateMyBounce, @RegisterMyBounceScripts, @DetachMyBounceScripts);
AddEntry('myextrusion', @Createmyextrusion, @RegistermyextrusionScripts, @DetachmyextrusionScripts);
AddEntry('MyLayerSet', @CreateMyLayerSet);
AddEntry('New2TemplateNoBoxes', @CreateNew2TemplateNoBoxes);
AddEntry('New2Template', @CreateNew2Template);
AddEntry('noweb3d', @Createnoweb3d, @Registernoweb3dScripts, @Detachnoweb3dScripts);
AddEntry('ObliqueStrategies', @CreateObliqueStrategies);
AddEntry('OrientationInterpolator', @CreateOrientationInterpolator);
AddEntry('particleballs', @Createparticleballs);
AddEntry('particleflowers', @Createparticleflowers, @RegisterparticleflowersScripts, @DetachparticleflowersScripts);
AddEntry('Pathway', @CreatePathway);
AddEntry('personal', @Createpersonal);
AddEntry('plainflowers', @Createplainflowers);
AddEntry('PoseCollection', @CreatePoseCollection);
AddEntry('pp3', @Createpp3, @Registerpp3Scripts, @Detachpp3Scripts);
AddEntry('qq3', @Createqq3);
AddEntry('rgb_alpha', @Creatergb_alpha);
AddEntry('RotationTests', @CreateRotationTests);
AddEntry('RouteJin', @CreateRouteJin, @RegisterRouteJinScripts, @DetachRouteJinScripts);
AddEntry('rubikFurnace', @CreaterubikFurnace);
AddEntry('rubikOnFire', @CreaterubikOnFire);
AddEntry('rubik', @Createrubik);
AddEntry('rubikPly', @CreaterubikPly);
AddEntry('ScubaTank', @CreateScubaTank);
AddEntry('SheenCloth', @CreateSheenCloth);
AddEntry('SimpleShader', @CreateSimpleShader);
AddEntry('SingleMenuJin', @CreateSingleMenuJin, @RegisterSingleMenuJinScripts, @DetachSingleMenuJinScripts);
// AddEntry('Size2tExample_revision2', @CreateSize2tExample_revision2);
AddEntry('sliders', @Createsliders, @RegisterslidersScripts, @DetachslidersScripts);
AddEntry('x_itesliders', @Createx_itesliders, @Registerx_iteslidersScripts, @Detachx_iteslidersScripts);
AddEntry('freewrlsliders', @Createfreewrlsliders, @RegisterfreewrlslidersScripts, @DetachfreewrlslidersScripts);
AddEntry('SmokeTestProgramOutputCanonical', @CreateSmokeTestProgramOutputCanonical, @RegisterSmokeTestProgramOutputCanonicalScripts, @DetachSmokeTestProgramOutputCanonicalScripts);
AddEntry('SmokeTestProgramOutput_CommandLine', @CreateSmokeTestProgramOutput_CommandLine, @RegisterSmokeTestProgramOutput_CommandLineScripts, @DetachSmokeTestProgramOutput_CommandLineScripts);
AddEntry('SmokeTestProgramOutput_CommandLineUnzipped', @CreateSmokeTestProgramOutput_CommandLineUnzipped, @RegisterSmokeTestProgramOutput_CommandLineUnzippedScripts, @DetachSmokeTestProgramOutput_CommandLineUnzippedScripts);
// AddEntry('SmokeTestProgramOutput_JavaExport', @CreateSmokeTestProgramOutput_JavaExport, @RegisterSmokeTestProgramOutput_JavaExportScripts, @DetachSmokeTestProgramOutput_JavaExportScripts);
AddEntry('SmokeTestProgramOutput_MeshLabImport', @CreateSmokeTestProgramOutput_MeshLabImport);
AddEntry('SmokeTestProgramOutput', @CreateSmokeTestProgramOutput, @RegisterSmokeTestProgramOutputScripts, @DetachSmokeTestProgramOutputScripts);
AddEntry('SmokeTestProgramOutput_ReloadedDOM', @CreateSmokeTestProgramOutput_ReloadedDOM, @RegisterSmokeTestProgramOutput_ReloadedDOMScripts, @DetachSmokeTestProgramOutput_ReloadedDOMScripts);
AddEntry('SmokeTestProgramOutputTidy_CommandLine', @CreateSmokeTestProgramOutputTidy_CommandLine, @RegisterSmokeTestProgramOutputTidy_CommandLineScripts, @DetachSmokeTestProgramOutputTidy_CommandLineScripts);
AddEntry('SmokeTestProgramOutputTidy', @CreateSmokeTestProgramOutputTidy, @RegisterSmokeTestProgramOutputTidyScripts, @DetachSmokeTestProgramOutputTidyScripts);
AddEntry('SpatialAudioCameraAnimation', @CreateSpatialAudioCameraAnimation);
AddEntry('sphereflowers', @Createsphereflowers);
AddEntry('SplitChannels', @CreateSplitChannels);
AddEntry('SquawLOD023', @CreateSquawLOD023);
AddEntry('StandardHumanoidNoSegSite', @CreateStandardHumanoidNoSegSite);
AddEntry('StandardHumanoid', @CreateStandardHumanoid);
AddEntry('StringArrayEncodingExamples', @CreateStringArrayEncodingExamples);
AddEntry('Teapot', @CreateTeapot);
// AddEntry('temp_exiInputTransformed', @Createtemp_exiInputTransformed, @Registertemp_exiInputTransformedScripts, @Detachtemp_exiInputTransformedScripts);
AddEntry('text3shapes', @Createtext3shapes, @Registertext3shapesScripts, @Detachtext3shapesScripts);
AddEntry('TextExamples', @CreateTextExamples);
AddEntry('ThreeDTexture', @CreateThreeDTexture);
AddEntry('ThreeInARow', @CreateThreeInARow);
AddEntry('Tongue', @CreateTongue);
AddEntry('TouchMe', @CreateTouchMe);
AddEntry('TransformKids', @CreateTransformKids);
AddEntry('Trebuchet', @CreateTrebuchet, @RegisterTrebuchetScripts, @DetachTrebuchetScripts);
AddEntry('Tufani5Final', @CreateTufani5Final);
AddEntry('Tufani8Final', @CreateTufani8Final);
AddEntry('TufaniAnimated', @CreateTufaniAnimated);
// AddEntry('variationalflowers2', @Createvariationalflowers2, @Registervariationalflowers2Scripts, @Detachvariationalflowers2Scripts);
AddEntry('variationalflowers', @Createvariationalflowers, @RegistervariationalflowersScripts, @DetachvariationalflowersScripts);
AddEntry('ViewFrustumExample', @CreateViewFrustumExample);
AddEntry('ViewFrustumPrototype', @CreateViewFrustumPrototype);
AddEntry('x3dconnector', @Createx3dconnector, @Registerx3dconnectorScripts, @Detachx3dconnectorScripts);
AddEntry('x3dconnectorProto', @Createx3dconnectorProto, @Registerx3dconnectorProtoScripts, @Detachx3dconnectorProtoScripts);
AddEntry('x3domflowers', @Createx3domflowers);
{ OUT OF MEMORY
AddEntry('YehudiMenuJin', @CreateYehudiMenuJin, @RegisterYehudiMenuJinScripts, @DetachYehudiMenuJinScripts);
}
end;

procedure TSceneSlideshow.ShowIndex(const Index: Integer);
var
  Count: Integer;
  RootNode: TX3DRootNode;
  CamPos, CamDir, CamUp, CamGravityUp: TVector3;
begin
  CamPos := TVector3.Zero;
  CamDir := Vector3(0, 0, -1);
  CamUp := Vector3(0, 1, 0);
  CamGravityUp := Vector3(0, 1, 0);
  Count := Length(FEntries);
  if Count = 0 then Exit;

  FCurrentIndex := ((Index mod Count) + Count) mod Count;
  FElapsed := 0.0;

  if FCurrentScene <> nil then
  begin
    { Unhook script notifications BEFORE the scene (and its Script nodes) die. }
    if Assigned(FCurrentDetach) then FCurrentDetach();
    FCurrentDetach := nil;
    FViewport.Items.Remove(FCurrentScene);
    FreeAndNil(FCurrentScene);
  end;

  RootNode := FEntries[FCurrentIndex].CreateRoot();
  FCurrentScene := TCastleScene.Create(Application);
  FCurrentScene.Load(RootNode, true); // Scene takes ownership of RootNode
  FViewport.Items.Add(FCurrentScene);
  FViewport.Items.MainScene := FCurrentScene;
  { FCurrentScene.AutoAnimation := 'idle'; // which animation to run }
  if Assigned(FEntries[FCurrentIndex].RegisterScripts) then
    FEntries[FCurrentIndex].RegisterScripts(FCurrentScene);
  FCurrentDetach := FEntries[FCurrentIndex].DetachScripts;
  FCurrentScene.ProcessEvents := True;
  FCurrentScene.PreciseCollisions := True;

  { Fallback view if a scene has no Viewpoint and an empty bounding box,
    then let AssignDefaultCamera frame the loaded scene. }
  if not FCurrentScene.BoundingBox.IsEmpty then
    CameraViewpointForWholeScene(
      FCurrentScene.BoundingBox,
      2,     // WantedDirection: 0 = X, 1 = Y, 2 = Z
      1,     // WantedUp:        0 = X, 1 = Y, 2 = Z
      False, // WantedDirectionPositive: False for -Z
      True,  // WantedUpPositive:        True for +Y
      CamPos, CamDir, CamUp, CamGravityUp
    );
  FViewport.Camera.SetWorldView(CamPos, CamDir, CamUp);

  if FCurrentScene.BoundingBox.IsEmptyOrZero then
    FViewport.AssignDefaultCamera;

  WritelnLog('Slideshow', Format('[%d/%d] %s | BBox: %s', [
    FCurrentIndex + 1, Count, FEntries[FCurrentIndex].Name,
    FCurrentScene.BoundingBox.ToString]));

  UpdateLabel;
end;

procedure TSceneSlideshow.UpdateLabel;
var
  Remaining: Single;
  Status: String;
begin
  if (FLabel = nil) or (FCurrentIndex < 0) then Exit;
  Remaining := SceneViewDuration - FElapsed;
  if Remaining < 0 then Remaining := 0;
  if FPaused then
    Status := 'PAUSED'
  else
    Status := Format('%.1fs', [Remaining]);
  FLabel.Caption := Format('[%d/%d] %s (%s)  [Space: Pause | Left/Right: Prev/Next]', [
    FCurrentIndex + 1, Length(FEntries), FEntries[FCurrentIndex].Name, Status]);
end;

procedure TSceneSlideshow.Update(const SecondsPassed: Single;
  var HandleInput: Boolean);
begin
  inherited;
  if Length(FEntries) = 0 then Exit;

  if FCurrentIndex < 0 then
  begin
    ShowIndex(0);
    Exit;
  end;

  if not FPaused then
  begin
    FElapsed := FElapsed + SecondsPassed;
    if FElapsed >= SceneViewDuration then
    begin
      ShowIndex(FCurrentIndex + 1);
      Exit;
    end;
  end;

  UpdateLabel;
end;

function TSceneSlideshow.Press(const Event: TInputPressRelease): Boolean;
begin
  Result := inherited;
  if Result then Exit;

  if Event.IsKey(keySpace) then
  begin
    FPaused := not FPaused;
    UpdateLabel;
    Exit(True);
  end;
  if Event.IsKey(keyArrowRight) or Event.IsKey(keyN) then
  begin
    ShowIndex(FCurrentIndex + 1);
    Exit(True);
  end;
  if Event.IsKey(keyArrowLeft) or Event.IsKey(keyP) then
  begin
    ShowIndex(FCurrentIndex - 1);
    Exit(True);
  end;
end;

{ One-time initialization of resources. }
procedure ApplicationInitialize;
begin
  { Adjust container settings for a scalable UI (adjusts to any window size in a smart way). }
  EnableBlockingDownloads := true;
  Application.MainWindow.Container.LoadSettings('castle-data:/CastleSettings.xml');

  { Build the 3D world: Window -> Viewport -> Scene -> prototype nodes. }
  Viewport := TCastleViewport.Create(Application);
  Viewport.FullSize := true;
  Application.MainWindow.Controls.InsertFront(Viewport);

  { Mouse navigation: drag to rotate the view, wheel to zoom.
    Navigation is now simply a child of the viewport. }
  Viewport.InsertFront(TCastleExamineNavigation.Create(Application));

  { Ground for the shadows to fall on: a flat slab whose top face is at y = -0.5,
    exactly where the bottoms of the unit cubes are. }
  Ground := TCastleBox.Create(Application);
  Ground.Size := Vector3(20, 0.2, 20);
  Ground.Translation := Vector3(0, -0.6, 0);
  Ground.Color := Vector4(0.7, 0.7, 0.7, 1);
  { Viewport.Items.Add(Ground); }

  { Directional light shining down and slightly sideways. }
  Light := TCastleDirectionalLight.Create(Application);
  Light.Direction := Vector3(-0.3, -1, -0.5);
  Light.Color := Vector3(1, 1, 1);
  Light.Shadows := UseShadows;
  Viewport.Items.Add(Light);
  WritelnLog('BoxEm', 'Light direction: ' + Light.Direction.ToString);

  { Fill light attached to the camera (a "headlight", as in CGE examples),
    so whatever faces the camera is lit even if the world light is off. }
  Viewport.Camera.Add(TCastleDirectionalLight.Create(Application));

  { Create views (see https://castle-engine.io/views ). }
  {$region 'Castle View Creation'}
  // The content here may be automatically updated by CGE editor.
  ViewPSAI := TViewPSAI.Create(Application);
  {$endregion 'Castle View Creation'}

  Application.MainWindow.Container.View := ViewPSAI;

  { Overlay label and 4-second alphabetical slideshow controller.
    Added after setting Container.View so it stays on top across view changes. }
  SceneLabel := TCastleLabel.Create(Application);
  SceneLabel.Anchor(hpLeft, 10);
  SceneLabel.Anchor(vpBottom, 10);
  SceneLabel.Color := White;
  Application.MainWindow.Controls.InsertFront(SceneLabel);

  Slideshow := TSceneSlideshow.Create(Application, Viewport, SceneLabel);
  Application.MainWindow.Controls.InsertFront(Slideshow);
end;

initialization
  { This initialization section configures:
    - Application.OnInitialize
    - Application.MainWindow
    - determines initial window size

    You should not need to do anything more in this initialization section.
    Most of your actual application initialization (in particular, any file reading)
    should happen inside ApplicationInitialize.

    Do NOT call Application.Run here: the platform-specific program file
    (pascalsai_standalone.dpr) does that after this unit is initialized. }

  Application.OnInitialize := @ApplicationInitialize;

  { Create the window. Without this, Application.MainWindow is nil. }
  Window := TCastleWindow.Create(Application);
  Application.MainWindow := Window;

  { Optionally, adjust window fullscreen state and size at this point.
    Examples:

    Run fullscreen:

      Window.FullScreen := true;

    Run in a 600x400 window:

      Window.FullScreen := false; // default
      Window.Width := 600;
      Window.Height := 400;

    Run in a window taking 2/3 of screen (width and height):

      Window.FullScreen := false; // default
      Window.Width := Application.ScreenWidth * 2 div 3;
      Window.Height := Application.ScreenHeight * 2 div 3;

    Note that some platforms (like mobile) ignore these window sizes.
  }

  { Handle command-line parameters like --fullscreen and --window.
    By doing this last, you let user to override your fullscreen / mode setup. }
  Application.MainWindow.ParseParameters;
end.
