$noramclear
$regfile = "m32def.dat"
$crystal = 8000000
$baud = 19200
Baud = 19200

Declare Function Rf12_trans(byval Wert As Word) As Word
Declare Sub Rf12_ready
Declare Sub Podajtemp
Declare Sub Read6
''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
$lib "LCD-SIEMENS_S65_LS020_256_W1.LBX"
' CONFIG

Config Graphlcd = Color , Controlport = Portb , Cs = 2 , Rs = 4 , Scl = 1 , Sda = 0 , Reset = 3   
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

Dim Bufor(8) As Byte
Dim Os_x_polozenie As Word At Bufor(2) Overlay
Dim Os_y_polozenie As Word At Bufor(4) Overlay
Dim Os_z_polozenie As Word At Bufor(6) Overlay

Dim Temperatura As String * 5
Dim Zasilanie As String * 3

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
Cls

 Do
      Call Read6
      If Crc_ok = 1 Then

          'Call Podajtemp
          Locate 1 , 1
          Lcd "X:"
          Lcd Os_x_polozenie
          Lcd " "

          Locate 2 , 1
          Lcd "  Y:"
          Lcd Os_y_polozenie
          Lcd " "
          'Set Dioda
          'Waitms 300
          'Reset Dioda
       Crc_ok = 0
      End If

Loop


End


Sub Read6:

      Gosub Rf12_rxdata
      Adres = Dane                                          'odbierz adres

      If Adres <> 1 Then Exit Sub

      For I = 1 To 6                                        'odbierz dane
           Dane = 0
           Gosub Rf12_rxdata
           Bufor(i) = Dane
      Next I

      Crc = Crc8(bufor(1) , 6)
      Gosub Rf12_rxdata                                     ' sprawdź crc8

      If Dane = Crc And Dane <> 0 Then
           Crc_ok = 1
        Else
           Crc_ok = 0
      End If

End Sub

'(
Sub Podajtemp:
Local Temptemp As Single

         Temptemp = Odczyt - 16
         Temptemp = Temptemp * 10
         Temptemp = Temptemp \ 160
         Temperatura = Fusing(temptemp , "#.#")

         Temptemp = Bateria / 136
         Zasilanie = Fusing(temptemp , "#.#")
End Sub
')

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