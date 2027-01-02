"""Mete Mis turnos dentro del APK con el pegamento Android (guardar archivos, atrás, barras, avisos nativos)."""
s=open('../src/turnos.html').read()
def rep(a,b):
    global s
    assert s.count(a)==1,a[:70]; s=s.replace(a,b)
rep('<link rel="preconnect" href="https://fonts.googleapis.com">\n<link href="https://fonts.googleapis.com/css2?family=Inter+Tight:wght@600;700&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">\n','')
rep("async function saveFile(name,text,mime){","async function saveFile(name,text,mime){if(window.Android&&Android.saveAs){try{const b64=btoa(unescape(encodeURIComponent(text)));window.__saved=ok=>toast(ok?'Guardado: '+name:'No se ha guardado.');Android.saveAs(name,b64,mime);return true}catch(e){}}")
rep("if(c==='unavailable')return 'La sincronización directa solo funciona dentro de la app en Claude. Aquí usa «Exportar .ics».';",
    "if(c==='unavailable')return window.Android?'En la app del móvil, añade cada turno con «Añadir a Google Calendar» (en Editar) o usa «Exportar .ics». La sincronización de un toque está en la versión de Claude.':'La sincronización directa solo funciona dentro de la app en Claude. Aquí usa «Exportar .ics».';")
extra=r"""
/* ---------- Android ---------- */
window.__back=function(){if(askX()||imOff()||noteOff()||dayMenuX())return true;if(!$('ov').hidden){sheetBack();return true}if(resBack())return true;if(V.tab!=='mes'){setTab('mes');return true}if(V.mode){setMode('');return true}return false};
function nativeBars(){try{if(!(window.Android&&Android.bar))return;const dark=matchMedia('(prefers-color-scheme: dark)').matches;Android.bar('#3d4650',dark?'#1d2226':'#ffffff',dark?0:0x10)}catch(e){}}
let _ns='';function nativeSched(){try{if(!(window.Android&&Android.schedule))return;const L=[],m=+S.cfg.grem,now=Date.now();
  if(m>0){const end=now+40*864e5;for(const k of Object.keys(S.days).sort()){for(const s of workS(k)){const t=times(k,s);if(!t)continue;const at=t[0].getTime()-m*60000;if(at>now&&at<end)L.push({t:at,k:'turno',title:'Turno: '+s.name,text:'Empieza a las '+s.start+(s.end?' · termina a las '+s.end:'')})}}}
  {const e2=now+40*864e5;for(const k of Object.keys(S.days)){const d=S.days[k];dayNotes(d).forEach(n=>(n.al||[]).forEach(a=>{let at=new Date(k+'T'+a).getTime();if(n.b&&at<=now){const y=new Date().getFullYear();for(const q of[y,y+1]){const z=new Date(q+k.slice(4)+'T'+a).getTime();if(z>now){at=z;break}}}if(at>now&&at<e2)L.push({t:at,k:'turno',title:n.b?'🎂 Hoy es el cumpleaños':'⏰ Nota del '+kd(k).toLocaleDateString('es-ES',{day:'numeric',month:'short'}),text:(n.t||'Recordatorio')+' · '+a})}))}}
  L.sort((a,b)=>a.t-b.t);const j=JSON.stringify(L.slice(0,55));if(j!==_ns){_ns=j;Android.schedule(j)}}catch(e){}}
if(window.Android){applyTheme();matchMedia('(prefers-color-scheme: dark)').addEventListener('change',()=>applyTheme());
  
  const _save=save;}
"""
rep("renderPal();render();wxLoad();", extra+"renderPal();render();nativeSched();wxLoad();")
# reprogramar avisos tras cada guardado
rep("function save(mk){\n  persist();if(bkHas())","function save(mk){\n  clearTimeout(window.__nt);window.__nt=setTimeout(()=>{try{nativeSched()}catch(e){}},300);\n  persist();if(bkHas())")
# textos de ajustes en Android
s=s.replace('<script>\n{','<script>window.__APPV={code:88,name:"7.0"};</script>\n<script>\n{',1)
open('app/assets/www/index.html','w').write(s)
print('ok')
