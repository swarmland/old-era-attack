from pathlib import Path
import wave
import numpy as np

with wave.open(str(Path(__file__).with_name('march218.wav')), 'rb') as file:
    assert file.getnchannels()==2 and file.getsampwidth()==2
    rate=file.getframerate()
    audio=np.frombuffer(file.readframes(file.getnframes()), dtype='<i2').reshape(-1,2)/32768
duration=len(audio)/rate
peak=20*np.log10(abs(audio).max())
print('Stereo duration %.3fs, peak %.2f dBFS'%(duration,peak))
assert peak < -1 and 7.5<duration<9
levels=[]
for i, name in enumerate(['Foot on grass', 'Hooves on grass', 'Hooves on road', 'Wading', 'Distant hooves']):
    interval=duration/5
    segment=audio[round(rate*i*interval):round(rate*(i+.94)*interval)]
    db=10*np.log10((segment**2).mean(axis=0))
    levels.append(max(db))
    pan=db[1]-db[0]
    print('%s L %.2f dBFS, R %.2f dBFS, R minus L %+.2f dB'%(name,*db,pan))
    assert (pan>2 if i in (0,1,4) else pan< -2) and max(db)>-64
assert levels[1]-levels[-1]>8
print('Attenuation from 3 m to 12 m %.2f dB'%(levels[1]-levels[-1]))
