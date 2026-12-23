$regfile = "M32def.dat"
$crystal = 8000000

'-----------------------------------------------------

Dim Xpoz As Byte
Dim Ypoz As Byte
Dim Xpoz1 As Byte
Dim Ypoz1 As Byte

Dim Text As String * 30 At &H64
Dim Czcionka As Byte

Dim Color As Word , Color_lsb As Byte At Color Overlay , Color_msb As Byte At Color + 1 Overlay
Dim Color_zn As Word , Color_zn_lsb As Byte At Color_zn Overlay , Color_zn_msb As Byte At Color_zn + 1 Overlay
Dim Color_tlo As Word , Color_tlo_lsb As Byte At Color_tlo Overlay , Color_tlo_msb As Byte At Color_tlo + 1 Overlay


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



Config Porta.0 = Input
Config Porta.1 = Input
Config Portb.1 = Input

Set Porta.0
Set Porta.1
Set Portb.1



Clk Alias Portb.7
Dat Alias Portb.5
Rs Alias Portb.3
Rst Alias Portb.2
Cs Alias Portb.4


'-----------------------------------------------------
Rf_sck Alias Portd.0
Rf_sdo Alias Pind.4

Rf_sdi Alias Portd.1
Rf_nsel Alias Portd.7
Rf_nirq Alias Pind.3


'-----------------------------------------------------
Portd = &B11110000
Ddrb = &B11111100

Config Portd = &B11100011
'Config Int1 = Falling
'On Int1 Odczyt
Config Timer1 = Pwm , Prescale = 1 , Pwm = 8 , Compare A Pwm = Clear Down , Compare B Pwm = Disconnect
Config Spi = Hard , Interrupt = Off , Data Order = Msb , Master = Yes , Polarity = High , Phase = 1 , Clockrate = 16 , Noss = 1
Spiinit : Set Spsr.spi2x

 Pwm1a = 255


Const Niebieski = &B0000000000011111
Const Zolty = &B1111111111100000
Const Czerwony = &B1111100000000000
Const Zielony = &B0000011111100000
Const Czarny = &B0000000000000000
Const Bialy = &B1111111111111111
Const Jasnozielony = &B1001111111110011
Const Ciemnozielony = &B0000001101100000
Const Ciemnoczerwony = &B1001100000000000
Const Ciemnoniebieski = &B0000000000010011
Const Jasnoniebieski = &B1101111011011111
Const Pomarancz = &B1111110011000110


 rCall Lcd_init
 rcall lcd_cls
 Color_zn = Bialy
 Color_tlo = Czarny
 Enable Interrupts
' Enable Int1


Wait 1
Gosub Rf12_init
Wait 1
Gosub Rf12_init

      Text = "Init Ok..."
      Xpoz = 5 : Ypoz = 130 : Czcionka = 16
      RCALL LCD_TEXT

Do


  Gosub Rfm12_rx
  'If Rfm12_byte_rx = 1 Then

  '           Gosub Rfm12_rx
  '           Bufor(2) = Rfm12_byte_rx
  '           Gosub Rfm12_rx
  '           Bufor(3) = Rfm12_byte_rx
  '           Temptemp = Temp_integer - 16
  '           Temptemp = Temptemp \ 16
  '           Temperatura = Fusing(temptemp , "#.#")



  'Else
  '           For A = 1 To 7
  '           Bufor(a) = 0
  '       Next A


   'End If

      Text = Str(rfm12_byte_rx )
      Xpoz = 5 : Ypoz = 80 : Czcionka = 16
      RCALL LCD_TEXT


      Loop

      End


Odczyt:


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
        Waitus 5
    Next I

    Rf_sck = 0
    Rf_nsel = 1
Return



' WYSLIJ 2 BAJTY DO WYSWIETLACZA ********************************************************

Wyslij_spi:

      Cs = 0
      !out    spdr, r27                                     'wyslij starszy bajt do spi

      Czekaj_nadawanie_h:
      sbis    spsr, spif
      rjmp    Czekaj_nadawanie_h                            'czekaj aż wyśle

      !out    spdr, r26                                     'wyslij młodszy bajt do spi

      Czekaj_nadawanie_l:
      sbis    spsr, spif
      rjmp    Czekaj_nadawanie_l                            'czekaj aż wyśle
      Cs = 1
ret

'CLS *************************************************************************************

Lcd_cls:

      Rs = 1

      ldi      r27, &H06                                    'A1 = &H0600
      LDI      r26, &H00
      rcall    Wyslij_spi

      ldi      r27, &H07                                    'A1 = &H0700
      LDI      r26, &H00
      rcall    Wyslij_spi

      Rs = 0

      lds      r27, {color_msb}                             ' wczytaj color do rejestrów wysyłającyvh  MSB
      lds      r26, {color_lsb}                             ' wczytaj color do rejestrów wysyłającyvh  LSB

      ldi      r24,&hc0                                     ' ustaw 23232 do rejestrów licznika LSB
      ldi      r25,&h5a                                     ' ustaw 23232 do rejestrów licznika MSB

      Cls_petla:
      rcall    Wyslij_spi                                   ' wyslij 23232 pixele
      Sbiw     R24 , &h01                                   'odliczaj
      brne     Cls_petla

      Rs = 1
ret

'ZAPAL PIXEL ************************************************************************

Lcd_pset:
' przed uruchomieniem należy ustalić parametry xpoz i ypoz oraz kolor

      Rs = 1

      ldi      r27, &H06
      lds      r26, {ypoz}
      rcall    Wyslij_spi                                   ' ustal pozycje y wyswietlacza


      ldi      r27, &H07
      lds      r26, {xpoz}
      rcall    Wyslij_spi                                   ' ustal pozycje x wyswietlacza

      Rs = 0

      lds      r27, {color_msb}                             ' zaladuj kolor
      lds      r26, {color_lsb}
      rcall    Wyslij_spi                                   ' zapal punkt

ret

' BOX *******************************************************************************

Lcd_box:

 ' przed uruchomieniem należy ustalić parametry xpoz i ypoz  , xpoz1 i ypoz1  oraz kolor

      Rs = 1

      ldi      r27, &H08
      lds      r26, {xpoz}                                  ' bliższy punkt na osi X
      rcall    Wyslij_spi

      ldi      r27, &H09
      lds      r26, {xpoz1}                                 ' dalszy punkt na osi X
      rcall    Wyslij_spi

      ldi      r27, &H0A
      lds      r26, {ypoz}                                  ' bliższy punkt na osi Y
      rcall    Wyslij_spi

      ldi      r27, &H0B
      lds      r26, {ypoz1}                                 ' dalszy punkt na osi Y
      rcall    Wyslij_spi



      lds      r26, {xpoz1}
      lds      r27, {xpoz}
      !sub     r26, r27                                     ' roznica pomiedzy xpoz1 i xpoz - szerokość boxa
      inc      r26                                          ' musi byc

      lds      r24, {ypoz1}
      lds      r25, {ypoz}
      !sub     r24, r25                                     ' roznica pomiedzy ypoz1 i ypoz - wysokość boxa

      mul      r26, r24                                     ' mnożenie, pole powierzchni czyli liczba pixeli do wysłania

      mov      r24, r0                                      ' odczyt wyniku
      mov      r25, r1

      lds      r27, {color_msb}                             ' ładujemy kolor
      lds      r26, {color_lsb}

      Rs = 0


      Box_petla:
        rcall    Wyslij_spi                                 ' wyslij ilosc pixeli w boxie
        Sbiw     R24 , &h01                                 ' odliczaj -1 az do zera
      brne     box_petla

ret

'**********************************************************************************
Lcd_bmp:
' ustalić xpoz, ypoz. Do rejestru Z wpisać adres pocztku bitmapy






ret

'**********************************************************************************

Lcd_text:

' ustalić xpoz, ypoz, color_zn, color_tlo, czcionka
' używane rejestry r16, r17, r18, r19, r20,r21, r22,  r28:r29, r30:r31
' podprocedura LCD_KOLUMNA używa wspólnych rejestrów
' r16 ogólny
' r17 to bity kolumny do wyswietlenia na raz góra - 8 bit
' r18 to bity kolumny do wyswietlenia na raz dół  - 16 bit
' r19 to xpoz
' r20 licznik wiersza w kolumnie i ypoz w lcd_kolumna
' r21 ogólny 1.szerokość znaku, 2.licznik bit w kolumnie
' r22 wskaźnik wielkości czcionki
' r23 czcionka


      ldi      yl,  &h64                                    ' ładuj adres początku tekstu
      ldi      yh,  &h00                                    ' -||-
      lds      r19, {xpoz}                                  ' załaduj zawartość pozycji x


   Lcd_text_start:
      lds      r23, {czcionka}
      mov      r22, r23

      ld       r16, y+                                      ' wczytaj 1 znak do r16 i zwieksz adres o 1                                     '
      cpi      r16, 0                                       ' porównaj czy r16 to 0 (koniec tekstu)i jesli tak to flaga Z=1
      breq     lcd_text_koniec                              ' jesli flaga Z=1 wtedy skok na koniec

      cpi      r22, 16                                      ' porównaj czy font to 16 i jesli tak to flaga Z=1
      breq     lcd_text_font16:                             ' jesli flaga Z=1 wtedy skok do fontu 16X12

     ' cpi      r22, 8                                       ' porównaj czy font to 8 i jesli tak to flaga Z=1
     ' breq     lcd_text_font8:                              ' jesli flaga Z=1 wtedy skok do fontu 8X6


      Lcd_text_font8:

         ldi      r22, 0                                    ' jesli zero to za kazdym bajtem kolumny zwieksz x
         cpi      r16, 32                                   ' porównaj czy r16 to 32 (spacja)i jesli tak to flaga Z=1
         breq     lcd_text_spacja8                          ' jesli flaga Z=1 wtedy skok do spacji

         LDI      zL , Low (font8 * 2)                      ' ladujemy adres czcionki
         LDI      zH , High(font8 * 2)                      ' -||-

         subi     r16, 32                                   ' odejmij 32 i wyrównaj ASCII od 0
         Ldi      r21, 6                                    ' załaduj szerokość znaku - ilość kolumn
         mul      r16, r21                                  ' mnożenie, *ilość kolumn - szerokość znaku
         add      Zl , r0                                   ' dodajemy zeby odnaleźć poczatek znaku w tablicy
         adc      Zh , r1


      Lcd_text_kolumny8:
         lpm      r17, Z+                                   ' odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
         rcall    lcd_kolumna                               ' zapal bity

         cpi      r17, 0                                    ' porównaj czy r17 to 0 (pusta kolumna)i jesli tak to flaga Z=1
         brEQ     lcd_text_START                            ' jesli flaga Z=1 wtedy koniec znaku i skok na początek
         RJMP LCD_TEXT_KOLUMNY8

      Lcd_text_spacja8:                                     ' jak spacja to:
         ldi      r17, 0                                    ' załaduj pustą kolumnę
         rcall    lcd_kolumna
         rcall    lcd_kolumna
         rcall    lcd_kolumna                               ' i wyślij do wyświetlacza 3 razy
         rjmp     lcd_text_start


      Lcd_text_font16:
         ldi      r18, 6
         cpi      r16, 32                                   ' porównaj czy r16 to 32 (spacja)i jesli tak to flaga Z=1
         breq     lcd_text_spacja16                         ' jesli flaga Z=1 wtedy skok do spacji

         LDI      zL , Low (font16 * 2)                     ' ladujemy adres czcionki
         LDI      zH , High(font16 * 2)                     ' -||-

         subi     r16, 32                                   ' odejmij 32 i wyrównaj ASCII od 0
         Ldi      r21, 24                                   ' załaduj szerokość znaku - ilość kolumn
         mul      r16, r21                                  ' mnożenie, *ilość kolumn - szerokość znaku
         add      Zl , r0                                   ' dodajemy zeby odnaleźć poczatek znaku w tablicy
         adc      Zh , r1

      Lcd_text_kolumny16:

         ldi      r22, 16
         lpm      r17, Z+                                   ' odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
         mov      r18, r17                                  ' zapamiętaj 1 czesc kolumny
         rcall    lcd_kolumna

         ldi      r22, 0                                    ' wyzeruj liczbe kolumn
         lpm      r17, Z+                                   ' odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
         rcall    lcd_kolumna

         add      r18, r17
         cpi      r18, 0                                    ' porównaj czy kolumna jest pusta to koniec znaku
         brEQ     lcd_text_START                            ' jesli flaga Z=1 wtedy koniec znaku i skok na początek
         RJMP LCD_TEXT_KOLUMNY16

      Lcd_text_spacja16:                                    ' jak spacja to:


         ldi      r17, 0                                    ' załaduj pustą kolumnę

         ldi      r22, 16                                   ' 1 czesc kolumny
         rcall    lcd_kolumna
         ldi      r22, 0                                    ' wyzeruj liczbe kolumn
         rcall    lcd_kolumna

         dec      r18                                       ' odejmij 1 i....
         brne     Lcd_text_spacja16:                        ' porównaj czy już 8 wierszy zrobionych - powrót jak nie

         rjmp     lcd_text_start


    Lcd_text_koniec:

ret
'________________________________________________________________________________________________________________

Lcd_kolumna:
' opis w lcd_text
        ldi      r21 , 8                                    ' liczba przejsc 8
        lds      r20, {ypoz}                                ' załaduj ypoz z SRAM do rej roboczego
        push     r17

        Lcd_kolumna_bit:                                    ' poczatek kolumny znaku
            sbrc     r17 , 0                                ' jesli bit nr 0 jest =0 wtedy przeskocz 1 linie
            rjmp     Lcd_kolumna_zapisz_punkt               ' skok dalej do zapisu punktu znaku

            lds      r16, {color_tlo_msb}                   ' odczytaj kolor tła starszy bajt
            sts      {color_msb}, r16                       ' zapisz do wyswietlenia
            lds      r16, {color_tlo_lsb}                   ' odczytaj kolor tła młodszy bajt
            sts      {color_lsb}, r16                       ' zapisz do wyswietlenia

            rjmp     Lcd_kolumna_bit_koniec                 ' omin już nie potrzebne funkcje

          Lcd_kolumna_zapisz_punkt:

            lds      r16, {color_zn_msb}                    ' odczytaj kolor tła starszy bajt
            sts      {color_msb}, r16                       ' zapisz do wyswietlenia
            lds      r16, {color_zn_lsb}                    ' odczytaj kolor tła młodszy bajt
            sts      {color_lsb}, r16                       ' zapisz do wyswietlenia

          Lcd_kolumna_bit_koniec:

            sts      {ypoz}, r20                            ' zapisz ypoz w SRAM do wyświetlenia
            rcall    lcd_pset                               ' zapal punkt

            dec      r20                                    ' zmniejsz kolejny wiersz czyli ypoz-1
            ror      r17                                    ' przesun bity do nastepnego odczytu
            dec      r21                                    ' odejmij 1 i....

         brne Lcd_kolumna_bit                               ' porównaj czy już 8 wierszy zrobionych - powrót jak nie

         cpi      r22, 0                                    ' sprawdź czy liczba kolumn=0
         brne     Lcd_kolumna_zapiszx                       ' jeśli nie to zapis poz X bez inc - zostaje ta kolumna

         inc      r19                                       ' zwiększ nr kolumny
         add      r20, r23                                  ' ustal pozycje y

         Lcd_kolumna_zapiszx:
         sts      {xpoz}, r19                               ' zapisz do SRAM
         sts      {ypoz}, r20                               ' zapisz do SRAM
         pop      r17
         ret


' INIT ***********************************************************************************

Lcd_init:

      Rst = 1
      Waitms 5                                              ' Przygotuj Reset
      Rst = 0
      Cs = 1
      Clk = 1
      Dat = 1
      Rs = 1
      Waitms 1
      Rst = 1
      Waitms 5
      Cs = 1
      Waitms 1
      Rs = 1

      LDI     ZL, Low(init1 * 2)                            ' ladujemy adres pierwszych 12 bajtów init
      LDI     ZH , High(init1 * 2)                          ' ladujemy adres pierwszych 12 bajtów init
      ldi     r20, 12                                       ' wskaźnik ilości bajtów
      rcall   Wyslij_init:                                  ' wyślij paczkę

      push    r30
      push    r31
      Waitms 7
      pop     r31
      pop     r30

      ldi     r20, 23                                       ' teraz kolej na 23 kolejne bajty init
      rcall   Wyslij_init:                                  'wyślij paczkę

      ldi      r27, &HEF                                    'A1 = &HEF90
      LDI      r26, &H90                                    ' ?????????
      rcall    Wyslij_spi

      ldi      r27, &H05                                    'A1 = &H0500
      LDI      r26, &H00                                    ' orientacja: 00-horyzontalna, 04-w pionie
      rcall    Wyslij_spi

ret
'*****************************************************************************************

Wyslij_init:

      Kolejny_bajt:

      lpm     r26, z+                                       'załaduj do r26 młodszy bajt z pamieci programu
      lpm     r27, z+                                       'załaduj do r27 starszy bajt z pamieci programu

      rcall   Wyslij_spi

      subi    r20,1                                         'odliczaj liczbę danych z rejestru r20
      sbis    sreg,1

      rjmp    kolejny_bajt

ret
'*****************************************************************************************

Init1:
Data &HFDFD% , &HFDFD%,
Data &HEF00%,
Data &HEE04% , &H1B04%,
Data &HFEFE% , &HFEFE%,
Data &HEF90% , &H4A04% , &H7F3F% , &HEE04% , &H4306%

Data &HEF90% , &H0983% , &H0800% , &H0BAF% , &H0A00% , &H0500% , &H0600% , &H0700%,
Data &HEF00%,
Data &HEE0C%,
Data &HEF90% , &H0080%,
Data &HEFB0% , &H4902%,
Data &HEF00%,
Data &H7F01% , &HE181%,
Data &HE202%,
Data &HE276%,
Data &HE183%,
Data &H8001%,
Data &HEF90% , &H0000

$include "font8.bas"
$include "font16.bas"