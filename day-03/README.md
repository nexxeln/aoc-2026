# day 3: foggy forest

<img src="demo.gif" width="720" alt="each frame shows the rearranged forest before and after 4:2:0 color subsampling, and only blocks that hold four trees stay bright green">

video files save space by storing color at a quarter of the resolution. in 4:2:0, the format behind almost every video you watch, each pixel keeps its own brightness, but every 2x2 block of pixels shares one color, the average of the four. a block stays pure green only when all four of its pixels are green. the puzzle asks for four trees on the corners of a square, so this solution moves the four corners of every possible square into one 2x2 block and lets the video format check them.

ffmpeg does all of the moving. the map is almost a black and white pbm image already, so `run` swaps `#.` for `10` and adds a header. a filter graph takes four shifted copies of the map, one per corner, and interleaves them with `il` and `transpose`, so each 2x2 block holds the corners of one candidate square. each frame tests one edge vector, and `crop` reads the frame number to work out its own shift. part 1 takes 140 frames for the upright squares. part 2 takes 9870 frames, because a tilted square with edge (a, b) still has every corner at a fixed offset from the map.

the trees get painted pure green on purple, and the frames go through 4:2:0 into a lossless h.264 file. after decoding, every full green byte in the color plane is one square, and `tr` and `wc -c` count them. only ffmpeg's `area` scaler averages exactly the 2x2 block. the default bicubic scaler pulls in color from the neighbors and misses most of the squares. the demo uses the puzzle's tilted example, and `./forge demo 3` renders it again.
