# Octal A320 FCU button actions exposed through the input adapter.
var instr_ap_octal = {
    "ap/octal": {
        parents: [instr_ap_generic["ap/generic"]],
        existenceTester: func() { return isOctal(); },
        functions: {"ap": 19},
        multiPanelFeedback: {
            display: func(status, line) {
                if (!isOctalMode(status)) { return nil; }
                return getOctalDisplay(status, line);
            },
            leds: func() { return getOctalLEDs(); }
        },
        actions: {
            "ap/fcu_adjust": {
                btnType: "biased",
                press: func(num, param) { adjustOctal(param.status, param.direction); }
            },
            "ap/fcu_ap1": {btnType: "biased", press: func(num, param) { pressOctalAp(); }},
            "ap/fcu_hdg_pull": {btnType: "biased", press: func(num, param) { pressOctalHdg(); }},
            "ap/fcu_hdg_push": {btnType: "biased", press: func(num, param) { pressOctalNav(); }},
            "ap/fcu_vs_pull": {btnType: "biased", press: func(num, param) { pressOctalVs(); }},
            "ap/btn_apr": {
                btnType: "biased",
                press: func(num, param) { fcu.FCUController.APPRButton(); },
                release: func(num, param) { return 0; }
            },
            "ap/fcu_athr": {
                btnType: "toggle",
                press: func(num, param) { setOctalAutothrust(1); },
                release: func(num, param) { setOctalAutothrust(0); }
            }
        }
    }
};
