"""Measure opaque sprite extents only. Texture pixels are never rewritten."""
import json
from pathlib import Path
import cv2
import numpy as np
root=Path(__file__).resolve().parents[1]
boxes=[]
for h in range(4):
    path=root/'assets'/f'stride37_{h}.webp'
    alpha=cv2.imdecode(np.fromfile(path,np.uint8),cv2.IMREAD_UNCHANGED)[:,:,3]
    height,width=alpha.shape
    _,_,stats,centers=cv2.connectedComponentsWithStats((alpha>130).astype('uint8'))
    row=[None]*24
    for (x,y,w,b,area),(cx,cy) in zip(stats[1:].tolist(),centers[1:]):
        if area<2500: continue
        index=int(cy*4/height)*6+int(cx*6/width)
        assert row[index] is None,(path,index)
        row[index]=[x,y,w,b]
    assert all(row),(path,row)
    boxes.append(row)
(root/'data'/'anchors37.json').write_text(json.dumps(boxes),encoding='utf8')
