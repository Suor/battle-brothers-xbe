// mode: campaign seed=bbtest-xbe origin=scenario.rf_random_trio snapshot=0
// matrix: reforged, hardened
// mods: mod_backgrounds_and_events@dev mod_hooks stdlib@dev
//       reforged: mod_reforged==0.9.3
//       hardened: mod_reforged==0.9.3 mod_hardened==1.27.2
// include: lib/helpers.nut
// needs: worldgen

// The origin asks Modular Vanilla for every hireable background, which creates each settlement type
// while the campaign is generated, reads its draft list and drops it.
test("a campaign starts with an origin of random backgrounds", function (t) {
    t.eq(::World.Assets.getOrigin().getID(), "scenario.rf_random_trio", "origin");
    t.eq(t.roster().len(), 3, "bros");
});

test("the origin may draw XBE's town backgrounds, Folk Hero too", function (t) {
    local all = ::Const.MV_getHireableCharacterBackgrounds();
    local missing = ["hackflows/folk_hero_background", "hackflows/druid_background",
        "hackflows/town_watchman_background"].filter(@(_, bg) all.find(bg) == null);
    t.eq(missing, [], "missing from the hireable backgrounds");
});
