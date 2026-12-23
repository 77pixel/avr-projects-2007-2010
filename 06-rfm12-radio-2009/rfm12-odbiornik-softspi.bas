$regfile = "M32def.dat"
$crystal = 8000000

'-----------------------------------------------------



Dim I As Byte

Dim Data_out As Word
Dim Data_in As Word

Dim Data_to_send As Byte
Dim Received_data As Byte
Dim Rfm12_byte_rx As Byte

Dim Bufor(7) As Byte
Dim Adres As Byte At Bufor + 0 Overlay
Dim Temp_integer As Integer At Bufor + 1 Overlay
Dim Bateria As Word At Bufor + 3 Overlay
Dim Crc As Byte At Bufor + 6 Overlay
Dim Temptemp As Single
Dim Temperatura As String * 6
Dim A As Byte
Dim B As Byte

'-----------------------------------------------------
Rf_sck Alias Portd.0
Rf_sdo Alias Pind.4

Rf_sdi Alias Portd.1
Rf_nsel Alias Portd.7
Rf_nirq Alias Pind.3


'-----------------------------------------------------
Portd = &B11110000


Config Portd = &B11100011
'Config Int0 = Falling
'On Int0 Odczyt

Cls

Wait 1
Gosub Rf12_init
Lcd "init"
Wait 1
Cls

'Enable Int0
'Enable Interrupts


Do




 ' Locate 1 , 1
 ' Lcd Rfm12_byte_rx

  Gosub Rfm12_rx
  If Rfm12_byte_rx = 1 Then

             Gosub Rfm12_rx
             Bufor(2) = Rfm12_byte_rx
             Gosub Rfm12_rx
             Bufor(3) = Rfm12_byte_rx
             Temptemp = Temp_integer - 16
             Temptemp = Temptemp \ 16
             Temperatura = Fusing(temptemp , "#.#")



  Else
             For A = 1 To 7
             Bufor(a) = 0
         Next A


   End If


 Locate 1 , 1
 Lcd Temperatura
Loop
End


Odczyt:
 B = 1

Return


Rfm12_rx:

  Data_out = &H82C8
  Gosub Rf12_wrt_cmd_2
  Data_out = &HCA81
  Gosub Rf12_wrt_cmd_2
  Data_out = &HCA83
  Gosub Rf12_wrt_cmd_2
  While Rf_sdo = 0
  Wend
  Gosub Rf12_receive
  Rfm12_byte_rx = Data_in
  Data_out = &H8208
  Gosub Rf12_wrt_cmd_2

Return



'-----------------------------------------------------
Rf12_init:

    Data_out = &HC0E0                                       'El,Ef,868band,12.0pf                80E8     12.5pf
    Gosub Rf12_wrt_cmd_2
    Data_out = &H80D7                                       '!er,!ebb,et,es,ex,!eb,!ew,dc        8298     er,!ebb,!et,es,ex,!eb,!ew,!dc
    Gosub Rf12_wrt_cmd_2
    Data_out = &HC2AB
    Gosub Rf12_wrt_cmd_2
    Data_out = &HCA81                                       '4.8kbps                             C611     19.2kbps
    Gosub Rf12_wrt_cmd_2
    Data_out = &HE000                                       'VDI,FAST,134kHz,0dBm,-103dBm
    Gosub Rf12_wrt_cmd_2
    Data_out = &HC800                                       'AL,!ml,DIG,DQD4
    Gosub Rf12_wrt_cmd_2
    Data_out = &HC4F7                                       'FIFO8,SYNC,!ff,DR
    Gosub Rf12_wrt_cmd_2
    Data_out = &HA620                                       'SYNC=2DD4;
    Gosub Rf12_wrt_cmd_2
    Data_out = &H949C                                       '@PWR,NO RSTRIC,!st,!fi,OE,EN
    Gosub Rf12_wrt_cmd_2
    Data_out = &HC610                                       '!mp,90kHz,MAX OUT
    Gosub Rf12_wrt_cmd_2
    Data_out = &H9860                                       'OB1,OB0, LPX,!ddy,DDIT,BW0          CC17     !OB1,!OB0, LPX,!ddy,DDIT,BW0
    Gosub Rf12_wrt_cmd_2

Return

Rf12_receive:

  Do
      Data_out = &H0000
      Gosub Rf12_wrt_cmd_2

  Loop Until Data_in.15 = 1

  Data_out = &HB000
  Gosub Rf12_wrt_cmd_2

Return
'-----------------------------------------------------
Rf12_wrt_cmd_2:

    Rf_sck = 0
    Rf_nsel = 0
    Data_in = 0

    For I = 0 To 15
        Rf_sdi = Data_out.15
        Shift Data_out , Left , 1
        Rf_sck = 1
        Shift Data_in , Left , 1
        Data_in.0 = Rf_sdo
        Rf_sck = 0
    Next I

    Rf_sck = 0
    Rf_nsel = 1
Return