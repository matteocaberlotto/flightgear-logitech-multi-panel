var a330Button = func(action) {
    return {
        btnType: "biased",
        press: func(num, param) { callA330Panel(action); },
        release: func(num, param) { return 0; }
    };
};

var instr_ap_a330 = {
    "ap/a330": {
        existenceTester: func() { return isA330(); },
        functions: {"ap": 20},
        multiPanelFeedback: {
            display: getA330Display,
            leds: getA330LEDs
        },
        actions: {
            "ap/adjust": {
                btnType: "biased",
                press: func(num, param) {
                    if (contains(a330Adjustments, param.status)) {
                        callA330Panel(a330Adjustments[param.status], param.direction > 0 ? 1 : -1);
                    }
                }
            },
            "ap/btn_on_off": a330Button("AP1"),
            "ap/btn_hdg": a330Button("HDGPull"),
            "ap/btn_nav": a330Button("HDGPush"),
            "ap/btn_ias": {
                btnType: "biased",
                press: func(num, param) {
                    callA330Panel(getprop(a330Input ~ "spd-managed") ? "SPDPull" : "SPDPush");
                },
                release: func(num, param) { return 0; }
            },
            "ap/btn_alt": a330Button("ALTPull"),
            "ap/btn_vs": a330Button("VSPull"),
            "ap/btn_apr": a330Button("APPRButton"),
            "ap/btn_throttle": {
                btnType: "toggle",
                press: func(num, param) {
                    if (!getprop(a330Output ~ "athr")) { callA330Panel("ATHR"); }
                },
                release: func(num, param) {
                    if (getprop(a330Output ~ "athr")) { callA330Panel("ATHR"); }
                }
            }
        }
    }
};
