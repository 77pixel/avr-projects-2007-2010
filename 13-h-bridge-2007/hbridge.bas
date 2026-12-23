'Config Portc.5 = Output
'Config Portc.4 = Output
'Config Portd.2 = Input
'Config Portd.3 = Input
Config Debounce = 50
Set Portd.2
Set Portd.3

Reset Portc.5
Reset Portc.4


Do

Debounce Pind.2 , 0 , Obrotylewe
Debounce Pind.3 , 0 , Obrotyprawe

Loop
End


Obrotylewe:
'Set Portc.5
Reset Portc.4

Do
Reset Portc.5
Waitms 15
Set Portc.5
Waitms 5
Loop Until Pind.2 = 1
Reset Portc.5
Return
If Portb.1 = 0 Then Toggle Portb.2



Obrotyprawe:
Reset Portc.5
Set Portc.4

Do
Loop Until Pind.3 = 1
Reset Portc.4
Return