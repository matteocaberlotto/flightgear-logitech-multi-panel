# 737-800YV MCP controls and Multi Panel feedback exposed through the input adapter.
var instr_ap_737yv = {
    "ap/737yv": {
        existenceTester: func() { return is737YV(); },
        functions: {"ap": 21},
        multiPanelFeedback: {
            display: func(status, line) { return get737Display(status, line); },
            leds: func() { return get737LEDs(); }
        },
        actions: {
            "ap/mcp_adjust": {
                btnType: "biased",
                press: func(num, param) { adjust737(param.status, param.direction); }
            },
            "ap/mcp_cmd": {btnType: "biased", press: func(num, param) { toggle737Autopilot(); }},
            "ap/mcp_hdg": {btnType: "biased", press: func(num, param) { press737Mode("buttonHDG"); }},
            "ap/mcp_lnav": {btnType: "biased", press: func(num, param) { press737Mode("buttonLNAV"); }},
            "ap/mcp_spd": {btnType: "biased", press: func(num, param) { press737Mode("buttonSPD"); }},
            "ap/mcp_alt": {btnType: "biased", press: func(num, param) { press737Mode("buttonALT"); }},
            "ap/mcp_vs": {btnType: "biased", press: func(num, param) { press737Mode("buttonVS"); }},
            "ap/mcp_appr": {btnType: "biased", press: func(num, param) { press737Mode("buttonAPPR"); }},
            "ap/mcp_athr": {
                btnType: "toggle",
                press: func(num, param) { set737AutothrottleArm(1); },
                release: func(num, param) { set737AutothrottleArm(0); }
            }
        }
    }
};
