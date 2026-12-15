"""Run ZMMF_SCARP for one GR in :120 session window TRD (2), print to spool only (Print immediately OFF)."""
import subprocess, sys, time
from PIL import ImageGrab
mblnr, mjahr, outdir = sys.argv[1:4]
env = {'DISPLAY': ':120'}
def x(*a): subprocess.run(['xdotool', *a], env=env, check=True)
def shot(name, box=None):
    im = ImageGrab.grab(xdisplay=':120'); im = im.crop(box) if box else im; im.save(f'{outdir}/{name}'); return im
ref = ImageGrab.Image.open(f'{outdir}/04_dialog_set.png').crop((15, 293, 32, 310))
x('mousemove', '322', '197', 'click', '1'); x('key', 'End', 'shift+Home', 'BackSpace'); x('type', '--delay', '60', mblnr)
x('mousemove', '299', '226', 'click', '1'); x('key', 'End', 'shift+Home', 'BackSpace'); x('type', '--delay', '60', mjahr)
time.sleep(0.5); x('key', 'F8'); time.sleep(4)
im = shot(f'dlg_{mblnr}.png')
title_region = im.crop((0, 0, 1440, 20))
x('mousemove', '403', '186', 'click', '1'); x('key', 'End', 'shift+Home', 'BackSpace'); x('type', '--delay', '50', f'SHIFT27 {mblnr}')
cb = ImageGrab.grab(xdisplay=':120').crop((15, 293, 32, 310))
diff = sum(abs(a - b) for p, q in zip(cb.getdata(), ref.getdata()) for a, b in zip(p, q))
if diff > 2000:  # checked -> click once to uncheck
    x('mousemove', '23', '301', 'click', '1'); time.sleep(0.5)
    cb = ImageGrab.grab(xdisplay=':120').crop((15, 293, 32, 310))
    diff = sum(abs(a - b) for p, q in zip(cb.getdata(), ref.getdata()) for a, b in zip(p, q))
if diff > 2000:
    shot(f'abort_{mblnr}.png'); x('mousemove', '1417', '881', 'click', '1'); sys.exit('Print immediately still checked; cancelled')
shot(f'dlg_set_{mblnr}.png', (0, 0, 700, 520))
x('mousemove', '1373', '881', 'click', '1'); time.sleep(4)
shot(f'after_{mblnr}.png')
print('done', mblnr)
