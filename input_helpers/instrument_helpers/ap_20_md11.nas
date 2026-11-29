var md11MomentaryAction = func(press) {
    return {
        btnType: "biased",
        press: press,
        release: func(num, param) { return 0; }
    };
};

var instr_ap_md11 = {
    "ap/md11": {
        existenceTester: func() { return isMD11(); },
        functions: {"ap": 20},
        multiPanelFeedback: {
            display: func(status, line) { return getMD11Display(status, line); },
            leds: func() { return getMD11LEDs(); }
        },
        actions: {
            "ap/adjust": md11MomentaryAction(func(num, param) {
                adjustMD11(param.status, param.direction);
            }),
            "ap/btn_on_off": md11MomentaryAction(func(num, param) {
                callMD11Panel(md11ApEngaged() ? "apDisc" : "autoflight");
            }),
            "ap/btn_hdg": md11MomentaryAction(func(num, param) { callMD11Panel("hdgPull"); }),
            "ap/btn_nav": md11MomentaryAction(func(num, param) { callMD11Panel("nav"); }),
            "ap/btn_ias": md11MomentaryAction(func(num, param) { callMD11Panel("spdPull"); }),
            "ap/btn_alt": md11MomentaryAction(func(num, param) { callMD11Panel("altPush"); }),
            "ap/btn_vs": md11MomentaryAction(func(num, param) { pressMD11Vs(); }),
            "ap/btn_apr": md11MomentaryAction(func(num, param) { callMD11Panel("appr"); }),
            "ap/btn_throttle": {
                btnType: "toggle",
                press: func(num, param) { setMD11Autothrottle(1); },
                release: func(num, param) { setMD11Autothrottle(0); }
            }
        }
    }
};
