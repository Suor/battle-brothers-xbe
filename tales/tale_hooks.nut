// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, hardened, legends-19, legends-20
// mods: mod_backgrounds_and_events@dev stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened
//       19: mod_legends~=19.4
//       20: mod_legends

// Our drafts in every class there is, not only those the campaign's map has got.

local function classes(_dir) {
    local out = ::IO.enumerateFiles("scripts/entity/world/" + _dir);
    out.sort();
    return out;
}
local function isXbe(_bg) { return typeof _bg == "string" && _bg.find("hackflows/") == 0; }
local function ours(_list) { return _list.filter(@(_, bg) isXbe(bg)); }

// These don't call their parent
local alone = ["temple_oriental_building", "goat_herd_oriental_location"];

// A child calls its parent's code, so ours come once for each class of the line, the eldest first.
// A parent delegates to its child, hence the raw access.
local function expected(_obj, _data) {
    local line = [];
    for (local c = _obj; c != null;) {
        line.insert(0, c.rawget("ClassName"));
        if (alone.find(line[0]) != null) break;
        // Not in the loop's step: Squirrel miscompiles a ternary there
        c = c.rawin("SuperName") ? c.rawget(c.rawget("SuperName")) : null;
    }
    local out = [];
    foreach (name in line) if (name in _data) out.extend(ours(_data[name]));
    return out;
}

local function check(t, _dir, _data) {
    local wrong = [], seen = [];
    foreach (script in classes(_dir)) {
        local obj = ::new(script), list = [];
        obj.onUpdateDraftList(list);
        local want = expected(obj, _data);
        if (want.len() > 0) seen.push(obj.ClassName);
        if (!::Tales.equal(ours(list), want)) wrong.push([obj.ClassName, ours(list), want]);
    }
    t.probe("with ours", seen);
    t.eq(wrong, [], "[class, our drafts, expected]");
}

test("buildings of every kind draft ours once, oriental ones too", function (t) {
    check(t, "settlements/buildings/", ::XBE.Data.BuildingDrafts);
});
test("attached locations of every kind draft ours once", function (t) {
    check(t, "attached_location/", ::XBE.Data.AttachedLocationDrafts);
});

// Folk Hero comes to 35% of the towns, once. Legends 19 never makes these towns, only its own.
if (!::Tales.factor("19")) test("settlements of every kind draft ours once", function (t) {
    local wrong = [], seen = 0, data = ::XBE.Data.SettlementDrafts, folk = "hackflows/folk_hero_background";
    foreach (script in classes("settlements/")) {
        local name = split(script, "/").top();
        if (!(name in data) || data[name].len() == 0) continue;
        seen++;
        local town = ::new(script), got = ours(town.m.DraftList), want = expected(town, data);
        if (got.len() == want.len() + 1 && got.top() == folk) got.pop();
        if (!::Tales.equal(got, want)) wrong.push([name, got, want]);
    }
    t.eq([seen, wrong], [data.filter(@(_, l) l.len() > 0).len(), []], "[kinds, [kind, ours, expected]]");
});

local farthestSeen = function (_from) {
    local size = ::Tactical.getMapSize(), far = 0;
    for (local x = 0; x < size.X; x++) for (local y = 0; y < size.Y; y++) {
        local tile = ::Tactical.getTileSquare(x, y);
        if (tile.IsVisibleForPlayer) far = ::Math.max(far, _from.getDistanceTo(tile));
    }
    return far;
}

test("our falconer releases a falcon for free and sees 16 tiles, others pay", function (t) {
    local bros = t.state.bros <- [
        ::Tales.hire("hackflows/falconer_background"), ::Tales.hire("farmhand_background")];
    foreach (bro in bros) ::Tales.equip(bro, ::new("scripts/items/accessory/falcon_item"));
    t.state.spent <- [];
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([
        function (t) {
            foreach (bro in t.state.bros) {
                local skill = bro.getSkills().getSkillByID("actives.release_falcon");
                local cost = skill.getActionPointCost();
                bro.setActionPoints(9);
                skill.use(::Tales.freeNear(bro));  // Hardened aims it
                t.state.spent.push([(9 - bro.getActionPoints()) / cost, skill.m.Item.isReleased()]);
                if (t.state.spent.len() == 1) t.state.seen <- farthestSeen(bro.getTile());
            }
        },
        @(t) ::Tales.killAll(t.roster()[0])
    ])});
    t.eq(t.state.spent, [[0, true], [1, true]], "[share of the cost paid, released]");
    t.eq(t.state.seen, 16, "how far the falconer's falcon sees");
});

test("an item's description of ours survives a save", function (t) {
    local bro = t.roster()[0], id = bro.getID();
    local item = ::new("scripts/items/weapons/named/named_axe");
    ::XBE.describe(item, "Made for this tale.");
    ::Tales.equip(bro, item);
    t.save("xbe_described");
    yield t.load("xbe_described");
    bro = t.roster().filter(@(_, b) b.getID() == id)[0];
    t.eq(bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand).m.Description, "Made for this tale.", "description");
});

// Vanilla shows them only once the company moves or time goes
test("enemies nearby are seen right after a load", function (t) {
    local at = ::World.State.getPlayer().getTile().SquareCoords, tile = ::World.getTileSquare(at.X + 1, at.Y);
    local party = ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits)
        .spawnEntity(tile, "Tale Brigands", false, ::Const.World.Spawn.BanditRaiders, 100);
    party.setVisibleInFogOfWar(false);
    t.save("xbe_seen");
    yield t.load("xbe_seen");
    local found = null;
    foreach (e in ::World.getAllEntitiesAtPos(::World.State.getPlayer().getPos(), 400.0))
        if (e.getName() == "Tale Brigands") found = e;
    t.eq([found != null, found != null && found.isHiddenToPlayer()], [true, false], "[there, hidden]");
});
