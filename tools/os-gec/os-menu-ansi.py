import sys, os, termios, tty, select
LANGS = {
 'tr': ("OS SECIMI", "Gecmek istediginiz sistemi secin", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Yedek al","Yedek geri yukle","Cikis"], "Tamam", "Iptal"),
 'en': ("OS SELECTION", "Select system to switch to", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restore backup","Exit"], "OK", "Cancel"),
 'es': ("SELECCION DE SO", "Elige el sistema", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Copia de seguridad","Restaurar copia","Salir"], "Aceptar", "Cancelar"),
 'pt': ("SELECAO DE SO", "Escolha o sistema", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restaurar backup","Sair"], "OK", "Cancelar"),
}
lang='tr'; cur={'darkos':0,'amber':1,'rocknix':2,'batocera':3}.get(sys.argv[1] if len(sys.argv)>1 else '',-1)
sel=0 if cur!=0 else 1; ok=False; sub=False; confirm=False; sd3=len(sys.argv)>2 and sys.argv[2]=='1'; sd2=len(sys.argv)>4 and sys.argv[4]=='1'; info=sys.argv[3] if len(sys.argv)>3 else ''
fd=sys.stdin.fileno(); old=termios.tcgetattr(fd)
_prev=''; _sig=None
def draw():
    global _prev, _sig
    try: cols,rows=os.get_terminal_size(fd)
    except Exception: cols,rows=45,19
    W=min(45,cols); H=min(19,rows)
    sig=(lang,sub,confirm,info,cols,rows)
    title,prompt,items,oktxt,canceltxt=LANGS[lang]
    if sub:
        title={'tr':'YEDEK ALMA','en':'BACKUP','es':'COPIA DE SEGURIDAD','pt':'BACKUP'}[lang]
        canceltxt={'tr':'Ana Menu','en':'Main Menu','es':'Principal','pt':'Principal'}[lang]
        prompt={'tr':'Yedek alinacak karti secin','en':'Select card for backup','es':'Elige la tarjeta','pt':'Escolha o cartao'}[lang]
        items=["SD1","SD2","SD3"]
    out=["\x1b[?25l\x1b[44m"]
    if sig!=_sig:
        # ekran degisti (dil/yedek/onay): tum ekrani mavi doldur, eski yazi kalmasin
        for r in range(1,rows+1): out.append(f"\x1b[{r};1H\x1b[44m"+" "*cols)
        _sig=sig
    if confirm:
        out.append("\x1b[1;1H"+"+"+"-"*(W-2)+"+")
        for r in range(2,H): out.append(f"\x1b[{r};1H|\x1b[{r};{W}H|")
        out.append(f"\x1b[{H};1H"+"+"+"-"*(W-2)+"+")
        q={'tr':'Yedegi geri yuklemek istediginizden','en':'Are you sure you want to','es':'Seguro que quieres','pt':'Tem certeza que quer'}[lang]
        q2={'tr':'emin misiniz?','en':'restore the backup?','es':'restaurar la copia?','pt':'restaurar o backup?'}[lang]
        out.append(f"\x1b[8;{(45-len(q))//2}H\x1b[1;37m{q}\x1b[0m\x1b[44m")
        out.append(f"\x1b[9;{(45-len(q2))//2}H\x1b[1;37m{q2}\x1b[0m\x1b[44m")
        yes={'tr':'Evet','en':'Yes','es':'Si','pt':'Sim'}[lang]; no={'tr':'Hayir','en':'No','es':'No','pt':'Nao'}[lang]
        out.append(f"\x1b[12;12H\x1b[1;{'33;46' if ok else '37'}m< {yes} >\x1b[0m\x1b[44m")
        out.append(f"\x1b[12;27H\x1b[1;{'37' if ok else '33;46'}m< {no} >\x1b[0m\x1b[44m")
        _cur="".join(out)
        if _cur!=_prev: sys.stdout.write("\x1b[?2026h"+_cur+"\x1b[?2026l"); sys.stdout.flush(); _prev=_cur
        return
    out.append("\x1b[1;1H"+"+"+"-"*(W-2)+"+")
    for r in range(2,H): out.append(f"\x1b[{r};1H|\x1b[{r};{W}H|")
    out.append(f"\x1b[{H};1H"+"+"+"-"*(W-2)+"+")
    def c(r,t,col="37"): out.append(f"\x1b[{r};2H\x1b[44m"+" "*(W-2)+f"\x1b[{r};{(W-len(t))//2}H\x1b[1;{col}m{t}\x1b[0m\x1b[44m")
    c(2,title); out.append(f"\x1b[3;2H\x1b[44m"+" "*(W-2)+f"\x1b[3;{(W-len(prompt))//2+1}H\x1b[1;37m{prompt}\x1b[0m\x1b[44m")
    if cur>=0: c(4,{'tr':'Mevcut sistem','en':'Current system','es':'Sistema actual','pt':'Sistema atual'}[lang]+': '+LANGS[lang][2][cur],"33")
    if sub and info: c(5,info)
    for i,it in enumerate(items):
        tag=str(i+1) if (sub or i<4) else ("B" if i==4 else "R" if i==5 else "X")
        label=f" {tag}  {it} "
        row=6+i+(1 if (i>=4 and not sub) else 0)
        dis=(i==cur and not sub) or (sub and ((i==1 and not sd2) or (i==2 and not sd3)))
        col="33;46" if i==sel else ("36" if dis else "37")
        out.append(f"\x1b[{row};2H\x1b[44m"+" "*(W-2)+f"\x1b[{row};18H\x1b[1;{col}m{label}\x1b[0m\x1b[44m")
    out.append(f"\x1b[14;2H\x1b[44m"+" "*(W-2)+f"\x1b[14;7H\x1b[1;{'33;46' if ok else '37'}m< {oktxt} >\x1b[0m\x1b[44m")
    out.append(f"\x1b[14;32H\x1b[1;{'37' if ok else '33;46'}m<{canceltxt}>\x1b[0m\x1b[44m")
    names={'tr':"B-Ingilizce  X-Ispanyolca  Y-Portekizce",'en':"A-Turkish  X-Spanish  Y-Portuguese",'es':"A-Turco  B-Ingles  Y-Portugues",'pt':"A-Turco  B-Ingles  X-Espanhol"}[lang]
    c(15,names); c(16,{'tr':"Start ile seciniz",'en':"Press Start to select",'es':"Pulsa Start para elegir",'pt':"Pressione Start para escolher"}[lang])
    _cur="".join(out)
    if _cur!=_prev: sys.stdout.write("\x1b[?2026h"+_cur+"\x1b[?2026l"); sys.stdout.flush(); _prev=_cur
try:
    tty.setraw(fd)
    while True:
        draw()
        k=os.read(fd,1).decode(errors='ignore')
        if k=='\x1b':
            r,_,_=select.select([fd],[],[],0.3)
            if not r:
                if confirm: confirm=False; sel=5; ok=False; continue
                if sub: sub=False; sel=4; continue
                result=6; break
            k2=os.read(fd,2).decode(errors='ignore')
            items=["SD1","SD2","SD3"] if sub else LANGS[lang][2]
            if k2=='[B':
                sel=(sel+1)%len(items)
                while (sel==cur and not sub) or (sub and ((sel==1 and not sd2) or (sel==2 and not sd3))): sel=(sel+1)%len(items)
            elif k2=='[A':
                sel=(sel-1)%len(items)
                while (sel==cur and not sub) or (sub and ((sel==1 and not sd2) or (sel==2 and not sd3))): sel=(sel-1)%len(items)
            elif k2 in ('[C','[D'): ok=not ok
        elif k in ('\r','\n'):
            r,_,_=select.select([fd],[],[],0.3)
            if r and os.read(fd,1)==b'\x1b': result=6; break
            if confirm:
                if ok: result=5; break
                confirm=False; sel=5; ok=False; continue
            if not ok:
                if sub: sub=False; sel=4; ok=False
                continue
            if sub: result=10+sel; break
            if sel==4: sub=True; sel=1 if sd2 else 0; ok=False; continue
            if sel==5 and not confirm: confirm=True; ok=False; continue
            result=sel; break
        elif k in 'aA': lang='tr'; _prev=''; _sig=None
        elif k in 'bB': lang='en'; _prev=''; _sig=None
        elif k in 'xX': lang='es'; _prev=''; _sig=None
        elif k in 'yY': lang='pt'; _prev=''; _sig=None
finally:
    termios.tcsetattr(fd,termios.TCSADRAIN,old)
    sys.stdout.write("\x1b[0m\x1b[2J\x1b[H\x1b[?25h"); sys.stdout.flush()
open('/tmp/os-choice.txt','w').write(f"{result} {lang}")
print(result,lang)
