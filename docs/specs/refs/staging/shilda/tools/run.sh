#!/bin/bash
# run.sh <gflow_file> <anim> <n> [ref_frame] [flags...]
set -e
cd "$(dirname "$0")/.."
SP=/tmp/claude-1000/-home-jagwey-Projects-THE-ROOM-REMEMBERS/dbc7f5b5-4b01-42eb-8520-eb0147baf230/scratchpad
cp "$1" raw/$2.jpg
python3 tools/shilda_pipeline.py raw/$2.jpg $2 $3 strips "${@:4}"
python3 -c "
from PIL import Image
r=Image.open('raw/$2.jpg'); r=r.resize((r.width//3,r.height//3))
im=Image.open('strips/$2_strip.png'); bg=Image.new('RGBA',im.size,(40,44,52,255)); bg.alpha_composite(im); bg=bg.convert('RGB').resize((im.width*3,im.height*3),Image.NEAREST)
c=Image.new('RGB',(max(r.width,bg.width),r.height+bg.height),(0,0,0)); c.paste(r,(0,0)); c.paste(bg,(0,r.height)); c.save('$SP/prev_$2.png')"
