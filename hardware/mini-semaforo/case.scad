// Teams Presence – compact 3-LED traffic-light enclosure
// Designed for ESP32 DevKit V1 / ESP32-WROOM-32D 30-pin board and 5 mm LEDs.
// Print body and lid separately. Units: mm.
$fn = 64;

board_w = 28.0;
board_l = 52.0;
board_h = 8.0;
wall = 2.0;
body_w = 42;
body_l = 82;
body_h = 25;
led_d = 5.0;
led_pitch = 12.0;
led_panel_t = 2.0;
usb_w = 12.0;
usb_h = 7.0;
clearance = 0.35;

module rounded_box(x,y,z,r=3) {
  hull() for (sx=[-1,1], sy=[-1,1])
    translate([sx*(x/2-r), sy*(y/2-r), 0]) cylinder(h=z,r=r);
}

module base_shell() {
  difference() {
    rounded_box(body_w,body_l,body_h,4);
    translate([0,0,wall])
      rounded_box(body_w-2*wall,body_l-2*wall,body_h,3);
    // USB opening at the short rear edge
    translate([0,body_l/2-wall/2,wall+2])
      cube([usb_w,wall+2,usb_h],center=true);
    // Front viewing apertures, vertical traffic-light stack
    for (i=[-1:1])
      translate([0,-body_l/2-0.1,body_h-8+i*led_pitch])
        rotate([90,0,0]) cylinder(h=wall+1,d=led_d+0.35);
    // Lid screw holes
    for (x=[-15,15], y=[-35,35])
      translate([x,y,body_h-4]) cylinder(h=6,d=2.2);
  }
  // Internal ESP32 support rails; board lies flat behind the LED panel.
  for (x=[-board_w/2-1,board_w/2+1])
    translate([x,3,wall+1]) cube([2,board_l-4,2.2],center=true);
  // Four board locating posts
  for (x=[-11,11], y=[-19,25])
    translate([x,y,wall]) cylinder(h=3,d=4);
}

module lid() {
  difference() {
    translate([0,0,0]) rounded_box(body_w,body_l,led_panel_t,4);
    // Front panel is a separate flat lid with three LED holes.
    for (i=[-1:1])
      translate([0,-body_l/2+9,led_panel_t/2])
        translate([0,i*led_pitch,0]) cylinder(h=led_panel_t+1,d=led_d+0.25);
    for (x=[-15,15], y=[-35,35])
      translate([x,y,-0.5]) cylinder(h=led_panel_t+1,d=2.2);
  }
}

if (part=="lid") lid();
else base_shell();
