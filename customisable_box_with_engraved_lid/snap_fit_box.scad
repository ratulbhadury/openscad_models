// ============================================================
//  Parametric Snap-Fit Box & Lid
//  FDM-friendly — no supports needed
//  Units: mm
// ============================================================

/* [Box Dimensions] */
box_length   = 100;   // X
box_width    =  75;   // Y
box_height   =  50;   // Z (body only, not including lid)
wall         =   2.4; // Wall thickness (multiple of 0.4 mm nozzle)
floor_thick  =   1.6; // Bottom floor thickness

/* [Corner Rounding] */
corner_r     =   5;   // Outer corner radius (XY plane)
fn_curve     =  32;   // Smoothness of curves ($fn)

/* [Snap-Fit Parameters] */
snap_h       =   2.0; // Height of snap ledge on box rim
snap_depth   =   0.8; // How far the snap protrusion sticks out
snap_chamfer =   0.4; // Lead-in chamfer on snap (eases assembly)
lid_overlap  =   6.0; // How far lid walls drop down over box

/* [Lid Parameters] */
lid_top_thick =  1.6; // Lid top panel thickness

/* [Label Recess] */
label_recess  =  0.8; // Depth of label recess on lid top
label_margin  =  6.0; // Margin from lid edge to label recess

/* [Print Clearance] */
fit_gap = 0.2;  // Gap between mating parts (adjust for your printer)

// ============================================================
//  Derived values
// ============================================================
$fn = fn_curve;

inner_l = box_length - 2*wall;
inner_w = box_width  - 2*wall;
inner_r = max(corner_r - wall, 1);

lid_l = box_length + 2*fit_gap;   // lid outer = box outer + tiny gap
lid_w = box_width  + 2*fit_gap;
lid_inner_l = box_length - 2*wall + 2*fit_gap - 2*snap_depth;
lid_inner_w = box_width  - 2*wall + 2*fit_gap - 2*snap_depth;

// ============================================================
//  Helper: rounded rectangle prism (XY centred at origin)
// ============================================================
module rr_box(l, w, h, r) {
    r_clamped = min(r, l/2 - 0.01, w/2 - 0.01);
    hull() {
        for (sx = [-1,1], sy = [-1,1])
            translate([sx*(l/2 - r_clamped), sy*(w/2 - r_clamped), 0])
                cylinder(r=r_clamped, h=h);
    }
}

// ============================================================
//  BOX BODY
// ============================================================
module box_body() {
    difference() {
        // Outer shell
        rr_box(box_length, box_width, box_height, corner_r);

        // Hollow interior (leave floor)
        translate([0, 0, floor_thick])
            rr_box(inner_l, inner_w, box_height, inner_r);

        // Snap groove — a channel cut into the top outer wall
        // so the lid snap clicks in from outside
        snap_groove();
    }
}

// ============================================================
//  Snap groove cut into box rim
//  A rectangular channel at the top of the outer wall
// ============================================================
module snap_groove() {
    groove_z = box_height - lid_overlap + snap_h*0.5;
    translate([0, 0, groove_z])
        difference() {
            // Full ring at rim
            rr_box(box_length + 0.02,
                   box_width  + 0.02,
                   snap_h + 0.01, corner_r);
            // Remove interior — leaves a ledge ring
            rr_box(box_length - 2*(wall - snap_depth),
                   box_width  - 2*(wall - snap_depth),
                   snap_h + 0.02, corner_r - wall + snap_depth);
        }
}

// ============================================================
//  LID
// ============================================================
module lid() {
    lid_total_h = lid_top_thick + lid_overlap;

    difference() {
        union() {
            // Top panel
            rr_box(lid_l, lid_w, lid_top_thick, corner_r);

            // Skirt walls that drop down over the box
            translate([0, 0, -lid_overlap + lid_top_thick])
                difference() {
                    rr_box(lid_l, lid_w, lid_overlap, corner_r);
                    // Hollow out inside of skirt
                    translate([0, 0, -0.01])
                        rr_box(lid_inner_l + 2*wall - 2*fit_gap,
                               lid_inner_w + 2*wall - 2*fit_gap,
                               lid_overlap + 0.02,
                               inner_r + fit_gap);
                }

            // Snap bead — protrudes inward on skirt interior
            snap_bead();
        }

        // Label recess on top
        label_recess_cut();
    }
}

// ============================================================
//  Snap bead on lid skirt interior
// ============================================================
module snap_bead() {
    // Position: near bottom of skirt, on inside face
    bead_z = lid_top_thick - lid_overlap + snap_chamfer;

    translate([0, 0, bead_z]) {
        difference() {
            // Bead ring (same profile as groove)
            rr_box(lid_inner_l + 2*wall - 2*fit_gap + 2*snap_depth,
                   lid_inner_w + 2*wall - 2*fit_gap + 2*snap_depth,
                   snap_h, corner_r);
            // Remove centre — leaves a protruding ring
            rr_box(lid_inner_l + 2*wall - 2*fit_gap,
                   lid_inner_w + 2*wall - 2*fit_gap,
                   snap_h + 0.02, inner_r + fit_gap);
        }
    }
}

// ============================================================
//  Label recess on lid top surface
// ============================================================
module label_recess_cut() {
    m  = label_margin;
    rl = lid_l - 2*m;
    rw = lid_w - 2*m;
    rr = max(corner_r - m, 1);

    translate([0, 0, lid_top_thick - label_recess + 0.01])
        rr_box(rl, rw, label_recess + 0.01, rr);
}

// ============================================================
//  RENDER — separated for easy slicing
//  Box at origin; lid placed to the right for a single export.
//  Comment/uncomment as needed.
// ============================================================

// --- Box body ---
box_body();

// --- Lid (offset to the right, printed upside-down on build plate) ---
translate([box_length + 15, 0, lid_top_thick])
    rotate([180, 0, 0])
        lid();
