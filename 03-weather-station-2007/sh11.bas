$sim
     'Routine to read the SHT11 Humidity sensor chip
'By Stuart Leslie
'Contact stu@4sightinc.com with any questions
'Uses BascomAVR
'a .01 uf capacitor across VCC and Ground on the SHT11 really cleans up the data
'a pullup is required on "data" pin as shown in the data sheet

Dim Ctr As Byte
Dim Dataword As Word
Dim Command As Byte
Dim Dis As String * 20
Dim Dis2 As String * 20
Dim H As String * 5
Dim Odczyt As Integer
Dim T As Single
Dim Calc As Single
Dim Calc2 As Single
Dim Rhlinear As Single
Dim Rhlintemp As Single
Dim Tempc As Single
Dim Bottomline As String * 70
Dim Bpos As Integer


Const C1 = -4
Const C2 = 0.0405
Const C3 = -0.0000028
Const T1c = .01
Const T2 = .00008

Config 1wire = Pind.1
Sck Alias Portb.0
Dataout Alias Portb.1
Datain Alias Pinb.1
Declare Sub Getit()
Config Pinb.0 = Output                                      'sck
Config Pinb.1 = Output                                      'datain
Lcd "Created by: PF"
Lowerline
Lcd "kompilacja 1.0.0"
Wait 3
Cls
Lcd "  MINI STACJA"
Lowerline
Lcd "     METEO"
Wait 3
Set Dataout
For Ctr = 1 To 12
 Set Sck
 Waitus 2
 Reset Sck
 Waitus 2
Next Ctr
Cursor Off
Cls
Lcd "STACJA METEO"
Do                                                          'continually read the tempfature and humidity

 Gosub Temp

 Command = &B00000011
 Call Getit                                                 'Get the temperature, puts result in "dataword" for us
 Tempc = T1c * Dataword                                     'get celcius for later calculations and for "the rest of the world"
 Tempc = Tempc - 40
 Dis = Fusing(tempc , "##.#")


 Command = &B00000101
 Call Getit                                                 'get the humidity
 Calc = C2 * Dataword
 Calc2 = Dataword * Dataword                                'that "2" in the datasheet sure looked like a footnote for a couple days, nope it means "squared"!
 Calc2 = C3 * Calc2
 Calc = Calc + C1
 Rhlinear = Calc + Calc2

 Dis2 = Fusing(rhlinear , "##.##")

 Bottomline = "Wew: " + Dis + " C" + "   Zew: " + H + " C" + "Wilgotnosc: " + Dis2 + " %   "

 Bpos = Len(bottomline) - 1

 Bottomline = Right(bottomline , Bpos) + Left(bottomline , 1)
   Lowerline
   Lcd Bottomline

   'a wait before looping

   Waitms 500
Loop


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
 Config Pinb.1 = Input                                      'datain
 Set Sck                                                    'click one more off
 Reset Sck
 Waitus 10                                                  'no idea why, but it doesn't work without it!
 Bitwait Pinb.1 , Reset                                     'wait for the chip to have data ready
 Shiftin Datain , Sck , Databyte , 1                        'get the MSB
 Datavalue = Databyte
 Config Pinb.1 = Output
 Reset Dataout                                              'this is the tricky part- Lot's of hair pulling- have to tick the ack!
 Set Sck
 Reset Sck
 Config Pinb.1 = Input
 Shiftin Datain , Sck , Databyte , 1                        'get the LSB
 Shift Datavalue , Left , 8
 Datavalue = Datavalue Or Databyte
 Dataword = Datavalue
 Config Pinb.1 = Output
 Reset Dataout
 Set Sck
 Reset Sck
 Config Pinb.1 = Input
 Shiftin Datain , Sck , Databyte , 1                        'not using the CRC value for now- can't figure it out! Anybody know how to impliment?
 Config Pinb.1 = Output
 Set Dataout
 Set Sck
 Reset Sck
End Sub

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

End