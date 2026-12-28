set -eu
D=.tmp/wyrm2
out=Crownfall-Veyra-Awakens.mp4
ffmpeg -hide_banner -v error -i "$D/take2.avi" -i "$D/mix.wav" -i "$D/chapters.txt" -filter_complex "[0:v]scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p,fade=t=out:st=23.52:d=0.46[v];[0:a]volume=4dB[game];[1:a]volume=0dB[score];[game][score]amix=inputs=2:duration=shortest:normalize=0,alimiter=limit=0.87:level=false:latency=true,afade=t=out:st=23.05:d=0.94[a]" -map '[v]' -map '[a]' -map_metadata 2 -map_chapters 2 -t 24 -r 30 -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -crf 18 -preset fast -force_key_frames 0,6,12 -c:a aac -b:a 192k -movflags +faststart "$out"
ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,pix_fmt,nb_frames,sample_rate,channels,r_frame_rate:chapter=start_time,end_time -of compact "$out"
ffmpeg -v error -xerror -i "$out" -f null -
ffmpeg -hide_banner -i "$out" -vn -af volumedetect -f null - 2>&1 |grep -E 'mean_volume|max_volume'
