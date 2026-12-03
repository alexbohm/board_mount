module post(x, y, height, diameter, hole_diameter, nut_size){
    top_height = 2;
    chamfer_height = 1;
    translate([x,y,0]) difference(){
        union(){
            cylinder(height - chamfer_height, diameter/2, diameter/2);
            translate([0,0,height-chamfer_height]) cylinder(chamfer_height, diameter/2, diameter/2 -1);
        }
        union(){
            cylinder(height, hole_diameter/2, hole_diameter/2);
            linear_extrude(height = height-top_height){
                circle(r = nut_size/2, $fn = 6);
            }
        }
    }
}
module post_hole(x, y, height, diameter, hole_diameter, nut_size){
    top_height = 2;
    chamfer_height = 1;
    translate([x,y,0]) linear_extrude(height = height-top_height){
        circle(r = nut_size/2, $fn = 6);
    }
}

module cable_bridge(x,y,z,length=10,width=5,height=5) {
    post_length = 2;
    bridge_height = 2;
    translate([x,y,z]) translate([-(length+post_length*2)/2, -width/2, 0]) union(){
        // Posts.
        translate([0,0,0]) cube([post_length,width,height-bridge_height]);
        translate([length + post_length,0,0]) cube([post_length,width,height-bridge_height]);
        // Top bridge.
        translate([0,0,height-bridge_height]) cube([length+post_length*2,width,bridge_height]);
    }
}


module rounded_rect(width, height, thickness, radius){
linear_extrude(height = thickness){
    hull(){
        translate([0+radius,0+radius,0]) circle(radius);
        translate([width - radius,0 + radius,0]) circle(radius);
        translate([width-radius,height-radius,0]) circle(radius);
        translate([0 + radius,height-radius,0]) circle(radius);
    }
}
}

function gen_post(hole_size, nut_size, post_diameter, post_height, coords) = [hole_size, nut_size, post_diameter, post_height, coords];

// Make cylinders smoother.
$fn = 50;

width = 200;
height = 200;
corner_radius = 5;
bottom_thickness = 1.5;
wall_thickness = 2;
wall_height = 2;
// Tray edge to 0,0.
x_offset = -50;
y_offset = -50;

// List of posts to add to the tray.
posts = [
    gen_post(hole_size = 3, nut_size = 5.5, post_diameter = 8, post_height = 10, coords = [[0,0], [100,0], [0,100], [100,100]]),
];

difference(){
    union(){
        translate([x_offset, y_offset, 0]) difference(){
            rounded_rect(width,height, bottom_thickness+wall_height, corner_radius);
            translate([wall_thickness,wall_thickness,bottom_thickness]) rounded_rect(width - 2*wall_thickness,height - 2*wall_thickness, wall_height, corner_radius-wall_thickness);
        }
        for (post = posts) for(l = post[4]) post(l[0], l[1], post[3], post[2], post[0], post[1]);
    }
    for (post = posts) for(l = post[4]) post_hole(l[0], l[1], post[3], post[2], post[0], post[1]);
}

cable_bridge(-25,0,bottom_thickness);
