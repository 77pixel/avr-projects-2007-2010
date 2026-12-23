                           '  $sim
Dim Ctr As Byte
Dim Dataword As Word
Dim Command As Byte
Dim Dis As String * 6
Dim Dis2 As String * 6
Dim H As String * 6
Dim Odczyt As Integer
Dim T As Single
Dim Calc As Single
Dim Calc2 As Single
Dim Rhlinear As Single
Dim Rhlintemp As Single
Dim Tempc As Single
Dim Bottomline As String * 16
Dim Tekst As String * 100
Dim Bpos As Byte
Dim Poz As Byte
Dim Od1 As Byte
Dim Od2 As Byte
Dim D As Word
Dim Dmin As Word
Dim Dmax As Word
Dim A As String * 8
Dim Wynik As Word
Dim Wynikl As Single
Dim I As Byte
Dim Wyswietl As Byte


Const C1 = -4
Const C2 = 0.0405
Const C3 = -0.0000028
Const T1c = .01
Const T2 = .00008

Declare Sub Getit()

Config 1wire = Pind.1
Config Pind.5 = Output                                      'sck
Config Pind.6 = Output                                      'datain

Sck Alias Portd.5
Dataout Alias Portd.6
Datain Alias Pind.6

Set Dataout
For Ctr = 1 To 12
 Set Sck
 Waitus 2
 Reset Sck
 Waitus 2
Next Ctr

Cursor Off
Cls
Wyswietl = 1

'******************* PETLA GLOWNA *********************************************
Do

 Locate 1 , 1
 Lcd "METEO STACJA"

 'Gosub Temp
 'Gosub Cisnienie

 Command = &B00000011
 'Call Getit                                                 'Get the temperature, puts result in "dataword" for us
 Tempc = T1c * Dataword                                     'get celcius for later calculations and for "the rest of the world"
 Tempc = Tempc - 40

 Command = &B00000101
 'Call Getit                                                 'get the humidity
 Calc = C2 * Dataword
 Calc2 = Dataword * Dataword                                'that "2" in the datasheet sure looked like a footnote for a couple days, nope it means "squared"!
 Calc2 = C3 * Calc2
 Calc = Calc + C1
 Rhlinear = Calc + Calc2

 Dis = Fusing(tempc , "##.##")
 Dis2 = Fusing(rhlinear , "##.##")

 'Tekst = "Wewnatrz: " + Dis + " C   Zewnatrz: " + H + " C   Wilgotnosc: " + Dis2 + " %   Cisnienie: " + A + " hPa  "

If Wyswietl >= 5 Then Wyswietl = 1

Select Case Wyswietl

  Case 1
  Tekst = "Wew.:  " + Dis + " C  "
  Gosub Obsluga


  Case 2
  Tekst = "Zew.:  " + H + " C  "
  Gosub Obsluga


  Case 3
  Tekst = "Wilg.:  " + Dis2 + " C "
  Gosub Obsluga


  Case 4
  Tekst = "Cis.: " + A + " hPa"
  Gosub Obsluga

End Select
Incr Wyswietl
Loop

'******************* SH11 SERIAL (TEMP WEW I WILGOTNOSC)***********************

Sub Getit()

   Local Datavalue As Word
   Local Databyte As Byte
   Set Sck
   Reset Dataout
   Reset Sck
   Set Sck
   Set Dataout
   Reset Sck
   Shiftout Dataout , Sck , Command , 1
   Config Pind.6 = Input                                    'datain
   Set Sck                                                  'click one more off
   Reset Sck
   Waitus 10                                                'no idea why, but it doesn't work without it!
   Bitwait Pind.6 , Reset                                   'wait for the chip to have data ready
   Shiftin Datain , Sck , Databyte , 1                      'get the MSB
   Datavalue = Databyte
   Config Pind.6 = Output
   Reset Dataout                                            'this is the tricky part- Lot's of hair pulling- have to tick the ack!
   Set Sck
   Reset Sck
   Config Pind.6 = Input
   Shiftin Datain , Sck , Databyte , 1                      'get the LSB
   Shift Datavalue , Left , 8
   Datavalue = Datavalue Or Databyte
   Dataword = Datavalue
   Config Pind.6 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pind.6 = Input
   Shiftin Datain , Sck , Databyte , 1                      'not using the CRC value for now- can't figure it out! Anybody know how to impliment?
   Config Pind.6 = Output
   Set Dataout
   Set Sck
   Reset Sck

End Sub


'******************* CISNIENIE ************************************************


Cisnienie:

   I2cstart
   I2cwbyte &B10010011
   I2crbyte Od1 , Ack
   I2crbyte Od2 , Nack
   I2cstop

   D = Makeint(od2 , Od1)
   Wynikl = D
   Wynikl = Wynikl * 0.765
   Wynik = Wynikl
   A = Str(wynik)
   A = Format(a , 0000.00)

Return

'******************* TEMPERATURA ZEW ******************************************


Temp:

   1wreset
   1wwrite &HCC
   1wwrite &H44
   Waitms 250
   Waitms 250
   Waitms 250
   1wreset
   1wwrite &HCC
   1wwrite &HBE
   Odczyt = 1wread(2)
   T = Odczyt - 16
   T = T * 10
   T = T \ 16
   T = T \ 10
   H = Fusing(t , "#.#")

Return


'******************* OBSLUGA WYSW *********************************************

Obsluga:
Locate 2 , 1

Lcd Tekst

 'Bpos = Len(tekst)
 'Poz = 15

 'Do
 ' Bottomline = Mid(tekst , Poz , 16)

 ' Locate 2 , 1
 ' Lcd Bottomline
 ' Decr Poz
 ' Waitms 300

 ' Loop Until Poz = 0
 Wait 6
Return


End