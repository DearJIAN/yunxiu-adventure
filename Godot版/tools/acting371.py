"""Measure opaque bounds. Keep all eight poses in each row at one scale."""
from pathlib import Path
import cv2 as cv
import numpy as np
import json

base=Path(__file__).resolve().parents[1]
result={}
for key in ('react','folk','pair','beast'):
    a=cv.imdecode(np.fromfile(base/'assets'/f'{key}371.webp',np.uint8),-1)[:,:,3]
    rows=[]
    for i in range(4):
        top=round(len(a)*i/4)
        line=a[top:round(len(a)*(i+1)/4)]
        stats=cv.connectedComponentsWithStats((line>(204 if key=='folk' else 110)).astype('uint8'))[2]
        parts=sorted((x,y,w,h) for x,y,w,h,n in stats.tolist()[1:] if n>2300)
        assert len(parts)==8,(key,i,parts)
        scale=max(box[3] for box in parts)
        rows.append([[x-2,top+y-2,w+4,h+4,scale] for x,y,w,h in parts])
    result[key]=rows
(base/'data'/'acting37.json').write_text(json.dumps(result),encoding='utf8')
