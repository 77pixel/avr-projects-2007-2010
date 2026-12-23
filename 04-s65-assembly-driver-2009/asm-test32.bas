'Rejestry r26 i r27 przechowują liczbę 16-bitową do wysyłki do wyświetlacza
'$sim
$crystal = 8000000
Dim Xpoz As Byte
Dim Ypoz As Byte
Dim Xpoz1 As Byte
Dim Ypoz1 As Byte
Dim Znak(8) As Byte At &H64 , Text As String * 22 At &H6C

Dim Color As Word , Color_msb As Byte At Color Overlay , Color_lsb As Byte At Color + 1 Overlay
Dim Color_zn As Word , Color_zn_msb As Byte At Color_zn Overlay , Color_zn_lsb As Byte At Color_zn + 1 Overlay
Dim Color_tlo As Word , Color_tlo_msb As Byte At Color_tlo Overlay , Color_tlo_lsb As Byte At Color_tlo + 1 Overlay


Ddrb = &B11111111                                           'Port C als Output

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

Spiinit : Set Spsr.spi2x

'*****************************************************************************************
 rCall Lcd_init
 rcall lcd_cls



 Color = Bialy

 Xpoz = 30 : Ypoz = 40
 Xpoz1 = 120 : Ypoz1 = 143

Main:

      ldi      r27, &Hef                                    'A1 = &H0600
      LDI      r26, &H90
      rcall    Wyslij_spi

      ldi      r27, &H00                                    'A1 = &H0700
      LDI      r26, &H40
      rcall    Wyslij_spi


      lds      r27, {color_msb}                             ' wczytaj color do rejestrów wysyłającyvh  MSB
      lds      r26, {color_lsb}                             ' wczytaj color do rejestrów wysyłającyvh  LSB
      adiw     r26, 32                                      ' dodaj 32 do koloru
      sts      {color_msb}, r27                             ' zapisz color msb
      sts      {color_lsb}, r26                             ' zapisz color lsb
      rcall lcd_cls


      ldi      r27, &Hef                                    'A1 = &H0600
      LDI      r26, &H90
      rcall    Wyslij_spi

      ldi      r27, &H00                                    'A1 = &H0700
      LDI      r26, &H00

      rcall    Wyslij_spi

       Waitms 50



      'rCall Lcd_init

' Color = Color - 74
 'rcall lcd_box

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
' używane rejestry r16, r17, r18, r19, r20, r21, r28:r29, r30:r31


      ldi      Zl,  &h6C                                    ' ładuj adres początku tekstu
      ldi      Zh,  &h00                                    ' -||-

   Lcd_text_start:

      LDI      YL , Low (czcionka1 * 2)                     ' ladujemy adres czcionki
      LDI      YH , High(czcionka1 * 2)                     ' -||-

      ld       r16, Z+                                      ' wczytaj 1 znak do r16                                     '
      cpi      r16, 0                                       ' porównaj czy r16 to 0 (koniec tekstu)i jesli tak to flaga Z=1
      breq     lcd_text_koniec                              ' jesli flaga Z=1 wtedy skok na koniec

      cpi      r16, 32                                      ' porównaj czy r16 to 32 (spacja)i jesli tak to flaga Z=1
      breq     lcd_text_spacja                              ' jesli flaga Z=1 wtedy skok do spacji

      subi     r16, 32                                      ' odejmij 32 i wyrównaj ASCII od 0
      ldi      r17, 6
      mul      r16, r17                                     ' mnożenie, * 6 szerokość znaku

      add      yl, r0
      adc      yh, r1

      lpm



   rjmp  lcd_text_start



   Lcd_text_spacja:

      ldi   r16, 0
      sts   &h0064 , r16
      rcall lcd_znak
      rcall lcd_znak
      rcall lcd_znak


   Lcd_text_koniec:

ret
'*************************************************************************************

Lcd_znak:

' używane rejestry r16, r17, r18, r19, r20, r21, r30:r31

      lds      r19, {xpoz}                                  ' załaduj zawartość pozycji x

      ldi      Zl, &h64                                     ' ładuj adres początku znaku - 1 bajt
      ldi      Zh, &h00                                     ' -||-
      ldi      r21, 9                                       ' liczba kolumn maksymalna 8+1

  Lcd_znak_linia:

      ldi      r18 , 9                                      ' liczba przejsc 8+1
      lds      r20, {ypoz}                                  ' załaduj zawartość pozycji y
      ld       r17, Z+                                      ' odczytaj zawartość komórki pamięci z kolumna punktów do wyśw.
      cpi      r17, 0                                       ' porównaj czy r17 to 0 (bajt kolumy pusty)i jesli tak to flaga Z=1
      brne     lcd_znak_bit                                 ' jesli flaga Z=1 wtedy idz dalej

      ldi      r17, 0
      ldi      r21, 1

        Lcd_znak_bit:                                       ' poczatek kolumny znaku

            sbrc     r17 , 0                                ' jesli bit nr 0 jest =0 wtedy przeskocz 1 linie
            rjmp lcd_znak_zapisz_punkt                      ' skok dalej do zapisu punktu znaku

            lds      r16, {color_tlo_msb}                   ' odczytaj kolor tła starszy bajt
            sts      {color_msb}, r16                       ' zapisz do wyswietlenia

            lds      r16, {color_tlo_lsb}                   ' odczytaj kolor tła młodszy bajt
            sts      {color_msb}, r16                       ' zapisz do wyswietlenia

            rjmp lcd_znak_bit_koniec                        ' omin już nie potrzebne funkcje

            Lcd_znak_zapisz_punkt:

            lds      r16, {color_zn_msb}                    ' odczytaj kolor tła starszy bajt
            sts      {color_msb}, r16                       ' zapisz do wyswietlenia

            lds      r16, {color_zn_lsb}                    ' odczytaj kolor tła młodszy bajt
            sts      {color_msb}, r16                       ' zapisz do wyswietlenia

            Lcd_znak_bit_koniec:

            sts      {ypoz}, r20
            rcall    lcd_pset

            inc      r20                                    ' zwieksz kolejny wiersz czyli ypoz
            ror      r17                                    'przesun bity do nastepnego odczytu
            dec      r18                                    ' odejmij 1 i....
         brne lcd_znak_bit                                  ' porównaj czy już 8 wierszy zrobionych i powrót jak nie

      inc      r19
      sts      {xpoz}, r19                                  'zapisz do pamięci poz x
      dec      r21                                          ' odejmij 1 i....
  brne lcd_znak_linia                                       ' porównaj czy już 8 kolumn zrobionych i powrót jak nie

ret

'**********************************************************************************

Lcd_off:

      LDI     ZL , Low (power_off * 2)                      ' ladujemy adres 26 słów power off
      LDI     ZH , High(power_off * 2)                      ' ladujemy adres 26 słów power off
      ldi     r20, 26                                       ' wskaźnik ilości 26 słów
      rcall   Wyslij_init:                                  ' wyślij paczkę

ret
 ' Lcd_wrcmd16(0xef90) ; / / Display Off
 ' Lcd_wrcmd16(0x0040);

  'Lcd_wrcmd16(0xef90) ; / / Display On
  'Lcd_wrcmd16(0x0000);


Power_off:                                                  ' zestaw instrukcji wygaszających wyświetlacz

Data &HEF00% , &H7E04% , &HEFB0% , &H5A48%,
Data &HEF00% , &H7F01% , &HEFB0% , &H64FF%,
Data &H6500% , &HEF00% , &H7F01% , &HE262%,
Data &HE202% , &HEFB0% , &HBC02% , &HEF00%,
Data &H7F01% , &HE200% , &H8000% , &HE204%,
Data &HE200% , &HE100% , &HEFB0% , &HBC00%,
Data &HEF00% , &H7F01%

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

$include "czcionka1.bas"