"""Measure alpha silhouettes in the original atlases. Never rewrite artwork."""
from pathlib import Path
import cv2
import json
import numpy as np

root = Path(__file__).resolve().parents[1]
frames = {}


def gaps(profile, count):
    step = len(profile) / count
    cuts = [0]
    for i in range(1, count):
        center = i * step
        candidates = range(round(center-step*.23), round(center+step*.23))
        cuts.append(min(candidates, key=lambda j: profile[j]+abs(j-center)*.13))
    return list(zip(cuts, cuts[1:] + [len(profile)]))


for path in sorted((root/'assets').glob('*373.webp')):
    key = path.stem[:-3]
    alpha = cv2.imdecode(np.fromfile(path, np.uint8), -1)[:, :, 3]
    mask = (alpha > 175).astype('uint8')
    rows = frames[key] = []
    if key == 'sigil':
        # Particle islands are intentionally disconnected. Use the entire cell.
        for y, bottom in gaps(mask.sum(1), 5):
            row = []
            for x, right in gaps(mask[y:bottom].sum(0), 5):
                row.append([x+1, y+1, right-x-2, bottom-y-2, max(right-x,bottom-y)])
            rows.append(row)
        continue
    for y, bottom in gaps(mask.sum(1), 5 if key.startswith('arts') else 4):
        line = mask[y:bottom]
        row = []
        for x, right in gaps(line.sum(0), 6):
            cut = line[:, x:right]
            _, _, stats, _ = cv2.connectedComponentsWithStats(cut)
            a, b, w, h, _ = max(stats[1:], key=lambda r: r[4])
            row.append([int(x+a), int(y+b), int(w), int(h)])
        rows.append(row)
    for row in rows:
        base = int(np.median([r[3] for r in (rows[0])]))
        for r in row:
            r.append(base)
    print(key, [[r[3] for r in row] for row in rows])
(root/'data/action373.json').write_text(json.dumps(frames, indent=None)+'\n', encoding='utf8')
