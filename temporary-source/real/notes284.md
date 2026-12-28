## What changed

**The hill spell could bury troops on the way up and suspend them in the air on expiry.** The renderer smoothed the full three-dimensional movement even though the ground changed immediately. It now interpolates horizontal travel and samples the floor below the displayed unit. This keeps jumps relative to the ground and retains the separate foot and hoof adjustments.

In [the original transition](returning279/firstexpire.png) the gap between an actor root and the floor reached 2.40 m on the first frame after expiry at a 40 ms step. In [the corrected view](returning283/firstexpire.png) every measured cavalry and infantry root returned to ground height. On the rising frame the maximum infantry error fell from 2.35 m to less than 1 mm. Mounted roots differ from the centre height by up to 6.52 cm because they balance across both axles. The native measurements used a scripted march. The visual comparisons show the first frame at 60 Hz with stationary troops.

- [Before](expiry279.log) · [After](expiry284.log) · [Failing regression checks](expiry-red.log) · [Passing motion suite](final284/motion.log)
- In trial 280 both reviewers preferred the new contact in all six pairs. That comparison isolated terrain tracking. The final comparison also includes the mounted pose changes. The staged summit still crowds the horses and the soldiers together.
- [Compare the spell](returningReview.html) · [Inspect a single rider](saddlesReview.html) · [See the formation](inclineReview.html)

**Mounted attacks now start from the current guard.** The attack timer used to replace the pose on the cue, before the actual swing. In trial 280 the right grip jumped 34.5 cm on level ground. The revised guard follows the swing, the rider shifts weight toward the sword side and the horse turns its head. Both cuts stay on the sword side. Trial 281 fixed the jump but exceeded the head roll limit. Trial 282 restored the limit and kept the blade visible through the strike. Trial 283 moves the shield outward and changes elbow flexion on grades.

[Mounted drill](bladeReview.html) · [Grip motion before](guard280.log) · [Grip motion after](guard284.log) · [Final joint positions](seat284.log)

## Motion tests

- The [attack sweep](pulse284.log) sampled 12 rider variations on nine combinations of pitch and roll at 30, 60 and 120 Hz. Across 324 attacks no grip moved on the cue. The first sampled full contact occurred at 100 ms at 30 Hz and 83 ms at 60 and 120 Hz. These are simulated time steps. They do not measure frame rate or verify how the attack feels during play.
- Across 15 grades the [rider test](final284/motion.log) measured maximum torso lean of 0.0824 radians and head roll of 0.1291 radians. The [hoof probe](hoof127283.log) sampled 6,000 stationary placements. The lowest point of each skinned shoe stayed within 3.8 cm of the surface. This does not guarantee full sole contact or rule out sliding during motion.
- The [infantry march](ridgegap284.log) sampled 144 soles. Mean absolute separation was 3.77 mm. The [three-role test](hillstride284.log) produced no false step events on rise, rest or expiry. Scripted marching triggered 15 left and 16 or 17 right contacts per role.
- The [stereo test](march284.wav) was recorded separately from the silent WebGL views. [Measurements](audio284.log) show about 5.1 dB of separation in the intended direction and 14.87 dB of attenuation between 3 and 12 m. The reviewers could not rate audio from still images.
- The [headless capture log](pass284.log) shows the eight staged views. Some WebGL runs warned about unsupported sample playback and worker pages at shutdown. Native runs logged the existing macOS certificate warning. All 3,128 checks in 18 suites passed. [Verification log](verified284.log)

In the round 283 hill test both independent reviewers preferred the fix in all six views. Gemini rated contact after expiry 9 across all cameras. Claude gave 8 in first person and hero follow and 7 overhead. On the rising frame Gemini gave 7, 7 and 8, while Claude gave 7, 7 and 6. The wider gameplay review uses an already established hill. Both gave grounding 4.5 there, so the fix does not resolve resting weight or formation overlap.

For the individual rider Gemini preferred the new pose in six views. Claude preferred four and tied two. At formation distance both reviewers tied all six. In the round 283 sword drill Gemini preferred the previous recovery because the blade blended into the saddle. Claude narrowly preferred the new arc and saw a clearer blade at contact.


Trial 284 changes the sword arm only in the recovery portion of the swing. [Compare the swing](bladeReview.html) at 242 ms. The changes to the elbow and sword angle bring the blade forward of the saddle. The [motion samples](seat284.log) cover level ground and two inclines. The 283 hill and balance comparisons still apply to those stationary poses. The eight broader scenes were captured and reviewed again on 284. The blade drill uses the game renderer and a fixed camera without an opponent. It cannot establish whether an enemy visibly reacts in a live fight.

Both reviewers chose trial 284 over 283 for the sword drill. Gemini gave pose, continuity and realism 5, 6 and 6. Claude gave 5, 3 and 5 and saw a change in only the follow-through frame. These scores cover six sampled poses and leave substantial room to improve movement between them.
