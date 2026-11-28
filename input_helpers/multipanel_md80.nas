# FGCP bindings for the Octal450 MD-80 and the Logitech Multi Panel.
var md80Variants = {"FDE/MD-81": 1, "FDE/MD-82": 1, "FDE/MD-83": 1, "FDE/MD-87": 1};
var isMD80 = func() {
    var aero = getprop("/sim/aero");
    return aero != nil and contains(md80Variants, aero);
};

var md80Input = "/it-autoflight/input/";
var md80Output = "/it-autoflight/output/";
var md80Power = "/systems/electrical/outputs/fgcp";
var md80Course = "/instrumentation/nav[0]/radials/selected-deg";
var md80Adjustments = {ALT: "altAdjust", HDG: "hdgAdjust", IAS: "spdAdjust", VS: "vsAdjust"};

var md80Powered = func() {
    var voltage = getprop(md80Power);
    return voltage != nil and voltage >= 24;
};

var getMD80Display = func(status, line) {
    var blank = ascii2saitek("     ");
    if (!md80Powered()) { return blank; }
    var path = nil;
    var format = "%5.0f";
    if (line == 1) {
        if ((status == "ALT" or status == "VS") and getprop(md80Output ~ "vert") == 1) {
            path = md80Input ~ "vs";
        }
    } elsif (status == "ALT" or status == "VS") {
        path = md80Input ~ "alt";
    } elsif (status == "HDG" or status == "CRS") {
        path = status == "HDG" ? md80Input ~ "hdg" : md80Course;
        format = "  %03.0f";
    } elsif (status == "IAS") {
        var mach = getprop(md80Input ~ "kts-mach-fgcp");
        path = md80Input ~ (mach ? "mach" : "kts");
        if (mach) { format = "%6.3f"; }
    }
    if (path == nil) { return blank; }
    var value = getprop(path);
    if (value == nil) { return blank; }
    return ascii2saitek(sprintf(format, value));
};

var getMD80LEDs = func() {
    if (!md80Powered()) { return 0; }
    var lat = getprop(md80Output ~ "lat");
    var vert = getprop(md80Output ~ "vert");
    return ((getprop(md80Output ~ "ap1") or getprop(md80Output ~ "ap2")) ? 1 : 0)
        + (lat == 0 ? 2 : 0)
        + ((lat == 1 or getprop(md80Output ~ "lnav-arm")) ? 4 : 0)
        + ((getprop(md80Output ~ "athr") and getprop(md80Output ~ "thr-mode") == 0) ? 8 : 0)
        + (vert == 0 ? 16 : 0)
        + (vert == 1 ? 32 : 0)
        + ((vert == 2 or getprop(md80Output ~ "gs-arm")) ? 64 : 0);
};

var adjustMD80 = func(status, direction) {
    if (status == "CRS") {
        if (contains(globals, "instruments") and contains(instruments, "NAV")) {
            instruments.NAV.adjustCrs(0, direction);
        }
    } elsif (contains(md80Adjustments, status) and contains(globals, "cockpit")
        and contains(cockpit, "ApPanel")) {
        if (status != "VS" or getprop(md80Output ~ "vert") == 1) {
            call(cockpit.ApPanel[md80Adjustments[status]], [direction], cockpit.ApPanel);
        }
    }
};

var pressMD80Mode = func(name) {
    if (contains(globals, "cockpit") and contains(cockpit, "ApPanel")) {
        call(cockpit.ApPanel[name], nil, cockpit.ApPanel);
    }
};

var setMD80Autothrottle = func(enabled) {
    var path = md80Input ~ "athr";
    if (getprop(path) != nil) { setprop(path, enabled); }
};
