# day 2: fulminating farmland

<img src="demo.gif" width="420" alt="tmux sorting the program into color rows, then the cursor tabbing down the track one lap per row">

the robot drives along a repeating rainbow of waypoints, and every letter of the input means "go to the next waypoint of this color". that is exactly what the tab key does: jump to the next tab stop. so the solver is a headless tmux terminal. each letter becomes a fixed escape sequence that clears the tab stops, sets one on that color's column, and presses tab. tmux moves the cursor, and nothing else ever computes a distance.

the track is 8 columns wide and every row is one lap of the wheel. when the next waypoint is behind the robot, the tab runs off the end of the row, and two printed characters make the terminal autowrap onto the next lap. that line wrap is the only branch in the whole solve. the answer is read off the cursor like a dial: laps scrolled into history times six, plus the column.

part 2 wants the program rearranged greedily, which works out to grouping the instructions by how far each color is from red. a second tmux pane does that as a bucket sort: insert mode on, every letter jumps to the start of its color's row and shoves the rest right, and `capture-pane` reads the rows back as the new program for the track. `./forge demo 2` re-records the cast, and `asciinema play day-02/demo.cast` replays it in your own terminal.
