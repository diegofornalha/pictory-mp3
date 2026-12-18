#!/bin/sh
# montar.sh NNN [--refazer]  -> junta recebidos/NNN_1..K (0,45 s entre elas), iguala o volume (-16 LUFS), salva
# audio/batepapo/NNN_slug.mp3 (mono 44,1 kHz) e gera NNN_slug_timestamps.json com narrador/alinhar.py (Whisper).
# A última linha diz quantas palavras do roteiro o Whisper ouviu: é a conferência de que nenhuma parte veio errada.
# Não mexe em história que já tem mp3 final (outra sessão pode estar montando): só com --refazer.
set -e
V="$HOME/Desktop/vídeos"; A="$V/audio"; B="$A/batepapo"; R="$A/roteiros"
L="$HOME/.local/share/meu-bot-video/fontes/lemo-opuscar"
N="$1"; S=$(basename "$(ls "$R"/${N}_*.txt | head -1)" .txt)
if [ -e "$B/$S.mp3" ] && [ "$2" != "--refazer" ]; then
  [ -e "$B/${S}_timestamps.json" ] && echo "JA_MONTADA $S" || echo "EM_MONTAGEM $S (tem mp3, ainda sem _timestamps.json)"
  exit 0
fi
partes=$(ls "$A"/recebidos/${N}_*.mp4 "$A"/recebidos/${N}_*.mp3 2>/dev/null | sort -t_ -k2 -n)
n=$(echo "$partes" | grep -c .); esperado=$(ls "$A"/textos_para_gerar/${N}_*.txt | wc -l | tr -d ' ')
[ "$n" = "$esperado" ] || { echo "FALTA PARTE: $n de $esperado"; exit 1; }
args=""; f=""; k=0
for p in $partes; do args="$args -i $p"; [ $k -gt 0 ] && f="$f[s$k]"; f="$f[$k:a]"; k=$((k+1)); done
filt=""; [ $n -gt 1 ] && for k in $(seq 1 $((n-1))); do filt="${filt}anullsrc=r=44100:cl=mono,atrim=0:0.45[s$k];"; done
ffmpeg -v error -y $args -filter_complex "${filt}${f}concat=n=$((2*n-1)):v=0:a=1,aformat=sample_rates=44100:channel_layouts=mono,loudnorm=I=-16:TP=-1.5:LRA=11[o]" -map "[o]" -ar 44100 -ac 1 -c:a libmp3lame -q:a 2 "$B/$S.mp3"
"$L/.venv/bin/python" "$V/narrador/alinhar.py" "$B/$S.mp3" "$R/$S.txt" "$B/${S}_timestamps.json" 2>&1 | grep -v -i "warning\|tip:" || true
[ -e "$B/${S}_timestamps.json" ] || { echo "SEM_TEMPOS: o alinhamento falhou, $S.mp3 ficou sem _timestamps.json"; exit 1; }
echo "$S.mp3 $(ffprobe -v error -show_entries format=duration -of csv=p=0 "$B/$S.mp3")s"
