$regfile = "m32def.dat"
$crystal = 8000000
$baud = 19200
Baud = 19200

Declare Function Rf12_trans(byval Wert As Word) As Word
Declare Sub Rf12_ready
Declare Sub Odbierz


''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
Config Portd.6 = Output
Dioda Alias Portd.6
Config 1wire = Portd.4
Config Spi = Hard , Interrupt = Off , Data Order = Msb , Master = Yes , Polarity = Low , Phase = 0 , Clockrate = 128 , Noss = 1
Spi_cs Alias Portb.4                                        ' SS-Pin
Config Spi_cs = Output
Spi_sdo Alias Pinb.6                                        ' MISO-PIN
Set Spi_cs
Spiinit


''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
Dim Bufor(6) As Byte At &H60
Dim Odczyt As Integer At &H61 Overlay
Dim Bateria As Word At &H63 Overlay
Dim Crc As Byte At &H65 Overlay
Dim Temp As Word
Dim Rfdata As Byte
Dim Dane As Byte
Dim Temperatura As String * 5
Dim Blad As Byte
Dim I As Byte
Dim Crcok As Byte
Dim Temptemp As Single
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
Temp = Rf12_trans(&Hc610)                                   '    Hc610
Temp = Rf12_trans(&H9860)

Cls
Cursor = Off
Reset Dioda
Set Dioda
Wait 2
Reset Dioda
Lcd "start"


' ########################################################################
' ######  Program główny
' ########################################################################

Do

   Call Odbierz

   If Crcok = 1 Then
         For I = 1 To 6
         Print Bufor(i)
         Next I
         Temptemp = Odczyt - 16
         Temptemp = Temptemp * 10
         Temptemp = Temptemp \ 160
         Temperatura = Fusing(temptemp , "#.#")

         Set Dioda
         Wait 1
         Reset Dioda
         Cls
         Locate 1 , 1 : Lcd Temperatura
         Locate 2 , 4 : Lcd Bateria
         Crcok = 0
    End If

Loop


End

' ########################################################################
' TEMPERATURA
' ########################################################################

Sub Odbierz

  For I = 1 To 6
     Gosub Rf12_rxdata
     Bufor(i) = Dane
  Next I

  Crc = Crc8(bufor(1) , 5)

  If Crc = Bufor(6) And Crc <> 0 Then Crcok = 1

End Sub


'*************************************¦******************************************
'WYSYŁANIE DANYCH PRZEZ NADAJNIK"
'*******************************************************************************
Rf12_txdata:

  Temp = Rf12_trans(&H8238)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&Hb8aa)
  Rf12_ready
  Temp = Rf12_trans(&H¦b8aa)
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

  Temp = Rf12_trans(&H8208)
Return

'*******************************************************************************
'ODBIERANIE
'*******************************************************************************

Rf12_rxdata:

  Temp = Rf12_trans(&H82c8)
  Temp = Rf12_trans(&Hca81)                                 'wyłączenie FIFO                   ¦
  Temp = Rf12_trans(&Hca83)                                 'włączenie FIFO  (reset FIFO)       |¦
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

  Dim Timeout As Word
  Timeout = 0
  Blad = 0
  Reset Spi_cs

  While Spi_sdo = 0
     Incr Timeout
     If Timeout = 20000 Then
        Blad = 1
        Exit While
     End If
  Wend

End Sub
'**********]*********ĺ*********y¦ˇ˘˘|||Í|}ľľ|**************************************************  y|ˇdű|ˇ,