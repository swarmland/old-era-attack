walk='5 / 5 | 4 / 5 | 4 / 3 | 6 / 5'
match="""Both reviewers interpreted the infantry unit behind the horse as a rider still sitting on the fallen mount. A [native replay](fallcheck52.log) tracked each skeleton. At 1.6 seconds the rider’s head was 0.25 m above ground, with the infantry unit’s head at 1.54 m. The figures overlap from the follow camera. The archer did disappear by 2.45 seconds.

The second build keeps nearby fallen infantry visible for 4.6–5.46 seconds within the same per-tier limit and adds contact under the resting body. The [second native replay](fallcheck53.log) confirms all three fallen units remain at 3.95 seconds. See the [second capture](livefight53.log) and [scene setup](livefight.gd).

| Fight | Hero realism | Grounding | Hits | Visible steps | Marks |
| --- | --- | --- | --- | --- | --- |
| Original · [Gemini](fightcheck52a.md) / [Claude](fightcheck52b.md) | 7 / 6 | 5 / 4 | 4 / 5 | 4 / 2 | 6 / 6 |
| Extended aftermath · [Gemini](fightcheck53a.md) / [Claude](fightcheck53b.md) | 6 / 6 | 5 / 4 | 4 / 5 | 5 / 3 | 7 / 6 |

The main three-view and movement sets were captured in round 52. Round 53 changed the way defeated units fall and retire. The simulated encounter directly tests that change. The two review sets remain separate."""
shutdown="""The original web run and [teardown check](livefight52exit.log) both logged a worker pool allocator error after the final frame, including when given three extra redraws to finish. The same message followed the ninth frame in round 53. The native replays exited without that error. Software rendering and the browser’s dummy audio driver cannot establish framerate or the final game mix."""
