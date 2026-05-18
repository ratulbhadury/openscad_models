// ================================================================
//  Sliding Lid Box  —  v17  (FINAL)
//  200 × 60 × 40 mm
//
//  Based on v16 (original script verbatim) which confirmed correct
//  groove geometry. Only changes from working v16:
//    lidThickness    = 4    (was 2) — room for engraving
//    lidEdgeThickness = 1.0  (was 0.5) — keeps et/lt ratio = 0.25
// ================================================================

/* [Box Variables] */
boxLength = 200;
boxWidth  =  60;
boxHeight =  44;   // increased from 40 to give groove more room for thicker lid

lidColor        = "#FFFF00";
boxColor        = "#FFFF00";
lidContentColor = "#00AA00";
lidContent      = "text";
rotateLidContent = false;  // text along long dimension
withNotch       = true;

/* [Retention Notch] */
withRetention    = true;
retentionDepth   = 1.0;   // how far tab protrudes below lid underside (mm)
retentionWidth   = 20;    // width of triangular tab
retentionPos     = 8;     // distance from open/entry end (closer to edge now)

/* [ Other Dimensions ] */
cornerRadius    = 5;
wallThickness   = 2;
bottomThickness = 2;
lidThickness    = 4;      // thicker for engraving (was 2)

/* [Others] */
lidEdgeThickness = 1.0;   // et/lt ratio kept at 0.25 (was 0.5 for lt=2)
topClearance     = 0.2;

/* [ Text Options ] */
text      = "Ronav";
textFont  = "Dancing Script:style=Regular";
textSize  = 15;
textThickness = 0.6;

$fn = 48;

// ── Original script verbatim from here ─────────────────────────

module showLid(separate=false){
    lidLength = boxLength-wallThickness-topClearance;
    lidWidth  = boxWidth-2*wallThickness-2*topClearance;
    
    translateX = separate ? -lidLength/2 : 
                (boxLength>boxWidth) ? -boxLength/2 : (-2*wallThickness);
    translateY = separate ? lidWidth/2 :
                (boxLength>boxWidth) ? (-2*wallThickness) : wallThickness-boxWidth/2;
    
    translate([translateX, translateY, 0]) 
        roundBoxLid(l=lidLength, w=lidWidth, h=lidThickness,
                    et=lidEdgeThickness, r=cornerRadius-wallThickness,
                    dynamicPos=!separate, showContent=true);
}

module showBox(separate=false){
    color(boxColor) {
        translateX = separate ? -boxLength/2 :
                    (boxLength>boxWidth) ? -boxLength/2 : 0;
        translateY = separate ? -boxWidth/2 :
                    (boxLength>boxWidth) ? 0 : -boxWidth/2;
        translate([translateX, translateY, 0])
            round_box(l=boxLength, w=boxWidth, h=boxHeight,
                      bt=bottomThickness, wt=wallThickness,
                      lt=lidThickness, r=cornerRadius);
    }
}

module round_box(l=40,w=30,h=30,bt=2,wt=2,tc=0.2,lt=2,r=5){
    difference() { 
        round_cube_spherical_lower_corners(l=l, w=w, h=h-lt, r=r);
        translate([wt, wt, bt]) 
            round_cube_spherical_lower_corners(l=l-wt*2, w=w-wt*2, h=h, r=r-wt);
    }
    roundBoxRim();
    translate([0, 0, -wt]) roundBoxRim();
}

module roundBoxRim(l=boxLength, w=boxWidth, h=boxHeight,
                   et=lidEdgeThickness, r=cornerRadius,
                   wt=wallThickness, lt=lidThickness) {
    difference() { 
        translate([0, 0, h-lt]) 
            round_cube(l=l, w=w, h=lt, r=r);

        translate([wt+lt, wt+lt-et*2, h-lt-0.1]) 
            round_cube(l=l*2, w=w-2*(wt+lt)+4*et, h=lt+0.2, r=r-wt+lt);

        // subtract lid to make the ledge
        translate([wt, w-wt, h-lt-0.1])
            roundBoxLid(l=l*2, w=w-2*wt, h=lt+0.1,
                        tc=0.0, et=lidEdgeThickness,
                        r=r-wt, notch=false, showContent=false);
    }
}

module generateLidContent() {
    linear_extrude(height=textThickness)
        text(text, size=textSize, font=textFont,
             halign="center", valign="center");
}

module roundBoxLid(l=40, w=30, h=3, et=0.5, r=5,
                   tc=topClearance, notch=withNotch,
                   dynamicPos=false, showContent=true) {
    translateX = dynamicPos ? (boxLength > boxWidth ? l : 0) : l;
    translateY = dynamicPos ? (boxLength > boxWidth ? 0 : w) : 0;

    translate([translateX, translateY, 0]) 
    rotate([0, 0, 180]) { 
        color(lidColor)
            difference() {
                union() {
                    round_cube(l=l, w=w, h=h, r=r);
                    // Retention tab on underside (protrudes downward from Z=0)
                    if (withRetention)
                        translate([l - retentionPos, w/2, 0])
                            retentionTab();
                }
                translate([-1,  0, et]) rotate([45,0,0])  cube([l+2, h*2, h*2]); 
                translate([-1,  w, et]) rotate([45,0,0])  cube([l+2, h*2, h*2]); 
                translate([0, -1, et]) rotate([45,0,90]) cube([w+2, h*2, h*2]); 
                if (notch) {
                    pullOutNotchLength = w * 0.5;  // scale with width since it runs along Y
                    translate([l - 5, w/2 - pullOutNotchLength/2, h+0.001]) 
                        rotate([0,0,0])  // no rotation - pill runs along Y naturally
                            pillNotch(thumbR=5, notchLength=pullOutNotchLength, notchHeight=h-0.5);
                }
                // Engraved text — cut into lid top surface
                if (showContent)
                    translate([l/2, w/2, h - textThickness])
                        if (rotateLidContent)
                            rotate([0, 0, -90])
                                linear_extrude(height=textThickness + 0.1)
                                    text(text, size=textSize, font=textFont,
                                         halign="center", valign="center");
                        else
                            linear_extrude(height=textThickness + 0.1)
                                text(text, size=textSize, font=textFont,
                                     halign="center", valign="center");
            }
    }
}

// Pill-shaped thumb notch (from uploaded file)
module pillNotch(thumbR=10, notchLength=30, notchHeight=2) {
    hull() {
        translate([-thumbR, thumbR, 0]) 
            cylinder(r1=thumbR-2.5, r2=thumbR, h=notchHeight, $fn=30, center=true);
        translate([0, notchLength-(2*thumbR), 0]) 
            translate([-thumbR, thumbR, 0]) 
                cylinder(r1=thumbR-2.5, r2=thumbR, h=notchHeight, $fn=30, center=true);
    }
}

// FDM-friendly thumb notch — chamfered rectangular scoop, no overhangs
module thumbNotch(thumbR=12/2, angle=72, notchHeight=2) {
    notchWidth = thumbR * 2;    // width of scoop (Y direction)
    notchDepth = thumbR * 0.8;  // how far into lid edge (X direction)
    // Ramp from lid top surface down at 45° — fully self-supporting
    hull() {
        // Top opening (full size at Z=0, i.e. lid top surface)
        translate([-notchDepth/2, -notchWidth/2, -notchHeight])
            cube([notchDepth, notchWidth, 0.01]);
        // Bottom of scoop (smaller, 45° ramp inward)
        translate([-0.01, -notchWidth/4, -0.01])
            cube([0.01, notchWidth/2, 0.01]);
    }
}

// Retention tab on lid underside (triangular - easy to flex past wall edge)
// Extends along Y (width), protrudes downward in Z
module retentionTab() {
    // Create triangle in XZ plane, then extrude along Y
    rotate([90, 0, 0])  // rotate so extrusion goes along Y
        linear_extrude(height=retentionWidth, center=true)
            polygon([
                [-2, 0],                     // left edge at lid bottom (Z=0)
                [2, 0],                      // right edge at lid bottom (Z=0)  
                [0, -retentionDepth]         // tip pointing down (negative Z)
            ]);
}

// Quarter-sphere for rounded bottom corners
module rounded_corner(corner_radius) {
    intersection() {
       sphere(corner_radius, $fn=50);
       cube(corner_radius);
    }
}

// Box with spherical bottom corners, cylindrical top corners
module round_cube_spherical_lower_corners(l=40, w=30, h=20, r=5) {
    hull() {
        // Lower quarter-spherical corners
        translate([r, r, r]) rotate([180, 0, -90]) rounded_corner(r);
        translate([l-r, r, r]) rotate([180, 90, 90]) rounded_corner(r);
        translate([r, w-r, r]) rotate([180, 90, -90]) rounded_corner(r);
        translate([l-r, w-r, r]) rotate([180, 0, 90]) rounded_corner(r);
        
        // Upper quarter-circular corners (regular cylindrical)
        circle_linear_extrude = 5;
        translate([r, r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
        translate([l-r, r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
        translate([r, w-r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
        translate([l-r, w-r, h-circle_linear_extrude]) linear_extrude(circle_linear_extrude) circle(r);
    }
}

module round_cube(l=40, w=30, h=20, r=5) {
    hull() { 
        translate([r,   r,   0]) cylinder(h=h, r=r);
        translate([r,   w-r, 0]) cylinder(h=h, r=r);
        translate([l-r, w-r, 0]) cylinder(h=h, r=r);
        translate([l-r, r,   0]) cylinder(h=h, r=r);
    }
}

// ── Layout ──────────────────────────────────────────────────────
// FDM Print orientation:
//   Box: print upright, open top up — no supports needed
//   Lid: print UPSIDE-DOWN (text face on bed) due to retention tab.
//        45° beveled edges are at the limit for FDM without supports.
//        Should work on most printers but watch for edge sagging.
//        Text prints as raised features on bed (acceptable).
// Box
showBox(true);

// Lid separated — will print upside-down (flip in slicer)
translate([0, boxWidth + 30, 0])
    showLid(true);
