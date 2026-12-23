# AVR projects, 2007–2010

Source code and board designs from the microcontroller projects I built after hours between 2007 and 2010: from a clock wired on cardboard to a web server on an 8-bit chip. The photos and the full story are on my site: **[77pixel.github.io/electronics](https://77pixel.github.io/electronics/)**.

![Weather station smaller than a lighter, January 2008](https://77pixel.github.io/assets/img/electronics/lighter.jpg)

| Project | When | Hardware and tools |
|---|---|---|
| [A clock on a piece of cardboard](01-cardboard-clock-2007/) | June–July 2007 | ATtiny2313, BASCOM |
| [Three-channel 230 V dimmer](02-dimmer-2007/) | 2007–2008 | ATtiny2313, BASCOM |
| [Mini weather station 1.0.0](03-weather-station-2007/) | October–November 2007 | ATmega8, BASCOM |
| [Siemens S65 display driver in assembly](04-s65-assembly-driver-2009/) | 2008–2009 | ATmega16/32, BASCOM with inline AVR assembly |
| [Wireless thermometer](05-wireless-thermometer-2009/) | March–June 2009 | ATmega, BASCOM, RFM12B |
| [RFM12B radio links](06-rfm12-radio-2009/) | December 2008 – June 2009 | ATmega8/16/32, BASCOM |
| [Bluetooth with the BTM222](07-bluetooth-btm222-2009/) | June 2009 | ATmega, BASCOM, BTM222 |
| [LED matrix clock](08-led-matrix-clock-2009/) | May–June 2009 | ATmega32, 74HC595, BASCOM, EAGLE |
| [Web server on an 8-bit microcontroller](09-web-server-2010/) | January–April 2010 | ATmega128, RTL8019AS, SD card, BASCOM, EAGLE |
| [Weather station, version 2](10-weather-station-v2-2010/) | 2008–2010 | ATmega32 (SMD), BASCOM |
| [C with an assembly display driver](11-c-and-assembly-s65-2009-2010/) | November 2009 – May 2010 | ATmega, avr-gcc, AVR assembly |
| [Ultrasonic sonar](12-ultrasonic-sonar-2008-2009/) | 2008–2009 | ATmega, C, EAGLE (TL074) |
| [H-bridge motor driver](13-h-bridge-2007/) | August 2007 | ATmega8, BASCOM, discrete transistors |

## About this archive

- This is an archive, published in December 2026 as one import. The dates above come from the original file dates and my camera’s timestamps.
- The languages follow how I learned: BASCOM-AVR first, AVR assembly from 2008, C from November 2009.
- Comments and identifiers are in Polish. Files were converted from Windows-1250 to UTF-8 so they display correctly on GitHub; the HTML files for the SD card keep their original encoding.
- Build outputs (HEX, OBJ, BIN and similar) are left out. To build the BASCOM projects you need BASCOM-AVR by MCS Electronics.
- Network addresses, the MAC address, the demo password and a few personal details were replaced in the archive copy. Lines that changed are marked “archive copy”.

## Credits

Only my own code is included. Over these years I also learned from and used work by others, which is not part of this repository:

- **BASCOM-AVR** and AVR-DOS by MCS Electronics
- **Ben Zijlstra**, whose published BASCOM code for the RTL8019AS was the starting point of the web server; the Dutch comments in `09-web-server-2010` come from his code, and the server keeps its structure
- **Dirk Milewski**, S65 display library (GPL), which I used before writing my own assembly driver
- **Peter Fleury**, **Radosław Kwiecień**, **Mirosław Kardaś** and others, for libraries and examples used in tests
- **Thomas Fischl**, USBasp
- Authors of the RFM12 and dimmer examples I studied, whose files were removed from this archive
- WinAVR Makefile template by Eric B. Weddington, Jörg Wunsch and Peter Fleury

## Licence

My code in this repository is released under the MIT licence (see `LICENSE`). Parts derived from other people’s work remain under their authors’ terms.
