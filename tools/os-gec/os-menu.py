import curses, sys, os
tty=os.open("/dev/tty1",os.O_RDWR) if os.isatty(0)==False else 0
if tty: os.dup2(tty,0); os.dup2(tty,2)
LANGS = {
 'tr': ("VOLKYQ4OS", "Lutfen yapmak istediginiz islemi secin!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Yedek al","Yedekten Geri Yukleme","SD1 Imgesi (32GB)","Cikis"], "Tamam", "Iptal"),
 'en': ("VOLKYQ4OS", "Please select what you want to do!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restore from Backup","SD1 Image (32GB)","Exit"], "OK", "Cancel"),
 'es': ("VOLKYQ4OS", "Elige lo que quieres hacer!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Copia de seguridad","Restaurar desde Copia","Imagen SD1 (32GB)","Salir"], "Aceptar", "Cancelar"),
 'pt': ("VOLKYQ4OS", "Escolha o que quer fazer!", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restaurar do Backup","Imagem SD1 (32GB)","Sair"], "OK", "Cancelar"),
}
def main(scr):
    curses.curs_set(0); scr.keypad(True)
    curses.start_color(); curses.use_default_colors()
    curses.init_pair(1,curses.COLOR_WHITE,curses.COLOR_BLUE)
    curses.init_pair(2,curses.COLOR_YELLOW,curses.COLOR_BLUE)
    curses.init_pair(3,curses.COLOR_WHITE,curses.COLOR_BLUE)
    curses.init_pair(4,curses.COLOR_YELLOW,curses.COLOR_BLUE)
    curses.init_pair(5,curses.COLOR_CYAN,curses.COLOR_BLUE)
    lang='tr'; main.lang=lang; cur={'darkos':0,'amber':1,'rocknix':2,'batocera':3}.get(sys.argv[1] if len(sys.argv)>1 else '',-1); sel=0 if cur!=0 else 1; ok=False; sub=0; confirm=False; sd3=len(sys.argv)>2 and sys.argv[2]=='1'; sd2=len(sys.argv)>4 and sys.argv[4]=='1'; dates={}; [dates.__setitem__(x.split(':')[0],x.split(':',1)[1] if ':' in x else '') for x in (sys.argv[3].split('|') if len(sys.argv)>3 else [])]
    while True:
        title,prompt,items,oktxt,canceltxt=LANGS[lang]
        if sub:
            title={'tr':'Yedek Alma Menusu' if sub==1 else 'Yedekten Geri Yukle','en':'Backup Menu' if sub==1 else 'Restore from Backup','es':'Menu de Copia' if sub==1 else 'Restaurar desde Copia','pt':'Menu de Backup' if sub==1 else 'Restaurar do Backup'}[lang]
            canceltxt={'tr':'Ana Menu','en':'Main Menu','es':'Principal','pt':'Principal'}[lang]
            prompt={'tr':'Yedek alinacak karti secin' if sub==1 else 'Geri yukleme yapilacak karti secin!','en':'Select card for backup' if sub==1 else 'Select card to restore from!','es':'Elige la tarjeta' if sub==1 else 'Elige la tarjeta a restaurar!','pt':'Escolha o cartao' if sub==1 else 'Escolha o cartao a restaurar!'}[lang]
        h,w=scr.getmaxyx()
        if confirm:
            scr.bkgd(' ',curses.color_pair(1)); scr.clear(); scr.border('|','|','-','-','+','+','+','+')
            q={'tr':'Yedegi geri yuklemek istediginizden','en':'Are you sure you want to','es':'Seguro que quieres','pt':'Tem certeza que quer'}[lang]
            q2={'tr':'emin misiniz?','en':'restore the backup?','es':'restaurar la copia?','pt':'restaurar o backup?'}[lang]
            scr.addstr(h//2-2,(w-len(q))//2,q,curses.color_pair(1)|curses.A_BOLD)
            scr.addstr(h//2-1,(w-len(q2))//2,q2,curses.color_pair(1)|curses.A_BOLD)
            yes={'tr':'Evet','en':'Yes','es':'Si','pt':'Sim'}[lang]; no={'tr':'Hayir','en':'No','es':'No','pt':'Nao'}[lang]
            scr.addstr(h//2+2,12,"< %s >"%yes,curses.color_pair(4)|curses.A_BOLD if ok else curses.color_pair(1)|curses.A_BOLD)
            scr.addstr(h//2+2,24,"< %s >"%no,curses.color_pair(1)|curses.A_BOLD if ok else curses.color_pair(4)|curses.A_BOLD)
            scr.refresh(); k=scr.getch()
            if k in (curses.KEY_LEFT,curses.KEY_RIGHT): ok=not ok
            elif k in (10,13):
                if ok: return 20+sel
                confirm=False; ok=False
            elif k==27: confirm=False; ok=False
            continue
        scr.bkgd(' ',curses.color_pair(1)); scr.clear()
        scr.border('|','|','-','-','+','+','+','+')
        scr.addstr(1,(w-len(title))//2,title,curses.color_pair(3)|curses.A_BOLD)
        scr.addstr(2,(w-len(prompt))//2,prompt,curses.color_pair(1)|curses.A_BOLD)
        curtxt={'tr':'Mevcut sistem','en':'Current system','es':'Sistema actual','pt':'Sistema atual'}[lang]+': '+items[cur] if cur>=0 else ''
        scr.addstr(3,(w-len(curtxt))//2,curtxt,curses.color_pair(2)|curses.A_BOLD)
        if sub: items=[f"SD{i+1} {dates.get(chr(83)+chr(68)+str(i+1),'') or '-'}" for i in range(3)]
        for i,it in enumerate(items):
            tag=str(i+1) if (sub or i<4) else ("B" if i==4 else "R" if i==5 else "I" if i==6 else "X")
            label=" %s  %s "%(tag,it)
            row=5+i+(1 if (i>=4 and not sub) else 0)
            scr.addstr(row,w//2-(16 if sub else 13),label,curses.color_pair(4)|curses.A_BOLD if i==sel else (curses.color_pair(5) if (i==cur and not sub) or (sub and ((i==1 and not sd2) or (i==2 and not sd3))) else curses.color_pair(1)|curses.A_BOLD))
        scr.addstr(h-4,12,"< %s >"%oktxt,curses.color_pair(4)|curses.A_BOLD if ok else curses.color_pair(1)|curses.A_BOLD)
        scr.addstr(h-4,24,"< %s >"%canceltxt,curses.color_pair(1)|curses.A_BOLD if ok else curses.color_pair(4)|curses.A_BOLD)
        names={'tr':"B-Ingilizce  X-Ispanyolca  Y-Portekizce",'en':"A-Turkish  X-Spanish  Y-Portuguese",'es':"A-Turco  B-Ingles  Y-Portugues",'pt':"A-Turco  B-Ingles  X-Espanhol"}[lang]
        scr.addstr(h-3,(w-len(names))//2,names,curses.color_pair(3)|curses.A_BOLD)
        starttxt={'tr':"Start ile seciniz",'en':"Press Start to select",'es':"Pulsa Start para elegir",'pt':"Pressione Start para escolher"}[lang]
        scr.addstr(h-2,(w-len(starttxt))//2,starttxt,curses.color_pair(3)|curses.A_BOLD)
        scr.refresh()
        k=scr.getch()
        if k==curses.KEY_DOWN:
            sel=(sel+1)%len(items)
            while (sel==cur and not sub) or (sub and ((sel==1 and not sd2) or (sel==2 and not sd3))): sel=(sel+1)%len(items)
        elif k==curses.KEY_UP:
            sel=(sel-1)%len(items)
            while (sel==cur and not sub) or (sub and ((sel==1 and not sd2) or (sel==2 and not sd3))): sel=(sel-1)%len(items)
        elif k in (curses.KEY_LEFT,curses.KEY_RIGHT): ok=not ok
        elif k in (10,13):
            scr.timeout(300); k2=scr.getch(); scr.timeout(-1)
            if k2==27: return 6
            if confirm:
                if ok: return 20+sel
                confirm=False; ok=False; continue
            if not ok:
                if sub: sub=0; sel=4; ok=False
                continue
            if sub==1: return 10+sel
            if sub==2: confirm=True; ok=False; continue
            if sel==4: sub=1; sel=1 if sd2 else 0; ok=False; continue
            if sel==5: sub=2; sel=0; ok=False; continue
            return sel
        elif k==27:
            if confirm: confirm=False; ok=False; continue
            if sub: sub=0; sel=4; continue
            return 6
        elif k in (ord('b'),ord('B')): lang='tr'; main.lang=lang
        elif k in (ord('a'),ord('A')): lang='en'; main.lang=lang
        elif k in (ord('x'),ord('X')): lang='es'; main.lang=lang
        elif k in (ord('y'),ord('Y')): lang='pt'; main.lang=lang
_saved=os.dup(1)
if tty: os.dup2(tty,1)
_r=curses.wrapper(main)
os.dup2(_saved,1); open('/tmp/os-choice.txt','w').write(str(_r)+' '+getattr(main,'lang','tr')); print(str(_r)+' '+getattr(main,'lang','tr'))
