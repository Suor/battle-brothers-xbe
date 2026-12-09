// mode: campaign seed=bbtest-xbe fresh=1
// matrix: legends-19, legends-20
// mods: mod_backgrounds_and_events@dev mod_hooks
//       19: mod_legends==19.4.23
//       20: mod_legends==20.0.0
// include: lib/helpers.nut

// Legends 19.4.23 and 20.0.0: what XBE backgrounds give its camp and background types, FOUND_BUGS.md XBE-9, and their perk
// trees, XBE-20.

local legends19 = ::Tales.factor("19");

// [the background types set, {modifier = level}] for levels above Legends' default 0.
local function legendsData(_bg) {
    local types = [];
    foreach (name, bit in ::Const.BackgroundType) if (bit != 0 && _bg.isBackgroundType(bit)) types.push(name);
    types.sort();
    local mods = {};
    // Legends 20 has no m.Modifiers: ours go to m.XBE_Modifiers, see ::XBE.legendsModifiers()
    foreach (mod, value in legends19 ? _bg.m.Modifiers : "XBE_Modifiers" in _bg.m ? _bg.m.XBE_Modifiers : {}) {
        local key = mod == "Gathering" ? "Gather" : mod;
        if (!(key in ::Const.LegendMod.ResourceModifiers)) continue;
        local level = ::Const.LegendMod.ResourceModifiers[key].find(value);
        if (level != 0) mods[mod] <- level;
    }
    return [types, mods];
}

// Test data: each XBE background's Legends [background types, {camp modifier = level}]. The backgrounds Legends has its own of get only the types of their Is* flags.
local expectedTypesAndMods = {
    arbalester = [["Combat"], {Ammo = 1, Fletching = 1, Training = 1}]
    atilliator = [["Ranger"], {Ammo = 2, Barter = 1, Fletching = 2, Repair = 1, ToolConsumption = 1}]
    barkeep = [["Lowborn"], {Barter = 1, Cooking = 1, Stash = 1, Training = 1}]
    berserker = [["Combat"], {}]
    blacksmith = [[], {}]
    bodyguard = [["Combat"], {ArmorParts = 1, Training = 2}]
    bounty_hunter = [["Combat", "ExpertHunter"], {Barter = 1, Injury = 1, Stash = 1, Training = 1}]
    carpenter = [["Lowborn"], {Repair = 2, Salvage = 1, Stash = 1, ToolConsumption = 1}]
    cartographer = [["Educated", "OffendedByViolence"], {Gathering = 1, Scout = 3, Stash = 1}]
    champion = [["Combat", "Crusader"], {ArmorParts = 2, Repair = 1, Training = 3}]
    cobbler = [["Lowborn"], {ArmorParts = 1, Barter = 1, Crafting = 1, Repair = 1, ToolConsumption = 1}]
    con_artist = [["Lowborn", "Outlaw", "Performing"], {Barter = 2, Scout = 1}]
    cook = [["OffendedByViolence"], {Cooking = 3, Gathering = 1, Hunting = 1, Stash = 1}]
    dissenter = [["Lowborn", "OffendedByViolence"], {Barter = 1, Scout = 1}]
    drifter = [["Lowborn", "Outlaw"], {Gathering = 1, Scout = 1, Stash = 1}]
    druid = [["Druid", "Ranger"], {Cooking = 1, Gathering = 3, Hunting = 2, Scout = 3, Stash = 2}]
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

// Legends 19 has no Cooking; Legends 20 renamed Barter to Haggle and folded Hunting into Gathering, at most level 2
foreach (name, data in expectedTypesAndMods) {
    local mods = data[1];
    if (legends19) {
        if ("Cooking" in mods) delete mods.Cooking;
        continue;
    }
    if ("Barter" in mods) mods.Haggle <- delete mods.Barter;
    if ("Hunting" in mods) {
        local level = delete mods.Hunting;
        mods.Gathering <- ::Math.max("Gathering" in mods ? mods.Gathering : 0, ::Math.min(level, 2));
    }
}

// Test data: world map speed bonuses by terrain of the XBE backgrounds that copy a Legends background's, Legends 20 names.
local expectedTerrain = {
    // LegendDruid
    druid = {Swamp = 0.05, Hills = 0.05, Forest = 0.1, SnowyForest = 0.1, LeaveForest = 0.1, Mountains = 0.05, Snow = 0.05,
             Badlands = 0.05, Tundra = 0.05, Steppe = 0.05}
    // Hunter
    falconer = {Forest = 0.05, SnowyForest = 0.05, LeaveForest = 0.05, AutumnForest = 0.05, Snow = 0.01, Badlands = 0.01,
                Tundra = 0.01}
    // LegendBountyHunter
    bounty_hunter = {Plains = 0.01, Swamp = 0.02, Hills = 0.01, Forest = 0.02, SnowyForest = 0.02, LeaveForest = 0.02,
                     AutumnForest = 0.02, Badlands = 0.02, Tundra = 0.02, Steppe = 0.05, Desert = 0.05, Oasis = 0.05}
    // Messenger
    cartographer = {Plains = 0.1, Swamp = 0.03, Hills = 0.05, Forest = 0.05, SnowyForest = 0.05, LeaveForest = 0.05,
                    AutumnForest = 0.05, Mountains = 0.03, Farmland = 0.1, Snow = 0.03, Badlands = 0.03, Tundra = 0.07,
                    Steppe = 0.1, Desert = 0.03, Oasis = 0.1}
    // Farmhand
    gardener = {Farmland = 0.025}
    // LegendPilgrim
    drifter = {Plains = 0.01, Hills = 0.02, Forest = 0.02, SnowyForest = 0.02, LeaveForest = 0.02, AutumnForest = 0.02,
               Mountains = 0.01, Farmland = 0.01, Badlands = 0.02, Tundra = 0.02, Steppe = 0.02}
    // LegendNightwatch
    town_watchman = {Plains = 0.015, Hills = 0.01, Farmland = 0.015, Badlands = 0.01, Tundra = 0.01}
    // Paladin, which Legends 19 lacks
    paladin_commander = legends19 ? {} : {Plains = 0.05, Farmland = 0.03, Badlands = 0.01, Tundra = 0.01}
    // LegendHorserider, Legends 19's isn't found by ::XBE.legendsModifiers()
    lancer = legends19 ? {} : {Plains = 0.05, Swamp = 0.01, Hills = 0.01, Forest = 0.01, SnowyForest = 0.01,
                               LeaveForest = 0.01, AutumnForest = 0.01, Mountains = 0.01, Farmland = 0.05, Snow = 0.015,
                               Badlands = 0.015, Tundra = 0.015, Steppe = 0.05, Desert = 0.01, Oasis = 0.05}
    // LegendLegionAuxiliary, slower in Legends 20
    surgeon = legends19
        ? {Plains = 0.07, Swamp = 0.03, Hills = 0.04, Forest = 0.05, SnowyForest = 0.05, LeaveForest = 0.05,
           AutumnForest = 0.05, Farmland = 0.07, Snow = 0.04, Badlands = 0.04, Tundra = 0.04, Steppe = 0.04, Desert = 0.07,
           Oasis = 0.07}
        : {Plains = 0.01, Swamp = 0.01, Hills = 0.01, Forest = 0.01, SnowyForest = 0.01, LeaveForest = 0.01,
           AutumnForest = 0.01, Farmland = 0.01, Snow = 0.01, Badlands = 0.01, Tundra = 0.01, Steppe = 0.01, Desert = 0.01,
           Oasis = 0.01}
    // CaravanHand
    pirate = {Plains = 0.025, Swamp = 0.01, Hills = 0.01, Forest = 0.01, SnowyForest = 0.01, LeaveForest = 0.01,
              AutumnForest = 0.01, Mountains = 0.01, Farmland = 0.025, Snow = 0.011, Badlands = 0.015, Tundra = 0.015,
              Steppe = 0.025, Desert = 0.01, Oasis = 0.025}
    // LegendMuladi
    outlander = {Plains = 0.025, Hills = 0.025, Mountains = 0.01, Steppe = 0.01, Desert = 0.025, Oasis = 0.025}
};
expectedTerrain.folk_hero <- expectedTerrain.surgeon;

// Bonuses as the whole Terrain Legends keeps: 19 an array by terrain type, 20 a table by its name
local function fullTerrain(_bonuses) {
    local full = clone (legends19 ? ::new("scripts/skills/backgrounds/character_background").m.Modifiers.Terrain
                                  : ::Const.CharacterProperties.Modifiers.Terrain);
    foreach (name, v in _bonuses) full[legends19 ? ::Const.World.TerrainType[name] : name] = v;
    return full;
}

test("XBE-9: XBE backgrounds' Legends types and camp modifiers", function (t) {
    local farmhandMods = legendsData(::XBET.recruit("farmhand_background").getBackground())[1];
    local got = {};
    foreach (path in ::XBET.backgrounds()) {
        local bg = ::XBET.recruit(path).getBackground();
        got[bg.ClassName.slice(0, -11)] <- legendsData(bg);
    }
    local farmhand = ::XBET.recruit("farmhand_background").getBackground();
    ::World.getTemporaryRoster().clear();
    t.eq(got, expectedTypesAndMods, "[types, {modifier = level}]");
    t.eq(legendsData(farmhand)[1], farmhandMods, "a farmhand's modifiers made after them");
});

// expectedTypesAndMods, whole: BackgroundType has no other bits, Modifiers no other changes.
if (legends19) test("guard: XBE backgrounds' Legends BackgroundType and Modifiers, whole", function (t) {
    local defaults = ::new("scripts/skills/backgrounds/character_background").m.Modifiers;
    local got = {}, expected = {};
    foreach (path in ::XBET.backgrounds()) {
        local bg = ::new("scripts/skills/backgrounds/" + path), name = bg.ClassName.slice(0, -11);
        got[name] <- [bg.m.BackgroundType, bg.m.Modifiers];
        local type = ::Const.BackgroundType.None, mods = clone defaults;
        foreach (n in expectedTypesAndMods[name][0]) type = type | ::Const.BackgroundType[n];
        foreach (mod, level in expectedTypesAndMods[name][1])
            mods[mod] = ::Const.LegendMod.ResourceModifiers[mod == "Gathering" ? "Gather" : mod][level];
        if (name in expectedTerrain) mods.Terrain = fullTerrain(expectedTerrain[name]);
        expected[name] <- [type, mods];
    }
    t.eq(got, expected, "{background = [BackgroundType, Modifiers]}");
});

// The game deep-copies m into each instance: a background writes its own Modifiers, not its class's or a sibling's.
if (legends19) test("Legends: each background instance has its own m.Modifiers and m.PerkTreeDynamicMins", function (t) {
    local path = "scripts/skills/backgrounds/hackflows/blacksmith_background";
    local ammo = ::new("scripts/skills/backgrounds/character_background").m.Modifiers.Ammo;
    local a = ::new(path), b = ::new(path), farmhand = ::new("scripts/skills/backgrounds/farmhand_background");
    a.m.Modifiers.Ammo = 7.0;
    a.m.PerkTreeDynamicMins.Weapon = 1;
    local after = ::new(path);
    t.eq([b.m.Modifiers.Ammo, farmhand.m.Modifiers.Ammo, after.m.Modifiers.Ammo], [ammo, ammo, ammo],
        "Ammo of [another blacksmith, a farmhand, a blacksmith made after]");
    t.eq([b.m.PerkTreeDynamicMins.Weapon, farmhand.m.PerkTreeDynamicMins.Weapon, after.m.PerkTreeDynamicMins.Weapon], [8, 8, 8],
        "PerkTreeDynamicMins.Weapon of [another blacksmith, a farmhand, a blacksmith made after]");
});

// Legends 20 adds a bro's camp modifiers to his properties, which its camp reads
if (!legends19) test("XBE-9: an XBE carpenter repairs faster in camp", function (t) {
    local repair = [];
    foreach (bg in ["hackflows/cartographer_background", "hackflows/carpenter_background"])
        repair.push(::XBET.recruit(bg).getCurrentProperties().Modifiers.Repair);
    ::World.getTemporaryRoster().clear();
    t.eq(repair, [0.0, ::Const.LegendMod.ResourceModifiers.Repair[2]], "Repair of [cartographer, carpenter]");
});

if (!legends19) test("XBE cooks, hunters and druids gather and cook in Legends 20's camp", function (t) {
    local got = {};
    foreach (name in ["cook", "barkeep", "pirate", "falconer", "druid"]) {
        local mods = ::XBET.recruit("hackflows/" + name + "_background").getCurrentProperties().Modifiers;
        got[name] <- [mods.Gathering, mods.Cooking];
    }
    ::World.getTemporaryRoster().clear();
    t.eq(got, {cook = [0.3, 1.0], barkeep = [0.0, 0.5], pirate = [0.3, 0.0], falconer = [0.5, 0.0], druid = [1.0, 0.5]},
        "{background = [Gathering, Cooking]}");
});

// Legends 19 sums backgrounds' m.Modifiers.Terrain, Legends 20 bros' properties'
test("XBE backgrounds copy Legends ones' world map speed by terrain", function (t) {
    local got = {}, expected = {};
    foreach (name, bonuses in expectedTerrain) {
        local bro = ::XBET.recruit("hackflows/" + name + "_background");
        got[name] <- legends19 ? bro.getBackground().getModifiers().Terrain : bro.getCurrentProperties().Modifiers.Terrain;
        expected[name] <- fullTerrain(bonuses);
    }
    ::World.getTemporaryRoster().clear();
    t.eq(got, expected, "{background = Terrain}");
});

if (legends19) test("XBE-9: an XBE carpenter repairs faster in camp", function (t) {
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

// --- XBE-20: Legends perk trees ---

local categories = {Weapon = "WeaponTrees", Defense = "DefenseTrees", Traits = "TraitsTrees", Enemy = "EnemyTrees",
                    Class = "ClassTrees", Profession = "ProfessionTrees", Magic = "MagicTrees"};
// Legends 20 has no Enemy and Profession trees
foreach (cat, list in clone categories) if (!(list in ::Const.Perks)) delete categories[cat];
local function short(_tree) { return _tree.ID.slice(0, -4); }  // "Tree"
local function name(_bg) { return _bg.ClassName.slice(0, -11); }  // "_background"

// The trees a background declares, {category = [names]}, or null.
local function declared(_bg) {
    local map = _bg.m.PerkTreeDynamic;
    if (map == null) return null;
    local out = {};
    foreach (cat, _ in categories) if (cat in map && map[cat].len() > 0) out[cat] <- map[cat].map(short);
    return out;
}

local function perkIds(_bg) {
    local ids = [];
    foreach (row in _bg.m.CustomPerkTree) ids.extend(row);
    return ids;
}

// The perks of these trees the bro's built tree lacks.
local function missing(_bg, _trees) {
    local have = perkIds(_bg), out = [];
    foreach (tree in _trees) foreach (row in tree.Tree) foreach (p in row) if (have.find(p) == null) out.push(p);
    return out;
}

// Per category, the trees the bro's built tree holds whole: declared or drawn by Legends.
local function held(_bg) {
    local out = {};
    foreach (cat, list in categories) {
        local trees = ::Const.Perks[list].Tree.filter(@(_, tree) missing(_bg, [tree]).len() == 0).map(short);
        if (trees.len() > 0) out[cat] <- trees;
    }
    return out;
}

// The backgrounds Legends has its own of and hides get no tree: Legends' default one.
test("XBE-20: XBE backgrounds' Legends perk trees", function (t) {
    local expected = {
        arbalester = {Weapon = ["Crossbow", "Polearm", "Dagger", "Throwing"], Defense = ["MediumArmor"],
            Traits = ["Calm", "Fit", "Agile", "Trained"], Enemy = ["Outlaw"]}
        atilliator = {Weapon = ["Crossbow", "Bow", "Dagger", "Hammer"], Defense = ["ClothArmor"],
            Traits = ["Calm", "Organised", "Intelligent", "Fast"], Profession = ["RepairProfession", "WoodworkingProfession"]}
        barkeep = {Weapon = ["Fists", "Mace", "Cleaver", "Throwing"], Defense = ["ClothArmor"],
            Traits = ["Large", "Sturdy", "Indestructible", "Organised"], Profession = ["ChefProfession", "BarterProfession"]}
        berserker = null
        blacksmith = null
        bodyguard = {Weapon = ["Shield", "Mace", "Sword", "Spear"], Defense = ["HeavyArmor", "MediumArmor"],
            Traits = ["Sturdy", "Indestructible", "Large", "Trained", "Calm"], Enemy = ["Civilization", "Outlaw"]}
        bounty_hunter = {Weapon = ["Crossbow", "Axe", "Cleaver", "Dagger", "Throwing"], Defense = ["LightArmor", "MediumArmor"],
            Traits = ["Vicious", "Devious", "Fast", "Calm"], Enemy = ["Outlaw", "Civilization"], Class = ["BeastClass"]}
        carpenter = {Weapon = ["Hammer", "Axe", "Polearm", "Throwing"], Defense = ["LightArmor"],
            Traits = ["Large", "Sturdy", "Organised", "Indestructible"], Profession = ["WoodworkingProfession", "RepairProfession"]}
        cartographer = {Weapon = ["Dagger", "Polearm", "Spear", "Sling"], Defense = ["ClothArmor"],
            Traits = ["Intelligent", "Organised", "Agile", "Calm"], Profession = ["CaravaneerProfession"]}
        champion = {Weapon = ["Sword", "Mace", "Hammer", "Axe", "Polearm"], Defense = ["HeavyArmor"],
            Traits = ["Trained", "Large", "Indestructible", "Inspirational", "Fit"], Enemy = ["Swordmasters"]}
        cobbler = {Weapon = ["Dagger", "Hammer", "Cleaver", "Throwing"], Defense = ["ClothArmor"],
            Traits = ["Calm", "Organised", "Fit", "Vicious"], Class = ["TailorClass"], Profession = ["RepairProfession"]}
        con_artist = {Weapon = ["Dagger", "Sword", "Throwing", "Crossbow"], Defense = ["ClothArmor", "LightArmor"],
            Traits = ["Devious", "Fast", "Agile", "Intelligent"], Enemy = ["Civilization"], Class = ["ConArtist"],
            Profession = ["BarterProfession"]}
        cook = {Weapon = ["Cleaver", "Dagger", "Mace", "Throwing"], Defense = ["ClothArmor"],
            Traits = ["Large", "Indestructible", "Calm", "Organised"], Profession = ["ChefProfession"]}
        dissenter = {Weapon = ["Dagger", "Polearm", "Sling", "Throwing"], Defense = ["ClothArmor"],
            Traits = ["Martyr", "Sturdy", "Intelligent", "Devious"], Enemy = ["Civilization"]}
        drifter = {Weapon = ["Dagger", "Polearm", "Cleaver", "Sling", "Throwing"], Defense = ["ClothArmor", "LightArmor"],
            Traits = ["Fit", "Fast", "Agile", "Indestructible"], Enemy = ["Outlaw"]}
        druid = {Weapon = ["Polearm", "Fists", "Sling", "Throwing"], Defense = ["LightArmor", "ClothArmor"],
            Traits = ["Intelligent", "Inspirational", "Sturdy", "Calm"], Enemy = ["Beast"], Class = ["HealerClass"],
            Profession = ["HerbalistProfession"], Magic = ["DruidMagic", "StavesMagic"]}
        falconer = {Weapon = ["Bow", "Dagger", "Throwing", "Sling"], Defense = ["ClothArmor", "LightArmor"],
            Traits = ["Agile", "Fast", "Calm", "Devious"], Enemy = ["Beast"]}
        fletcher = {Weapon = ["Bow", "Crossbow", "Throwing", "Dagger"], Defense = ["ClothArmor"],
            Traits = ["Calm", "Organised", "Fast", "Agile"], Profession = ["WoodworkingProfession"]}
        folk_hero = {Weapon = ["Axe", "Polearm", "Flail", "Spear", "Throwing"], Defense = ["MediumArmor", "HeavyArmor"],
            Traits = ["Large", "Sturdy", "Fit", "Inspirational", "Indestructible"], Enemy = ["Outlaw", "Beast"]}
        gardener = {Weapon = ["Polearm", "Cleaver", "Sling", "Throwing"], Defense = ["ClothArmor"],
            Traits = ["Fast", "Fit", "Calm", "Organised"], Profession = ["HerbalistProfession"]}
        hangman = {Weapon = ["Axe", "Polearm", "Cleaver", "Mace"], Defense = ["LightArmor"],
            Traits = ["Calm", "Large", "Vicious", "Sturdy"], Enemy = ["Outlaw"]}
        herbalist = null
        lancer = {Weapon = ["Polearm", "Spear", "Shield", "Mace"], Defense = ["HeavyArmor", "MediumArmor"],
            Traits = ["Trained", "Inspirational", "Intelligent", "Fit"], Enemy = ["Swordmasters"]}
        leper = {Weapon = ["Dagger", "Mace", "Sling", "Polearm"], Defense = ["ClothArmor"],
            Traits = ["Martyr", "Indestructible", "Calm", "Devious"]}
        locksmith = {Weapon = ["Dagger", "Crossbow", "Hammer", "Throwing"], Defense = ["ClothArmor", "LightArmor"],
            Traits = ["Devious", "Intelligent", "Fast", "Organised"], Class = ["ConArtist"], Profession = ["RepairProfession"]}
        master_archer = null
        myrmidon = {Weapon = ["Axe", "Flail", "Spear", "Hammer", "Sword", "Throwing"], Defense = ["MediumArmor"],
            Traits = ["Vicious", "Devious", "Fit", "Fast", "Trained"], Enemy = ["Civilization"]}
        outlander = {Weapon = ["Sword", "Cleaver", "Spear", "Bow"], Defense = ["LightArmor", "MediumArmor"],
            Traits = ["Fast", "Agile", "Devious", "Inspirational", "Fit"], Enemy = ["Civilization"]}
        painter = {Weapon = ["Dagger", "Polearm", "Throwing", "Sling"], Defense = ["ClothArmor"],
            Traits = ["Intelligent", "Inspirational", "Calm", "Fast"]}
        paladin_commander = {Weapon = ["Sword", "Hammer", "Mace", "Flail", "Shield"], Defense = ["HeavyArmor"],
            Traits = ["Trained", "Large", "Sturdy", "Fit", "Indestructible", "Martyr"], Enemy = ["Undead", "Occult"],
            Class = ["FaithClass"]}
        pirate = {Weapon = ["Sword", "Axe", "Dagger", "Spear", "Throwing"], Defense = ["LightArmor"],
            Traits = ["Agile", "Fast", "Fit", "Vicious", "Devious"], Enemy = ["Civilization"], Class = ["BeastClass"]}
        roofer = {Weapon = ["Hammer", "Mace", "Polearm", "Throwing"], Defense = ["LightArmor"],
            Traits = ["Agile", "Fit", "Sturdy", "Calm"], Profession = ["RepairProfession"]}
        skirmisher = {Weapon = ["Throwing", "Spear", "Axe", "Sling", "Shield"], Defense = ["LightArmor"],
            Traits = ["Fast", "Agile", "Fit", "Trained", "Vicious"], Enemy = ["Civilization"]}
        surgeon = {Weapon = ["Cleaver", "Sword", "Dagger", "Crossbow"], Defense = ["ClothArmor"],
            Traits = ["Intelligent", "Calm", "Organised", "Trained"], Class = ["HealerClass"], Profession = ["HealerProfession"]}
        torturer = {Weapon = ["Cleaver", "Dagger", "Flail", "Mace"], Defense = ["ClothArmor", "LightArmor"],
            Traits = ["Vicious", "Large", "Calm", "Devious"], Enemy = ["Civilization", "Outlaw"]}
        town_watchman = {Weapon = ["Spear", "Mace", "Crossbow", "Shield", "Polearm"], Defense = ["MediumArmor"],
            Traits = ["Fit", "Sturdy", "Trained", "Calm"], Enemy = ["Outlaw"]}
    };
    local errors = [], stop = ::Tales.catchErrors(errors);
    local got = {}, lacking = [], drawn = {};
    foreach (path in ::XBET.backgrounds()) {
        local bg = ::XBET.recruit(path).getBackground();
        got[name(bg)] <- declared(bg);
        local map = bg.m.PerkTreeDynamic == null ? bg.m.PerkTreeDynamicBase : bg.m.PerkTreeDynamic;
        foreach (cat, trees in map) foreach (p in missing(bg, trees)) lacking.push([name(bg), cat, p]);
        drawn[name(bg)] <- held(bg);
    }
    ::World.getTemporaryRoster().clear();
    stop();
    t.probe("held trees", drawn);
    // Trees this Legends version lacks are skipped, see ::XBE.perkTrees()
    foreach (bg, trees in expected) if (trees != null) foreach (cat, names in clone trees) {
        local have = names.filter(@(_, n) cat in categories && (n + "Tree") in ::Const.Perks);
        if (have.len() > 0) trees[cat] = have; else delete trees[cat];
    }
    t.eq(got, expected, "{background = declared trees}");
    t.eq(lacking, [], "[background, category, perk] declared but not in the built tree");
    t.eq(errors, [], "errors");
});

// Reforged's getPerkGroupCollectionMin deltas, on Legends' default mins: weapon 8, armor 2 (Defense), shared 7 (Traits).
test("XBE-20: XBE bros' Legends tree counts follow their Reforged collection mins", function (t) {
    local got = {};
    foreach (n in ["cook", "bodyguard", "cartographer"]) {
        local trees = held(::XBET.recruit("hackflows/" + n + "_background").getBackground());
        got[n] <- ["Weapon", "Defense", "Traits"].map(@(cat) cat in trees ? trees[cat].len() : 0);
    }
    ::World.getTemporaryRoster().clear();
    t.eq(got, {cook = [7, 2, 7], bodyguard = [9, 3, 7], cartographer = [7, 1, 8]}, "{background = [weapon, defense, traits trees]}");
});

// The first perk of that tier in the bro's declared trees it may take, the class and profession ones first, or null.
local function pick(_bro, _tier) {
    local map = _bro.getBackground().m.PerkTreeDynamic || {};
    foreach (cat in ["Class", "Profession", "Magic", "Enemy", "Weapon", "Defense", "Traits"])
        foreach (tree in cat in map ? map[cat] : [])
            if (_tier < tree.Tree.len())
                foreach (p in tree.Tree[_tier])
                    if (_bro.isPerkUnlockable(::Const.Perks.PerkDefObjects[p].ID)) return ::Const.Perks.PerkDefObjects[p].ID;
    return null;
}

// Each XBE bro takes a tier 1, 2 and 3 perk of its declared trees.
// The backgrounds Legends has its own of are never hired.
test("XBE-20: XBE bros level up, pick perks of their trees and keep them through save and load", function (t) {
    local errors = [], stop = ::Tales.catchErrors(errors);
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    local hidden = ["berserker", "blacksmith", "herbalist", "master_archer"];
    local picked = {}, before = {};
    foreach (path in ::XBET.backgrounds()) {
        if (hidden.find(split(path, "/").top().slice(0, -11)) != null) continue;
        local bro = ::Tales.hire(path), bg = bro.getBackground();
        bro.m.XP = ::Math.max(bro.m.XP, ::Const.LevelXP[3]);  // level 4 at least: 3 perk points
        bro.updateLevel();
        local perks = [];
        foreach (tier in [0, 1, 2]) {
            local id = pick(bro, tier);
            if (id == null) continue;
            bro.unlockPerk(id);
            perks.push(id);
        }
        picked[name(bg)] <- perks;
        before[name(bg)] <- [bro.getLevel(), perks.map(@(id) bro.getSkills().hasSkill(id)), bg.m.CustomPerkTree];
    }
    t.probe("picked", picked);
    local short3 = [];
    foreach (bg, perks in picked) if (perks.len() != 3) short3.push(bg);
    t.eq(short3, [], "backgrounds that picked fewer than 3 perks");
    t.save("xbe_perks");
    yield t.load("xbe_perks");
    stop();
    local after = {};
    foreach (bro in t.roster()) {
        local bg = bro.getBackground();
        after[name(bg)] <- [bro.getLevel(), picked[name(bg)].map(@(id) bro.getSkills().hasSkill(id)), bg.m.CustomPerkTree];
    }
    t.eq(after, before, "{background = [level, perks held, perk tree]} after load");
    t.eq(errors, [], "errors");
});
