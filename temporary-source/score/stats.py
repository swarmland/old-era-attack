import numpy as np,soundfile as sf,glob,subprocess,re,sys
for f in sorted(glob.glob(sys.argv[1]+'/*.ogg')):
 x,r=sf.read(f,dtype='float32')
 z=x.reshape(-1,r*16,2)
 print(f,'RMS dB by phrase',np.round(10*np.log10((z*z).mean((1,2))),1),'L/R',round(float(10*np.log10((x[:,0]**2).mean()/(x[:,1]**2).mean())),1),'corr',round(float(np.corrcoef(x.T)[0,1]),2),flush=True)
 a=subprocess.run(['ffmpeg','-nostats','-hide_banner','-i',f,'-af','ebur128=peak=true','-f','null','-'],capture_output=True,text=True)
 print(' '.join(a.stderr.split('Summary:')[-1].split()),flush=True)
