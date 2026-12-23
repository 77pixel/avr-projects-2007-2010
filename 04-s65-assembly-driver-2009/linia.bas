'######################################################
'#               Line zeichnen                        #
'######################################################

Const Lx1 = 0
Const Lx2 = 100
Const Ly1 = 0
Const Ly2 = 57
$sim

Dim Ilosc_pix As Single , Wysokosc As Byte , Szerokosc As Byte
Dim Yg As Byte , Cv As Single , Bn As Integer
Dim R As Byte , B As Byte
Dim Ilosc_skok As Single

Wysokosc = Ly2 - Ly1
Szerokosc = Lx2 - Lx1

Ilosc_pix = Wysokosc / Szerokosc

Ilosc_skok = Szerokosc / Ilosc_pix



'M = Low(bn)
'B = M * Lx1
'B = -1 * B
'If Ly1 = Ly2 Then B = 0
'If Lx1 = Lx2 Then B = 0
'B = B + Ly1

For R = Lx1 To Lx2
'Yg = M * R
Yg = Yg + B
Print R ; Yg
Next R


end