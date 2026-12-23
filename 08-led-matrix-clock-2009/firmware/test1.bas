$sim
$lib "Datetime.lbx"

 Dim Godziny As Byte , Godziny_str As String * 2
Dim Minuty As Byte , Minuty_str As String * 2

Dim Dzien As Byte , Miesiac As Byte , Rok As Byte , Rok1 As Byte
Dim Temp As Byte
Dim Dzien_str As String * 2
Dim Miesiac_str As String * 2
Dim Nr_dnia As Word
Dim Tablicaczasow(6) As Byte
'1-godz wsch,2-min wsch, 3-godz zach, 4-min wsch, 5-godz trw, 6-min trw

Dim Zmiana_roku As Byte
Dim Dzien_jul As Single
Dim Faza_ksiezyca As Byte

Dzien = 09
Miesiac = 6
Rok = 9

      Rok1 = Rok - 9
      Dzien_jul = 2454468

      For Temp = 0 To Rok1
           Dzien_jul = Dzien_jul + 365
      Next Temp

      Nr_dnia = Dayofyear(dzien)
      Dzien_jul = Dzien_jul + Nr_dnia

             Dzien_jul = Dzien_jul / 29.5305902778
       Dzien_jul = Dzien_jul - 0.3033

      End