# day 4: perilous pier

<img src="demo.gif" width="480" alt="the example barcode laid over a loop of instruction slots, one attempt per slot count, with a red mark where two colors clash, until sixteen slots print it">

the printer repeats its instructions forever and cuts the output off at the barcode's length. prolog can build that printer as a real data structure. `append(Loop, Printer, Printer)` makes `Printer` a list that starts with the instruction slots and then continues with itself, so the list is infinite but only takes up the memory of its slots. every `?` in a barcode becomes a prolog variable, a value nobody has decided yet.

checking a barcode is one more `append`, which lays the barcode over the start of the infinite list. unification does the rest. a known color fills the slot it lands on, a `?` takes whatever color its slot already holds, and two different colors in one slot make the unification fail. `between/3` tries one slot, then two, then three, and the first count that unifies is the answer. nothing in `printer.pl` compares two colors or picks one.

part 2 joins every line into one barcode 20000 colors long and needs no new code. a wrong slot count usually clashes within a few hundred colors, so both parts finish in about half a second. the demo draws each attempt on the puzzle's part 2 example, and `./forge demo 4` records it again.
