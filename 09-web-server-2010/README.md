# Web server on an 8-bit microcontroller

**January–April 2010** · ATmega128, RTL8019AS, SD card, BASCOM, EAGLE

A web server for a weather station. Pages, images and charts are served from an SD card; every response had to fit in one 1500-byte Ethernet packet, so pages are assembled from small frames. Markers such as ZXC3 in the HTML are replaced on the fly with live readings. Also: ARP and ICMP (ping about 2 ms), a POST login form, NTP time and BMP charts drawn on the chip. Includes the two boards in EAGLE and the SD card contents.

<img src="https://77pixel.github.io/assets/img/electronics/server_top.jpg" width="260" alt="Server board, top, with the RTL8019AS module"> <img src="https://77pixel.github.io/assets/img/electronics/server_bottom.jpg" width="280" alt="Server board, underside, with the ATmega128 and SD socket">

Part of my [electronics archive, 2007–2010](../README.md). The story with photos is on [77pixel.github.io/electronics](https://77pixel.github.io/electronics/).

Comments in the code are in Polish.
