## Ground impacts and recovery

[Six trials against round 223](soil.html) · [Recovery over 25 seconds](lifesoil.html) · [Verification log](verified230.log)

Each reviewer received the same full resolution images in a separate session. The six paired scenes cover three views of the settled mark, ignition in first person, the simulated fight from above and the staged road scene. The earlier build appears on alternate sides across trials. The staged fight fixes unit positions, while the field encounter runs movement and combat after an accepted march order.

| Revision | Change | Gemini | Claude |
|---|---|---|---|
| 224 | Raised soil, larger chunks | [Review](cinder224a.md) | [Review](cinder224b.md) |
| 225 | Uneven rim and rotating clods | [Review](cinder225a.md) | [Review](cinder225b.md) |
| 226 | Drifting smoke and more visible upper faces | [Review](cinder226a.md) | [Review](cinder226b.md) |
| 227 | Lower profile and blackened stubble | [Review](cinder227a.md) | [Review](cinder227b.md) |
| 228 | Smaller debris, shorter bent grass and lighter smoke from overhead | [Review](cinder228a.md) | [Review](cinder228b.md) |
| 230 | Restored ember contrast at command height | [Review](cinder230a.md) | [Review](cinder230b.md) |

The first raised edges resembled a stone fire pit. The later versions reduced the edge height and broke up the outline. Clods now rotate about their own centres and follow a ballistic arc. Burned stems bend according to their length. Terrain collision and spell damage stay unchanged.

[Recovery review by Gemini](lifeAB228a.md) · [Recovery review by Claude](lifeAB228b.md)

At two seconds the shader still receives heat. At seven and sixteen seconds the mark remains with zero heat. By 25 seconds the mark and displaced earth are gone in both first person and command view. The reviewers saw the three intermediate times. The gallery also includes the starting and restored terrain.

## Sound and movement in round 228

[Isolated stereo recording](march228.wav) · [Levels](march228.txt) · [Hit and movement log](contacts142228.log)

The dominant channel switched with source direction by about 5.1 dB. Horse audio dropped 14.87 dB between 3 and 12 metres. All three roles reached full stagger, emitted no steps mid-stagger and resumed stepping afterward. These checks measure behaviour. The two visual reviewers did not listen to the recording or judge frame pacing.

## Recovery and view distance

In round 228 both judges preferred the new grass and soil in first person, in hero follow and during the initial burst. For the simulated clash both called it a tie. Claude tied the overhead and road scenes, while Gemini preferred the original ember visibility in both.

Both independently rated first-person recovery at 7 for realism versus 6 before the changes. Both saw green blades clipping through a sharp dark circle late in recovery. In round 229 the terrain opening contracts with the burn and the cavity closes before grass returns through it. At 16 seconds the ground is solid again with a fading burn still present. A new graphics test covers that interval.

[Round 228 broad review by Gemini](p228a.md) · [Claude](p228b.md) · [Round 228 recovery](lifesoil228.html) · [Closing the cavity](lifesoil.html) · [Gemini](lifeAB229a.md) · [Claude](lifeAB229b.md)

Both reviewers preferred the fix in both views. Gemini rated the revised recovery sequence 8 for realism in both views. Claude gave both 6 overall, highlighting the ash edge at seven seconds. Both found the mark much less visible by sixteen seconds. This is a visual tradeoff as it fades.

In round 230 the upper camera sees less smoke across the core, less pale soil and a clearer arc of heat. At 1.75 seconds, [the same central crop](glow230.txt) contained 305 strongly red pixels, up from 71 in round 228 and 172 in round 223. This measures colour contrast, not realism. The simulation inputs and capture times match. Animated noise, foliage and smoke vary between captures.

Godot ran the native tests with the headless driver. Chromium used headless WebGL and dummy audio. The web engine logged sample-playback warnings and allocator messages at shutdown. No script or shader errors appeared in the checked sequences. The separate stereo capture used the native game bus.

## Latest paired results

[Gemini](cinder230a.md) and [Claude](cinder230b.md) preferred the new first-person impact, hero-follow mark and opening burst over 223. Both scored the first-person settled mark 7 for realism versus 5 originally. Gemini tied the overhead pair. Claude raised overhead readability from 6 to 7.5 and dropped plausibility from 6 to 5. Both tied the field and road fights. Units cover much of the effect. Both judges still see an overly regular ring.

The final headless run passed 3,054 checks in 18 suites. The local galleries decoded 133 impact frames, 20 recovery frames and 16 broad comparison frames. The soil gallery fit both 390 and 1280 pixel viewports.
