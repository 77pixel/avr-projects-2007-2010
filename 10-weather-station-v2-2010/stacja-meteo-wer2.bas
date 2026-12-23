'Stacja Meteo
'własność piXel7
'tylko do użytku niekomercyjnego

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
Dim Tablicaczasow(6) As Byte , Czasletni As Bit


Ddra = &B00000011

Declare Sub Formatowanie(byval Liczba As Single , Byval Przecinek As Byte)
Declare Sub Getit()
Declare Sub Ustawgodz
Declare Sub Ustawmin
Declare Sub Czaspcf
Declare Sub Ustawmies
Declare Sub Ustawdzien
Declare Sub Datapcf
Declare Sub Policzdzien

Config Pind.5 = Output
Config Pinc.7 = Input , Pinc.6 = Input , Pinc.5 = Input , Pinc.4 = Input

Config Pind.2 = Input
Config 1wire = Portc.2
Config Rc5 = Pind.2

Sck Alias Porta.0
Dataout Alias Porta.1
Datain Alias Pina.1

Const Kbox = &B0100101
Const Kramki = &B1101101
Const Nieb = &B0000001
Const Bialy = &HFF
Const Czarny = &H0
Const Czerwony = &B1100000
Const Zielony = &B0011100
Szary = &B0100101
Kolorwyk = &B0011100
Const Czielony = &B0100101

Const C1 = -4
Const C2 = 0.0405
Const C3 = -0.0000028
Const T1c = .01

Enable Interrupts
Kolwyn = Bialy
Wyswietl = 1
Obieg = 20

Pwm1a = 50
Czasletni = 1

Gosub Temp_zew

For Krok = 1 To 144
Tempzew(krok) = 50
Tempwew(krok) = 40
Cisn(krok) = 50
Wilgot(krok) = 33
Next Krok

Set Dataout
For Krok = 1 To 12
Set Sck
Waitus 2
Reset Sck
Waitus 2
Next Krok
'PĘTLA GŁÓWNA #################################################################

Pocz:
Cls

Do

Call Czaspcf

Gosub Mamrc5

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


If Obieg >= 40 Then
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
      Gosub Wykres_temp_zew
      Call Formatowanie(dane , 0)
      Setfont Color16x16
      Lcdat 46 , 45 , Tekstwys , Kolwyn , Kbox


     Case 2

      Gosub Temp_wew
      Gosub Wykres_temp_wew
      Call Formatowanie(dane , 0)
      Setfont Color16x16
      Lcdat 46 , 45 , Tekstwys , Kolwyn , Kbox


     Case 3

      Gosub Cisnienie
      Gosub Wykres_cisnienie
      Call Formatowanie(dane , 1)
      Tekstwys = Tekstwys + "!#"
      Setfont Color16x16
      Lcdat 46 , 45 , Tekstwys , Kolwyn , Kbox


     Case 4

      Gosub Wilgotnosc
      Gosub Wykres_wilgotnosc
      Call Formatowanie(dane , 1)
      Tekstwys = Tekstwys + " %"
      Setfont Color16x16
      Lcdat 46 , 30 , Tekstwys , Kolwyn , Kbox


     Case 5

     Gosub Dataiczas
  End Select

End If

Incr Obieg

If Min2 >= 48 Then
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

Gosub Mamrc5

Loop Until Command = 50
Goto Pocz

'______________________________________________________________________________

Dolnywykres:


Line(36 , 0) -(36 , 175) , Kramki
Line(57 , 0) -(57 , 175) , Kramki
Box(36 , 0) -(57 , 175) , Kbox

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
     Lcdat 62 , 77 , Tekstwys , Bialy , Czarny
     Mies11 = Mies - 1

     Tekstwys = Lookupstr(mies11 , Miesiace)
     Lcdat 42 , 77 , Tekstwys , Bialy , Czarny

     Setfont 32x32

     If Dzien < 10 Then
         Krok = 31
       Else
         Krok = 0
     End If

     Lcdat 66 , Krok , Dzien , Bialy , Czarny

     Call Policzdzien
     Setfont Color16x16
     If Tablicaczasow(2) < 10 Then
     Tekstwys = Str(tablicaczasow(1)) + ".0" + Str(tablicaczasow(2)) + " "
     Else
     Tekstwys = Str(tablicaczasow(1)) + "." + Str(tablicaczasow(2)) + " "
     End If
     Tekstwys = "0" + Tekstwys
     Lcdat 92 , 30 , Tekstwys , Bialy , Czarny


     If Tablicaczasow(4) < 10 Then
     Tekstwys = Str(tablicaczasow(3)) + ".0" + Str(tablicaczasow(4)) + " "
     Else
     Tekstwys = Str(tablicaczasow(3)) + "." + Str(tablicaczasow(4)) + " "
     End If

     Lcdat 115 , 30 , Tekstwys , Bialy , Czarny

Return
'______________________________________________________________________________

Zestaw:

Cls

  Do
      Setfont Color16x16

      Gosub Mamrc5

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
  Dane = Dane - 46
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

Sub Policzdzien


Local Nrdnia As Word
Local Index1 As Byte


If Mies = 1 Then
 Nrdnia = Dzien
 Elseif Mies = 2 Then
 Nrdnia = Dzien + 31
 Elseif Mies = 3 Then
 Nrdnia = Dzien + 60
 Elseif Mies = 4 Then
 Nrdnia = Dzien + 91
 Elseif Mies = 5 Then
 Nrdnia = Dzien + 121
 Elseif Mies = 6 Then
 Nrdnia = Dzien + 152
 Elseif Mies = 7 Then
 Nrdnia = Dzien + 182
 Elseif Mies = 8 Then
 Nrdnia = Dzien + 213
 Elseif Mies = 9 Then
 Nrdnia = Dzien + 244
 Elseif Mies = 10 Then
 Nrdnia = Dzien + 274
 Elseif Mies = 11 Then
 Nrdnia = Dzien + 305
 Elseif Mies = 12 Then
 Nrdnia = Dzien + 335
End If

Decr Nrdnia

Nrdnia = Nrdnia * 6

For Index1 = 1 To 6
Tablicaczasow(index1) = Lookup(nrdnia , Czasy)
Incr Nrdnia
Next Index1

If Czasletni = 1 Then
Incr Tablicaczasow(1)
Incr Tablicaczasow(3)
End If

End Sub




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

 Gosub Mamrc5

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

Gosub Mamrc5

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
Gosub Mamrc5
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

  Gosub Mamrc5

  If Command = 16 Then Incr Trig
  If Command = 17 Then Decr Trig

Loop Until Command = 59

Goto Menu

'______________________________________________________________________________

Wykresy:

Do
Gosub Mamrc5

Loop Until Command = 59
Goto Menu

'______________________________________________________________________________

Podswietlenie:

Do
  Gosub Mamrc5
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

 Gosub Mamrc5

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
  Gosub Mamrc5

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

Mamrc5:
  Getrc5(address , Command)

    If Address = 0 Then
      Command = Command And &B01111111
    End If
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


Czasy:
Data 7 , 45 , 15 , 33 , 7 , 48
Data 7 , 45 , 15 , 34 , 7 , 49
Data 7 , 44 , 15 , 35 , 7 , 50
Data 7 , 44 , 15 , 36 , 7 , 52
Data 7 , 44 , 15 , 38 , 7 , 53
Data 7 , 44 , 15 , 39 , 7 , 55
Data 7 , 43 , 15 , 40 , 7 , 57
Data 7 , 43 , 15 , 42 , 7 , 58
Data 7 , 42 , 15 , 43 , 8 , 00
Data 7 , 42 , 15 , 44 , 8 , 02
Data 7 , 41 , 15 , 46 , 8 , 04
Data 7 , 40 , 15 , 47 , 8 , 07
Data 7 , 39 , 15 , 49 , 8 , 09
Data 7 , 39 , 15 , 50 , 8 , 11
Data 7 , 38 , 15 , 52 , 8 , 14
Data 7 , 37 , 15 , 53 , 8 , 16
Data 7 , 36 , 15 , 55 , 8 , 19
Data 7 , 35 , 15 , 57 , 8 , 21
Data 7 , 34 , 15 , 58 , 8 , 24
Data 7 , 33 , 16 , 00 , 8 , 27
Data 7 , 32 , 16 , 02 , 8 , 30
Data 7 , 31 , 16 , 03 , 8 , 32
Data 7 , 29 , 16 , 05 , 8 , 35
Data 7 , 28 , 16 , 07 , 8 , 38
Data 7 , 27 , 16 , 09 , 8 , 42
Data 7 , 25 , 16 , 11 , 8 , 45
Data 7 , 24 , 16 , 12 , 8 , 48
Data 7 , 23 , 16 , 14 , 8 , 51
Data 7 , 21 , 16 , 16 , 8 , 54
Data 7 , 20 , 16 , 18 , 8 , 58
Data 7 , 18 , 16 , 20 , 9 , 01
Data 7 , 17 , 16 , 22 , 9 , 05
Data 7 , 15 , 16 , 23 , 9 , 08
Data 7 , 13 , 16 , 25 , 9 , 11
Data 7 , 12 , 16 , 27 , 9 , 15
Data 7 , 10 , 16 , 29 , 9 , 19
Data 7 , 08 , 16 , 31 , 9 , 22
Data 7 , 06 , 16 , 33 , 9 , 26
Data 7 , 05 , 16 , 35 , 9 , 29
Data 7 , 03 , 16 , 37 , 9 , 33
Data 7 , 01 , 16 , 38 , 9 , 37
Data 6 , 59 , 16 , 40 , 9 , 41
Data 6 , 57 , 16 , 42 , 9 , 44
Data 6 , 55 , 16 , 44 , 9 , 48
Data 6 , 53 , 16 , 46 , 9 , 52
Data 6 , 51 , 16 , 48 , 9 , 56
Data 6 , 49 , 16 , 50 , 10 , 00
Data 6 , 47 , 16 , 52 , 10 , 04
Data 6 , 45 , 16 , 53 , 10 , 07
Data 6 , 43 , 16 , 55 , 10 , 11
Data 6 , 41 , 16 , 57 , 10 , 15
Data 6 , 39 , 16 , 59 , 10 , 19
Data 6 , 37 , 17 , 01 , 10 , 23
Data 6 , 35 , 17 , 03 , 10 , 27
Data 6 , 33 , 17 , 05 , 10 , 31
Data 6 , 31 , 17 , 06 , 10 , 35
Data 6 , 29 , 17 , 08 , 10 , 39
Data 6 , 26 , 17 , 10 , 10 , 43
Data 6 , 24 , 17 , 12 , 10 , 47
Data 6 , 22 , 17 , 14 , 10 , 51
Data 6 , 20 , 17 , 16 , 10 , 55
Data 6 , 18 , 17 , 17 , 10 , 59
Data 6 , 15 , 17 , 19 , 11 , 03
Data 6 , 13 , 17 , 21 , 11 , 07
Data 6 , 11 , 17 , 23 , 11 , 11
Data 6 , 09 , 17 , 25 , 11 , 15
Data 6 , 06 , 17 , 26 , 11 , 19
Data 6 , 04 , 17 , 28 , 11 , 24
Data 6 , 02 , 17 , 30 , 11 , 28
Data 6 , 00 , 17 , 32 , 11 , 32
Data 5 , 57 , 17 , 33 , 11 , 36
Data 5 , 55 , 17 , 35 , 11 , 40
Data 5 , 53 , 17 , 37 , 11 , 44
Data 5 , 50 , 17 , 39 , 11 , 48
Data 5 , 48 , 17 , 41 , 11 , 52
Data 5 , 46 , 17 , 42 , 11 , 56
Data 5 , 43 , 17 , 44 , 12 , 00
Data 5 , 41 , 17 , 46 , 12 , 04
Data 5 , 39 , 17 , 48 , 12 , 08
Data 5 , 36 , 17 , 49 , 12 , 12
Data 5 , 34 , 17 , 51 , 12 , 17
Data 5 , 32 , 17 , 53 , 12 , 21
Data 5 , 29 , 17 , 54 , 12 , 25
Data 5 , 27 , 17 , 56 , 12 , 29
Data 5 , 25 , 17 , 58 , 12 , 33
Data 5 , 22 , 18 , 00 , 12 , 37
Data 5 , 20 , 18 , 01 , 12 , 41
Data 5 , 18 , 18 , 03 , 12 , 45
Data 5 , 15 , 18 , 05 , 12 , 49
Data 5 , 13 , 18 , 07 , 12 , 53
Data 5 , 11 , 18 , 08 , 12 , 57
Data 5 , 08 , 18 , 10 , 13 , 01
Data 5 , 06 , 18 , 12 , 13 , 05
Data 5 , 04 , 18 , 14 , 13 , 09
Data 5 , 01 , 18 , 15 , 13 , 13
Data 4 , 59 , 18 , 17 , 13 , 17
Data 4 , 57 , 18 , 19 , 13 , 21
Data 4 , 55 , 18 , 20 , 13 , 25
Data 4 , 52 , 18 , 22 , 13 , 29
Data 4 , 50 , 18 , 24 , 13 , 33
Data 4 , 48 , 18 , 26 , 13 , 37
Data 4 , 45 , 18 , 27 , 13 , 41
Data 4 , 43 , 18 , 29 , 13 , 45
Data 4 , 41 , 18 , 31 , 13 , 49
Data 4 , 39 , 18 , 32 , 13 , 53
Data 4 , 37 , 18 , 34 , 13 , 57
Data 4 , 34 , 18 , 36 , 14 , 01
Data 4 , 32 , 18 , 38 , 14 , 05
Data 4 , 30 , 18 , 39 , 14 , 09
Data 4 , 28 , 18 , 41 , 14 , 13
Data 4 , 26 , 18 , 43 , 14 , 17
Data 4 , 24 , 18 , 45 , 14 , 20
Data 4 , 22 , 18 , 46 , 14 , 24
Data 4 , 19 , 18 , 48 , 14 , 28
Data 4 , 17 , 18 , 50 , 14 , 32
Data 4 , 15 , 18 , 51 , 14 , 35
Data 4 , 13 , 18 , 53 , 14 , 39
Data 4 , 11 , 18 , 55 , 14 , 43
Data 4 , 09 , 18 , 56 , 14 , 47
Data 4 , 07 , 18 , 58 , 14 , 50
Data 4 , 05 , 19 , 00 , 14 , 54
Data 4 , 03 , 19 , 02 , 14 , 58
Data 4 , 02 , 19 , 03 , 15 , 01
Data 4 , 00 , 19 , 05 , 15 , 05
Data 3 , 58 , 19 , 07 , 15 , 08
Data 3 , 56 , 19 , 08 , 15 , 12
Data 3 , 54 , 19 , 10 , 15 , 15
Data 3 , 52 , 19 , 12 , 15 , 19
Data 3 , 51 , 19 , 13 , 15 , 22
Data 3 , 49 , 19 , 15 , 15 , 25
Data 3 , 47 , 19 , 16 , 15 , 29
Data 3 , 46 , 19 , 18 , 15 , 32
Data 3 , 44 , 19 , 20 , 15 , 35
Data 3 , 42 , 19 , 21 , 15 , 38
Data 3 , 41 , 19 , 23 , 15 , 41
Data 3 , 39 , 19 , 24 , 15 , 44
Data 3 , 38 , 19 , 26 , 15 , 47
Data 3 , 36 , 19 , 27 , 15 , 50
Data 3 , 35 , 19 , 29 , 15 , 53
Data 3 , 34 , 19 , 30 , 15 , 56
Data 3 , 32 , 19 , 32 , 15 , 59
Data 3 , 31 , 19 , 33 , 16 , 02
Data 3 , 30 , 19 , 35 , 16 , 04
Data 3 , 29 , 19 , 36 , 16 , 07
Data 3 , 27 , 19 , 37 , 16 , 10
Data 3 , 26 , 19 , 39 , 16 , 12
Data 3 , 25 , 19 , 40 , 16 , 14
Data 3 , 24 , 19 , 41 , 16 , 17
Data 3 , 23 , 19 , 43 , 16 , 19
Data 3 , 22 , 19 , 44 , 16 , 21
Data 3 , 21 , 19 , 45 , 16 , 23
Data 3 , 20 , 19 , 46 , 16 , 25
Data 3 , 20 , 19 , 47 , 16 , 27
Data 3 , 19 , 19 , 48 , 16 , 29
Data 3 , 18 , 19 , 49 , 16 , 31
Data 3 , 17 , 19 , 50 , 16 , 32
Data 3 , 17 , 19 , 51 , 16 , 34
Data 3 , 16 , 19 , 52 , 16 , 36
Data 3 , 16 , 19 , 53 , 16 , 37
Data 3 , 15 , 19 , 54 , 16 , 38
Data 3 , 15 , 19 , 55 , 16 , 39
Data 3 , 15 , 19 , 56 , 16 , 41
Data 3 , 14 , 19 , 56 , 16 , 42
Data 3 , 14 , 19 , 57 , 16 , 42
Data 3 , 14 , 19 , 58 , 16 , 43
Data 3 , 14 , 19 , 58 , 16 , 44
Data 3 , 14 , 19 , 59 , 16 , 45
Data 3 , 14 , 19 , 59 , 16 , 45
Data 3 , 14 , 20 , 00 , 16 , 45
Data 3 , 14 , 20 , 00 , 16 , 46
Data 3 , 14 , 20 , 00 , 16 , 46
Data 3 , 14 , 20 , 00 , 16 , 46
Data 3 , 14 , 20 , 01 , 16 , 46
Data 3 , 14 , 20 , 01 , 16 , 46
Data 3 , 15 , 20 , 01 , 16 , 46
Data 3 , 15 , 20 , 01 , 16 , 45
Data 3 , 16 , 20 , 01 , 16 , 45
Data 3 , 16 , 20 , 01 , 16 , 44
Data 3 , 17 , 20 , 01 , 16 , 44
Data 3 , 17 , 20 , 01 , 16 , 43
Data 3 , 18 , 20 , 00 , 16 , 42
Data 3 , 19 , 20 , 00 , 16 , 41
Data 3 , 19 , 20 , 00 , 16 , 40
Data 3 , 20 , 19 , 59 , 16 , 39
Data 3 , 21 , 19 , 59 , 16 , 38
Data 3 , 22 , 19 , 58 , 16 , 36
Data 3 , 23 , 19 , 58 , 16 , 35
Data 3 , 23 , 19 , 57 , 16 , 33
Data 3 , 24 , 19 , 57 , 16 , 32
Data 3 , 25 , 19 , 56 , 16 , 30
Data 3 , 26 , 19 , 55 , 16 , 28
Data 3 , 28 , 19 , 54 , 16 , 26
Data 3 , 29 , 19 , 54 , 16 , 24
Data 3 , 30 , 19 , 53 , 16 , 22
Data 3 , 31 , 19 , 52 , 16 , 20
Data 3 , 32 , 19 , 51 , 16 , 18
Data 3 , 33 , 19 , 50 , 16 , 16
Data 3 , 35 , 19 , 49 , 16 , 13
Data 3 , 36 , 19 , 47 , 16 , 11
Data 3 , 37 , 19 , 46 , 16 , 09
Data 3 , 39 , 19 , 45 , 16 , 06
Data 3 , 40 , 19 , 44 , 16 , 03
Data 3 , 41 , 19 , 43 , 16 , 01
Data 3 , 43 , 19 , 41 , 15 , 58
Data 3 , 44 , 19 , 40 , 15 , 55
Data 3 , 46 , 19 , 38 , 15 , 52
Data 3 , 47 , 19 , 37 , 15 , 49
Data 3 , 49 , 19 , 35 , 15 , 46
Data 3 , 50 , 19 , 34 , 15 , 43
Data 3 , 52 , 19 , 32 , 15 , 40
Data 3 , 53 , 19 , 31 , 15 , 37
Data 3 , 55 , 19 , 29 , 15 , 34
Data 3 , 56 , 19 , 28 , 15 , 31
Data 3 , 58 , 19 , 26 , 15 , 28
Data 3 , 59 , 19 , 24 , 15 , 24
Data 4 , 01 , 19 , 22 , 15 , 21
Data 4 , 02 , 19 , 21 , 15 , 18
Data 4 , 04 , 19 , 19 , 15 , 14
Data 4 , 06 , 19 , 17 , 15 , 11
Data 4 , 07 , 19 , 15 , 15 , 07
Data 4 , 09 , 19 , 13 , 15 , 04
Data 4 , 10 , 19 , 11 , 15 , 00
Data 4 , 12 , 19 , 09 , 14 , 57
Data 4 , 14 , 19 , 07 , 14 , 53
Data 4 , 15 , 19 , 06 , 14 , 50
Data 4 , 17 , 19 , 04 , 14 , 46
Data 4 , 19 , 19 , 01 , 14 , 42
Data 4 , 20 , 18 , 59 , 14 , 39
Data 4 , 22 , 18 , 57 , 14 , 35
Data 4 , 24 , 18 , 55 , 14 , 31
Data 4 , 25 , 18 , 53 , 14 , 28
Data 4 , 27 , 18 , 51 , 14 , 24
Data 4 , 28 , 18 , 49 , 14 , 20
Data 4 , 30 , 18 , 47 , 14 , 16
Data 4 , 32 , 18 , 45 , 14 , 12
Data 4 , 33 , 18 , 43 , 14 , 09
Data 4 , 35 , 18 , 40 , 14 , 05
Data 4 , 37 , 18 , 38 , 14 , 01
Data 4 , 38 , 18 , 36 , 13 , 57
Data 4 , 40 , 18 , 34 , 13 , 53
Data 4 , 42 , 18 , 31 , 13 , 49
Data 4 , 43 , 18 , 29 , 13 , 45
Data 4 , 45 , 18 , 27 , 13 , 42
Data 4 , 47 , 18 , 25 , 13 , 38
Data 4 , 48 , 18 , 22 , 13 , 34
Data 4 , 50 , 18 , 20 , 13 , 30
Data 4 , 51 , 18 , 18 , 13 , 26
Data 4 , 53 , 18 , 15 , 13 , 22
Data 4 , 55 , 18 , 13 , 13 , 18
Data 4 , 56 , 18 , 11 , 13 , 14
Data 4 , 58 , 18 , 09 , 13 , 10
Data 5 , 00 , 18 , 06 , 13 , 06
Data 5 , 01 , 18 , 04 , 13 , 02
Data 5 , 03 , 18 , 02 , 12 , 58
Data 5 , 05 , 17 , 59 , 12 , 54
Data 5 , 06 , 17 , 57 , 12 , 50
Data 5 , 08 , 17 , 54 , 12 , 46
Data 5 , 10 , 17 , 52 , 12 , 42
Data 5 , 11 , 17 , 50 , 12 , 38
Data 5 , 13 , 17 , 47 , 12 , 34
Data 5 , 14 , 17 , 45 , 12 , 30
Data 5 , 16 , 17 , 43 , 12 , 26
Data 5 , 18 , 17 , 40 , 12 , 22
Data 5 , 19 , 17 , 38 , 12 , 18
Data 5 , 21 , 17 , 36 , 12 , 14
Data 5 , 23 , 17 , 33 , 12 , 10
Data 5 , 24 , 17 , 31 , 12 , 06
Data 5 , 26 , 17 , 29 , 12 , 02
Data 5 , 28 , 17 , 26 , 11 , 58
Data 5 , 29 , 17 , 24 , 11 , 54
Data 5 , 31 , 17 , 21 , 11 , 50
Data 5 , 33 , 17 , 19 , 11 , 46
Data 5 , 34 , 17 , 17 , 11 , 42
Data 5 , 36 , 17 , 14 , 11 , 38
Data 5 , 38 , 17 , 12 , 11 , 34
Data 5 , 39 , 17 , 10 , 11 , 30
Data 5 , 41 , 17 , 07 , 11 , 26
Data 5 , 43 , 17 , 05 , 11 , 22
Data 5 , 45 , 17 , 03 , 11 , 18
Data 5 , 46 , 17 , 01 , 11 , 14
Data 5 , 48 , 16 , 58 , 11 , 10
Data 5 , 50 , 16 , 56 , 11 , 06
Data 5 , 51 , 16 , 54 , 11 , 02
Data 5 , 53 , 16 , 51 , 10 , 58
Data 5 , 55 , 16 , 49 , 10 , 54
Data 5 , 57 , 16 , 47 , 10 , 50
Data 5 , 58 , 16 , 45 , 10 , 46
Data 6 , 00 , 16 , 43 , 10 , 42
Data 6 , 02 , 16 , 40 , 10 , 38
Data 6 , 04 , 16 , 38 , 10 , 34
Data 6 , 05 , 16 , 36 , 10 , 30
Data 6 , 07 , 16 , 34 , 10 , 26
Data 6 , 09 , 16 , 32 , 10 , 22
Data 6 , 11 , 16 , 30 , 10 , 18
Data 6 , 13 , 16 , 28 , 10 , 15
Data 6 , 14 , 16 , 25 , 10 , 11
Data 6 , 16 , 16 , 23 , 10 , 07
Data 6 , 18 , 16 , 21 , 10 , 03
Data 6 , 20 , 16 , 19 , 9 , 59
Data 6 , 21 , 16 , 17 , 9 , 55
Data 6 , 23 , 16 , 15 , 9 , 52
Data 6 , 25 , 16 , 13 , 9 , 48
Data 6 , 27 , 16 , 11 , 9 , 44
Data 6 , 29 , 16 , 10 , 9 , 40
Data 6 , 31 , 16 , 08 , 9 , 37
Data 6 , 32 , 16 , 06 , 9 , 33
Data 6 , 34 , 16 , 04 , 9 , 29
Data 6 , 36 , 16 , 02 , 9 , 26
Data 6 , 38 , 16 , 00 , 9 , 22
Data 6 , 40 , 15 , 59 , 9 , 19
Data 6 , 41 , 15 , 57 , 9 , 15
Data 6 , 43 , 15 , 55 , 9 , 12
Data 6 , 45 , 15 , 54 , 9 , 08
Data 6 , 47 , 15 , 52 , 9 , 05
Data 6 , 49 , 15 , 50 , 9 , 01
Data 6 , 50 , 15 , 49 , 8 , 58
Data 6 , 52 , 15 , 47 , 8 , 55
Data 6 , 54 , 15 , 46 , 8 , 51
Data 6 , 56 , 15 , 44 , 8 , 48
Data 6 , 57 , 15 , 43 , 8 , 45
Data 6 , 59 , 15 , 42 , 8 , 42
Data 7 , 01 , 15 , 40 , 8 , 39
Data 7 , 03 , 15 , 39 , 8 , 36
Data 7 , 04 , 15 , 38 , 8 , 33
Data 7 , 06 , 15 , 36 , 8 , 30
Data 7 , 08 , 15 , 35 , 8 , 27
Data 7 , 09 , 15 , 34 , 8 , 24
Data 7 , 11 , 15 , 33 , 8 , 22
Data 7 , 13 , 15 , 32 , 8 , 19
Data 7 , 14 , 15 , 31 , 8 , 16
Data 7 , 16 , 15 , 30 , 8 , 14
Data 7 , 17 , 15 , 29 , 8 , 12
Data 7 , 19 , 15 , 29 , 8 , 09
Data 7 , 20 , 15 , 28 , 8 , 07
Data 7 , 22 , 15 , 27 , 8 , 05
Data 7 , 23 , 15 , 26 , 8 , 03
Data 7 , 25 , 15 , 26 , 8 , 01
Data 7 , 26 , 15 , 25 , 7 , 59
Data 7 , 27 , 15 , 25 , 7 , 57
Data 7 , 29 , 15 , 24 , 7 , 55
Data 7 , 30 , 15 , 24 , 7 , 54
Data 7 , 31 , 15 , 24 , 7 , 52
Data 7 , 32 , 15 , 23 , 7 , 51
Data 7 , 33 , 15 , 23 , 7 , 49
Data 7 , 34 , 15 , 23 , 7 , 48
Data 7 , 35 , 15 , 23 , 7 , 47
Data 7 , 36 , 15 , 23 , 7 , 46
Data 7 , 37 , 15 , 23 , 7 , 45
Data 7 , 38 , 15 , 23 , 7 , 44
Data 7 , 39 , 15 , 23 , 7 , 44
Data 7 , 40 , 15 , 23 , 7 , 43
Data 7 , 40 , 15 , 23 , 7 , 42
Data 7 , 41 , 15 , 24 , 7 , 42
Data 7 , 42 , 15 , 24 , 7 , 42
Data 7 , 42 , 15 , 25 , 7 , 42
Data 7 , 43 , 15 , 25 , 7 , 42
Data 7 , 43 , 15 , 26 , 7 , 42
Data 7 , 44 , 15 , 26 , 7 , 42
Data 7 , 44 , 15 , 27 , 7 , 42
Data 7 , 44 , 15 , 27 , 7 , 43
Data 7 , 45 , 15 , 28 , 7 , 43
Data 7 , 45 , 15 , 29 , 7 , 44
Data 7 , 45 , 15 , 30 , 7 , 45
Data 7 , 45 , 15 , 31 , 7 , 45
Data 7 , 45 , 15 , 32 , 7 , 46