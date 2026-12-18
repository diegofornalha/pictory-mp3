#!/usr/bin/env python3
"""status.py -> quais partes já existem em recebidos/, o que falta gerar (e quantos créditos deve custar) e quais
histórias já têm o mp3 final e os tempos em batepapo/."""
import collections, glob, os, subprocess
A = os.path.expanduser("~/Desktop/vídeos/audio")
tot, ok = collections.Counter(), collections.Counter(); custo = 0.0; ruins = []
for t in glob.glob(f"{A}/textos_para_gerar/*_*.txt"):
    b = os.path.basename(t)[:-4]; n = b.split("_")[0]; tot[n] += 1
    c = len(open(t, encoding="utf-8").read().strip())
    f = next((f"{A}/recebidos/{b}.{e}" for e in ("mp3", "mp4") if os.path.exists(f"{A}/recebidos/{b}.{e}")), None)
    if f:
        ok[n] += 1
        d = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                           "-of", "csv=p=0", f]).strip())
        if not 12 <= c / d <= 19: ruins.append(f"{b} ({c/d:.1f} car/s)")
    else: custo += c / 200
ns = sorted(tot, key=int)
def final(n, sufixo):
    r = glob.glob(f"{A}/roteiros/{n}_*.txt")
    return bool(r) and os.path.exists(f"{A}/batepapo/{os.path.basename(r[0])[:-4]}{sufixo}")
completas = [n for n in ns if ok[n] == tot[n]]
print(f"partes prontas: {sum(ok.values())} de {sum(tot.values())}")
print("pela metade:", " ".join(n for n in ns if 0 < ok[n] < tot[n]) or "-")
print("sem áudio:", " ".join(n for n in ns if ok[n] == 0) or "-")
print("ritmo suspeito (pode ter cortado):", ", ".join(ruins) or "nenhum")
print(f"créditos estimados para o que falta gerar: ~{custo:.1f} (voz Premium, 4,5 por minuto)")
print("falta montar:", " ".join(n for n in completas if not final(n, ".mp3")) or "-")
print("montada sem tempos (_timestamps.json):",
      " ".join(n for n in completas if final(n, ".mp3") and not final(n, "_timestamps.json")) or "-")
