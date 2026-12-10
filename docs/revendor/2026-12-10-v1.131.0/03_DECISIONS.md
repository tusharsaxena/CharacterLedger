# 03 Decisions

The run is unattended, and nobody can be interviewed. The run's brief fixes the decisions: adopt nothing
beyond what the run needs (PF-LK-01, -02 and -04, all of which reach this addon as class A or need
nothing here), and record every other candidate as declined. The brief also forbids GitHub writes, so a
decline that would be filed as an issue is listed here and handed back to the run lead.

| Candidate | Class | Decision | Issue |
|---|---|---|---|
| A1, Perf `(no bucket fired)` | A, delivered | Not offered. It reached the addon on the copy. | - |
| A2, skin picker close default | A, delivered | Not offered. Already true here; pinned by a host test in the re-vendor commit. | - |
| B1, `perfParent` on the tooltip block | B | **Declined (not now).** The block carries no `perf` facade, so the field would describe nothing. Revisit only if the tooltip-font block is ever timed. | Not filed (no GitHub writes this run). Would-be issue: "Time the tooltip-font block through TooltipBlock's perf facade, and name perfParent if it runs inside a bucket", `state:triaged`, `severity:low`, source LibKa0s v1.131.0. |

Nothing adopted, one declined, nothing unreached.
