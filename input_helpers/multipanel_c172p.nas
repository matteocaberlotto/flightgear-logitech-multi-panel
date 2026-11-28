# Current C172P KAP140 follows the aircraft's lowercase property tree.
var kap140Path = "/autopilot/kap140/";
var cessnaAltitude = "/autopilot/internal/target-altitude";
var cessnaVerticalSpeed = "/autopilot/internal/target-climb-rate";
var cessnaHeading = "/autopilot/settings/heading-bug-deg";
var cessnaCourse = "/instrumentation/nav[0]/radials/selected-deg";

var isCessnaKap140 = func() {
    return contains(globals, "c172p")
        and getprop(kap140Path ~ "config/model") == 3
        and getprop(kap140Path ~ "panel/state") != nil;
};

var cessnaCanSetVS = func() {
    return getprop(kap140Path ~ "panel/state") == 6
        and getprop(kap140Path ~ "settings/vertical-mode") == 1;
};

var getCessnaDisplay = func(status, line) {
    var value = nil;
    if (status == "ALT" or status == "VS") {
        if (line == 0 and getprop(kap140Path ~ "panel/state") >= 5) {
            value = getprop(cessnaAltitude);
        } elsif (line == 1 and cessnaCanSetVS()) {
            value = getprop(cessnaVerticalSpeed);
        }
    } elsif (line == 0 and status == "HDG") {
        value = getprop(cessnaHeading);
    } elsif (line == 0 and status == "CRS") {
        value = getprop(cessnaCourse);
    }
    if (value == nil) { return ascii2saitek("     "); }
    if (value < 0) {
        return chr(254) ~ ascii2saitek(sprintf("%04.0f", -value));
    }
    if (status == "HDG" or status == "CRS") {
        return ascii2saitek(sprintf("  %03.0f", value));
    }
    return ascii2saitek(sprintf("%5.0f", value));
};

var adjustCessnaKap140 = func(status, direction) {
    var state = getprop(kap140Path ~ "panel/state");
    if (status == "ALT" and state >= 5) {
        var altitude = getprop(cessnaAltitude);
        if (altitude == nil) { return; }
        setprop(cessnaAltitude, math.clamp(altitude + 100 * direction, -1000, 35000));
        if (state == 6 and getprop(kap140Path ~ "settings/vertical-arm") == 0) {
            setprop(kap140Path ~ "settings/vertical-arm", 2);
        }
    } elsif (status == "VS" and cessnaCanSetVS()) {
        var vs = getprop(cessnaVerticalSpeed);
        if (vs == nil) { return; }
        var adjusted = math.clamp(vs + 100 * direction, -2000, 2000);
        setprop(cessnaVerticalSpeed, adjusted);
        setprop(kap140Path ~ "panel/fpm-old", adjusted);
        setprop(kap140Path ~ "panel/fpm-timer", getprop("/sim/time/elapsed-sec"));
    } elsif (status == "HDG" or status == "CRS") {
        var path = status == "HDG" ? cessnaHeading : cessnaCourse;
        var angle = getprop(path);
        if (angle == nil and status == "HDG") {
            angle = getprop("/orientation/heading-magnetic-deg");
        }
        if (angle == nil) { return; }
        angle = math.round(angle) + direction;
        if (angle >= 360) { angle -= 360; }
        if (angle < 0) { angle += 360; }
        setprop(path, angle);
    }
};

var setCessnaApButton = func(pressed) {
    var button = kap140Path ~ "panel/button-ap";
    if (!pressed) { setprop(button, 0); return; }
    var state = getprop(kap140Path ~ "panel/state");
    if (state < 5 or getprop(kap140Path ~ "roll-axis-fail")
        or getprop(kap140Path ~ "pitch-axis-fail")) { return; }
    setprop(kap140Path ~ "panel/state-old", state);
    var rate = getprop("/autopilot/internal/vert-speed-fpm");
    if (rate != nil) { setprop(cessnaVerticalSpeed, rate); }
    setprop(button, getprop("/sim/time/elapsed-sec"));
};

var getCessnaLEDs = func() {
    if (getprop(kap140Path ~ "panel/state") != 6) { return 0; }
    var lateral = getprop(kap140Path ~ "settings/lateral-mode");
    var armed = getprop(kap140Path ~ "settings/lateral-arm");
    var vertical = getprop(kap140Path ~ "settings/vertical-mode");
    return 1 + (lateral == 2 ? 2 : 0)
        + ((lateral == 3 or armed == 3) ? 4 : 0)
        + (vertical == 2 ? 16 : 0)
        + (vertical == 1 ? 32 : 0)
        + ((lateral == 4 or armed == 4) ? 64 : 0)
        + ((lateral == 5 or armed == 5) ? 128 : 0);
};
