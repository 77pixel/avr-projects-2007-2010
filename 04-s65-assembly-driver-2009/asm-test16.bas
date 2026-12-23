
Ddrb = &B11111111                                           'Port C als Output
'Ddrc = &B11111111

Clk Alias Portb.7
Dat Alias Portb.5
Rs Alias Portb.0
Rst Alias Portb.3
Cs Alias Portb.4

Const Blau = &B0000000000011111
Const Gelb = &B1111111111100000
Const Rot = &B1111100000000000
Const Gruen = &B0000011111100000
Const Schwarz = &B0000000000000000
Const Weiss = &B1111111111111111
Const Hellgruen = &B1001111111110011
Const Dunkelgruen = &B0000001101100000
Const Dunkelrot = &B1001100000000000
Const Dunkelblau = &B0000000000010011
Const Hellblau = &B1101111011011111
Const Orange = &B1111110011000110
Const Orange2 = &B1111101110000011
Const Lila = &B1111100000011111

Dim A As Word
Dim X As Byte
Dim Y As Byte
Dim X1a As Byte
Dim Y1a As Byte
Dim Z As Word
Dim X3 As Byte
Dim Y3 As Byte
Dim U1 As Byte
Dim U2 As Byte
Dim K As Word
Dim L As Word


Declare Sub Setpixel(byval X As Byte , Byval Y As Byte , Byval Cf As Word)
Declare Sub Shout()
Declare Sub Lcd_init()

Config Spi = Hard , Interrupt = On , Data Order = Msb , Master = Yes , Polarity = High , Phase = 1 , Clockrate = 4 , Noss = 1
Spiinit
Set Spsr.spi2x

'------------------------------------------------------------------- Ende HW-Init

Call Lcd_init
A = Weiss

End



Sub Shout
lds r23, {a+1}
!out spdr, r23

lds r23, {a}
Wait_trh:
sbis spsr, spif
rjmp wait_trh

!out spdr, r23
Wait_trl:
sbis spsr, spif
rjmp wait_trl
End Sub

Sub Lcd_init
Dim Lcd_init_ctr As Byte

Pushall
Rst = 1
Waitms 10
Rst = 0

Cs = 1
Clk = 1
Dat = 1
Rs = 1

Waitms 4
Rst = 1
Waitms 50

Cs = 1
Waitms 4
Rs = 1


Cs = 0
LDI ZL, Low(init1 * 2)
LDI ZH , High(init1 * 2)

ldi r20, 12
rcall Getinitbytes

push r30: push r31                                          'since used by waitms()
Waitms 50
pop r31: pop r30


ldi r20, 21
rcall Getinitbytes

push r30: push r31
Waitms 50
pop r31: pop r30


ldi r20, 2
rcall Getinitbytes
Rs = 0
Cs = 1

Cs = 0
Rs = 1
A = &HEF90
Shout
A = &H0504
Shout
A = &H0600
Shout
A = &H0700
Shout
Rs = 0
Cs = 1

Popall
End Sub

Getinitbytes:
!nextbyte3:
lpm r26, z+
lpm r27, z+

sts {a+1}, r27
Sts {a} , R26
Shout
subi r20,1
sbis sreg,1
rjmp nextbyte3
ret

Init1:
Data &HFDFD% , &HFDFD%
Data &HEF00%
Data &HEE04% , &H1B04%
Data &HFEFE% , &HFEFE%
Data &HEF90% , &H4A04% , &H7F3F% , &HEE04% , &H4306%        'Init2:
Data &HEF90% , &H0983% , &H0800% , &H0BAF% , &H0A00% , &H0500% , &H0600% , &H0700%
Data &HEF00%
Data &HEE0C%
Data &HEF90% , &H0080%
Data &HEFB0% , &H4902%
Data &HEF00%
Data &H7F01% , &HE181%
Data &HE202%
Data &HE276%
Data &HE183%
Data &H8001%
Data &HEF90%
Data &H0000%


Sub Setpixel(byval X As Byte , Byval Y As Byte , Byval Cf As Word)
Cs = 0
Rs = 1

ldi r20,0

ldi r21,&H09
rcall shoutr2625

ldi r21, &H0B
rcall shoutr2625


ldi r21, &H0a
ldd r26, y+4
ldd r27 , y+5
ld r20,x
rcall shoutr2625


ldi r21, &H08
ldd r26, y+2
ldd r27 , y+3
ld r20,x
rcall shoutr2625

Rs = 0

ldd r26, y+0
ldd r27 , y+1
ld r20, x+
ld r21,x
Rcall shoutr2625
Cs = 1
End Sub

!shoutr2625:
!out spdr, r21

Wait_trh2:
sbis spsr, spif
rjmp wait_trh2

!out spdr, r20
Wait_trl2:
sbis spsr, spif
rjmp wait_trl2
ret

'-----------------------------------------------------------
' LCD_text x1,y1,x2,y2,z,z2
'-----------------------------------------------------------
