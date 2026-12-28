set -eu
D=.tmp/island-film
out=Crownfall-Tides-of-the-Crown.mp4
ffmpeg -hide_banner -v error -i "$D/master.avi" -i "$D/fleet.avi" -i "$D/score.wav" -i "$D/chapters.txt" -filter_complex "[0:v]split=2[s][e];[s]trim=end_frame=450,setpts=PTS-STARTPTS[s1];[1:v]trim=end_frame=150,setpts=PTS-STARTPTS[f];[e]trim=start_frame=600:end_frame=1740,setpts=PTS-STARTPTS[e1];[s1][f][e1]concat=n=3:v=1:a=0,scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p,fade=t=out:st=57.44:d=0.53[v];[0:a]volume=4dB[game];[2:a]volume=-10dB[score];[game][score]amix=inputs=2:duration=shortest:normalize=0,alimiter=limit=0.87:level=false:latency=true,afade=t=out:st=56.95:d=1.04[a]" -map '[v]' -map '[a]' -map_metadata 3 -map_chapters 3 -t 58 -r 30 -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -crf 17 -preset fast -force_key_frames 0,5,15,20,29,39,45 -c:a aac -b:a 192k -movflags +faststart "$out"
ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,pix_fmt,nb_frames,sample_rate,channels,r_frame_rate:chapter=start_time,end_time -of compact "$out"
ffmpeg -v error -xerror -i "$out" -f null -
ffmpeg -hide_banner -i "$out" -vn -af volumedetect -f null - 2>&1 |grep -E 'mean_volume|max_volume'
