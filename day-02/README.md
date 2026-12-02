# day 2: fulminating farmland

<img src="demo.gif" width="420" alt="tmux sorts the program into color rows, then the cursor tabs down the track one lap per row">

the robot drives along a repeating rainbow of waypoints, and each letter of the input sends it to the next waypoint of that color. the tab key does the same thing with tab stops, so the solver is a headless tmux terminal. each letter becomes a fixed escape sequence that clears the tab stops, sets one on that color's column, and presses tab. tmux moves the cursor, and nothing else computes a distance.

the track is 8 columns wide and each row is one lap of the wheel. when the next waypoint is behind the robot, the tab runs to the end of the row, and two printed characters make the terminal wrap onto the next lap. that line wrap is the only branch in the whole solve. `run` reads the answer from the cursor. it multiplies the laps that scrolled into history by six and adds the column.

part 2 wants the program rearranged greedily, which works out to grouping the instructions by how far each color is from red. a second tmux pane does that as a bucket sort. insert mode is on, and every letter jumps to the start of its color's row and pushes the rest of the row right. `capture-pane` reads the rows back as the new program for the track. `./forge demo 2` records the cast again, and `asciinema play day-02/demo.cast` replays it in your terminal.
