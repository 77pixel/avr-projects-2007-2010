$noramclear
$regfile = "m8def.dat"
$crystal = 8000000
$baud = 19200
Baud = 19200

Declare Function Rf12_trans(byval Wert As Word) As Word
Declare Sub Rf12_ready
Declare Sub Read_temp

''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
Config 1wire = Portd.4
Config Spi = Hard , Interrupt = Off , Data Order = Msb , Master = Yes , Polarity = Low , Phase = 0 , Clockrate = 128 , Noss = 1
Spi_cs Alias Portb.2                                        ' SS-Pin
Config Spi_cs = Output
Spi_sdo Alias Pinb.4                                        ' MISO-PIN
Set Spi_cs
Spiinit

Config Portb.0 = Output
Config Watchdog = 2048

''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
Dim Temp As Word
Dim Rfdata As Byte
Dim Dane As Byte
Dim Temperatura As String * 5
Dim A As Byte
Dim Bufor(7) As Byte
Dim Adres As Byte At Bufor(1) Overlay
Dim Temp_integer As Integer At Bufor(2) Overlay
Dim Crc As Byte At Bufor + 6 Overlay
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

'Enable Timer1
'Enable Interrupts
Start Watchdog
Do

        Call Read_temp
        Reset Watchdog
         Dane = 1
         Gosub Rf12_txdata
         Dane = Bufor(2)
         Gosub Rf12_txdata
         Dane = Bufor(3)
         Gosub Rf12_txdata

Reset Watchdog
Powerdown


Loop

End

' ########################################################################
' TEMPERATURA
' ########################################################################

Sub Read_temp()

   1wreset
   1wwrite &HCC
   1wwrite &H44

   Waitms 700

   1wreset
   1wwrite &HCC
   1wwrite &HBE
   Temp_integer = 1wread(2)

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

Rf12_rxdata:

  Temp = Rf12_trans(&H82c8)
  Temp = Rf12_trans(&Hca81)                                 'wyłączenie FIFO
  Temp = Rf12_trans(&Hca83)                                 'włączenie FIFO  (reset FIFO)
  Rf12_ready
  Temp = Rf12_trans(&Hb000)
  Dane = Temp
  Temp = Rf12_trans(&H8208)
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