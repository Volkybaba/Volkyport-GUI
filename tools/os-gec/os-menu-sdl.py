import sys, os
os.environ.setdefault('SDL_VIDEODRIVER','kmsdrm')
import pygame
LANGS = {
 'tr': ("OS SECIMI", "Gecmek istediginiz sistemi secin", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Yedek al","Yedek geri yukle","Cikis"], "Tamam", "Iptal"),
 'en': ("OS SELECTION", "Select system to switch to", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restore backup","Exit"], "OK", "Cancel"),
 'es': ("SELECCION DE SO", "Elige el sistema", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Copia de seguridad","Restaurar copia","Salir"], "Aceptar", "Cancelar"),
 'pt': ("SELECAO DE SO", "Escolha o sistema", ["dArkOS","AmberELEC","ROCKNIX","Batocera","Backup","Restaurar backup","Sair"], "OK", "Cancelar"),
}
lang='tr'; cur={'darkos':0,'amber':1,'rocknix':2,'batocera':3}.get(sys.argv[1] if len(sys.argv)>1 else '',-1)
sel=0 if cur!=0 else 1; ok=False; sub=False; confirm=False
sd3=len(sys.argv)>2 and sys.argv[2]=='1'; sd2=len(sys.argv)>4 and sys.argv[4]=='1'; info=sys.argv[3] if len(sys.argv)>3 else ''
pygame.init(); pygame.joystick.init()
joy=pygame.joystick.Joystick(0) if pygame.joystick.get_count() else None
if joy: joy.init()
scr=pygame.display.set_mode((640,480), pygame.FULLSCREEN)
pygame.mouse.set_visible(False)
F=pygame.font.SysFont('monospace',28,bold=True); Fs=pygame.font.SysFont('monospace',22,bold=True)
def text(t,y,col=(255,255,255),f=F,x=None):
    s=f.render(t,True,col); scr.blit(s,((640-s.get_width())//2 if x is None else x,y))
def draw():
    scr.fill((0,0,170)); pygame.draw.rect(scr,(255,255,255),(8,8,624,464),2)
    title,prompt,items,oktxt,canceltxt=LANGS[lang]
    if sub:
        title={'tr':'YEDEK ALMA','en':'BACKUP','es':'COPIA DE SEGURIDAD','pt':'BACKUP'}[lang]
        canceltxt={'tr':'Ana Menu','en':'Main Menu','es':'Principal','pt':'Principal'}[lang]
        prompt={'tr':'Yedek alinacak karti secin','en':'Select card for backup','es':'Elige la tarjeta','pt':'Escolha o cartao'}[lang]
        items=["SD1","SD2","SD3"]
    if confirm:
        q={'tr':('Yedegi geri yuklemek istediginizden','emin misiniz?'),'en':('Are you sure you want to','restore the backup?'),'es':('Seguro que quieres','restaurar la copia?'),'pt':('Tem certeza que quer','restaurar o backup?')}[lang]
        text(q[0],170); text(q[1],205)
        yes={'tr':'Evet','en':'Yes','es':'Si','pt':'Sim'}[lang]; no={'tr':'Hayir','en':'No','es':'No','pt':'Nao'}[lang]
        text(f"< {yes} >" if ok else yes,300,(255,255,0) if ok else (255,255,255),F,150)
        text(no if ok else f"< {no} >",300,(255,255,255) if ok else (255,255,0),F,380)
        pygame.display.flip(); return
    text(title,20); text(prompt,58,(255,255,255),Fs)
    if cur>=0: text(({'tr':'Mevcut sistem','en':'Current system','es':'Sistema actual','pt':'Sistema atual'}[lang]+': '+LANGS[lang][2][cur]),92,(255,255,0),Fs)
    if sub and info: text(info,120,(255,255,255),Fs)
    for i,it in enumerate(items):
        tag=str(i+1) if (sub or i<4) else ("B" if i==4 else "R" if i==5 else "X")
        dis=(i==cur and not sub) or (sub and ((i==1 and not sd2) or (i==2 and not sd3)))
        col=(255,255,0) if i==sel else ((0,255,255) if dis else (255,255,255))
        y=130+i*36+(18 if i>=4 and not sub else 0)
        if i==sel: pygame.draw.rect(scr,(0,120,120),(170,y-2,300,34))
        text(f"{tag}  {it}",y,col,F,200)
    text(f"< {oktxt} >" if ok else oktxt,408,(255,255,0) if ok else (255,255,255),F,90)
    text(canceltxt if ok else f"< {canceltxt} >",408,(255,255,255) if ok else (255,255,0),F,400)
    names={'tr':"B-Ingilizce  X-Ispanyolca  Y-Portekizce",'en':"A-Turkish  X-Spanish  Y-Portuguese",'es':"A-Turco  B-Ingles  Y-Portugues",'pt':"A-Turco  B-Ingles  X-Espanhol"}[lang]
    text(names,440,(255,255,255),Fs)
    pygame.display.flip()
def disabled(i):
    return (i==cur and not sub) or (sub and ((i==1 and not sd2) or (i==2 and not sd3)))
result=None; start_held=False; sel_held=False
while result is None:
    draw()
    for e in pygame.event.get():
        if e.type==pygame.JOYBUTTONDOWN:
            b=e.button
            if b==9: start_held=True
            if b==8: sel_held=True
            if start_held and sel_held: result=6; break
            items=["SD1","SD2","SD3"] if sub else LANGS[lang][2]
            if b==14:
                sel=(sel+1)%len(items)
                while disabled(sel): sel=(sel+1)%len(items)
            elif b==13:
                sel=(sel-1)%len(items)
                while disabled(sel): sel=(sel-1)%len(items)
            elif b in (15,16): ok=not ok
            elif b==1: lang='tr'
            elif b==0: lang='en'
            elif b==2: lang='es'
            elif b==3: lang='pt'
            elif b==9:
                if confirm:
                    if ok: result=5
                    else: confirm=False; sel=5; ok=False
                elif not ok:
                    if sub: sub=False; sel=4; ok=False
                elif sub: result=10+sel
                elif sel==4: sub=True; sel=1 if sd2 else 0; ok=False
                elif sel==5: confirm=True; ok=False
                else: result=sel
        if e.type==pygame.JOYBUTTONUP:
            if e.button==9: start_held=False
            if e.button==8: sel_held=False
    pygame.time.wait(30)
open('/tmp/os-choice.txt','w').write(f"{result} {lang}")
print(result,lang)
