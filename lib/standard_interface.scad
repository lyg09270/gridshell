include <standard_dimensions.scad>

// Editable rounded-rectangle sketches; all mating corner centres coincide.
module standard_rounded_profile(size,r,center=true) {
    assert(min(size)>2*r && r>0);
    translate(center ? [0,0] : size/2)
        hull() for(x=[-1,1]) for(y=[-1,1])
            translate([x*(size.x/2-r),y*(size.y/2-r)]) circle(r=r,$fn=64);
}

// Parametric loft between two rounded-rectangle sketch sections.
module standard_profile_loft(z0,z1,size0,r0,size1,r1) {
    e=0.0001;
    assert(z1-z0>2*e);
    hull() {
        translate([0,0,z0]) linear_extrude(height=e)
            standard_rounded_profile(size0,r0);
        translate([0,0,z1-e]) linear_extrude(height=e)
            standard_rounded_profile(size1,r1);
    }
}

// Bearing/root plane Z=0; male points down to -1.5.
module standard_male_interface() {
    union() {
        translate([0,0,-STD_MALE_STRAIGHT])
            linear_extrude(height=STD_MALE_STRAIGHT+STD_JOIN)
                standard_rounded_profile([1,1]*STD_MALE_ROOT_SIZE,STD_MALE_ROOT_RADIUS);
        standard_profile_loft(-STD_MALE_HEIGHT,-STD_MALE_STRAIGHT,
            [1,1]*STD_MALE_TIP_SIZE,STD_MALE_TIP_RADIUS,
            [1,1]*STD_MALE_ROOT_SIZE,STD_MALE_ROOT_RADIUS);
    }
}

// Subtractive female tool: mouth/bearing plane Z=0; floor Z=-1.7.
module standard_female_interface() {
    tip_size=STD_MALE_TIP_SIZE+2*STD_INTERFACE_SIDE_GAP;
    tip_radius=STD_MALE_TIP_RADIUS+STD_INTERFACE_SIDE_GAP;
    union() {
        translate([0,0,-STD_MALE_STRAIGHT])
            linear_extrude(height=STD_MALE_STRAIGHT+STD_JOIN)
                standard_rounded_profile([1,1]*STD_FEMALE_OPENING,STD_FEMALE_RADIUS);
        standard_profile_loft(-STD_MALE_HEIGHT,-STD_MALE_STRAIGHT,
            [1,1]*tip_size,tip_radius,
            [1,1]*STD_FEMALE_OPENING,STD_FEMALE_RADIUS);
        translate([0,0,-STD_FEMALE_DEPTH-STD_JOIN])
            linear_extrude(height=STD_INTERFACE_AXIAL_GAP+STD_JOIN*2)
                standard_rounded_profile([1,1]*tip_size,tip_radius);
    }
}
