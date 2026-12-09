/* Standard rugged case: open in OpenSCAD 2023+ / development snapshot.
 * Model name describes the usable grid/stacking class, not the outer shell bbox.
 * Default: 4U4V2H (168 x 168 mm grid, 48.8 mm cup height), 6 x M3x30 screws.
 */
include <lib/standard_parts.scad>

/* [Output] */
part = "assembly"; // [assembly,closed,cup_stack,box,lid,latch,latches,cups,print_layout]
show_cups = true;

/* [Integer case size] */
case_u = 4; // [1:1:8]
case_v = 4; // [1:1:8]
case_h = 2; // [1:1:8]

/* [Print layout] */
print_gap = 2;

/* [Hidden] */
$fa=6;
$fs=0.4;
model=std_model(case_u,case_v,case_h);
assert(print_gap>0);
assert(len([for(p=["assembly","closed","cup_stack","box","lid","latch","latches","latches_2","cups","print_layout"]) if(p==part) p])==1,"Unknown output part.");
echo(model=model,nominal_mm=[case_u*STD_U,case_v*STD_V,std_cup_top(case_h)],
    cavity_xy_mm=[std_inner_x(case_u),std_inner_y(case_v)],
    box_bottom_inner_depth_mm=std_case_bottom_inner_height(case_h,top_hinge_eyelet_position_tolerance),
    cup_to_lid_roof_gap_mm=STD_CUP_TO_LID_ROOF_GAP,
    cup_to_case_gap_per_side_mm=STD_CASE_GAP,
    latch_count=std_case_latch_count(case_u));

if(part=="box") standard_case_part("bottom",case_u,case_v,case_h);
else if(part=="lid") standard_case_part("top",case_u,case_v,case_h);
else if(part=="latch") standard_latch(case_u,case_v,case_h);
// Keep the old name available for CLI callers.
else if(part=="latches" || part=="latches_2") standard_latch_set(case_u,case_v,case_h,print_gap);
else if(part=="cups") standard_cup_array(case_u,case_v,case_h,print_gap);
else if(part=="print_layout") standard_print_layout(case_u,case_v,case_h,print_gap);
else if(part=="closed" || part=="cup_stack")
    standard_case_part("assembled_closed",case_u,case_v,case_h,show_cups,part=="cup_stack");
else standard_case_part("assembled_open",case_u,case_v,case_h,show_cups);
