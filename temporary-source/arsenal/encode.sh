set -e
ffmpeg -y -hide_banner -loglevel error -i .tmp/arsenal/run.avi -map 0:v:0 -map 0:a:0 -t 15 -vf "trim=start_frame=1,setpts=PTS-STARTPTS,scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p,fade=t=out:st=14.50:d=0.47" -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -crf 18 -preset fast -force_key_frames 0,7 -c:a aac -b:a 192k -af "atrim=start_sample=1600,asetpts=PTS-STARTPTS,afade=t=out:st=14.45:d=0.5" -movflags +faststart Crownfall-Shooter.mp4
ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,pix_fmt,nb_frames,sample_rate,channels,r_frame_rate:chapter=start_time,end_time -of compact Crownfall-Shooter.mp4
ffmpeg -v error -xerror -i Crownfall-Shooter.mp4 -f null -
