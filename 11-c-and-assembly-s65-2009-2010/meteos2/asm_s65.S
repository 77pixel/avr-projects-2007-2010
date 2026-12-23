
#include <avr/io.h> 
#include <font8.inc>
#include <font16.inc>
#define __SFR_OFFSET 0x00


.extern lcd_kolor	
.extern xpoz
.extern ypoz
.extern xpoz1
.extern ypoz1
.extern kolor_zn
.extern kolor_tlo
.extern czcionka
.extern lcd_tekst
.extern adres

;-------------------------------------------------------------------------------

.global Init_s65
;.section .data 
Init_s65:
.dc.b 0xFD, 0xFD, 0xFD, 0xFD 
.dc.b 0xEF, 0x00 
.dc.b 0xEE, 0x04, 0x1B, 0x04 
.dc.b 0xFE, 0xFE, 0xFE, 0xFE 
.dc.b 0xEF, 0x90, 0x4A, 0x04, 0x7F, 0x3F, 0xEE, 0x04, 0x43, 0x06 
.dc.b 0xEF, 0x90, 0x09, 0x83, 0x08, 0x00, 0x0B, 0xAF, 0x0A, 0x00, 0x05, 0x00, 0x06, 0x00, 0x07, 0x00
.dc.b 0xEF, 0x00 
.dc.b 0xEE, 0x0C
.dc.b 0xEF, 0x90, 0x00, 0x80
.dc.b 0xEF, 0xB0, 0x49, 0x02 
.dc.b 0xEF, 0x00
.dc.b 0x7F, 0x01, 0xE1, 0x81 
.dc.b 0xE2, 0x02
.dc.b 0xE2, 0x76
.dc.b 0xE1, 0x83
.dc.b 0x80, 0x01
.dc.b 0xEF, 0x90, 0x00, 0x00


; INIT ******************************************************************

.global Lcd_init
Lcd_init:
	
	ldi r16, 0x5c 				;ustaw spi
	out SPCR, r16
	ldi r16 , 0x01
	out SPSR, r16
	ldi r16, 0xFF
	out DDRB, r16
	
	;Clk Alias Portb.7
    ;Dat Alias Portb.5
    ;Rs Alias Portb.3
    ;Rst Alias Portb.2
    ;Cs Alias Portb.4
	
    sbi      PORTB,PB2          ; Przygotuj Rst
    
	ldi      r16, 50			;opóźnienie ok 5 ms
	rcall  delay_asm
	
	cbi      PORTB, PB2         ; rst ustaw 0
    sbi      PORTB, PB4			; cs ustaw 1
	sbi      PORTB, PB7 		; clk ustaw 1
    sbi      PORTB, PB5			; dat ustaw 1
    sbi      PORTB, PB3			; rs ustaw 1
	
	ldi      r16, 15 			; opóżnienie ok 1 ms
	rcall  delay_asm
	
	sbi      PORTB, PB2         ; reset ustaw 1
	ldi      r16, 55 			;opóźnienie ok 5 ms
	rcall  delay_asm
	
    ldi      r30, lo8(Init_s65)
    ldi      r31, hi8(Init_s65)    
	ldi      r20, 12            ; wskaźnik ilości bajtów
    rcall  Wyslij_init        ; wyślij paczkę
	
	ldi      r16 , 70 			;opóźnienie ok 7 ms
	rcall  delay_asm

    ldi      r20 , 23           ;teraz kolej na 23 kolejne bajty init
    rcall  Wyslij_init        ;wyślij paczkę

    ldi      r27 , 0xEF         ;A1 = 0xEF90
    LDI      r26 , 0x90         ; ?????????
    rcall  Wyslij_spi

    ldi      r27 , 0x05         ;A1 = 0x0500
    LDI      r26 , 0x00         ; orientacja: 00-horyzontalna, 04-w pionie
    rcall  Wyslij_spi

ret
;----------------------------------------------------------------------------------
delay_asm:

	ldi r17, 255
	delay_l:
		del2:
		dec r17
		brne del2
	    dec r16
	brne delay_l
ret

;----------------------------------------------------------------------------------

.global Wyslij_init

Wyslij_init:
    Kolejny_bajt:

    lpm     r27 , Z+            ;załaduj do r26 młodszy bajt z pamieci programu
    lpm     r26 , Z+            ;załaduj do r27 starszy bajt z pamieci programu

    rcall Wyslij_spi

    dec     r20                 ;odliczaj liczbę danych z rejestru r20
	brne    Kolejny_bajt
ret
;------------------------------------------------------------------------
Wyslij_spi:

    cbi      PORTB, PB4			;cs ustaw 0
    out      SPDR, r27          ;wyslij starszy bajt do spi

    Czekaj_nad_h:
    sbis     SPSR, SPIF
    rjmp     Czekaj_nad_h       ;czekaj aż wyśle

    out      SPDR, r26          ;wyslij młodszy bajt do spi

    Czekaj_nad_l:
    sbis     SPSR, SPIF
    rjmp     Czekaj_nad_l       ;czekaj aż wyśle
    sbi      PORTB, PB4			;cs ustaw 1

ret

;-----------------------------------------------------------------------
.global Lcd_cls
Lcd_cls:
    sbi      PORTB, PB3			;rs ustaw 1

    ldi      r27, 0x06          ;A1 = &H0600
    Ldi      r26, 0x00
    rcall  Wyslij_spi

    ldi      r27, 0x07          ;A1 = &H0700
    ldi      r26, 0x00
    rcall  Wyslij_spi
    
	cbi      PORTB, PB3			;rs ustaw 0

	ldS r27, (lcd_kolor+1)          ;wczytaj color do rejestrów wysyłającyvh  MSB
	ldS r26, (lcd_kolor)          ;wczytaj color do rejestrów wysyłającyvh  LSB
	
    ldi      r24,0xc0           ;ustaw 23232 do rejestrów licznika LSB
    ldi      r25,0x5a           ;ustaw 23232 do rejestrów licznika MSB

    Cls_petla:
    rcall  Wyslij_spi         ;wyslij 23232 pixele
    Sbiw     R24 , 0x01         ;odliczaj
    brne     Cls_petla
   
    sbi      PORTB, PB3		    ;rs ustaw 1

ret    

;--------------------------------------------------------------------

.global Lcd_pset
Lcd_pset:
; przed uruchomieniem należy ustalić parametry xpoz i ypoz oraz kolor

    sbi      PORTB, PB3		    ;rs ustaw 1

    ldi      r27, 0x06
    lds      r26, (ypoz)
    rcall  Wyslij_spi          ; ustal pozycje y wyswietlacza


    ldi      r27, 0x07
    lds      r26, (xpoz)
    rcall  Wyslij_spi          ;ustal pozycje x wyswietlacza

    cbi      PORTB, PB3		     ;rs ustaw 0

	ldS r27, (lcd_kolor+1)          ;wczytaj color do rejestrów wysyłającyvh  MSB
	ldS r26, (lcd_kolor)          ;wczytaj color do rejestrów wysyłającyvh  LSB
    rcall  Wyslij_spi           ;zapal punkt

ret

;----------------------------------------------------------------------------------

.global Lcd_text

Lcd_text:

; ustalić xpoz, ypoz, color_zn, color_tlo, czcionka
; używane rejestry r16, r17, r18, r19, r20,r21, r22,  r28:r29, r30:r31
; podprocedura LCD_KOLUMNA używa wspólnych rejestrów
; r16 ogólny
; r17 to bity kolumny do wyswietlenia na raz góra - 8 bit
; r18 to bity kolumny do wyswietlenia na raz dół  - 16 bit
; r19 to xpoz
; r20 licznik wiersza w kolumnie i ypoz w lcd_kolumna
; r21 ogólny 1.szerokość znaku, 2.licznik bit w kolumnie
; r22 wskaźnik wielkości czcionki
; r23 czcionka

	push r16
	in r16 , SREG
	push r16
	push r17
	push r18
	push r19
	push r20
	push r21
	push r22
	push r23
	push r28
	push r29
	push r30
	push r31

    ldi      r28,  lo8(lcd_tekst)                        ; ładuj adres początku tekstu
    ldi      r29,  hi8(lcd_tekst)                        ; -||-
    
	;lds      r28,  (adres)                                ; ładuj adres początku tekstu
    ;lds      r29,  (adres+1)
	
	lds      r19, (xpoz)                                  ; załaduj zawartość pozycji x


Lcd_text_start:
    lds      r23, (czcionka)
    mov      r22, r23

    ld       r16, y+                                      ; wczytaj 1 znak do r16 i zwieksz adres o 1                                     ;
    cpi      r16, 0                                       ; porównaj czy r16 to 0 (koniec tekstu)i jesli tak to flaga Z=1
    breq     Lcd_text_koniec                              ; jesli flaga Z=1 wtedy skok na koniec

    cpi      r22, 16                                      ; porównaj czy font to 16 i jesli tak to flaga Z=1
    breq     Lcd_text_font16                              ; jesli flaga Z=1 wtedy skok do fontu 16X12

   ; cpi      r22, 8                                      ; porównaj czy font to 8 i jesli tak to flaga Z=1
   ; breq     lcd_text_font8:                             ; jesli flaga Z=1 wtedy skok do fontu 8X6


    Lcd_text_font8:
		
        ldi      r22, 0                                    ; jesli zero to za kazdym bajtem kolumny zwieksz x
        cpi      r16, 32                                   ; porównaj czy r16 to 32 (spacja)i jesli tak to flaga Z=1
        breq     Lcd_text_spacja8                          ; jesli flaga Z=1 wtedy skok do spacji
		
        LDI      r30 , lo8(font8)                          ; ladujemy adres czcionki
        LDI      r31 , hi8(font8)                          ; -||-
		
        subi     r16, 32                                   ; odejmij 32 i wyrównaj ASCII od 0
        Ldi      r21, 6                                    ; załaduj szerokość znaku - ilość kolumn
        mul      r16, r21                                  ; mnożenie, *ilość kolumn - szerokość znaku
        add      r30 , r0                                   ; dodajemy zeby odnaleźć poczatek znaku w tablicy
        adc      r31 , r1
		
		
    Lcd_text_kolumny8:
			
		 lpm      r17, Z+                                   ; odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
         rcall  Lcd_kolumna                               ; zapal bity
			
         cpi      r17, 0                                    ; porównaj czy r17 to 0 (pusta kolumna)i jesli tak to flaga Z=1
         brEQ     Lcd_text_start                            ; jesli flaga Z=1 wtedy koniec znaku i skok na początek
         RJMP Lcd_text_kolumny8
			
    Lcd_text_spacja8:                                      ; jak spacja to:
			
		 ldi      r17, 0                                    ; załaduj pustą kolumnę
         rcall  Lcd_kolumna
         rcall  Lcd_kolumna
         rcall  Lcd_kolumna                               ; i wyślij do wyświetlacza 3 razy
         rjmp     Lcd_text_start
			
  Lcd_text_font16:
         ldi      r18, 6
         cpi      r16, 32                                   ; porównaj czy r16 to 32 (spacja)i jesli tak to flaga Z=1
         breq     Lcd_text_spacja16                         ; jesli flaga Z=1 wtedy skok do spacji
			
         LDI      r30 , lo8(font16)                         ; ladujemy adres czcionki
         LDI      r31 , hi8(font16)                         ; -||-			
			
         subi     r16, 32                                   ; odejmij 32 i wyrównaj ASCII od 0
         Ldi      r21, 24                                   ; załaduj szerokość znaku - ilość kolumn x2
         mul      r16, r21                                  ; mnożenie, *ilość kolumn - szerokość znaku
         add      r30 , r0                                  ; dodajemy zeby odnaleźć poczatek znaku w tablicy
         adc      r31 , r1
			
    Lcd_text_kolumny16:
			
         ldi      r22, 16
         lpm      r17, Z+                                   ; odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
         mov      r18, r17                                  ; zapamiętaj 1 czesc kolumny
         rcall  Lcd_kolumna
			
         ldi      r22, 0                                    ; wyzeruj liczbe kolumn
         lpm      r17, Z+                                   ; odczytaj pamięć programu i ładuj do r17 bity kolumny z czcionki
         rcall  Lcd_kolumna
			
         add      r18, r17
         cpi      r18, 0                                    ; porównaj czy kolumna jest pusta to koniec znaku
         breq     Lcd_text_start                            ; jesli flaga Z=1 wtedy koniec znaku i skok na początek
         rjmp     Lcd_text_kolumny16	 
			
    Lcd_text_spacja16:                                      ; jak spacja to:
         ldi      r17, 0                                    ; załaduj pustą kolumnę
			
         ldi      r22, 16                                   ; 1 czesc kolumny
         rcall  Lcd_kolumna
         ldi      r22, 0                                    ; wyzeruj liczbe kolumn
         rcall  Lcd_kolumna
			
         dec      r18                                       ; odejmij 1 i....
         brne     Lcd_text_spacja16                        ; porównaj czy już 8 wierszy zrobionych - powrót jak nie
			
         rjmp     Lcd_text_start
  Lcd_text_koniec:

	pop r31
	pop r30
	pop r29
	pop r28
	pop r23
	pop r22
	pop r21
	pop r20
	pop r19
	pop r18
	pop r17
	pop r16
	out SREG, r16
	pop r16

ret
;________________________________________________________________________________________________________________
.global Lcd_kolumna

Lcd_kolumna:
; opis w lcd_text
        
		ldi      r21 , 8                                    ; liczba przejsc 8
        lds      r20, (ypoz)                                ; załaduj ypoz z SRAM do rej roboczego
        push     r17
		
        Lcd_kolumna_bit:                                    ; poczatek kolumny znaku
            sbrc     r17 , 0                                ; jesli bit nr 0 jest =0 wtedy przeskocz 1 linie
            rjmp     Lcd_kolumna_zapisz_punkt               ; skok dalej do zapisu punktu znaku
			
            lds      r16, (kolor_tlo+1)                     ; odczytaj kolor tła starszy bajt
            sts      (lcd_kolor+1), r16                     ; zapisz do wyswietlenia
            lds      r16, (kolor_tlo)                       ; odczytaj kolor tła młodszy bajt
            sts      (lcd_kolor), r16                       ; zapisz do wyswietlenia
				
            rjmp     Lcd_kolumna_bit_koniec                 ; omin już nie potrzebne funkcje
			
        Lcd_kolumna_zapisz_punkt:
			
            lds      r16, (kolor_zn+1)                      ; odczytaj kolor tła starszy bajt
            sts      (lcd_kolor+1), r16                     ; zapisz do wyswietlenia
            lds      r16, (kolor_zn)                        ; odczytaj kolor tła młodszy bajt
            sts      (lcd_kolor), r16                       ; zapisz do wyswietlenia
			
        Lcd_kolumna_bit_koniec:
			
            sts      (ypoz), r20                              ; zapisz ypoz w SRAM do wyświetlenia
            rcall  Lcd_pset                               ; zapal punkt
			
            dec      r20                                    ; zmniejsz kolejny wiersz czyli ypoz-1
            ror      r17                                    ; przesun bity do nastepnego odczytu
            dec      r21                                    ; odejmij 1 i....
			
         brne Lcd_kolumna_bit                               ; porównaj czy już 8 wierszy zrobionych - powrót jak nie
			
         cpi      r22, 0                                    ; sprawdź czy liczba kolumn=0
         brne     Lcd_kolumna_zapisz_x                      ; jeśli nie to zapis poz X bez inc - zostaje ta kolumna
			
         inc      r19                                       ; zwiększ nr kolumny
         add      r20, r23                                  ; ustal pozycje y

    Lcd_kolumna_zapisz_x:
    sts      (xpoz), r19                               ; zapisz do SRAM
    sts      (ypoz), r20                               ; zapisz do SRAM
    pop      r17
ret



.global Lcd_box
Lcd_box:

 ; przed uruchomieniem należy ustalić parametry xpoz i ypoz  , xpoz1 i ypoz1  oraz kolor
 
   	push r24
	in r24 , SREG
	push r24
	push r25
	push r26
	push r27

    sbi      PORTB, PB3		              ;rs ustaw 1

    ldi      r27, 0x08
    lds      r26, (xpoz)                  ; bliższy punkt na osi X
    rcall  Wyslij_spi

    ldi      r27, 0x09
    lds      r26, (xpoz1)                 ; dalszy punkt na osi X
    rcall  Wyslij_spi

    ldi      r27, 0x0A
    lds      r26, (ypoz)                  ; bliższy punkt na osi Y
    rcall  Wyslij_spi

    ldi      r27, 0x0B
    lds      r26, (ypoz1)                 ; dalszy punkt na osi Y
    rcall  Wyslij_spi



    lds      r26, (xpoz1)
    lds      r27, (xpoz)
    sub     r26, r27                      ; roznica pomiedzy xpoz1 i xpoz - szerokość boxa
    inc      r26                          ; musi byc

    lds      r24, (ypoz1)
    lds      r25, (ypoz)
    sub     r24, r25                      ; roznica pomiedzy ypoz1 i ypoz - wysokość boxa

    mul      r26, r24                     ; mnożenie, pole powierzchni czyli liczba pixeli do wysłania
    mov      r24, r0                      ; odczyt wyniku
    mov      r25, r1

    lds      r27, (lcd_kolor+1)           ; ładujemy kolor
    lds      r26, (lcd_kolor)

    cbi      PORTB, PB3		   			  ; rs ustaw 0


    Box_petla:
       rcall  Wyslij_spi                ; wyslij ilosc pixeli w boxie
       Sbiw     R24 , 0x01                ; odliczaj -1 az do zera
    brne     Box_petla

	pop r27
	pop r26
	pop r25
	pop r24
	out SREG, r24
	pop r24

ret
;*****************************************************************************************
