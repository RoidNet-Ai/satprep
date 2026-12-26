#!/usr/bin/env python3
"""Compose 135 store panels from raw emulator captures. Almarai headlines."""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageOps
RAW=sys.argv[1] if len(sys.argv)>1 else "raw"
OUT=sys.argv[2] if len(sys.argv)>2 else "final"
FONT="main/assets/fonts/almarai/Almarai-ExtraBold.ttf"
FONTB="main/assets/fonts/almarai/Almarai-Bold.ttf"
BG=(42,20,94); CREAM=(255,246,222); GOLD=(255,197,66); INK=(32,22,64)
SCREENS=["01_map","02_stations","03_reading","04_writing","05_solution","06_vocab","07_vocab_flip","08_plan","09_review","10_timed"]
HEAD={
 "en":["565 original questions","Six skill stations","Read for meaning","Find the right wording","See the worked solution","120 vocabulary cards","See the meaning","Plan your study weeks","Revisit your mistakes","Practise against the clock"],
 "ar":["565 سؤالًا أصليًا","6 محطات مهارات","تدرّب على فهم النص","اختر الصياغة الأنسب","شاهد خطوات الحل","120 بطاقة مفردات","شاهد معنى الكلمة","خطّط لأسابيع المذاكرة","راجع أسئلتك الخاطئة","تدرّب مع المؤقّت"],
 "es":["565 preguntas originales","6 estaciones de habilidades","Comprende lo que lees","Elige la redacción adecuada","Mira la solución paso a paso","120 tarjetas de vocabulario","Mira el significado","Organiza tu estudio","Repasa tus errores","Practica con cronómetro"],
}
try:
    import arabic_reshaper
    from bidi.algorithm import get_display
    def shape(t): return get_display(arabic_reshaper.reshape(t))
except Exception:
    def shape(t): return t
def bg(w,h):
    im=Image.new("RGB",(w,h),BG); d=ImageDraw.Draw(im)
    step=max(28,h//46)
    for y in range(step,h,step): d.line([(0,y),(w,y)],fill=(52,30,110),width=2)
    d.line([(w*0.055,0),(w*0.055,h)],fill=(120,90,40),width=3)
    return im
def wrap(d,text,font,maxw):
    words=text.split(); lines=[]; cur=""
    for wd in words:
        t=(cur+" "+wd).strip()
        if d.textlength(shape(t),font=font)<=maxw or not cur: cur=t
        else: lines.append(cur); cur=wd
    if cur: lines.append(cur)
    return lines
def panel(screen_path,headline,W,H,frame_w,top,head_size,eyebrow=True):
    im=bg(W,H); d=ImageDraw.Draw(im)
    if eyebrow:
        f=ImageFont.truetype(FONT,int(head_size*0.34))
        t="SAT SCORE QUEST"; d.text(((W-d.textlength(t,font=f))/2,H*0.028),t,font=f,fill=GOLD)
    f=ImageFont.truetype(FONT,head_size)
    lines=wrap(d,headline,f,W*0.88)
    y=H*0.028+head_size*0.55
    for ln in lines:
        s=shape(ln); d.text(((W-d.textlength(s,font=f))/2,y),s,font=f,fill=CREAM); y+=head_size*1.18
    d.rounded_rectangle([W/2-70,y+head_size*0.18,W/2+70,y+head_size*0.18+9],radius=4,fill=GOLD)
    scr=Image.open(screen_path).convert("RGB")
    # crop status bar (top 4.5%)
    scr=scr.crop((0,int(scr.height*0.045),scr.width,scr.height))
    fh=int(frame_w*scr.height/scr.width)
    scr=scr.resize((frame_w,fh),Image.LANCZOS)
    x=(W-frame_w)//2
    # frame border + rounded mask
    mask=Image.new("L",(frame_w,fh),0); md=ImageDraw.Draw(mask)
    md.rounded_rectangle([0,0,frame_w,fh],radius=int(frame_w*0.055),fill=255)
    d.rounded_rectangle([x-7,top-7,x+frame_w+7,top+fh+7],radius=int(frame_w*0.06),fill=INK)
    im.paste(scr,(x,top),mask)
    return im
def feature(screen_path,locale):
    W,H=1024,500; im=bg(W,H); d=ImageDraw.Draw(im)
    rtl=(locale=="ar")
    heads={"en":("565 original\nquestions","Reading, writing, math and\n120 word cards"),
           "ar":("565 سؤالًا أصليًا","قراءة وكتابة ورياضيات\nو120 بطاقة مفردات"),
           "es":("565 preguntas\noriginales","Lectura, escritura, mate y\n120 tarjetas")}
    f1=ImageFont.truetype(FONT,64); f2=ImageFont.truetype(FONTB,30); fe=ImageFont.truetype(FONT,24)
    tx=580 if rtl else 56
    def text(xy,t,font,fill):
        for i,ln in enumerate(t.split("\n")):
            s=shape(ln)
            x=xy[0]-d.textlength(s,font=font) if rtl else xy[0]
            d.text((x,xy[1]+i*font.size*1.25),s,font=font,fill=fill)
    text((tx,42),"SAT SCORE QUEST",fe,GOLD)
    text((tx,96),heads[locale][0],f1,CREAM)
    text((tx,96+2*80+14),heads[locale][1],f2,CREAM)
    scr=Image.open(screen_path).convert("RGB")
    scr=scr.crop((0,int(scr.height*0.045),scr.width,int(scr.height*0.72)))
    fw=250; fh=int(fw*scr.height/scr.width); scr=scr.resize((fw,fh),Image.LANCZOS)
    x=56 if rtl else W-fw-64; y=36
    mask=Image.new("L",(fw,fh),0); ImageDraw.Draw(mask).rounded_rectangle([0,0,fw,fh],radius=26,fill=255)
    d.rounded_rectangle([x-5,y-5,x+fw+5,y+fh+5],radius=30,fill=INK)
    im.paste(scr,(x,y),mask)
    return im
SPECS=[ # (outdir, form, W,H, frame_w, top_frac, head_size, count)
 ("apple-iphone","phone",1290,2796,1000,0.205,118,10),
 ("apple-ipad","tablet",2048,2732,1360,0.19,150,10),
 ("play-phone","phone",1080,1920,640,0.26,84,8),
 ("play-7in","tablet",1200,1920,860,0.25,92,8),
 ("play-10in","tablet",1600,2560,1160,0.24,124,8),
]
total=0
for locale in ("en","ar","es"):
    for outdir,form,W,H,fw,topf,hs,count in SPECS:
        for i,scr_name in enumerate(SCREENS[:count]):
            src=f"{RAW}/{form}/{locale}/{scr_name}.png"
            im=panel(src,HEAD[locale][i],W,H,fw,int(H*topf),hs)
            dst=f"{OUT}/{locale}/{outdir}/{i+1:02d}.png"; os.makedirs(os.path.dirname(dst),exist_ok=True)
            im.save(dst,optimize=True); total+=1
    dst=f"{OUT}/{locale}/play-feature/feature.png"; os.makedirs(os.path.dirname(dst),exist_ok=True)
    feature(f"{RAW}/phone/{locale}/01_map.png",locale).save(dst,optimize=True); total+=1
print("TOTAL",total)
