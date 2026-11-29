# More Backgrounds and Events — scenario test findings

Checked 2026-11-29 on the working tree (HEAD b903664, after 0.8).

## XBE-1. Speech markers left open in 4 event screens — low, fixed

- Test: `core::XBE-1: XBE events pair their speech markers`.
- A `%SPEECH_ON%` follows another with no `%SPEECH_OFF%` between, or the text ends inside a speech, so the narration
  after it shows as the speaker's words:
  - `hangman_vs_criminal_event.nut` screen B: "...about the local lords.%SPEECH_ON%The laughter and mirth stops...";
  - `gardener_provides_mysterious_herbs_event.nut` A: "%SPEECH_ON%His gaze shifts...";
  - `surgeon_cures_temporary_injury_event.nut` A: "%SPEECH_ON%You return to your other duties...";
  - `dissenter_challenges_player_event.nut` A: the speech before "You take a seat." is never closed.
- `hackflows/rosetta_ru.nut` copies the markers, so the Russian texts have the same.
- Fix: `%SPEECH_OFF%` in those places, in the English and the Russian alike.

## Fixed since 0.8 (fail on the 0.8 zip)

- The hangman vs criminal event threw `the index 'candidates_town_watchman' does not exist` whenever a hangman was in
  the company at night (8d4ce85).
- With MSU, `hackflows/hack_msu.nut:66` threw at load (`RegistrySystem` missing): queued after `msu`, not `mod_msu`
  (54d9174).
