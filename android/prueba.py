"""Prueba en un Android emulado: despertador con el móvil bloqueado, posponer, parar, respaldo, radio y tele."""
import json,os,re,subprocess,sys,time
import websocket
PK='com.alex.misturnos';R=[];os.makedirs('capturas',exist_ok=True);LOG=[]
def adb(*a,b=False,t=60):
    r=subprocess.run(['adb',*a],capture_output=True,timeout=t);return r.stdout if b else (r.stdout+r.stderr).decode(errors='replace')
sh=lambda c:adb('shell',c)
def ok(n,c,x=''):
    R.append(bool(c));l=('OK  ' if c else 'MAL ')+n+('' if c else '  '+str(x)[:600]);LOG.append(l);print(l,flush=True)
def foto(n):open(f'capturas/{n}.png','wb').write(adb('exec-out','screencap','-p',b=True))
def vivo(n):
    d=adb('devices');print('  [',n,']','emulator-5554\tdevice' in d,flush=True)
class Web:
    def __init__(s):
        for _ in range(40):
            m=re.findall(r'webview_devtools_remote_\d+',sh('cat /proc/net/unix'))
            if m:break
            if _ in(12,26):foto('0-arranque');sh(f'am start -n {PK}/.MainActivity')
            time.sleep(2)
        if not m:print(sh('logcat -d | grep -iE "misturnos|AndroidRuntime|chromium" | tail -60'));print(top())
        adb('forward','tcp:9333','localabstract:'+m[-1]);import urllib.request
        for _ in range(20):
            try:
                L=json.loads(urllib.request.urlopen('http://127.0.0.1:9333/json').read());u=[x for x in L if 'index.html' in x['url']][0]['webSocketDebuggerUrl'];break
            except Exception:time.sleep(1)
        s.w=websocket.create_connection(u,suppress_origin=True,timeout=40);s.i=0
    def ev(s,js):
        s.i+=1;s.w.send(json.dumps({'id':s.i,'method':'Runtime.evaluate','params':{'expression':js,'awaitPromise':True,'returnByValue':True}}))
        while True:
            r=json.loads(s.w.recv())
            if r.get('id')==s.i:
                q=r['result'];return q['result'].get('value') if 'exceptionDetails' not in q else 'ERR '+json.dumps(q['exceptionDetails'])[:400]
def tap(txt):
    for _ in range(8):
        sh('uiautomator dump /sdcard/u.xml >/dev/null');x=sh('cat /sdcard/u.xml');m=re.search(r'text="[^"]*'+re.escape(txt)+r'[^"]*"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',x)
        if m:
            a=list(map(int,m.groups()));sh(f'input tap {(a[0]+a[2])//2} {(a[1]+a[3])//2}');return True
        time.sleep(1)
    return False
texto=lambda:(sh('uiautomator dump /sdcard/u.xml >/dev/null'),' | '.join(t for t in re.findall(r'text="([^"]+)"',sh('cat /sdcard/u.xml'))))[1]
top=lambda:sh("dumpsys activity activities | grep -E 'ResumedActivity' | head -3")
suena=lambda:[l for l in sh('dumpsys audio').split('\n') if 'state:started' in l and PK not in 'x' and ('USAGE_ALARM' in l or 'USAGE_MEDIA' in l)]
svc=lambda n:PK+'/.media.'+n in sh('dumpsys activity services '+PK)
def hasta(f,s,p=1):
    t=time.time()
    while time.time()-t<s:
        v=f()
        if v:return v
        time.sleep(p)
    return f()
def alarma(seg,src,**k):
    o=dict(t=int(sh('date +%s%3N').strip())+seg*1000,slot='Mañana',title='Turno de mañana',sub='Entras a las 07:45',src=src,snz=1,vib=True,ramp=True,vol=80);o.update(k);return o
tono={'k':'tono','name':'Amanecer','urls':['asset:///www/tonos/amanecer.mp3']}
print(adb('install','-g','prueba.apk',t=180))
sh('logcat -c');hasta(lambda:sh('getprop sys.boot_completed').strip()=='1',120);time.sleep(10);vivo('instalada');sh(f'monkey -p {PK} -c android.intent.category.LAUNCHER 1');time.sleep(12);vivo('abierta');w=Web()
ok('la página arranca con la parte nueva',w.ev('typeof Med+" "+!!document.getElementById("mmBtn")')=='object true',w.ev('typeof Med'))
inf=json.loads(w.ev('Med.wakeInfo()'));ok('permisos',inf.get('notif') and inf.get('exact') and inf.get('full'),inf)
w.ev('document.getElementById("mmBtn").click()');time.sleep(2);foto('1-alarma')
# 1. con el móvil bloqueado y la pantalla apagada
w.ev('Med.wakeSet('+json.dumps(json.dumps([alarma(35,tono)]))+')');ok('Android tiene la alarma puesta',json.loads(w.ev('Med.wakeInfo()'))['sys']>0)
sh('input keyevent 223');time.sleep(3);ok('pantalla apagada','Asleep' in sh('dumpsys power | grep mWakefulness=') or 'Dozing' in sh('dumpsys power | grep mWakefulness='))
ok('suena sola con el móvil bloqueado',hasta(lambda:svc('WakeSvc'),60));time.sleep(6)
ok('enciende la pantalla y se ve','Awake' in sh('dumpsys power | grep mWakefulness=') and 'WakeAct' in top(),top());ok('hay sonido por el canal de alarma',any('USAGE_ALARM' in l for l in suena()),suena());foto('2-sonando')
ok('textos','Turno de mañana' in texto() and 'Posponer 1 min' in texto(),texto())
ok('posponer',tap('Posponer') and hasta(lambda:not svc('WakeSvc'),8));ok('se calla',hasta(lambda:not any('USAGE_ALARM' in l for l in suena()),6),suena())
ok('vuelve a sonar al minuto',hasta(lambda:svc('WakeSvc'),80));time.sleep(4);ok('parar',tap('Parar') and hasta(lambda:not svc('WakeSvc'),8));sh('input keyevent 82');time.sleep(1)
# 2. emisora que no responde: tiene que sonar el tono
sh(f'monkey -p {PK} -c android.intent.category.LAUNCHER 1');time.sleep(3)
w.ev('Med.wakeSet('+json.dumps(json.dumps([alarma(12,{'k':'radio','name':'Emisora rota','urls':['https://no-existe.invalid/x.mp3','https://no-existe.invalid/y.m3u8']})]))+')')
ok('con la emisora caída suena el tono',hasta(lambda:svc('WakeSvc'),40) and hasta(lambda:any('USAGE_ALARM' in l for l in suena()),35),suena());time.sleep(2);ok('y lo explica','suena el tono' in texto(),texto());foto('3-respaldo');tap('Parar');time.sleep(2)
# 3. reinicio
w.ev('Med.wakeSet('+json.dumps(json.dumps([alarma(3000,tono)]))+')');adb('root');time.sleep(4);sh(f'am broadcast -a android.intent.action.BOOT_COMPLETED -p {PK}');time.sleep(2);ok('sigue puesta tras reiniciar',PK in sh("dumpsys alarm | grep -A2 -i 'next alarm clock' | head; dumpsys alarm | grep DESPERTAR | head -2") or 'DESPERTAR' in sh('dumpsys alarm'))
# 4. radio de verdad
sh(f'monkey -p {PK} -c android.intent.category.LAUNCHER 1');time.sleep(3);w=Web()
w.ev('document.getElementById("vMed").hidden&&document.getElementById("mmBtn").click()');time.sleep(1);w.ev('document.querySelector("[data-mm=radio]").click()')
hasta(lambda:w.ev('document.querySelectorAll(".mm-r").length')>0,60,2);w.ev('document.querySelector("[data-sec=\\"España\\"]").click()');time.sleep(3);n=w.ev('document.querySelectorAll(".mm-r").length');ok('emisoras cargadas de internet',n>8,n);print(str(w.ev('document.querySelector(".mm-b").innerText')).replace('\n',' ')[:500]);foto('4-radio')
buenas=0
for i in range(min(8,n or 0)):
    nm=w.ev(f'document.querySelectorAll(".mm-p b")[{i}].textContent');w.ev(f'document.querySelectorAll(".mm-p")[{i}].click()')
    st=hasta(lambda:(lambda s:s if s in('play','err') else None)(json.loads(w.ev('Med.radioInfo()'))['st']),25);print('   ',nm,st,json.loads(w.ev('Med.radioInfo()')).get('song'));buenas+=st=='play'
ok('suenan emisoras reales',buenas>=4,buenas);foto('5-radio-sonando')
sh('input keyevent 3');time.sleep(3);w.ev('0');ok('sigue sonando fuera de la app',any('USAGE_MEDIA' in l for l in suena()) or buenas==0,suena());sh('cmd statusbar expand-notifications');time.sleep(2);foto('6-notificacion');sh('cmd statusbar collapse');sh(f'monkey -p {PK} -c android.intent.category.LAUNCHER 1');time.sleep(2);w.ev('Med.radioCmd("stop",0)');time.sleep(2);ok('parar la radio',json.loads(w.ev('Med.radioInfo()'))['st']=='off')
# 5. tele de verdad
w.ev('document.querySelector("[data-mm=tv]").click()');hasta(lambda:w.ev('document.querySelectorAll(".mm-r").length')>0,40,2);time.sleep(2);foto('7-tele');n=w.ev('document.querySelectorAll(".mm-r").length');ok('canales cargados',n>10,n)
vista=0
for sec in('Nacionales','Informativos'):
    w.ev(f'document.querySelector("[data-sec=\\"{sec}\\"]").click()');time.sleep(1)
    for i in range(6):
        if w.ev(f'(document.querySelectorAll(".mm-p small")[{i}]||{{}}).textContent')=='Se abre en su web':continue
        nm=w.ev(f'(document.querySelectorAll(".mm-p b")[{i}]||{{}}).textContent');
        if not nm:break
        w.ev(f'document.querySelectorAll(".mm-p")[{i}].click()');r=hasta(lambda:any('USAGE_MEDIA' in l for l in suena()),22);time.sleep(2);print('   ',nm,bool(r));foto(f'8-tele-{sec[:3]}-{i}');vista+=bool(r);sh('input keyevent 4');time.sleep(2)
        if vista>=2:break
    if vista>=2:break
ok('se ve algún canal real',vista>=1,vista)
f=sh(f'logcat -d | grep -E "FATAL EXCEPTION|AndroidRuntime" | head -40');ok('sin cierres inesperados','FATAL' not in f,f)
print(sum(R),'/',len(R));open('capturas/resultado.txt','w').write('\n'.join(LOG)+f'\n{sum(R)} / {len(R)}\n'+f)
sys.exit(0 if all(R) else 1)
