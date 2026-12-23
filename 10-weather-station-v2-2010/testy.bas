$sim
Dim Krok As Byte
Dim Nrdnia As Word
Dim Krok2 As Word , Faza As Single

Const Dzienjul = 2457023.5




'For Krok1 = 2000 To 2099

          Faza = Dzienjul / 29.53059028


          Faza = Faza - 83000.3033

          Nrdnia = Faza * 100

          Nrdnia = Nrdnia Mod 100
          Print Nrdnia

'Next Krok1
End