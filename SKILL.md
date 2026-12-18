---
name: pictory-mp3
description: Narra as histórias bíblicas sem mp3 no Motion Studio do Pictory pelo navegador do meu-bot, voz Gustavo Barros (Premium, português do Brasil), parte por parte, salva em ~/Desktop/vídeos/audio/recebidos/NNN_K.mp3 e monta o mp3 final com os tempos em audio/batepapo/. Para quando os créditos acabam e avisa. Use quando pedirem para gerar, retomar ou continuar as narrações/áudios no Pictory, "gera no Pictory", "continua as partes", ou para montar o mp3 final de uma história a partir das partes ("monta a 155", "o que falta montar?").
---

# Narrar histórias no Pictory (Motion Studio) e montar o mp3

## Combinado com a pessoa
- **Voz:** Gustavo Barros (Premium · Brazilian · male). Não é o Lucas do json2video, que narra as histórias até a 151:
  quem pede esta skill já aceitou a troca de narrador. Não gere com outra voz sem perguntar.
- **Textos:** `~/Desktop/vídeos/audio/textos_para_gerar/NNN_K.txt`, um por parte (até 680 caracteres).
- **Saída:** `~/Desktop/vídeos/audio/recebidos/NNN_K.mp3`, com o mesmo nome do texto. O mp3 do Pictory já vem mono a
  44,1 kHz; o `baixar.sh` só converte se vier diferente.
- **Créditos:** voz Premium custa cerca de 4,5 créditos por minuto (≈ caracteres ÷ 200; uma parte cheia sai por ~3,4).
  **Quando não houver créditos para a próxima parte, pare numa história completa e avise** quantos restam, o que ficou
  pronto e o que falta. Não mexa em plano nem em compra de créditos.
- Ao terminar ou parar, avisar sem esperar pergunta.

## O projeto no Pictory
Tudo acontece num projeto só do Motion Studio (`app.pictory.ai/motion-studio/<id>`), com **uma cena** e a voz Gustavo
Barros **aplicada**. A cada parte troca-se o texto dessa cena e gera-se a voz de novo; o vídeo nunca é gerado
("Generate video" não é para clicar). O projeto usado até aqui chama-se "Daniel e a virada em Judá".

Se o projeto não existir (outra conta, projeto apagado), ele foi criado assim, à mão: em `app.pictory.ai/video-agent`
pedir um vídeo vertical qualquer com um texto curto, abrir o resultado no Motion Studio, apagar as cenas até sobrar uma
e, em Audio › Voiceover, filtro Portuguese, usar "Generate and apply" na voz Gustavo Barros. Avise a pessoa antes: isso
gasta créditos e depende do que a conta dela libera.

## Antes de começar
1. Anuncie com `nota` do meu-bot-staging.
2. `janela_abrir maquina=local` e `pagina_abrir pagina=navegador`. Com a janela do app atrás de outra, a página anda
   devagar e as chamadas estouram o tempo.
3. `nav_abas`: ache a aba em `app.pictory.ai/motion-studio/…` (a pessoa costuma indicar qual). Use sempre `aba=N`.
4. `python3 -I ~/.claude/skills/pictory-mp3/scripts/status.py`: partes prontas, o que falta gerar, créditos estimados,
   ritmo suspeito e o que falta montar.

## Ciclo de uma parte
Todos os scripts estão em `~/.claude/skills/pictory-mp3/scripts/`.
1. `python3 -I proxima.py`: a 1ª linha diz a parte (`PARTE 152_1 …, ~3.0 créditos`); depois vêm o TEXTO e o JS. Para
   uma parte específica, `proxima.py 152_2`.
2. `nav_digitar aba=N seletor='[data-slate-editor="true"]' texto=<o TEXTO inteiro>`. **Só a digitação de verdade
   salva o texto na cena.** Escrever pela página (`execCommand`, eventos) muda o que se vê, mas o Pictory volta ao texto
   antigo e a voz sai com ele. Se der "nada com o seletor", clique em "Story" (`nav_clicar texto=Story`) e tente de novo.
3. `nav_js aba=N codigo=<o JS inteiro>`. Ele confere que o texto ficou salvo (tamanho e soma), que há uma cena só e
   que a voz aplicada é a certa, clica em "Apply Changes", escolhe "The entire script" e "Generate voiceover".
   - `GERANDO … ~1.43 créditos`: pedido feito, siga para o passo 4.
   - `TEXTO_NAO_SALVO`: o texto da cena não é o da parte. Refaça o passo 2; nada foi gasto.
   - `JA_APLICADA … | URL`: a cena já tinha este texto e a voz atual é dele. Só baixe (passo 5).
   - `SEM_CREDITOS`: pare e avise.
   - `VOZ_ERRADA`, `SEM_VOZ_APLICADA`, `CENAS n`, `PAGINA_ERRADA`, `DIALOGO_DIFERENTE`: pare e olhe com `nav_print`.
     Não gere com outra voz nem apague cena sem perguntar.
4. Espere uns 15 s (`sleep 15` no Bash) e rode `aguardar.js` (`(0,eval)(sessionStorage.__pmp)`) no `nav_js`. Ele só
   olha e responde na hora:
   - `OK cred A -> B | URL`: pronto.
   - `PENDENTE`: ainda gerando; espere mais 10 s e rode de novo. **Não gere de novo**, senão gasta em dobro.
   - `DIALOGO …`: o Pictory abriu um aviso (falta de créditos, erro). Leia, pare e avise.
5. `sh baixar.sh NNN_K URL`: salva em recebidos/ e mostra o ritmo. O normal do Gustavo é 12 a 18 car/s; acima disso a
   narração provavelmente cortou, então refaça a parte. Lista de nomes e reticências deixam o ritmo mais lento. Na
   dúvida, `sh ouvir.sh NNN_K` mostra o que foi narrado.
6. Antes de cada parte, compare os créditos (`cred … -> B`) com o custo da próxima. Se não der, pare.

Para refazer uma parte cuja voz saiu ruim com o texto certo: clique em "Regenerate voiceover" no cartão da voz
(`nav_clicar`), depois `aguardar.js` e `baixar.sh`. "Regenerate voiceover" narra o texto **salvo**: nunca o use logo
depois de trocar o texto sem o passo 3 ter passado, ou sai a parte anterior de novo e os créditos vão junto.

Dicas: mantenha cada `nav_js` curto (o `gerar.js` leva uns 5 a 10 s), pois a chamada desiste se demorar. Dê um update
curto à pessoa a cada história ou duas.

## Montar o mp3 final
`sh montar.sh NNN` junta as partes com 0,45 s entre elas, iguala o volume em −16 LUFS e gera
`audio/batepapo/NNN_slug.mp3` (mono, 44,1 kHz) e o `NNN_slug_timestamps.json`, com `narrador/alinhar.py` (Whisper).
- A última linha do alinhamento diz quantas palavras do roteiro o Whisper ouviu ("N casadas … (76%)"). É a
  conferência de que nenhuma parte veio errada, trocada ou cortada. O normal das histórias de duas ou três partes é
  74% a 79% (o texto é coloquial e o Whisper troca palavras); história de uma parte só sai mais baixo (a 156 deu 62%).
  Bem abaixo disso, tire a dúvida com `sh ouvir.sh NNN_K`, que mostra o texto esperado e o que o Whisper ouve na parte.
- Não use o `alinhar.py` numa parte solta para conferir: com o áudio certo da 152_3 ele casou só 11%.
- O Whisper é lento com a máquina ocupada (vários minutos por história). Rode em segundo plano, uma história por vez.
- `JA_MONTADA` / `EM_MONTAGEM`: a história já tem mp3 final, feito ou sendo feito por outra sessão. O script não mexe;
  `sh montar.sh NNN --refazer` só se a pessoa pedir ou se o mp3 ficou sem `_timestamps.json` e ninguém mais está
  montando (`ps` mostra `alinhar.py`).
- `status.py` lista o que falta montar e o que ficou sem tempos.

## Outras etapas (só se pedirem)
- **Novas histórias:** `python3 -I partir.py NNN …` corta `audio/roteiros/NNN_slug.txt` em partes de ≤680 caracteres
  (fim de frase, ou vírgula se a frase for longa) e grava em `textos_para_gerar/`. Não sobrescreve.
