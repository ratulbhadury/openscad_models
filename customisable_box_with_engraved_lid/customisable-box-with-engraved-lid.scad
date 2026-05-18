// Forked from:
// https://www.thingiverse.com/thing:189264 by @Arvin

// Also inspired by:
// https://makerworld.com/en/models/14225 by @MadMax3D

// License: CC-Attribution

/* [Box Variables] */
boxLength=60; // [10:0.1:250]
boxWidth=200; // [10:0.1:250]
boxHeight=35; // [10:0.1:250]

// lidColor = "#80C070"; // color
lidColor = "#FFFFFF"; // color
boxColor = "#FFFFFF"; // color
lidContent = "text"; // [text,png,svg]
rotateLidContent = true; // true;
// Notch in the lid
withNotch=true;//true;//[true:false]

/* [ Other Dimensions ] */
cornerRadius=5; // [0:0.1:10]
wallThickness=2; // [0.8:0.05:10]
bottomThickness=2; // [0.8:0.05:10]
lidThickness=4; // [0.8:0.05:10]
lidIndentation=2;

/* [ Text Options ] */
text="Ronav";
textFont="Dancing Script:style=Regular"; //font
textSize=30; // [5:1:50]
textDepth=1.5; // [0.4:0.05:10]

/* [ PNG Options] */
// !Avoid using complicating image!
pngFile = "default.png";
pngScale = [0.15, 0.15, 0.02]; //[0:0.01:1]

/* [ SVG Options] */
svgFile = "default.svg";
svgThickness=2; // [0.4:0.05:10]
svgScale = 0.3; //[0.01:0.1:50]


/* [Others] */
lidEdgeThickness=0.5;
topClearance=0.2;

/* HIDDEN */
plateWidth = 235;
plateHeight = 240;

function strtolower(string) = 
  chr([for(s=string) let(c=ord(s)) c<91 && c>64 ?c+32:c]);

function needsSeparation() = 
    let(
        // Check if colors are different
        colorsDifferent = (strtolower(lidColor) != strtolower(boxColor)),
        
        // Calculate actual dimensions when parts are together
        totalWidth = (boxLength > boxWidth) 
            ? boxLength : 2*boxLength,  
            
        totalHeight = (boxLength > boxWidth) 
            ? 2*boxWidth : boxWidth,
            
        // Check if parts fit on single plate
        doesntFit = (totalWidth > plateWidth || totalHeight > plateHeight)
    )
    colorsDifferent || doesntFit;

module mw_plate_1() {
    if (needsSeparation()) {
        showLid(true);
    } else {
        showBox(false);
        showLid(false);
    }
}

module mw_plate_2() {
    if (needsSeparation()) {
        showBox(true);
    }
}

module mw_assembly_view() {
	translate([0, 0, boxHeight - lidThickness]) showLid(true);
	showBox(true);
}

module showLid(separate=false, showContent=true){
    echo("The current topClearance is", topClearance);
    lidLength = boxLength-wallThickness-topClearance;
    echo("The current lidLength is", lidLength);
    lidWidth = boxWidth-2*wallThickness-2*topClearance;
    echo("The current lidWidth is", lidWidth);
    
    translateX = separate ? -lidLength/2 : 
                (boxLength>boxWidth) ? -boxLength/2 : (-2*wallThickness);
    translateY = separate ? lidWidth/2 :
                (boxLength>boxWidth) ? (-2*wallThickness) : wallThickness-boxWidth/2;
    echo("The current translateX is", translateX);
    echo("The current translateY is", translateY);
    
    translate ([translateX, translateY, 0]) 
    * roundBoxLid(l=lidLength,
                w=lidWidth,
                h=lidThickness,
                et=lidEdgeThickness,
                r=cornerRadius-wallThickness,
                dynamicPos=!separate,
                showContent);
}

module showBox(separate=false){
    color(boxColor) {
        translateX = separate ? boxLength/2 :
                    (boxLength>boxWidth) ? -boxLength/2 : 0;
        translateY = separate ? -boxWidth/2 :
                    (boxLength>boxWidth) ? 0 : -boxWidth/2;

        translate([translateX , translateY, 0])
        round_box(l=boxLength,
                w=boxWidth,
                h=boxHeight,
                bt=bottomThickness,
                wt=wallThickness,
                lt=lidThickness,
                r=cornerRadius);
    }
}

module round_box(l=40,w=30,h=30,bt=2,wt=2,tc=0.2,lt=2,r=5){
	difference() { 
		round_cube_spherical_lower_corners(l=l,w=w,h=h-lt,r=r);
        
        // translate ([wt, wt, bt]) round_cube_spherical_lower_corners(l=l-wt*2,w=w-wt*2,h=h,r=r-wt);
        translate ([wt, wt, bt]) round_cube_spherical_lower_corners(l=l-wt*2,w=w-wt*2,h=h,r=r-wt);
        
	}
    
	% roundBoxRim();
	
    //use a second box rim to support the lid
	// translate ([0, 0, -lidThickness]) roundBoxRim();
}

module roundBoxRim(l=boxLength,
				   w=boxWidth,
				   h=boxHeight,
				   et=lidEdgeThickness,
				   r=cornerRadius,
				   wt=wallThickness,
				   lt=lidThickness)
{
	difference() { 
		translate ([0, 0, h-lt]) round_cube(l=l,w=w,h=lt,r=r);
        
        // uncomment for a lid to slide in using the longer edge
        // translate ([wt+lt,wt+lt-et*2,h-lt-0.1]) round_cube(l=l*2, w=w-2*(wt+lt)+4*et, h=lt+0.2, r=r-wt+lt);
        
        // uncomment for a lid to slide in using the shorter edge
		// translate ([wt+lt, wt+lt-et*2, h-lt-0.1])
        translate ([wt+lt-et*2, wt+lt-et*2, h-lt-0.1]) round_cube(l=l-2*(wt+lt)+4*et,w=w*2,h=lt+0.2,r=r);

		//subtract out a lid to make the ledge
        // translate ([wt, w+2*wt, h-lt]) roundBoxLid(l=l-(2*wt),w=w+wt,h=lt+0.1,et=lidEdgeThickness,r=r-wt,notch=false, dynamicPos=false, showContent=false);
   
	}                       
}

module generateLidContent() {
	if (lidContent=="text")
		// linear_extrude(height = textThickness) text(text, size = textSize, font = textFont, halign = "center", valign = "center");
        engraved_text(height=textDepth, engraved_text=text);
	else if (lidContent=="png")
		scale([pngScale[0], pngScale[1], pngScale[2]])
				surface(file = pngFile, center = true, invert = false);
	else
		scale(svgScale, svgScale, svgScale)
				linear_extrude(height = svgThickness / svgScale) import(file = svgFile, center = true);
}

module engraved_text(height, engraved_text) {
    for (i=[10:-0.01:0]){
        translate([0,0,-i]) linear_extrude(height) offset(-i) text(engraved_text, size = textSize, font = textFont, halign = "center", valign = "center");
    }
}

module roundBoxLid(l=40, w=30, h=3, et=0.5, r=5, notch=withNotch, dynamicPos=false, showContent=true){
	translateX = dynamicPos ? (boxLength > boxWidth ? l : 0) : l;
	translateY = dynamicPos ? (boxLength > boxWidth ? 0 : w) : 0;
    echo("The current l is", l);
    echo("The current wallThickness is", wallThickness);
    echo("The current lidLength is", l);
    echo("The current translateX is", translateX);
    echo("The current translateY is", translateY);

    pullOutNotchLength = l * 0.3;
	color(lidColor) translate ([translateX, translateY, 0]) 
	rotate (a = [0, 0, 180]){ 
		
        difference(){
            round_cube(l=l,w=w,h=h,r=r);
            
            //slice angled edges off but leave an edge(et) greater than zero
            translate ([-1, w, et]) rotate (a = [45, 0, 0])  cube (size = [l+2, h*2, h*2]); 
            translate ([l, -1, et]) rotate (a = [45, 0, 90]) cube (size = [w+2, h*2, h*2]); 
            
            // uncomment below line for lid that slides along shorter edge
            // translate ([-1, 0, et]) rotate (a = [45, 0, 0])  cube (size = [l+2, h*2, h*2]); 
            
            // uncomment below line for lid that slides along longer edge
            translate ([0, -1, et]) rotate (a = [45, 0, 90]) cube (size = [w+2, h*2, h*2]); 
            
            // 
            if (notch==true && showContent==true){
                tr = 6;
                notchPos = 0;
                translate([pullOutNotchLength+l/2-pullOutNotchLength/2, (2*tr)+wallThickness, h-lidIndentation+1.1]) rotate([0,0,90]) pillNotch(thumbR=5, notchLength=pullOutNotchLength, notchHeight=2);
            }
            
            translate([ l / 2, w / 2, h-textDepth+0.1]) {
            if (showContent){
                    if (rotateLidContent)
                    rotate([ 0, 0, -90 ])
                    generateLidContent();
                else
                    generateLidContent();
                }
            }
        }
		
		// notch below the lid
        undersideNotchLength = lidLength*0.3;
        translate([l/2-undersideNotchLength/2, (2*wallThickness), 0]) rotate([ 90, 0, 90 ]) linear_extrude(undersideNotchLength) lid_notch_2d(3);
	}
}

module lid_notch_2d(lid_notch_height = 1.5) {
    
    translate([-0.295, 1]) difference() {
        offset(0.5) polygon([[0, 0],
                [lid_notch_height, -lid_notch_height],
                [2*lid_notch_height, 0]]);

        translate([-1, -1]) square([8, 2]);         
    }     
    
} 

module thumbNotch(
	thumbR=12/2,
	angle=72,
	notchHeight=2)
{
	size=10*thumbR;

	rotate([0,0,90])
	difference(){
		translate([0,
				  (thumbR*sin(angle)-notchHeight)/tan(angle),
				   thumbR*sin(angle)-notchHeight])
		rotate([angle,0,0])
		cylinder(r=thumbR,h=size,$fn=30);

		translate([-size,-size,0])
		cube(size*2);
	}
}

module pillNotch(
	thumbR=10,
    notchLength=30,
	notchHeight=2)
{
    hull() {// 
        translate ([-thumbR, thumbR, 0]) cylinder(r1=thumbR-2.5,r2=thumbR, h=notchHeight,$fn=30, center=true);
        translate ([0, notchLength-(2*thumbR), 0]) translate ([-thumbR, thumbR, 0]) cylinder(r1=thumbR-2.5,r2=thumbR,h=notchHeight,$fn=30, center=true);
    }
}

// creates a cuboid with rounded corners
module round_cube(l=40,w=30,h=20,r=5, $fn=30){
	hull () { 
		translate ([r, r, 0]) cylinder (h = h, r=r);
        translate ([l-r, r, 0]) cylinder (h = h, r=r);
		translate ([r, w-r, 0]) cylinder (h = h, r=r);
		translate ([l-r,w-r, 0]) cylinder (h = h, r=r);
		
	}
}

module round_cube_spherical_lower_corners(l=40,w=30,h=20,r=5, $fn=30){
	hull () {
        // lower quarter-spherical corners
        translate([r, r, r]) rotate([180, 0, -90]) rounded_corner(r);
        translate([l-r, r, r]) rotate([180, 90, 90]) rounded_corner(r);
        translate([r, w-r, r]) rotate([180, 90, -90]) rounded_corner(r);
        translate([l-r, w-r, r]) rotate([180, 0, 90]) rounded_corner(r);
        
        // upper quarter-circular corners
        circle_linear_extrude = 5;
        translate([r, r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
        translate([l-r, r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
        translate([r, w-r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
        translate([l-r, w-r, h-circle_linear_extrude]) linear_extrude(5) circle(r);
    }
}

module rounded_corner(corner_radius) {
    intersection() {
       sphere(corner_radius, $fn=50);
       cube(corner_radius);
    }
}

module rounded_corner_subtraction(corner_radius) {
    difference() {
        cube(corner_radius);
        sphere(corner_radius, $fn=50);
    }
}

// mw_plate_1();
* round_cube(l=boxLength, w=boxWidth, h=boxHeight, r=cornerRadius);
// thumbNotch();
// thumbNotch(thumbR=12/2,angle=72,notchHeight=1.5);

// showLid();
// showBox(separate=true);


* round_box(l=boxLength,
          w=boxWidth,
          h=boxHeight,
          bt=bottomThickness,
          wt=wallThickness,
          lt=lidThickness,
          r=cornerRadius);

* roundBoxRim();

* round_cube_spherical_lower_corners(
    l=boxLength,
    w=boxWidth,
    h=boxHeight,
    r=cornerRadius
);

showLid(separate=false, showContent=false);
