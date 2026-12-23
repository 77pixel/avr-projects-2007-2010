'$sim

$regfile = "m32def.dat"
'ZMIENNE GLOBALNE________________________________________________________________________

Dim Rob As Byte , Kropka As Bit , Krop1 As Bit , Efekt As Byte
Dim C As Word At 1405
Dim Ustawczasfl As Bit

Dim Predkosc As Byte At 111
Dim Negatyw As Byte , Czasitemp As Byte , Czcionka As Byte
Dim Indexbufor As Word
Dim Pozycja As Word

Dim Temper As String * 5 , Godzina As String * 5
Dim Teksttyg As String * 12 , Tekstmies As String * 11

Dim Bufor(500) As Byte
Dim Tekst As String * 95

Dim Ustaw_czas_fl As Byte

'KONFIGURACJA___________________________________________________________________
Config Porta = Output
Config Portb = Output
Config Portc = Input
Portc = 255
Config Portd.2 = Input
Set Portd.2
Config Portd.3 = Input
Set Portd.3


'Config Int0 = Falling
Config Clock = Soft
Config 1wire = Portd.5
Config Date = Dmy , Separator = /

On Int0 Przerwanie_0 , Nosave
On Int1 Przerwanie_1 , Nosave


'PROCEDURY______________________________________________________________________
Declare Sub Wedujacynapis()
Declare Sub Ladujbufor()
Declare Sub Zapaltablice()
Declare Sub Wyswietlanie(byval Jaki As Byte)
Declare Sub Ds18()
Declare Sub Ustaw_czas()

Date$ = "29.10.08"
Time$ = "22:45:30"

Enable Interrupts
'Enable Int0

'PETLA GŁOWNA___________________________________________________________________

Predkosc = 100
Dim I As Word

Czcionka = 1
Do
    Call Ds18

    Tekst = "Temp: " + Temper + "'C"
    Call Ladujbufor
    Call Wedujacynapis

    Gosub Podajgodzine
    Tekst = " " + Godzina
    Call Ladujbufor
    For I = 1 To 200
         C = 153
         Call Zapaltablice
    Next I

    If Ustawczasfl = 1 Then Call Ustaw_czas

Loop
End

'OBSLUGA PRZERWANIA_____________________________________________________________

Przerwanie_0:

$asm
       push    r24
       in      r24, sreg
       push    r24

       LDi     R24,0x0001
       STS     0x0001,R24

       pop     r24
       Out Sreg , R24
       pop     r24

$end Asm

Return


Przerwanie_1:

$asm
       push    r24
       in      r24, sreg
       push    r24

       LDi     R24,0x0001
       STS     0x0001,R24

       pop     r24
       Out Sreg , R24
       pop     r24

$end Asm

Return


'WEDRUJACY NAPIS________________________________________________________________

Sub Wedujacynapis()

   For Pozycja = 0 To Indexbufor
        C = 152 + Pozycja                                   'prędkość przesuwu
        Call Zapaltablice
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

              lds     ZL ,$68                               'pobierz ile jest znaków w buforze, liczba kolumn
              lds     ZH ,$69

              lds     YL, $95                               ' załaduj adres startu bufora czyli 1 jego znak(kolumna)
              lds     YH, $00                               ' 2 bajty

              lds     r20, 111                              'załaduj prędkość z bajtu 111 pamieci sram
Petlaopoznw:
              SBI     PORTA,7                               'reset układu do 1 kolumny

              sbi     Porta,5
              cbi     porta,5
              sbi     Porta,6
              cbi     porta,6

              cbi     Porta,7


              ldi     r19, 33                               ' załaduj do licznika 129 prezbiegów
Zapalkolumnyw:                                              ' zapal kolumny po kolei

              ldi     r17, $01                              ' załaduj maskę dla portu
              ldi     r18 , 9                               ' załaduj 9 wierszy do wskażnika
              ld      r21, Y+                               ' pobierz dane z adresu bufora, kolejny znak

              cpi     r21 , 0                               ' sprawdź czy w buforze jest pusta kolumna
              breq koniecprzes                              ' jeśli tak to wyskakuj z procedury

Jednakolumaw:
              mov     r16, r21                              ' załaduj bajt kolumny do rejestru roboczego
              and r16 , r17                                 ' załaduj maskę na bajt z bufora
              Out Portb , R16                               ' wyrzuć bajt do portu i zapal 1 diode
              lsl     R17                                   ' przesun maskę portu o 1 bit w lewo                                                     '

              ldi     r16, 10                               ' opóżnienie dla zapalonej diody
              Opoznieniew:                                  ' opoznienie zapalonej diody jakies ?? us
              dec r16
              brne OPOZNIENIEw

              dec r18                                       ' po 8 skokach licznika w dół i zmiana kolumny
              brne JEDNAKOLUMAw

              sbi Porta,5                                   ' następna kolumna
              cbi porta,5
              sbi Porta,6
              cbi porta,6
                                   '
              dec r19
              brne ZAPALKOLUMNYw

              dec r20
              brne PETLAOPOZNw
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

'ZAPALENIE TABLICY______________________________________________________________

Sub Zapaltablice()

' 152 to początek adresu bufora
' asembler______________________________________________
' używane rejestry: y(y29:y28), r16, r17, r18 , r19 , r20

$asm
              push    r16                                   ' najpierw zabezpieczymy rejestry na stosi
              in      r16, SREG
              push    r16
              push    r17
              push    r18
              push    r19
              push    r20
              push    r21
              push    r28
              push    r29


              lds r20, 111                                  'załaduj prędkość z bajtu 111 pamieci sram
Petlaopozn:
              SBI PORTA,7                                   'reset układu do 1 kolumny

              sbi Porta,5
              cbi porta,5
              sbi Porta,6
              cbi porta,6

              cbi Porta,7

              lds YL, $057D                                 ' załaduj adres startu bufora
              lds YH, $057E                                 ' 2 bajty adres C
              ldi r19, 33                                   ' załaduj do licznika 33 prezbiegów
Zapalkolumny:                                               ' zapal kolumny po kolei

              ldi r17, $01                                  ' załaduj maskę dla portu
              ldi r18 , 9                                   ' załaduj 9 wierszy do wskażnika
              ld r21, Y+                                    ' pobierz dane z adresu zapisanego w rej Y  ze zmiennej C

Jednakolumna:
              mov r16, r21                                  ' załaduj bajt kolumny do rejestru roboczego
              and r16 , r17                                 ' załaduj maskę na bajt z bufora
              Out Portb , R16                               ' wyrzuć bajt do portu i zapal 1 diode
              lsl R17                                       ' przesun maskę portu o 1 bit w lewo                                                     '

              ldi r16, 10                                   ' opóżnienie dla zapalonej diody
              Opoznienie:                                   ' opoznienie zapalonej diody jakies ?? us
              dec r16
              brne OPOZNIENIE

              dec r18                                       ' po 8 skokach licznika w dół i zmiana kolumny
              brne JEDNAKOLUMNA

              sbi Porta,5                                   ' następna kolumna
              cbi porta,5
              sbi Porta,6
              cbi porta,6
                                   '
              dec r19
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


'+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
Sub Ladujbufor()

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

               If Czcionka = 0 Then
                    Bufor(indexbufor) = Lookup(x , Czcionka1)       'czcionka 1
                 Elseif Czcionka = 1 Then
                    Bufor(indexbufor) = Lookup(x , Czcionka2)       'czcionka kapitaliki
               End If


               Incr Indexbufor
               Incr X

               If Bufor(indexbufor -1) = 0 Then             'po przerwie następny znak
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
   'Temptemp = Temptemp * 10
   Temptemp = Temptemp \ 16
   Temper = Fusing(temptemp , "#.#")

End Sub

Podajgodzine:

  Godzina = Str(_hour)
  If _hour < 10 Then Godzina = "0" + Godzina
  Godzina = Godzina + ":"
  If _min < 10 Then Godzina = Godzina + "0"
  Godzina = Godzina + Str(_min)

Return

Sub Ustaw_czas()



End Sub

'CZCIONKA________________________________________________________________________

$include "czcionka1.bas"
$include "czcionka2.bas"