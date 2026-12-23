'Rejestry r26 i r27 przechowują liczbę 16-bitową do wysyłki do wyświetlacza
'$sim

Dim Xpoz As Byte
Dim Ypoz As Byte
Dim Color As Word , Color_lsb As Byte At Color Overlay , Color_msb As Byte At Color + 1 Overlay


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


Config Spi = Hard , Interrupt = On , Data Order = Msb , Master = Yes , Polarity = High , Phase = 1 , Clockrate = 4 , Noss = 1
Set Spsr.spi2x
Spiinit

'*****************************************************************************************

rCall Lcd_init
rcall lcd_cls
Color = Bialy

Starta:
 rcall lcd_cls


      lds      r27, {color_msb}                             ' wczytaj color do rejestrów wysyłającyvh  MSB
      lds      r26, {color_lsb}                             ' wczytaj color do rejestrów wysyłającyvh  LSB
      adiw     r26, 32                                      ' dodaj 32 do koloru
      sts      {color_msb}, r27                             ' zapisz color msb
      sts      {color_lsb}, r26                             ' zapisz color lsb

 Rjmp starta
End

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

      LDI     ZL, Low(init1 * 2)                            'ladujemy adres pierwszych 12 bajtów init
      LDI     ZH , High(init1 * 2)                          'ladujemy adres pierwszych 12 bajtów init
      ldi     r20, 12                                       'wskaźnik ilości bajtów
      rcall   Wyslij_init:                                  'wyślij paczkę

      push    r30
      push    r31
      Waitms 7
      pop     r31
      pop     r30                                           'zaczekaj troche

      ldi     r20, 23                                       ' teraz kolej na 23 kolejne bajty init
      rcall   Wyslij_init:                                  'wyślij paczkę
ret
'*****************************************************************************************

Wyslij_init:

      Kolejny_bajt:

      lpm     r26, z+                                       'załaduj do r26 młodszy bajt z pamieci programu
      lpm     r27, z+                                       'załaduj do r27 starszy bajt z pamieci programu

      rcall   Wyslij_spi

      subi    r20,1                                         'odliczaj liczbę danych
      sbis    sreg,1

      rjmp    kolejny_bajt

ret
'*****************************************************************************************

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

'*****************************************************************************************

Lcd_cls:

      Rs = 1

      ldi      r27, &HEF                                    'A1 = &HEF90
      LDI      r26, &H90
      rcall    Wyslij_spi

      ldi      r27, &H05                                    'A1 = &H0500
      LDI      r26, &H00
      rcall    Wyslij_spi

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

'*****************************************************************************************

Lcd_pset:

      Rs = 1

      ldi      r27, &H06
      lds      r26, {ypoz}
      rcall    Wyslij_spi

      ldi      r27, &H07
      lds      r26, {xpoz}
      rcall    Wyslij_spi

      Rs = 0

      lds      r27, {color_msb}
      lds      r26, {color_lsb}
      rcall    Wyslij_spi

ret



Lcd_off:

      LDI     ZL , Low (power_off * 2)                      'ladujemy adres 52 bajtów power off
      LDI     ZH , High(power_off * 2)                      'ladujemy adres 52 bajtów power off
      ldi     r20, 52                                       'wskaźnik ilości bajtów 52
      rcall   Wyslij_init:                                  'wyślij paczkę

ret


Power_off:                                                  ' zestaw instrukcji wygaszających wyświetlacz

Data &HEF00% , &H7E04% , &HEFB0% , &H5A48%,
Data &HEF00% , &H7F01% , &HEFB0% , &H64FF%,
Data &H6500% , &HEF00% , &H7F01% , &HE262%,
Data &HE202% , &HEFB0% , &HBC02% , &HEF00%,
Data &H7F01% , &HE200% , &H8000% , &HE204%,
Data &HE200% , &HE100% , &HEFB0% , &HBC00%,
Data &HEF00% , &H7F01%

'**********************************************************************************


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


'(
Komendy w C obsługi wyświetlacza

  lcd_wrcmd16(0xEF90); //65k colors
  lcd_wrcmd16(0x0400);
  lcd_wrcmd16(0x0000);

  lcd_wrcmd16(0xEF90);
  lcd_wrcmd16(0x0401); //8 colors
  lcd_wrcmd16(0x0000);

  lcd_wrcmd16(0xEFB0);
  lcd_wrcmd16(0x4903); //negative
  lcd_wrcmd16(0xEF90);
  lcd_wrcmd16(0x0000);

  lcd_wrcmd16(0xEFB0);
  lcd_wrcmd16(0x4902); //positive
  lcd_wrcmd16(0xEF90);
  lcd_wrcmd16(0x0000);

  lcd_wrcmd16(0xEF90); //scroll
  lcd_wrcmd16(0x11XX); //XX - offset

  lcd_wrcmd16(0xEF90); //partial scroll
  lcd_wrcmd16(0x0FSS); //SS-start
  lcd_wrcmd16(0x10WW); //WW-width
  lcd_wrcmd16(0x11XX); //XX - offset

  lcd_wrcmd16(0xEF90); //16 bit
  lcd_wrcmd16(0xE80F);

  lcd_wrcmd16(0xEF90); //8 bit
  lcd_wrcmd16(0xE801);

  lcd_wrcmd16(0xEF90); //display off
  lcd_wrcmd16(0x0040);

  lcd_wrcmd16(0xEF90); //display on
  lcd_wrcmd16(0x0000);

  lcd_wrcmd16(0xEF90); //display off white
  lcd_wrcmd16(0x0080);

')