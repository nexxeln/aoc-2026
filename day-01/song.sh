rate=4096

compose() {
  local args=() id
  while read -r id; do
    [[ -z $id ]] && continue
    [[ $id =~ ^[0-9]+$ ]] && (( id > 0 && id < rate / 2 )) || { echo "not a playable id: $id" >&2; return 1; }
    args+=(synth 1 sine "$id" :)
  done < "$1"
  unset 'args[${#args[@]}-1]'
  sox -n -r $rate -c 1 -e floating-point -b 32 "$2" "${args[@]}"
}

folds() {
  local seconds=$(( $(soxi -s "$1") / rate )) k=0
  while (( (1 << k) < seconds )); do k=$(( k + 1 )); done
  echo $k
}

fold() {
  local song=$1 dir=$2 k i
  k=$(folds "$song")
  sox "$song" -e floating-point -b 32 "$dir/fold-0.wav" vol "$(awk -v k="$k" 'BEGIN { printf "%.17g", 2 ^ -k }')"
  sox "$dir/fold-0.wav" "$dir/chord-0.wav" trim 0 1
  for (( i = 0; i < k; i++ )); do
    sox -m -v 1 "$dir/fold-$i.wav" -v 1 "|sox '$dir/fold-$i.wav' -p trim $(( 1 << i ))" \
      -e floating-point -b 32 "$dir/fold-$(( i + 1 )).wav"
    rm "$dir/fold-$i.wav"
    sox "$dir/fold-$(( i + 1 )).wav" "$dir/chord-$(( i + 1 )).wav" trim 0 1
  done
  rm "$dir/fold-$k.wav"
  cp "$dir/chord-$k.wav" "$dir/chord.wav"
  sox -n -r $rate -c 1 -e floating-point -b 32 "$dir/tuning.wav" synth 1 sine $(( rate / 4 )) \
    vol "$(awk -v k="$k" 'BEGIN { printf "%.17g", 2 ^ -k }')"
}

spectrum() {
  sox "$1" -n stat -freq 2>&1 | awk 'NF == 2 && $1 ~ /^[0-9]+\.0+$/ && $2 ~ /^[0-9.e+-]+$/ { printf "%d %s\n", $1, $2 }'
}

loudest() {
  spectrum "$1/chord.wav" | sort -k2,2gr -k1,1n | awk -v n="$2" 'NR <= n { print $1 }'
}

faintest() {
  local lone
  lone=$(spectrum "$1/tuning.wav" | sort -k2,2gr | awk 'NR == 1 { p = $2 } END { print p }')
  spectrum "$1/chord.wav" | awk -v floor="$lone" '$2 > floor / 4' | sort -k2,2g -k1,1n | awk -v n="$2" 'NR <= n { print $1 }'
}

multiply() {
  local dir=$1 a=$2 b=$3 c=$4
  sox -n -r "$a" -c 1 -t raw -e signed -b 8 "$dir/product.raw" synth "$b" sine 1
  sox -r 1 -c 1 -t raw -e signed -b 8 "$dir/product.raw" -n rate "$c" stat 2>&1 | awk '/^Samples read/ { print $3 }'
}
