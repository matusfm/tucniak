# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Rectangle verzia loga (2026-12-20): radius tela 90, radius brucha 60
# (predtym ellipse verzia: telo 260, brucho 170; zaloha *-ellipse.png).
# POZNAMKA: font /tmp/InterTight.ttf v tomto prostredi chyba, preto skript
# nebol spusteny; parametre su upravene a finalne PNG je kopia navrhu
# tucniaK-logo-rectangle-navrh.png. Po dodani fontu staci skript spustit.
from PIL import Image, ImageDraw, ImageFont
p="/tmp/InterTight.ttf"; mint=(127,224,176); navy=(7,26,43); white=(238,245,247)
S=1600; img=Image.new("RGB",(S,S),navy); d=ImageDraw.Draw(img)
cx=S//2+20
# minimalist penguin: body arch outline
# outer body white rounded shape
body_w,body_h=520,640; bx1=cx-body_w//2; by1=340; bx2=cx+body_w//2; by2=by1+body_h
d.rounded_rectangle([bx1,by1,bx2,by2],radius=90,fill=white)
# inner navy cutout to make outline-ish belly? keep white body, navy belly inset lower
belly_w,belly_h=340,430; d.rounded_rectangle([cx-belly_w//2,by1+190,cx+belly_w//2,by1+190+belly_h],radius=60,fill=navy)
# eyes navy dots
for ex in (cx-95,cx+95):
    d.ellipse([ex-26,by1+120,ex+26,by1+172],fill=navy)
# beak mint triangle
d.polygon([(cx-42,by1+185),(cx+42,by1+185),(cx,by1+240)],fill=mint)
# feet mint ellipses
# wordmark
font=ImageFont.truetype(p,240)
try: font.set_variation_by_axes([700])
except: d.ellipse([ix-24,letter_top-62,ix+24,letter_top-14],fill=navy)
word="tucnia"; bbox=d.textbbox((0,0),word,font=font); tw=bbox[2]-bbox[0]
baseline=1240; scale=175/80.0; kw=70*scale; total=tw+16+kw; x=(S-total)//2; y=baseline-bbox[3]
d.text((x-bbox[0],y),word,font=font,fill=mint)
def adv(s): return d.textlength(s,font=font)
pos={}; cur=x
for i,ch in enumerate(word): pos[i]=cur; cur+=adv(ch)
ix=pos[4]+adv("i")/2; letter_top=y+105
d.ellipse([ix-24,letter_top-62,ix+24,letter_top-14],fill=navy)
kx=x+tw+16-14*scale; ky=baseline-90*scale
pts=[(14,10),(32,10),(32,44.5),(60,10),(84,10),(32,74),(32,90),(14,90)]
d.polygon([(kx+px*scale,ky+py*scale) for px,py in pts],fill=white)
ccx,ccy,r=kx+70*scale,ky+78*scale,12*scale
d.ellipse([ccx-r,ccy-r,ccx+r,ccy+r],fill=mint)
for fx in (cx-115,cx+115):
    d.rounded_rectangle([fx-95,by2+72,fx+95,by2+118],radius=23,fill=white)
img.save("/home/hatch/workspace/your_files/tucniak/tucniaK-logo-stvorec.png")
print("ok")
