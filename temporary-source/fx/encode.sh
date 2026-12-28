set -e
i=0
for name in FIRE FROST RENEWAL STORM RADIANCE RIVER VEYRA; do
 magick -size 1920x72 xc:'#0b1822' -font '/System/Library/Fonts/Supplemental/Arial Bold.ttf' -gravity center -pointsize 25 -fill '#bfd1db' -annotate -480+0 'B E F O R E' -fill '#79e8e3' -annotate +480+0 'A F T E R' -fill '#ffcd83' -pointsize 30 -annotate +0+0 "$name" .tmp/fx/card$i.png
 i=$((i+1))
done
ffmpeg -y -v error -framerate 30 -i .tmp/particles/baseline/%04d.jpg -framerate 30 -i .tmp/particles/final/%04d.jpg -framerate 2/3 -i .tmp/fx/card%d.png -filter_complex '[0:v]scale=960:600:in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p[left];[1:v]scale=960:600:in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p[right];[left][right]hstack,drawbox=x=959:y=0:w=2:h=ih:c=0x0b1822:t=fill[rows];[2:v]fps=30,format=yuv420p[card];[card][rows]vstack=shortest=1' -r 30 -frames:v 315 -c:v libx264 -crf 17 -preset fast -g 45 -colorspace bt709 -color_trc bt709 -color_primaries bt709 -movflags +faststart Crownfall-Particles.mp4
ffprobe -v error -show_entries stream=nb_frames,width,height,duration Crownfall-Particles.mp4
ffmpeg -xerror -v error -i Crownfall-Particles.mp4 -f null -
