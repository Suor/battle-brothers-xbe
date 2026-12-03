// Legends grows the roster by reputation tiers up to the origin's max and sizes the stash by its modifier
::XBE.setRosterSize <- function (_origin, _size, _combat = null) {
    if ("Legends" in getroottable()) {
        _origin.m.RosterTierMax = ::Const.Roster.getTierForSize(_size);
        if (_combat != null) _origin.m.RosterTierMaxCombat = ::Const.Roster.getTierForInCombatSize(_combat);
    } else {
        ::World.Assets.m.BrothersMax = _size;
        if (_combat != null) ::World.Assets.m.BrothersMaxInCombat = _combat;
    }
    if (_combat != null) ::World.Assets.m.BrothersScaleMax = _combat;
}

// Legends computes the stash after onSpawnAssets, so call it from there
::XBE.shrinkStash <- function (_origin, _n) {
    if ("Legends" in getroottable()) _origin.m.StashModifier -= _n;
    else ::World.Assets.getStash().resize(::World.Assets.getStash().getCapacity() - _n);
}

// Stash slots an event gives: Legends recounts the stash from its parts, so there they are a part, kept in a flag
::XBE.addStash <- function (_n) {
    if ("Legends" in getroottable() && "Stash" in ::Legends) {
        ::World.Flags.increment("XBE_Stash", _n);
        ::Legends.Stash.resize();
    } else {
        ::World.Assets.getStash().resize(::World.Assets.getStash().getCapacity() + _n);
    }
}

// Background ids XBE events take for a role, other mods' alike backgrounds added
::XBE.BackgroundIds <- {
    berserker = ["background.hackflows_berserker"]
    blacksmith = ["background.hackflows_blacksmith"]
    fletcher = ["background.hackflows_fletcher"]
    herbalist = ["background.hackflows_herbalist"]
    master_archer = ["background.hackflows_master_archer"]
    surgeon = ["background.hackflows_surgeon"]
};
// Tests of a background a role takes beyond its ids, by role
::XBE.BackgroundTests <- {};
::XBE.isBackground <- function (_bro, _key) {
    local bg = _bro.getBackground();
    return ::XBE.BackgroundIds[_key].find(bg.getID()) != null
        || _key in ::XBE.BackgroundTests && ::XBE.BackgroundTests[_key](bg);
}
