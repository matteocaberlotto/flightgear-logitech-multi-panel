# flightgear-saitek

This is a fork of the original **great** project to make the Logitech branded version work on A320 and 777 airliners.

Currently tested on Windows 11 and 2024.1 version and almost 90% of the features are working on following aircrafts:

- A320 by legoboyvdlp
- Cessna 172P (default aitcraft)
- Cessna 182S by Octal450
- 737-800YV (YV3399)
- 757-200 (by Juuso Tapaninen and John Williams)
- 767-300 (by same authors as 757 plus others)
- 777 official (from default hangar)
- 777 by Franck VMD
- MD-11 by Octal450
- A330 by Octal

The [Cessna 182S](https://github.com/HHS81/c182s) also has a Multi Panel profile.
ALT adjusts the preselected altitude in 100 ft steps. VS adjusts the climb rate
in 100 ft/min steps when VS is active. HDG and CRS adjust the heading bug and NAV1
course. The IAS button and LED represent KAP140 altitude arming. Leave the
autothrottle switch unused on this aircraft.

The [Airbus A330](https://github.com/JMaverick16/Airbus_A330) profile covers
the civil A330-200, A330-200F and A330-300 variants. It uses the cockpit FCU
commands for AP1, HDG, NAV, IAS (selected/managed speed), ALT (selected climb
or descent), VS and APR. The autothrottle switch controls A/THR. The encoder
follows the FCU altitude increment selector, and CRS and REV are unused.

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


