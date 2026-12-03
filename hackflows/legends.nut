// Legends only: camp modifiers and background types of XBE backgrounds, as Legends gives its own.
// [background types, {modifier = level in ::Const.LegendMod.ResourceModifiers}]; the backgrounds Legends has
// its own of (berserker, blacksmith, fletcher, herbalist, master_archer) are left out.
::XBE.Legends <- {
    arbalester = [["Combat"], {Ammo = 1, Fletching = 1, Training = 1}]
    atilliator = [["Ranger"], {Ammo = 2, Repair = 1, Barter = 1, ToolConsumption = 1, Fletching = 2}]
    barkeep = [["Lowborn"], {Stash = 1, Barter = 1, Training = 1}]
    bodyguard = [["Combat"], {ArmorParts = 1, Training = 2}]
    bounty_hunter = [["Combat", "ExpertHunter"], {Barter = 1, Stash = 1, Injury = 1, Training = 1}]
    carpenter = [["Lowborn"], {Stash = 1, Repair = 2, Salvage = 1, ToolConsumption = 1}]
    cartographer = [["OffendedByViolence", "Educated"], {Stash = 1, Scout = 3, Gathering = 1}]
    champion = [["Combat", "Crusader"], {ArmorParts = 2, Repair = 1, Training = 3}]
    cobbler = [["Lowborn"], {ArmorParts = 1, Repair = 1, Crafting = 1, Barter = 1, ToolConsumption = 1}]
    con_artist = [["Lowborn", "Outlaw", "Performing"], {Barter = 2, Scout = 1}]
    cook = [["OffendedByViolence"], {Stash = 1, Hunting = 1, Gathering = 1}]
    dissenter = [["OffendedByViolence", "Lowborn"], {Barter = 1, Scout = 1}]
    drifter = [["Lowborn", "Outlaw"], {Stash = 1, Scout = 1, Gathering = 1}]
    druid = [["Druid", "Ranger"], {Stash = 2, Hunting = 2, Scout = 3, Gathering = 3}]
    falconer = [["Ranger", "ExpertHunter"], {Hunting = 2, Scout = 3, Gathering = 1}]
    folk_hero = [["Combat", "Lowborn", "Crusader"], {Stash = 1, Scout = 1, Training = 2}]
    gardener = [["OffendedByViolence", "Lowborn"], {Stash = 1, Gathering = 2}]
    hangman = [["Lowborn"], {Injury = 1}]
    lancer = [["Combat"], {ArmorParts = 1, Stash = 1, Training = 2}]
    leper = [["Lowborn"], {Injury = 2, Gathering = 1}]
    locksmith = [["Lowborn"], {Repair = 1, Salvage = 1, Crafting = 1, ToolConsumption = 1}]
    myrmidon = [["Combat", "Outlaw"], {Scout = 1, Training = 1}]
    outlander = [["Combat", "Noble"], {Scout = 1, Training = 2}]
    painter = [["OffendedByViolence", "Educated"], {Crafting = 1, Barter = 1}]
    paladin_commander = [["Combat", "Crusader"], {ArmorParts = 2, Repair = 2, Salvage = 1, ToolConsumption = 1, Training = 3}]
    pirate = [["Combat", "Outlaw"], {Stash = 1, Hunting = 1, Training = 1}]
    roofer = [["Lowborn"], {Stash = 1, Repair = 1, Salvage = 1}]
    skirmisher = [["Combat", "Lowborn", "Ranger"], {Ammo = 1, Hunting = 1, Scout = 2}]
    surgeon = [["Educated"], {Meds = 3, Healing = 3, Injury = 3, MedConsumption = 2}]
    torturer = [["Lowborn"], {Healing = 1, Injury = 2}]
    town_watchman = [["Lowborn"], {Scout = 2, Training = 1}]
};

local function hookBackground(_script, _data) {
    ::mods_hookExactClass(_script, function (o) {
        local create = o.create;
        o.create = function () {
            create();
            // Legends turns the Is* flags into types inside the base create, before ours sets them
            this.convertToBackgroundType();
            if (_data == null) return;
            foreach (type in _data[0]) this.addBackgroundType(::Const.BackgroundType[type]);
            this.m.Modifiers = clone this.m.Modifiers;
            foreach (mod, level in _data[1])
                this.m.Modifiers[mod] = ::Const.LegendMod.ResourceModifiers[mod == "Gathering" ? "Gather" : mod][level];
        }
    });
}

foreach (file in ::IO.enumerateFiles("scripts/skills/backgrounds/hackflows/")) {
    local name = split(file, "/").top().slice(0, -11);  // "_background"
    hookBackground(file.slice(8), name in ::XBE.Legends ? ::XBE.Legends[name] : null);
}

// Legends' events, camp and skills tell a druid by its id: ours takes it
::mods_hookExactClass("skills/backgrounds/hackflows/druid_background", function (o) {
    local create = o.create;
    o.create = function () {
        create();
        this.m.ID = "background.legend_druid";
    }
});
// Starting Perks by Background doesn't work with Legends yet: this is for when it does
if ("BgPerks" in getroottable()) ::BgPerks.chances.legend_druid <- ::BgPerks.chances.hackflows_druid;

// The stash slots XBE events gave, see ::XBE.addStash()
if ("Stash" in ::Legends) {
    local getSize = ::Legends.Stash.getSize;
    ::Legends.Stash.getSize = @() getSize() + ::World.Flags.getAsInt("XBE_Stash");
}

// Legends has its own of these: ours leave its hiring and its events take its ones for ours.
// Lists are cleaned in place: the draft hooks captured them.
local own = ["berserker", "blacksmith", "herbalist", "master_archer"];
foreach (name in own) ::XBE.BackgroundIds[name].push("background.legend_" + name);

local hidden = own.map(@(n) "hackflows/" + n + "_background");
local function drop(_list) {
    for (local i = _list.len() - 1; i >= 0; i--) if (hidden.find(_list[i]) != null) _list.remove(i);
}
foreach (data in [::XBE.Data.SettlementDrafts, ::XBE.Data.AttachedLocationDrafts, ::XBE.Data.BuildingDrafts])
    foreach (list in data) drop(list);
foreach (name in ["CharacterBackgrounds", "CharacterVillageBackgrounds", "RandomFourGroupABackgrounds",
                  "RandomFourGroupBBackgrounds", "hackflows_CharacterBackgrounds", "AllCharacterBackgrounds"])
    drop(::Const[name]);

// With GenderEquality on Legends' bowyer may be a female Fletcher: she takes our fletcher's events, and ours isn't hired.
// Decided by the bro, not the setting, so a Fletcher hired before it is turned off stays one.
::XBE.BackgroundTests.fletcher <- @(_bg) _bg.getID() == "background.bowyer" && _bg.isBackgroundType(::Const.BackgroundType.Female);
::mods_hookExactClass("entity/tactical/player", function (o) {
    local setStartValuesEx = o.setStartValuesEx;
    o.setStartValuesEx = function (_backgrounds, _addTraits = true, _gender = -1, _addEquipment = true) {
        if (::Legends.Mod.ModSettings.getSetting("GenderEquality").getValue() != "Disabled") {
            local list = _backgrounds.filter(@(_, bg) bg != "hackflows/fletcher_background");
            if (list.len() > 0) _backgrounds = list;
        }
        return setStartValuesEx(_backgrounds, _addTraits, _gender, _addEquipment);
    }
});
