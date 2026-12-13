Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

Written 2026-12-13 by RV-CL, beside `../2026-12-13-v1.132.0/`. A records-only back-fill: the one tag this addon
vendored without a bundle. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)    # 2026-11-14
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
# -> vendored.txt ends ... v1.130.1 v1.131.0 v1.131.1
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.131.1
```

v1.131.1 was vendored by `8f2e9da` (`RV-1311: re-vendor LibKa0s v1.131.1`, 2026-12-12, base v1.131.0), the
collection's hotfix re-vendor, which kept no revendor bundle for it.
