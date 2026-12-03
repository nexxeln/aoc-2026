tree_y=150 tree_u=54 tree_v=34
ground_y=60 ground_u=160 ground_v=160

photograph() {
  awk 'NF { rows++; cols = length($0); map = map $0 "\n" }
       END { printf "P1\n%d %d\n", cols, rows; gsub(/#/, "1 ", map); gsub(/\./, "0 ", map); printf "%s", map }' "$1" > "$2"
}

film() {
  local input=$1 out=$2 part=$3 format=${4:-yuv420p} n half frames s a b
  n=$(awk 'NF { rows++; cols = length($0) } END { print (rows > cols ? rows : cols) }' "$input")
  half=$(( n - 1 ))
  if [[ $part == 1 ]]; then
    frames=$half s="(n+1)" b="0"
  else
    frames=$(( half * n / 2 )) s="floor((1+sqrt(1+8*n))/2)" b="(n-$s*($s-1)/2)"
  fi
  a="($s-$b)"
  photograph "$input" "${out%.*}.pbm"
  ffmpeg -loglevel error -y -loop 1 -framerate 24 -i "${out%.*}.pbm" -frames:v "$frames" -filter_complex "
    [0]format=gray,negate,pad=$(( 3 * n )):$(( 3 * n )):0:0:black,split=4[p00][p01][p10][p11];
    [p00]crop=$half:$half:'$b':'0',transpose[top];
    [p01]crop=$half:$half:'$a+$b':'$b',transpose[right];
    [p10]crop=$half:$half:'0':'$a',transpose[left];
    [p11]crop=$half:$half:'$a':'$a+$b',transpose[bottom];
    [top][right]vstack,il=l=i,transpose[upper];
    [left][bottom]vstack,il=l=i,transpose[lower];
    [upper][lower]vstack,il=l=i,split=3[y][u][v];
    [y]lut=c0='if(gt(val,127),$tree_y,$ground_y)'[paint_y];
    [u]lut=c0='if(gt(val,127),$tree_u,$ground_u)'[paint_u];
    [v]lut=c0='if(gt(val,127),$tree_v,$ground_v)'[paint_v];
    [paint_y][paint_u][paint_v]mergeplanes=0x001020:yuv444p,scale=flags=area,format=$format[film]" \
    -map "[film]" -c:v libx264 -qp 0 -preset ultrafast "$out"
}

squares() {
  local cut
  cut=$(printf '%03o' $(( (4 * tree_u + 3 * tree_u + ground_u) / 8 )))
  ffmpeg -loglevel error -i "$1" -vf extractplanes=u -f rawvideo -pix_fmt gray - | LC_ALL=C tr -dc "\\000-\\$cut" | wc -c | tr -d ' '
}
