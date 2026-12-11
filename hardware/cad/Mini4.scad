// SPDX-License-Identifier: MIT
// Functions use drawing/layout coordinates (front y=0, hand side y=D).
// Final assembly exports map to right-handed CAD: (x,D-y,z). User side is CAD y=0.
include <dimensions.scad>
part="assembly";
// Printable: top, base, knob, controller-retainer, switch-retainer, coupon.
// Review: assembly, exploded, internal, top-world, bottom, front, keycaps, electronics,
// encoder-model, switch-model, insulation, feet. The last group is envelope-only.
$fn=96;
eps=.02;
module rr(w,d,h,r) {
    hull() for(x=[r,w-r]) for(y=[r,d-r]) translate([x,y,0]) cylinder(r=r,h=h);
}
module outer() {
    // Bottom is a 45 degree print-friendly chamfer; upper round-over is unchanged.
    hull() {
        translate([base_chamfer,base_chamfer,0]) rr(W-2*base_chamfer,D-2*base_chamfer,.005,R-base_chamfer);
        translate([0,0,base_chamfer]) rr(W,D,H-edge_r-base_chamfer,R);
        for(a=[0:15:90]) let(z=edge_r*(1-cos(a)),inset=edge_r*(1-sin(a)))
            translate([inset,inset,H-z-.005]) rr(W-2*inset,D-2*inset,.005,R-inset);
    }
}
module body_slice(z,h) {
    intersection() {
        outer();
        if(z==0) hull() {
            rr(W,D,seam-.16,R);
            translate([.16,.16,seam-.005]) rr(W-.32,D-.32,.005,R-.16);
        } else hull() {
            translate([.16,.16,seam]) rr(W-.32,D-.32,.005,R-.16);
            translate([0,0,seam+.16]) rr(W,D,H-seam-.16,R);
        }
    }
}
module inner_void(z,h) {
    translate([wall,wall,z]) rr(W-2*wall,D-2*wall,h,R-wall);
}
module window(w,h,depth,r) {
    // X/Z rounded rectangle; extrudes toward +Y from its exterior face.
    translate([-w/2,0,-h/2]) rotate([-90,0,0]) translate([0,-h,0]) rr(w,h,depth,r);
}
module usb_cut() {
    translate([usb_x,-.1,usb_z]) window(usb_w,usb_h,3.3,usb_r);
    // Controlled entry break, derived from the aperture so the two stay in step.
    hull() {
        translate([usb_x,-.12,usb_z]) window(usb_w+2*usb_chamfer,usb_h+2*usb_chamfer,.03,usb_r+usb_chamfer);
        translate([usb_x,usb_chamfer+.05,usb_z]) window(usb_w,usb_h,.03,usb_r);
    }
    translate([usb_x,.85,usb_z]) window(11.2,5.8,3,1.9);
    // Blind relief for the actual board lip: does not break through the front face.
    translate([module_x-9.3,1.15,7.15]) cube([18.6,2.8,2.05]);
}
module switch_cut() {
    translate([switch_x,-.1,10.5]) window(5.6,3.3,3.1,.75);
    hull() {
        translate([switch_x,-.12,10.5]) window(6.2,3.9,.03,1.05);
        translate([switch_x,.35,10.5]) window(5.6,3.3,.03,.75);
    }
    translate([switch_x-4.85,1.4,8.6]) cube([9.7,4.3,4.2]);
}
module pilot(p,z,h,d=1.7) {translate([p[0],p[1],z]) cylinder(d=d,h=h);}
module ledge_ring() {
    // Continuous shallow ramp grows from the floor/wall, eliminating the former flat shelf.
    difference() {
        union() {
            translate([wall+.25,wall+.25,seam-.1]) difference() {
                rr(W-2*wall-.5,D-2*wall-.5,1.3,R-wall);
                translate([1,1,-eps]) rr(W-2*wall-2.5,D-2*wall-2.5,1.4,R-wall-1);
            }
            difference() {
                translate([wall-.1,wall-.1,floor_z-.1]) rr(W-2*wall+.2,D-2*wall+.2,seam-floor_z+.1,R-wall+.1);
                hull() {
                    translate([wall,wall,floor_z-.11]) rr(W-2*wall,D-2*wall,.01,R-wall);
                    translate([wall+1.25,wall+1.25,seam]) rr(W-2*wall-2.5,D-2*wall-2.5,.01,R-wall-1);
                }
            }
        }
        for(p=mounts) pilot(p,seam-1,3,7);
    }
}
module shield_post(x,y) {
    translate([x,y,floor_z-.1]) cylinder(d=pet_post_d,h=pet_z-floor_z+.1);
    // Wider downward root, tapering to the straight post before the battery bottom.
    translate([x,y,floor_z-.01]) cylinder(d1=pet_post_d+1,d2=pet_post_d,h=.51);
}
module base_screw_cut(p,print_membrane=false) {
    // Printed variant has a one-layer bridge membrane; clear it before assembly.
    pilot(p,print_membrane?1.4:-eps,12,2.3);
    pilot(p,-eps,1.2+eps,4.4);
}
module battery_features() {
    bx=batt_x-batt_w/2; by=batt_y-batt_d/2;
    // Half-millimetre clearance to pack faces; rear/right opening routes the leads.
    translate([bx-1.3,by-.5,floor_z-.1]) rr(.8,batt_d+1,2,.3);
    translate([bx+batt_w+.5,by-.5,floor_z-.1]) rr(.8,batt_d-4.5,2,.3);
    translate([bx-1.3,by-1.3,floor_z-.1]) rr(batt_w+2.6,.8,2,.3);
    translate([bx-1.3,by+batt_d+.5,floor_z-.1]) rr(batt_w*.65,.8,2,.3);
    // Six supports outside the pack, each with >=0.5 mm lateral clearance.
    for(x=[bx+4,bx+batt_w-4]) for(y=[by-.5-pet_post_d/2,by+batt_d+.5+pet_post_d/2])
        shield_post(x,y);
    for(x=[bx-.5-pet_post_d/2,bx+batt_w+.5+pet_post_d/2])
        shield_post(x,batt_y+1);
}
module base(with_battery_features=true,print_membranes=false) {
    difference() {
        union() {
            difference() {
                body_slice(0,seam);
                inner_void(floor_z,H);
            }
            ledge_ring();
            for(p=mounts) pilot(p,floor_z-.1,10.8-floor_z+.1,4.0);
            for(p=mounts) translate([p[0],p[1],floor_z-.01]) cylinder(d1=6,d2=4,h=1.01);
            if(with_battery_features) battery_features();
        }
        for(p=mounts) base_screw_cut(p,print_membranes);
        // Feet are bonded to the flat underside, avoiding four broad pocket roofs.
    }
}
// EVT0.4: the low-Z side is the photo-visible closure side when the top is upside down.
module controller_supports() {
    difference() {
        union() {
            // Longitudinal pocket walls and broad rear stop, rooted in the top panel.
            for(i=[0,1]) let(x=i==0?ctrl_outer_x[0]:ctrl_inner_x[1])
                translate([x,ctrl_front_y,ctrl_lip_z])
                    cube([1.7,ctrl_rear_outer_y-ctrl_front_y,H-plate-ctrl_lip_z+.1]);
            translate([ctrl_outer_x[0],ctrl_rear_inner_y,ctrl_lip_z])
                cube([ctrl_outer_x[1]-ctrl_outer_x[0],ctrl_rear_outer_y-ctrl_rear_inner_y,H-plate-ctrl_lip_z+.1]);
            // Four seats on the opposite side of the PCB; cavity between them stays hollow.
            for(p=ctrl_pad_centres) translate([p[0]-.85,p[1]-.65,ctrl_seat_z])
                cube([1.7,1.3,H-plate-ctrl_seat_z+.1]);
            // Hard stops meet the cap at z=7.4. Front pair reduce plate cantilever.
            for(p=controller_screws) pilot(p,ctrl_lip_z,H-plate-ctrl_lip_z+.1,4.6);
            // Wide root fillets, grown toward the shell panel for top-down printing.
            for(side=[0,1]) let(x=side==0?ctrl_outer_x[0]:ctrl_outer_x[1])
                hull() {
                    translate([x-.1,8,12]) cube([.2,13,.1]);
                    translate([x-(side==0?.8:0),8,H-plate-.1]) cube([.9,13,.2]);
                }
        }
        // Do not blind or merge the neighbouring case-closure screw hole.
        for(p=mounts) pilot(p,10.9,5.4);
    }
}
module switch_supports() {
    difference() {
        union() {
            for(i=[0,1]) let(x=i==0?sw_outer_x[0]:sw_inner_x[1])
                translate([x,1.9,sw_lip_z]) cube([1.7,sw_rear_outer_y-1.9,H-plate-sw_lip_z+.1]);
            translate([sw_outer_x[0],sw_rear_inner_y,sw_seat_z])
                cube([sw_outer_x[1]-sw_outer_x[0],sw_rear_outer_y-sw_rear_inner_y,H-plate-sw_seat_z+.1]);
            // Ceiling seats bear on fixed case ends, not on slider or terminals.
            for(x=[switch_x-4.5,switch_x+3.1]) translate([x,2.15,sw_seat_z])
                cube([1.4,3.0,H-plate-sw_seat_z+.1]);
            for(p=switch_screws) pilot(p,sw_lip_z,H-plate-sw_lip_z+.1,4.6);
            // Wider roots on the rear bearing wall, without entering key travel.
            hull() {
                translate([sw_outer_x[0],sw_rear_outer_y-.1,sw_seat_z]) cube([sw_outer_x[1]-sw_outer_x[0],.1,.1]);
                translate([sw_outer_x[0],sw_rear_outer_y-.1,H-plate-.1]) cube([sw_outer_x[1]-sw_outer_x[0],.9,.2]);
            }
        }
        // Real JS102011SAQN horizontal gullwing terminals + solder/wire allowance.
        translate([sw_lead_slot_x[0],sw_lead_slot_y[0],sw_lead_slot_z[0]])
            cube([sw_lead_slot_x[1]-sw_lead_slot_x[0],sw_lead_slot_y[1]-sw_lead_slot_y[0],sw_lead_slot_z[1]-sw_lead_slot_z[0]]);
    }
}
module encoder_ribs() {
    translate([enc[0],enc[1],14]) difference() {cylinder(d=24.4,h=2.6);translate([0,0,-.02]) cylinder(d=21.2,h=2.7);}
    translate([enc[0]+10.6,enc[1]-.6,14]) cube([W-wall-(enc[0]+10.6)+.1,1.2,2.6]);
    translate([enc[0]-.6,enc[1]+10.6,14]) cube([1.2,D-wall-(enc[1]+10.6)+.1,2.6]);
    translate([44.8,enc[1]-.6,14]) cube([4.8,1.2,2.6]);
}
module wire_eyelets() {
    for(y=[11,34,47]) translate([44,y,13]) difference() {
        cube([4,2,3.6]);
        translate([2,-.1,1.75]) rotate([-90,0,0]) cylinder(d=2.2,h=2.2);
    }
}
module top() {
    difference() {
        union() {
            difference() {body_slice(seam+seam_gap,H-seam-seam_gap);inner_void(-1,H-plate+1);}
            for(p=mounts) pilot(p,11,H-plate-11+.1,5.4);
            controller_supports();switch_supports();wire_eyelets();encoder_ribs();
        }
        for(p=keys) translate([p[0]-switch_hole/2,p[1]-switch_hole/2,H-plate-.1]) cube([switch_hole,switch_hole,plate+.2]);
        translate([enc[0],enc[1],H-plate-.1]) cylinder(d=encoder_hole,h=plate+.2);
        // No unexplained exposed anti-rotation slot: selected PEC11R is secured with its nut.
        usb_cut();switch_cut();
        // Quiet O / I marks on the front, tied to the battery-switch wiring convention.
        translate([switch_x-5.5,-.01,10.5]) rotate([-90,0,0]) linear_extrude(.19)
            difference() {circle(d=1.45);circle(d=.9);}
        translate([switch_x+5.3,-.01,9.8]) cube([.28,.19,1.4]);
        for(p=mounts) pilot(p,10.9,5.3);
        for(p=controller_screws) pilot(p,ctrl_lip_z-.01,ctrl_screw_blind_end-ctrl_lip_z+.01,ctrl_screw_pilot);
        for(p=switch_screws) pilot(p,sw_lip_z-.01,sw_screw_blind_end-sw_lip_z+.01,sw_screw_pilot);
        for(x=[57.5,60.5]) for(y=[14.5,17.5]) translate([x,y,H-.18]) cylinder(d=.9,h=.3);
    }
}
module controller_retainer() {
    difference() {
        union() {
            translate([module_x-11.2,2.05,ctrl_cap_bottom]) rr(22.4,26.45,ctrl_cap_top-ctrl_cap_bottom,.7);
            for(p=controller_screws) pilot(p,ctrl_cap_bottom,ctrl_cap_top-ctrl_cap_bottom,4.6);
        }
        // Both edge-pad rows remain accessible for vertical wire exits.
        for(x=[module_x-9.35,module_x+6.75]) translate([x,3.6,ctrl_cap_bottom-.1])
            rr(2.6,16.8,2,.45);
        // >=1.25 mm webs separate the side wiring slots from the centre window.
        translate([53.0,4.1,ctrl_cap_bottom-.1]) rr(11.0,15.7,2,.7);
        // Local back-pad notch preserves test-pad access without a thin full-length web.
        translate([52.6,8.9,ctrl_cap_bottom-.1]) rr(3.0,3.7,2,.4);
        // Separate BAT pads at rear-right and centre test pads remain exposed.
        translate([61.35,19.6,ctrl_cap_bottom-.1]) rr(3.9,4.25,2,.4);
        for(p=controller_screws) pilot(p,ctrl_cap_bottom-.1,2,2.2);
        for(p=mounts) pilot(p,ctrl_cap_bottom-.1,2,4.8);
    }
}
module controller_pads() {
    for(p=ctrl_pad_centres) translate([p[0]-ctrl_pad_size[0]/2,p[1]-ctrl_pad_size[1]/2,ctrl_cap_top])
        cube([ctrl_pad_size[0],ctrl_pad_size[1],ctrl_pad_thickness]);
}
module switch_retainer() {
    difference() {
        union() {
            translate([sw_outer_x[0],2.05,sw_cap_bottom]) rr(sw_outer_x[1]-sw_outer_x[0],7.35,sw_cap_top-sw_cap_bottom,.6);
            for(p=switch_screws) pilot(p,sw_cap_bottom,sw_cap_top-sw_cap_bottom,4.6);
            // Removable rear wall permits straight insertion from inside, then forward slide.
            translate([sw_inner_x[0]+sw_rear_stop_side_gap,sw_rear_inner_y,sw_cap_top])
                cube([sw_inner_x[1]-sw_inner_x[0]-2*sw_rear_stop_side_gap,1.7,3.5]);
            for(x=[sw_inner_x[0]+sw_rear_stop_side_gap,sw_lead_slot_x[1]]) hull() {
                translate([x,7.3,8.8]) cube([1.1,2,.1]);
                translate([x,7.3,12.2]) cube([1.1,.1,.1]);
            }
        }
        // Three open-ended slots pass over horizontal pins during vertical cap installation.
        // Remaining rear teeth bear on the switch case and grow directly from the plate.
        for(x=sw_lead_centres_x) translate([x-sw_lead_channel_width/2,5.05,sw_cap_bottom-.1])
            cube([sw_lead_channel_width,5.5,5.2]);
        for(p=switch_screws) pilot(p,sw_cap_bottom-.1,2,2.2);
    }
}
module shaft_socket(h,fit=0) {
    intersection() {cylinder(d=6.15+fit,h=h);translate([-4,-4,-eps]) cube([5.575+fit/2,8,h+2*eps]);}
}
module knob() {
    difference() {
        // Soft top and lower edges, with a smooth band above and below the fine flutes.
        hull() for(a=[0:15:90]) let(z=.65*(1-cos(a)),inset=.65*(1-sin(a)))
            for(level=[z,knob_h-z-.005]) translate([0,0,level]) cylinder(d=knob_d-2*inset,h=.005);
        translate([0,0,-eps]) shaft_socket(socket_depth+.02);
        translate([0,0,-eps]) cylinder(d=nut_clear_d,h=nut_clear_h+.02);
        // 45 degree internal shoulder prints without a 3.3 mm unsupported ledge.
        translate([0,0,nut_clear_h]) cylinder(d1=nut_clear_d,d2=6.15,h=(nut_clear_d-6.15)/2);
        for(a=[0:10:350]) rotate([0,0,a]) translate([knob_d/2+.32,0,.9]) cylinder(d=1.0,h=knob_h-1.8,$fn=24);
    }
}
module coupon() {
    difference() {
        rr(78,52,plate,2);
        for(i=[0:2]) translate([3+i*19,3,-eps]) cube([14+i*.15,14+i*.15,plate+.1]);
        for(i=[0:2]) translate([12+i*19,27,-eps]) cylinder(d=7.0+i*.2,h=plate+.1);
        translate([58,20,-eps]) rr(usb_w,usb_h,plate+.1,usb_r);
        translate([59.5,31,-eps]) rr(5.6,3.3,plate+.1,.75);
        for(i=[0:2]) translate([12+i*19,43,-eps]) cylinder(d=1.6+i*.1,h=plate+.1);
    }
}
module shaft_coupon() {
    difference() {
        rr(46,16,14,1.2);
        for(i=[0:2]) translate([8+i*15,8,-eps]) {
            shaft_socket(12.8, (i-1)*.1);
            cylinder(d=nut_clear_d,h=nut_clear_h+.02);
            translate([0,0,nut_clear_h]) cylinder(d1=nut_clear_d,d2=6.15+(i-1)*.1,h=(nut_clear_d-6.15-(i-1)*.1)/2);
        }
        translate([6,7.8,13.8]) cube([4,.4,.3]);
        translate([23,8,13.8]) difference() {cylinder(d=3,h=.3);cylinder(d=2.2,h=.4);}
        translate([36,7.8,13.8]) cube([4,.4,.3]);
        translate([37.8,6,13.8]) cube([.4,4,.3]);
    }
}
module keycap() {
    // Purchased 1U keycap reference. Hub is lower than skirt and fits inside the MX opening.
    difference() {
        union() {
            difference() {
                hull() {
                    translate([-8.8,-8.8,0]) rr(17.6,17.6,.1,1.3);
                    translate([-9,-9,.65]) rr(18,18,.1,1.5);
                    translate([-7.6,-7.6,7.2]) rr(15.2,15.2,.1,1.9);
                    translate([-7.1,-7.1,7.7]) rr(14.2,14.2,.1,1.7);
                }
                translate([0,0,47]) sphere(r=40,$fn=192);
                hull() {
                    translate([-7.5,-7.5,-.02]) rr(15,15,.1,1);
                    translate([-6.1,-6.1,4.7]) rr(12.2,12.2,.1,1);
                }
            }
            translate([0,0,-1.8]) cylinder(d=6.4,h=7);
        }
        translate([-2.05,-.65,-1.82]) cube([4.1,1.3,4.2]);
        translate([-.65,-2.05,-1.82]) cube([1.3,4.1,4.2]);
    }
}
module mx_model() {
    for(p=keys) translate([p[0],p[1],0]) {
        translate([-7,-7,13]) cube([14,14,5]);
        hull() {translate([-7.8,-7.8,18]) cube([15.6,15.6,.4]);translate([-6.3,-6.3,19.8]) cube([12.6,12.6,.2]);}
        translate([-2,-.6,20]) cube([4,1.2,4.5]);
        translate([-.6,-2,20]) cube([1.2,4,4.5]);
        translate([0,0,9.7]) cylinder(d=4,h=3.3);
        for(q=[[-3.81,-2.54],[2.54,-5.08]]) translate([q[0]-.3,q[1]-.2,9.7]) cube([.6,.4,3.3]);
    }
}
module caps() {
    for(i=[0:3]) let(p=keys[i]) color(i==3?[.70,.31,.21]:[.88,.85,.77]) translate([p[0],p[1],keycap_z]) keycap();
}
module encoder_model() {
    translate([enc[0]-6.25,enc[1]-6.7,10]) cube([12.5,13.4,6.5]);
    translate([enc[0],enc[1],16.5]) cylinder(d=7,h=5);
    translate([enc[0],enc[1],21.5]) cylinder(d=6.1,h=3);
    translate([enc[0],enc[1],24.5]) intersection() {cylinder(d=6.1,h=7);translate([-4,-4,0]) cube([5.45,8,7]);}
    translate([enc[0],enc[1],18]) cylinder(d=12.3,h=.6);
    translate([enc[0],enc[1],18.6]) cylinder(d=12.124,h=2.2,$fn=6);
}
module switch_model() {translate([0,0,.5]) switch_model_raw();}
module switch_model_raw() {
    translate([switch_x-4.5,1.9,8.4]) cube([9,3.6,3.5]);
    translate([switch_x-1.75,-.6,8.75]) cube([1.5,2.5,2.5]);
    for(x=[switch_x-2.5,switch_x,switch_x+2.5]) translate([x-.3,5.5,8.1]) cube([.6,1.7,.3]);
}
module insulation() {translate([batt_x-pet_w/2,batt_y-pet_d/2,pet_z]) rr(pet_w,pet_d,pet_h,pet_r);}
module feet() {for(x=[13,63]) for(y=[7,49]) translate([x-3.5,y-2.5,-feet_drop]) rr(7,5,1.5,1.3);}
module electronics() {translate([module_x-59,module_y-12,0]) import("../参考/XIAO/XIAO-assembly.stl");}
module screw(p,z,length=8) {
    translate([p[0],p[1],z]) {
        difference() {cylinder(d=3.8,h=1.3);translate([-1.1,-.25,-.01]) cube([2.2,.5,.36]);translate([-.25,-1.1,-.01]) cube([.5,2.2,.36]);}
        translate([0,0,1.3]) cylinder(d=2,h=length);
    }
}
module upper_screws() {
    for(p=controller_screws) screw(p,4.7);
    for(p=switch_screws) screw(p,6.2);
}
module case_screws() {for(p=mounts) screw(p,-.1,14);}
module assembly(internal=false,exploded=false) {
    color([.74,.75,.70]) base();
    color([.18,.21,.20]) feet();
    color([.12,.14,.13]) case_screws();
    color([.57,.61,.62]) translate([batt_x-batt_w/2,batt_y-batt_d/2,batt_z]) rr(batt_w,batt_d,batt_h,1);
    color([.8,.84,.8,.55]) insulation();
    translate([0,0,exploded?32:0]) {
        if(!internal) color([.74,.75,.70]) top();
        color([.27,.30,.28]) controller_retainer();
        color([.27,.30,.28]) switch_retainer();
        color([.25,.30,.26]) electronics();
        color([.58,.60,.60]) encoder_model();
        color([.48,.51,.49]) switch_model();
        color([.13,.19,.17]) translate([enc[0],enc[1],knob_bottom]) knob();
        color([.12,.14,.13]) mx_model();
        caps();
        color([.12,.14,.13]) upper_screws();
    }
}
// Local calibration parts are independent of the assembly coordinate frame.
module assembly_frame() {translate([0,D,0]) mirror([0,1,0]) children();}
if(part=="knob") knob();
else if(part=="coupon") coupon();
else if(part=="shaft-coupon") shaft_coupon();
else assembly_frame() {
    if(part=="base") base(true,true);
    else if(part=="base-assembled") base();
    else if(part=="base-space") base(false); // Diagnostic shell for battery-space optimization.
    else if(part=="top") translate([0,0,H]) rotate([180,0,0]) translate([0,-D,0]) top();
    else if(part=="top-world") top();
    else if(part=="controller-fit") translate([0,0,H]) rotate([180,0,0]) translate([0,-D,0])
        intersection() {top();translate([43.9,0,0]) cube([30.1,29,19]);}
    else if(part=="switch-fit") translate([0,0,H]) rotate([180,0,0]) translate([0,-D,0])
        intersection() {top();translate([15.7,0,0]) cube([19.7,10.2,19]);}
    else if(part=="controller-retainer") translate([0,0,7.4]) rotate([180,0,0]) translate([0,-D,0]) controller_retainer();
    else if(part=="switch-retainer") translate([0,0,-sw_cap_bottom]) switch_retainer();
    else if(part=="controller-retainer-world") controller_retainer();
    else if(part=="controller-pads") controller_pads();
    else if(part=="retention-seats") intersection() {top();union() {controller_supports();switch_supports();}}
    else if(part=="shell-without-seats") difference() {top();union() {controller_supports();switch_supports();}}
    else if(part=="switch-retainer-world") switch_retainer();
    else if(part=="keycaps") caps();
    else if(part=="mx-model") mx_model();
    else if(part=="encoder-model") encoder_model();
    else if(part=="switch-model") switch_model();
    else if(part=="insulation") insulation();
    else if(part=="feet") feet();
    else if(part=="case-screws") case_screws();
    else if(part=="upper-screws") upper_screws();
    else if(part=="internal") assembly(true);
    else if(part=="exploded") assembly(false,true);
    else assembly();
}
