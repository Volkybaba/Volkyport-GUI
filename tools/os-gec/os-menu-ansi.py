import sys, os, termios, tty, select
LANGS = {
 'tr': ("VOLKYQ4OS", "Lutfen yapmak istediginiz islemi secin!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Yedek al","Yedekten Geri Yukleme","SD1 Imgesi (32GB)","Cikis"], "Tamam", "Iptal"),
 'en': ("VOLKYQ4OS", "Please select what you want to do!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restore from Backup","SD1 Image (32GB)","Exit"], "OK", "Cancel"),
 'es': ("VOLKYQ4OS", "Elige lo que quieres hacer!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Copia de seguridad","Restaurar desde Copia","Imagen SD1 (32GB)","Salir"], "Aceptar", "Cancelar"),
 'pt': ("VOLKYQ4OS", "Escolha o que quer fazer!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restaurar do Backup","Imagem SD1 (32GB)","Sair"], "OK", "Cancelar"),
}
lang='tr'; cur={'darkos':0,'amber':1,'rocknix':2,'batocera':3}.get(sys.argv[1] if len(sys.argv)>1 else '',-1)
sel=0 if cur!=0 else 1; ok=False; sub=0; confirm=False; sd3=len(sys.argv)>2 and sys.argv[2]=='1'; sd2=len(sys.argv)>4 and sys.argv[4]=='1'; info=sys.argv[3] if len(sys.argv)>3 else ''
dates={x.split(':')[0]:(x.split(':',1)[1] if ':' in x else '') for x in info.split('|') if x}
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
        title={'tr':'Yedek Alma Menusu' if sub==1 else 'Yedekten Geri Yukle','en':'Backup Menu' if sub==1 else 'Restore from Backup','es':'Menu de Copia' if sub==1 else 'Restaurar desde Copia','pt':'Menu de Backup' if sub==1 else 'Restaurar do Backup'}[lang]
        canceltxt={'tr':'Ana Menu','en':'Main Menu','es':'Principal','pt':'Principal'}[lang]
        prompt={'tr':'Yedek alinacak karti secin' if sub==1 else 'Geri yukleme yapilacak karti secin!','en':'Select card for backup' if sub==1 else 'Select card to restore from!','es':'Elige la tarjeta' if sub==1 else 'Elige la tarjeta a restaurar!','pt':'Escolha o cartao' if sub==1 else 'Escolha o cartao a restaurar!'}[lang]
        items=[f"SD{i+1} {dates.get(chr(83)+chr(68)+str(i+1),'') or '-'}" for i in range(3)]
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
    for i,it in enumerate(items):
        tag=str(i+1) if (sub or i<4) else ("B" if i==4 else "R" if i==5 else "I" if i==6 else "X")
        label=f" {tag}  {it} "
        row=6+i+(1 if (i>=4 and not sub) else 0)
        dis=(i==cur and not sub) or (sub and ((i==1 and not sd2) or (i==2 and not sd3)))
        col="33;46" if i==sel else ("36" if dis else "37")
        out.append(f"\x1b[{row};2H\x1b[44m"+" "*(W-2)+f"\x1b[{row};{10 if sub else 13}H\x1b[1;{col}m{label}\x1b[0m\x1b[44m")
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
                if confirm: confirm=False; ok=False; continue
                if sub: sub=0; sel=4; continue
                result=7; break
            k2=os.read(fd,2).decode(errors='ignore')
            items=[f"SD{i+1} {dates.get(chr(83)+chr(68)+str(i+1),'') or '-'}" for i in range(3)] if sub else LANGS[lang][2]
            if k2=='[B':
                sel=(sel+1)%len(items)
                while (sel==cur and not sub) or (sub and ((sel==1 and not sd2) or (sel==2 and not sd3))): sel=(sel+1)%len(items)
            elif k2=='[A':
                sel=(sel-1)%len(items)
                while (sel==cur and not sub) or (sub and ((sel==1 and not sd2) or (sel==2 and not sd3))): sel=(sel-1)%len(items)
            elif k2 in ('[C','[D'): ok=not ok
        elif k in ('\r','\n'):
            r,_,_=select.select([fd],[],[],0.3)
            if r and os.read(fd,1)==b'\x1b': result=7; break
            if confirm:
                if ok: result=20+sel; break
                confirm=False; ok=False; continue
            if not ok:
                if sub: sub=0; sel=4; ok=False
                continue
            if sub==1: result=10+sel; break
            if sub==2: confirm=True; ok=False; continue
            if sel==4: sub=1; sel=1 if sd2 else 0; ok=False; continue
            if sel==5: sub=2; sel=0; ok=False; continue
            result=sel; break
        elif k in 'bB': lang='tr'; _prev=''; _sig=None
        elif k in 'aA': lang='en'; _prev=''; _sig=None
        elif k in 'xX': lang='es'; _prev=''; _sig=None
        elif k in 'yY': lang='pt'; _prev=''; _sig=None
finally:
    termios.tcsetattr(fd,termios.TCSADRAIN,old)
    sys.stdout.write("\x1b[0m\x1b[2J\x1b[H\x1b[?25h"); sys.stdout.flush()
open('/tmp/os-choice.txt','w').write(f"{result} {lang}")
print(result,lang)
