$noramclear
$regfile = "m16def.dat"
$crystal = 8000000
$baud = 19200

Declare Function Rf12_trans(byval Wert As Word) As Word
Declare Sub Rf12_ready
Declare Sub Send6()

''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'Config Watchdog = 2048
Config 1wire = Portc.0
Config Porta.0 = Input
Config Porta.4 = Input
Config Porta.5 = Input
Config Porta.6 = Input

Config Adc = Single , Prescaler = Auto , Reference = Internal
Config Spi = Hard , Interrupt = Off , Data Order = Msb , Master = Yes , Polarity = Low , Phase = 0 , Clockrate = 128 , Noss = 1
Spi_cs Alias Portd.3                                        ' SS-Pin
Config Spi_cs = Output
Spi_sdo Alias Pinb.6                                        ' MISO-PIN
Set Spi_cs
Spiinit

''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Dim Temp As Word
Dim Rfdata As Byte
Dim Dane As Byte
Dim Adres As Byte
Dim Bufor(7) As Byte
Dim Odczyt As Integer At Bufor(1) Overlay
Dim Bateria As Word At Bufor(3) Overlay
Dim I As Byte
Dim Czas As Byte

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
Temp = Rf12_trans(&Hc610)                                   '    Hc610
Temp = Rf12_trans(&H9860)


' ########################################################################
' ######  Program główny
' ########################################################################

Adres = 1
'Start Watchdog

Do
  ' If Czas = 0 Then
   '      1wreset
    '     1wwrite &HCC
     '    1wwrite &H44
  ' Elseif Czas = 1 Then
  '       1wreset
   ''      1wwrite &HCC
    ''     1wwrite &HBE
     '    Odczyt = 1wread(2)
         Dane = 123
         Gosub Rf12_txdata
         Wait 1

         'Gosub Napiecie
         'Call Send6
   'End If

 '  Incr Czas
  ' If Czas = 2 Then Czas = 0
  ' Reset Watchdog
  ' Powerdown

Loop
End

' ########################################################################
' ######  Napięcie
' ########################################################################

Napiecie:
             Ddra.4 = 1
             Reset Porta.4
             Start Adc
             Bateria = 0

             For I = 0 To 9
                Temp = Getadc(0)
                Bateria = Bateria + Temp
             Next I

             Bateria = Bateria / 10
             Stop Adc
             Ddra.4 = 1
             Reset Porta.4
Return

' ########################################################################
' ######  Wysyłanie
' ########################################################################

Sub Send6()

    Dane = Adres
    Gosub Rf12_txdata                                       ' wyslij adres

    For I = 1 To 6
          Dane = Bufor(i)
         Gosub Rf12_txdata                                  ' wyślij dane
    Next I

    Dane = Crc8(bufor(1) , 6)
    Gosub Rf12_txdata                                       ' wyślij crc8

End Sub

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

'Rf12_rxdata:

'  Temp = Rf12_trans(&H82c8)
'  Temp = Rf12_trans(&Hca81)                                 'wyłączenie FIFO
'  Temp = Rf12_trans(&Hca83)                                 'włączenie FIFO  (reset FIFO)
'  Rf12_ready
'  Temp = Rf12_trans(&Hb000)
'  Dane = Temp
'  Temp = Rf12_trans(&H8208)
'Return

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
'******************************************************************************