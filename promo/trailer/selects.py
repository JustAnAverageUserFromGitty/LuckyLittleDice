from pathlib import Path
import av,sys
from PIL import Image, ImageDraw
D=Path('.wipe-check/core/trailer')
def sheet(files,cols=5,w=225,suffix='a'):
    h=int(w*9/16)
    grid=Image.new('RGB',(cols*w,(h+15)*sum((n+cols-1)//cols for f,n in files)))
    pen=ImageDraw.Draw(grid)
    row=0
    for name,n in files:
        c=av.open(str(next(Path('docs').rglob(name+'.mp4'))))
        v=c.streams.video[0]
        v.thread_type='AUTO'
        for j in range(n):
            t=(j+.38)*c.duration/1e6/n
            c.seek(int(t/v.time_base),stream=v)
            a=next((f for f in c.decode(v) if f.time>=t),None)
            if a is None:continue
            x,y=j%cols*w,(row+j//cols)*(h+15)
            grid.paste(a.reformat(w,h,'rgb24').to_image(),(x,y))
            pen.text((x,y+h),name+' %.1f'%t)
        c.close()
        row+=(n+cols-1)//cols
        grid.save(D/('sheet'+suffix+'.jpg'),quality=88)
if __name__=='__main__':
    sheet([('out-of-reach-deep',20),('Marco',5),('Mirror-man',5),('Mannequin-walk',5)])
    sheet([('pull-the-line',35),('looking-down',10),('bathophobia',15)],suffix='b')
    sheet([('pip-alive',10),('pip-face',10),('like-the-others-touch',10),('friends-left-behind',10),('real-eyes',5),('happier',5)],suffix='c')
