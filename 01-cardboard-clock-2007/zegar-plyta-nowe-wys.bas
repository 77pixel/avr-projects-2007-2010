Declare Sub Czytajm
Declare Sub Czytajh
Declare Sub Zapiszm
Declare Sub Zapiszh


Dim Stt As Byte
Dim War As Bit
Dim Al As Bit
Dim M As Byte
Dim H As Byte
Dim Ma1 As Byte
Dim Ha1 As Byte
Dim Ma2 As Byte
Dim Ha2 As Byte
Dim Sjed As Byte
Dim Mjed As Byte
Dim Zapal As Byte
Dim Ready As Byte
Dim Code As Word
Dim Period As Word
Dim Command As Long
Dim Bitcount As Byte
Dim Mux As Byte
Dim Pr As Byte

Config Porta.0 = Output
Config Portb = Output
Config Portd.5 = Output , Portd.4 = Output
Config Portd.3 = Output , Portd.2 = Output

Config Timer0 = Timer , Prescale = 64                       '~60Hz/LED-a wystarczy
Config Timer1 = Timer , Prescale = 256 , Capture Edge = Rising , Compare A No_output = Disconnect

On Capture1 Capture1_int
On Compare1a Compare1a_int
On Timer0 Led

Compare1a = 180

Enable Interrupts
Enable Capture1
Enable Compare1a
Enable Timer0

'Sound Porta.1 , 100 , 1000
Porta.0 = 1

Readeeprom Ma2 , 1
Readeeprom Ha2 , 2
Do

If Ready <> 0 Then
   Ready = 0
   If Code = 76 Then Pr = 0

   If Code = 79 Then
   Toggle Al : Toggle Porta.0

   End If
   If Code = 77 Then
   Pr = 1 : Toggle War

   End If
   If Code = 78 Then Pr = 2
   Code = 0
End If

Select Case Pr

Case 0:

Call Czytajm : Call Czytajh

If Al = 1 Then
   Ha1 = Makedec(h) : Ma1 = Makedec(m)
   If Ha1 = Ha2 And Ma1 = Ma2 Then
   Sound Porta.1 , 150 , 750
   Waitms 100
End If

End If

Case 1:

If War = 0 Then

   Call Czytajm
   H = 170
   If Code = 18 Then
   Call Zapiszm
   End If

   Else

   Call Czytajh
   M = 170
   If Code = 18 Then
   H = Makedec(h)
    Incr H
    If H >= 24 Then H = 0
    H = Makebcd(h)
      Call Zapiszh
   End If

End If

Case 2:

If Code = 18 Then
Incr Ma2 : If Ma2 > 59 Then Ma2 = 0
M = Makebcd(ma2)

End If


If Code = 19 Then
Incr Ha2 : If Ha2 > 23 Then Ha2 = 0
H = Makebcd(ha2)
End If

End Select

Loop


End
Sub Czytajh
   I2cstart
   I2cwbyte &HA0
   I2cwbyte 4
   I2cstart
   I2cwbyte &HA1
   I2crbyte H , Nack
   I2cstop
End Sub

Sub Czytajm
   I2cstart
   I2cwbyte &HA0
   I2cwbyte 3
   I2cstart
   I2cwbyte &HA1
   I2crbyte M , Nack
   I2cstop
End Sub

Sub Zapiszm
 M = Makedec(m)
    Incr M : If M >= 60 Then M = 0
    M = Makebcd(m)
    I2cstart
    I2cwbyte &HA0
    I2cwbyte 3
    I2cwbyte M
    I2cstop
End Sub

Sub Zapiszh

    I2cstart
    I2cwbyte &HA0
    I2cwbyte 4
    I2cwbyte H
    I2cstop
End Sub



Led:

Incr Stt
If Stt >= 250 Then
Enable Compare1a
Stt = 0
End If

Incr Mux : If Mux = 4 Then Mux = 0
Select Case Mux
Portd.2 = 0 : Portd.3 = 0 : Portd.4 = 0 : Portd.5 = 0

Reset Portb

Sjed = M And 15
Shift M , Right , 4
Mjed = H And 15
Shift H , Right , 4
Case 0:

Zapal = Lookup(sjed , Dta)
Portb = Zapal : Portd.5 = 1

Case 1:

Zapal = Lookup(m , Dta)
Portb = Zapal : Portd.4 = 1

Case 2:

Zapal = Lookup(mjed , Dta)
Portb = Zapal : Portd.3 = 1
                                             ' wyświetl zawartość R3
Case 3:                                                     '               na lewym wyświetlaczu

Zapal = Lookup(h , Dta)
Portb = Zapal : Portd.2 = 1                                 ' wyświetl zawartość R4
End Select
Return

Compare1a_int:

 Ready = 1
 If Bitcount = 12 Then
 Shift Command , Right , 19
 Disable Compare1a
 Else
 Ready = 0
 End If
 Code = Command And &H0000007F
 Bitcount = 0

 Return

Capture1_int:
 Timer1 = 0
 Period = Capture1
If Period >= 200 Then
 Command = 0
 Bitcount = 0
 Else
 If Period > 45 Then
 Command = Command Or &H80000000
 End If
 Shift Command , Right
 Incr Bitcount
End If
 Return


 Dta:

Data 192 , 249 , 164 , 176 , 153 , 146 , 130 , 248 , 128 , 144 , 0