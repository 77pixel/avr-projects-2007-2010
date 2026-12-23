Declare Sub Ustawmin(byval S As Byte)
Dim S As Byte
Dim M As Byte
Dim H As Byte
Dim Jed As Byte
Dim Zapal As Byte
'Dim Czas As Byte
'Config 1wire = Portd.2
Config Portb = Output
Config Portd.5 = Output , Portd.6 = Output
Config Portd.3 = Output , Portd.4 = Output
Config Timer0 = Timer , Prescale = 256                      '~60Hz/LED-a wystarczy
Config Porta.1 = Input
Config Porta.0 = Input
Set Porta.0 : Set Porta.1

'On Timer0 Czytaj

'Enable Timer0 : Enable Interrupts


Do

If Pina.1 = 0 Then
M = Bcd(m)
Incr M
Call Ustawmin(m)

End If
Jed = S And 15
Shift S , Right , 4
Zapal = Lookup(jed , Dta)
Portd.6 = 0
Portb = Zapal
Waitms 5
Portd.6 = 1
Zapal = Lookup(s , Dta)
Portd.5 = 0
Portb = Zapal
Waitms 5
Portd.5 = 1

Jed = M And 15
Shift M , Right , 4
Zapal = Lookup(jed , Dta)
Portd.4 = 0
Portb = Zapal
Waitms 5
Portd.4 = 1
Zapal = Lookup(m , Dta)
Portd.3 = 0
Portb = Zapal
Waitms 5
Portd.3 = 1

    I2cstart                                                'generate start
    I2cwbyte &HA0                                           'write addres of PCF8583
    I2cwbyte 3                                              'select second register
    I2cstart                                                'generate repeated start
    I2cwbyte &HA1                                           'write address for reading info
    I2crbyte S , Ack                                        'read seconds
    I2crbyte M , Ack                                        'read minuts
    I2crbyte H , Nack                                       'read hours
    I2cstop                                                 'generate stop

Loop



End

Sub Ustawmin(m As Byte)
    'values are stored as BCD values so convert the values first
    S = Makebcd(s)                                          'seconds
    M = Makebcd(m)                                          'minuts
    H = Makebcd(h)                                          'hours

    I2cstart                                                'generate start
    I2cwbyte &HA0                                           'write address
    I2cwbyte 0                                              'select control register
    I2cwbyte 8                                              'set year and day bit for masking
    I2cstop                                                 'generate stop


    I2cstart                                                'generate start
    I2cwbyte &HA0                                           'write mode
    I2cwbyte 3                                              'select seconds Register
    I2cwbyte S                                              'write seconds
    I2cwbyte M                                              'write minuts
    I2cwbyte H                                              'write hours

End Sub


'Czytaj:


'If Czas > 0 Then Decr Czas






'Return

Dta:

Data 63 , 6 , 91 , 79 , 102 , 109 , 125 , 7 , 255 , 111