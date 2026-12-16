// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_legends==20.0.0 mod_backgrounds_and_events@dev mod_hooks
// needs: ui

// A screenshot for the Legends announcement: an XBE background's Legends perk tree. Run by name, with
// --env app --config video.width=1920,video.height=1080.

// Legends opens a campaign with its legendary location check event: answered with its first button
local function passEvents(t) {
    while (::World.Events.m.ActiveEvent != null) ::World.Events.processInput(0);
    local ws = ::World.State;
    return t.until(@() !ws.getEventScreen().isVisible() && !ws.getEventScreen().isAnimating() && !ws.getMenuStack().hasBacksteps(),
        300, "the event screen closed");
}
local function hideNotices(t) {
    t.js("Screens.MSUPopup.setState(Screens.MSUPopup.mState.None), true");
}

// An arbalester as a player grows one: ranged level-ups, crossbow perks first, then the first his trees offer.
test("legends perk tree", function (t) {
    yield passEvents(t);
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    local bro = ::Tales.hire("hackflows/arbalester_background", 4);
    bro.m.XP = ::Const.LevelXP[7];
    bro.updateLevel();
    while (bro.getLevelUps() > 0) {
        local up = bro.getAttributeLevelUpValues();
        bro.setAttributeLevelUpValues({hitpointsIncrease = 0, braveryIncrease = 0, maxFatigueIncrease = up.fatigueIncrease,
            initiativeIncrease = up.initiativeIncrease, meleeSkillIncrease = 0, rangeSkillIncrease = up.rangeSkillIncrease,
            meleeDefenseIncrease = 0, rangeDefenseIncrease = 0});
    }
    ::Tales.equip(bro, "scripts/items/weapons/heavy_crossbow");
    ::Tales.equip(bro, ::XBE.armor("leather_lamellar"));
    ::Tales.equip(bro, ::XBE.helmet("kettle_hat"));
    bro.getItems().addToBag(::new("scripts/items/weapons/falchion"));
    bro.getItems().addToBag(::new("scripts/items/ammo/quiver_of_bolts"));
    local map = bro.getBackground().m.PerkTreeDynamic || {};
    local trees = [::Const.Perks.CrossbowTree];
    foreach (cat in ["Class", "Profession", "Weapon", "Defense", "Traits"]) trees.extend(cat in map ? map[cat] : []);
    local picks = [];
    for (local tier = 0; tier < 7 && bro.getPerkPoints() > 0; tier++) {
        local id = null;
        foreach (tree in trees) {
            if (tier >= tree.Tree.len()) continue;
            foreach (p in tree.Tree[tier]) {
                local pid = ::Const.Perks.PerkDefObjects[p].ID;
                if (bro.isPerkUnlockable(pid)) { id = pid; break; }
            }
            if (id != null) break;
        }
        if (id == null) continue;
        bro.unlockPerk(id);
        picks.push(id);
    }
    t.probe("picks", picks);
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.is-brother-slot .brother').length > 0");
    t.js("$('.ui-control:contains(\"Perks\")').last().click(), true");
    hideNotices(t);
    ::UI.setCursorPosition(1850, 1000);
    yield t.frames(180);
    t.shot("xbe-legends-perks");
});
