#!/bin/sh
# baixar.sh NNN_K URL [PASTA]  -> salva ~/Desktop/vídeos/audio/recebidos/NNN_K.mp3 (mono, 44,1 kHz) e mostra a
# duração e o ritmo. Com PASTA, salva lá em vez de recebidos/ (para testar sem trocar a parte que já existe).
set -e
A="$HOME/Desktop/vídeos/audio"; D="${3:-$A/recebidos}"; mkdir -p "$D"
case "$2" in https://*.pictorycontent.com/*.mp3) ;; *) echo "URL estranha (esperado o mp3 do pictorycontent.com): $2"; exit 1;; esac
T="$D/.$1.baixando.mp3"
curl -sSfL -o "$T" "$2"
f=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate,channels -of csv=p=0 "$T")
if [ "$f" = "mp3,44100,1" ]; then mv "$T" "$D/$1.mp3"
else ffmpeg -v error -y -i "$T" -ar 44100 -ac 1 -c:a libmp3lame -q:a 2 "$D/$1.mp3"; rm -f "$T"; echo "convertido de $f"; fi
d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$D/$1.mp3")
c=$(python3 -I -c "import sys;print(len(open(sys.argv[1],encoding='utf-8').read().strip()))" "$A/textos_para_gerar/$1.txt")
echo "$1 -> $D/$1.mp3 ${d}s ${c} caracteres $(python3 -I -c "print(round($c/$d,1))") car/s (normal: 12-18)"
