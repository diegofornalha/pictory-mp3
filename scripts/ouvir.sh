#!/bin/sh
# ouvir.sh NNN_K [NNN_K ...]  -> o que o Whisper ouve em cada parte de recebidos/ (sem dica do roteiro), logo abaixo
# do texto esperado. Serve para tirar a dúvida quando o ritmo ou a porcentagem da montagem saem estranhos.
# Também aceita o caminho de um áudio qualquer. É lento com a máquina ocupada: rode em segundo plano.
set -e
A="$HOME/Desktop/vídeos/audio"; L="$HOME/.local/share/meu-bot-video/fontes/lemo-opuscar"
for p in "$@"; do
  if [ -f "$p" ]; then f="$p"
  else f=$(ls "$A/recebidos/$p.mp3" "$A/recebidos/$p.mp4" 2>/dev/null | head -1); [ -n "$f" ] || { echo "$p: sem áudio em recebidos/"; continue; }
       echo "ESPERADO $p: $(cat "$A/textos_para_gerar/$p.txt")"; fi
  "$L/.venv/bin/python" -c "
import sys
from faster_whisper import WhisperModel
s, _ = WhisperModel('small', device='cpu', compute_type='int8').transcribe(sys.argv[1], language='pt')
print('OUVIDO  ', sys.argv[2] + ':', ' '.join(x.text.strip() for x in s))" "$f" "$(basename "$f")" 2>&1 | grep -v -i "warning\|tip:"
done
