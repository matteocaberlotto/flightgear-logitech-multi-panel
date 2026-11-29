# Flight Control Panel bindings for the Octal450 MD-11 family.
var md11Variants = {
    "FDE/MD-11-GE": 1, "FDE/MD-11-PW": 1,
    "FDE/MD-11F-GE": 1, "FDE/MD-11F-PW": 1, "FDE/KMD-11": 1
};
var md11Input = "/it-autoflight/input/";
var md11Output = "/it-autoflight/output/";
var md11Course = "/instrumentation/nav[0]/radials/selected-deg";
var md11Adjustments = {ALT: "altAdjust", HDG: "hdgAdjust", IAS: "spdAdjust", VS: "vsAdjust"};

var isMD11 = func() {
    var aero = getprop("/sim/aero");
    return aero != nil and contains(md11Variants, aero);
};

var md11Powered = func() {
    var voltage = getprop("/systems/electrical/outputs/fcp");
    return voltage != nil and voltage >= 24;
};

var md11ApEngaged = func() {
    return getprop(md11Output ~ "ap1") or getprop(md11Output ~ "ap2");
};

var getMD11Display = func(status, line) {
    var blank = ascii2saitek("     ");
    if (!md11Powered()) { return blank; }

    var path = nil;
    var format = "%5.0f";
    if (line == 1) {
        if (status == "ALT" or status == "VS") {
            var vert = getprop(md11Output ~ "vert");
            if (vert == 1) { path = md11Input ~ "vs"; }
            if (vert == 5) {
                path = md11Input ~ "fpa";
                format = "%6.1f";
            }
        }
    } elsif (status == "ALT" or status == "VS") {
        path = md11Input ~ "alt";
    } elsif (status == "HDG" and getprop(md11Output ~ "show-hdg")) {
        path = md11Input ~ "hdg";
        format = "  %03.0f";
    } elsif (status == "IAS" and getprop(md11Output ~ "show-spd")) {
        var mach = getprop(md11Input ~ "kts-mach");
        path = md11Input ~ (mach ? "mach" : "kts");
        if (mach) { format = "%6.3f"; }
    } elsif (status == "CRS") {
        path = md11Course;
        format = "  %03.0f";
    }
    if (path == nil) { return blank; }
    var value = getprop(path);
    if (value == nil or (status == "CRS" and value < 0)) { return blank; }
    return ascii2saitek(sprintf(format, value));
};

var getMD11LEDs = func() {
    if (!md11Powered()) { return 0; }

    var lat = getprop(md11Output ~ "lat");
    var vert = getprop(md11Output ~ "vert");
    return (md11ApEngaged() ? 1 : 0)
        + (lat == 0 ? 2 : 0)
        + ((lat == 1 or getprop(md11Output ~ "lnav-arm")) ? 4 : 0)
        + ((getprop(md11Output ~ "athr") and getprop(md11Output ~ "thr-mode") == 0
            and !getprop("/systems/fms/fms-spd/active")) ? 8 : 0)
        + (vert == 0 ? 16 : 0)
        + ((vert == 1 or vert == 5) ? 32 : 0)
        + ((vert == 2 or vert == 6 or getprop(md11Output ~ "gs-arm")
            or getprop(md11Output ~ "land-arm")) ? 64 : 0);
};

var callMD11Panel = func(name, args = nil) {
    if (contains(globals, "cockpit") and contains(cockpit, "ApPanel")) {
        call(cockpit.ApPanel[name], args, cockpit.ApPanel);
    }
};

var adjustMD11 = func(status, direction) {
    if (contains(md11Adjustments, status)) {
        callMD11Panel(md11Adjustments[status], [direction]);
    }
};

var pressMD11Vs = func() {
    var vert = getprop(md11Output ~ "vert");
    if (vert != 1 and vert != 5) {
        # Moving the FCP wheel out of another mode selects V/S or FPA.
        callMD11Panel("vsAdjust", [0]);
    }
};

var setMD11Autothrottle = func(enabled) {
    if (!md11Powered()) { return; }

    if (enabled) {
        var path = md11Input ~ "athr";
        if (getprop(path) != nil) { setprop(path, 1); }
    } else {
        callMD11Panel("atDisc");
    }
};
