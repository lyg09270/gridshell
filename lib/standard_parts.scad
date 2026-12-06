/* Shallow-interface cups and case adapter, generated from editable 2D profiles.
 * Original rugged shell: Stephen Kent, CC BY-SA 4.0; see UPSTREAM.txt.
 */
include <standard_interface.scad>
include <../modules/rugged_box/rugged-box-library.scad>

function rb_color(which) = which=="top" ? "DarkSlateGray" : "DimGray";

module standard_cup(u=1,v=1,h=1) {
    assert(std_integer(u) && std_integer(v) && std_cup_height(h),
        "Cup U/V must be integers; H must be >= 0.5 in steps of 0.5.");
    outer=std_cup_outer(u,v);
    inner=std_cup_inner(u,v);
    mouth=std_cup_mouth(u,v);
    transition=STD_CUP_MOUTH_WALL-STD_CUP_WALL;
    mouth_z=std_cup_top(h)-STD_CUP_MOUTH_DEPTH;
    body_top=mouth_z-transition;
    assert(transition>=0 && body_top>STD_CUP_INNER_FLOOR);
    difference() {
        union() {
            translate([STD_CUP_CLEARANCE/2,STD_CUP_CLEARANCE/2,STD_MALE_HEIGHT])
                linear_extrude(height=h*STD_H)
                    standard_rounded_profile(outer,STD_CUP_OUTER_RADIUS,false);
            for(x=[0:u-1]) for(y=[0:v-1])
                translate([(x+0.5)*STD_U,(y+0.5)*STD_V,STD_MALE_HEIGHT])
                    standard_male_interface();
        }
        // 1.0 mm body walls and flat 1.2 mm floor.
        translate([STD_CUP_CLEARANCE/2+STD_CUP_WALL,
                   STD_CUP_CLEARANCE/2+STD_CUP_WALL,STD_CUP_INNER_FLOOR])
            linear_extrude(height=body_top-STD_CUP_INNER_FLOOR+STD_JOIN)
                standard_rounded_profile(inner,STD_CUP_INNER_RADIUS,false);
        // A short 45-degree transition preserves the 39.1/R2.8 mating mouth.
        if(transition>0) translate([u*STD_U/2,v*STD_V/2,0])
            standard_profile_loft(body_top,mouth_z,inner,STD_CUP_INNER_RADIUS,
                mouth,STD_CUP_MOUTH_RADIUS);
        translate([STD_CUP_CLEARANCE/2+STD_CUP_MOUTH_WALL,
                   STD_CUP_CLEARANCE/2+STD_CUP_MOUTH_WALL,mouth_z-STD_JOIN])
            linear_extrude(height=STD_CUP_MOUTH_DEPTH+2*STD_JOIN)
                standard_rounded_profile(mouth,STD_CUP_MOUTH_RADIUS,false);
    }
}

module standard_baseplate(u=4,v=4) {
    assert(std_integer(u) && std_integer(v));
    difference() {
        translate([0,0,-STD_JOIN])
            linear_extrude(height=STD_FEMALE_DEPTH+STD_JOIN)
                standard_rounded_profile([u*STD_U,v*STD_V],STD_CUP_OUTER_RADIUS,false);
        for(x=[0:u-1]) for(y=[0:v-1])
            translate([(x+0.5)*STD_U,(y+0.5)*STD_V,STD_FEMALE_DEPTH])
                standard_female_interface();
    }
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
                translate([0,0,level*STD_H]) standard_cup_array(u,v,1);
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
