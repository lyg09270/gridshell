/* Grid-foot cups and matching case locators, from editable 2D profiles.
 * Original rugged shell: Stephen Kent, CC BY-SA 4.0; see UPSTREAM.txt.
 */
include <standard_interface.scad>
include <../modules/rugged_box/rugged-box-library.scad>

function rb_color(which) = which=="top" ? "DarkSlateGray" : "DimGray";

// Straight-sided slot closing at one shared V apex at the base top.
// Only the overall cup perimeter is rounded; grid slots have planar faces.
module standard_cup_grid_relief(length) {
    g=STD_CUP_BASE_CHAMFER;
    lead=STD_CUP_BOTTOM_CHAMFER;
    assert(lead>0 && lead<STD_CUP_BASE_STRAIGHT);
    translate([0,length/2,0]) rotate([90,0,0])
        linear_extrude(height=length,center=true)
            polygon([[-g-lead,-STD_JOIN],[g+lead,-STD_JOIN],
                [g+lead,0],[g,lead],
                [g,STD_CUP_BASE_STRAIGHT],[0,STD_CUP_BASE_HEIGHT],
                [-g,STD_CUP_BASE_STRAIGHT],[-g,lead],[-g-lead,0]]);
}

module standard_cup(u=1,v=1,h=1) {
    assert(std_integer(u) && std_integer(v) && std_cup_height(h),
        "Cup U/V must be integers; H must be >= 0.5 in steps of 0.5.");
    outer=std_cup_outer(u,v);
    inner=std_cup_inner(u,v);
    tip=std_cup_tip(u,v);
    tip_r=std_cup_tip_radius();
    lead=STD_CUP_BOTTOM_CHAMFER;
    mouth=std_cup_mouth(u,v);
    mouth_r=std_cup_mouth_radius();
    stop_opening=std_cup_bottom(u,v)-[2,2]*STD_CUP_STOP_OVERLAP;
    stop_r=std_cup_bottom_radius()-STD_CUP_STOP_OVERLAP;
    stop_z=std_cup_stack_pitch(h);
    ramp_height=(inner.x-stop_opening.x)/2;
    ramp_z=stop_z-ramp_height;
    inner_floor=std_cup_floor(u,v);
    assert(tip_r>0 && stop_r>0 && ramp_height>=0 && ramp_z>inner_floor);
    assert(STD_CUP_BASE_STRAIGHT>0 && STD_CUP_BASE_CHAMFER>0);
    assert(abs(STD_CUP_BASE_STRAIGHT+STD_CUP_BASE_CHAMFER-STD_CUP_BASE_HEIGHT)<0.00001);
    assert(STD_CUP_STACK_ENGAGEMENT<=STD_CUP_BASE_STRAIGHT);
    assert(lead>0 && lead<STD_CUP_BASE_STRAIGHT && tip_r>lead);
    assert(mouth.x<outer.x && mouth_r<STD_CUP_OUTER_RADIUS);
    assert(STD_CUP_STOP_OVERLAP>STD_INTERFACE_SIDE_GAP);
    difference() {
        union() {
            // Upper 45-degree chamfer follows the ordinary wall thickness.
            translate([u*STD_U/2,v*STD_V/2,0]) {
                // Lead-in bevel around the complete bottom perimeter.
                standard_profile_loft(0,lead,
                    std_cup_bottom(u,v),std_cup_bottom_radius(),tip,tip_r);
                translate([0,0,lead-STD_JOIN])
                    linear_extrude(height=STD_CUP_BASE_STRAIGHT-lead+2*STD_JOIN)
                        standard_rounded_profile(tip,tip_r);
                standard_profile_loft(STD_CUP_BASE_STRAIGHT,STD_CUP_BASE_HEIGHT,
                    tip,tip_r,outer,STD_CUP_OUTER_RADIUS);
            }
            translate([STD_CUP_CLEARANCE/2,STD_CUP_CLEARANCE/2,
                       STD_CUP_BASE_HEIGHT-STD_JOIN])
                linear_extrude(height=std_cup_top(h)-STD_CUP_BASE_HEIGHT+STD_JOIN)
                    standard_rounded_profile(outer,STD_CUP_OUTER_RADIUS,false);
        }
        // Separate feet at every grid line. Adjacent slopes meet at the base top,
        // with no horizontal ceiling or rounded void between the feet.
        if(u>1) for(x=[1:u-1])
            translate([x*STD_U,-1,0]) standard_cup_grid_relief(v*STD_V+2);
        if(v>1) for(y=[1:v-1])
            translate([u*STD_U+1,y*STD_V,0]) rotate([0,0,90])
                standard_cup_grid_relief(u*STD_U+2);
        // Flat inside floor, with ordinary 1.0 mm walls.
        translate([STD_CUP_CLEARANCE/2+STD_CUP_WALL,
                   STD_CUP_CLEARANCE/2+STD_CUP_WALL,inner_floor])
            linear_extrude(height=ramp_z-inner_floor+STD_JOIN)
                standard_rounded_profile(inner,STD_CUP_INNER_RADIUS,false);
        translate([u*STD_U/2,v*STD_V/2,0]) {
            if(ramp_height>0)
                standard_profile_loft(ramp_z,stop_z,
                    inner,STD_CUP_INNER_RADIUS,stop_opening,stop_r);
            // Straight female mouth matching the lower straight foot.
            translate([0,0,stop_z])
                linear_extrude(height=STD_CUP_STACK_ENGAGEMENT+STD_JOIN)
                    standard_rounded_profile(mouth,mouth_r);
        }
    }
}

// The shell floor carries the feet; these ribs locate them in their V slots.
module standard_case_grid_rib(length) {
    a=STD_CASE_GRID_RIB_WIDTH/2;
    assert(a>0);
    translate([0,length/2,0]) rotate([90,0,0])
        linear_extrude(height=length,center=true)
            polygon([[-a,-STD_JOIN],[a,-STD_JOIN],
                [a,STD_CUP_BASE_STRAIGHT],[0,STD_CASE_GRID_RIB_HEIGHT],
                [-a,STD_CUP_BASE_STRAIGHT]]);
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
        standard_shell_body();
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
    assert(u>=2,"The retained two-latch case requires U >= 2.");
    rbox(width=std_inner_x(u),length=std_inner_y(v),
        bottom_height=h*STD_H,top_height=STD_LID_INNER,
        corner_radius=2,edge_chamfer_proportion=0.4,
        lip_seal_type="none",reinforced_corners=false,
        latch_type="clip",latch_count=2,
        top_grip=false,hinge_end_stops=false,handle=false,label=false)
    rbox_size_adjustments(wall_thickness=STD_CASE_STRUCTURAL_WALL,
        lip_thickness=2,rib_width=4,latch_width=22,
        latch_screw_separation=20,size_tolerance=0.2)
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
    keep_mount=$b_latch_width/2+2*$b_rib_width+screw_eyelet_radius+2;
    front_half=min($b_inner_width/2-8,rb_latch_hinge_position()-keep_mount);
    difference() {
        rbox_body();
        for(s=[-1,1]) {
            for(span=side_spans)
                scale([s,1,1]) rotate([0,0,-90])
                    standard_wall_panel(span,$b_inner_width/2);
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
    if(with_cups)
        translate([-u*STD_U/2,-v*STD_V/2,std_case_cup_origin()]) {
            color("LightSlateGray") standard_cup_array(u,v,stacked ? 1 : h);
            if(stacked) for(level=[1:h-1])
                color(level%2 ? "SteelBlue" : "LightSlateGray")
                translate([0,0,level*std_cup_stack_pitch(1)]) standard_cup_array(u,v,1);
        }
}

module standard_case_part(selected="bottom",u=4,v=4,h=2,with_cups=false,stacked=false) {
    assert(!stacked || h>=2);
    standard_case_setup(u,v,h)
    rbox_part(selected) {
        standard_bottom(u,v,h,with_cups,stacked);
        standard_lid(u,v);
    }
}

module standard_latch() {
    standard_case_setup()
    translate([0,0,(22-2*0.2)/2]) rbox_latch();
}

module standard_print_layout(u=4,v=4,h=2,gap=2) {
    standard_case_part("bottom",u,v,h);
    translate([std_inner_x(u)+2*(STD_CASE_WALL+2)+8+12,0,0])
        standard_case_part("top",u,v,h);
    for(x=[0:1]) translate([x*(40+gap),-std_inner_y(v)/2-40,0]) standard_latch();
}
