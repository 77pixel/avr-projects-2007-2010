
$lib "Datetime.lbx"
$regfile = "m32def.dat"

'ZMIENNE GLOBALNE________________________________________________________________________

Dim Bufor(500) As Byte At &H0060
Dim Tekst As String * 60 At &H0254
Dim Predkosc As Byte At &H0291
Dim C As Word At &H0292

Dim Ustawienia_fl As Byte At &H0294
Dim Indexbufor As Word
Dim Pozycja As Word

Dim Op As Byte

Dim Temperatura As String * 5
Dim T_max_s As Single , T_max As String * 5
Dim T_min_s As Single , T_min As String * 5

Dim Godziny As Byte , Godziny_str As String * 2
Dim Minuty As Byte , Minuty_str As String * 2

Dim Dzien As Byte , Miesiac As Byte , Rok As Byte

Dim Dzien_str As String * 2
Dim Miesiac_str As String * 2

Dim Tablicaczasow(6) As Byte
'1-godz wsch,2-min wsch, 3-godz zach, 4-min wsch, 5-godz trw, 6-min trw

Dim Zmiana_roku As Byte
Dim Dzien_jul As Single
Dim Faza_ksiezyca As Byte

Dim Cisnienie_h As Byte , Cisnienie_l As Byte
Dim Cisnienie_trig As Single
Dim Cisnienie_int As Integer
Dim Cisnienie_sin As Single
Dim Cisnienie_str As String * 10

Dim Cis_max_s As Single , Cis_max As String * 6
Dim Cis_min_s As Single , Cis_min As String * 6

Dim Cis_stare As Single , Cis_nowe As Single
Dim Cis_licz As Byte
Dim Cis_temp1 As Byte
Dim Cis_str As String * 1


'KONFIGURACJA___________________________________________________________________

Config Porta = Output
Config Portb = Output

Config Portc.5 = Output
Config Portc.4 = Output
Config Portc.3 = Output

Config Portd.2 = Input : Set Portd.2
Config Portd.3 = Input : Set Portd.3

Config Int0 = Falling
Config Int1 = Falling

Config 1wire = Portc.2
Config Sda = Portd.5
Config Scl = Portd.4

On Int0 Przerwanie_0
On Int1 Przerwanie_1


'PROCEDURY______________________________________________________________________


Declare Sub Laduj_bufor()
Declare Sub Zapal_tablice()
Declare Sub Ds18()
Declare Sub Ustaw_czas()
Declare Sub Podaj_date()
Declare Sub Spadajacy_napis()
Declare Sub Wedujacy_napis()


Enable Interrupts
Enable Int0
Enable Int1

T_max_s = -60 : T_min_s = 100
Cis_max_s = 800 : Cis_min_s = 1200

Ustawienia_fl = 0
Predkosc = 15
Rok = 9
Cisnienie_trig = 0



Call Ds18

'PETLA GŁOWNA___________________________________________________________________

Do


  While Ustawienia_fl = 0


       'wyswietl godzine
       Gosub Podaj_godzine
       Tekst = " " + Godziny_str + ":" + Minuty_str
       Call Laduj_bufor

       For Op = 1 To 180
            C = 102
            Call Zapal_tablice
            If Ustawienia_fl = 1 Then Exit While
       Next Op

       'wyswietl date
       Gosub Podaj_date
       Tekst = " " + Dzien_str + "/" + Miesiac_str
       Call Laduj_bufor

       For Op = 1 To 180
            C = 103
            Call Zapal_tablice
            If Ustawienia_fl = 1 Then Exit While
       Next Op

       'wyswietl ciśnienie
       Gosub Cisnienie
       Tekst = "    Ciśnienie: " + Cisnienie_str + " hpa " + Cis_str
       Call Laduj_bufor
       Call Wedujacy_napis
       If Ustawienia_fl = 1 Then Exit While

       'wyswietl ciśnienie max
       Tekst = "    Ciś max: " + Cis_max + " hpa"
       Call Laduj_bufor
       Call Wedujacy_napis
       If Ustawienia_fl = 1 Then Exit While

       'wyswietl cisnienie min
       Tekst = "    Ciś min: " + Cis_min + " hpa"
       Call Laduj_bufor
       Call Wedujacy_napis
       If Ustawienia_fl = 1 Then Exit While

       'wyswietl wschód,
       Tekst = "     Wschód: " + Str(tablicaczasow(1)) + ":" + Str(tablicaczasow(2))
       Call Laduj_bufor
       Call Wedujacy_napis
       If Ustawienia_fl = 1 Then Exit While

       'wyswietl zachód
       Tekst = "     Zachód: " + Str(tablicaczasow(3)) + ":" + Str(tablicaczasow(4))
       Call Laduj_bufor
       Call Wedujacy_napis
       If Ustawienia_fl = 1 Then Exit While

       'wyswietl dlugosc dnia
       Tekst = "     Długość dnia: " + Str(tablicaczasow(5)) + ":" + Str(tablicaczasow(6))
       Call Laduj_bufor
       Call Wedujacy_napis
       If Ustawienia_fl = 1 Then Exit While

       'wyswietl temperature, min, max
       Call Ds18
       Tekst = "      Temp: " + Temperatura + " 'C    " + "Tmax: " + T_max + " 'C    " + "Tmin: " + T_min + " 'C  "
       Call Laduj_bufor
       Call Wedujacy_napis

  Wend


  If Ustawienia_fl = 1 Then

       Ustawienia_fl = 0
       Gosub Ustawienia
       Enable Interrupts
       Enable Int0
       Enable Int1

  End If


Loop
End

'OBSLUGA PRZERWAŃ_____________________________________________________________

Przerwanie_0:

       Ustawienia_fl = 1
       Disable Int0
       Disable Int1
Return

'_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _

Przerwanie_1:
T_max_s = -60 : T_min_s = 100
Cis_max_s = 800 : Cis_min_s = 1200


Return

'USTAWIENIA__________________________________________________________________

Ustawienia:

    'Predkosc = 5

    Tekst = "     (1)Czas "
    Call Laduj_bufor
    Call Wedujacy_napis

    Op = 90
    Do
       If Pind.2 = 0 Then
          Waitms 40
          If Pind.2 = 0 Then
             Incr Minuty
             If Minuty > 59 Then Minuty = 0
             Minuty = Makebcd(minuty)

             I2cstart
             I2cwbyte &HA0
             I2cwbyte 3
             I2cwbyte Minuty
             I2cstop

             Op = 90
          End If
       End If


       If Pind.3 = 0 Then
          Waitms 40
          If Pind.3 = 0 Then
             Incr Godziny
             If Godziny = 24 Then Godziny = 0
             Godziny = Makebcd(godziny)

             I2cstart
             I2cwbyte &HA0
             I2cwbyte 4
             I2cwbyte Godziny
             I2cstop

             Op = 90
          End If
       End If

       Gosub Podaj_godzine
       Tekst = "[" + Godziny_str + ":" + Minuty_str + "]"
       Call Laduj_bufor
       C = 100
       Call Zapal_tablice

       Decr Op
    Loop Until Op = 0


'_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _

    Tekst = "     (2)Data "
    Call Laduj_bufor
    Call Wedujacy_napis

    Op = 80

    Do
       If Pind.2 = 0 Then
          Waitms 40
          If Pind.2 = 0 Then
             Incr Dzien

             If Dzien > 31 Then Dzien = 0
             Dzien = Makebcd(dzien)

             I2cstart
             I2cwbyte &HA0
             I2cwbyte 5
             I2cwbyte Dzien
             I2cstop

             Op = 80
          End If
       End If


       If Pind.3 = 0 Then
          Waitms 40
          If Pind.3 = 0 Then
             Incr Miesiac
             If Miesiac = 12 Then Miesiac = 0
             Miesiac = Makebcd(miesiac)

             I2cstart
             I2cwbyte &HA0
             I2cwbyte 6
             I2cwbyte Miesiac
             I2cstop

             Op = 80
          End If
       End If

       Gosub Podaj_date
       Tekst = " " + Dzien_str + "/" + Miesiac_str
       Call Laduj_bufor
       C = 102
       Call Zapal_tablice

       Decr Op

    Loop Until Op = 0


'_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _



    Tekst = "     (3)Rok "
    Call Laduj_bufor
    Call Wedujacy_napis

    Op = 80

    Do
       If Pind.2 = 0 Then
          Waitms 40
          If Pind.2 = 0 Then
             Incr Rok

             If Rok = 255 Then Rok = 0
             Op = 80
          End If
       End If


       If Pind.3 = 0 Then
          Waitms 40
          If Pind.3 = 0 Then
             Decr Rok
             If Rok = 255 Then Rok = 0
             Op = 80
          End If
       End If

       Tekst = "  [" + Str(rok) + "] "
       Call Laduj_bufor
       C = 102
       Call Zapal_tablice

       Decr Op

    Loop Until Op = 0


'_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _

    Tekst = "    (4)Ustaw ciśnienie "
    Call Laduj_bufor
    Call Wedujacy_napis

    Op = 80

    Do
       If Pind.3 = 0 Then
          Waitms 30
          If Pind.3 = 0 Then
            Cisnienie_trig = Cisnienie_trig + 0.1

          End If
          Op = 80
       End If


       If Pind.2 = 0 Then
          Waitms 30
          If Pind.2 = 0 Then
             Cisnienie_trig = Cisnienie_trig - 0.1

          End If
          Op = 80
       End If

       Gosub Cisnienie
       Tekst = Cisnienie_str
       Call Laduj_bufor
       C = 100
       Call Zapal_tablice
       Decr Op
    Loop Until Op = 0

'_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _

    Tekst = "    (5)Predkość "
    Call Laduj_bufor
    Call Wedujacy_napis

    Op = 80

    Do

       Tekst = " [" + Str(predkosc) + "]"
       Call Laduj_bufor
       C = 102
       Call Zapal_tablice

       If Pind.2 = 0 Then
          Waitms 20
          If Pind.2 = 0 Then
             Incr Predkosc
             Op = 80
          End If
       End If


       If Pind.3 = 0 Then
          Waitms 30
          If Pind.3 = 0 Then
             Decr Predkosc
             Op = 80
          End If
       End If
       Gosub Cisnienie
       Decr Op
    Loop Until Op = 0


Return

'WEDRUJACY NAPIS________________________________________________________________

Sub Wedujacy_napis()

    For Pozycja = 0 To Indexbufor
        C = 102 + Pozycja                                   'prędkość przesuwu
        Call Zapal_tablice
    Next Pozycja

    $asm
              push    r16                                   ' najpierw zabezpieczymy rejestry na stosi
              in      r16, SREG
              push    r16
              push    r17
              push    r18
              push    r19
              push    r20
              push    r21
              push    r22
              push    r26
              push    r27
              push    r28
              push    r29
              push    r30
              push    r31

              lds     ZL ,&H0292                            'pobierz ile jest znaków w buforze, liczba kolumn C
              lds     ZH ,&H0293

              lds     YL, &H60                              ' załaduj adres startu bufora czyli 1 jego znak(kolumna)
              lds     YH, &H00                              ' 2 bajty

              lds     r20, {predkosc}                       'załaduj prędkość z  pamieci sram
Petlaopoznw:
              SBI     PORTc,5                               'reset układu do 1 kolumny

              sbi     Portc,4
              cbi     portc,4
              sbi     Portc,3
              cbi     portc,3

              cbi     Portc,5


              ldi     r19, 33                               ' załaduj do licznika 32+1 prezbiegów
Zapalkolumnyw:                                              ' zapal kolumny po kolei

              ldi     r17, $01                              ' załaduj maskę dla portu
              ldi     r18 , 9                               ' załaduj 8+1 wierszy do wskażnika
              ld      r21, Y+                               ' pobierz dane z adresu bufora, kolejny znak

              cpi     r21 , 0                               ' sprawdź czy w buforze jest pusta kolumna
              breq    koniecprzes                           ' jeśli tak to wyskakuj z procedury



Jednakolumaw:

              mov     r16, r21                              ' załaduj bajt kolumny do rejestru roboczego
              and r16 , r17                                 ' załaduj maskę na bajt z bufora
              Out Porta , R16                               ' wyrzuć bajt do portu i zapal 1 diode
              lsl     R17                                   ' przesun maskę portu o 1 bit w lewo                                                     '



              ldi     r16, 50                               ' opóżnienie dla zapalonej diody

             Opoznieniew:                                   ' opoznienie zapalonej diody jakies ?? us
              dec     r16
              brne    OPOZNIENIEw

              dec     r18                                   ' po 8 skokach licznika w dół i zmiana kolumny
              brne    JEDNAKOLUMAw

              sbi     Portc,4
              cbi     portc,4
              sbi     Portc,3
              cbi     portc,3

              dec     r19
              brne    ZAPALKOLUMNYw                         ' następna kolumna

              dec     r20
              brne    PETLAOPOZNw
             Koniecprzes:

              pop     r31
              pop     r30
              pop     r29
              pop     r28
              pop     r27
              pop     r26
              pop     r22
              pop     r21
              pop     r20
              pop     r19                                   ' przywróć stan rejestrów
              pop     r18
              pop     r17
              pop     r16
              Out Sreg , R16
              pop     r16
$end Asm

End Sub

'ZAPALENIE TABLICY___________________________________________________________________________________

Sub Zapal_tablice()

' 152 to początek adresu bufora
' asembler______________________________________________
' używane rejestry: y(y29:y28), r16, r17, r18 , r19 , r20

$asm
              push    r16                                   ' najpierw zabezpieczymy rejestry na stosie
              in      r16, SREG
              push    r16
              push    r17
              push    r18
              push    r19
              push    r20
              push    r21
              push    r28
              push    r29


              lds r20, {predkosc}                           'załaduj prędkość max ilosc powtórzeń
Petlaopozn:
              SBI PORTc,5                                   'reset układu do 1 kolumny

              sbi Portc,4
              cbi portc,4
              sbi Portc,3
              cbi portc,3

              cbi Portc,5

              lds YL, $0292                                 ' załaduj adres startu bufora
              lds YH, $0293                                 ' 2 bajty adres C
              ldi r19, 33                                   ' załaduj do licznika 32+1 prezbiegów
Zapalkolumny:                                               ' zapal kolumny po kolei

              ldi r17, $01                                  ' załaduj maskę dla portu
              ldi r18 , 9                                   ' załaduj 8+1 wierszy do wskażnika
              ld r21, Y+                                    ' pobierz dane z adresu zapisanego w rej Y  ze zmiennej C

Jednakolumna:
              mov r16, r21                                  ' załaduj bajt kolumny do rejestru roboczego


              and r16 , r17                                 ' załaduj maskę na bajt z bufora
              Out Porta , R16                               ' wyrzuć bajt do portu i zapal 1 diode
              lsl R17                                       ' przesun maskę portu o 1 bit w lewo                                                     '

              ldi r16, 50                                   ' opóżnienie dla zapalonej diody
              Opoznienie:                                   ' opoznienie zapalonej diody jakies ?? us
              dec r16
              brne OPOZNIENIE

              dec r18                                       ' po 8 skokach licznika w dół i zmiana kolumny
              brne JEDNAKOLUMNA

              sbi Portc,4                                   ' następna kolumna
              cbi portc,4
              sbi Portc,3
              cbi portc,3

              dec r19                                       '
              brne ZAPALKOLUMNY

              dec r20
              brne PETLAOPOZN

              pop     r29
              pop     r28
              pop     r21
              pop     r20
              pop     r19                                   ' przywróć stan rejestrów
              pop     r18
              pop     r17
              pop     r16
              Out Sreg , R16
              pop     r16


$end Asm



End Sub

'SPADAJACY NAPIS__________________________________________________________________________

Sub Spadajacy_napis()



End Sub



'ŁADUJ BUFOR WYSWIETLACZA___________________________________________________________________
Sub Laduj_bufor()

Local Templicz As Byte
Local Ilosczn As Byte
Local Testzn As String * 1
Local R As Byte
Local X As Word

   Ilosczn = Len(tekst)
   For Indexbufor = 0 To 500
       Bufor(indexbufor) = 0
   Next Indexbufor

   Indexbufor = 0
   R = 0

   Do
         Testzn = Mid(tekst , R , 1)
         X = Asc(testzn)

         If X = 32 Then                                     'jesli spcja to
             For Templicz = 0 To 4
                 Bufor(indexbufor) = 0
                 Incr Indexbufor
             Next Templicz
         Else


         X = X - 32
         X = X * 6
         For Pozycja = 1 To 6
              Bufor(indexbufor) = Lookup(x , Czcionka2)     'czcionka kapitaliki
              Incr Indexbufor
              Incr X
              If Bufor(indexbufor -1) = 0 Then              'po przerwie następny znak
                     Exit For
              End If
         Next Pozycja
         End If

         Incr R

   Loop Until R > Ilosczn

End Sub


'TEMPERATURA____________________________________________________________________

Sub Ds18()

Local Temptemp As Single
Local Odczyt As Integer

   1wreset
   1wwrite &HCC
   1wwrite &H44
   Waitms 750
   1wreset
   1wwrite &HCC
   1wwrite &HBE
   Odczyt = 1wread(2)

   Temptemp = Odczyt - 16
   Temptemp = Temptemp \ 16
   Temperatura = Fusing(temptemp , "#.#")

   If T_max_s < Temptemp Then T_max_s = Temptemp
   If T_min_s > Temptemp Then T_min_s = Temptemp

   T_max = Fusing(t_max_s , "#.#")
   T_min = Fusing(t_min_s , "#.#")

End Sub

'PODAJ CIŚNIENIE__________________________________________________________________________________

Cisnienie:

   I2cstart
   I2cwbyte &B10010011
   I2crbyte Cisnienie_l , Ack
   I2crbyte Cisnienie_h , Nack
   I2cstop

   Cisnienie_int = Makeint(cisnienie_h , Cisnienie_l)
   Cisnienie_sin = Cisnienie_int / 26.6
   Cisnienie_sin = Cisnienie_sin + Cisnienie_trig
   Cisnienie_str = Fusing(cisnienie_sin , "####.#")

   If Cis_max_s < Cisnienie_sin Then Cis_max_s = Cisnienie_sin
   If Cis_min_s > Cisnienie_sin Then Cis_min_s = Cisnienie_sin

   Cis_max = Fusing(cis_max_s , "#.#")
   Cis_min = Fusing(cis_min_s , "#.#")


  ' liczenie tendencji ciśnienia atmosferycznego

   If Cis_licz > 10 Then

      Cis_licz = 0
      Cis_nowe = Cisnienie_sin

      If Cis_temp1 = 5 Then

           Cis_nowe = Cis_nowe / 5

           If Cis_nowe >= Cis_stare Then
               Cis_str = "$"
           Elseif Cis_nowe = Cis_stare Then
               Cis_str = "-"
           Else
               Cis_str = "%"

           End If


           Cis_temp1 = 0
           Cis_stare = Cis_nowe
           Cis_nowe = 0

      End If

      Incr Cis_temp1

   End If
   Incr Cis_licz





Return


'PODAJ GODZINE__________________________________________________________________________________
Podaj_godzine:

    I2cstart
    I2cwbyte &HA0                                           'write addres of PCF8583
    I2cwbyte 3                                              'select second register
    I2cstart                                                'generate repeated start
    I2cwbyte &HA1                                           'write address for reading info
    I2crbyte Minuty , Ack                                   'read minuts
    I2crbyte Godziny , Nack                                 'read hours
    I2cstop                                                 'generate stop


    Minuty = Makedec(minuty) : Minuty_str = Str(minuty)
      If Minuty < 10 Then Minuty_str = "0" + Minuty_str

    Godziny = Makedec(godziny) : Godziny_str = Str(godziny)
      If Godziny < 10 Then Godziny_str = "0" + Godziny_str

Return


'PODAJ DATE__________________________________________________________________________________
Sub Podaj_date

      Local Nr_dnia As Word
      Local Index_tab As Byte
      Local Rok1 As Byte
      Local Temp As Byte

      I2cstart                                              'generate start
      I2cwbyte &HA0                                         'write addres of PCF8583
      I2cwbyte 5                                            'select second register
      I2cstart                                              'generate repeated start
      I2cwbyte &HA1                                         'write address for reading info
      I2crbyte Dzien , Ack                                  'read minuts
      I2crbyte Miesiac , Nack                               'read hours
      I2cstop                                               'generate stop



      Dzien = Dzien And &B00111111
      Dzien = Makedec(dzien) : Dzien_str = Str(dzien)
      If Dzien < 10 Then Dzien_str = "0" + Dzien_str

      Miesiac = Miesiac And &B00011111
      Miesiac = Makedec(miesiac) : Miesiac_str = Str(miesiac)
      If Miesiac < 10 Then Miesiac_str = "0" + Miesiac_str

      If Miesiac = 12 Then Zmiana_roku = 1

      If Miesiac = 1 And Dzien = 1 Then

            If Zmiana_roku = 1 Then
                  Incr Rok
                  Zmiana_roku = 0
            End If

      End If


      'nr dnia julianskiego dla 01.01.2009 = 2454833

      Rok1 = Rok - 9
      Dzien_jul = 2454468

      For Temp = 0 To Rok1
           Dzien_jul = Dzien_jul + 365
      Next Temp

      Nr_dnia = Dayofyear(dzien)
      Dzien_jul = Dzien_jul + Nr_dnia

      'liczenie fazy ksiezyca
       Dzien_jul = Dzien_jul / 29.5305902778
       Dzien_jul = Dzien_jul - 0.3033
       Tekst = Format(dzien_jul , "#.##")
       Tekst = Mid(tekst , 7 , 2)
       Faza_ksiezyca = Val(tekst)


      Nr_dnia = Dayofyear(dzien)
      Decr Nr_dnia

      Nr_dnia = Nr_dnia * 6

      For Index_tab = 1 To 6
            Tablicaczasow(index_tab) = Lookup(nr_dnia , Czasy)
            Incr Nr_dnia
      Next Index_tab

      Incr Tablicaczasow(1)
      Incr Tablicaczasow(3)

End Sub



'CZCIONKA________________________________________________________________________

$include "czcionka2.bas"
$include "czasy.bas"