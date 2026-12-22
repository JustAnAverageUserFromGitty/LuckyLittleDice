"""Builds preview.html, a stand-in for the itch.io page: python promo/itch-page/make_preview.py
Boxes, widths and theme options copied from how itch.io draws a normal page (checked 2026-12-21). No custom CSS is used."""
import base64
from pathlib import Path
D = Path('promo/itch-page')
F = base64.b64encode(Path('game/assets/fonts/DotGothic16-Regular.ttf').read_bytes()).decode()
CSS = """@font-face{font-family:DotGothic16;src:url(data:font/ttf;base64,%s)} *{box-sizing:border-box}
body{margin:0} #wrapper{background:#1a0710 url(images/background.png) 50%% 0 repeat fixed;min-height:100vh}
#inner_column{margin:0 auto;max-width:960px;background:rgba(27,11,20,.8);color:#f3e6df;font:16px/1.5 DotGothic16,Lato,sans-serif}
.header img{width:100%%;display:block;margin-bottom:20px} .columns{display:flex} .left_col{flex:1;min-width:0;padding:0 20px} .right_col{width:367px;padding-right:20px} .right_col img{width:100%%;display:block;margin-bottom:10px}
.formatted_description img{max-width:100%%} h2,h3{color:#fff;line-height:1.3} h3{font-size:24px;margin:28px 0 14px} .formatted_description>h3:first-child{margin-top:0} a{color:#ff7aa8} li{margin-bottom:4px}
.video{position:relative} .video:after{content:"trailer (YouTube link)";position:absolute;inset:auto 0 0;background:#000a;text-align:center;font-size:14px}
.buy_btn{display:inline-block;font:inherit;font-weight:bold;padding:8px 14px;background:#de5080;color:#fff;border:1px solid #0002;border-radius:3px} .foot{padding:30px 20px;font-size:12px}
@media(max-width:960px){.columns{flex-direction:column}.right_col{width:auto;padding:0 20px;order:-1}}""" % F
T = base64.b64encode(Path('promo/trailer-quiet/title-still.png').read_bytes()).decode()
shots = ''.join(f'<img src="images/{p.name}" alt="">' for p in sorted((D / 'images').glob('shot_*.png')))
(D / 'preview.html').write_text(f"""<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Lucky Little Dice (preview)</title><style>{CSS}</style></head><body><div id="wrapper"><div id="inner_column"><div class="header"><img src="images/logo.png" alt="Lucky Little Dice"></div><div class="columns"><div class="left_col column">
<div class="formatted_description">{(D / 'description.html').read_text('utf8')}</div><h2>Download</h2><p><span class="buy_btn">Download</span> &nbsp;<strong>LuckyLittleDice (Windows)</strong></p><h2>Install instructions</h2><p>Extract the .zip file and launch LuckyLittleDice.exe</p><p>Pip will do the rest.</p></div><div class="right_col column"><div class="video"><img src="data:image/png;base64,{T}" alt=""></div>{shots}</div></div><div class="foot">itch.io · Report · Embed</div></div></div></body></html>""", 'utf8')
