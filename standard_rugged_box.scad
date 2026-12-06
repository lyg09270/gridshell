/* Standard rugged case: open in OpenSCAD 2023+ / development snapshot.
 * Model name describes the usable grid/stacking class, not the outer shell bbox.
 * Default: 4U4V2H (168 x 168 x 50 mm nominal), 6 x M3x30 screws.
 */
include <lib/standard_parts.scad>

/* [Output] */
part = "assembly"; // [assembly,closed,cup_stack,box,lid,latch,latches_2,cups,print_layout]
show_cups = true;

/* [Integer case size] */
case_u = 4; // [2:1:8]
case_v = 4; // [1:1:8]
case_h = 2; // [1:1:8]

/* [Print layout] */
print_gap = 2;

/* [Hidden] */
$fa=6;
$fs=0.4;
model=std_model(case_u,case_v,case_h);
assert(case_u>=2,"The two-latch case requires U >= 2.");
assert(print_gap>0);
assert(len([for(p=["assembly","closed","cup_stack","box","lid","latch","latches_2","cups","print_layout"]) if(p==part) p])==1,"Unknown output part.");
echo(model=model,nominal_mm=[case_u*STD_U,case_v*STD_V,case_h*STD_H],
    cavity_xy_mm=[std_inner_x(case_u),std_inner_y(case_v)],
    cup_to_case_gap_per_side_mm=STD_CASE_GAP);

if(part=="box") standard_case_part("bottom",case_u,case_v,case_h);
else if(part=="lid") standard_case_part("top",case_u,case_v,case_h);
else if(part=="latch") standard_latch();
else if(part=="latches_2") for(x=[0:1]) translate([x*(40+print_gap),0,0]) standard_latch();
else if(part=="cups") standard_cup_array(case_u,case_v,case_h,print_gap);
else if(part=="print_layout") standard_print_layout(case_u,case_v,case_h,print_gap);
else if(part=="closed" || part=="cup_stack")
    standard_case_part("assembled_closed",case_u,case_v,case_h,show_cups,part=="cup_stack");
else standard_case_part("assembled_open",case_u,case_v,case_h,show_cups);
