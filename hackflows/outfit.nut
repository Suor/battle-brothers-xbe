// Start equipment by vanilla id: under Legends its layered version, as Legends dresses its own backgrounds
::XBE.armor <- function (_id) {
    if ("Legends" in getroottable()) return ::Const.World.Common.pickArmor([[1, _id]]);
    return ::new("scripts/items/armor/" + _id);
}

::XBE.helmet <- function (_id) {
    if ("Legends" in getroottable() && _id in ::Const.LegendMod.Helmets) return ::Const.World.Common.pickHelmet([[1, _id]]);
    return ::new("scripts/items/helmets/" + _id);
}

// Named loot of a lair: under Legends its pick builds the layered ones, as its own lairs do
::XBE.namedHelmet <- function (_list) {
    if ("Legends" in getroottable()) return ::Const.World.Common.pickHelmet(::Const.World.Common.convNameToList(_list));
    return ::new("scripts/items/" + _list[::Math.rand(0, _list.len() - 1)]);
}

::XBE.namedArmor <- function (_list) {
    if ("Legends" in getroottable()) return ::Const.World.Common.pickArmor(::Const.World.Common.convNameToList(_list));
    return ::new("scripts/items/" + _list[::Math.rand(0, _list.len() - 1)]);
}

// A crafted named armor; under Legends its priciest named layer, whose name it shows, takes the name and the fatigue:
// only named parts and the base keep them in a save
::XBE.masterwork <- function (_id, _name, _stamina = null) {
    local item = ::XBE.armor(_id), named = item;
    if ("Legends" in getroottable())
        foreach (u in item.m.Upgrades) if (u != null && u.isNamed() && (named == item || u.getValue() > named.getValue())) named = u;
    named.m.Name = _name;
    if (_stamina != null) named.m.StaminaModifier = _stamina;
    return item;
}

// The name a stash shows: a Legends layered armor's tells its named layer
::XBE.itemName <- @(_item) ::std.Util.isIn("makeName", _item) ? _item.makeName() : _item.getName();
