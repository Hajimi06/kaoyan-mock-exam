"""Read local PKGV0019 / TEXB0003 DXT3 animated textures without executing scene scripts."""
import argparse
import hashlib
import io
import json
import struct
import subprocess
from pathlib import Path
from PIL import Image
import imageio_ffmpeg

class Reader:
    def __init__(self, data): self.data, self.pos = data, 0
    def take(self, n):
        if n < 0 or self.pos + n > len(self.data): raise ValueError('Truncated data')
        result = self.data[self.pos:self.pos+n]; self.pos += n; return result
    def unpack(self, fmt): return struct.unpack(fmt, self.take(struct.calcsize(fmt)))
    def u32(self): return self.unpack('<I')[0]
    def magic(self): return self.take(9).rstrip(b'\0').decode('ascii')

def lz4(data, expected):
    r=Reader(data); out=bytearray()
    def length(n):
        if n==15:
            while True:
                extra=r.take(1)[0]; n+=extra
                if extra!=255: break
        return n
    while r.pos<len(data):
        token=r.take(1)[0]; out.extend(r.take(length(token>>4)))
        if r.pos==len(data): break
        offset=r.unpack('<H')[0]
        if not 0<offset<=len(out): raise ValueError('Invalid LZ4 back reference')
        n=length(token&15)+4; pattern=bytes(out[-offset:]); out.extend((pattern*((n+offset-1)//offset))[:n])
        if len(out)>expected: raise ValueError('Oversized LZ4 output')
    if len(out)!=expected: raise ValueError('Wrong LZ4 size')
    return bytes(out)

def package(path):
    data=path.read_bytes(); r=Reader(data); magic=r.take(r.u32())
    if not magic.startswith(b'PKGV'): raise ValueError('Not a scene package')
    count=r.u32()
    if count>10000: raise ValueError('Too many entries')
    entries=[]
    for _ in range(count):
        name=r.take(r.u32()).decode('utf-8'); offset,size=r.unpack('<II'); entries.append((name,offset,size))
    base=r.pos
    for name,offset,size in entries:
        if base+offset+size>len(data): raise ValueError('Entry outside package')
    return {name:data[base+off:base+off+size] for name,off,size in entries}

def texture(data):
    r=Reader(data)
    if (r.magic(),r.magic())!=('TEXV0005','TEXI0001'): raise ValueError('Unsupported texture header')
    fmt,flags,tw,th,iw,ih,hash_=r.unpack('<7I')
    if fmt!=6: raise ValueError(f'Expected DXT3, got {fmt}')
    if r.magic()!='TEXB0003': raise ValueError('Unsupported texture container')
    count=r.u32(); image_format=r.unpack('<i')[0]; pages=[]
    if count>16 or image_format!=-1: raise ValueError('Unsupported atlas layout')
    for index in range(count):
        mipmaps=r.u32(); image=None
        for level in range(mipmaps):
            w,h,compressed,raw_size,stored=r.unpack('<5I'); payload=r.take(stored)
            if level: continue
            if w*h>100000000: raise ValueError('Atlas too large')
            raw=lz4(payload,raw_size) if compressed else payload
            if len(raw)!=((w+3)//4)*((h+3)//4)*16: raise ValueError('Wrong DXT3 block size')
            header=b'DDS '+struct.pack('<7I',124,0x81007,h,w,len(raw),0,1)+bytes(44)+struct.pack('<II4s5I',32,4,b'DXT3',0,0,0,0,0)+struct.pack('<5I',0x1000,0,0,0,0)
            image=Image.open(io.BytesIO(header+raw)).convert('RGBA')
        pages.append(image); print(f'Decoded atlas {index+1}/{count}',flush=True)
    magic=r.magic(); count=r.u32()
    if magic!='TEXS0003' or count>1000: raise ValueError('Unsupported animation frame table')
    width,height=r.unpack('<II'); frames=[]
    for _ in range(count):
        page,dt,x,y,w,wy,hx,h=r.unpack('<i7f')
        if wy!=0 or hx!=0 or w!=width or h!=height or not 0<=page<len(pages): raise ValueError('Unsupported rotated frame')
        if not 0<dt<60 or x<0 or y<0 or x+w>pages[page].width or y+h>pages[page].height: raise ValueError('Invalid frame bounds')
        frames.append((page,dt,int(x),int(y)))
    if r.pos!=len(data): raise ValueError('Trailing texture bytes')
    return pages,frames,width,height

def restore(source,out,name):
    package_path=source/'scene.pkg'; entries=package(package_path)
    pages,frames,w,h=texture(entries['materials/'+name+'_photoshop.tex'])
    durations=[round(f[1]*1000) for f in frames]
    if len(set(durations))!=1: raise ValueError('Variable timing requires concat encoding')
    out.mkdir(parents=True,exist_ok=True)
    ffmpeg=imageio_ffmpeg.get_ffmpeg_exe(); video=out/(name+'.mp4')
    command=[ffmpeg,'-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{w}x{h}','-r',str(1000/durations[0]),'-i','-', '-an','-c:v','libx264','-crf','17','-preset','fast','-pix_fmt','yuv420p','-movflags','+faststart',str(video)]
    with (out/(name+'-encode.log')).open('wb') as log:
        process=subprocess.Popen(command,stdin=subprocess.PIPE,stderr=log)
        webp_command=[ffmpeg,'-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{w}x{h}','-r',str(1000/durations[0]),'-i','-','-an','-c:v','libwebp_anim','-lossless','1','-loop','0',str(out/(name+'.webp'))]
        webp_process=subprocess.Popen(webp_command,stdin=subprocess.PIPE,stderr=log)
        try:
            for index,(page,dt,x,y) in enumerate(frames):
                frame=pages[page].crop((x,y,x+w,y+h))
                if index==0: frame.save(out/(name+'-first.png'))
                background=Image.new('RGB',frame.size,(13,21,27));background.paste(frame,mask=frame.getchannel('A'))
                pixels=background.tobytes(); process.stdin.write(pixels); webp_process.stdin.write(pixels)
            process.stdin.close(); webp_process.stdin.close()
            if webp_process.wait()!=0: raise RuntimeError('WebP encoding failed')
            if process.wait()!=0: raise RuntimeError('Video encoding failed, see encode log')
        except BaseException:
            process.kill();process.wait();webp_process.kill();webp_process.wait();raise
    manifest={'source':str(package_path),'source_sha256':hashlib.sha256(package_path.read_bytes()).hexdigest(),'texture':name+'_photoshop.tex','width':w,'height':h,'frames':len(frames),'durations_ms':durations,'seconds':sum(durations)/1000,'video':video.name,'limitations':'Main animated artwork only; Wallpaper Engine shader effects, clock and media integration are not rendered. Original attribution: Waneella; Workshop uploader: NoobieNoodle89; Workshop ID 3000562427.'}
    (out/(name+'-manifest.json')).write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(manifest,ensure_ascii=False),flush=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('source',type=Path);parser.add_argument('output',type=Path);parser.add_argument('--variant',choices=['day','night'],default='day');args=parser.parse_args();restore(args.source,args.output,args.variant)
