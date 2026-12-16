// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_reforged==0.9.3 mod_backgrounds_and_events@dev mod_hooks
// needs: ui

// A screenshot for the mod page: an XBE background's tailored Reforged perk tree. Run by name, with
// --env app --config video.width=1920,video.height=1080.

// A master archer as a player grows one: ranged talents, ranged level-ups, perks of his bow groups.
test("reforged perk tree", function (t) {
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    local bro = ::Tales.hire("hackflows/master_archer_background", 4);
    local talents = bro.getTalents();
    foreach (i, _ in talents) talents[i] = 0;
    talents[::Const.Attributes.RangedSkill] = 3;
    talents[::Const.Attributes.Initiative] = 2;
    talents[::Const.Attributes.Fatigue] = 2;
    bro.m.Attributes = [];
    bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);
    bro.m.XP = ::Const.LevelXP[7];
    bro.updateLevel();
    while (bro.getLevelUps() > 0) {
        local up = bro.getAttributeLevelUpValues();
        bro.setAttributeLevelUpValues({hitpointsIncrease = 0, braveryIncrease = 0, maxFatigueIncrease = up.fatigueIncrease,
            initiativeIncrease = up.initiativeIncrease, meleeSkillIncrease = 0, rangeSkillIncrease = up.rangeSkillIncrease,
            meleeDefenseIncrease = 0, rangeDefenseIncrease = 0});
    }
    local groups = ["pg.rf_bow", "pg.rf_ranged", "pg.rf_light_armor"].map(@(_id) ::DynamicPerks.PerkGroups.findById(_id));
    local picks = [];
    foreach (id, perk in bro.getPerkTree().getPerks())
        foreach (g in groups) if (g.hasPerk(id)) { picks.push([perk.Row, id]); break; }
    picks.sort(@(_a, _b) _a[0] <=> _b[0]);
    t.probe("picks", picks);
    local rows = {};
    foreach (p in picks) {
        if (bro.getPerkPoints() == 0) break;
        if (p[0] in rows) continue;
        rows[p[0]] <- true;
        bro.unlockPerk(p[1]);
    }
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.is-brother-slot .brother').length > 0");
    t.js("$('.ui-control:contains(\"Perks\")').last().click(), true");
    t.js("Screens.MSUPopup.setState(Screens.MSUPopup.mState.None), true");  // an update notice of a Reforged dependency
    ::UI.setCursorPosition(1850, 1000);
    yield t.frames(180);
    t.shot("xbe-reforged-perks");
});
