
$lib "LCD-SIEMENS_S65_LS020_256_W1.LBX"

Config Graphlcd = Color , Controlport = Portb , Cs = 2 , Rs = 0 , Scl = 3 , Sda = 4 , Reset = 1
Config Timer1 = Pwm , Prescale = 1 , Pwm = 10 , Compare A Pwm = Clear Up

Dim Address As Byte , Command As Byte

Dim Skoktab As Byte
Dim Cisn(144) As Byte
Dim Tempwew(144) As Byte
Dim Tempzew(144) As Byte
Dim Wilgot(144) As Byte
Dim Szybki(144) As Byte
Dim Wysczasu As Byte

Dim Krok As Byte , Krok1 As Byte , Krok2 As Byte
Dim Nkrok As Byte , Nkrok1 As Byte

Dim Dataword As Word

Dim Dane As Single
Dim Odczyt As Integer

Dim Calc As Single
Dim Calc2 As Single
Dim Tekstwys As String * 16

Dim Wys As Byte
Dim Trig As Byte

Dim Kolwyn As Byte
Dim Kolorwyk As Byte
Dim Szary As Byte
Dim Min2 As Byte
Dim Obieg As Byte
Dim Wyswietl As Byte

Dim A1 As Word , R1 As Byte

Dim Sek1 As String * 2 , Minu1 As String * 2 , Godz1 As String * 2 , Dzien1 As String * 2 , Mies1 As String * 2
Dim Sek As Byte , Minu As Byte , Godz As Byte , Dzien As Byte , Mies As Byte , Mies11 As Byte , Dzientyg As Word

On Int0 Pobr_rc5

Ddra = &B00000011

Declare Sub Formatowanie(byval Liczba As Single , Byval Przecinek As Byte)
Declare Sub Getit()
Declare Sub Ustawgodz
Declare Sub Ustawmin
Declare Sub Czaspcf
Declare Sub Ustawmies
Declare Sub Ustawdzien
Declare Sub Datapcf

Config Pind.5 = Output
Config Pinc.7 = Input , Pinc.6 = Input , Pinc.5 = Input , Pinc.4 = Input

Config Int0 = Low Level
Config 1wire = Pinc.2
Config Rc5 = Pind.2

Sck Alias Porta.0
Dataout Alias Porta.1
Datain Alias Pina.1

Const Nieb = &B0000001
Const Bialy = &HFF
Const Czarny = &H0
Const Czerwony = &B1100000
Const Zielony = &B0011100
Szary = &B0100101
Kolorwyk = &B0011100
Const Czielony = &B0000100

Const C1 = -4
Const C2 = 0.0405
Const C3 = -0.0000028
Const T1c = .01

Enable Interrupts
Enable Int0

Kolwyn = Bialy
Wyswietl = 1
Obieg = 60

Set Dataout
For Krok = 1 To 12
Set Sck
Waitus 2
Reset Sck
Waitus 2
Next Krok

Pwm1a = 50

Gosub Temp_zew

For Krok = 1 To 144
Tempzew(krok) = 50
Tempwew(krok) = 40
Cisn(krok) = 50
Wilgot(krok) = 33
Next Krok

'PĘTLA GŁÓWNA #################################################################

Pocz:
Cls

Do

Call Czaspcf

Command = 0
Enable Int0

If Command = 55 Then Goto Menu
If Command = 16 Then Goto Pokazwykres1
If Command = 50 Then Goto Wykres_szybki

If Command = 17 Then

 Decr Wyswietl
  If Wyswietl < 1 Then Wyswietl = 5
 Goto Pokazwykres
End If

If Command = 54 Then

  Gosub Zestaw
End If


If Obieg >= 60 Then
  Obieg = 0
  Incr Min2

 Pokazwykres1:

  Incr Wyswietl
  If Wyswietl > 5 Then Wyswietl = 1

 Pokazwykres:
  Box(34 , 0) -(131 , 175) , Czarny

  Select Case Wyswietl

      Case 1

      Gosub Temp_zew
      Call Formatowanie(dane , 0)
      Setfont Color16x16
      Lcdat 47 , 30 , Tekstwys , Kolwyn , Czarny
      Gosub Wykres_temp_zew

     Case 2

      Gosub Temp_wew
      Call Formatowanie(dane , 0)
      Setfont Color16x16
      Lcdat 47 , 30 , Tekstwys , Kolwyn , Czarny
      Gosub Wykres_temp_wew

     Case 3

      Gosub Cisnienie
      Call Formatowanie(dane , 1)
      Tekstwys = Tekstwys + "!#"
      Setfont Color16x16
      Lcdat 47 , 30 , Tekstwys , Kolwyn , Czarny
      Gosub Wykres_cisnienie

     Case 4

      Gosub Wilgotnosc
      Call Formatowanie(dane , 1)
      Tekstwys = Tekstwys + " %"
      Setfont Color16x16
      Lcdat 47 , 30 , Tekstwys , Kolwyn , Czarny
      Gosub Wykres_wilgotnosc

     Case 5

     Gosub Dataiczas
  End Select

End If

Incr Obieg

If Min2 >= 80 Then
Gosub Przesun_tablice
Min2 = 0
End If

Loop
End

'WYKRESY ######################################################################

Wykres_temp_zew:

Setfont Color8x8
Lcdat 117 , 0 , "30" , Zielony , Czarny
Lcdat 102 , 0 , "15" , Zielony , Czarny
Lcdat 88 , 0 , "0" , Zielony , Czarny
Lcdat 73 , 0 , "15" , Zielony , Czarny
Lcdat 57 , 0 , "30" , Zielony , Czarny

For Krok1 = 62 To 107 Step 15
  Line(krok1 , 20) -(krok1 , 164) , Czielony
Next Krok1

For Krok1 = 62 To 107 Step 15
  Pset Krok1 , 18 , Zielony
Next Krok1

Wys = 62
Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Tempzew(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_temp_wew:

Setfont Color8x8
Lcdat 115 , 0 , "18" , Zielony , Czarny
Lcdat 105 , 0 , "20" , Zielony , Czarny
Lcdat 95 , 0 , "22" , Zielony , Czarny
Lcdat 85 , 0 , "24" , Zielony , Czarny
Lcdat 75 , 0 , "26" , Zielony , Czarny

For Krok1 = 80 To 120 Step 10
  Pset Krok1 , 18 , Zielony
Next Krok1

For Krok1 = 80 To 120 Step 10
  Line(krok1 , 20) -(krok1 , 164) , Czielony
Next Krok1

Wys = 76
Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Tempwew(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_cisnienie:

Setfont Color8x8
Lcdat 117 , 0 , "70" , Zielony , Czarny
Lcdat 103 , 0 , "85" , Zielony , Czarny
Lcdat 88 , 0 , "00" , Zielony , Czarny
Lcdat 73 , 0 , "15" , Zielony , Czarny
Lcdat 57 , 0 , "30" , Zielony , Czarny

For Krok1 = 62 To 122 Step 15
  Pset Krok1 , 18 , Zielony
Next Krok1

For Krok1 = 62 To 107 Step 15
  Line(krok1 , 20) -(krok1 , 164) , Czielony
Next Krok1

Wys = 62
Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Cisn(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_wilgotnosc:

Setfont Color8x8
Lcdat 117 , 0 , "20" , Zielony , Czarny
Lcdat 102 , 0 , "40" , Zielony , Czarny
Lcdat 88 , 0 , "60" , Zielony , Czarny
Lcdat 73 , 0 , "80" , Zielony , Czarny

For Krok1 = 62 To 122 Step 15
  Pset Krok1 , 18 , Zielony
Next Krok1

For Krok1 = 62 To 107 Step 15
  Line(krok1 , 20) -(krok1 , 164) , Czielony
Next Krok1


Wys = 62

Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Wilgot(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_szybki:

Cls
Setfont Color8x8
Lcdat 115 , 0 , "18" , Zielony , Czarny
Lcdat 105 , 0 , "20" , Zielony , Czarny
Lcdat 95 , 0 , "22" , Zielony , Czarny
Lcdat 85 , 0 , "24" , Zielony , Czarny
Lcdat 75 , 0 , "26" , Zielony , Czarny
Lcdat 65 , 0 , "28" , Zielony , Czarny
Lcdat 55 , 0 , "30" , Zielony , Czarny
Lcdat 45 , 0 , "32" , Zielony , Czarny
Lcdat 35 , 0 , "34" , Zielony , Czarny
Lcdat 25 , 0 , "36" , Zielony , Czarny

Do

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Szybki(krok)
  Pset Krok2 , Krok1 , Czarny
Next Krok

For Krok = 2 To 144
  Skoktab = Szybki(krok)
  Krok1 = Krok - 1
  Szybki(krok1) = Skoktab
Next Krok

Dane = Dane * 5
Dane = Dane - 79
Szybki(144) = Dane

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Szybki(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Gosub Temp_wew
Call Formatowanie(dane , 0)
Lcdat 8 , 50 , Tekstwys , Zielony , Czarny

Enable Int0

Loop Until Command = 50
Goto Pocz

'______________________________________________________________________________

Dolnywykres:

'Line(wys , 19) -(121 , 19) , Zielony

For Krok1 = 56 To 164 Step 36
  Line(wys , Krok1) -(122 , Krok1) , Czielony
Next Krok1

For Krok1 = 56 To 164 Step 36
  Line(122 , Krok1) -(123 , Krok1) , Zielony
Next Krok1

Setfont Color8x8
Lcdat 123 , 15 , "24h 18h  12h  6h  0h" , Zielony , Czarny

Return

'______________________________________________________________________________

Dataiczas:

     Call Datapcf

     Setfont Color8x8

     Tekstwys = Lookupstr(dzientyg , Dnityg)
     Lcdat 70 , 77 , Tekstwys , Bialy , Czarny
     Mies11 = Mies - 1

     Tekstwys = Lookupstr(mies11 , Miesiace)
     Lcdat 50 , 77 , Tekstwys , Bialy , Czarny

     Setfont 32x32

     If Dzien < 10 Then
         Krok = 31
       Else
         Krok = 0
     End If

     Lcdat 74 , Krok , Dzien , Bialy , Czarny

Return
'______________________________________________________________________________

Zestaw:

Cls

  Do
      Setfont Color16x16

      Enable Int0

      Gosub Temp_zew
      Call Formatowanie(dane , 0)
      Tekstwys = Tekstwys

      If Dane < 10 Or Dane < -9 Then
        Krok = 54
       Else
        Krok = 36
      End If

      Lcdat 9 , 36 , Tekstwys , Kolwyn , Czarny
      Gosub Temp_wew

      Call Formatowanie(dane , 0)
      Lcdat 39 , 36 , Tekstwys , Kolwyn , Czarny

      Gosub Wilgotnosc
      Call Formatowanie(dane , 1)
      Tekstwys = Tekstwys + " %"
      Lcdat 69 , 36 , Tekstwys , Kolwyn , Czarny

      Gosub Cisnienie
      Call Formatowanie(dane , 1)
      Tekstwys = Tekstwys + "!#"

      If Dane >= 1000 Then
        Krok = 0
       Else
        Krok = 18
      End If

      Lcdat 99 , 36 , Tekstwys , Kolwyn , Czarny

  Loop Until Command = 54

Obieg = 40
Cls
Return

'ODCZYT CZUJNIKÓW #############################################################

Temp_zew:

   1wreset
   1wwrite &HCC
   1wwrite &H44
   Waitms 250
   Waitms 250
   Waitms 200
   1wreset
   1wwrite &HCC
   1wwrite &HBE
   Odczyt = 1wread(2)
   Dane = Odczyt - 16
   Dane = Dane * 10
   Dane = Dane \ 16
   Dane = Dane \ 10
Return

'______________________________________________________________________________

Temp_wew:

  Krok = &B00000011
  Call Getit
  Dane = T1c * Dataword
  Dane = Dane - 42
Return

'______________________________________________________________________________

Cisnienie:

   I2cstart
   I2cwbyte &B10010001
   I2crbyte Krok , Ack
   I2crbyte Krok1 , Nack
   I2cstop

   Odczyt = Makeint(krok1 , Krok)
   Dane = Odczyt + Trig
   Dane = Dane * 0.085
Return
'______________________________________________________________________________

Wilgotnosc:

  Krok = &B00000101
  Call Getit
  Calc = C2 * Dataword
  Calc2 = Dataword * Dataword
  Calc2 = C3 * Calc2
  Calc = Calc + C1
  Dane = Calc + Calc2
Return

'______________________________________________________________________________

Sub Getit()
   Local Datavalue As Word
   Local Databyte As Byte
   Set Sck
   Reset Dataout
   Reset Sck
   Set Sck
   Set Dataout
   Reset Sck
   Shiftout Dataout , Sck , Krok , 1
   Config Pina.1 = Input
   Set Sck
   Reset Sck
   Waitus 10
   Bitwait Pina.1 , Reset
   Shiftin Datain , Sck , Databyte , 1
   Datavalue = Databyte
   Config Pina.1 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pina.1 = Input
   Shiftin Datain , Sck , Databyte , 1
   Shift Datavalue , Left , 8
   Datavalue = Datavalue Or Databyte
   Dataword = Datavalue
   Config Pina.1 = Output
   Reset Dataout
   Set Sck
   Reset Sck
   Config Pina.1 = Input
   Shiftin Datain , Sck , Databyte , 1
   Config Pina.1 = Output
   Set Dataout
   Set Sck
   Reset Sck

End Sub


'POMOCNICZE ###################################################################

Przesun_tablice:

For Krok = 2 To 144
  Skoktab = Tempzew(krok)
  Krok1 = Krok - 1
  Tempzew(krok1) = Skoktab
Next Krok

Gosub Temp_zew
Dane = Dane + 39
Tempzew(144) = Dane

'-------------------------------

For Krok = 2 To 144
  Skoktab = Tempwew(krok)
  Krok1 = Krok - 1
  Tempwew(krok1) = Skoktab
Next Krok

Gosub Temp_wew
Dane = Dane * 5
Dane = Dane - 79
Tempwew(144) = Dane

'-------------------------------

For Krok = 2 To 144
  Skoktab = Cisn(krok)
  Krok1 = Krok - 1
  Cisn(krok1) = Skoktab
Next Krok

Gosub Cisnienie
Dane = Dane - 961
Cisn(144) = Dane

'-------------------------------

For Krok = 2 To 144
  Skoktab = Wilgot(krok)
  Krok1 = Krok - 1
  Wilgot(krok1) = Skoktab
Next Krok

Gosub Wilgotnosc
Dane = Dane / 1.666
Wilgot(144) = Dane

Return

'______________________________________________________________________________

Sub Formatowanie(byval Liczba As Single , Byval Przecinek As Byte)

  Tekstwys = Fusing(liczba , "#.#")
  If Przecinek = 0 Then
    Tekstwys = Tekstwys + "*:"
  End If

End Sub


'OBSŁUGA ZEGARKA ##############################################################

Sub Czaspcf


    I2cstart                                                'generate start
    I2cwbyte &HA0                                           'write addres of PCF8583
    I2cwbyte 2                                              'select second register
    I2cstart                                                'generate repeated start
    I2cwbyte &HA1                                           'write address for reading info
    I2crbyte Sek , Ack                                      'read seconds
    I2crbyte Minu , Ack                                     'read minuts
    I2crbyte Godz , Nack                                    'read hours
    I2cstop                                                 'generate stop

    Sek = Makedec(sek) : Sek1 = Str(sek)
    Minu = Makedec(minu) : Minu1 = Str(minu)
    Godz = Makedec(godz) : Godz1 = Str(godz)

    Setfont 32x32
    Tekstwys = Format(godz1 , "00") + ":" + Format(minu1 , "00")
    Lcdat 23 , 6 , Tekstwys , Bialy , Czarny

End Sub
'______________________________________________________________________________

Sub Datapcf
Local Dztyg As Byte

    I2cstart                                                'generate start
    I2cwbyte &HA0                                           'write addres of PCF8583
    I2cwbyte 5                                              'select second register
    I2cstart                                                'generate repeated start
    I2cwbyte &HA1                                           'write address for reading info
    I2crbyte Dzien , Ack                                    'read minuts
    I2crbyte Mies , Nack                                    'read hours
    I2cstop                                                 'generate stop


    Dzien = Dzien And &B00111111

    Dzientyg = Mies And &B11100000
    Dzientyg = Dzientyg / 32

    Mies = Mies And &B00011111
    Dzien = Makedec(dzien)                                  'Dzien1 = Str(dzien)
    Mies = Makedec(mies)                                    ': Dzientyg = Makedec(dztyg)

End Sub


'______________________________________________________________________________

Sub Ustawmin

   I2cstart
   I2cwbyte &HA0
   I2cwbyte 3
   I2cwbyte Minu
   I2cstop

End Sub

'______________________________________________________________________________

Sub Ustawgodz

   I2cstart
   I2cwbyte &HA0
   I2cwbyte 4
   I2cwbyte Godz
   I2cstop

End Sub

'______________________________________________________________________________

Sub Ustawdzien

   I2cstart
   I2cwbyte &HA0
   I2cwbyte 5
   I2cwbyte Dzien
   I2cstop

End Sub

'______________________________________________________________________________

Sub Ustawmies

   I2cstart
   I2cwbyte &HA0
   I2cwbyte 6
   I2cwbyte Mies
   I2cstop

End Sub

'MENU #########################################################################

Menu:
Cls

Gosub Menu_napisy

Nkrok = 0
Nkrok1 = 40
Gosub Niebieski_napis

Do

 Enable Int0

 If Command = 33 Then

   Gosub Menu_napisy
   Incr Nkrok
   If Nkrok > 5 Then Nkrok = 0
   Gosub Niebieski_napis
   Waitms 100
 End If

 If Command = 32 Then

   Gosub Menu_napisy
   Decr Nkrok
   Incr Nkrok
   If Nkrok < 1 Then Nkrok = 6
   Decr Nkrok
   Gosub Niebieski_napis
   Waitms 100
 End If

 If Command = 59 Then
  Cls

   Select Case Nkrok
     Case 0
     Goto Ustaw_czas
     Case 1
     Goto Ustaw_cis
     Case 2
     Goto Wykresy
     Case 3
     Goto Podswietlenie
     Case 4
     Goto Kolory
     Case 5
     Obieg = 40
     Goto Pocz
   End Select
 End If

Loop

'______________________________________________________________________________

Niebieski_napis:

 Nkrok1 = 10 * Nkrok
 Nkrok1 = Nkrok1 + 40
 Tekstwys = Lookupstr(nkrok , Menuopisy)
 Setfont Color8x8
 Lcdat Nkrok1 , 35 , Tekstwys , Czarny , Bialy

Return

'______________________________________________________________________________

Menu_napisy:

 Krok = 0
 Krok1 = 40

 Setfont Color8x8
 For Krok = 0 To 5
   Tekstwys = Lookupstr(krok , Menuopisy)
   Lcdat Krok1 , 35 , Tekstwys , Bialy , Czarny
   Krok1 = Krok1 + 10
 Next Krok

Return

'______________________________________________________________________________

Ustaw_czas:

Do

Call Czaspcf

Enable Int0


If Command = 16 Then
   Incr Minu
   If Minu > 59 Then Minu = 0
   Minu = Makebcd(minu)

   Call Ustawmin
End If

If Command = 17 Then
   Incr Godz
   If Godz > 23 Then Godz = 0
   Godz = Makebcd(godz)

   Call Ustawgodz
End If
Loop Until Command = 59

Waitms 200


Do

Gosub Dataiczas

If Command = 17 Then

   Incr Dzien
   If Dzien > 31 Then Dzien = 1
   Dzien = Makebcd(dzien)
   Call Ustawdzien

End If

If Command = 16 Then

   Incr Mies
   If Mies > 12 Then Mies = 1
   Mies = Makebcd(mies)
   Call Ustawmies

End If
Enable Int0

Loop Until Command = 59

Goto Menu

'______________________________________________________________________________

Ustaw_cis:

Do
  Gosub Cisnienie
  Call Formatowanie(dane , 1)
  Tekstwys = Tekstwys + "!#"
  Setfont Color16x16
  Lcdat 39 , 35 , Tekstwys , Bialy , Czarny

  Enable Int0

  If Command = 16 Then Incr Trig
  If Command = 17 Then Decr Trig

Loop Until Command = 59

Goto Menu

'______________________________________________________________________________

Wykresy:

Do
Enable Int0

Loop Until Command = 59
Goto Menu

'______________________________________________________________________________

Podswietlenie:

Do
  Enable Int0

  Dane = Command
  Call Formatowanie(dane , 1)
  Setfont Color16x16
  Lcdat 50 , 30 , Tekstwys , Bialy , Czarny

  If Command = 16 Then
   Incr Compare1a
   Waitms 10
  End If

  If Command = 17 Then
   Decr Compare1a
   Waitms 10
  End If
   Dane = Compare1a
   Call Formatowanie(dane , 1)
   Setfont Color16x16
   Lcdat 9 , 15 , Tekstwys , Bialy , Czarny
Loop Until Command = 59


Goto Menu

'______________________________________________________________________________

Kolory:

Setfont Color8x8
Lcdat 0 , 0 , "KOLOR WYNIKOW" , Kolwyn , Czarny
Lcdat 30 , 0 , "KOLOR WYKRESOW" , Kolorwyk , Czarny

Do

 Enable Int0

  If Command = 16 Then
   Incr Kolwyn
   Waitms 10
  End If

  If Command = 17 Then
   Decr Kolwyn
   Waitms 10
  End If

  Lcdat 0 , 0 , "KOLOR WYNIKOW  <" , Kolwyn , Czarny

Loop Until Command = 59

Lcdat 0 , 0 , "KOLOR WYNIKOW   " , Kolwyn , Czarny

Do
 
  Enable Int0

  If Command = 16 Then
   Incr Kolorwyk
   Waitms 10
  End If

  If Command = 17 Then
   Incr Kolorwyk
   Waitms 10
  End If

  Lcdat 30 , 0 , "KOLOR WYKRESOW  <" , Kolorwyk , Czarny

Loop Until Command = 59

Goto Menu
'______________________________________________________________________________

Menuopisy:

  Data "1 CZAS I DATA" , "2 CISNIENIE" , "3 WYKRESY" , "4 PODSWIETLENIE" , "5 KOLORY" , "6 WYJDZ"

'______________________________________________________________________________

'Mamrc5:
 ' Getrc5(address , Command)

  '  If Address = 0 Then
   '   Command = Command And &B01111111
    'End If
'Return
Pobr_rc5:
 Disable Int0
 Enable Interrupts
 Getrc5(address , Command)
 Command = Command And &B01111111
Return

'##############################################################################


Dnityg:
Data "NIE" , "PON" , "WTO" , "SRO" , "CZW" , "PIA" , "NIE"

Miesiace:
Data "STYCZEN" , "LUTY" , "MARZEC" , "KWIECIEN" , "MAJ" , "CZERWIEC" , "LIPIEC" , "SIERPIEN"
Data "WRZESIEN" , "PAZDZIERNIK" , "LISTOPAD" , "GRUDZIEN"
$include "32x32a.font"
$include "color16x16.font"
$include "color8x8.font"



'(



Enable Interrupts
Enable Int0

Do

Locate 1 , 1
Lcd "Adres:   " ; Address1 ; "        "
Locate 2 , 1
Lcd "Komenda: " ; Command1 ; "        "

 Enable Int0

Loop
End

Pobr_rc5:
 Disable Int0
 Enable Interrupts
 Getrc5(address , Command)
 Command = Command And &B01111111
Return





$regfile = "m8def.dat"
$crystal = 1000000
Config Lcd = 16 * 2
Config Lcdpin = Pin , Db4 = Portd.6 , Db5 = Portd.5 , Db6 = Portb.7 , Db7 = Portb.6 , E = Portd.7 , Rs = Portb.0
Cursor Off
Config Int0 = Low Level
On Int0 Pobr_rc5

Dim Address As Byte
Dim Address1 As Byte
Dim Command As Byte
Dim Command1 As Byte


Enable Interrupts
Enable Int0
Address1 = 255
Command1 = 255
Cls
Do

Locate 1 , 1
Lcd "Adres:   " ; Address1 ; "        "
Locate 2 , 1
Lcd "Komenda: " ; Command1 ; "        "

 Enable Int0

Loop
End

Pobr_rc5:
 Disable Int0
 Enable Interrupts
 Getrc5(address , Command)
 Command = Command And &B01111111
   If Address < 255 Then
      Address1 = Address
      Command1 = Command
   End If
Return



')
