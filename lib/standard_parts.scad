/* Grid-foot cups and matching case locators, from editable 2D profiles.
 * Original rugged shell: Stephen Kent, CC BY-SA 4.0; see UPSTREAM.txt.
 */
include <standard_interface.scad>
include <../modules/rugged_box/rugged-box-library.scad>

function rb_color(which) = which=="top" ? "DarkSlateGray" : "DimGray";

// One rounded foot per grid cell, with all four corners matching the unit bore.
module standard_cup_foot() {
    tip=std_cup_tip();
    tip_r=std_cup_tip_radius();
    lead=STD_CUP_BOTTOM_CHAMFER;
    taper_z=STD_CUP_FOOT_TAPER_Z;
    assert(STD_CUP_FOOT_SIDE_GAP>0 && lead>0 && lead<taper_z && tip_r>lead);
    standard_profile_loft(0,lead,std_cup_bottom(),std_cup_bottom_radius(),tip,tip_r);
    translate([0,0,lead-STD_JOIN])
        linear_extrude(height=taper_z-lead+2*STD_JOIN)
            standard_rounded_profile(tip,tip_r);
    // The 45-degree taper meets the lower cup's flat rim at the seating plane.
    standard_profile_loft(taper_z,STD_CUP_BASE_HEIGHT,
        tip,tip_r,std_cup_outer(1,1),STD_CUP_OUTER_RADIUS);
}

module standard_cup(u=1,v=1,h=1) {
    assert(std_integer(u) && std_integer(v) && std_cup_height(h),
        "Cup U/V must be integers; H must be >= 0.5 in steps of 0.5.");
    outer=std_cup_outer(u,v);
    inner=std_cup_inner(u,v);
    inner_floor=std_cup_inner_floor(u,v);
    assert(STD_CUP_STACK_ENGAGEMENT<STD_CUP_BASE_HEIGHT-STD_JOIN);
    assert(STD_CUP_BASE_HEIGHT<inner_floor);
    assert(std_cup_stack_pitch(h)>inner_floor);
    difference() {
        union() {
            for(x=[0:u-1]) for(y=[0:v-1])
                translate([(x+0.5)*STD_U,(y+0.5)*STD_V,0]) standard_cup_foot();
            // Join all feet above the seating plane, leaving the rim channels clear.
            translate([STD_CUP_CLEARANCE/2,STD_CUP_CLEARANCE/2,
                       STD_CUP_BASE_HEIGHT-STD_JOIN])
                linear_extrude(height=std_cup_top(h)-STD_CUP_BASE_HEIGHT+STD_JOIN)
                    standard_rounded_profile(outer,STD_CUP_OUTER_RADIUS,false);
        }
        // One straight cut from the flat floor through the rim.
        translate([STD_CUP_CLEARANCE/2+STD_CUP_WALL,
                   STD_CUP_CLEARANCE/2+STD_CUP_WALL,inner_floor])
            linear_extrude(height=std_cup_top(h)-inner_floor+STD_JOIN)
                standard_rounded_profile(inner,STD_CUP_INNER_RADIUS,false);
    }
}

// The shell floor carries the feet; the ribs sit in the channels between them.
module standard_case_grid_rib(length) {
    a=STD_CASE_GRID_RIB_WIDTH/2;
    assert(a>0);
    translate([0,length/2,0]) rotate([90,0,0])
        linear_extrude(height=length,center=true)
            polygon([[-a,-STD_JOIN],[a,-STD_JOIN],
                [a,STD_CASE_GRID_RIB_STRAIGHT],[0,STD_CASE_GRID_RIB_HEIGHT],
                [-a,STD_CASE_GRID_RIB_STRAIGHT]]);
}

module standard_baseplate(u=4,v=4) {
    assert(std_integer(u) && std_integer(v));
    if(u>1) for(x=[1:u-1])
        translate([x*STD_U,0,0]) standard_case_grid_rib(v*STD_V);
    if(v>1) for(y=[1:v-1])
        translate([u*STD_U,y*STD_V,0]) rotate([0,0,90])
            standard_case_grid_rib(u*STD_U);
}

module standard_lid(u=4,v=4) {
    union() {
        difference() {
            standard_shell_body();
            // The front skirt sweeps inward just before the lid lifts clear of the cup.
            tol=STD_LID_INNER_RELIEF_TOLERANCE;
            relief=STD_LID_FRONT_SWING_RELIEF;
            translate([0,-relief/2,STD_CASE_ROOF+0.4])
                linear_extrude(height=STD_LID_INNER)
                    standard_rounded_profile([std_inner_x(u)+2*tol,std_inner_y(v)+2*tol+relief],
                        STD_CASE_INNER_RADIUS);
        }
        // Same 1.5 mm male profile, mounted on the existing inner roof.
        color(rb_color("top"))
        for(x=[0:u-1]) for(y=[0:v-1])
            translate([(x+0.5-u/2)*STD_U,(y+0.5-v/2)*STD_V,STD_CASE_ROOF])
                mirror([0,0,1]) standard_male_interface();
    }
}

module standard_cup_array(u=4,v=4,h=2,gap=0) {
    for(x=[0:u-1]) for(y=[0:v-1])
        translate([x*(STD_U+gap),y*(STD_V+gap),0]) standard_cup(1,1,h);
}

module standard_case_setup(u=4,v=4,h=2) {
    assert(std_integer(u) && std_integer(v) && std_integer(h));
    rbox(width=std_inner_x(u),length=std_inner_y(v),
        bottom_height=std_case_bottom_inner_height(h,top_hinge_eyelet_position_tolerance),
        top_height=STD_LID_INNER,
        corner_radius=STD_CASE_INNER_RADIUS,edge_chamfer_proportion=0.4,
        lip_seal_type="none",reinforced_corners=false,
        latch_type="clip",latch_count=std_case_latch_count(u),
        top_grip=false,hinge_end_stops=false,handle=false,label=false)
    rbox_size_adjustments(wall_thickness=STD_CASE_STRUCTURAL_WALL,
        lip_thickness=2,rib_width=STD_CASE_RIB_WIDTH,latch_width=STD_CASE_LATCH_WIDTH,
        latch_screw_separation=STD_CASE_LATCH_SCREW_SEPARATION,size_tolerance=0.2,
        clip_latch_radius=STD_CASE_LATCH_RADIUS,clip_latch_grip_length=STD_CASE_LATCH_GRIP_LENGTH,
        clip_latch_open_angle=-150,lid_mount_extension=STD_CASE_LID_MOUNT_EXTENSION)
    children();
}

// Outside-only reliefs: retain the original interior, corner frames, ribs,
// rim, floor/roof and complete hinge/latch mounting regions.
module standard_wall_panel(span,inner_half) {
    depth=STD_CASE_STRUCTURAL_WALL-STD_CASE_WALL;
    ordinary_top=$b_outer_height-$b_lip_thickness*3.5;
    margin=min(1,(ordinary_top-STD_CASE_FLOOR)/4);
    z0=STD_CASE_FLOOR+margin;
    z1=ordinary_top-margin;
    outer=inner_half+STD_CASE_STRUCTURAL_WALL;
    thin=inner_half+STD_CASE_WALL;
    if(depth>0 && span.y-span.x>1 && z1-z0>2*depth)
        translate([span.x,0,0]) rotate([90,0,90])
            linear_extrude(height=span.y-span.x)
                polygon([[outer,z0],[outer+10,z0],[outer+10,z1],
                         [outer,z1],[thin,z1-depth],[thin,z0+depth]]);
}

module standard_shell_body() {
    side_half=$b_inner_length/2-8;
    side_ribs=rb_side_rib_positions();
    keep_rib=6;
    side_spans=[[-side_half,side_ribs[0]-keep_rib],
                [side_ribs[0]+keep_rib,side_ribs[1]-keep_rib],
                [side_ribs[1]+keep_rib,side_half]];
    keep_mount=_front_latch_mount_width()/2+2*$b_rib_width+screw_eyelet_radius+2;
    front_half=min($b_inner_width/2-8,rb_latch_hinge_position()-keep_mount);
    difference() {
        rbox_body();
        for(s=[-1,1]) {
            for(span=side_spans)
                scale([s,1,1]) rotate([0,0,-90])
                    standard_wall_panel(span,$b_inner_width/2);
            // The center of a one-column case carries the latch and hinge.
            if($b_latch_count==2)
                scale([1,s,1])
                    standard_wall_panel([-front_half,front_half],$b_inner_length/2);
        }
    }
}

module standard_bottom(u=4,v=4,h=2,with_cups=false,stacked=false) {
    union() {
        standard_shell_body();
        translate([-u*STD_U/2,-v*STD_V/2,STD_CASE_FLOOR]) standard_baseplate(u,v);
    }
    if(with_cups) {
        layer_h=stacked ? (h==1 ? 0.5 : 1) : h;
        for(level=[0:h/layer_h-1]) {
            cup_z=std_case_cup_origin()+level*std_cup_stack_pitch(layer_h);
            color(level%2 ? "SteelBlue" : "LightSlateGray")
                translate([-u*STD_U/2,-v*STD_V/2,cup_z]) standard_cup_array(u,v,layer_h);
        }
    }
}

module standard_case_part(selected="bottom",u=4,v=4,h=2,with_cups=false,stacked=false) {
    standard_case_setup(u,v,h)
    rbox_part(selected) {
        standard_bottom(u,v,h,with_cups,stacked);
        standard_lid(u,v);
    }
}

module standard_latch(u=4,v=4,h=2) {
    standard_case_setup(u,v,h)
    translate([0,0,_front_latch_width()/2]) rbox_latch();
}

module standard_latch_set(u=4,v=4,h=2,gap=2) {
    for(x=[0:std_case_latch_count(u)-1])
        translate([x*(40+gap),0,0]) standard_latch(u,v,h);
}

module standard_print_layout(u=4,v=4,h=2,gap=2) {
    standard_case_part("bottom",u,v,h);
    translate([std_inner_x(u)+2*(STD_CASE_WALL+2)+8+12,0,0])
        standard_case_part("top",u,v,h);
    translate([0,-std_inner_y(v)/2-40,0]) standard_latch_set(u,v,h,gap);
}
