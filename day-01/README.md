# day 1: dusty shed

https://github.com/user-attachments/assets/e176136d-6d13-4e6f-9ab4-48969dc8e4c5

<img src="spectrogram.png" width="720" alt="spectrogram of the example song, one line per note, then the folded chords where brighter lines mean more copies of an id">

the puzzle wants the most and least frequent ids, so this solution reads "frequent" literally. every id sits between 100 and 999, which is a range you can hear in hz. `run` turns the input into a song with one second of pure tone per id, at that id's pitch, and never counts anything itself.

sox does the counting. it mixes the song with a copy of itself shifted one second earlier, then two seconds, then four, up to 1024. after eleven folds the first second holds every note at once. notes with the same pitch add up in phase, so an id that shows up seven times plays seven times as loud. one 4096-point fft of that second from `sox stat -freq` gives one bin per hz, so bin 891 is id 891, and its power grows with the square of its count. `sort` picks the three loudest bins, and the three faintest bins that beat a threshold set by a lone tuning note at the same volume.

sox multiplies the answer too. a tone at a sample rate of the first id that lasts for the second id's number of seconds holds their product in samples. sox then reads that file back as a 1 hz recording and resamples it to the third id's rate, and `stat` prints the full product as "samples read". the video plays the puzzle's example three octaves up so laptop speakers can reproduce it, and `./forge demo 1` renders it again.
