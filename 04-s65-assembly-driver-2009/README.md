# Siemens S65 display driver in assembly

**2008–2009** · ATmega16/32, BASCOM with inline AVR assembly

A colour display driver for the Siemens S65 screen written in AVR assembly, later moved to hardware SPI, with my own 8- and 16-pixel fonts. The same driver later ran the weather station and the web server status screen.

![Siemens S65 display driver in assembly](https://77pixel.github.io/assets/img/electronics/graph.jpg)

An unused S65 screen from the same years, still in its frame. The label on the back reads LS020B8UD06, the LS020 version of the panel. The S65 shipped with panels from different makers (LS020, LPH88, L2F50), and each needs its own initialisation sequence; my other screen was the Epson L2F50, which needed a different initialisation sequence and gave me trouble.

<img src="https://77pixel.github.io/assets/img/electronics/s65_front.jpg" width="240" alt="Unused S65 display, front"> <img src="https://77pixel.github.io/assets/img/electronics/s65_back.jpg" width="230" alt="Unused S65 display, back"> <img src="https://77pixel.github.io/assets/img/electronics/s65_epson_back.jpg" width="230" alt="Epson L2F50 version of the S65 display, back">

Part of my [electronics archive, 2007–2010](../README.md). The story with photos is on [77pixel.github.io/electronics](https://77pixel.github.io/electronics/).

Comments in the code are in Polish.
