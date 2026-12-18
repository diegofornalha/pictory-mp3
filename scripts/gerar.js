(async()=>{
// Gera a voz de UMA parte no Motion Studio do Pictory. O texto já foi digitado na cena pelo nav_digitar
// (seletor [data-slate-editor="true"]); aqui só se confere que ele ficou salvo e se manda gerar a voz.
// proxima.py preenche N e SOMA com o tamanho e a soma do texto da parte.
// Não espera a voz ficar pronta: com a janela do app atrás de outra, os temporizadores da página andam a 1 por
// segundo e a chamada estoura o tempo. Quem espera é o aguardar.js, que só olha e responde na hora.
const VOZ='Gustavo Barros', N=__N__, SOMA=__SOMA__;
const AUDIO=String.raw`[...document.querySelectorAll('audio')].map(x=>x.src).find(u=>/pictorycontent\.com\/.*\.mp3/.test(u))||''`;
const CRED=String.raw`[...document.querySelectorAll('button')].map(b=>b.textContent.trim()).find(t=>/^\d+(\.\d+)?$/.test(t))||'?'`;
sessionStorage.__pmp='(()=>{const a='+AUDIO+', a0=sessionStorage.__pma||"", c0=sessionStorage.__pmc||"?", c='+CRED+';'
 +'if(a&&a!==a0){const b=[...document.querySelectorAll("button")].find(x=>x.textContent.trim()==="Story"); b&&b.click(); return "OK cred "+c0+" -> "+c+" | "+a;}'
 +'const d=[...document.querySelectorAll("[role=dialog],[role=alertdialog]")].map(x=>x.innerText.trim()).filter(Boolean)[0];'
 +'if(d) return "DIALOGO cred="+c+" "+d.slice(0,300);'
 +'return "PENDENTE cred_antes="+c0+" agora="+c;})()';
const sl=ms=>new Promise(r=>setTimeout(r,ms));
const rot=b=>(b.getAttribute('aria-label')||b.title||b.textContent||'').trim();
const bt=t=>[...document.querySelectorAll('button')].find(b=>rot(b)===t);
if(!/\/motion-studio\//.test(location.pathname)) return 'PAGINA_ERRADA '+location.href;
// Fecha o editor e sai e volta da aba Story: texto que não foi salvo volta ao antigo aqui.
bt('Close scene editor')?.click(); await sl(500);
bt('Audio')?.click(); await sl(900); bt('Story')?.click(); await sl(900);
const cenas=[...document.querySelectorAll('[data-scene-card]')];
if(cenas.length!==1) return 'CENAS '+cenas.length;
const ed=cenas[0].querySelector('[data-slate-editor="true"]');
const t=(ed?ed.innerText:cenas[0].innerText.replace(/^Scene \d+\s*/,'')).replace(/\u00a0/g,' ').trim();
let s=0; for(let i=0;i<t.length;i++) s=(s+t.charCodeAt(i)*(i%7+1))%1000003;
if(t.length!==N||s!==SOMA) return 'TEXTO_NAO_SALVO na cena: '+t.length+' car, soma '+s+' | começa com: '+t.slice(0,60);
bt('Audio')?.click(); await sl(900);
if(!bt('Apply Changes')&&!bt('Regenerate voiceover')){ bt('Voiceover')?.click(); await sl(900); }
// Texto novo salvo: o cartão da voz aplicada troca "Applied" por "Apply Changes". É esse o botão que gera a voz.
const ab=bt('Apply Changes'), rb=bt('Regenerate voiceover');
const alvo=ab||rb; if(!alvo) return 'SEM_VOZ_APLICADA';
let card=alvo; for(let i=0;i<7&&!/, (fe)?male/.test(card.innerText||'');i++) card=card.parentElement;
const nome=(card.innerText||'').trim().split('\n')[0];
if(!nome.startsWith(VOZ)) return 'VOZ_ERRADA '+nome;
const atual=(0,eval)(AUDIO);
sessionStorage.__pma=atual;
if(!ab) return 'JA_APLICADA '+nome+' | o texto da cena já é o desta parte e a voz atual é dele | '+atual;
const c=(0,eval)(CRED), custo=N/200;
if(parseFloat(c)<custo+0.5) return 'SEM_CREDITOS cred='+c+' custo~'+custo.toFixed(1);
sessionStorage.__pmc=c;
ab.click();
// O Pictory pergunta o que regerar ("Voiceover update"): o roteiro inteiro, que aqui é a cena única.
let dlg=null; for(let i=0;i<4&&!dlg;i++){ await sl(700); dlg=[...document.querySelectorAll('[role=dialog],[role=alertdialog]')].find(x=>/Voiceover update/.test(x.innerText)); }
if(!dlg) return 'GERANDO '+nome+' cred_antes='+c+' (sem a pergunta "Voiceover update")';
const r=[...dlg.querySelectorAll('[role=radio]')].find(x=>/The entire script/.test(x.innerText));
const g=[...dlg.querySelectorAll('button')].find(b=>b.textContent.trim()==='Generate voiceover');
if(!r||!g) return 'DIALOGO_DIFERENTE '+dlg.innerText.slice(0,300);
r.click(); await sl(300);
const preco=(r.innerText.match(/([\d.]+) Credits/)||[])[1]||'?';
g.click();
return 'GERANDO '+nome+' ~'+preco+' créditos, cred_antes='+c;
})()
