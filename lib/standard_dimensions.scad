// Shallow interface standard. All dimensions are millimetres.
STD_REVISION = "shallow-interface-v2-light-walls";
STD_U = 42;
STD_V = 42;
STD_H = 25;
STD_CUP_WALL = 1.0;
STD_CUP_MOUTH_WALL = 1.2;
STD_CUP_MOUTH_DEPTH = 1.7;
STD_CUP_FLOOR = 1.2;
STD_CUP_CLEARANCE = 0.5;
STD_CUP_OUTER_RADIUS = 4;
STD_CUP_INNER_RADIUS = STD_CUP_OUTER_RADIUS-STD_CUP_WALL;
STD_CUP_MOUTH_RADIUS = 2.8;
STD_MALE_HEIGHT = 1.5;
STD_MALE_STRAIGHT = 0.7;
STD_MALE_CHAMFER = 0.8;
STD_MALE_ROOT_SIZE = 38.6;
STD_MALE_TIP_SIZE = 37;
STD_MALE_ROOT_RADIUS = 2.55;
STD_MALE_TIP_RADIUS = 1.75;
STD_FEMALE_DEPTH = 1.7;
STD_FEMALE_OPENING = 39.1;
STD_FEMALE_RADIUS = 2.8;
STD_INTERFACE_SIDE_GAP = 0.25;
STD_INTERFACE_AXIAL_GAP = 0.2;
STD_CASE_WALL = 2.0; // Ordinary panels only; fittings and bearing datums retained.
STD_CASE_STRUCTURAL_WALL = 2.4;
STD_CASE_FLOOR = 2.4;
STD_CASE_ROOF = 2.4;
STD_CASE_GAP = 0.3;
STD_LID_INNER = 10;
STD_JOIN = 0.001;
STD_CUP_INNER_FLOOR = STD_MALE_HEIGHT+STD_CUP_FLOOR;

function std_integer(n) = is_num(n) && n>=1 && n==floor(n);
function std_cup_height(h) = is_num(h) && h>=0.5 && h*2==floor(h*2);
function std_cup_model(u,v,h) =
    assert(std_integer(u) && std_integer(v) && std_cup_height(h),
        "Cup U/V must be integers; H must be >= 0.5 in steps of 0.5.")
    str(u,"U",v,"V",h,"H");
function std_model(u,v,h) =
    assert(std_integer(u) && std_integer(v) && std_integer(h),
        "Case U/V/H must be positive integers.")
    str(u,"U",v,"V",h,"H");
function std_cup_outer(u,v) = [u*STD_U-STD_CUP_CLEARANCE,v*STD_V-STD_CUP_CLEARANCE];
function std_cup_inner(u,v) = std_cup_outer(u,v)-[2,2]*STD_CUP_WALL;
function std_cup_mouth(u,v) = std_cup_outer(u,v)-[2,2]*STD_CUP_MOUTH_WALL;
function std_cup_top(h) = STD_MALE_HEIGHT+h*STD_H;
function std_inner_x(u) = u*STD_U-STD_CUP_CLEARANCE+2*STD_CASE_GAP;
function std_inner_y(v) = v*STD_V-STD_CUP_CLEARANCE+2*STD_CASE_GAP;
function std_case_bearing_z() = STD_CASE_FLOOR+STD_FEMALE_DEPTH;
function std_case_cup_origin() = std_case_bearing_z()-STD_MALE_HEIGHT;
function std_closed_height(h) = h*STD_H+STD_LID_INNER+STD_CASE_FLOOR+STD_CASE_ROOF+0.1;
// Original shell depth retained; roof bosses do not yet reach cup rims.
function std_lid_boss_to_cup_gap() = STD_LID_INNER+0.1-STD_FEMALE_DEPTH-STD_MALE_HEIGHT;
