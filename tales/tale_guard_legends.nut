// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_legends==19.4.23 mod_backgrounds_and_events@dev mod_hooks
// include: lib/helpers.nut lib/golden.nut lib/guard.nut

// Legends 19.4.23: its tooltip lines and roster tiers, FOUND_BUGS.md XBE-7, XBE-8 and XBE-17.
test("XBE-7: XBE background tooltips", ::XBEG.tooltips);
test("guard: XBE backgrounds' start equipment", ::XBEG.gear);
test("XBE-17: XBE druid's id", ::XBEG.druidId);
foreach (id in ["paladin_commander", "treasure_hunters", "fearsome_foursome", "random_four"])
    test("XBE-8: origin " + id, ::XBEG.origin(id), {needs = ["worldgen"]});
