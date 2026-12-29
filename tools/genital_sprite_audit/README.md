# Genital sprite coverage audit (#109)

`audit.py` reads icon-state names straight from each genital `.dmi`
(PNG `zTXt` Description chunk, Python stdlib only) and reports coverage
holes a spriter needs to fill for the respriting bounty in #109:

- size-sequence gaps inside a family,
- FRONT/BEHIND/ADJ layer asymmetry (one layer covers fewer sizes),
- greyscale/skintone (`_s`) pairing gaps,
- duplicate state names.

```sh
python3 tools/genital_sprite_audit/audit.py .          # human report, exit 1 if holes
python3 tools/genital_sprite_audit/audit.py . --json   # machine-readable
python3 tools/genital_sprite_audit/test_audit.py       # synthetic self-test
```

`REPORT-2026-12-29.txt` is the run against `master` on 2026-12-29:
19 files, 113 candidate holes. Largest groups: Skyrat
`breasts_onmob.dmi` BEHIND coverage (44), Skyrat `penis_onmob.dmi`
erect-state BEHIND (28), Skyrat `testicles_onmob.dmi` ADJ/BEHIND (24),
zzplurt `belly.dmi` BEHIND sizes 1-4 (8), zzplurt sheath testicles
BEHIND (8), and `penis_knotrib_4_s` without a greyscale twin.
Some entries may be intentional (e.g. very small sizes needing no
BEHIND sprite) — the list is a checklist for spriter confirmation,
not proof every entry must be drawn. This tool draws no sprites;
it makes the remaining work exact and regenerable after each batch.
