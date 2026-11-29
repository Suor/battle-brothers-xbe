// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_reforged==0.9.3 mod_backgrounds_and_events@dev mod_hooks
// include: lib/helpers.nut

local function hasGroup(_background, _group) {
    return ::XBET.recruit(_background).getPerkTree().hasPerkGroup(_group);
}

test("XBE backgrounds get their tailored Reforged perk trees", function (t) {
    t.eq([hasGroup("hackflows/leper_background", "pg.rf_pauper"), hasGroup("hackflows/drifter_background", "pg.rf_pauper"),
          hasGroup("hackflows/barkeep_background", "pg.rf_laborer")], [true, true, true], "[leper, drifter, barkeep]");
    local swords = 0;
    for (local i = 0; i < 20; i++) if (hasGroup("hackflows/berserker_background", "pg.rf_sword")) swords++;
    t.eq(swords, 0, "berserkers with swords out of 20");
    t.eq(::XBET.recruit("hackflows/lancer_background").getSkills().hasSkill("perk.mastery.polearm"), true, "a lancer gets Polearm Mastery");
    foreach (bg in ::XBET.backgrounds()) ::XBET.recruit(bg);
    ::World.getTemporaryRoster().clear();
});
