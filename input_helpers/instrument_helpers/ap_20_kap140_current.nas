# The current C172P KAP140 uses a separate route for the AP and mode pushbuttons and encoder.
var instr_ap_kap140_current = {
    "kap140-current/c172p": {
        existenceTester: func() { return isCessnaKap140(); },
        functions: {"kap140-current": 0},
        multiPanelFeedback: {
            display: func(status, line) { return getCessnaDisplay(status, line); },
            leds: func() { return getCessnaLEDs(); }
        },
        actions: {
            "kap140-current/encoder": {
                btnType: "biased",
                press: func(num, param) { adjustCessnaKap140(param.status, param.direction); }
            },
            "kap140-current/btn_ap": {
                btnType: "biased",
                press: func(num, param) { setCessnaApButton(1); },
                release: func(num, param) { setCessnaApButton(0); }
            },
            "kap140-current/btn_hdg": {
                btnType: "biased",
                press: func(num, param) { setCessnaModeButton("hdg", 1); },
                release: func(num, param) { setCessnaModeButton("hdg", 0); }
            },
            "kap140-current/btn_nav": {
                btnType: "biased",
                press: func(num, param) { setCessnaModeButton("nav", 1); },
                release: func(num, param) { setCessnaModeButton("nav", 0); }
            },
            "kap140-current/btn_alt": {
                btnType: "biased",
                press: func(num, param) { setCessnaModeButton("alt", 1); },
                release: func(num, param) { setCessnaModeButton("alt", 0); }
            },
            "kap140-current/btn_vs": {
                btnType: "biased",
                press: func(num, param) { setCessnaModeButton("vs", 1); },
                release: func(num, param) { setCessnaModeButton("vs", 0); }
            },
            "kap140-current/btn_apr": {
                btnType: "biased",
                press: func(num, param) { setCessnaModeButton("apr", 1); },
                release: func(num, param) { setCessnaModeButton("apr", 0); }
            },
            "kap140-current/btn_rev": {
                btnType: "biased",
                press: func(num, param) { setCessnaModeButton("rev", 1); },
                release: func(num, param) { setCessnaModeButton("rev", 0); }
            }
        }
    }
};
