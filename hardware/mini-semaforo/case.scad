// Teams Presence – compact 3-LED traffic-light enclosure
// Starting dimensions for ESP32 DevKit V1 / ESP32-WROOM-32D 30-pin boards.
// Check your exact board and LED dimensions before printing.
$fn = 64;
part = "body"; // "body" or "lid"

board_w = 28.0;
board_l = 52.0;
wall = 2.0;
body_w = 42;
body_l = 82;
body_h = 25;
led_d = 5.0;
led_pitch = 6.5;
lid_t = 2.0;
usb_w = 12.0;
usb_h = 7.0;

module rounded_box(x,y,z,r=3) {
  hull() for (sx=[-1,1], sy=[-1,1])
    translate([sx*(x/2-r), sy*(y/2-r), 0]) cylinder(h=z,r=r);
}

module body() {
  difference() {
    rounded_box(body_w,body_l,body_h,4);
    // Hollow interior; top remains open for fitting the board and wiring.
    translate([0,0,wall])
      rounded_box(body_w-2*wall,body_l-2*wall,body_h,3);
    // USB connector opening on the rear short side.
    translate([0,body_l/2-wall/2,wall+3.5])
      cube([usb_w,wall+2,usb_h],center=true);
    // Three 5 mm LED apertures on the front vertical face.
    for (i=[-1:1])
      translate([0,-body_l/2-0.1,12+i*led_pitch])
        rotate([90,0,0]) cylinder(h=wall+1,d=led_d+0.25);
    // Lid screw clearance holes in the corner bosses.
    for (x=[-15,15], y=[-35,35])
      translate([x,y,body_h-5]) cylinder(h=6,d=2.2);
  }
  // ESP32 support rails on the floor; board sits flat.
  for (x=[-board_w/2-1,board_w/2+1])
    translate([x,3,wall]) cube([2,board_l-4,2],center=true);
}

module lid() {
  difference() {
    rounded_box(body_w,body_l,lid_t,4);
    for (x=[-15,15], y=[-35,35])
      translate([x,y,-0.5]) cylinder(h=lid_t+1,d=2.2);
  }
}

if (part=="lid") lid();
else body();
