// Start equipment by vanilla id: under Legends its layered version, as Legends dresses its own backgrounds
::XBE.armor <- function (_id) {
    if ("Legends" in getroottable()) return ::Const.World.Common.pickArmor([[1, _id]]);
    return ::new("scripts/items/armor/" + _id);
}

::XBE.helmet <- function (_id) {
    if ("Legends" in getroottable() && _id in ::Const.LegendMod.Helmets) return ::Const.World.Common.pickHelmet([[1, _id]]);
    return ::new("scripts/items/helmets/" + _id);
}
