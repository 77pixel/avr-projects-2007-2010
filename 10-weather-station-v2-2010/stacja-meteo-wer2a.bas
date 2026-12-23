'Stacja Meteo
'własność piXel7
'tylko do użytku niekomercyjnego

$lib "LCD-SIEMENS_S65_LS020_256_W1.LBX"
$regfile = "m32def.dat"
Config Graphlcd = Color , Controlport = Portb , Cs = 2 , Rs = 0 , Scl = 3 , Sda = 4 , Reset = 1
'Config Timer1 = Pwm , Prescale = 1 , Pwm = 10 , Compare A Pwm = Clear Up

Dim Address As Byte , Command As Byte

Dim Skoktab As Byte
Dim Cisn(144) As Byte
Dim Tempwew(144) As Byte
Dim Tempzew(144) As Byte
Dim Wilgot(144) As Byte
Dim Szybki(144) As Byte

Dim Krok As Byte , Krok1 As Byte , Krok2 As Byte
Dim Nkrok As Byte , Nkrok1 As Byte

Dim Dataword As Word

Dim Dane As Single , Dane2 As Single
Dim Odczyt As Integer

Dim Calc As Single
Dim Calc2 As Single
Dim Tekstwys As String * 16

Dim Il_uart As Byte

Dim Trig As Byte

Dim Kolwyn As Byte
Dim Kolorwyk As Byte
Dim Szary As Byte
Dim Min2 As Byte
Dim Obieg As Byte
Dim Wyswietl As Byte
Dim Tx1 As String * 2 , Tx2 As String * 2 , Tx3 As String * 2 , Tx4 As String * 2 , Tx5 As String * 2 , Tx6 As String * 2 ,


Dim Sek1 As String * 2 , Minu1 As String * 2 , Godz1 As String * 2
Dim Sek As Byte , Minu As Byte , Godz As Byte , Dzien As Byte , Mies As Byte , Mies11 As Byte , Dzientyg As Word
Dim Tablicaczasow(6) As Byte , Czasletni As Bit , Rok As Word , Zmrok As Bit , Rokprzest As Bit , Rokp As Word
Dim Nrdnia As Word , Dzienjul As Single , Testrok As Word , Zmdzien As Byte , Faza As Single , Moon As Byte , Moontx As String * 1

Dim S_wilgotnosc As String * 7
Dim S_cisnienie As String * 7
Dim S_temp_zew As String * 7
Dim S_temp_wew As String * 7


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

Const Kbox = &B0000000
Const Kramki = &B1101101
Const Nieb = &B0000001
Const Bialy = &HFF
Const Czarny = &H0
Const Czerwony = &B1100000
Const Zielony = &B0011100
Szary = &B0100101
Kolorwyk = &B1111111
Const Czielony = &B1101100
Const Koltla = &B0000000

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
Rok = 2008
Zmrok = 0
Gosub Datapcf
Gosub Dzienjulian


'PĘTLA GŁÓWNA #################################################################

Pocz:
Cls


Krok = 0
Do
Setfont Ksiezyc
For Krok1 = 0 To 7
     Setfont Ksiezyc
     Lcdat 66 , 55 , Krok1 , Bialy , Koltla
     Waitms 250
Next Krok1
Incr Krok
Loop Until Krok = 2
'For Krok1 = 1 To 8


'  Line(51 , Krok1) -(131 , Krok1) , Krok2

'  Krok = Krok + 31
'  Krok2 = Krok1 + Krok

'Next Krok1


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

If Il_uart = 25 Then
        Print "1" ;
        Print S_temp_zew;
        Print Chr(13);

        Print "2" ;
        Print S_temp_wew;
        Print Chr(13);

        Print "3" ;
        Print S_cisnienie;
        Print Chr(13);

        Print "4" ;
        Print S_wilgotnosc;
        Print Chr(13);

        Il_uart = 0


End If
Incr Il_uart

If Obieg >= 20 Then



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
      Call Formatowanie(dane , 1)
      S_temp_zew = Tekstwys

      Tekstwys = Tekstwys + "*:"
      Setfont Color16x16
      Lcdat 46 , 45 , Tekstwys , Kolwyn , Kbox

      Case 2

      Gosub Temp_wew
      Gosub Wykres_temp_wew
      Call Formatowanie(dane , 1)
      S_temp_wew = Tekstwys
      Tekstwys = Tekstwys + "*:"
      Setfont Color16x16
      Lcdat 46 , 45 , Tekstwys , Kolwyn , Kbox


     Case 3

      Gosub Cisnienie
      Gosub Wykres_cisnienie
      Call Formatowanie(dane , 1)
      S_cisnienie = Tekstwys
      Tekstwys = Tekstwys + "!#"
      Setfont Color16x16
      Lcdat 46 , 45 , Tekstwys , Kolwyn , Kbox


     Case 4

      Gosub Wilgotnosc
      Gosub Wykres_wilgotnosc
      Call Formatowanie(dane , 1)
      S_wilgotnosc = Tekstwys
      Tekstwys = Tekstwys + " %"
      Setfont Color16x16
      Lcdat 46 , 30 , Tekstwys , Kolwyn , Kbox


     Case 5

     Gosub Dataiczas
  End Select





End If

Incr Obieg







If Min2 >= 87 Then
Gosub Przesun_tablice
Min2 = 0
End If

Loop
End

'WYKRESY ######################################################################

Wykres_temp_zew:

Tx1 = "20" : Tx2 = "10" : Tx3 = " 0" : Tx4 = "10" : Tx5 = "20" : Tx6 = "30"

Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Tempzew(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_temp_wew:

Tx1 = "16" : Tx2 = "18" : Tx3 = "20" : Tx4 = "22" : Tx5 = "24" : Tx6 = "26"


Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Tempwew(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_cisnienie:
Tx1 = "70" : Tx2 = "80" : Tx3 = "90" : Tx4 = "10" : Tx5 = "20" : Tx6 = "30"

Gosub Dolnywykres

For Krok = 1 To 144
  Krok1 = Krok + 19
  Krok2 = 131 - Cisn(krok)
  Pset Krok2 , Krok1 , Kolorwyk
Next Krok

Return

'______________________________________________________________________________

Wykres_wilgotnosc:

Tx1 = "10" : Tx2 = "20" : Tx3 = "30" : Tx4 = "40" : Tx5 = "50" : Tx6 = "60"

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

      Box(59 , 0) -(131 , 175) , Koltla

      For Krok1 = 67 To 117 Step 10
        Line(krok1 , 20) -(krok1 , 164) , Czielony          'poziome linie wykresu
        Pset Krok1 , 19 , Zielony                           'pionowe znaczniki na osi
      Next Krok1

      For Krok1 = 20 To 164 Step 36
        Line(68 , Krok1) -(116 , Krok1) , Czielony          ' pionowe linie czasu
        Line(118 , Krok1) -(119 , Krok1) , Zielony          ' pionowe znaczniki czasu na osi 2 pixele
      Next Krok1

      Setfont Color8x8
      Lcdat 120 , 15 , "24h 18h  12h  6h  0h" , Zielony , Koltla

      Lcdat 112 , 0 , Tx1 , Zielony , Koltla
      Lcdat 102 , 0 , Tx2 , Zielony , Koltla
      Lcdat 92 , 0 , Tx3 , Zielony , Koltla
      Lcdat 82 , 0 , Tx4 , Zielony , Koltla
      Lcdat 72 , 0 , Tx5 , Zielony , Koltla
      Lcdat 62 , 0 , Tx6 , Zielony , Koltla


Return

'______________________________________________________________________________

Dataiczas:

     Call Datapcf

     Setfont Color8x8

     Tekstwys = Lookupstr(dzientyg , Dnityg)
     Lcdat 60 , 67 , Tekstwys , Bialy , Koltla              'DZIEN TYGODNIA

     Mies11 = Mies - 1
     Tekstwys = Lookupstr(mies11 , Miesiace)
     Lcdat 40 , 67 , Tekstwys , Bialy , Koltla              'MIESIĄC

     Lcdat 105 , 90 , "DL DNIA" , Bialy , Koltla
     Lcdat 77 , 3 , "WSCH SL" , Bialy , Koltla
     Lcdat 105 , 3 , "ZACH SL" , Bialy , Koltla

     Setfont 32x32

     If Dzien < 10 Then
         Krok = 31
       Else
         Krok = 0
     End If

     Lcdat 62 , Krok , Dzien , Bialy , Koltla               'DZIEŃ MIESIACA

     Call Policzdzien
     Setfont Color16x16

     Tekstwys = "0" + Str(tablicaczasow(1))
     Lcdat 94 , 11 , Tekstwys , Bialy , Koltla              'wysw godzin wschodu

     Showpic 43 , 30 , Dwukr

     If Tablicaczasow(2) < 10 Then
         Tekstwys = "0" + Str(tablicaczasow(2))
        Else
         Tekstwys = Str(tablicaczasow(2))
     End If
     Lcdat 94 , 48 , Tekstwys , Bialy , Koltla              'wysw minut wschodu



     Tekstwys = Str(tablicaczasow(5))
     Lcdat 122 , 11 , Tekstwys , Bialy , Koltla             'wysw godzin zachodu

     Showpic 43 , 2 , Dwukr

     If Tablicaczasow(6) < 10 Then
         Tekstwys = "0" + Str(tablicaczasow(6))
        Else
          Tekstwys = Str(tablicaczasow(6))
     End If
     Lcdat 122 , 48 , Tekstwys , Bialy , Koltla             'wysw minut zachodu



     If Tablicaczasow(3) < 10 Then
         Tekstwys = "0" + Str(tablicaczasow(3))
        Else
         Tekstwys = Str(tablicaczasow(3))
     End If
     Lcdat 122 , 98 , Tekstwys , Bialy , Koltla             'wysw godziny trwania

     Showpic 132 , 2 , Dwukr

     If Tablicaczasow(4) < 10 Then
         Tekstwys = "0" + Str(tablicaczasow(4))
        Else
         Tekstwys = Str(tablicaczasow(4))
     End If
     Lcdat 122 , 137 , Tekstwys , Bialy , Koltla            'wysw minut trwania

     Setfont Ksiezyc
     Lcdat 72 , 108 , Moon , Bialy , Koltla                 'wyswietlenie fazy księzyca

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
   Waitms 750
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
      Dane = Dane + 34
      Tempzew(144) = Dane

      '-------------------------------

      For Krok = 2 To 144
        Skoktab = Tempwew(krok)
        Krok1 = Krok - 1
        Tempwew(krok1) = Skoktab
      Next Krok

      Gosub Temp_wew
      Dane = Dane * 5
      Dane = Dane - 66
      Tempwew(144) = Dane

      '-------------------------------

      For Krok = 2 To 144
        Skoktab = Cisn(krok)
        Krok1 = Krok - 1
        Cisn(krok1) = Skoktab
      Next Krok

      Gosub Cisnienie
      Dane = Dane - 956
      Dane2 = Dane / 7
      Dane = Dane - Dane2
      Cisn(144) = Dane

      '-------------------------------

      For Krok = 2 To 144
        Skoktab = Wilgot(krok)
        Krok1 = Krok - 1
        Wilgot(krok1) = Skoktab
      Next Krok

      Gosub Wilgotnosc
      Dane = Dane + 4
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

    Godz = Makedec(godz)

    If Czasletni = 1 Then
         If Godz = 23 Then
            Godz = 0
         Else
            Incr Godz
         End If
     End If

     Godz1 = Str(godz)

     Setfont 32x32
     Tekstwys = Format(godz1 , "00") + ":" + Format(minu1 , "00")
     Lcdat 23 , 6 , Tekstwys , Bialy , Czarny

End Sub
'______________________________________________________________________________

Sub Policzdzien

      Local Index1 As Byte
      Local Dodajgodz As Byte
      Local Dodajmin As Byte

      Gosub Iloscdni

      Decr Nrdnia

      Nrdnia = Nrdnia * 4

      For Index1 = 1 To 4
          Tablicaczasow(index1) = Lookup(nrdnia , Czasy)
          Incr Nrdnia
      Next Index1

      If Czasletni = 1 Then
          Incr Tablicaczasow(1)
      End If

      Tablicaczasow(5) = Tablicaczasow(1) + Tablicaczasow(3)       'dodaj godziny
      Tablicaczasow(6) = Tablicaczasow(2) + Tablicaczasow(4)       'dodaj minuty

      If Tablicaczasow(6) > 59 Then                         'obliczanie minut długosci dnia przy sumie >59
         Incr Tablicaczasow(5)
         Tablicaczasow(6) = Tablicaczasow(6) - 59
      End If

End Sub

'_______________________________________________________________________________

Iloscdni:

      Select Case Mies
       Case 1
       Nrdnia = Dzien
       Case 2
        Nrdnia = Dzien + 31
       Case 3
        Nrdnia = Dzien + 60
       Case 4
        Nrdnia = Dzien + 91
       Case 5
        Nrdnia = Dzien + 121
       Case 6
        Nrdnia = Dzien + 152
       Case 7
        Nrdnia = Dzien + 182
       Case 8
       Nrdnia = Dzien + 213
       Case 9
        Nrdnia = Dzien + 244
       Case 10
        Nrdnia = Dzien + 274
       Case 11
       Nrdnia = Dzien + 305
       Case 12
        Nrdnia = Dzien + 335
      End Select

      If Mies > 2 And Testrok <> 0 Then
      Decr Nrdnia
      End If

Return


'______________________________________________________________________________


Sub Datapcf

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


    If Zmdzien <> Dzien Then

           Incr Dzienjul
           Gosub Policzfaze

           If Mies = 1 And Dzien = 1 Then

                  Incr Rok
                  Testrok = Rok Mod 4

                  If Testrok = 0 Then
                         Rokprzest = 1
                  Else
                         Rokprzest = 0
                  End If
           End If


          If Czasletni = 0 And Mies = 3 And Dzien > 24 And Dzientyg = 0 Then
                  If Godz = 2 Then
                     Godz = 3
                     Godz = Makebcd(godz)
                     Call Ustawgodz
                     Czasletni = 1
                  End If
          End If

          If Czasletni = 1 And Mies = 10 And Dzien > 24 And Dzientyg = 0 Then
                  If Godz = 3 Then
                     Godz = 2
                     Godz = Makebcd(godz)
                     Call Ustawgodz
                     Czasletni = 0
                  End If
          End If
    End If

    Zmdzien = Dzien
End Sub

'_______________________________________________________________________________

Policzfaze:

  Faza = Dzienjul / 29.53059028
  Faza = Faza - 83000.3033
  Call Formatowanie(faza , 1)

  Krok = 1

  Do

  Moontx = Mid(tekstwys , Krok , 1)
  Krok1 = Asc(moontx)
  Incr Krok
  Loop Until Krok1 = 46


  Moontx = Mid(tekstwys , Krok , 1)

  Krok = Val(moontx)

  If Krok < 2 Then Moon = Krok
  If Krok = 2 Or Krok = 3 Then Moon = 2
  If Krok > 3 And Krok < 7 Then Moon = Krok - 1
  If Krok = 7 Or Krok = 8 Then Moon = 6
  If Krok = 9 Then Moon = 7

Return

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

Do                                                          'ustawianie czasu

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

   If Czasletni = 1 Then
         If Godz = 0 Then
         Godz = 23
         Else
         Godz = Godz - 1
      End If
   End If
   Godz = Makebcd(godz)
   Call Ustawgodz
End If

Loop Until Command = 59

Waitms 200
Setfont Color16x16

Do                                                          'ustawianie daty

   Call Datapcf

   If Dzien < 10 Then
         Tekstwys = "0" + Str(dzien)
      Else
         Tekstwys = Str(dzien)
   End If

   Lcdat 42 , 10 , Tekstwys , Bialy , Koltla

   If Mies < 10 Then
         Tekstwys = "0" + Str(mies)
      Else
         Tekstwys = Str(mies)
   End If

   Lcdat 42 , 65 , Tekstwys , Bialy , Koltla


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

Waitms 200

Do                                                          'ustawainie roku

Lcdat 65 , 10 , Rok , Bialy , Koltla
If Command = 17 Then Incr Rok
If Command = 16 Then Decr Rok
Gosub Mamrc5

Loop Until Command = 59

Waitms 200

Setfont Color8x8

Do
     Call Datapcf

     Tekstwys = Lookupstr(dzientyg , Dnityg)
     Lcdat 80 , 10 , Tekstwys , Bialy , Koltla
     Lcdat 80 , 100 , Czasletni , Bialy , Koltla

     If Command = 17 Then
        Incr Dzientyg
        If Dzientyg >= 7 Then Dzientyg = 0
        Mies = Makebcd(mies)
        Mies.7 = Dzientyg.2 : Mies.6 = Dzientyg.1 : Mies.5 = Dzientyg.0
        Call Ustawmies
        Waitms 200
     End If

     If Command = 16 Then
        Toggle Czasletni
        Waitms 100
     End If
     Gosub Dzienjulian
     Lcdat 123 , 10 , Dzienjul , Bialy , Koltla
     Gosub Mamrc5

Loop Until Command = 59

     Gosub Dzienjulian


Goto Menu
'______________________________________________________________________________

Dzienjulian:

   Dzienjul = 2454466.5

   Rokp = Rok - 2008

   Dzienjul = Rokp * 365
   Gosub Iloscdni
   Dzienjul = Dzienjul + Nrdnia
   Dzienjul = 2454466.5 + Dzienjul

Return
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
Data "NIE" , "PON" , "WTO" , "SRO" , "CZW" , "PIA" , "SOB"

Miesiace:
Data "STY" , "LUT" , "MAR" , "KWI" , "MAJ" , "CZE" , "LIP" , "SIE"
Data "WRZ" , "PAZ" , "LIS" , "GRU"

$include "ksiezyc.font"
$include "32x32a.font"
$include "color16x16.font"
$include "color8x8.font"


Czasy:
Data 7 , 45 , 7 , 48
Data 7 , 45 , 7 , 49
Data 7 , 44 , 7 , 50
Data 7 , 44 , 7 , 52
Data 7 , 44 , 7 , 53
Data 7 , 44 , 7 , 55
Data 7 , 43 , 7 , 57
Data 7 , 43 , 7 , 58
Data 7 , 42 , 8 , 00
Data 7 , 42 , 8 , 02
Data 7 , 41 , 8 , 04
Data 7 , 40 , 8 , 07
Data 7 , 39 , 8 , 09
Data 7 , 39 , 8 , 11
Data 7 , 38 , 8 , 14
Data 7 , 37 , 8 , 16
Data 7 , 36 , 8 , 19
Data 7 , 35 , 8 , 21
Data 7 , 34 , 8 , 24
Data 7 , 33 , 8 , 27
Data 7 , 32 , 8 , 30
Data 7 , 31 , 8 , 32
Data 7 , 29 , 8 , 35
Data 7 , 28 , 8 , 38
Data 7 , 27 , 8 , 42
Data 7 , 25 , 8 , 45
Data 7 , 24 , 8 , 48
Data 7 , 23 , 8 , 51
Data 7 , 21 , 8 , 54
Data 7 , 20 , 8 , 58
Data 7 , 18 , 9 , 01
Data 7 , 17 , 9 , 05
Data 7 , 15 , 9 , 08
Data 7 , 13 , 9 , 11
Data 7 , 12 , 9 , 15
Data 7 , 10 , 9 , 19
Data 7 , 08 , 9 , 22
Data 7 , 06 , 9 , 26
Data 7 , 05 , 9 , 29
Data 7 , 03 , 9 , 33
Data 7 , 01 , 9 , 37
Data 6 , 59 , 9 , 41
Data 6 , 57 , 9 , 44
Data 6 , 55 , 9 , 48
Data 6 , 53 , 9 , 52
Data 6 , 51 , 9 , 56
Data 6 , 49 , 10 , 00
Data 6 , 47 , 10 , 04
Data 6 , 45 , 10 , 07
Data 6 , 43 , 10 , 11
Data 6 , 41 , 10 , 15
Data 6 , 39 , 10 , 19
Data 6 , 37 , 10 , 23
Data 6 , 35 , 10 , 27
Data 6 , 33 , 10 , 31
Data 6 , 31 , 10 , 35
Data 6 , 29 , 10 , 39
Data 6 , 26 , 10 , 43
Data 6 , 24 , 10 , 47
Data 6 , 22 , 10 , 51
Data 6 , 20 , 10 , 55
Data 6 , 18 , 10 , 59
Data 6 , 15 , 11 , 03
Data 6 , 13 , 11 , 07
Data 6 , 11 , 11 , 11
Data 6 , 09 , 11 , 15
Data 6 , 06 , 11 , 19
Data 6 , 04 , 11 , 24
Data 6 , 02 , 11 , 28
Data 6 , 00 , 11 , 32
Data 5 , 57 , 11 , 36
Data 5 , 55 , 11 , 40
Data 5 , 53 , 11 , 44
Data 5 , 50 , 11 , 48
Data 5 , 48 , 11 , 52
Data 5 , 46 , 11 , 56
Data 5 , 43 , 12 , 00
Data 5 , 41 , 12 , 04
Data 5 , 39 , 12 , 08
Data 5 , 36 , 12 , 12
Data 5 , 34 , 12 , 17
Data 5 , 32 , 12 , 21
Data 5 , 29 , 12 , 25
Data 5 , 27 , 12 , 29
Data 5 , 25 , 12 , 33
Data 5 , 22 , 12 , 37
Data 5 , 20 , 12 , 41
Data 5 , 18 , 12 , 45
Data 5 , 15 , 12 , 49
Data 5 , 13 , 12 , 53
Data 5 , 11 , 12 , 57
Data 5 , 08 , 13 , 01
Data 5 , 06 , 13 , 05
Data 5 , 04 , 13 , 09
Data 5 , 01 , 13 , 13
Data 4 , 59 , 13 , 17
Data 4 , 57 , 13 , 21
Data 4 , 55 , 13 , 25
Data 4 , 52 , 13 , 29
Data 4 , 50 , 13 , 33
Data 4 , 48 , 13 , 37
Data 4 , 45 , 13 , 41
Data 4 , 43 , 13 , 45
Data 4 , 41 , 13 , 49
Data 4 , 39 , 13 , 53
Data 4 , 37 , 13 , 57
Data 4 , 34 , 14 , 01
Data 4 , 32 , 14 , 05
Data 4 , 30 , 14 , 09
Data 4 , 28 , 14 , 13
Data 4 , 26 , 14 , 17
Data 4 , 24 , 14 , 20
Data 4 , 22 , 14 , 24
Data 4 , 19 , 14 , 28
Data 4 , 17 , 14 , 32
Data 4 , 15 , 14 , 35
Data 4 , 13 , 14 , 39
Data 4 , 11 , 14 , 43
Data 4 , 09 , 14 , 47
Data 4 , 07 , 14 , 50
Data 4 , 05 , 14 , 54
Data 4 , 03 , 14 , 58
Data 4 , 02 , 15 , 01
Data 4 , 00 , 15 , 05
Data 3 , 58 , 15 , 08
Data 3 , 56 , 15 , 12
Data 3 , 54 , 15 , 15
Data 3 , 52 , 15 , 19
Data 3 , 51 , 15 , 22
Data 3 , 49 , 15 , 25
Data 3 , 47 , 15 , 29
Data 3 , 46 , 15 , 32
Data 3 , 44 , 15 , 35
Data 3 , 42 , 15 , 38
Data 3 , 41 , 15 , 41
Data 3 , 39 , 15 , 44
Data 3 , 38 , 15 , 47
Data 3 , 36 , 15 , 50
Data 3 , 35 , 15 , 53
Data 3 , 34 , 15 , 56
Data 3 , 32 , 15 , 59
Data 3 , 31 , 16 , 02
Data 3 , 30 , 16 , 04
Data 3 , 29 , 16 , 07
Data 3 , 27 , 16 , 10
Data 3 , 26 , 16 , 12
Data 3 , 25 , 16 , 14
Data 3 , 24 , 16 , 17
Data 3 , 23 , 16 , 19
Data 3 , 22 , 16 , 21
Data 3 , 21 , 16 , 23
Data 3 , 20 , 16 , 25
Data 3 , 20 , 16 , 27
Data 3 , 19 , 16 , 29
Data 3 , 18 , 16 , 31
Data 3 , 17 , 16 , 32
Data 3 , 17 , 16 , 34
Data 3 , 16 , 16 , 36
Data 3 , 16 , 16 , 37
Data 3 , 15 , 16 , 38
Data 3 , 15 , 16 , 39
Data 3 , 15 , 16 , 41
Data 3 , 14 , 16 , 42
Data 3 , 14 , 16 , 42
Data 3 , 14 , 16 , 43
Data 3 , 14 , 16 , 44
Data 3 , 14 , 16 , 45
Data 3 , 14 , 16 , 45
Data 3 , 14 , 16 , 45
Data 3 , 14 , 16 , 46
Data 3 , 14 , 16 , 46
Data 3 , 14 , 16 , 46
Data 3 , 14 , 16 , 46
Data 3 , 14 , 16 , 46
Data 3 , 15 , 16 , 46
Data 3 , 15 , 16 , 45
Data 3 , 16 , 16 , 45
Data 3 , 16 , 16 , 44
Data 3 , 17 , 16 , 44
Data 3 , 17 , 16 , 43
Data 3 , 18 , 16 , 42
Data 3 , 19 , 16 , 41
Data 3 , 19 , 16 , 40
Data 3 , 20 , 16 , 39
Data 3 , 21 , 16 , 38
Data 3 , 22 , 16 , 36
Data 3 , 23 , 16 , 35
Data 3 , 23 , 16 , 33
Data 3 , 24 , 16 , 32
Data 3 , 25 , 16 , 30
Data 3 , 26 , 16 , 28
Data 3 , 28 , 16 , 26
Data 3 , 29 , 16 , 24
Data 3 , 30 , 16 , 22
Data 3 , 31 , 16 , 20
Data 3 , 32 , 16 , 18
Data 3 , 33 , 16 , 16
Data 3 , 35 , 16 , 13
Data 3 , 36 , 16 , 11
Data 3 , 37 , 16 , 09
Data 3 , 39 , 16 , 06
Data 3 , 40 , 16 , 03
Data 3 , 41 , 16 , 01
Data 3 , 43 , 15 , 58
Data 3 , 44 , 15 , 55
Data 3 , 46 , 15 , 52
Data 3 , 47 , 15 , 49
Data 3 , 49 , 15 , 46
Data 3 , 50 , 15 , 43
Data 3 , 52 , 15 , 40
Data 3 , 53 , 15 , 37
Data 3 , 55 , 15 , 34
Data 3 , 56 , 15 , 31
Data 3 , 58 , 15 , 28
Data 3 , 59 , 15 , 24
Data 4 , 01 , 15 , 21
Data 4 , 02 , 15 , 18
Data 4 , 04 , 15 , 14
Data 4 , 06 , 15 , 11
Data 4 , 07 , 15 , 07
Data 4 , 09 , 15 , 04
Data 4 , 10 , 15 , 00
Data 4 , 12 , 14 , 57
Data 4 , 14 , 14 , 53
Data 4 , 15 , 14 , 50
Data 4 , 17 , 14 , 46
Data 4 , 19 , 14 , 42
Data 4 , 20 , 14 , 39
Data 4 , 22 , 14 , 35
Data 4 , 24 , 14 , 31
Data 4 , 25 , 14 , 28
Data 4 , 27 , 14 , 24
Data 4 , 28 , 14 , 20
Data 4 , 30 , 14 , 16
Data 4 , 32 , 14 , 12
Data 4 , 33 , 14 , 09
Data 4 , 35 , 14 , 05
Data 4 , 37 , 14 , 01
Data 4 , 38 , 13 , 57
Data 4 , 40 , 13 , 53
Data 4 , 42 , 13 , 49
Data 4 , 43 , 13 , 45
Data 4 , 45 , 13 , 42
Data 4 , 47 , 13 , 38
Data 4 , 48 , 13 , 34
Data 4 , 50 , 13 , 30
Data 4 , 51 , 13 , 26
Data 4 , 53 , 13 , 22
Data 4 , 55 , 13 , 18
Data 4 , 56 , 13 , 14
Data 4 , 58 , 13 , 10
Data 5 , 00 , 13 , 06
Data 5 , 01 , 13 , 02
Data 5 , 03 , 12 , 58
Data 5 , 05 , 12 , 54
Data 5 , 06 , 12 , 50
Data 5 , 08 , 12 , 46
Data 5 , 10 , 12 , 42
Data 5 , 11 , 12 , 38
Data 5 , 13 , 12 , 34
Data 5 , 14 , 12 , 30
Data 5 , 16 , 12 , 26
Data 5 , 18 , 12 , 22
Data 5 , 19 , 12 , 18
Data 5 , 21 , 12 , 14
Data 5 , 23 , 12 , 10
Data 5 , 24 , 12 , 06
Data 5 , 26 , 12 , 02
Data 5 , 28 , 11 , 58
Data 5 , 29 , 11 , 54
Data 5 , 31 , 11 , 50
Data 5 , 33 , 11 , 46
Data 5 , 34 , 11 , 42
Data 5 , 36 , 11 , 38
Data 5 , 38 , 11 , 34
Data 5 , 39 , 11 , 30
Data 5 , 41 , 11 , 26
Data 5 , 43 , 11 , 22
Data 5 , 45 , 11 , 18
Data 5 , 46 , 11 , 14
Data 5 , 48 , 11 , 10
Data 5 , 50 , 11 , 06
Data 5 , 51 , 11 , 02
Data 5 , 53 , 10 , 58
Data 5 , 55 , 10 , 54
Data 5 , 57 , 10 , 50
Data 5 , 58 , 10 , 46
Data 6 , 00 , 10 , 42
Data 6 , 02 , 10 , 38
Data 6 , 04 , 10 , 34
Data 6 , 05 , 10 , 30
Data 6 , 07 , 10 , 26
Data 6 , 09 , 10 , 22
Data 6 , 11 , 10 , 18
Data 6 , 13 , 10 , 15
Data 6 , 14 , 10 , 11
Data 6 , 16 , 10 , 07
Data 6 , 18 , 10 , 03
Data 6 , 20 , 9 , 59
Data 6 , 21 , 9 , 55
Data 6 , 23 , 9 , 52
Data 6 , 25 , 9 , 48
Data 6 , 27 , 9 , 44
Data 6 , 29 , 9 , 40
Data 6 , 31 , 9 , 37
Data 6 , 32 , 9 , 33
Data 6 , 34 , 9 , 29
Data 6 , 36 , 9 , 26
Data 6 , 38 , 9 , 22
Data 6 , 40 , 9 , 19
Data 6 , 41 , 9 , 15
Data 6 , 43 , 9 , 12
Data 6 , 45 , 9 , 08
Data 6 , 47 , 9 , 05
Data 6 , 49 , 9 , 01
Data 6 , 50 , 8 , 58
Data 6 , 52 , 8 , 55
Data 6 , 54 , 8 , 51
Data 6 , 56 , 8 , 48
Data 6 , 57 , 8 , 45
Data 6 , 59 , 8 , 42
Data 7 , 01 , 8 , 39
Data 7 , 03 , 8 , 36
Data 7 , 04 , 8 , 33
Data 7 , 06 , 8 , 30
Data 7 , 08 , 8 , 27
Data 7 , 09 , 8 , 24
Data 7 , 11 , 8 , 22
Data 7 , 13 , 8 , 19
Data 7 , 14 , 8 , 16
Data 7 , 16 , 8 , 14
Data 7 , 17 , 8 , 12
Data 7 , 19 , 8 , 09
Data 7 , 20 , 8 , 07
Data 7 , 22 , 8 , 05
Data 7 , 23 , 8 , 03
Data 7 , 25 , 8 , 01
Data 7 , 26 , 7 , 59
Data 7 , 27 , 7 , 57
Data 7 , 29 , 7 , 55
Data 7 , 30 , 7 , 54
Data 7 , 31 , 7 , 52
Data 7 , 32 , 7 , 51
Data 7 , 33 , 7 , 49
Data 7 , 34 , 7 , 48
Data 7 , 35 , 7 , 47
Data 7 , 36 , 7 , 46
Data 7 , 37 , 7 , 45
Data 7 , 38 , 7 , 44
Data 7 , 39 , 7 , 44
Data 7 , 40 , 7 , 43
Data 7 , 40 , 7 , 42
Data 7 , 41 , 7 , 42
Data 7 , 42 , 7 , 42
Data 7 , 42 , 7 , 42
Data 7 , 43 , 7 , 42
Data 7 , 43 , 7 , 42
Data 7 , 44 , 7 , 42
Data 7 , 44 , 7 , 42
Data 7 , 44 , 7 , 43
Data 7 , 45 , 7 , 43
Data 7 , 45 , 7 , 44
Data 7 , 45 , 7 , 45
Data 7 , 45 , 7 , 45
Data 7 , 45 , 7 , 46



Dwukr:
$bgf "dwukropek.bgc"