
Dim Moc As Word

Dim Table As Word
Dim Ready As Byte
Dim Code As Word
Dim Period As Word
Dim Command As Long
Dim Bitcount As Byte


Config Timer0 = Timer , Prescale = 1024
Config Timer1 = Timer , Prescale = 256 , Capture Edge = Rising , Compare A No_output = Disconnect
Config Int0 = Rising
Stop Timer0

On Int0 zero
On Timer0 Tim
On Capture1 Capture1_int
On Compare1a Compare1a_int


Compare1a = 180

Config Pind.2 = Input
Set Portd.2

Config Pind.4 = Output
Set Portd.4

Bramka Alias Portd.4

Enable Interrupts                                           
Enable Int0                                                 
Enable Capture1
Enable Compare1a
Enable Timer0


Do                                                          

Loop                                                        
End

zero:

Bramka = 0
Table = Lookup(moc , Pwm_table)
Load Timer0 , Table
Start Timer0
Return

Tim:
   Bramka = 1
   Stop Timer0
Return


Compare1a_int:
Ready = 1
 If Bitcount = 12 Then
 Shift Command , Right , 19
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


Pwm_table:
Data 68% , 64% , 61% , 58% , 55%
Data 53% , 50% , 48% , 46% , 44% , 42% , 40% , 38% , 36% , 34%
Data 32% , 30% , 28% , 25% , 23% , 20% , 18% , 14% , 10% , 0%
