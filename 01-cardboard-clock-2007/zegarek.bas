
Declare Sub Settime(byval S As Byte , Byval M As Byte , Byval H As Byte)
Declare Sub Gettime

Dim Odczyt As Integer , Tmin As Single , Tmax As Single
Dim T As Single
Dim S As Byte , M As Byte , H As Byte , D As Byte , Month As Byte
Dim Z As Byte
Dim Q As Byte





Do


   Loop
End

Sub Gettime
    Dim Dum As Byte
    I2cstart                                                'generate start
    I2cwbyte &HA0                                           'write addres of PCF8583
    I2cwbyte 2                                              'select second register
    I2cstart                                                'generate repeated start
    I2cwbyte &HA1                                           'write address for reading info
    I2crbyte S , Ack                                        'read seconds
    I2crbyte M , Ack                                        'read minuts
    I2crbyte H , Nack                                       'read hours
                                    'read weekday and month
    I2cstop                                                 'generate stop

Rem You Could Also Use The Lcd Statement For Displaying The
Rem Time On The Lcd Display
End Sub




