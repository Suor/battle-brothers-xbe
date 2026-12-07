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

// See ::XBE.legendsModifiers()
::mods_hookExactClass("skills/backgrounds/character_background", function (o) {
    local onUpdate = o.onUpdate;
    o.onUpdate = function (_properties) {
        onUpdate(_properties);
        if ("XBE_Modifiers" in this.m) foreach (key, value in this.m.XBE_Modifiers) _properties.Modifiers[key] += value;
    }
});

// The stash slots XBE events gave, see ::XBE.addStash()
if ("Stash" in ::Legends) {
    local getSize = ::Legends.Stash.getSize;
    ::Legends.Stash.getSize = @() getSize() + ::World.Flags.getAsInt("XBE_Stash");
}

// Legends has its own of these: ours leave its hiring and its events take its ones for ours.
// Lists are cleaned in place: the draft hooks captured them.
local own = ["berserker", "blacksmith", "herbalist", "master_archer"];
foreach (name in own) ::XBE.BackgroundIds[name].push("background.legend_" + name);
// Legends' surgeon comes only from the Holy War: ours is still hired, his takes our events
::XBE.BackgroundIds.surgeon.push("background.legend_surgeon");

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
// No female bros: Legends 19's GenderEquality off, Legends 20's FemaleGenderPercent at 0
local function femaleBros() {
    local settings = ::Legends.Mod.ModSettings;
    if (settings.hasSetting("GenderEquality")) return settings.getSetting("GenderEquality").getValue() != "Disabled";
    return settings.getSetting("FemaleGenderPercent").getValue() > 0;
}
::mods_hookExactClass("entity/tactical/player", function (o) {
    local setStartValuesEx = o.setStartValuesEx;
    o.setStartValuesEx = function (_backgrounds, _addTraits = true, _gender = -1, _addEquipment = true) {
        if (femaleBros()) {
            local list = _backgrounds.filter(@(_, bg) bg != "hackflows/fletcher_background");
            if (list.len() > 0) _backgrounds = list;
        }
        return setStartValuesEx(_backgrounds, _addTraits, _gender, _addEquipment);
    }
});