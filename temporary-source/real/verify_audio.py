from pathlib import Path
from math import log10
from array import array
from wave import open as wav
with wav(str(Path(__file__).with_name("test.wav")),"rb") as stream:
    assert stream.getnchannels()==2 and stream.getsampwidth()==2
    hz=stream.getframerate()
    samples=array("h",stream.readframes(stream.getnframes()))
peak=max(map(abs,samples))
print("Stereo",hz,"Hz, duration",round(len(samples)/(2*hz),3),"s, peak",round(20*log10(peak/32768),2),"dBFS")
assert peak<32767
def compare(label,start,end):
    section=samples[2*round(start*hz):2*round(end*hz)]
    channels=[10*log10(sum(v*v for v in section[c::2])/len(section[c::2])/32768**2) for c in (0,1)]
    print(label,"L / R dBFS",*(round(db,2) for db in channels))
    assert min(channels)>-65
    return channels[1]-channels[0]
for index,name in enumerate(["Grass","Road","Water"]):
    compare(name,1.48*index,1.48*index+1.4)
right=compare("First bearing",4.4,5.1)
left=compare("Opposite bearing",5.3,6.1)
assert right>2 and left<-2
compare("Victory",6.3,9.5)
compare("Defeat",9.93,13.85)
