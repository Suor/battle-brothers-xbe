# More Backgrounds and Events — headless game-scenario tests

Real game scripts on modern-bb-engine through `~/projects/bbm/bbtales` (see its README), the mod zipped from this
working tree. Tests named `XBE-<n>: ...` describe correct behaviour and fail while the bug is open: see
`FOUND_BUGS.md`.

```bash
cd ~/projects/bbm/bbtales
./bbtales.py -j 6 ../xbe/tales                                    # en: 10 tests
./bbtales.py -j 6 --lang en,ru ../xbe/tales                       # both languages: 22 runs
./bbtales.py -r mod_backgrounds_and_events==0.8 ../xbe/tales/tale_core.nut   # the 0.8 release: its bugs fail
```

Exit code 1 while XBE-1 is open.

Vanilla + mod_hooks (+ MSU in core), seed `bbtest-xbe`, `fresh=1`:

- `tale_smoke.nut` — `::Tales.smokeTests`: the mod registered, a battle, 2 days, save/load (mod_hooks alone).
- `tale_core.nut` — since 0.8: druids and herbalists in the draft lists of gatherer's huts and herbalist's groves, a
  druid among a gatherer's hut town's recruits, the druid's wage off 9 crowns; the hangman vs criminal event fired at
  night picks the hangman and the criminal and plays through, no hangman scores it 0; with MSU the update check gets
  XBE's GitHub URL and a newer tag becomes an update. Every XBE background recruits with its own background, its
  Excluded are real trait ids, 30 recruits each roll none of them. XBE-1.
- `tale_ru.nut` (`langs: ru`, Rosetta) — the hangman event's title, texts and buttons in Russian, XBE background names.
- `lib/helpers.nut` — `::XBET`: XBE's background list, a temporary-roster recruit, an active attached location,
  firing the hangman event.

On `-r mod_backgrounds_and_events==0.8` the 0.8 bugs fail: no druids at the huts or groves, wage 14, the hangman
event throws on `candidates_town_watchman`, HackMSU fails at load (`RegistrySystem` missing: queued before MSU).

Not covered: the other 55 events, the 4 origins, the legendary items, Reforged and Legends.
