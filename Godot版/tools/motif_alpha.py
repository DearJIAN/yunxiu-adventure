#!/usr/bin/env python3
"""Rebuild clipped premultiplied motif atlases as straight alpha, matching Godot.
Requires Pillow and NumPy. Source directory must contain 6d5cddf atlases or
another unprocessed copy; write to a different directory to avoid a second lift.
"""
import argparse
import csv
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ATLAS = {"motif8": (0, 5), "motif8b": (5, 11), "motif8c": (16, 11)}
N = 256
def step(x, a, b):
    t = np.clip((x-a)/(b-a), 0, 1)
    return t*t*(3-2*t)

def clean(cell, idx):
    a = cell[...,3].astype(np.float32)/255
    rgb = cell[...,:3].astype(np.float32)/255
    bright = rgb.max(axis=2)
    chroma = bright-rgb.min(axis=2)
    guard = 4
    dist = np.arange(N,dtype=np.float32)
    collar = np.ones((N,N),np.float32)
    edges = [a[:10,:],a[-10:,:],a[:,:10],a[:,-10:]]
    relief = (1,10)   # rock & rift use real dark soil, unlike luminous matte.
    for side, strip in enumerate(edges):
        # A high percentile detects long hard cuts; maximum protects fine sparks.
        touch = float(np.percentile(strip,97))
        span = 11 + 23*step(touch,0.03,0.58) + 9*step(strip.max(),0.12,0.8)
        span += 8 if side==1 and idx in (7,18,21,22,23) else 0
        if idx in relief and side in (1,2,3):
            span += 5
        # The source can contain an opaque crop *inside* a padded cell, e.g.
        # the lightning matte has sharp alpha walls 8–19 px inside its bounds.
        # Detect only broad, coherent outside-to-inside jumps; isolated strokes
        # and fine sparks are not understood as a crop. Feather from that line.
        u=(a,a[::-1,:],a.T,a.T[::-1,:])[side]
        increase=np.diff(u[:38,:],axis=0)
        mass=np.maximum(0,increase-0.077).sum(axis=1)
        support=(increase>0.080).sum(axis=1)
        windows=np.where((mass>5.7)&(support>=64))[0]
        pad=guard
        if len(windows):
            edge=int(windows[np.argmax(mass[windows])])+1
            pad=max(guard,edge+1)
            span=max(30,span)
        curve=step(dist,pad,min(55,pad+span-guard))
        if side==0: collar*=curve[:,None]
        if side==1: collar*=curve[::-1,None]
        if side==2: collar*=curve[None,:]
        if side==3: collar*=curve[None,::-1]
    # Most rows have RGB<=alpha (with quantization tolerance) in >=95% of
    # mid-alpha pixels. Correct black-prematted RGB without touching solid paint
    # and without clipping hue (gain is common across RGB channels). Avoid
    # overcorrecting the wave and chain rows, which already have straight regions.
    lift = (1/np.maximum(a,0.07)) ** (0.68 if idx not in (7,9) else 0.25)
    gain = 1 + (lift-1)*step(bright,0.025,0.14)*(1-step(a,0.72,0.97))
    gain = np.minimum(gain,1/np.maximum(bright,1e-3))
    lifted = rgb*gain[...,None]
    # True soot spill: desaturating/underlit neutral RGB adds dark halos; clear
    # it under the sprite. Soft threshold avoids a second hard contour. Keep
    # rock/rift body and dim coloured paint, not just the bright outlines.
    weak = 1-step(lifted.max(2),0.095,0.46)
    neutral = 1-step(chroma/np.maximum(bright,0.05),0.16,0.50)
    still_matte = weak*(0.52+0.48*neutral)
    if idx in relief:
        still_matte*=0.65*(1-step(a,0.36,0.84))
    else:
        still_matte*=(1-step(a,0.84,1.0))
    opaque_preserve = step(a,0.92,0.96)
    dest_a = a*collar*(1-0.94*still_matte*(1-opaque_preserve))
    rgba=np.concatenate([lifted,dest_a[...,None]],axis=-1)
    rgba=np.rint(np.clip(rgba,0,1)*255).astype(np.uint8)
    rgba[rgba[...,3]==0,:3]=0
    return rgba

def run(src,out,preview):
    if src.resolve()==out.resolve(): raise ValueError("source and destination must differ")
    out.mkdir(parents=True,exist_ok=True)
    sheet=Image.new("RGB",(18*112,6*112))
    colors=["#ecdfc3","#182b38"]
    cells=[]
    for name,(start,rows) in ATLAS.items():
        path=src/(name+".webp")
        rgba=np.array(Image.open(path).convert("RGBA"))
        assert rgba.shape==(rows*N,8*N,4), path
        dst=np.empty_like(rgba)
        for row in range(rows):
            i=start+row
            for frame in range(8):
                y,x=row*N,frame*N
                old=rgba[y:y+N,x:x+N]
                new=clean(old,i)
                dst[y:y+N,x:x+N]=new
                core=np.s_[56:200,56:200]
                cap=(old[core][...,3]>=250)
                stats=(name,i,row,frame,int((old[:5,:,3]>0).sum()),
                       int(np.concatenate([new[:5,:,3].ravel(),new[-5:,:,3].ravel(),new[:,:5,3].ravel(),new[:,-5:,3].ravel()]).max()),
                       int(np.abs(old[core][cap].astype(int)-new[core][cap].astype(int)).max(initial=0)),
                       new[...,3].sum()/max(1,old[...,3].sum()))
                cells.append(stats)
                assert stats[5]==0 and stats[6]<=2, stats
                if preview and frame==3:
                    for appearance,bg in enumerate(colors):
                        for alt,s in enumerate([old,new]):
                            fx=Image.fromarray(s).resize((112,112),Image.Resampling.LANCZOS)
                            art=Image.new('RGBA',fx.size,bg)
                            art.alpha_composite(fx)
                            u=((i%9)*2+alt)*112
                            v=((i//9)*2+appearance)*112
                            sheet.paste(art.convert("RGB"),(u,v))
                            ImageDraw.Draw(sheet).text((u+2,v+2),f"{i}{'+' if alt else '-'}",fill='white' if appearance else 'black')
        # Preserve the fully-opaque art byte-for-byte and keep alpha lossless.
        prov=out/path.name
        Image.fromarray(dst).save(prov,lossless=True,method=3,exact=True)
        with Image.open(prov) as decoded:
            assert np.array_equal(dst,np.array(decoded.convert('RGBA'))),prov
    # Rebuild the legacy solo trim from the same cleaned cels so no player
    # path retains the previous artifact.
    shared_b=np.array(Image.open(out/"motif8b.webp").convert("RGBA"))
    shared_c=np.array(Image.open(out/"motif8c.webp").convert("RGBA"))
    shared=np.concatenate([shared_b[2*N:3*N],shared_c[5*N:6*N],shared_c[7*N:8*N]],axis=0)
    Image.fromarray(shared).save(out/"solo_feather.webp",lossless=True,method=3,exact=True)
    assert np.array_equal(shared,np.array(Image.open(out/"solo_feather.webp").convert("RGBA")))
    with (out/'alpha_stats.csv').open('w',newline='') as fp:
        writer=csv.writer(fp)
        writer.writerow(['atlas','motif','row','frame','old_top5_nonzero','new_perimeter5_max','opaque_core_rgba_max_difference','remaining_alpha_mass_ratio'])
        writer.writerows(cells)
    if preview: sheet.save(preview,quality=92)
    print(f"{len(cells)} cells checked; worst solid core RGBA difference {max(c[6] for c in cells)}, 5 px transparent collars.")
if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("src",type=Path);p.add_argument("out",type=Path);p.add_argument("--preview",type=Path)
    q=p.parse_args()
    run(q.src,q.out,q.preview)
