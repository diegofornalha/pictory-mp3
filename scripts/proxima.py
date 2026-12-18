#!/usr/bin/env python3
"""proxima.py [NNN_K]  -> imprime a parte pendente, o texto para o nav_digitar e o JS pronto para o nav_js.
Sem argumento, pega a primeira parte de textos_para_gerar/ que ainda não tem arquivo em recebidos/."""
import glob, os, sys
A = os.path.expanduser("~/Desktop/vídeos/audio")
H = os.path.dirname(os.path.abspath(__file__))
def feito(b): return any(os.path.exists(f"{A}/recebidos/{b}.{e}") for e in ("mp3", "mp4"))
def chave(p): n, k = os.path.basename(p)[:-4].split("_"); return (int(n), int(k))
txts = sorted(glob.glob(f"{A}/textos_para_gerar/*_*.txt"), key=chave)
if len(sys.argv) > 1: b = sys.argv[1]
else:
    pend = [os.path.basename(t)[:-4] for t in txts if not feito(os.path.basename(t)[:-4])]
    if not pend: print("NADA_PENDENTE"); sys.exit(0)
    b = pend[0]
# Uma linha só, sem espaço duplo nas pontas: é assim que o texto fica na cena, e é assim que gerar.js o confere.
txt = " ".join(open(f"{A}/textos_para_gerar/{b}.txt", encoding="utf-8").read().split("\n")).strip()
u = txt.encode("utf-16-le"); cod = [int.from_bytes(u[i:i + 2], "little") for i in range(0, len(u), 2)]
soma = 0
for i, c in enumerate(cod): soma = (soma + c * (i % 7 + 1)) % 1000003
print(f"PARTE {b} ({len(cod)} caracteres, ~{len(cod) / 200:.1f} créditos)")
print('--- TEXTO: passe inteiro como `texto` no nav_digitar, com seletor [data-slate-editor="true"] ---')
print(txt)
print("--- JS: passe inteiro como `codigo` no nav_js, depois do nav_digitar ---")
print(open(f"{H}/gerar.js", encoding="utf-8").read().replace("__N__", str(len(cod))).replace("__SOMA__", str(soma)))
