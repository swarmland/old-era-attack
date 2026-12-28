set -eu
D=.tmp/vale-demo
out=Crownfall-The-Vale-and-the-Wyrm.mp4
ffmpeg -hide_banner -loglevel error -i "$D/master.avi" -i "$D/chapters.txt" -map 0:v:0 -map 0:a:0 -map_metadata 1 -map_chapters 1 -t 45 -vf "scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p,fade=t=out:st=44.47:d=0.5" -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -crf 17 -preset fast -force_key_frames 0,10,19,29,35 -c:a aac -b:a 192k -af "volume=4dB,afade=t=out:st=44.38:d=0.60" -movflags +faststart "$out"
ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,pix_fmt,nb_frames,sample_rate,channels,r_frame_rate:chapter=start_time,end_time -of compact "$out"
ffmpeg -v error -xerror -i "$out" -f null -
ffmpeg -hide_banner -i "$out" -vn -af volumedetect -f null - 2>&1 |grep -E 'mean_volume|max_volume'
ffmpeg -v error -i "$out" -vf "select='eq(n,0)+eq(n,145)+eq(n,299)+eq(n,300)+eq(n,352)+eq(n,490)+eq(n,569)+eq(n,570)+eq(n,699)+eq(n,869)+eq(n,870)+eq(n,946)+eq(n,1049)+eq(n,1050)+eq(n,1140)+eq(n,1250)+eq(n,1323)+eq(n,1349)',scale=320:200,tile=3x6" -frames:v 1 -q:v 2 "$D/check.jpg"
