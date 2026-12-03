::XBET <- {};

// XBE's backgrounds, as setStartValuesEx takes them: "hackflows/druid_background".
::XBET.backgrounds <- function () {
    local prefix = "scripts/skills/backgrounds/";
    return ::IO.enumerateFiles(prefix + "hackflows/").map(@(f) f.slice(prefix.len()));
}

// A recruit of the temporary roster, as events make theirs; the caller clears the roster.
::XBET.recruit <- function (_background) {
    local bro = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx([_background]);
    return bro;
}

::XBET.traitIds <- function (_bro) {
    local ids = [];
    foreach (s in _bro.getSkills().getAllSkillsOfType(::Const.SkillType.Trait))
        if (s.getID().find("trait.") == 0) ids.push(s.getID());
    return ids;
}

// The first active attached location of that class in any settlement, or null.
::XBET.location <- function (_className) {
    foreach (town in ::World.EntityManager.getSettlements())
        foreach (loc in town.getAttachedLocations())
            if (loc.ClassName == _className && loc.isActive()) return loc;
    return null;
}

// The hangman vs criminal event fired as the event manager does (its score updated first), answered by hand.
::XBET.fireHangmanEvent <- function () {
    ::Tales.Autoplay = false;
    local ev = ::World.Events.getEvent("event.hackflows_hangman_vs_criminal");
    if (!::World.Events.fire(ev.getID())) throw "the hangman event didn't fire";
    return ev;
}

// The slots of the start equipment, as onAddEquipment rolls it.
local slots = ["Body", "Head", "Mainhand", "Offhand"];
::XBET.gear <- function (_bro) {
    local items = _bro.getItems();
    return slots.map(function (s) { local it = items.getItemAtSlot(::Const.ItemSlot[s]); return it == null ? null : it.getID(); });
}
