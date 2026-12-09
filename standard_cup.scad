// Parametric flat-floor cup. U/V are integers; H starts at 0.5 in 0.5 steps.
include <lib/standard_parts.scad>

/* [Cup size] */
cup_u=1; // [1:1:8]
cup_v=1; // [1:1:8]
cup_h=1; // [0.5:0.5:8]

/* [Hidden] */
$fa=6;
$fs=0.4;
echo(model=std_cup_model(cup_u,cup_v,cup_h),
    nominal_mm=[cup_u*STD_U,cup_v*STD_V,std_cup_top(cup_h)],
    actual_mm=concat(std_cup_outer(cup_u,cup_v),[std_cup_top(cup_h)]),
    stacking_pitch_mm=std_cup_stack_pitch(cup_h),engagement_mm=STD_CUP_STACK_ENGAGEMENT,
    foot_side_gap_mm=STD_CUP_FOOT_SIDE_GAP);
standard_cup(cup_u,cup_v,cup_h);
