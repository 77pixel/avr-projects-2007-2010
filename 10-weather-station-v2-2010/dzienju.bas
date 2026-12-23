$sim
Dim Dzien As Byte
Dim Miesiace As Byte
Dim Rok As Single
Dim B1 As Integer
Dim A As Word
Dim B As Single
Dim Jdd As Single

Rok = 2004
Dzien = 1
Miesiace = 1

B = Miesiace + 9
B = B / 12
A = 4716 + Rok
A = A + Int(b)


Rok = Rok * 367
Rok = Rok + 1729317.5
Rok = Rok + Dzien

B = 275 * Miesiace
B = B / 9

Jdd = Int(b) + Rok

B = 7 * A
B = B / 4
Jdd = Jdd - Int(b)
B = A + 83
B = B / 100
B = B + 1
B = B * 3
B = B / 4

Jdd = Jdd - B

Print Jdd