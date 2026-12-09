// Shallow interface standard. All dimensions are millimetres.
STD_REVISION = "grid-cup-v14-compact-latch-m3x30";
STD_U = 42;
STD_V = 42;
STD_H = 25; // Foot to rim for one 1H Cup.
STD_CUP_WALL = 1.0;
STD_CUP_BOTTOM_CHAMFER = 0.2;
// Leave one wall thickness of rise above the rim contact for the 45-degree taper.
STD_CUP_STACK_ENGAGEMENT = 1.2;
STD_CUP_BASE_HEIGHT = STD_CUP_STACK_ENGAGEMENT+STD_CUP_WALL;
// Start the perimeter taper early so the foot enters the straight cup bore freely.
STD_CUP_FOOT_SIDE_GAP = 0.2;
STD_CUP_FOOT_TAPER_Z = STD_CUP_STACK_ENGAGEMENT-STD_CUP_FOOT_SIDE_GAP;
STD_CUP_SINGLE_INNER_FLOOR = 2.7;
STD_CUP_FLOOR_ABOVE_FEET = 1.2;
STD_CUP_CLEARANCE = 0.5;
STD_CUP_OUTER_RADIUS = 4;
STD_CUP_INNER_RADIUS = STD_CUP_OUTER_RADIUS-STD_CUP_WALL;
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
STD_CASE_LATCH_WIDTH = 18;
STD_CASE_SCREW_LENGTH = 30;
STD_CASE_RIB_WIDTH = 3.5;
// Extra screw span per side, added to the front latch opening and central hinge.
STD_CASE_LID_MOUNT_EXTENSION = (STD_CASE_SCREW_LENGTH-STD_CASE_LATCH_WIDTH)/2-STD_CASE_RIB_WIDTH;
STD_CASE_LATCH_SCREW_SEPARATION = 16;
STD_CASE_LATCH_RADIUS = 3.9;
STD_CASE_LATCH_GRIP_LENGTH = 8;
STD_CASE_GAP = 0.5; // Per-side clearance between the cup envelope and case wall.
STD_CASE_INNER_RADIUS = 2.2;
STD_CASE_GRID_RIB_WIDTH = 1.5;
STD_CASE_GRID_RIB_STRAIGHT = 0.5;
STD_CASE_GRID_RIB_HEIGHT = STD_CASE_GRID_RIB_STRAIGHT+STD_CASE_GRID_RIB_WIDTH/2;
STD_LID_INNER = 10;
// Clearance for the retained lid bosses to swing past an offset cup rim.
STD_CUP_TO_LID_ROOF_GAP = 1.1;
STD_LID_FRONT_SWING_RELIEF = 0.9;
STD_LID_INNER_RELIEF_TOLERANCE = 0.05;
STD_JOIN = 0.001;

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
function std_cup_tip() = std_cup_inner(1,1)-[2,2]*STD_CUP_FOOT_SIDE_GAP;
function std_cup_tip_radius() = STD_CUP_INNER_RADIUS-STD_CUP_FOOT_SIDE_GAP;
function std_cup_bottom() = std_cup_tip()-[2,2]*STD_CUP_BOTTOM_CHAMFER;
function std_cup_bottom_radius() = std_cup_tip_radius()-STD_CUP_BOTTOM_CHAMFER;
function std_cup_inner_floor(u,v) = u==1 && v==1 ? STD_CUP_SINGLE_INNER_FLOOR
    : STD_CUP_BASE_HEIGHT+STD_CUP_FLOOR_ABOVE_FEET;
// Each additional cup contributes only the part above its seating depth.
function std_cup_stack_pitch(h) = h*(STD_H-STD_CUP_STACK_ENGAGEMENT);
function std_cup_top(h) = std_cup_stack_pitch(h)+STD_CUP_STACK_ENGAGEMENT;
function std_inner_x(u) = u*STD_U-STD_CUP_CLEARANCE+2*STD_CASE_GAP;
function std_inner_y(v) = v*STD_V-STD_CUP_CLEARANCE+2*STD_CASE_GAP;
// A one-column case uses one centered front latch and one rear hinge.
function std_case_latch_count(u) = u==1 ? 1 : 2;
function std_case_bearing_z() = STD_CASE_FLOOR;
function std_case_cup_origin() = std_case_bearing_z();
function std_case_bottom_inner_height(h,seam_gap) =
    std_cup_top(h)-STD_LID_INNER-seam_gap+STD_CUP_TO_LID_ROOF_GAP;
function std_closed_height(h,seam_gap=0.1) = std_case_bottom_inner_height(h,seam_gap)
    +STD_LID_INNER+STD_CASE_FLOOR+STD_CASE_ROOF+seam_gap;
function std_lid_boss_to_cup_gap() = STD_CUP_TO_LID_ROOF_GAP-STD_MALE_HEIGHT;
