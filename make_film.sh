#!/bin/bash
set -e
FONT=$(fc-list | grep -i "NotoSansCJK" | head -1 | cut -d: -f1)
caps=("那一年，我们还年轻" "奶奶的手，包住了整个童年" "团圆，是最简单的幸福" "时光慢些吧，别再让她变老了")
inputs=""; filters=""
for i in 0 1 2 3; do
  inputs="$inputs -loop 1 -t 4 -i photos/p$i.jpg"
  filters="$filters[$i:v]scale=1280:720,zoompan=z='min(zoom+0.0012,1.12)':d=100:s=1280x720:fps=25,drawtext=fontfile=$FONT:text='${caps[$i]}':fontsize=44:fontcolor=white:borderw=2:bordercolor=black@0.5:x=(w-text_w)/2:y=h-110,fade=t=in:st=0:d=0.6,fade=t=out:st=3.4:d=0.6[v$i];"
done
ffmpeg -y -loglevel error $inputs -filter_complex "${filters}[v0][v1][v2][v3]concat=n=4:v=1:a=0[out]" -map "[out]" -c:v libx264 -pix_fmt yuv420p -r 25 sample-silent.mp4
# gentle piano-ish chord pad: C - Am - F - G arpeggio sines
ffmpeg -y -loglevel error -f lavfi -i "sine=frequency=261.63:duration=16" -f lavfi -i "sine=frequency=329.63:duration=16" -f lavfi -i "sine=frequency=392:duration=16" -f lavfi -i "sine=frequency=523.25:duration=16" -filter_complex "[0][1][2][3]amix=inputs=4,volume=0.16,afade=t=in:d=1.5,afade=t=out:st=14:d=2[a]" -map "[a]" music.wav
ffmpeg -y -loglevel error -i sample-silent.mp4 -i music.wav -c:v copy -c:a aac -shortest sample.mp4
echo film-done
