// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_legends==19.4.23 mod_backgrounds_and_events@dev mod_hooks
// include: lib/helpers.nut

// Legends 19.4.23: what XBE backgrounds give its camp and background types, FOUND_BUGS.md XBE-9.

// [the background types set, {modifier = level}] for levels above Legends' default 0.
local function legendsData(_bg) {
    local types = [];
    foreach (name, bit in ::Const.BackgroundType) if (bit != 0 && _bg.isBackgroundType(bit)) types.push(name);
    types.sort();
    local mods = {};
    foreach (mod, value in _bg.m.Modifiers) {
        local key = mod == "Gathering" ? "Gather" : mod;
        if (!(key in ::Const.LegendMod.ResourceModifiers)) continue;
        local level = ::Const.LegendMod.ResourceModifiers[key].find(value);
        if (level != 0) mods[mod] <- level;
    }
    return [types, mods];
}

// The backgrounds Legends has its own of get only the types of their Is* flags.
test("XBE-9: XBE backgrounds' Legends types and camp modifiers", function (t) {
    local expected = {
        arbalester = [["Combat"], {Ammo = 1, Fletching = 1, Training = 1}]
        atilliator = [["Ranger"], {Ammo = 2, Barter = 1, Fletching = 2, Repair = 1, ToolConsumption = 1}]
        barkeep = [["Lowborn"], {Barter = 1, Stash = 1, Training = 1}]
        berserker = [["Combat"], {}]
        blacksmith = [[], {}]
        bodyguard = [["Combat"], {ArmorParts = 1, Training = 2}]
        bounty_hunter = [["Combat", "ExpertHunter"], {Barter = 1, Injury = 1, Stash = 1, Training = 1}]
        carpenter = [["Lowborn"], {Repair = 2, Salvage = 1, Stash = 1, ToolConsumption = 1}]
        cartographer = [["Educated", "OffendedByViolence"], {Gathering = 1, Scout = 3, Stash = 1}]
        champion = [["Combat", "Crusader"], {ArmorParts = 2, Repair = 1, Training = 3}]
        cobbler = [["Lowborn"], {ArmorParts = 1, Barter = 1, Crafting = 1, Repair = 1, ToolConsumption = 1}]
        con_artist = [["Lowborn", "Outlaw", "Performing"], {Barter = 2, Scout = 1}]
        cook = [["OffendedByViolence"], {Gathering = 1, Hunting = 1, Stash = 1}]
        dissenter = [["Lowborn", "OffendedByViolence"], {Barter = 1, Scout = 1}]
        drifter = [["Lowborn", "Outlaw"], {Gathering = 1, Scout = 1, Stash = 1}]
        druid = [["Druid", "Ranger"], {Gathering = 3, Hunting = 2, Scout = 3, Stash = 2}]
        falconer = [["ExpertHunter", "Ranger"], {Gathering = 1, Hunting = 2, Scout = 3}]
        fletcher = [["Lowborn"], {}]
        folk_hero = [["Combat", "Crusader", "Lowborn"], {Scout = 1, Stash = 1, Training = 2}]
        gardener = [["Lowborn", "OffendedByViolence"], {Gathering = 2, Stash = 1}]
        hangman = [["Lowborn"], {Injury = 1}]
        herbalist = [["OffendedByViolence"], {}]
        lancer = [["Combat"], {ArmorParts = 1, Stash = 1, Training = 2}]
        leper = [["Lowborn"], {Gathering = 1, Injury = 2}]
        locksmith = [["Lowborn"], {Crafting = 1, Repair = 1, Salvage = 1, ToolConsumption = 1}]
        master_archer = [["Combat"], {}]
        myrmidon = [["Combat", "Outlaw"], {Scout = 1, Training = 1}]
        outlander = [["Combat", "Noble"], {Scout = 1, Training = 2}]
        painter = [["Educated", "OffendedByViolence"], {Barter = 1, Crafting = 1}]
        paladin_commander = [["Combat", "Crusader"], {ArmorParts = 2, Repair = 2, Salvage = 1, ToolConsumption = 1, Training = 3}]
        pirate = [["Combat", "Outlaw"], {Hunting = 1, Stash = 1, Training = 1}]
        roofer = [["Lowborn"], {Repair = 1, Salvage = 1, Stash = 1}]
        skirmisher = [["Combat", "Lowborn", "Ranger"], {Ammo = 1, Hunting = 1, Scout = 2}]
        surgeon = [["Educated"], {Healing = 3, Injury = 3, MedConsumption = 2, Meds = 3}]
        torturer = [["Lowborn"], {Healing = 1, Injury = 2}]
        town_watchman = [["Lowborn"], {Scout = 2, Training = 1}]
    };
    local farmhandMods = legendsData(::XBET.recruit("farmhand_background").getBackground())[1];
    local got = {};
    foreach (path in ::XBET.backgrounds()) {
        local bg = ::XBET.recruit(path).getBackground();
        got[bg.ClassName.slice(0, -11)] <- legendsData(bg);
    }
    local farmhand = ::XBET.recruit("farmhand_background").getBackground();
    ::World.getTemporaryRoster().clear();
    t.eq(got, expected, "[types, {modifier = level}]");
    t.eq(legendsData(farmhand)[1], farmhandMods, "a farmhand's modifiers made after them");
});

test("XBE-9: an XBE carpenter repairs faster in camp", function (t) {
    local tent = ::World.Camp.getBuildingByID(::Const.World.CampBuildings.Repair);
    local crafts = [];
    foreach (bg in ["hackflows/cartographer_background", "hackflows/carpenter_background"]) {
        foreach (bro in t.roster()) bro.setCampAssignment(::Const.World.CampBuildings.Commander);
        local bro = ::Tales.hire(bg);
        bro.setCampAssignment(tent.getID());
        crafts.push(tent.getModifiers().Modifiers[0][0]);  // the bro's own contribution
        ::World.getPlayerRoster().remove(bro);
    }
    t.probe("craft [cartographer, carpenter]", crafts);
    t.eq(crafts, [tent.m.BaseCraft, tent.m.BaseCraft * (1 + ::Const.LegendMod.ResourceModifiers.Repair[2] * tent.m.ModMod)],
        "[cartographer's craft, carpenter's]");
});

// Legends' layered armor and helmets are its own scripts (legend_armor/, legend_helmets/); vanilla ones aren't.
// The leper's hood stays vanilla: it takes a vanilla variant.
test("XBE-10: XBE bros start in Legends layered armor", function (t) {
    local vanilla = [];
    foreach (path in ::XBET.backgrounds()) {
        for (local i = 0; i < 4; i++) {
            local items = ::XBET.recruit(path).getItems();
            foreach (slot in [::Const.ItemSlot.Body, ::Const.ItemSlot.Head]) {
                local item = items.getItemAtSlot(slot);
                local script = item == null ? null : ::IO.scriptFilenameByHash(item.ClassNameHash);
                if (script != null && script.find("legend_") == null && script != "scripts/items/helmets/hood")
                    vanilla.push([split(path, "/").top(), script]);
            }
        }
        ::World.getTemporaryRoster().clear();
    }
    t.eq(::Tales.uniq(vanilla, true), [], "[background, unlayered armor or helmet]");
});

// XBE's Legends part builds on what Legends sets up in its queue.
test("XBE's queued functions load after Legends", function (t) {
    local afters = ::Hooks.getMod(::XBE.ID).getQueuedFunctions().map(@(f) f.getLoadAfter());
    t.eq(afters, [["mod_hooks"], ["mod_hooks"], ["mod_hooks"], ["mod_background_perks", "mod_legends"], ["mod_msu"]],
        "load after, per queued function");
});
