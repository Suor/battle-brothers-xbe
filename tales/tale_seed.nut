// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_backgrounds_and_events@dev mod_hooks
// include: lib/helpers.nut

// probe_seed_vanilla.nut prints the map the seed makes without XBE.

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

if (::Tales.Lang == "en") test("the campaign seed makes the same map as without XBE", function (t) {
    t.eq(mapPrint(), "21:79740827", "settlements and their tiles, as probe_seed_vanilla.nut prints them");
});

test("towns made with the campaign get XBE's backgrounds", function (t) {
    local drafts = ::XBE.Data.SettlementDrafts;
    local towns = ::World.EntityManager.getSettlements().filter(@(_, s) s.ClassName in drafts && drafts[s.ClassName].len() > 0);
    local missing = towns.filter(@(_, s) s.m.DraftList.find(drafts[s.ClassName][0]) == null);
    t.eq([towns.len(), missing.len()], [towns.len(), 0], "[towns, without their XBE backgrounds]");
});
