# The C172P and C182S KAP140 share the lowercase property tree.
var kap140Path = "/autopilot/kap140/";
var cessnaAltitude = "/autopilot/internal/target-altitude";
var cessnaVerticalSpeed = "/autopilot/internal/target-climb-rate";
var cessnaHeading = "/autopilot/settings/heading-bug-deg";
var cessnaCourse = "/instrumentation/nav[0]/radials/selected-deg";

var isC182SKap140 = func() {
    return contains(globals, "c182s")
        and getprop(kap140Path ~ "event/button-ap") != nil
        and getprop(kap140Path ~ "panel/state") != nil;
};

var isCessnaKap140 = func() {
    return isC182SKap140()
        or (contains(globals, "c172p")
            and getprop(kap140Path ~ "config/model") == 3
            and getprop(kap140Path ~ "panel/state") != nil);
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
    if (status == "ALT" and state == 4 and isC182SKap140()) {
        # A native knob event clears the initial barometer prompt.
        setprop(kap140Path ~ "event/knob-inner", direction);
    } elsif (status == "ALT" and state >= 5) {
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
    if (isC182SKap140()) {
        setprop(kap140Path ~ "event/button-ap", pressed);
        return;
    }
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

var setCessnaModeButton = func(mode, pressed) {
    if (isC182SKap140()) {
        var button = kap140Path ~ "event/button-" ~ (mode == "vs" ? "alt" : mode);
        # ALT and VS share a cockpit toggle.
        var vertical = getprop(kap140Path ~ "settings/vertical-mode");
        if (pressed and mode == "alt" and vertical != 1) { return; }
        if (pressed and mode == "vs" and vertical != 2) { return; }
        if (getprop(button) != pressed) { setprop(button, pressed); }
        return;
    }

    # Reproduce the operational mode changes of the C172P cockpit XML.
    var button = kap140Path ~ "panel/button-" ~ (mode == "vs" ? "alt" : mode);
    if (!pressed) { setprop(button, 0); return; }
    if (getprop(kap140Path ~ "panel/state") != 6) { return; }
    var settings = kap140Path ~ "settings/";
    var panel = kap140Path ~ "panel/";
    var now = getprop("/sim/time/elapsed-sec");
    var vertical = getprop(settings ~ "vertical-mode");
    if (mode == "alt" and vertical != 1) { return; }
    if (mode == "vs" and vertical != 2) { return; }
    if (mode == "alt") {
        var pressure = getprop("/systems/static-pressure-inhg-selected");
        if (pressure == nil or pressure <= 0) { return; }
        setprop(button, now);
        setprop(settings ~ "vertical-mode", 2);
        setprop(panel ~ "gs-timer", 0);
        setprop("/autopilot/internal/target-pressure", pressure);
        return;
    } elsif (mode == "vs") {
        setprop(button, now);
        setprop(settings ~ "vertical-mode", 1);
        setprop(panel ~ "gs-timer", 0);
        setprop("/autopilot/internal/target-pressure", 0);
        return;
    }
    setprop(button, now);
    var lateral = getprop(settings ~ "lateral-mode");
    var armed = getprop(settings ~ "lateral-arm");
    var fromHdg = getprop(settings ~ "from-hdg");
    if (mode == "hdg") {
        if (lateral == 2 and armed < 3) { lateral = 1; }
        elsif (lateral == 1 and armed < 3) { lateral = 2; }
        elsif (lateral > 2 and lateral < 6) { lateral = fromHdg ? 2 : 1; }
        setprop(settings ~ "lateral-mode", lateral);
        if (lateral < 3) { setprop(settings ~ "from-hdg", 0); }
        setprop(settings ~ "lateral-arm", 0);
        setprop("/autopilot/internal/target-roll-deg", 0);
        setprop("/autopilot/internal/target-intercept-angle", 0);
        setprop(panel ~ "hdg-timer", 0);
    } else {
        var target = mode == "nav" ? 3 : (mode == "apr" ? 4 : 5);
        if (lateral != target) {
            armed = armed == target ? 0 : target;
            setprop(settings ~ "lateral-arm", armed);
        }
        if (!getprop(kap140Path ~ "config/hsi-installed")) {
            if (armed == target and lateral == 2) { setprop(settings ~ "from-hdg", 1); }
            elsif (armed == 0) { setprop(settings ~ "from-hdg", 0); }
            if (armed == target) { setprop(panel ~ "hdg-timer", now); }
        }
        if (armed == 0) { setprop(panel ~ "hdg-timer", 0); }
    }
    setprop(panel ~ "nav-timer", 0);
};

var getCessnaLEDs = func() {
    if (getprop(kap140Path ~ "panel/state") != 6) { return 0; }
    var lateral = getprop(kap140Path ~ "settings/lateral-mode");
    var armed = getprop(kap140Path ~ "settings/lateral-arm");
    var vertical = getprop(kap140Path ~ "settings/vertical-mode");
    return 1 + (lateral == 2 ? 2 : 0)
        + ((lateral == 3 or armed == 3) ? 4 : 0)
        + ((isC182SKap140() and getprop(kap140Path ~ "settings/vertical-arm") == 2) ? 8 : 0)
        + (vertical == 2 ? 16 : 0)
        + (vertical == 1 ? 32 : 0)
        + ((lateral == 4 or armed == 4) ? 64 : 0)
        + ((lateral == 5 or armed == 5) ? 128 : 0);
};
