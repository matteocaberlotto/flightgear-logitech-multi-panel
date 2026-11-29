# The current C172P KAP140 uses a separate route for the AP pushbutton and encoder.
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
            }
        }
    }
};
