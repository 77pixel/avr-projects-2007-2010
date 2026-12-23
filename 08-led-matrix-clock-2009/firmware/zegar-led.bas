'$sim

Dim X As Word , R As Byte , Pozycja As Word , Znak As Byte , Impuls As Byte
Dim Negatyw As Bit , Staly As Bit , Ustawczasfl As Bit
Dim C As Word , Koniec As Word
Dim Predkosc As Byte , Rob As Byte
Dim Ilosczn As Byte , Testzn As String * 1
Dim Indexbufor As Word
Dim Temptemp As Single
Dim Odczyt As Integer
Dim Godzina As String * 5
Dim Teksttyg As String * 15 , Tekstmies As String * 15
Dim Bufor(500) As Byte
Dim Tekst As String * 80
Dim T As Word


Config Porta = Output
Config Portb = Output
Config Portc = Input
Portc = 255
Config Portd.2 = Input
Set Portd.2

Config Int0 = Falling
Config Clock = Soft
Config 1wire = Portd.5
Config Date = Dmy , Separator = /
On Int0 Przerwanie0

Declare Sub Wedujacynapis()
Declare Sub Ladujbufor()
Declare Sub Zapaltablice()
Declare Sub Podajdate()


Date$ = "29.10.08"
Time$ = "22:22:30"
Negatyw = 0
Predkosc = 20
Gosub Ds18

'POCZATEK PROGRAMU______________________________________________________________
'Pocz:
Enable Interrupts
Enable Int0
Waitms 200

Do


   Gosub Podajgodzine
   Tekst = " " + Godzina
   Call Ladujbufor
   Staly = 1
   For T = 1 To 10000
   Call Zapaltablice
   Next T


   Staly = 0
   Gosub Ds18
   Tekst = "    Temp: " + Tekst + "`C   "
   Call Ladujbufor
   Call Wedujacynapis

Loop
End                                                         'end program

'OBSLUGA PRZERWANIA_____________________________________________________________

Przerwanie0:
   Ustawczasfl = 1
Return

'USTAWIANIE CZASU_______________________________________________________________

Ustawczas:
Disable Int0
   Ustawczasfl = 0
Waitms 500
Do
         Tekst = Str(_hour) + Str(_min)
         Call Ladujbufor
         Staly = 1

         For Rob = 1 To 50
              Call Zapaltablice
         Next Rob

         If Pinc.1 = 0 Then
              Incr _hour : If _hour > 23 Then _hour = 0
         End If
         If Pinc.2 = 0 Then
              Incr _min : If _min > 59 Then _min = 0
         _sec = 0
         End If
Loop Until Pind.2 = 0

Waitms 500
Do
         Tekst = Str(_day) + Str(_month)

         Call Ladujbufor
         Staly = 1
         For Rob = 1 To 50
              Call Zapaltablice
         Next Rob

         If Pinc.2 = 0 Then
              Incr _day : If _day > 31 Then _day = 1
         End If
        If Pinc.1 = 0 Then
              Incr _month : If _month > 12 Then _month = 1
         _sec = 0
         End If


Loop Until Pind.2 = 0

Enable Interrupts
Enable Int0

Return

'Goto Pocz

'WEDRUJACY NAPIS________________________________________________________________

Sub Wedujacynapis()
   Staly = 0
   For Pozycja = 6 To Koniec
      For R = 0 To Predkosc                                 'prędkość przesuwu
        Call Zapaltablice
      Next R
   Next Pozycja

End Sub

'ZAPALENIE TABLICY______________________________________________________________

Sub Zapaltablice()

    If Staly = 1 Then
        C = 10
      Else
        C = Pozycja
    End If

    Set Porta.7                                             ' reset zatrzasków
    Toggle Porta.5
    Toggle Porta.5
    Toggle Porta.6
    Toggle Porta.6
    Reset Porta.7
    If Ustawczasfl = 1 Then Gosub Ustawczas
    For X = 0 To 32                                         'wyświetlanie kolumn po kolei


         Znak = Bufor(c)                                    'KOLEJNY ZATRZASK

         If Negatyw = 1 Then Znak = 255 -znak
         Toggle Porta.5
         Toggle Porta.5
         Toggle Porta.6
         Toggle Porta.6

         For Impuls = 0 To 10                               '1 KOLUMNA
               Portb = Znak And &B00000001
               Portb = Znak And &B00000010
               Portb = Znak And &B00000100
               Portb = Znak And &B00001000
               Portb = Znak And &B00010000
               Portb = Znak And &B00100000
               Portb = Znak And &B01000000
               Portb = Znak And &B10000000
               Portb = Znak And &B00000000
         Next Impuls
         Incr C
    Next X

End Sub

'LADOWANIE TEKSTY DO BUFORU_____________________________________________________

Sub Ladujbufor()
   'Tekst = "   " + Tekst + "    "
   Ilosczn = Len(tekst)
   Koniec = Ilosczn * 6

   For Indexbufor = 0 To 500
         Bufor(indexbufor) = 0
   Next Indexbufor

   Indexbufor = 0
   R = 0

   Do
         Testzn = Mid(tekst , R , 1)
         X = Asc(testzn)
         X = X - 32
         X = X * 6
         For Pozycja = 1 To 6
               Bufor(indexbufor) = Lookup(x , Czcionka)
               Incr Indexbufor
               Incr X
         Next Pozycja
         Incr R

   Loop Until R > Ilosczn
End Sub

'PODAJ GODZINE__________________________________________________________________

Podajgodzine:

  Godzina = Str(_hour)
  If _hour < 10 Then Godzina = "0" + Godzina
  Godzina = Godzina + ":"
  If _min < 10 Then Godzina = Godzina + "0"
  Godzina = Godzina + Str(_min)

Return


'PODAJ DATE_____________________________________________________________________

Sub Podajdate:

Local Dzientyg As Byte

     Dzientyg = Dayofweek()
     Teksttyg = Lookupstr(dzientyg , Dnityg)
     Tekstmies = Lookupstr(_month , Miesiace)

End Sub

Dnityg:
Data "Poniedzialek" , "Wtorek" , "Sroda" , "Czwartek" , "Piatek" , "Sobota" , "Niedziela"

Miesiace:
Data "" , "Styczen" , "Luty" , "Marzec" , "Kwiecien" , "Maj" , "Czerwiec" , "Lipiec" , "Sierpien"
Data "Wrzesien" , "Pazdziernik" , "Listopad" , "Grudzien"



'TEMPERATURA____________________________________________________________________

Ds18:

   1wreset
   1wwrite &HCC
   1wwrite &H44
   Waitms 700
   1wreset
   1wwrite &HCC
   1wwrite &HBE
   Odczyt = 1wread(2)

   Temptemp = Odczyt - 16
   Temptemp = Temptemp * 10
   Temptemp = Temptemp \ 160
   Tekst = Fusing(temptemp , "#.#")
Return


'CZIONKA________________________________________________________________________

Czcionka:
Data &H00 , &H00 , &H00 , &H00 , &H00 , &H00                ' "(space)"
Data &H00 , &H06 , &H5F , &H06 , &H00 , &H00                ' "!"
Data &H07 , &H03 , &H00 , &H07 , &H03 , &H00 ' """
Data &H24 , &H7E , &H24 , &H7E , &H24 , &H00                ' "#"
Data &H24 , &H2B , &H6A , &H12 , &H00 , &H00                ' "$"
Data &H63 , &H13 , &H08 , &H64 , &H63 , &H00                ' "%"
Data &H36 , &H49 , &H56 , &H20 , &H50 , &H00                ' "&"
Data &H00 , &H07 , &H03 , &H00 , &H00 , &H00                ' "'"
'40
Data &H00 , &H3E , &H41 , &H00 , &H00 , &H00                ' "("
Data &H00 , &H41 , &H3E , &H00 , &H00 , &H00                ' ")"
Data &H08 , &H3E , &H1C , &H3E , &H08 , &H00                ' "*"
Data &H08 , &H08 , &H3E , &H08 , &H08 , &H00                ' "+"
Data &H00 , &HE0 , &H60 , &H00 , &H00 , &H00                ' ","
Data &H08 , &H08 , &H08 , &H08 , &H08 , &H00                ' "-"
Data &H00 , &H60 , &H60 , &H00 , &H00 , &H00                ' "."
Data &H20 , &H10 , &H08 , &H04 , &H02 , &H00                ' "/"

Data 062 , 081 , 073 , 069 , 062 , 000                      '0
Data 000 , 066 , 127 , 064 , 000 , 000                      '1
'50
Data 114 , 073 , 073 , 073 , 070 , 0                        '2
Data 034 , 065 , 073 , 073 , 062 , 0                        '3


Data 024 , 020 , 018 , 127 , 016 , 0                        '4
Data 039 , 069 , 069 , 069 , 057 , 0                        '5
Data 060 , 074 , 073 , 073 , 056 , 0                        '6
Data 001 , 113 , 009 , 005 , 003 , 0                        '7
Data 054 , 073 , 073 , 073 , 054 , 0                        '8
Data 006 , 073 , 073 , 041 , 030 , 0                        '9
Data &H00 , &H36 , &H36 , &H00 , &H00  , &H00               ' ":"
Data &H00 , &HEC , &H6C , &H00 , &H00 , &H00                ' ";"
'60
Data &H08 , &H14 , &H22 , &H41 , &H00 , &H00                ' "<"
Data &H24 , &H24 , &H24 , &H24 , &H24 , &H00                ' "="
Data &H00 , &H41 , &H22 , &H14 , &H08 , &H00                ' ">"
Data &H02 , &H01 , &H59 , &H09 , &H06 , &H00                ' "?"
Data &H3E , &H41 , &H5D , &H55 , &H1E , &H00                ' "@"

Data 124 , 018 , 017 , 018 , 124 , 0                        'A
Data 065 , 127 , 073 , 073 , 062 , 0                        'B
Data 062 , 065 , 065 , 065 , 034 , 0                        'C
Data 065 , 127 , 065 , 065 , 062 , 0                        'D
Data 127 , 073 , 073 , 065 , 065 , 0                        'E
'70
Data 127 , 009 , 009 , 001 , 001 , 0                        'F
Data 062 , 065 , 073 , 073 , 058 , 0                        'G
Data 127 , 008 , 008 , 008 , 127 , 0                        'H
Data 000 , 065 , 127 , 065 , 000 , 0                        'I
Data 032 , 064 , 065 , 063 , 001 , 0                        'J
Data 127 , 008 , 020 , 034 , 065 , 0                        'K
Data 127 , 064 , 064 , 064 , 064 , 0                        'L
Data 127 , 002 , 012 , 002 , 127 , 0                        'M
Data 127 , 002 , 004 , 008 , 127 , 0                        'N
Data 062 , 065 , 065 , 065 , 062 , 0                        'O
Data 127 , 009 , 009 , 009 , 006 , 0                        'P
'80
Data 062 , 065 , 065 , 033 , 094 , 0                        'Q
Data 127 , 009 , 025 , 041 , 070 , 0                        'R
Data 038 , 073 , 073 , 073 , 050 , 0                        'S
Data 001 , 001 , 127 , 001 , 001 , 0                        'T
Data 063 , 064 , 064 , 064 , 063 , 0                        'U
Data 007 , 024 , 096 , 024 , 007 , 0                        'V
Data 127 , 032 , 024 , 032 , 127 , 0                        'W
Data 099 , 020 , 008 , 020 , 099 , 0                        'X
Data 003 , 004 , 120 , 004 , 003 , 0                        'Y
Data 097 , 081 , 073 , 069 , 067 , 0                        'Z
Data &H00 , &H7F , &H41 , &H41 , &H00 , &H00                ' "["
'90
Data &H02 , &H04 , &H08 , &H10 , &H20 , &H00                ' "\"
Data &H00 , &H41 , &H41 , &H7F , &H00 , &H00                ' "]"
Data &H04 , &H02 , &H01 , &H02 , &H04 , &H00                ' "^"
Data &H80 , &H80 , &H80 , &H80 , &H80 , &H00                ' "_"
Data &H00 , &H06 , &H09 , &H09 , &H06 , &H00                ' "°"
Data &H20 , &H54 , &H54 , &H54 , &H78 , &H00                ' "a"
Data &H7F , &H44 , &H44 , &H44 , &H38 , &H00                ' "b"
Data &H38 , &H44 , &H44 , &H44 , &H28 , &H00                ' "c"
Data &H38 , &H44 , &H44 , &H44 , &H7F , &H00                ' "d"
Data &H38 , &H54 , &H54 , &H54 , &H18 , &H00                ' "e"
Data &H08 , &H7E , &H09 , &H09 , &H00 , &H00                ' "f"
'100
Data &H18 , &HA4 , &HA4 , &HA4 , &H7C , &H00                ' "g"
Data &H7F , &H04 , &H04 , &H78 , &H00 , &H00                ' "h"
Data &H00 , &H00 , &H7D , &H00 , &H00 , &H00                ' "i"
Data &H40 , &H80 , &H84 , &H7D , &H00 , &H00                ' "j"
Data &H7F , &H10 , &H28 , &H44 , &H00 , &H00                ' "k"
Data &H00 , &H00 , &H7F , &H40 , &H00 , &H00                ' "l"
Data &H7C , &H04 , &H18 , &H04 , &H78 , &H00                ' "m"
Data &H7C , &H04 , &H04 , &H78 , &H00 , &H00                ' "n"
Data &H38 , &H44 , &H44 , &H44 , &H38 , &H00                ' "o"
Data &HFC , &H44 , &H44 , &H44 , &H38 , &H00                ' "p"
Data &H38 , &H44 , &H44 , &H44 , &HFC , &H00                ' "q"
'110
Data &H44 , &H78 , &H44 , &H04 , &H08 , &H00                ' "r"
Data &H08 , &H54 , &H54 , &H54 , &H20 , &H00                ' "s"
Data &H04 , &H3E , &H44 , &H24 , &H00 , &H00                ' "t"
Data &H3C , &H40 , &H20 , &H7C , &H00 , &H00                ' "u"
Data &H1C , &H20 , &H40 , &H20 , &H1C , &H00                ' "v"
Data &H3C , &H60 , &H30 , &H60 , &H3C , &H00                ' "w"
Data &H6C , &H10 , &H10 , &H6C , &H00 , &H00                ' "x"
Data &H9C , &HA0 , &H60 , &H3C , &H00 , &H00                ' "y"
Data &H48 , &H68 , &H68 , &H58 , &H48 , &H00                ' "z"
Data &H08 , &H3E , &H41 , &H41 , &H00 , &H00                ' "{"