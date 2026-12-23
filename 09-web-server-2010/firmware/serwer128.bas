
$lib "datetime.lbx"

$crystal = 16000000
$regfile = "M128def.dat"
$baud = 19200

Declare Sub Write_rtl8019as(byval Regaddr As Byte , Byval Regdata As Byte)
Declare Sub Read_rtl8019as(byval Regaddr As Byte)
Declare Sub Init_rtl8019as
Declare Sub Relayon(byval X As Byte)
Declare Sub Relayoff(byval X As Byte)

Declare Sub Formatowanie(byval Single_ As Single)
Declare Sub Cisnienie
Declare Sub Temp_zew
Declare Sub Getit(byval Wybor As Byte)
Declare Sub Bmp_pixel(byval Bmp_kolumna As Byte , Byval Bmp_wiersz As Byte , Byval Plik As String)

Declare Sub Getpacket
Declare Sub Overrun
Declare Sub Arp
Declare Sub Icmp
Declare Sub Icmp_checksum
Declare Sub Tcp
Declare Sub Write_dest_mac
Declare Sub Packetshape
Declare Sub Echopacket
Declare Sub Setipaddrs
Declare Sub Ip_header_checksum
Declare Sub Udp
Declare Sub Udp_checksum
'
Declare Sub General_part_checksum(byval Val1 As Byte , Byval Val2 As Word)
'
Declare Sub Zapisz_pakiet
Declare Sub Http
Declare Sub Tcp_checksum
Declare Sub Send_tcp_packet
Declare Sub Setup_packet
Declare Sub Assemble_ack
Declare Sub Tcpseqtomyseq

Declare Sub Read_mac
Declare Sub Read_ip
Declare Sub Ntp_get
Declare Sub Ntp

Dim Tempword As Word
Dim Tempwordl As Byte At Tempword Overlay
Dim Tempwordh As Byte At Tempword + 1 Overlay

'Pakiet ETHERNET

Dim Packet(1500) As Byte At 260
'Ethernet packet destination
Dim T_enetpacketdest0 As Byte At 260 Overlay
Dim T_enetpacketdest1 As Byte At 261 Overlay
Dim T_enetpacketdest2 As Byte At 262 Overlay
Dim T_enetpacketdest3 As Byte At 263 Overlay
Dim T_enetpacketdest4 As Byte At 264 Overlay
Dim T_enetpacketdest5 As Byte At 265 Overlay
'Ethernet packet source
Dim T_enetpacketsrc0 As Byte At 266 Overlay
Dim T_enetpacketsrc1 As Byte At 267 Overlay
Dim T_enetpacketsrc2 As Byte At 268 Overlay
Dim T_enetpacketsrc3 As Byte At 269 Overlay
Dim T_enetpacketsrc4 As Byte At 270 Overlay
Dim T_enetpacketsrc5 As Byte At 271 Overlay
'Ethernet packet type
Dim T_enetpackettype As Word At 272 Overlay

'IP header layout IP version and header length
Dim T_ip_vers_len As Byte At 274 Overlay
Dim T_arp_hwtype1 As Byte At 275 Overlay
'packet length
Dim T_ip_pktlen0 As Byte At 276 Overlay
Dim T_ip_pktlen1 As Byte At 277 Overlay

'Arp
Dim T_arp_prttype1 As Byte At 277 Overlay
Dim T_arp_hwlen As Byte At 278 Overlay
Dim T_arp_prlen As Byte At 279 Overlay
Dim T_arp_op1 As Byte At 281 Overlay
'arp source ip address
Dim T_arp_sipaddr0 As Byte At 288 Overlay
Dim T_arp_sipaddr1 As Byte At 289 Overlay
Dim T_arp_sipaddr2 As Byte At 290 Overlay
Dim T_arp_sipaddr3 As Byte At 291 Overlay
'arp target IP address
Dim T_arp_tipaddr As Long At 298 Overlay


'protocol (ICMP=1, TCP=6, UDP=11)
Dim T_ip_proto As Byte At 283 Overlay

'header checksum
Dim T_ip_hdr_cksum As Word At 284 Overlay
Dim T_ip_hdr_cksum0 As Byte At 284 Overlay
Dim T_ip_hdr_cksum1 As Byte At 285 Overlay

'IP address of source
Dim T_ip_srcaddr As Long At 286 Overlay
Dim T_ip_srcaddr0 As Byte At 286 Overlay
Dim T_ip_srcaddr1 As Byte At 287 Overlay
Dim T_ip_srcaddr2 As Byte At 288 Overlay
Dim T_ip_srcaddr3 As Byte At 289 Overlay

'IP address of destination
Dim T_ip_destaddr As Long At 290 Overlay
Dim T_ip_destaddr0 As Byte At 290 Overlay
Dim T_ip_destaddr1 As Byte At 291 Overlay
Dim T_ip_destaddr2 As Byte At 292 Overlay
Dim T_ip_destaddr3 As Byte At 293 Overlay

Dim T_icmp_type As Byte At 294 Overlay
Dim T_icmp_code As Byte At 295 Overlay

Dim T_icmp_cksum As Word At 296 Overlay
Dim T_icmp_cksum0 As Byte At 296 Overlay
Dim T_icmp_cksum1 As Byte At 297 Overlay

Dim Tcp_srcporth As Byte At 294 Overlay
Dim Tcp_srcportl As Byte At 295 Overlay

Dim Tcp_destporth As Byte At 296 Overlay
Dim Tcp_destportl As Byte At 297 Overlay

Dim Tcp_seqnum3 As Byte At 298 Overlay
Dim Tcp_seqnum2 As Byte At 299 Overlay
Dim Tcp_seqnum1 As Byte At 300 Overlay
Dim Tcp_seqnum0 As Byte At 301 Overlay

Dim Tcp_acknum3 As Byte At 302 Overlay
Dim Tcp_acknum2 As Byte At 303 Overlay
Dim Tcp_acknum1 As Byte At 304 Overlay
Dim Tcp_acknum0 As Byte At 305 Overlay

Dim Tcp_hdr As Byte At 306 Overlay
Dim Tcp_flags As Byte At 307 Overlay

Dim Tcp_cksum As Word At 310 Overlay
Dim Tcp_cksumh As Byte At 310 Overlay
Dim Tcp_cksuml As Byte At 311 Overlay

'UDP header

Dim T_udp_srcport As Word At 294 Overlay
Dim T_udp_srcport0 As Byte At 294 Overlay
Dim T_udp_srcport1 As Byte At 295 Overlay

Dim T_udp_destport As Word At 296 Overlay
Dim T_udp_destport0 As Byte At 296 Overlay
Dim T_udp_destport1 As Byte At 297 Overlay

Dim T_udp_len0 As Byte At 298 Overlay
Dim T_udp_len1 As Byte At 299 Overlay
Dim T_udp_chksum0 As Byte At 300 Overlay
Dim T_udp_chksum1 As Byte At 301 Overlay

Dim T_udp_data As Byte At 302 Overlay
Dim Temp_send As String * 48 At 302 Overlay

Dim Myip(4) As Byte At 1800
Dim My_ip As Long At 1800 Overlay

Dim Pageheader(4) As Byte At 1764
Dim T_enetpacketlenl As Byte At 1766 Overlay
Dim T_enetpacketlenh As Byte At 1767 Overlay

Dim Client_seqnum As Long
Dim Client_seqnum0 As Byte At Client_seqnum Overlay
Dim Client_seqnum1 As Byte At Client_seqnum + 1 Overlay
Dim Client_seqnum2 As Byte At Client_seqnum + 2 Overlay
Dim Client_seqnum3 As Byte At Client_seqnum + 3 Overlay

Dim Incoming_ack As Long
Dim Incoming_ack0 As Byte At Incoming_ack Overlay
Dim Incoming_ack1 As Byte At Incoming_ack + 1 Overlay
Dim Incoming_ack2 As Byte At Incoming_ack + 2 Overlay
Dim Incoming_ack3 As Byte At Incoming_ack + 3 Overlay

Dim My_seqnum As Long
Dim My_seqnum0 As Byte At My_seqnum Overlay
Dim My_seqnum1 As Byte At My_seqnum + 1 Overlay
Dim My_seqnum2 As Byte At My_seqnum + 2 Overlay
Dim My_seqnum3 As Byte At My_seqnum + 3 Overlay

Dim Hulp1 As Byte
Dim Hulp2 As Word
Dim Hulp3 As Word
Dim Hulp4 As Byte

Dim Hulp6 As Word
Dim Hulp6l As Byte At Hulp6 Overlay
Dim Hulp6h As Byte At Hulp6 + 1 Overlay

Dim I_value16 As Word
Dim I_value16l As Byte At I_value16 Overlay
Dim I_value16h As Byte At I_value16 + 1 Overlay

Dim Result16 As Word
Dim Result16l As Byte At Result16 Overlay
Dim Result16h As Byte At Result16 + 1 Overlay

Dim Val1 As Byte
Dim Val2 As Word
Dim Val3 As Byte
Dim Val4 As Byte

Dim Regaddr As Byte
Dim Regdata As Byte
Dim Byte_read As Byte

Dim Txstart As Byte
Dim Txlen As Word
Dim Rxlen As Word
Dim Resend As Byte

Dim Data_l As Byte
Dim Data_h As Byte

Dim I_header_length As Word
Dim I_odd As Byte
Dim I_chksum32 As Long
Dim I_x As Word
Dim I_checksum16 As Word

Dim I As Integer
Dim Y As Word

Tcp_fin Alias Tcp_flags.0
Tcp_syn Alias Tcp_flags.1
Tcp_rst Alias Tcp_flags.2
Tcp_psh Alias Tcp_flags.3
Tcp_ack Alias Tcp_flags.4
Tcp_urg Alias Tcp_flags.5

Dim Tcpdatalen_in As Word
Dim Tcpdatalen_out As Word
Dim Ip_packet_len As Word

Dim Expected_ack As Long

Dim Pakiet_adr As Word

Dim T_wew_str As String * 5
Dim T_zew_str As String * 5
Dim Cisn_str As String * 6
Dim Wilg_str As String * 4

Dim Dataword As Word
Dim Dane As Single
Dim Dane2 As Single

Dim Adres_ip As String * 16

Dim Mymac(6) As Byte
Dim Html_plik As String * 85

Dim Initfat As Byte

Dim Sekundy As Byte
Dim Minuty As Byte

Dim Kolumna As Byte
Dim Wiersz As Byte
Dim Wiersz_i As Integer
Dim Wiersz_s As Single

                         Dim Dl_pakiet As Integer
                         Dim Pakiet_haslo As String * 10

Dim S(4) As Byte
Dim L1 As Long At S Overlay                                 ' Overlay a long variable to receive-string
' with overlay you need no transfer from the byte-array to a long-variable
Dim L2 As Long

Const Triggerstring = "X50PF"

Const Rstport = &H18
Const Isr = &H07
Const Cr = &H00
Const Dcrval = &H58
Const Dcr = &H0E
Const Rbcr0 = &H0A
Const Rbcr1 = &H0B
Const Rcr = &H0C
Const Tpsr = &H04
Const Txtstart = &H40
Const Tcr = &H0D
Const Pstart = &H01
Const Rxstart = &H46
Const Bnry = &H03
Const Pstop = &H02
Const Rxstop = &H60
Const Curr = &H07
Const Imr = &H0F
Const Imrval = &H11
Const Tcrval = &H00
Const Rdmaport = &H10
Const Rsar0 = &H08
Const Rsar1 = &H09
Const Tbcr0 = &H05
Const Tbcr1 = &H06

'IP protocol types
'icmp
Const Prot_icmp = &H01
'tcp
Const Prot_tcp = &H06
'udp
Const Prot_udp = &H11

Const Rdc = &H40

Config 1wire = Portb.4
Config Watchdog = 2048
Config Date = Dmy , Separator = .
Config Clock = Soft , Gosub = Sectic

Time$ = "22:00:00" : Date$ = "24.01.10"                     ' set the time and date

$include "Config_MMC.bas"
$include "CONFIG_AVR-DOS.Bas"

Config Com1 = Dummy , Synchrone = 0 , Parity = None , Stopbits = 1 , Databits = 8 , Clockpol = 0
'Config Serialin = Buffered , Size = 25 , Bytematch = 13     'KONFIGURACJA PRZERWANIA OD UART-A
Config Portb.6 = Output
Config Portb.5 = Output
Sck Alias Portb.6
Dataout Alias Portb.5
Datain Alias Pinb.5

Databus Alias Porta
_databus Alias Pina
Databus_ddr Alias Ddra

Addrbus Alias Portc
Addrbus_ddr Alias Ddrc

Config Portd.2 = Output
Config Portd.3 = Output

Ior_pin Alias Portd.2
Iow_pin Alias Portd.3

'*****************************************************************************************
Dim Krok As Byte
Wait 2
'______________________________________________________________ sht11 init
Set Dataout
For Krok = 1 To 12
Set Sck
Waitus 2
Reset Sck
Waitus 2
Next Krok
'______________________________________________________________ uart, ip, mac, rtl init

Open "com1:" For Binary As #1
Print "start"
Call Read_ip
Call Read_mac
Call Init_rtl8019as
'______________________________________________________________ sd init

Init:

If Drivecheck() <> 0 Then Goto Init
Initfat = Initfilesystem(1)
If Initfat > 0 Then Goto Init

'Readeeprom Kolumna , &HFF2
Kolumna = 16

Call Write_rtl8019as(cr , &H22)

Enable Interrupts
Print "ok"
'_________________________________________________________ main

Start Watchdog

Do

      'read the interrupt status register
      Call Read_rtl8019as(isr)
      'if the receive buffer has been overrun

      If Byte_read.4 = 1 Then
         Call Overrun
      End If
      'if the receive buffer holds a good packet
      If Byte_read.0 = 1 Then
         Call Getpacket
      End If
      'make sure the receive buffer ring is empty. If BNRY = CURR, the buffer is empty
      Pakiet:
      Call Read_rtl8019as(bnry)
      Data_l = Byte_read
      Call Write_rtl8019as(cr , &H62)
      Call Read_rtl8019as(curr)
      Data_h = Byte_read
      Call Write_rtl8019as(cr , &H22)

      'buffer is not empty, get next packet
      If Data_l <> Data_h Then
         Call Getpacket
         Goto Pakiet
      End If

      'reset the interrupts bits
      Call Write_rtl8019as(isr , &HFF)
      Call Write_rtl8019as(cr , &H22)

      Reset Watchdog

      If Minuty = 30 Then

         Call Cisnienie

         Call Getit(&B00000011)
         Dane = .01 * Dataword
         Dane = Dane - 46
         T_wew_str = Fusing(dane , "#.#")

         Call Getit(&B00000101)
         Dane = 0.0405 * Dataword
         Dane2 = Dataword * Dataword
         Dane2 = -0.0000028 * Dane2
         Dane = Dane - 4
         Dane = Dane + Dane2
         Wilg_str = Fusing(dane , "#.#")

         Call Temp_zew

         'Writeeeprom Kolumna , &HFF2

         Wiersz = Val(wilg_str)
         Wiersz = Wiersz / 2
         Wiersz = Wiersz + 9

         '9 wiersz to 1 na osi y

         'Call Bmp_pixel(kolumna , Wiersz , "b4.bmp" )
         Incr Kolumna


         If Kolumna = 159 Then Kolumna = 16
         Minuty = 0
      End If
      Reset Watchdog

Loop

End
'___________________________________________________________________ sekundnik

Sectic:

Incr Sekundy

   If Sekundy = 1 Then
      Incr Minuty
      Sekundy = 0
   End If

Return

'____________________________________________________________________ odczyt cisnienia
Sub Cisnienie
Local Cis_1 As Byte
Local Cis_2 As Byte
Local Odczyt As Integer
Local Odcz As Single

   I2cstart
   I2cwbyte &B10010001
   I2crbyte Cis_1 , Ack
   I2crbyte Cis_2 , Nack
   I2cstop

   Odczyt = Makeint(cis_2 , Cis_1)
   Odcz = Odczyt * 0.085
   Cisn_str = Fusing(odcz , "#.#")

End Sub

'____________________________________________________________________ obsługa ds18b20
Sub Temp_zew

Local Tz As Integer
Local Tzs As Single


   1wreset
   1wwrite &HCC
   1wwrite &H44
   Waitms 750
   1wreset
   1wwrite &HCC
   1wwrite &HBE
   Tz = 1wread(2)

   Tzs = Tz - 16
   Tzs = Tzs * 10
   Tzs = Tzs \ 16
   Tzs = Tzs \ 10

   T_zew_str = Fusing(tzs , "#.#")

End Sub
'____________________________________________________________________ obsługa sht11

Sub Getit(byval Wybor As Byte)

   Local Datavalue As Word
   Local Databyte As Byte

   Set Sck
   Reset Dataout
   Reset Sck
   Set Sck
   Set Dataout
   Reset Sck
   Shiftout Dataout , Sck , Wybor , 1
   Config Pinb.5 = Input
   Set Sck
   Reset Sck
   Waitus 10
   Bitwait Pinb.5 , Reset
   Shiftin Datain , Sck , Databyte , 1
   Datavalue = Databyte
   Config Pinb.5 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pinb.5 = Input
   Shiftin Datain , Sck , Databyte , 1
   Shift Datavalue , Left , 8
   Datavalue = Datavalue Or Databyte
   Dataword = Datavalue
   Config Pinb.5 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pinb.5 = Input
   Shiftin Datain , Sck , Databyte , 1
   Config Pinb.5 = Output
   Set Dataout
   Set Sck
   Reset Sck

End Sub
'____________________________________________________________________ obsługa wykresu bmp

Sub Bmp_pixel(byval Bmp_kolumna As Byte , Byval Bmp_wiersz As Byte , Byval Plik As String )

      Local Bmp_kolumna_byte As Byte
      Local Bmp_kolumna_bit As Byte
      Local Bmp_adres As Long
      Local Bmp_odczyt As Byte
      Local Bmp_wiersz_byte As Byte


      Bmp_kolumna_byte = Bmp_kolumna / 8                    'który bajt w wierszu
      Bmp_wiersz_byte = Bmp_wiersz * 20                     'szerokość rusunku 160 kolumn 20 bajtów
      Bmp_adres = Bmp_wiersz_byte + Bmp_kolumna_byte        'odnajdz współrzędne punktu
      Bmp_kolumna_bit = Bmp_kolumna Mod 8                   'który bit to szukana kolumna
      Bmp_kolumna_bit = 7 - Bmp_kolumna_bit                 'odwróć kolejność

      Bmp_adres = Bmp_adres + 62

      Open Plik For Binary As #2

      Get #2 , Bmp_odczyt , Bmp_adres                       'Odczytaj Bajt Do Edycji

      Set Bmp_odczyt.bmp_kolumna_bit                        'zapal pixel

      Put #2 , Bmp_odczyt , Bmp_adres                       'zapisz bajt

      Close #2

End Sub
'____________________________________________________________________ zapis do rtl

Sub Write_rtl8019as(regaddr , Regdata)
   Addrbus = Regaddr
   Databus_ddr = &HFF
   Databus = Regdata
      Waitus 1                                              '20
   Reset Iow_pin
   Waitus 4                                                 '50
   Set Iow_pin
   Waitus 1                                                 '20
   Databus_ddr = &H00
   Databus = &HFF
End Sub
'____________________________________________________________________ odczyt rtl

Sub Read_rtl8019as(regaddr)
   Databus_ddr = &H00
   Databus = &HFF
   Addrbus = Regaddr
   Reset Ior_pin
   Waitus 2                                                 '50
   Byte_read = _databus
   Waitus 1                                                 '40
   Set Ior_pin
End Sub

'____________________________________________________________________ rtl init
Sub Init_rtl8019as

            Databus_ddr = &H00
            Databus = &HFF
            Addrbus_ddr = &HBF
            Addrbus = &H00

            Set Iow_pin
            Set Ior_pin

            Call Read_rtl8019as(rstport)

            Call Write_rtl8019as(rstport , Byte_read)

            Waitms 10
            'check for good soft reset

            Call Read_rtl8019as(isr)

            Call Write_rtl8019as(cr , &H21)
            Waitms 2

            Call Write_rtl8019as(dcr , Dcrval)
            Call Write_rtl8019as(rbcr0 , &H00)
            Call Write_rtl8019as(rbcr1 , &H00)
            Call Write_rtl8019as(rcr , &H04)
            Call Write_rtl8019as(tpsr , Txtstart)
            Call Write_rtl8019as(tcr , &H02)
            Call Write_rtl8019as(pstart , Rxstart)
            Call Write_rtl8019as(bnry , Rxstart)
            Call Write_rtl8019as(pstop , Rxstop)
            Call Write_rtl8019as(cr , &H61)
            Waitms 2

            Call Write_rtl8019as(curr , Rxstart)

            For Hulp1 = 1 To 6
                 Call Write_rtl8019as(hulp1 , Mymac(hulp1))
            Next Hulp1

            Call Write_rtl8019as(cr , &H21)
            Call Write_rtl8019as(dcr , Dcrval)
            Call Write_rtl8019as(cr , &H22)
            Call Write_rtl8019as(isr , &HFF)
            Call Write_rtl8019as(imr , Imrval)
            Call Write_rtl8019as(tcr , Tcrval)

End Sub

'____________________________________________________________________ ovrrun rtl
Sub Overrun
   Call Read_rtl8019as(cr)
   Data_l = Byte_read
   Call Write_rtl8019as(cr , &H21)
   Waitms 2
   Call Write_rtl8019as(rbcr0 , &H00)
   Call Write_rtl8019as(rbcr1 , &H00)
   Hulp1 = Data_l And &H04
   If Hulp1 <> 0 Then
      Resend = 0
      Else
         If Hulp1 = 0 Then
            Call Read_rtl8019as(isr)
            Data_l = Byte_read
            Hulp1 = Data_l And &H02
            Hulp4 = Data_l And &H08
            Hulp3 = Hulp1 Or Hulp4
               If Hulp3 > 0 Then
                  Resend = 0
                  Else
                  Resend = 1
               End If
         End If
   End If
   Call Write_rtl8019as(tcr , &H02)
   Call Write_rtl8019as(cr , &H22)
   Call Write_rtl8019as(bnry , Rxstart)
   Call Write_rtl8019as(cr , &H62)
   Call Write_rtl8019as(curr , Rxstart)
   Call Write_rtl8019as(cr , &H22)
   Call Write_rtl8019as(isr , &H10)
   Call Write_rtl8019as(tcr , Tcrval)
End Sub
'____________________________________________________________________ odbierz pakiet eth

Sub Getpacket
   Call Write_rtl8019as(cr , &H1A)
   For I = 0 To 4
      Call Read_rtl8019as(rdmaport)
      Pageheader(i + 1) = Byte_read
   Next I
   'watch it. overlay variables
   Result16h = T_enetpacketlenh
   Result16l = T_enetpacketlenl
   Rxlen = Result16
   Hulp2 = Rxlen + 1
   For I = 1 To Hulp2
      Call Read_rtl8019as(rdmaport)
      'dump any bytes that will overrun the receive buffer
      If I < 1500 Then
         Packet(i + 1) = Byte_read
      End If

   Next I
   Hulp1 = Byte_read And Rdc
   If Hulp1 <> 64 Then
      Call Read_rtl8019as(isr)
   End If

   Call Write_rtl8019as(isr , &HFF)

   ' Routine to process an ARP packet
   '
   If T_enetpackettype = &H0608 Then
      If T_arp_hwtype1 = &H01 Then

         If T_arp_prttype1 = &H00 Then

            If T_arp_hwlen = &H06 Then

               If T_arp_prlen = &H04 Then

                  If T_arp_op1 = &H01 Then

                     If My_ip = T_arp_tipaddr Then

                             Call Arp
                      End If
                  End If
               End If
            End If
         End If
      End If
   End If


   ' Routine to go ahead with icmp or udp
   '
   If T_enetpackettype = &H0008 Then
         If T_ip_destaddr = My_ip Then
            Select Case T_ip_proto
               Case Prot_icmp : Call Icmp                   ' ARP
               Case Prot_tcp : Call Tcp                     ' HTTP
               Case Prot_udp : Call Udp                     ' UDP
            End Select
         End If
   End If
End Sub


Sub Icmp
         'set echo reply
         T_icmp_type = &H00
         T_icmp_code = &H00
         'setup the IP-header
         Call Setipaddrs
         Call Icmp_checksum
         Call Echopacket
End Sub

Sub Icmp_checksum
         'clear the ICMP checksum
         T_icmp_cksum = &H00
         'calculate the ICMP checksum
         I_header_length = T_ip_pktlen1 - 20
         'I_header_length = I_header_length - 20
         I_odd = I_header_length Mod 2
         '14 for MAC-part
         '20 for IP-header
         'start on 35
         'ip_pktlen = 00 3c (60)
         'icmp-packetlengte = ip_pktlen - ip_header
         I_chksum32 = 0
         'Total packetlength - ip_header - 1
         Hulp6h = T_ip_pktlen0
         Hulp6l = T_ip_pktlen1
         Val1 = 35
         Val2 = Hulp6 + 13
         Call General_part_checksum(val1 , Val2)
         T_icmp_cksum0 = Val3
         T_icmp_cksum1 = Val4
End Sub

Sub Arp
         'Start the NIC
         Call Write_rtl8019as(cr , &H22)
         'load beginning page for transmit buffer
         Call Write_rtl8019as(tpsr , Txtstart)
         'set start address for remote DMA operation
         Call Write_rtl8019as(rsar0 , &H00)
         Call Write_rtl8019as(rsar1 , &H40)
         'clear the interrupts
         Call Write_rtl8019as(isr , &HFF)
         'load data byte count for remote DMA
         Call Write_rtl8019as(rbcr0 , &H40)
         Call Write_rtl8019as(rbcr1 , &H00)
         'do remote write operation
         Call Write_rtl8019as(cr , &H12)
         'write destination MAC address

         Call Write_dest_mac

         For I = 1 To 6
             Call Write_rtl8019as(rdmaport , Mymac(i))
         Next I

          Call Write_rtl8019as(rdmaport , &H08)
          Call Write_rtl8019as(rdmaport , &H06)
          Call Write_rtl8019as(rdmaport , &H00)
          Call Write_rtl8019as(rdmaport , &H01)
          Call Write_rtl8019as(rdmaport , &H08)
          Call Write_rtl8019as(rdmaport , &H00)
          Call Write_rtl8019as(rdmaport , &H06)
          Call Write_rtl8019as(rdmaport , &H04)
          Call Write_rtl8019as(rdmaport , &H00)
          Call Write_rtl8019as(rdmaport , &H02)

          For I = 1 To 6
          Call Write_rtl8019as(rdmaport , Mymac(i))
          Next I

          For I = 1 To 4
            Call Write_rtl8019as(rdmaport , Myip(i))
          Next I

          Call Write_dest_mac
          Call Write_rtl8019as(rdmaport , T_arp_sipaddr0)
          Call Write_rtl8019as(rdmaport , T_arp_sipaddr1)
          Call Write_rtl8019as(rdmaport , T_arp_sipaddr2)
          Call Write_rtl8019as(rdmaport , T_arp_sipaddr3)


         For I = 0 To 21
            Call Write_rtl8019as(rdmaport , &H00)
         Next I

         'make sure the DMA operation has succesfully completed
         Byte_read = 0
         Do
            Hulp1 = Byte_read And Rdc
            Call Read_rtl8019as(isr)
         Loop Until Hulp1 = 0
         'load numbers of bytes to be transmitted
         Call Write_rtl8019as(tbcr0 , &H40)
         Call Write_rtl8019as(tbcr1 , &H00)
         'send the contents of the transmit buffer onto the network
         Call Write_rtl8019as(cr , &H24)

End Sub

Sub Write_dest_mac
         Call Write_rtl8019as(rdmaport , T_enetpacketsrc0)
        ' Print Hex(t_enetpacketsrc0)
         Call Write_rtl8019as(rdmaport , T_enetpacketsrc1)
        ' Print Hex(t_enetpacketsrc1)
         Call Write_rtl8019as(rdmaport , T_enetpacketsrc2)
        ' Print Hex(t_enetpacketsrc2)
         Call Write_rtl8019as(rdmaport , T_enetpacketsrc3)
        ' Print Hex(t_enetpacketsrc3)
         Call Write_rtl8019as(rdmaport , T_enetpacketsrc4)
        ' Print Hex(t_enetpacketsrc4)
         Call Write_rtl8019as(rdmaport , T_enetpacketsrc5)
        ' Print Hex(t_enetpacketsrc5)
End Sub

' Routine to handle the source/destination address
'
Sub Setipaddrs
         T_ip_destaddr = T_ip_srcaddr
         'make ethernet module IP address source address
         T_ip_srcaddr = My_ip
         Call Packetshape
         Call Ip_header_checksum
End Sub


' Routine to echo a complete packet
'
Sub Echopacket
         Call Write_rtl8019as(cr , &H22)
         Call Write_rtl8019as(tpsr , Txtstart)
         Call Write_rtl8019as(rsar0 , &H00)
         Call Write_rtl8019as(rsar1 , &H40)
         Call Write_rtl8019as(isr , &HFF)
         Hulp1 = T_enetpacketlenl - 4
         Call Write_rtl8019as(rbcr0 , Hulp1)
         Call Write_rtl8019as(rbcr1 , T_enetpacketlenh)
         Call Write_rtl8019as(cr , &H12)

         Result16h = T_enetpacketlenh
         Result16l = T_enetpacketlenl
         Result16 = Result16 - 4

         Txlen = Result16
         'write the complete packet to the RTL8019AS from packet(1) to packet(txlen+1)
         Hulp2 = Txlen + 1
         For I = 1 To Hulp2
            Call Write_rtl8019as(rdmaport , Packet(i))
         Next I
         Byte_read = 0
         While Hulp1 <> 0
              Hulp1 = Byte_read And Rdc
              Call Read_rtl8019as(isr)
         Wend
         Hulp1 = T_enetpacketlenl - 4
         Call Write_rtl8019as(tbcr0 , Hulp1)
         Call Write_rtl8019as(tbcr1 , T_enetpacketlenh)
         Call Write_rtl8019as(cr , &H24)
End Sub


Sub Packetshape                                             'zamiana adresów mac
         'move hardware source address to destination address
         T_enetpacketdest0 = T_enetpacketsrc0
         T_enetpacketdest1 = T_enetpacketsrc1
         T_enetpacketdest2 = T_enetpacketsrc2
         T_enetpacketdest3 = T_enetpacketsrc3
         T_enetpacketdest4 = T_enetpacketsrc4
         T_enetpacketdest5 = T_enetpacketsrc5
         ' 'Make ethernet module mac address the source address
         T_enetpacketsrc0 = Mymac(1)
         T_enetpacketsrc1 = Mymac(2)
         T_enetpacketsrc2 = Mymac(3)
         T_enetpacketsrc3 = Mymac(4)
         T_enetpacketsrc4 = Mymac(5)
         T_enetpacketsrc5 = Mymac(6)
End Sub


Sub Ip_header_checksum

         Local Ip_header_length As Byte
         'calculate the IP header checksum

         T_ip_hdr_cksum = &H00
         I_chksum32 = 0

         Ip_header_length = T_ip_vers_len And &H0F
         Ip_header_length = 4 * Ip_header_length

         I_odd = 0

         Val1 = 15
         Val2 = &H0E + Ip_header_length
         Call General_part_checksum(val1 , Val2)
         T_ip_hdr_cksum0 = Val3
         T_ip_hdr_cksum1 = Val4
End Sub

Sub Udp
   Local Licznik As Word
   Local Znak As Byte
   Local Udp_txt As String * 48
   Print "udp"
   Udp_txt = ""

   Licznik = 302
   For Hulp2 = 1 To 48
        Znak = Peek(licznik)
        Udp_txt = Udp_txt + Chr(znak)
        Incr Licznik
   Next Hulp2

   'From within a VB-program


   If T_udp_destport = &H8813 Then

        Select Case T_udp_data
             Case &H01 : Call Relayon(1)
             Case &H02 : Call Relayon(2)
             Case &H03 : Call Relayon(3)
             Case &H04 : Call Relayon(4)
             Case &HA1 : Call Relayoff(5)
             Case &HA2 : Call Relayoff(6)
             Case &HA3 : Call Relayoff(7)
             Case &HA4 : Call Relayoff(8)
        End Select

        If Udp_txt = Triggerstring Then

              Temp_send = T_wew_str + " " + T_zew_str + " " + Cisn_str + " " + Wilg_str

             'Build The Ip Header
             Call Setipaddrs
             'swap the UDP source and destinations port
             Swap T_udp_srcport0 , T_udp_destport0
             Swap T_udp_srcport1 , T_udp_destport1
             Call Udp_checksum
             Call Write_rtl8019as(cr , &H22)
             Call Echopacket

        End If

   Elseif T_udp_srcport1 = 123 Then                         ' &h0025 NTP protocol
         Call Ntp



   End If
End Sub


Sub Ntp

S(1) = Packet(43)
S(2) = Packet(44)
S(3) = Packet(45)
S(4) = Packet(46)

Swap S(1) , S(4) : Swap S(2) , S(3)
L2 = L1 + 1139293696
L2 = L2 + 3600                                              ' offset UTC + 1 hour
Print "Date : " ; Date(l2)
Print "Time : " ; Time(l2)
End Sub


Sub Relayon(x)

End Sub

Sub Relayoff(x)

End Sub


' Routine to calculate the Udp-checksum
'
Sub Udp_checksum
   T_udp_chksum0 = &H00
   T_udp_chksum1 = &H00
   'checksum TCP header
   I_chksum32 = 0
   I_value16h = T_ip_srcaddr0
   I_value16l = T_ip_srcaddr1
   I_chksum32 = I_chksum32 + I_value16
   I_value16h = T_ip_srcaddr2
   I_value16l = T_ip_srcaddr3
   I_chksum32 = I_chksum32 + I_value16
   I_value16h = T_ip_destaddr0
   I_value16l = T_ip_destaddr1
   I_chksum32 = I_chksum32 + I_value16
   I_value16h = T_ip_destaddr2
   I_value16l = T_ip_destaddr3
   I_chksum32 = I_chksum32 + I_value16
   'proto
   I_chksum32 = I_chksum32 + T_ip_proto
   'packet length
   I_value16h = T_udp_len0
   I_value16l = T_udp_len1
   I_chksum32 = I_chksum32 + I_value16
   I_odd = T_udp_len1 Mod 2
   Result16h = T_udp_len0
   Result16l = T_udp_len1
   'udp_srcport0 = packet(&h23)
   Val1 = &H23
   Val2 = &H23 + Result16
   Val2 = Val2 - 2
   Call General_part_checksum(val1 , Val2)
   T_udp_chksum0 = Val3
   T_udp_chksum1 = Val4
End Sub




' Subroutine to initialize the LCD-display


' TCP
'
Sub Tcp

         If Tcp_destporth = 0 Then
            Select Case Tcp_destportl
               Case 80 : Call Http
            End Select
         End If

End Sub


''
'*************************************************************************************


Sub Http

         Local Msg_temp2 As String * 10
         Local Z As Word
         Local Ztemp As Word
         Local Tempstring2 As String * 20
         Local Templong1 As Long
         Local B1 As Byte
         Local Nazwa_pliku As String * 7

         Adres_ip = Str(t_ip_srcaddr0) + "." + Str(t_ip_srcaddr1) + "." + Str(t_ip_srcaddr2) + "." + Str(t_ip_srcaddr3)

         Result16h = T_ip_pktlen0
         Result16l = T_ip_pktlen1

         Hulp1 = T_ip_vers_len And &H0F
         Hulp1 = Hulp1 * 4
         ' calculate TCP header length
         ' MSN is length / 4
         Hulp2 = Tcp_hdr And &HF0
         Shift Hulp2 , Right , 4
         Hulp2 = Hulp2 * 4
         Tcpdatalen_in = Result16 - Hulp1
         Tcpdatalen_in = Tcpdatalen_in - Hulp2

         If Tcp_syn = 1 Then

                  Tcpdatalen_in = 1
                  Call Setup_packet

                  Swap Tcp_srcportl , Tcp_destportl
                  Swap Tcp_srcporth , Tcp_destporth

                  Call Assemble_ack
                  Call Tcpseqtomyseq

                  Tcp_flags = 0
                  Set Tcp_syn
                  Set Tcp_ack

                  Call Tcp_checksum
                  Call Echopacket
                  Exit Sub

         End If

         If Tcp_fin = 1 Then

               Incr Tcpdatalen_in

               Incoming_ack0 = Tcp_acknum0
               Incoming_ack1 = Tcp_acknum1
               Incoming_ack2 = Tcp_acknum2
               Incoming_ack3 = Tcp_acknum3

               If Incoming_ack <= Expected_ack Then

                  Templong1 = Expected_ack - Incoming_ack
                  My_seqnum = Expected_ack - Templong1

               End If

               Expected_ack = My_seqnum + Tcpdatalen_out
               Tcpdatalen_out = 0                           ' dodane by wysylal echo

               Set Tcp_fin
               Set Tcp_ack

               Call Send_tcp_packet
               Exit Sub
         End If
  '__________________________________________________________________

         If Tcp_ack = 1 And Tcp_fin = 0 Then

               Tcp_flags = 0
               Incoming_ack0 = Tcp_acknum0
               Incoming_ack1 = Tcp_acknum1
               Incoming_ack2 = Tcp_acknum2
               Incoming_ack3 = Tcp_acknum3


               If Tcpdatalen_in > 0 Then

                     Tempstring2 = ""

                     For Z = 55 To 59
                        Tempstring2 = Tempstring2 + Chr(packet(z))
                     Next Z
                     My_seqnum = Incoming_ack

                     Pakiet_adr = &H37

                     If Tempstring2 = "GET /" Then

  '___________________________________________________________________ obsługa index.htm

                       If Chr(packet(z)) = " " Then
                           Open "index.htm" For Input As #2

                           Do

                              Line Input #2 , Html_plik
                              Msg_temp2 = Right(html_plik , 4)

                              If Msg_temp2 = "ZXC1" Then Exit Do

                              Call Zapisz_pakiet

                           Loop
                            Set Tcp_fin
                            Close #2
  '___________________________________________________________________ obsługa strony z danymi 1.htm

                       Elseif Chr(packet(z)) = "1" Then

                           Open "1.htm" For Input As #2

                           Do

                              Line Input #2 , Html_plik
                              Msg_temp2 = Right(html_plik , 4)

                              Select Case Msg_temp2

                                    Case "ZXC1"
                                         Exit Do
                                    Case "ZXC2"
                                         Html_plik = "http://www.meteos.com.pl"
                                    Case "ZXC3"
                                         Html_plik = T_zew_str + " °C"
                                    Case "ZXC4"
                                         Html_plik = T_wew_str + " °C"
                                    Case "ZXC5"
                                         Html_plik = Cisn_str + " hPa"
                                    Case "ZXC6"
                                         Html_plik = Wilg_str + " %"
                                    Case "ZXC7"
                                         Html_plik = Adres_ip
                                    Case "ZXC8"
                                         'Html_plik = Time$
                              End Select

                              Call Zapisz_pakiet

                           Loop
                            Set Tcp_fin
                            Close #2
  '___________________________________________________________________ obsługa podstron

                       Elseif Chr(packet(z)) = "h" Then

                           Nazwa_pliku = Chr(packet(z))
                           Incr Z
                           Nazwa_pliku = Nazwa_pliku + Chr(packet(z))
                           Nazwa_pliku = Nazwa_pliku + ".htm"

                           Open Nazwa_pliku For Input As #2

                           Do

                              Line Input #2 , Html_plik
                              Msg_temp2 = Right(html_plik , 4)

                              If Msg_temp2 = "ZXC1" Then Exit Do

                              Call Zapisz_pakiet

                            Loop

                            Set Tcp_fin
                            Close #2
  '___________________________________________________________________ obsluga PNG

                        Elseif Chr(packet(z)) = "p" Then

                            Nazwa_pliku = Chr(packet(z))
                            Incr Z
                            Nazwa_pliku = Nazwa_pliku + Chr(packet(z))
                            Nazwa_pliku = Nazwa_pliku + ".png"

                            Open Nazwa_pliku For Binary As #2

                            Do
                               Get #2 , B1
                               Packet(pakiet_adr) = B1
                               Incr Pakiet_adr
                            Loop Until Eof(#2) <> 0

                            Set Tcp_fin
                            Close #2
  '___________________________________________________________________ obsługa BMP

                       Elseif Chr(packet(z)) = "b" Then

                            Nazwa_pliku = Chr(packet(z))
                            Incr Z
                            Nazwa_pliku = Nazwa_pliku + Chr(packet(z))
                            Nazwa_pliku = Nazwa_pliku + ".bmp"

                            Open Nazwa_pliku For Binary As #2

                            Do
                               Get #2 , B1
                               Packet(pakiet_adr) = B1
                               Incr Pakiet_adr
                            Loop Until Eof(#2) <> 0
                            Set Tcp_fin
                            Close #2
  '___________________________________________________________________ obsługa favicon

                        Elseif Chr(packet(z)) = "f" Then
                            Open "favicon.ico" For Binary As #2

                            Do
                               Get #2 , B1
                               Packet(pakiet_adr) = B1
                               Incr Pakiet_adr
                            Loop Until Eof(#2) <> 0
                            Set Tcp_fin
                            Close #2

                        End If
  '___________________________________________________________________koniec GET


                    Elseif Tempstring2 = "POST " Then


                         Dl_pakiet = Makeint(t_ip_pktlen1 , T_ip_pktlen0)
                         Dl_pakiet = Dl_pakiet + 14

                         Pakiet_haslo = ""
                         For Z = 1 To 6
                           Print Chr(packet(dl_pakiet))
                           Pakiet_haslo = Chr(packet(dl_pakiet)) + Pakiet_haslo
                           Decr Dl_pakiet
                         Next Z

                         If Pakiet_haslo = "CHANGE_ME" Then            ' archive copy: original password removed
                            Open "haslo.htm" For Input As #2
                         Else
                            Open "hasloz.htm" For Input As #2
                         End If
                           Do

                              Line Input #2 , Html_plik
                              Msg_temp2 = Right(html_plik , 4)

                              If Msg_temp2 = "ZXC1" Then Exit Do

                              Call Zapisz_pakiet

                           Loop
                            Set Tcp_fin
                            Close #2




                         Print "haslo: ";
                         Print Pakiet_haslo




                         '(
                         Do
                           If Packet(z) = &H0A Then
                              Incr Z
                              Pakiet_haslo = ""
                              If Packet(z) = 104 then         '"h"
                                 For I = 1 To 5
                                 Pakiet_haslo = Pakiet_haslo + Chr(packet(z) )
                                 Incr Z
                                 Next I
                                 Incr Z
                                 For I = 1 To 5
                                 Pakiet_haslo = Pakiet_haslo + Chr(packet(z) )
                                 Incr Z
                                 Next I

                                 Exit Do
                              End If
                           End If
                         Decr Dl_pakiet
                         Loop Until Dl_pakiet = 0
')
                    End If


               Tcpdatalen_out = Pakiet_adr - 55             'minus headerlength
               Expected_ack = My_seqnum + Tcpdatalen_out
               Set Tcp_ack
               Call Send_tcp_packet
               End If



         End If
'___________________________________________________________________



End Sub

'***************************************************************************************

Sub Zapisz_pakiet

Local Temp_txt As String * 1
         For Y = 1 To Len(html_plik)
            Temp_txt = Mid(html_plik , Y , 1)
            Packet(pakiet_adr) = Asc(temp_txt)
            Incr Pakiet_adr
         Next Y

End Sub



Sub Tcp_checksum
         Local Whulp1 As Word
         Local Whulp2 As Word
         Local Whulp3 As Word
         Local Tempword2 As Word
         Tcp_cksum = 0
         I_chksum32 = 0
         Tempwordh = T_ip_srcaddr0
         Tempwordl = T_ip_srcaddr1
         I_chksum32 = Tempword
         Tempwordh = T_ip_srcaddr2
         Tempwordl = T_ip_srcaddr3
         I_chksum32 = I_chksum32 + Tempword
         Tempwordh = T_ip_destaddr0
         Tempwordl = T_ip_destaddr1
         I_chksum32 = I_chksum32 + Tempword
         Tempwordh = T_ip_destaddr2
         Tempwordl = T_ip_destaddr3
         I_chksum32 = I_chksum32 + Tempword
         I_chksum32 = I_chksum32 + T_ip_proto

         Tempwordh = T_ip_pktlen0
         Tempwordl = T_ip_pktlen1
         Tempword2 = T_ip_vers_len And &H0F
         Tempword2 = Tempword2 * 4
         I_chksum32 = I_chksum32 + Tempword
         I_chksum32 = I_chksum32 - Tempword2


         Whulp2 = Tempword - 20
         Whulp2 = Whulp2 + &H23
         Whulp2 = Whulp2 - 2

         Val1 = &H23
         Val2 = Whulp2
         I_odd = Val2 - Val1
         I_odd = I_odd Mod 2

         Call General_part_checksum(val1 , Val2)
         Tcp_cksumh = Val3
         Tcp_cksuml = Val4
End Sub


' Send the TCP-packet, a bit different then echopacket
'
Sub Send_tcp_packet

   Ip_packet_len = 40 + Tcpdatalen_out

   T_ip_pktlen1 = Low(ip_packet_len)
   T_ip_pktlen0 = High(ip_packet_len)

   Call Setup_packet

   Swap Tcp_srcporth , Tcp_destporth
   Swap Tcp_srcportl , Tcp_destportl

   Call Assemble_ack
   Call Tcpseqtomyseq
   Call Tcp_checksum

   Txlen = Ip_packet_len + 14

   If Txlen < 60 Then
      Txlen = 60
   End If

   Call Write_rtl8019as(cr , &H22)
   Call Write_rtl8019as(tpsr , Txstart)
   Call Write_rtl8019as(rsar0 , &H00)
   Call Write_rtl8019as(rsar1 , &H40)
   Call Write_rtl8019as(isr , &HFF)
   Hulp1 = Low(txlen)
   Call Write_rtl8019as(rbcr0 , Hulp1)
   Hulp1 = High(txlen)
   Call Write_rtl8019as(rbcr1 , Hulp1)
   Call Write_rtl8019as(cr , &H12)


   For I = 1 To Txlen
      Call Write_rtl8019as(rdmaport , Packet(i))
   Next

   'make sure the DMA operation has succesfully completed
   Byte_read = 0

   Do
      Hulp1 = Byte_read And Rdc
      Call Read_rtl8019as(isr)
   Loop Until Hulp1 = 0

   Hulp1 = Low(txlen)
   Call Write_rtl8019as(tbcr0 , Hulp1)
   Hulp1 = High(txlen)
   Call Write_rtl8019as(tbcr1 , Hulp1)
   Call Write_rtl8019as(cr , &H24)

End Sub


Sub Setup_packet

   Call Packetshape                                         'zamiana mac
   'zamiana adresów IP
   T_ip_destaddr = T_ip_srcaddr
   T_ip_srcaddr = My_ip
   Call Ip_header_checksum

End Sub

Sub General_part_checksum(byval Val1 As Byte , Byval Val2 As Word)
   For I_x = Val1 To Val2 Step 2
      I_value16h = Packet(i_x)
      Hulp3 = I_x + 1
      I_value16l = Packet(hulp3)
      I_chksum32 = I_chksum32 + I_value16
   Next I_x
   If I_odd = 1 Then
      Incr Val2
      I_value16h = Packet(val2)
      I_value16l = 0
      I_chksum32 = I_chksum32 + I_value16
   End If
   I_checksum16 = Highw(i_chksum32)
   I_checksum16 = I_checksum16 + I_chksum32                 ' only 16 lower bits of i_chksum32 is taken...
   I_checksum16 = Not I_checksum16
   Val3 = High(i_checksum16)
   Val4 = Low(i_checksum16)
End Sub

Sub Assemble_ack
   Client_seqnum0 = Tcp_seqnum0
   Client_seqnum1 = Tcp_seqnum1
   Client_seqnum2 = Tcp_seqnum2
   Client_seqnum3 = Tcp_seqnum3
   Client_seqnum = Client_seqnum + Tcpdatalen_in
   Tcp_acknum0 = Client_seqnum0
   Tcp_acknum1 = Client_seqnum1
   Tcp_acknum2 = Client_seqnum2
   Tcp_acknum3 = Client_seqnum3
End Sub

Sub Tcpseqtomyseq
   Tcp_seqnum0 = My_seqnum0
   Tcp_seqnum1 = My_seqnum1
   Tcp_seqnum2 = My_seqnum2
   Tcp_seqnum3 = My_seqnum3
End Sub

Sub Read_ip

    Myip(1) = 192
    Myip(2) = 168
    Myip(3) = 1
    Myip(4) = 100                                 ' archive copy: example address

  End Sub

'
Sub Read_mac
    Mymac(1) = &H02
    Mymac(2) = &H00
    Mymac(3) = &H00
    Mymac(4) = &H00
    Mymac(5) = &H00
    Mymac(6) = &H01                                ' archive copy: example locally administered MAC

End Sub



Sub Ntp_get
Dim T_byte1 As Byte

      'MAC-header
      'Destination hardware address            ' You have to put your router-mac-address here
      T_enetpacketdest0 = &H00                              '00-1D-0F-F1-32-B4 MAC-address of my router
      T_enetpacketdest1 = &H1D
      T_enetpacketdest2 = &H0F
      T_enetpacketdest3 = &HF1
      T_enetpacketdest4 = &H32
      T_enetpacketdest5 = &HB4
      ' source (own source)
      T_enetpacketsrc0 = Mymac(1)
      T_enetpacketsrc1 = Mymac(2)
      T_enetpacketsrc2 = Mymac(3)
      T_enetpacketsrc3 = Mymac(4)
      T_enetpacketsrc4 = Mymac(5)
      T_enetpacketsrc5 = Mymac(6)
      T_enetpackettype = &H0008                             ' = &h0800
      ' fill IP-header
      Packet(15) = &H45
      Packet(16) = &H00
      Packet(17) = &H00
      Packet(18) = &H30
      Packet(19) = &H4A
      Packet(20) = &HA5
      Packet(21) = &H00
      Packet(22) = &H00
      Packet(23) = &H80
      'protocol (ICMP=1, TCP=6, UDP=11) 24
      T_ip_proto = &H11
      'header checksum   '25, 26
      'IP address of source
      T_ip_srcaddr0 = Myip(1)
      T_ip_srcaddr1 = Myip(2)
      T_ip_srcaddr2 = Myip(3)
      T_ip_srcaddr3 = Myip(4)
      'IP address of destination                                      'you have to put the IP-number of
      T_ip_destaddr0 = 212                                  ' the NTP-server here (public: tempus1.gum.gov.pl)
      T_ip_destaddr1 = 244
      T_ip_destaddr2 = 36
      T_ip_destaddr3 = 227
      'UDP-header
      T_udp_srcport0 = 0
      T_udp_srcport1 = 123
      T_udp_destport0 = 0
      T_udp_destport1 = 123

      T_udp_len0 = &H00
      T_udp_len1 = &H1C

      Packet(43) = &HD9                                     'flagi
      Packet(44) = &H00                                     'stratum
      Packet(45) = &H0A                                     'Poll Interval
      Packet(46) = &HEC                                     'precision

      For T_byte1 = 47 To 91
          Packet(t_byte1) = &H00
      Next T_byte1



Call Ip_header_checksum
Call Udp_checksum
Call Echopacket
End Sub