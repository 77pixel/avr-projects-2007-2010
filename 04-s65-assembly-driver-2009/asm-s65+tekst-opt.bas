'Rejestry r26 i r27 przechowują liczbę 16-bitową do wysyłki do wyświetlacza
'
'
'
' | LCD S65 PINUOTS |
' |_______==========|
'         ||||||||||
'    RS  _||||||||||_  LED-
'   RST  __||||||||__  LED+
'    CS  ___||||||___  3.3V
'   CLK  ____||||____  GND
'   DAT  _____||_____  3.3V
'
'
'$sim
$crystal = 8000000
Dim Xpoz As Byte
Dim Ypoz As Byte
Dim Xpoz1 As Byte
Dim Ypoz1 As Byte
Dim Text As String * 30 At &H64

Dim Color As Word , Color_lsb As Byte At Color Overlay , Color_msb As Byte At Color + 1 Overlay
Dim Color_zn As Word , Color_zn_lsb As Byte At Color_zn Overlay , Color_zn_msb As Byte At Color_zn + 1 Overlay
Dim Color_tlo As Word , Color_tlo_lsb As Byte At Color_tlo Overlay , Color_tlo_msb As Byte At Color_tlo + 1 Overlay

Clk Alias Portb.7
Dat Alias Portb.5
Rs Alias Portb.2
Rst Alias Portb.3
Cs Alias Portb.4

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


Config Spi = Hard , Interrupt = On , Data Order = Msb , Master = Yes , Polarity = High , Phase = 1 , Clockrate = 16 , Noss = 1

'
Spiinit
Set Spsr.spi2x
'*****************************************************************************************
 rCall Lcd_init
 rcall lcd_cls

Color_zn = 0                                                ' szary

Color_tlo = Czarny

Main:
     Do

      If Color_zn > 61000 Then Color_zn = Bialy

      'Text = "abcdefghijklmnopqrstuvwxyz"
      Text = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

      Ypoz = 10
      Xpoz = 10
      RCALL LCD_TEXT

      Text = "TEKST NAPIS TEST  18.90"
      Ypoz = 30
      Xpoz = 10
      RCALL LCD_TEXT



     Color_zn = Color_zn + 1

     Loop Until Color_zn > 61000

     Wait 3

     Color_zn = &HFFFF

     Do

      If Color_zn < 3000 Then Color_zn = 00

      'Text = "abcdefghijklmnopqrstuvwxyz"
      Text = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

      Ypoz = 10
      Xpoz = 10
      RCALL LCD_TEXT

      Text = "TEKST NAPIS TEST  18.90"
      Ypoz = 30
      Xpoz = 10
      RCALL LCD_TEXT



     Color_zn = Color_zn - 1
     '

     Loop Until Color_zn < 3000




      Rjmp main

End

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

Lcd_text:
' ustalić xpoz, ypoz, color_zn, color_tlo
' używane rejestry r16, r17, r18, r19, r20, r28:r29, r30:r31
' r16 ogólny
' r17 to bity kolumny r
' r18 ogólny          r/w
' r19 to xpoz         r
' r20 licznik wiersza w kolumnie i ypoz w lcd_kolumna

      ldi      yl,  &h64                                    ' ładuj adres początku tekstu
      ldi      yh,  &h00                                    ' -||-
      lds      r19, {xpoz}                                  ' załaduj zawartość pozycji x

   Lcd_text_start:
      ld       r16, y+                                      ' wczytaj 1 znak do r16 i zwieksz adres o 1                                     '
      cpi      r16, 0                                       ' porównaj czy r16 to 0 (koniec tekstu)i jesli tak to flaga Z=1
      breq     lcd_text_koniec                              ' jesli flaga Z=1 wtedy skok na koniec

      cpi      r16, 32                                      ' porównaj czy r16 to 32 (spacja)i jesli tak to flaga Z=1
      breq     lcd_text_spacja                              ' jesli flaga Z=1 wtedy skok do spacji

      LDI      zL , Low (czcionka4 * 2)                     ' ladujemy adres czcionki
      LDI      zH , High(czcionka4 * 2)                     ' -||-

      subi     r16, 32                                      ' odejmij 32 i wyrównaj ASCII od 0
      Ldi      r18, 6
      mul      r16, r18                                     ' mnożenie, * 6 szerokość znaku
      add      Zl, r0                                       ' dodajemy zeby odnaleźć poczatek znaku w tablicy
      adc      Zh, r1                                       ' dodajemy zeby odnaleźć poczatek znaku w tablicy

   Lcd_text_kolumny:
      lpm      r17, Z+                                      ' odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
      rcall    lcd_kolumna                                  ' zapal bity

      cpi      r17, 0                                       ' porównaj czy r17 to 0 (pusta kolumna)i jesli tak to flaga Z=1
      brEQ     lcd_text_START                               ' jesli flaga Z=1 wtedy koniec znaku i skok na początek
      RJMP LCD_TEXT_KOLUMNY

   Lcd_text_spacja:                                         ' jak spacja to:
      ldi      r17, 0                                       ' załaduj pustą kolumnę
      rcall    lcd_kolumna
      rcall    lcd_kolumna
      rcall    lcd_kolumna                                  ' i wyślij do wyświetlacza 3 razy
      rjmp     lcd_text_start

   Lcd_text_koniec:

ret
'*************************************************************************************

Lcd_kolumna:
' opis w lcd_text
        ldi      r18 , 8                                    ' liczba przejsc 8
        lds      r20, {ypoz}                                ' załaduj ypoz z SRAM do rej roboczego
        push     r20                                        ' zabezpiecz na stosie wartość początkową do zapisu na końcu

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
            dec      r18                                    ' odejmij 1 i....

         brne Lcd_kolumna_bit                               ' porównaj czy już 8 wierszy zrobionych - powrót jak nie

         inc      r19                                       ' zwiększ nr kolumny  i powrot do textu
         sts      {xpoz}, r19                               ' zapisz do SRAM

         pop      r20                                       ' odczytaj ypoz po zapleniu kolumny, powrót do pocz.
         sts      {ypoz}, r20                               ' zapisz do SRAM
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

'$include "czcionka1.bas"
$include "czcionka2.bas"
'$include "czcionka4.bas"