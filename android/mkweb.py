"""Mete Mis turnos dentro del APK con el pegamento Android (guardar archivos, atrás, barras, avisos nativos)."""
s=open('../src/turnos.html').read()
def rep(a,b):
    global s
    assert s.count(a)==1,a[:70]; s=s.replace(a,b)
rep('<link rel="preconnect" href="https://fonts.googleapis.com">\n<link href="https://fonts.googleapis.com/css2?family=Inter+Tight:wght@600;700&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">\n','')
rep("async function saveFile(name,text,mime){","async function saveFile(name,text,mime){if(window.Android&&Android.saveAs){try{const b64=btoa(unescape(encodeURIComponent(text)));window.__saved=ok=>{$('expMsg').textContent=ok?'Guardado: '+name:'No se ha guardado.'};Android.saveAs(name,b64,mime);return true}catch(e){}}")
rep("if(c==='unavailable')return 'La sincronización directa solo funciona dentro de la app en Claude. Aquí usa «Exportar .ics».';",
    "if(c==='unavailable')return window.Android?'En la app del móvil, añade cada turno con «Añadir a Google Calendar» (en Editar) o usa «Exportar .ics». La sincronización de un toque está en la versión de Claude.':'La sincronización directa solo funciona dentro de la app en Claude. Aquí usa «Exportar .ics».';")
extra=r"""
/* ---------- Android ---------- */
window.__back=function(){if(!$('ov').hidden){close();return true}if(V.tab!=='mes'){setTab('mes');return true}return false};
function nativeBars(){try{if(!(window.Android&&Android.bar))return;const dark=matchMedia('(prefers-color-scheme: dark)').matches;Android.bar('#3d4650',dark?'#1d2226':'#ffffff',dark?0:0x10)}catch(e){}}
let _ns='';function nativeSched(){try{if(!(window.Android&&Android.schedule))return;const L=[],m=+S.cfg.grem,now=Date.now();
  if(m>0){const end=now+40*864e5;for(const k of Object.keys(S.days).sort()){for(const id of S.days[k].s||[]){const s=sh(id),t=s&&times(k,s);if(!t)continue;const at=t[0].getTime()-m*60000;if(at>now&&at<end)L.push({t:at,k:'turno',title:'Turno: '+s.name,text:'Empieza a las '+s.start+(s.end?' · termina a las '+s.end:'')})}}}
  {const e2=now+40*864e5;for(const k of Object.keys(S.days)){const d=S.days[k];dayNotes(d).forEach(n=>(n.al||[]).forEach(a=>{const at=new Date(k+'T'+a).getTime();if(at>now&&at<e2)L.push({t:at,k:'turno',title:'⏰ Nota del '+kd(k).toLocaleDateString('es-ES',{day:'numeric',month:'short'}),text:(n.t||'Recordatorio')+' · '+a})}))}}
  L.sort((a,b)=>a.t-b.t);const j=JSON.stringify(L.slice(0,55));if(j!==_ns){_ns=j;Android.schedule(j)}}catch(e){}}
if(window.Android){applyTheme();matchMedia('(prefers-color-scheme: dark)').addEventListener('change',()=>applyTheme());
  
  const _save=save;}
"""
rep("renderPal();render();wxLoad();", extra+"renderPal();render();nativeSched();wxLoad();")
# reprogramar avisos tras cada guardado
rep("function save(mk){\n  try{localStorage.setItem(LK,JSON.stringify(S))}catch(e){}","function save(mk){\n  try{localStorage.setItem(LK,JSON.stringify(S))}catch(e){}\n  setTimeout(()=>{try{nativeSched()}catch(e){}},300);")
# textos de ajustes en Android
rep("Aviso en el móvil antes de cada turno</span>","Aviso en el móvil antes de cada turno</span>${window.Android?'<small class=\"muted\" style=\"display:block\">En la app del móvil el aviso lo da el propio teléfono.</small>':''}")
s=s.replace('<script>\n{','<script>window.__APPV={code:42,name:"4.11"};</script>\n<script>\n{',1)
open('app/assets/www/index.html','w').write(s)
print('ok')
