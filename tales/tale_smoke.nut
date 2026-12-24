// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, hardened, legends-19, legends-20
// mods: mod_backgrounds_and_events@dev mod_hooks stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened
//       19: mod_legends~=19.4
//       20: mod_legends

::Tales.smokeTests("mod_backgrounds_and_events");
::Tales.originTests();
