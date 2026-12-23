"""The six sprays of leaves the trees and hedges in Scopophobia are made of, as one picture.

They used to be worked out anew for every pixel, eleven leaves at a time, in every pass (scopo_leaf.gdshader). This does the same
sums once. Red: how far to the nearest leaf's edge (below half is leaf). Green: the vein. Blue: how light that leaf is.
    python tools/leaf_cards.py        writes game/assets/plants/leaf_cards.png, 3 x 2 cards
"""
import os
import numpy as np
from PIL import Image

S = 512


def h3(x, y, z):
    q = np.array([x, y, z], np.float32)
    q = np.modf(q * np.array([.1031, .1030, .0973], np.float32))[0]
    q = q + np.dot(q, q[[1, 0, 2]] + np.float32(33.33))
    return float(np.modf((q[0] + q[1]) * q[2])[0])


def card(layer):
    u = (np.arange(S) + .5) / S * 2 - 1
    qx, qy = np.meshgrid(u, u)
    near = np.full((S, S), 9.)
    top = np.zeros((S, S), bool)
    vein, shade = np.zeros((S, S)), np.zeros((S, S))
    for k in range(11):
        ax, ay = h3(k, 1, layer) * 1.44 - .72, h3(k, 2, layer) * 1.44 - .72
        a = h3(k, 3, layer) * 6.28
        dx, dy = qx - ax, qy - ay
        dx, dy = (dx * np.cos(a) + dy * np.sin(a)) / .3, (-dx * np.sin(a) + dy * np.cos(a)) / .3
        half = np.maximum(.02, (1 - dx * dx) * .52 * (1 - .35 * dx))
        far = np.maximum(np.abs(dy) - half, np.abs(dx) - 1)
        inside = far < 0
        t = np.clip((np.abs(dy) - .12) / -.12, 0, 1)
        use = inside | (~top & (far < near))          # the last leaf lies on top; outside all of them, the nearest one
        vein[use] = (t * t * (3 - 2 * t))[use]
        shade[use] = h3(k, 5, 1)
        near = np.minimum(near, far)
        top |= inside
    return np.dstack([np.clip(.5 + near * 1.6, 0, 1), vein, shade])


rows = [np.hstack([card(r * 3 + c) for c in range(3)]) for r in range(2)]
out = os.path.join(os.path.dirname(__file__), '..', 'game', 'assets', 'plants', 'leaf_cards.png')
Image.fromarray((np.vstack(rows) * 255 + .5).astype(np.uint8)).save(out, optimize=True)
