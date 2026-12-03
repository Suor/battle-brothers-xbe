// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_reforged==0.9.3 mod_backgrounds_and_events@dev mod_hooks
// include: lib/helpers.nut lib/golden.nut lib/guard.nut

test("guard: XBE background tooltips", ::XBEG.tooltips);
test("guard: XBE backgrounds' start equipment", ::XBEG.gear);
test("guard: XBE druid's id", ::XBEG.druidId);
foreach (id in ["paladin_commander", "treasure_hunters", "fearsome_foursome", "random_four"])
    test("guard: origin " + id, ::XBEG.origin(id), {needs = ["worldgen"]});
