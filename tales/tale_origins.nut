// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, hardened, legends-19, legends-20
// mods: mod_backgrounds_and_events@dev mod_hooks stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened
//       19: mod_legends~=19.4
//       20: mod_legends
// include: lib/helpers.nut
// needs: worldgen

// XBE's four origins started through the menu: their own code, where it picks, sizes, spawns and ends.
local function legends() { return ::Tales.hasMod("mod_legends"); }
local function bg(_path) { return split(_path, "/").top(); }

// The roster and stash limits ::XBE.setRosterSize and ::XBE.shrinkStash set: Legends' origin tiers, vanilla's fields.
local function limits() {
    local a = ::World.Assets, origin = a.getOrigin();
    // The fields, not the getters: Hardened's take 2 off
    if (!legends()) return {size = a.m.BrothersMax, combat = a.m.BrothersMaxInCombat,
        scale = a.m.BrothersScaleMax, stash = a.getStash().getCapacity()};
    return {size = ::Const.Roster.getSizeForTier(origin.getRosterTierMax()),
        combat = ::Const.Roster.getInCombatSizeForTier(origin.m.RosterTierMaxCombat), stash = a.getStash().getCapacity()};
}

// The stash Legends counts from the origin's modifier and the bros'.
local function legendsStash(_modifier) {
    local n = ::Const.LegendMod.MaxResources[::World.Assets.getEconomicDifficulty()].Stash + _modifier;
    foreach (b in ::World.getPlayerRoster().getAll()) n += b.getStashModifier();
    return n;
}

local function expectedLimits(_id) {
    local size = {paladin_commander = [25, 16, -9], treasure_hunters = [12, 12, 0]}[_id];
    if (legends()) return {size = size[0], combat = size[1], stash = legendsStash(size[2])};
    return {size = size[0], combat = size[1], scale = size[1], stash = 99 + size[2]};
}

// The village onSpawnPlayer starts near, as it picks it, and whether the company stands where it may.
local function position(_id) {
    local hunters = _id == "treasure_hunters", village = null;
    foreach (s in ::World.EntityManager.getSettlements()) {
        if (hunters ? !s.isIsolatedFromRoads() && !s.isSouthern() : !s.isMilitary() && !s.isIsolatedFromRoads() && s.getSize() >= 3) {
            village = s.getTile();
            break;
        }
    }
    local tile = ::World.State.getPlayer().getTile(), d = tile.getDistanceTo(village), near = hunters ? 1 : 8;
    return {
        square = abs(tile.SquareCoords.X - village.SquareCoords.X) <= near && abs(tile.SquareCoords.Y - village.SquareCoords.Y) <= near
        distance = hunters ? d > 0 : d > 5, road = tile.HasRoad
        water = tile.Type == ::Const.World.TerrainType.Ocean || tile.Type == ::Const.World.TerrainType.Shore
    };
}

// The hunters' [title, description, wearing body armor and a helmet], ::XBE.armor and ::XBE.helmet picking them.
local function hunters() {
    return ::World.getPlayerRoster().getAll().map(function (b) {
        local gear = ::XBET.gear(b);
        return [b.getTitle(), b.getBackground().getDescription(), gear[0] != null && gear[1] != null];
    });
}

local function expectedHunters() {
    local n = ::World.getPlayerRoster().getAll().map(@(b) b.getNameOnly());
    return [
        ["the Brain", "Once a member of a treasure hunting crew, " + n[0] + " became known as the Brain. He was sure to be able to identify any items of notable repute. He was also the resident expert for deciphering foreign runes and solving riddles. He hopes to bring these abilities and his modest combat skills to bear for the new company.", true],
        ["the Heart", "Once a member of a treasure hunting crew, " + n[1] + " became known as the Heart. Early in life he was a mapmaker, and as a member of the treasure hunters, he helped pinpoint locations of interest. Alongside the Brain, this man was vital in tracking down treasure. And since the brain needs precious blood in order to flow, " + n[1] + " became the heart. He was a major part of the old crew as well, and his defensive capability was always a cut above the rest...relative to other mapmakers, at least.", true],
        ["the Eyes", "Once a member of a treasure hunting crew, " + n[2] + " became known as the Eyes. For a treasure hunting squad, it was always imperative to be able to avoid any unnecessary encounters, as well as to be able to get a quick understanding of the landscape. The falconer hopes to bring some much appreciated ranged utility to the new company.", true]
    ];
}

// Whether each of the random origins' bros is drawn from its list.
local function drawn(_id) {
    local lists = _id == "fearsome_foursome"
        ? [::Const.RandomFourGroupABackgrounds, ::Const.RandomFourGroupBBackgrounds, ::Const.RandomFourGroupBBackgrounds,
           ::Const.RandomFourGroupCBackgrounds]
        : [::Const.AllCharacterBackgrounds, ::Const.AllCharacterBackgrounds, ::Const.AllCharacterBackgrounds,
           ::Const.AllCharacterBackgrounds];
    local bros = ::World.getPlayerRoster().getAll(), got = [];
    foreach (i, b in bros) got.push(i < lists.len() && lists[i].map(bg).find(b.getBackground().ClassName) != null);
    return got;
}

// Treasure Hunters' famed weapon, picked from the game's named weapons.
local function named() {
    return ::World.Assets.getStash().getItems().filter(
        @(_, it) it != null && ::Const.Items.NamedWeapons.find("weapons/named/" + it.ClassName) != null).len();
}

local function newCampaign(t, _id) { return t.newCampaign({origin = "scenario.hackflows_" + _id, seed = "bbtest-xbe"}); }

foreach (id in ["paladin_commander", "treasure_hunters", "fearsome_foursome", "random_four"]) {
    local origin = id;
    if (::Tales.Lang == "en" || origin != "treasure_hunters")
    test((origin == "treasure_hunters" ? "XBE-19: " : "") + "origin " + origin + ": start", function (t) {
        yield newCampaign(t, origin);
        t.eq(::World.Assets.getOrigin().getID(), "scenario.hackflows_" + origin, "origin");
        t.eq(position(origin), {square = true, distance = true, road = true, water = false}, "start position");
        if (origin == "paladin_commander") t.eq(limits(), expectedLimits(origin), "limits");
        if (origin == "treasure_hunters") {
            t.eq(limits(), expectedLimits(origin), "limits");
            t.eq(hunters(), expectedHunters(), "[title, description, armored] per hunter");
            t.eq(named(), 1, "famed weapons in the stash");
        }
        if (origin == "fearsome_foursome" || origin == "random_four")
            t.eq(drawn(origin), [true, true, true, true], "drawn from the origin's list, per bro");
    });
}

// The game keeps one origin object for the session: a second campaign of it gets the same limits.
test("XBE-28: origin paladin_commander: a second campaign keeps its stash", function (t) {
    yield newCampaign(t, "paladin_commander");
    yield newCampaign(t, "paladin_commander");
    t.eq(limits(), expectedLimits("paladin_commander"), "limits of the second campaign");
});

// Days, a save and a load keep the limits onInit sets.
foreach (id in ["paladin_commander", "treasure_hunters"]) {
    local origin = id;
    test("origin " + origin + ": 3 days, save and load", function (t) {
        yield newCampaign(t, origin);
        local want = expectedLimits(origin);
        yield t.days(3, {quiet = true});
        t.eq(limits(), want, "limits after 3 days");
        t.save("origin");
        yield t.load("origin");
        t.eq(limits(), want, "limits after a load");
    });
}

// A battle where t.state.fallen fall, a hired bro winning it.
local function fall(t) {
    t.state.hired <- ::Tales.hireTough("farmhand_background");
    ::Tales.toughen();
    local kill = function (t) {
        foreach (b in t.state.fallen) if (b.isAlive() && b.isPlacedOnMap()) b.kill(null, null, ::Const.FatalityType.Decapitated);
    };
    return t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted(kill, @(t) t.state.hired)});
}

// [won, the fallen off the roster, game over]
local function outcome(t) {
    local alive = t.roster().map(@(b) b.getName());
    local gone = t.state.fallen.filter(@(_, b) alive.find(b.getName()) == null).len() == t.state.fallen.len();
    return [t.result.survivors.enemies == 0, gone, ::World.State.m.IsGameOver];
}

local pcs = @(_bros) _bros.filter(@(_, b) b.getFlags().get("IsPlayerCharacter"));

test("origin paladin_commander: a hired bro falls, the campaign goes on", function (t) {
    yield newCampaign(t, "paladin_commander");
    t.state.fallen <- [::Tales.hire("farmhand_background")];
    local restore = ::Tales.tolerateRfAI();
    yield fall(t);
    restore();
    t.eq(outcome(t), [true, true, false], "[won, the fallen off the roster, game over]");
});

test("origin paladin_commander: the commander falls, game over", function (t) {
    yield newCampaign(t, "paladin_commander");
    t.state.fallen <- pcs(t.roster());
    local restore = ::Tales.tolerateRfAI();
    yield fall(t);
    restore();
    t.eq(outcome(t), [true, true, true], "[won, the fallen off the roster, game over]");
});

test("origin treasure_hunters: two of the three fall, the campaign goes on", function (t) {
    yield newCampaign(t, "treasure_hunters");
    t.state.fallen <- pcs(t.roster()).slice(0, 2);
    local restore = ::Tales.tolerateRfAI();
    yield fall(t);
    restore();
    t.eq(outcome(t), [true, true, false], "[won, the fallen off the roster, game over]");
});

test("origin treasure_hunters: all three fall, game over", function (t) {
    yield newCampaign(t, "treasure_hunters");
    t.state.fallen <- pcs(t.roster());
    local restore = ::Tales.tolerateRfAI();
    yield fall(t);
    restore();
    t.eq(outcome(t), [true, true, true], "[won, the fallen off the roster, game over]");
});
