'$sim
Dim Moc As Byte
Dim Table As Word
Dim Address As Byte
Dim Command As Byte
Dim A As Word
Dim B As Word
Config Timer1 = Timer , Prescale = 8
Config Int1 = Rising
'Config Rc5 = Pind.5
Config Portd.4 = Output
Config Portd.3 = Input
Stop Timer1

Set Portd.3
On Timer1 Irq_t1
On Int1 Irq_int1

Bramka Alias Portd.4

sei

'Enable Interrupts
Enable Timer1
Enable Int1

Moc = 15

'-----------------------------------------------------------------------------------------------
Cls
Do
'For Moc = 1 To 20

'Waitms 200
'Next Moc
'For Moc = 20 To 1 Step -1

'Waitms 200
'Next Moc


Bramka = 0
Waitms 250
Locate 1 , 1
Lcd Moc ; "     "

Locate 2 , 1
Lcd A ; "     " ; B ; "     "
'Getrc5(address , Command)

If Address = 0 Then

     Command = Command And &B01111111
     If Command = 1 Then Incr Moc
     If Moc > 25 Then Moc = 25
     If Command = 2 Then Decr Moc
     If Moc < 1 Then Moc = 1

End If
Bramka = 1
Waitms 200
Loop

'-----------------------------------------------------------------------------------------------


Irq_t1:
   Bramka = 0
   Stop Timer1
   Incr B
   Return

'-----------------------------------------------------------------------------------------------


Irq_int1:
$asm
PUSH R16 ; save a register to stack
    IN R16,SREG
    PUSH R16
$end Asm
       Incr A
    Bramka = 1
      Table = Lookup(moc , Pwm_table)
      Load Timer1 , Table
      Start Timer1
$asm
    POP R16
    Out Sreg , R16
    POP R16 ;
$end Asm
return
'-----------------------------------------------------------------------------------------------

Pwm_table:
Data 0%
Data 8718% , 8174% , 7748% , 7380% , 7048% , 6741% , 6450% , 6172% , 5903% , 5641%
Data 5383% , 5127% , 4873% , 4617% , 4359% , 4097% , 3828% , 3550% , 3259% , 2952%
Data 1370% , 1350% , 1300% , 1282% , 1%
Data 0%