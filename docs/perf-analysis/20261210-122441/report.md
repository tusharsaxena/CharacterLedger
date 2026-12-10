# Capture — 20261210-122441

What the client printed, copied out of the debug console after `/cl perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json).

## The report

```
12:24:41 | [Perf] capture: 2026-12-10 12:23  (CharacterLedger, schema 2, v0.1.0)
12:24:41 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:24:41 | [Perf] where:     Desolace
12:24:41 | [Perf] group:     solo
12:24:41 | [Perf] active:       35.9s    6277 frames   175.1 fps    5.71 ms/frame
12:24:41 | [Perf] suspended:    32.3s    6269 frames   194.3 fps    5.15 ms/frame
12:24:41 | [Perf] delta:                                                   +0.57 ms/frame
12:24:41 | [Perf]
12:24:41 | [Perf] bucket            calls   total ms       ms/s    max ms
12:24:41 | [Perf] statScan              2       0.69      0.019     0.391
12:24:41 | [Perf] bonusRefresh          3      13.40      0.374     4.669
```

No `(buckets nest: …)` footer was printed: neither bucket that fired declares or observed a parent.

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes.

```
12:23:05 | [Perf] run started — 2026-12-10 12:23
12:23:05 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:23:05 | [Perf] where:     Desolace
12:23:05 | [Perf] group:     solo
12:23:05 | [Perf] perf run STARTED — 2026-12-10 12:23
12:23:06 | [Perf] experiment A armed (addon active) — waiting for combat
12:23:12 | [Perf] Experiment A RECORDING — combat started
12:23:48 | [Perf] Experiment A ENDED — 35.9s, 6277 frames, 175.1 fps
12:24:00 | [Perf] addon SUSPENDED — inert
12:24:00 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:24:05 | [Perf] Experiment B RECORDING — combat started
12:24:37 | [Perf] Experiment B ENDED — 32.3s, 6269 frames, 194.3 fps
12:24:40 | [Perf] run finished — A 35.9s / 6277 frames, B 32.3s / 6269 frames
12:24:40 | [Perf] addon RESUMED — events and frames restored
12:24:40 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:24:41 | [Perf] {"addon":"CharacterLedger","buckets":{"bonusRefresh":{"calls":3,"maxMs":4.6687,"totalMs":13.4028},"statScan":{"calls":2,"maxMs":0.3909,"totalMs":0.6906}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":175.0760,"frames":6277,"msPerFrame":5.7118,"seconds":35.8530},"deltaMsPerFrame":0.5660,"suspended":{"avgFps":194.3334,"frames":6269,"msPerFrame":5.1458,"seconds":32.2590}},"interface":16001,"label":"2026-12-10 12:23","schema":2,"source":"ingame","timestamp":1796885681,"version":"0.1.0"}
```
