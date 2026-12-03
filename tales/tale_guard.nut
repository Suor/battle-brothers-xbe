// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_backgrounds_and_events@dev mod_hooks
//       reforged: mod_reforged==0.9.3
//       legends: mod_legends==19.4.23
// include: lib/helpers.nut lib/golden.nut lib/guard.nut

// Legends 19.4.23: its tooltip lines and roster tiers, FOUND_BUGS.md XBE-7, XBE-8 and XBE-17.
local tag = @(_bug) ::Tales.factor("legends") ? _bug + ": " : "guard: ";
test(tag("XBE-7") + "XBE background tooltips", ::XBEG.tooltips);
test("guard: XBE backgrounds' start equipment", ::XBEG.gear);
test(tag("XBE-17") + "XBE druid's id", ::XBEG.druidId);
foreach (id in ["paladin_commander", "treasure_hunters", "fearsome_foursome", "random_four"])
    test(tag("XBE-8") + "origin " + id, ::XBEG.origin(id), {needs = ["worldgen"]});
