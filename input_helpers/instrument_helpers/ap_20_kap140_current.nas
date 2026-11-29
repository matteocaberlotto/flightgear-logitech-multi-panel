# The current C172P KAP140 uses a separate route for the AP pushbutton.
var instr_ap_kap140_current = {
    "kap140-current/c172p": {
        existenceTester: func() { return isCessnaKap140(); },
        functions: {"kap140-current": 0},
        actions: {
            "kap140-current/btn_ap": {
                btnType: "biased",
                press: func(num, param) { setCessnaApButton(1); },
                release: func(num, param) { setCessnaApButton(0); }
            }
        }
    }
};
