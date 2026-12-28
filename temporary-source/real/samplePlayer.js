let timeout=0, frameIndex=0, play=el('play');
function stopPlayback(){
 clearTimeout(timeout);
 play.textContent='Replay sampled poses at ⅛ speed';
 timeout=0;
}
function step(){
 phase=times[frameIndex].value;render();
 if(frameIndex===6){stopPlayback();return}
 timeout=setTimeout(step,[4,2,3,6,11,12][frameIndex++]*8000/60);
}
play.onclick=()=>{
 if(timeout){stopPlayback();return}
 frameIndex=0; play.textContent='Pause'; step()
};
el('times').addEventListener('click',stopPlayback);
