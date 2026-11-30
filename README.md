# Flightgear Logitech Multi Flight Panel (Saitek)

This is a fork of the original **great** project to make the Logitech branded version work on A320 and 777 airliners.

## Logitech Flight Multi Panel aircraft profiles

The profiles below were developed for FlightGear 2024.1 on Windows 11. Each
link points to the aircraft repository or the FlightGear hangar instructions.

| Aircraft and download | Multi Panel behavior |
| --- | --- |
| [Airbus A320 family with the Octal450 FCU](https://github.com/legoboyvdlp/A320-family) | AP controls AP1. HDG and NAV act as FCU heading pull and push. VS selects vertical speed through the FCU, and APR calls the cockpit APPR command. The autothrottle switch controls A/THR. |
| [Airbus A330](https://github.com/JMaverick16/Airbus_A330) | Covers the civil A330-200, A330-200F and A330-300. AP controls AP1, IAS switches between selected and managed speed, ALT selects climb or descent to the selected altitude, and APR calls the FCU APPR command. The altitude encoder follows the FCU increment selector. The autothrottle switch controls A/THR. The profile leaves CRS and REV unused. |
| Boeing 777 ([official FlightGear hangar](https://flightgear.gitlab.io/getstart/release-2024.1/en/getstart-en.pdf) or [Franck VMD edition](https://github.com/franck-vmd/Boeing-777-Flightgear)) | IAS selects FLCH SPD, NAV selects LNAV, and APR calls the AFDS approach command. The autothrottle switch arms or disarms autothrottle. |
| [Boeing 737-800YV](https://github.com/YV3399/737-800YV) | The profile uses the YV MCP commands. AP engages CMD A or disengages the active CMD channels. IAS, NAV and APR correspond to SPD, LNAV and APP. The autothrottle switch controls A/T ARM. |
| [Boeing 757-200 and 757-300](https://github.com/FGMEMBERS/757-200) and [767-300](https://github.com/FGMEMBERS/767-300) | The altitude encoder changes the MCP selection in 100 ft steps. ALT calls ALT HOLD, IAS selects SPD, and APR calls each aircraft's own MCP APP command. |
| [Cessna 172P](https://flightgear.gitlab.io/getstart/release-2024.1/en/getstart-en.pdf), included with FlightGear | The KAP140 profile uses HDG for the heading bug and CRS for the NAV1 course. APR and REV control the corresponding KAP140 modes. |
| [Cessna 182S](https://github.com/HHS81/c182s) | ALT adjusts the preselected altitude in 100 ft steps. VS adjusts the climb rate in 100 ft/min steps when VS is active. HDG and CRS adjust the heading bug and NAV1 course. The IAS button and LED represent KAP140 altitude arming. Leave the autothrottle switch unused. |
| [McDonnell Douglas MD-80](https://github.com/Octal450/MD-80) | Covers the MD-81, MD-82, MD-83 and MD-87. IAS calls SPD SEL, ALT calls ALT HOLD, and APR presses ILS on the Flight Guidance Control Panel. The VS encoder adjusts the target while V/S is active. |
| [McDonnell Douglas MD-11](https://github.com/Octal450/MD-11) | AP calls AUTOFLIGHT to engage or the AP disconnect command when engaged. IAS pulls the speed selector, ALT pushes the altitude selector, and APR presses APPR on the Flight Control Panel. The lower display shows V/S or FPA when the corresponding mode is active. |

The 757 and 767 APP bindings match the cockpit commands in the linked models.
A hardware check in FlightGear is still pending for these two bindings.

Following original README from original author (with many thanks!).

flightgear-saitek is a project for the open source flight simulator FlightGear.
The purpose is to support all Saitek/Logitech panels in Flightgear perfectly. Currently the Saitek/Logitech
radio panel and the Multi panel is supported.

## Goal

The goal of this project is to support input devices as realistic as possible.
For the default Cessna 172P, all buttons that are pressed on the hardware devices, do not only just work but even
animate correctly in the software rendered simulation.
The project contains an input adapter which has the goal to provide a standardised way of accessing standard inputs and displays of most aircrafts.
It can be used by any input device / external display to interface with a lot of aircrafts.
And there is an option to add deviations from the defaults in order to "misuse" buttons on a certain hardware device
for other functions in certain instruments.

## Status

Currently this is not part of FlightGear - it hopefully will be soon.

It already works very well in Linux and in Windows.
In Windows, the number displays sometime work, sometime do not work. This is caused by the
Windows 10 "enhanced power management" and X-Plane and MS FS 2020 are affected the same way.
There is a work-around: follow the steps given here: https://github.com/pfefferFlight/flightgear-saitek/issues/2#issuecomment-832503167

## How to install?

Click on the download-button above (downloading the repository), unzip it
and place the files and folders as described in the file "install_saitek_panels.txt"

## Running FlightGear

If you plug in your device, after you started FlightGear, go to the menu, click on "debug" and "reload input" for FlightGear to recognise it.
After starting FlightGear, turn a knob or press a button on your device in order for the displays to become active, they will not become active automatically.


