'$lib "mcsbyte.lbx"
$lib "eurotimedate.lbx"
'$sim
Dim Ctr As Byte
Dim Dataword As Word
Dim Command As Byte
Dim Dis As String * 8
Dim Dis2 As String * 8
Dim Odczyt As Integer
Dim T As Single
Dim Calc As Single
Dim Calc2 As Single
Dim Rhlinear As Single
Dim Tempc As Single
Dim Tekst As String * 16
Dim Menutext As String * 12
Dim Od1 As Byte
Dim Od2 As Byte
Dim D As Word
Dim Trig As Integer
Dim Wynikl As Single
Dim Wyswietl As Byte
Dim J As Byte
Dim Twmin As Single
Dim Twmax As Single
Dim Tzmin As Single
Dim Tzmax As Single
Dim Wilgmin As Single
Dim Wilgmax As Single
Dim Cismin As Single
Dim Cismax As Single
Dim Licz As Word
Dim Dtyg As Byte
Dim Dtygtekst As String * 3
Dim Forma As Single
Dim Formb As Single
Dim Lcd1l As Bit
Dim Wyn As Word
Dim Ciswykr As String * 16
Dim Znak As Byte
Dim B1 As Byte

'Deflcdchar 0 , 32 , 32 , 32 , 32 , 32 , 32 , 32 , 31
'Deflcdchar 1 , 32 , 32 , 32 , 32 , 32 , 32 , 31 , 31
'Deflcdchar 2 , 32 , 32 , 32 , 32 , 32 , 31 , 31 , 31
'Deflcdchar 3 , 32 , 32 , 32 , 32 , 31 , 31 , 31 , 31
'Deflcdchar 4 , 32 , 32 , 32 , 31 , 31 , 31 , 31 , 31
'Deflcdchar 5 , 32 , 32 , 31 , 31 , 31 , 31 , 31 , 31
'Deflcdchar 6 , 32 , 31 , 31 , 31 , 31 , 31 , 31 , 31
'Deflcdchar 7 , 31 , 31 , 31 , 31 , 31 , 31 , 31 , 31

Deflcdchar 0 , 32 , 32 , 32 , 32 , 32 , 32 , 32 , 31
Deflcdchar 1 , 32 , 32 , 32 , 32 , 32 , 32 , 31 , 32
Deflcdchar 2 , 32 , 32 , 32 , 32 , 32 , 31 , 32 , 32
Deflcdchar 3 , 32 , 32 , 32 , 32 , 31 , 32 , 32 , 32
Deflcdchar 4 , 32 , 32 , 32 , 31 , 32 , 32 , 32 , 32
Deflcdchar 5 , 32 , 32 , 31 , 32 , 32 , 32 , 32 , 32
Deflcdchar 6 , 32 , 31 , 32 , 32 , 32 , 32 , 32 , 32
Deflcdchar 7 , 31 , 32 , 32 , 32 , 32 , 32 , 32 , 32

Declare Sub Getit()
Declare Sub Formatowanie()

Config Timer0 = Timer , Prescale = 1024
Config Timer1 = Pwm , Prescale = 64 , Pwm = 8 , Compare A Pwm = Clear Down , Compare B Pwm = Clear Up
Config Debounce = 150
Config Clock = Soft
Config 1wire = Pind.0

'$asm
'ldi r16,0xf5
'Out Ddrd , R16
'$end Asm

Config Pind.5 = Output
Config Pind.6 = Output
Config Pind.3 = Input
Config Pind.1 = Input

Enable Interrupts
Enable Timer0
Enable Timer1

On Int1 Menu11
On Timer0 Licznik                                           ' OK 30 licz = 1 sek

Set Portd.3
Set Portd.1

Const C1 = -4
Const C2 = 0.0405
Const C3 = -0.0000028
Const T1c = .01
Const T2 = .00008
Const Wynikmin = 65530
Const Wynikmax = 0
B1 = 137
Ciswykr = "----------------"
Wyswietl = 1
Pwm1a = 255

Gosub Zerowanie

Trig = Wynikmax

Sck Alias Portd.5
Dataout Alias Portd.6
Datain Alias Pind.6

Cls
Cursor Off
 'Locate 1 , 1
 'Lcd "METEOS 1"
 'Wait 3
 'Locate 2 , 1
 'Lcd "wer. 1       pf@"
 'Wait 3

Set Dataout
For Ctr = 1 To 12
 Set Sck
 Waitus 2
 Reset Sck
 Waitus 2
Next Ctr

Date$ = "20.10.07"
Time$ = "18:25:30"
Cls

'***************************************************************** PETLA GLOWNA
Pocz:
Waitms 200
Enable Int1

Do

If Wyswietl >= 6 Then Wyswietl = 1

Select Case Wyswietl

  Case 1

  Command = &B00000011
  Call Getit
  Tempc = T1c * Dataword
  Tempc = Tempc - 40

  Forma = Tempc
  Call Formatowanie

  Tekst = "T wew.: " + Dis + " C   "
  If Twmin > Tempc Then
  Twmin = Tempc
  End If
  If Twmax < Tempc Then
  Twmax = Tempc
  End If

  Gosub Obsluga


  Case 2

  Gosub Temp
  If Tzmin > T Then
  Tzmin = T
  End If
  If Tzmax < T Then
  Tzmax = T
  End If
  Tekst = "T zew.: " + Dis + " C     "

  Gosub Obsluga


  Case 3

  Command = &B00000101
  Call Getit
  Calc = C2 * Dataword
  Calc2 = Dataword * Dataword
  Calc2 = C3 * Calc2
  Calc = Calc + C1
  Rhlinear = Calc + Calc2
  Forma = Rhlinear
  Call Formatowanie
  If Wilgmin > Rhlinear Then
  Wilgmin = Rhlinear
  End If
  If Wilgmax < Rhlinear Then
  Wilgmax = Rhlinear
  End If
  Tekst = "Wilg.: " + Dis + " %   "

  Gosub Obsluga


  Case 4

  Gosub Cisnienie
  If Cismin > Wynikl Then
  Cismin = Wynikl
  End If
  If Cismax < Wynikl Then
  Cismax = Wynikl
  End If
  Wyn = Wynikl
  If Wyn < 990 Then Znak = 0
  If Wyn >= 990 And Wyn < 995 Then Znak = 1
  If Wyn >= 996 And Wyn < 999 Then Znak = 2
  If Wyn >= 999 And Wyn < 1005 Then Znak = 3
  If Wyn >= 1005 And Wyn < 1010 Then Znak = 4
  If Wyn >= 1010 And Wyn < 1016 Then Znak = 5
  If Wyn >= 1016 And Wyn < 1020 Then Znak = 6
  If Wyn >= 1020 Then Znak = 7
  Incr B1
  If B1 >= 138 Then
  Ciswykr = Mid(ciswykr , 2 , 15)
  Ciswykr = Ciswykr + Chr(znak)
  B1 = 0
  End If
  Set Lcd1l
  Tekst = "Cis: " + Dis + " hPa  "
  Cls
  Gosub Obsluga

  Case 5

  Dtyg = Dayofweek()
  Dtygtekst = Lookupstr(dtyg , Dnityg)
  Tekst = " " + Dtygtekst + "   " + Date$ + "    "
  Gosub Obsluga

End Select

Incr Wyswietl

Loop

End

'****************************************** SH11 SERIAL (TEMP WEW I WILGOTNOSC)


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
   Config Pind.6 = Input
   Set Sck
   Reset Sck
   Waitus 10
   Bitwait Pind.6 , Reset
   Shiftin Datain , Sck , Databyte , 1
   Datavalue = Databyte
   Config Pind.6 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pind.6 = Input
   Shiftin Datain , Sck , Databyte , 1
   Shift Datavalue , Left , 8
   Datavalue = Datavalue Or Databyte
   Dataword = Datavalue
   Config Pind.6 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pind.6 = Input
   Shiftin Datain , Sck , Databyte , 1
   Config Pind.6 = Output
   Set Dataout
   Set Sck
   Reset Sck

End Sub

'******************************************************************* CISNIENIE


Cisnienie:

   I2cstart
   I2cwbyte &B10010011
   I2crbyte Od1 , Ack
   I2crbyte Od2 , Nack
   I2cstop

   D = Makeint(od2 , Od1)
   Wynikl = D + Trig
   Wynikl = Wynikl * 0.0765
   Forma = Wynikl
   Call Formatowanie

Return

'************************************************************* TEMPERATURA ZEW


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
   Forma = T
   Call Formatowanie

Return

'**************************************************************** OBSLUGA WYSW


Obsluga:

Licz = 0
Do
Locate 1 , 1

If Lcd1l = 0 Then
Lcd "    " ; Time$ ; "    "
Else
Lcd Ciswykr
End If
Locate 2 , 1
Lcd Tekst

Loop Until Licz >= 150
Reset Lcd1l
Return

'********************************************************************* LICZNIK


Licznik:

Incr Licz

Return

'**************************************************************** FORMATOWANIE


Sub Formatowanie()

Dis = Fusing(forma , "##.##")
Dis2 = Fusing(formb , "##.##")

End Sub

'******************************************************************* ZEROWANIE


Zerowanie:

Twmin = Wynikmin
Twmax = Wynikmax
Tzmin = Wynikmin
Tzmax = Wynikmax
Wilgmin = Wynikmin
Wilgmax = Wynikmax
Cismin = Wynikmin
Cismax = Wynikmax

Return

'************************************************************************ MENU


Menu11:
J = 0
Disable Int1
Waitms 100
Goto Menu

Menu:
Cls
Menutext = Lookupstr(j , Menuopisy)
Locate 2 , 1
Lcd Menutext
Enable Interrupts
Enable Timer0
Licz = 0

Do
Locate 1 , 1
Lcd " **** MENU **** "

Debounce Pind.1 , 0 , Menuprawo
Debounce Pind.3 , 0 , Menuenter

Loop Until Licz >= 600
Goto Pocz

'______________________________________________________________________________

Menuenter:

Cls
Select Case J
Case 0
 Gosub Tempwew
Case 1
 Goto Tempzew
Case 2
 Goto Wilgot
Case 3
  Goto Cisnie
Case 4
  Goto Czas
Case 5
  Goto Dat
Case 6
  Goto Dostrcis
Case 7
  Goto Podsw
Case 8
  Goto Kasowanie
Case 9
  Goto Pocz
End Select

'______________________________________________________________________________

Menuprawo:

Cls
Incr J
If J > 9 Then J = 0
Menutext = Lookupstr(j , Menuopisy)
Locate 2 , 1
Lcd Menutext
Goto Menu

'______________________________________________________________________________

Tempwew:
  Cls
  Locate 1 , 1
  Lcd "MIN   TWEW   MAX"

  Forma = Twmax
  Formb = Twmin
  Call Formatowanie


  Locate 2 , 1
  Lcd Dis2 ; "    " ; Dis
  Wait 3


Goto Menu
'______________________________________________________________________________

Tempzew:

  Cls
  Locate 1 , 1
  Lcd "MIN   TZEW   MAX"

  Forma = Tzmax
  Formb = Tzmin
  Call Formatowanie

  Locate 2 , 1
  Lcd Dis2 ; "    " ; Dis
  Wait 3

Goto Menu

'______________________________________________________________________________

Wilgot:

  Cls
  Locate 1 , 1
  Lcd "MIN   WILG   MAX"

  Forma = Wilgmax
  Formb = Wilgmin
  Call Formatowanie

  Locate 2 , 1
  Lcd Dis2 ; "    " ; Dis
  Wait 3



Goto Menu

'______________________________________________________________________________


Cisnie:

  Cls
  Locate 1 , 1
  Lcd "MIN   CISN   MAX"

  Forma = Cismin
  Formb = Cismax
  Call Formatowanie

  Locate 2 , 1
  Lcd Dis ; "  " ; Dis2
  Wait 3

Goto Menu

'______________________________________________________________________________

Czas:
Wait 1
Do
Locate 1 , 1
Lcd Time$
If Pind.1 = 0 Then
Waitms 200
Incr _hour : If _hour > 23 Then _hour = 0
End If
Loop Until Pind.3 = 0
Wait 1

Do
Locate 1 , 1
Lcd Time$
If Pind.1 = 0 Then
Waitms 200
Incr _min : If _min > 59 Then _min = 0
_sec = 0
End If
Loop Until Pind.3 = 0
Waitms 200

Goto Menu

'______________________________________________________________________________


Dat:
Wait 1
Do
Locate 1 , 1
Lcd Date$
If Pind.1 = 0 Then
Waitms 200
Incr _day : If _day > 31 Then _day = 1
End If
Loop Until Pind.3 = 0
Wait 1

Do
Locate 1 , 1
Lcd Date$
If Pind.1 = 0 Then
Waitms 200
Incr _month : If _month > 12 Then _month = 1
End If
Loop Until Pind.3 = 0
Waitms 200

Goto Menu
'______________________________________________________________________________

Dostrcis:
Wait 1
Do
Gosub Cisnienie
Locate 1 , 1
Lcd "+  " ; Dis
If Pind.1 = 0 Then
Waitms 200
Incr Trig
End If
Loop Until Pind.3 = 0
Wait 1

Do
Gosub Cisnienie
Locate 1 , 1
Lcd "-  " ; Dis
If Pind.1 = 0 Then
Waitms 200
Decr Trig
End If
Loop Until Pind.3 = 0
Wait 1

Goto Menu

'______________________________________________________________________________

Podsw:

Cls
Wait 1
Licz = 0
Do
Locate 1 , 1
Lcd "JASNOSC"
Locate 2 , 2
Lcd Pwm1a

If Pind.1 = 0 Then
Waitms 10
Decr Pwm1a
End If

If Pind.3 = 0 Then Goto Menu

Loop Until Licz >= 300

'______________________________________________________________________________

Kasowanie:

Gosub Zerowanie

Cls
Lcd "SKASOWANO"

Wait 3

Goto Menu

'______________________________________________________________________________

Dnityg:
Data "PON" , "WTO" , "SRO" , "CZW" , "PIA" , "SOB" , "NIE"

Menuopisy:
Data "1 TEMP WEW" , "2 TEMP ZEW" , "3 WILGOTNOSC" , "4 CISNIENIE" , "5 CZAS"
Data "6 DATA" , "7 USTAW CISN" , "8 PODSWIETLENIE" , "9 KASOWANIE" , "0 WYJDZ"