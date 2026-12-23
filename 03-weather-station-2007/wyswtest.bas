$sim
Dim Bottomline As String * 100
Dim Bpos As Integer
Cls

Bottomline = " Moving String  ssssds gfhf  fgfhgf"


'Print Static String on LCD

Lcd "Test"


'Add spaces to Bottomline text
'The length equal to the Bottomline String
'this make the space as the text scroll

'The variable bpos will hold one character
'less than what the bottomline text is

Bpos = Len(bottomline) - 1

'Do loop

Do

'take all the characters from bottomline, counting right to left
'except the first one and add the first character to it

   Bottomline = Right(bottomline , Bpos) + Left(bottomline , 1)


   'print the bottomline text on the
   'LCD lower screen

   Lowerline
   Lcd Bottomline

   'a wait before looping

   Waitms 500
Loop

End