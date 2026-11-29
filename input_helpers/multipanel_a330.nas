# FCU bindings for the JMaverick16 Airbus_A330 civil variants.
var a330Variants = {
    "A330-200-GE": 1, "A330-200-PW": 1, "A330-200-RR": 1,
    "A330-200F-PW": 1, "A330-200F-RR": 1,
    "A330-300-GE": 1, "A330-300-PW": 1, "A330-300-RR": 1
};
var a330Input = "/it-autoflight/input/";
var a330Output = "/it-autoflight/output/";
var a330Adjustments = {ALT: "ALTAdjust", IAS: "SPDAdjust", HDG: "HDGAdjust", VS: "VSAdjust"};

var isA330 = func() {
    var aero = getprop("/sim/aero");
    return aero != nil and contains(a330Variants, aero)
        and getprop("/sim/expected-aircraft-dir-name") == "Airbus_A330";
};

var a330Powered = func() {
    var voltage = getprop("/systems/electrical/bus/dc-ess");
    return voltage != nil and voltage >= 25;
};

var callA330Panel = func(action, direction = nil) {
    if (!contains(globals, "libraries") or !contains(libraries, "APPanel")) { return; }
    var panel = libraries.APPanel;
    if (!contains(panel, action)) { return; }
    call(panel[action], direction == nil ? nil : [direction], panel);
};

var getA330Display = func(status, line) {
    var blank = ascii2saitek("     ");
    if (!a330Powered()) { return blank; }

    var value = nil;
    var format = "%5.0f";
    if ((status == "ALT" or status == "VS") and line == 0) {
        value = getprop(a330Input ~ "alt");
    } elsif (status == "VS" and line == 1) {
        var vertical = getprop(a330Output ~ "vert");
        if (vertical == 1) {
            value = getprop(a330Input ~ "vs");
        } elsif (vertical == 5) {
            value = getprop(a330Input ~ "fpa");
            format = "%6.1f";
        }
    } elsif (status == "HDG" and line == 0 and getprop("/it-autoflight/custom/show-hdg")) {
        value = getprop(a330Input ~ "hdg");
        format = "  %03.0f";
    } elsif (status == "IAS" and line == 0 and !getprop(a330Input ~ "spd-managed")) {
        var mach = getprop(a330Input ~ "kts-mach");
        value = getprop(a330Input ~ (mach ? "spd-mach" : "spd-kts"));
        if (mach) { format = "%6.3f"; }
    }
    return value == nil ? blank : ascii2saitek(sprintf(format, value));
};

var getA330LEDs = func() {
    if (!a330Powered()) { return 0; }
    var lateral = getprop(a330Output ~ "lat");
    var vertical = getprop(a330Output ~ "vert");
    return ((getprop(a330Output ~ "ap1") or getprop(a330Output ~ "ap2")) ? 1 : 0)
        + (lateral == 0 ? 2 : 0)
        + ((lateral == 1 or getprop(a330Output ~ "lnav-armed")) ? 4 : 0)
        + (getprop(a330Input ~ "spd-managed") == 0 ? 8 : 0)
        + (vertical == 4 ? 16 : 0)
        + ((vertical == 1 or vertical == 5) ? 32 : 0)
        + ((getprop(a330Output ~ "appr-armed") or vertical == 2 or vertical == 6) ? 64 : 0);
};
