'$sim
Dim Moc As Word
Dim Table As Word
Dim Address As Byte
Dim Command As Byte

Config Timer1 = Timer , Prescale = 8
Config Int0 = Rising
Stop Timer1

On Int0 Zero
On Timer1 Zapal

Config Pind.2 = Input
Config Pind.4 = Output
Set Portd.2

Bramka Alias Portd.4

Enable Interrupts
Enable Int0
Enable Timer1

Moc = 5

Do

Getrc5(address , Command)

If Address = 0 Then

     Command = Command And &B01111111

     If Command = 12 Then
     Incr Moc
     If Moc > 25 Then Moc = 25
     End If

     If Command = 13 Then
     Decr Moc
     If Moc < 0 Then Moc = 0
     End If

End If

Loop
End

Zero:

Bramka = 1
Table = Lookup(moc , Moctab)
Load Timer1 , Table
Start Timer1
Return

Zapal:
   Bramka = 0
   Stop Timer1
Return

Moctab:

Data 0%
Data 8718% , 8174% , 7748% , 7380% , 7048% , 6741% , 6450% , 6172% , 5903% , 5641%
Data 5383% , 5172% , 4873% , 4617% , 4359% , 4097% , 3828% , 3550% , 3259% , 2952%
Data 2620% , 2252% , 1826% , 1282%