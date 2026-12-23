Dim Od1 As Byte
Dim Od2 As Byte
Dim D As Word
Dim Dmin As Word
Dim Dmax As Word
Dim A As String * 8
Dim Wynik As Word
Dim Wynikl As Single
Dim I As Byte

'10010010(w) V 10010011(r)
Cursor Off
Cls

Dmin = 62555

Do
Gosub Odczyt

Locate 2 , 1
Lcd D ; " " ; Wynikl



'If Dmin > Wynik Then
'   Dmin = Wynik
 '  A = Str(dmin)
 '  A = Format(a , 000.00)
  ' Locate 2 , 1
  ' Lcd A
'End If


'If Dmax < Wynik Then
 '  Dmax = Wynik
 '  A = Str(dmax)
 '  A = Format(a , 000.00)
 '  Locate 2 , 9
 '  Lcd A
'End If




Loop

End



Odczyt:
I2cstart
I2cwbyte &B10010011
I2crbyte Od1 , Ack
I2crbyte Od2 , Nack
I2cstop

D = Makeint(od2 , Od1)
Wynikl = D
Wynikl = Wynikl * 0.0765
Wynik = Wynikl
A = Str(wynik)
'A = Format(a , 000.00)

Locate 1 , 1
Lcd "Cis: " ; Wynik ; " hPa"

Return
