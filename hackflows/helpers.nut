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
