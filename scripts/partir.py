#!/usr/bin/env python3
"""partir.py NNN [NNN ...]  -> corta audio/roteiros/NNN_slug.txt em partes de até 680 caracteres (menos de 1 min
de narração), sempre no fim de frase (ou em vírgula, se a frase for longa), e grava textos_para_gerar/NNN_K.txt.
Não sobrescreve partes que já existem."""
import glob, os, re, sys
A = os.path.expanduser("~/Desktop/vídeos/audio"); MAX = 680
os.makedirs(f"{A}/textos_para_gerar", exist_ok=True)
for num in sys.argv[1:]:
    f = glob.glob(f"{A}/roteiros/{num}_*.txt")[0]; t = open(f, encoding="utf-8").read().strip()
    sents = [s.strip() for s in re.findall(r'.+?(?:[.!?…]["”\']?(?=\s)|$)', t, flags=re.S) if s.strip()]
    parts, cur = [], ""
    for s in sents:
        for s2 in (re.split(r'(?<=[,;:])\s+', s) if len(s) > MAX else [s]):
            if cur and len(cur) + 1 + len(s2) > MAX: parts.append(cur); cur = s2
            else: cur = (cur + " " + s2).strip()
    if cur: parts.append(cur)
    assert " ".join(parts).split() == t.split(), num
    for k, p in enumerate(parts, 1):
        o = f"{A}/textos_para_gerar/{num}_{k}.txt"
        if not os.path.exists(o): open(o, "w", encoding="utf-8").write(p + "\n")
    print(num, [len(p) for p in parts])
