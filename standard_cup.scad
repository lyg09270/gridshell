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
    nominal_mm=[cup_u*STD_U,cup_v*STD_V,cup_h*STD_H],stacking_pitch_mm=cup_h*STD_H);
standard_cup(cup_u,cup_v,cup_h);
