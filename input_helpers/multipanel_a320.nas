# Modes handled by the Octal A320 FCU.
var isOctal = func() {
    return contains(globals, "fcu")
        and contains(fcu, "FCUController")
        and getprop("/it-autoflight/input/alt") != nil;
};

var isOctalMode = func(status) {
    return (status == "ALT" or status == "IAS" or status == "HDG" or status == "VS")
        and isOctal();
};

var getOctalLEDs = func() {
    if (!fcu.FCUController.FCUworking) { return 0; }
    var lateral = getprop("/it-autoflight/text/lat");
    var vertical = getprop("/it-autoflight/text/vert");
    var approach = (getprop("/it-autoflight/output/loc-arm") or lateral == "LOC")
        and (getprop("/it-autoflight/output/gs-arm") or vertical == "G/S");
    return (getprop("/it-autoflight/output/ap1") ? 1 : 0)
        + (lateral == "HDG" ? 2 : 0)
        + ((lateral == "LNAV" or getprop("/it-autoflight/output/lnav-arm")) ? 4 : 0)
        + (!getprop("/it-autoflight/input/spd-managed") ? 8 : 0)
        + ((vertical == "ALT HLD" or vertical == "ALT CAP") ? 16 : 0)
        + ((vertical == "V/S" or vertical == "FPA") ? 32 : 0)
        + (approach ? 64 : 0);
};

var setOctalAutothrust = func(enabled) {
    if (getprop("/it-autoflight/output/athr") != enabled) {
        fcu.FCUController.ATHR();
    }
};

var getOctalDisplay = func(status, line) {
    var blank = ascii2saitek("     ");
    if (status == "ALT" or status == "VS") {
        if (line == 0) {
            var altitude = getprop("/it-autoflight/input/alt");
            return ascii2saitek(sprintf("%5.0f", altitude));
        }
        if (status != "VS" or getprop("/it-autoflight/custom/trk-fpa")
            or getprop("/it-autoflight/output/vert") != 1) { return blank; }
        var vs = getprop("/it-autoflight/input/vs");
        if (vs == nil) { return blank; }
        if (vs < 0) {
            return chr(254) ~ ascii2saitek(sprintf("%04.0f", -vs));
        }
        return ascii2saitek(sprintf("%5.0f", vs));
    }
    if (line != 0) { return blank; }
    if (status == "HDG") {
        if (!getprop("/it-autoflight/custom/show-hdg")
            or getprop("/it-autoflight/custom/trk-fpa")) { return blank; }
        var heading = getprop("/it-autoflight/input/hdg");
        if (heading == nil) { return blank; }
        return ascii2saitek(sprintf("  %03.0f", heading));
    }
    var machMode = getprop("/it-autoflight/input/kts-mach");
    var speedPath = machMode ? "/it-autoflight/input/mach" : "/it-autoflight/input/kts";
    if (getprop("/it-autoflight/input/spd-managed")
        and getprop("/it-autoflight/custom/show-spd")) {
        speedPath ~= "-preview";
    }
    var speed = getprop(speedPath);
    if (speed == nil) { return blank; }
    var format = machMode ? "%6.2f" : "%5.0f";
    return ascii2saitek(sprintf(format, speed));
};

var adjustOctal = func(status, factor) {
    var direction = factor > 0 ? 1 : -1;
    if (status == "ALT") {
        fcu.FCUController.ALTAdjust(2 * direction);
    } elsif (status == "IAS") {
        var step = getprop("/it-autoflight/input/kts-mach") ? 10 : 1;
        fcu.FCUController.SPDAdjust(step * direction);
    } elsif (status == "HDG") {
        if (!getprop("/it-autoflight/custom/trk-fpa")) {
            fcu.FCUController.HDGAdjust(direction);
        }
    } elsif (!getprop("/it-autoflight/custom/trk-fpa")
        and getprop("/it-autoflight/output/vert") == 1) {
        fcu.FCUController.VSAdjust(direction);
    }
};

var pressOctalAp = func() {
    fcu.FCUController.AP1();
};

var pressOctalHdg = func() {
    fcu.FCUController.HDGPull();
};

var pressOctalNav = func() {
    fcu.FCUController.HDGPush();
};

var pressOctalVs = func() {
    fcu.FCUController.VSPull();
};
