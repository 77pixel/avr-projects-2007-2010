$noramclear
$regfile = "m32def.dat"
$crystal = 8000000
$baud = 19200
Baud = 19200

Declare Function Rf12_trans(byval Wert As Word) As Word
Declare Sub Rf12_ready
'Declare Sub Read6()
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Config Portd.6 = Output
Dioda Alias Portd.6
Config Portd.2 = Input
Set Portd.2
Config Int0 = Falling
Config Spi = Hard , Interrupt = Off , Data Order = Msb , Master = Yes , Polarity = Low , Phase = 0 , Clockrate = 128 , Noss = 1
Spi_cs Alias Portb.4                                        ' SS-Pin
Config Spi_cs = Output
Spi_sdo Alias Pinb.6                                        ' MISO-PIN
Set Spi_cs
Spiinit


On Int0 Read6

''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
Dim Temp As Word
Dim Rfdata As Byte
Dim Dane As Byte
Dim Adres As Byte
Dim Bufor(7) As Byte
Dim Crc_ok As Byte
Dim I As Byte
Dim Crc As Byte
Dim Nadajnik As Byte
Dim Licz As Byte
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'init
Temp = Rf12_trans(&Hc0e0)                                   '15 na clk 10MHz
Temp = Rf12_trans(&H80d7)                                   '2 enable TX register, enable RX FIFO buffer
Temp = Rf12_trans(&Hc2ab)                                   '7 enable clock recovery auto-lock, digital filter
Temp = Rf12_trans(&Hca81)                                   '8 sync-word, disable hi sensitivity reset mode
Temp = Rf12_trans(&He000)                                   '13 wake up timer, nic ciekawego
Temp = Rf12_trans(&Hc800)                                   '14 disable lpwdudy cycle mode
Temp = Rf12_trans(&Hc4f7)                                   '10  enable AFC hi accuracy mode, AFC output register, AFC funcition
Temp = Rf12_trans(&Ha620)
Temp = Rf12_trans(&H949c)                                   ' 948c  -6dBm     aktualnie    -20dBm
'Temp = Rf12_trans(&H94a0)
Temp = Rf12_trans(&Hc610)                                   '    Hc610
Temp = Rf12_trans(&H9860)


'Temp = Rf12_trans(&H82c8)

Temp = Rf12_trans(&H82f9)

' ########################################################################
' ######  Program główny
' ########################################################################

Cls
Cursor = Off
Lcd "START"

Reset Dioda
Set Dioda
Wait 2
Reset Dioda

Enable Int0
Enable Interrupts
Do

If Nadajnik = 1 Then

      Gosub Rf12_rxdata
      Adres = Dane                                          'odbierz adres

      For I = 1 To 6                                        'odbierz dane
           Dane = 0
           Gosub Rf12_rxdata
           Bufor(i) = Dane
      Next I

      Gosub Rf12_rxdata                                     ' sprawdź crc8
      Crc = Crc8(bufor(1) , 6)

      If Dane = Crc Then
           Crc_ok = 1
        Elseif Dane = 0 Then
           Crc_ok = 0
        else
           Crc_ok = 5
      End If

      If Crc_ok = 1 Then
            Cls
            Lcd Adres
            Lcd " "
            Lcd Crc
            Waitms 100
        Elseif Crc_ok = 0 Then
            Cls
            Lcd "brak danych"
        Elseif Crc_ok = 5 Then
      End If

      Gosub Czyscbufer
      Nadajnik = 0
      Enable Int0
      Enable Interrupts
End If


Locate 1 , 1
Lcd "Koniec"
Locate 2 , 1
Lcd Licz
Incr Licz
Loop


End


Czyscbufer:

For I = 1 To 6
  Bufor(i) = 0
Next I
Crc_ok = 0
Return

Read6:
Disable Int0
Disable Interrupts

Nadajnik = 1

Return




'*******************************************************************************
'WYSYŁANIE DANYCH PRZEZ NADAJNIK"
'*******************************************************************************
Rf12_txdata:

  Temp = Rf12_trans(&H8239)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&Hb82d)
  Rf12_ready
  Temp = Rf12_trans(&Hb8d4)

  Rf12_ready
  Temp = &HB800 + Dane
  Temp = Rf12_trans(temp)

  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready

  Temp = Rf12_trans(&H8201)
Return

'*******************************************************************************
'ODBIERANIE
'*******************************************************************************

Rf12_rxdata:

  Temp = Rf12_trans(&Hca81)                                 'wyłączenie FIFO
  Temp = Rf12_trans(&Hca83)                                 'włączenie FIFO  (reset FIFO)
  Rf12_ready
  Temp = Rf12_trans(&Hb000)
  Dane = Temp
  Temp = Rf12_trans(&Hca83)

  'Temp = Rf12_trans(&H8208)

Return

'*******************************************************************************
'WYSYLANIE DANYCH DO UKŁADU
'*******************************************************************************
Function Rf12_trans(byval Wert As Word) As Word
  Local Lowbyte As Byte
  Local Highbyte As Byte

  Lowbyte = Wert And 255
  Shift Wert , Right , 8
  Reset Spi_cs

  Highbyte = Spimove(wert)
  Lowbyte = Spimove(lowbyte)
  Set Spi_cs

  Temp = Highbyte * 256
  Temp = Temp + Lowbyte
  Rf12_trans = Temp
End Function

'*******************************************************************************
Sub Rf12_ready
  Reset Spi_cs
  While Spi_sdo = 0
  Wend
End Sub
'**********]*********ĺ***********************************************************