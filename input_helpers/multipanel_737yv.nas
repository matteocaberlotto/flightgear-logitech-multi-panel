# MCP bindings for the 737-800YV and the Logitech Multi Panel.
var is737YV = func() { return getprop("/sim/aero") == "737-800YV"; };
var mcp737Input = "/it-autoflight/input/";
var mcp737Output = "/it-autoflight/output/";
var mcp737Course = "/instrumentation/nav[0]/radials/selected-deg";
var mcp737Settings = {
    ALT: {path: mcp737Input ~ "alt", step: 100, min: 0, max: 49900, format: "%5.0f"},
    VS: {path: mcp737Input ~ "vs", step: 100, min: -6000, max: 8000, format: "%5.0f"},
    HDG: {path: mcp737Input ~ "hdg", step: 1, circle: 1, format: "  %03.0f"},
    CRS: {path: mcp737Course, step: 1, circle: 1, format: "  %03.0f"},
    IAS: {path: mcp737Input ~ "spd-kts", step: 1, min: 100, max: 330, format: "%5.0f"},
    MACH: {path: mcp737Input ~ "spd-mach", step: 0.01, min: 0.2, max: 0.9, format: "%6.2f"}
};

var get737Setting = func(status) {
    if (status == "IAS" and getprop(mcp737Input ~ "kts-mach")) { status = "MACH"; }
    return mcp737Settings[status];
};

var get737Display = func(status, line) {
    var blank = ascii2saitek("     ");
    if (line == 1) {
        if ((status != "ALT" and status != "VS") or getprop(mcp737Output ~ "vert") != 1) {
            return blank;
        }
        status = "VS";
    } elsif (status == "VS") {
        status = "ALT";
    }
    var setting = get737Setting(status);
    if (setting == nil) { return blank; }
    var value = getprop(setting.path);
    if (value == nil) { return blank; }
    if (status == "VS" and value < 0) {
        return chr(254) ~ ascii2saitek(sprintf("%04.0f", -value));
    }
    return ascii2saitek(sprintf(setting.format, value));
};

var adjust737 = func(status, factor) {
    var setting = get737Setting(status);
    if (setting == nil) { return; }
    var value = getprop(setting.path);
    if (value == nil) { return; }
    value += setting.step * factor;
    if (contains(setting, "circle")) {
        if (value > 360) { value = 1; }
        if (value < 0) { value = 359; }
    } else {
        value = math.clamp(value, setting.min, setting.max);
    }
    setprop(setting.path, value);
};

var get737LEDs = func() {
    var lat = getprop(mcp737Output ~ "lat");
    var vert = getprop(mcp737Output ~ "vert");
    return ((getprop(mcp737Output ~ "ap1") or getprop(mcp737Output ~ "ap2")) ? 1 : 0)
        + (lat == 0 ? 2 : 0)
        + ((lat == 1 or getprop(mcp737Input ~ "lat-arm") == 1) ? 4 : 0)
        + ((getprop(mcp737Output ~ "athr") == 1 and getprop(mcp737Output ~ "thr-mode") == 0) ? 8 : 0)
        + (vert == 0 ? 16 : 0)
        + (vert == 1 ? 32 : 0)
        + ((vert == 2 or getprop(mcp737Output ~ "appr-armed") == 1) ? 64 : 0);
};

var toggle737Autopilot = func() {
    var cmdA = getprop(mcp737Output ~ "ap1");
    var cmdB = getprop(mcp737Output ~ "ap2");
    if (cmdA == nil or cmdB == nil) { return; }
    if (cmdA or cmdB) {
        if (cmdA) { setprop(mcp737Input ~ "ap1", 0); }
        if (cmdB) { setprop(mcp737Input ~ "ap2", 0); }
    } else {
        setprop(mcp737Input ~ "ap1", 1);
    }
};

var press737Mode = func(name) {
    if (contains(globals, "itaf") and contains(itaf, name)) {
        itaf[name]();
    }
};

var set737AutothrottleArm = func(armed) {
    setprop("/it-autoflight/custom/athr-armed", armed);
    if (!armed) { setprop(mcp737Input ~ "athr", 0); }
};
