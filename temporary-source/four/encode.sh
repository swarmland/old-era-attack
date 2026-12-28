set -e
ffmpeg -hide_banner -loglevel error -i .tmp/four/full.avi -i .tmp/four/chapters.txt -map 0:v:0 -map 0:a:0 -map_metadata 1 -map_chapters 1 -t 42 -vf "scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p,fade=t=out:st=41.50:d=0.47" -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -crf 16 -preset fast -force_key_frames 0,10,20,31 -c:a aac -b:a 192k -af "afade=t=out:st=41.45:d=0.5" -movflags +faststart Crownfall-Four-Roles.mp4
ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,pix_fmt,nb_frames,sample_rate,channels,r_frame_rate:chapter=start_time,end_time -of compact Crownfall-Four-Roles.mp4
ffmpeg -v error -xerror -i Crownfall-Four-Roles.mp4 -f null -
