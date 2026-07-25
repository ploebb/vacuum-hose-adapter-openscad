// Siemens vacuum hose snap-fit end fitting (female).
// A sleeve that receives the hose's male spigot; the spigot's spring button
// clicks out through a stadium-shaped window in the wall to lock.
// Reuses the Cen-Tec female connector approach (HoseConnector body +
// centecRoundedCube window), with the Siemens dimensions.

include <../constants.scad>
use <../modules_utility.scad>
use <../modules_pipe.scad>
include <connector_hose.scad>
use <connector_centec.scad>   // reuse centecRoundedCube for the snap window

siemensFemaleVersion = "0.1";
siemensFemaleMeasurement = "inner";
siemensFemaleInnerDiameter = 50.5;    // measured bore that receives the hose spigot
siemensFemaleWallThickness = 3;
siemensFemaleOuterDiameter = siemensFemaleInnerDiameter + siemensFemaleWallThickness*2;
siemensFemaleBodyLength = 40;

// Snap window: two Ø10.5 circles, centres 6.5 apart -> a 17 x 10.5 stadium.
siemensFemalePinHoleWidth = 17;       // circumferential (stadium major axis)
siemensFemalePinHoleHeight = 10.5;    // axial (stadium minor axis)
siemensFemalePinHoleOffset = 4;       // mouth (end face) -> bottom of the window
siemensFemalePinHoleCount = 2;        // number of windows around the circumference (180 apart)
siemensFemaleThumbRecess = true;      // flared scoop around each window to press the release latch

siemensFemaleSettings = ["siemens_female", [
  [iSettingsLength, siemensFemaleBodyLength],
  [iSettingsMeasurement, siemensFemaleMeasurement],
  [iSettingsDiameter, siemensFemaleInnerDiameter],
  [iSettingsWallThickness, siemensFemaleWallThickness],
  [iSettingsTaper, 0],
  [iSettingsVersion, siemensFemaleVersion]
  ]];

connector_siemens_demo = false;

if(connector_siemens_demo && $preview){
  $fn = 64;
  SiemensFemaleConnector(help = true);
}

module SiemensFemaleConnector(
  help = false,
  $fn = 64){

  assert(is_bool(help), str("help must be a boolean. Provided:", help));
  assert(is_num(siemensFemaleInnerDiameter) && siemensFemaleInnerDiameter > 0, str("siemensFemaleInnerDiameter must be a number greater than 0. Provided:", siemensFemaleInnerDiameter));
  assert(is_num(siemensFemaleWallThickness) && siemensFemaleWallThickness > 0, str("siemensFemaleWallThickness must be a number greater than 0. Provided:", siemensFemaleWallThickness));
  assert(is_num(siemensFemaleBodyLength) && siemensFemaleBodyLength > 0, str("siemensFemaleBodyLength must be a number greater than 0. Provided:", siemensFemaleBodyLength));

  innerDiameter = siemensFemaleInnerDiameter;
  wallThickness = siemensFemaleWallThickness;
  length = siemensFemaleBodyLength;
  innerRadius = innerDiameter/2;

  pinHoleWidth = siemensFemalePinHoleWidth;
  pinHoleHeight = siemensFemalePinHoleHeight;
  pinHoleRadius = pinHoleHeight/2;    // fully rounded ends -> stadium
  pinHoleOffset = siemensFemalePinHoleOffset;
  holeCount = siemensFemalePinHoleCount;

  assert(is_num(holeCount) && holeCount >= 1 && floor(holeCount) == holeCount, str("siemensFemalePinHoleCount must be a positive integer. Provided:", holeCount));
  assert(length > pinHoleOffset + pinHoleHeight, str("siemensFemaleBodyLength must be greater than the top of the snap window (", pinHoleOffset + pinHoleHeight, "). Provided:", length));
  assert(pinHoleWidth <= innerDiameter + wallThickness*2, str("pinHoleWidth is too wide for the connector. width=", pinHoleWidth, " outerDiameter=", innerDiameter + wallThickness*2));

  echo("SiemensFemaleConnector", innerDiameter=innerDiameter, length=length, wallThickness=wallThickness, pinHoleWidth=pinHoleWidth, pinHoleHeight=pinHoleHeight, holeCount=holeCount);

  difference(){
    HoseConnector(
      connectorMeasurement = "inner",
      innerStartDiameter = innerDiameter,
      innerEndDiameter = innerDiameter,
      length = length,
      wallThickness = wallThickness,
      chamferLength = 1,
      chamferWidth = 1,
      help = help);

    // Snap window(s) cut through the wall, each with a flared thumb recess on
    // the outer face so the release latch can be pressed (as on the Cen-Tec).
    for(i = [0:holeCount-1])
      rotate([0,0,i*360/holeCount])
      translate([0, innerRadius + wallThickness/2, pinHoleHeight/2 + pinHoleOffset])
      union(){
        //Window through the wall
        rotate([90,0,0])
        centecRoundedCube(
          x = pinHoleWidth,
          y = pinHoleHeight,
          h = wallThickness*2 + fudgeFactor*2,
          r = pinHoleRadius,
          center = true);

        //Thumb recess: funnel that widens toward the outer surface
        if(siemensFemaleThumbRecess)
          translate([0, wallThickness/2, 0])
          rotate([90,0,180])
          centecRoundedCube(
            x = pinHoleWidth,
            y = pinHoleHeight,
            h = wallThickness,
            r1 = pinHoleRadius,
            r2 = (pinHoleRadius + wallThickness)*2,
            center = true);
      }
  }

  HelpTxt("SiemensFemaleConnector",[
    "innerDiameter", innerDiameter,
    "wallThickness", wallThickness,
    "length", length,
    "pinHoleWidth", pinHoleWidth,
    "pinHoleHeight", pinHoleHeight,
    "pinHoleOffset", pinHoleOffset,
    "holeCount", holeCount
    ],help);
}
