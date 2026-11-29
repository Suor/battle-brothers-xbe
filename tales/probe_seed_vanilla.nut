// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_hooks

// The map print of the seed without XBE, for tale_seed.nut
local function mapPrint() {
    local out = [];
    foreach (s in ::World.EntityManager.getSettlements()) {
        local c = s.getTile().SquareCoords;
        out.push(s.getName() + "@" + c.X + "," + c.Y);
    }
    out.sort();
    local h = 0;
    foreach (line in out) foreach (ch in line) h = (h * 31 + ch) % 1000000007;
    return out.len() + ":" + h;
}

test("vanilla map print", function (t) {
    t.log("MAPPRINT " + mapPrint());
});
