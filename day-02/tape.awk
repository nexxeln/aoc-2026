function paint(c) {
  return sprintf("\033[1;38;5;16;48;5;%dm%s\033[0m", hue[c], c)
}

BEGIN {
  split("196 208 226 46 33 129", hues, " ")
  n = length(wheel)
  s = index(wheel, start)
  for (i = 1; i <= n; i++) {
    c = substr(wheel, i, 1)
    hue[c] = hues[(i - 1) % 6 + 1]
    reach = (i - s - 1 + 2 * n) % n + 1
    sort[c] = sprintf("\033[%d;1H%s", n + 1 - reach, paint(c))
    seek[c] = sprintf("\0337\033[3g\033[%dG\033H\0338\t  \033[%dG%s\033[%dG", i + 1, i + 1, paint(c), i + 1)
  }
  if (mode == "sort") printf "\033[4h"
  else printf "\033[%dG", s + 1
  RS = "\001"
}

{
  for (i = 1; i <= length($0); i++) {
    c = substr($0, i, 1)
    if (!(c in seek)) { printf "not on the wheel: %s at %d\n", c, i > "/dev/stderr"; exit 1 }
    printf "%s%s", (mode == "sort" ? sort[c] : seek[c]), beat
  }
}
