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
