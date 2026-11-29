# FGCP controls and Multi Panel feedback exposed through the input adapter.
var instr_ap_md80 = {
    "ap/md80": {
        existenceTester: func() { return isMD80(); },
        functions: {"ap": 20},
        multiPanelFeedback: {
            display: func(status, line) { return getMD80Display(status, line); },
            leds: func() { return getMD80LEDs(); }
        },
        actions: {
            "ap/fgcp_adjust": {
                btnType: "biased",
                press: func(num, param) { adjustMD80(param.status, param.direction); }
            },
            "ap/fgcp_apSwitch": {btnType: "biased", press: func(num, param) { pressMD80Mode("apSwitch"); }},
            "ap/fgcp_hdgPull": {btnType: "biased", press: func(num, param) { pressMD80Mode("hdgPull"); }},
            "ap/fgcp_nav": {btnType: "biased", press: func(num, param) { pressMD80Mode("nav"); }},
            "ap/fgcp_spdSel": {btnType: "biased", press: func(num, param) { pressMD80Mode("spdSel"); }},
            "ap/fgcp_altHold": {btnType: "biased", press: func(num, param) { pressMD80Mode("altHold"); }},
            "ap/fgcp_vertSpd": {btnType: "biased", press: func(num, param) { pressMD80Mode("vertSpd"); }},
            "ap/fgcp_ils": {btnType: "biased", press: func(num, param) { pressMD80Mode("ils"); }},
            "ap/fgcp_athr": {
                btnType: "toggle",
                press: func(num, param) { setMD80Autothrottle(1); },
                release: func(num, param) { setMD80Autothrottle(0); }
            }
        }
    }
};
