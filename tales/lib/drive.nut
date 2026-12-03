// Drives XBE through the game, shared by tale_drive*.nut: hiring, events, items, battles, save/load.
::XBED <- {};

local function isXbe(_bg) { return _bg.find("hackflows/") == 0; }
local function countXbe(_list) { local n = 0; foreach (bg in _list) if (isXbe(bg)) n++; return n; }

// A settlement's draft list as its roster update takes it: Legends rebuilds it through getDraftList().
local function draftList(_town) { return ::std.Util.isIn("getDraftList", _town) ? _town.getDraftList() : _town.m.DraftList; }

// XBE's list for a settlement: Legends' own types take the list of their vanilla twin of the same size or smaller.
local function xbeList(_town) {
    local name = _town.ClassName, data = ::XBE.Data.SettlementDrafts;
    if (name.find("legends_") != 0) return name in data ? data[name] : null;
    local sizes = ["small", "medium", "large"];
    for (local i = _town.getSize() - 1; i >= 0; i--) {
        local twin = sizes[i] + "_" + name.slice(8);
        if (twin in data) return data[twin];
    }
    return null;
}

::XBED.townDrafts <- function (t) {
    local noData = [], short = [];
    foreach (town in ::World.EntityManager.getSettlements()) {
        local name = town.ClassName, list = xbeList(town);
        if (list == null) { noData.push(name); continue; }
        local got = countXbe(draftList(town)), want = list.len();
        if (got < want) short.push([name, got, want]);
    }
    t.eq(::Tales.uniq(noData, true), [], "settlement classes XBE has no drafts for");
    t.eq(short, [], "[settlement, XBE drafts, XBE's list]");
}

local function drafts(_thing) {
    local list = [];
    _thing.onUpdateDraftList(list);
    return list;
}

::XBED.buildingDrafts <- function (t) {
    local short = [], seen = {};
    foreach (town in ::World.EntityManager.getSettlements()) {
        foreach (b in town.m.Buildings) {
            if (b == null || !(b.ClassName in ::XBE.Data.BuildingDrafts)) continue;
            local want = countXbe(::XBE.Data.BuildingDrafts[b.ClassName]);
            if (want == 0) continue;
            seen[b.ClassName] <- true;
            local got = countXbe(drafts(b));
            if (got < want) short.push([b.ClassName, got, want]);
        }
    }
    t.probe("buildings", ::Tales.uniq(::std.Table.keys(seen), true));
    t.eq(::Tales.uniq(short), [], "[building, XBE drafts, XBE's list]");
}

::XBED.locationDrafts <- function (t) {
    local short = [], seen = {};
    foreach (town in ::World.EntityManager.getSettlements()) {
        foreach (loc in town.getAttachedLocations()) {
            if (!loc.isActive() || !(loc.ClassName in ::XBE.Data.AttachedLocationDrafts)) continue;
            local want = ::XBE.Data.AttachedLocationDrafts[loc.ClassName].len();
            if (want == 0) continue;
            seen[loc.ClassName] <- true;
            local got = countXbe(drafts(loc));
            if (got < want) short.push([loc.ClassName, got, want]);
        }
    }
    t.probe("locations", seen.len());
    t.eq(::Tales.uniq(short), [], "[location, XBE drafts, XBE's list]");
}

::XBED.archeryContest <- function (t) {
    local s = ::new("scripts/entity/world/settlements/situations/archery_contest_situation");
    local list = drafts(s);
    t.eq(list.filter(@(_, bg) bg == "hackflows/arbalester_background").len(), 11, "arbalesters in an archery contest's drafts");
}

// Rosters of every town rolled a few times: XBE recruits show up, made with their own background.
::XBED.recruits <- function (t) {
    local seen = {}, wrong = [], total = 0;
    foreach (town in ::World.EntityManager.getSettlements()) {
        if (!town.isEnterable()) continue;
        for (local i = 0; i < 3; i++) {
            town.updateRoster(true);
            foreach (bro in ::World.getRoster(town.getID()).getAll()) {
                local bg = bro.getBackground();
                total++;
                if (bg.getID().find("background.hackflows_") != 0) continue;
                if (bg.getID() != "background.hackflows_" + bg.ClassName.slice(0, -11)) wrong.push([bg.getID(), bg.ClassName]);
                seen[bg.ClassName] <- (bg.ClassName in seen ? seen[bg.ClassName] : 0) + 1;
            }
        }
    }
    t.probe("recruits", total);
    t.probe("XBE recruits", seen);
    t.eq(seen.len() > 0, true, "XBE recruits");
    t.eq(wrong, [], "XBE recruits with a mismatched background");
}

// --- Events ---

local function skill(_id) {
    local kind = split(_id, ".")[0], name = split(_id, ".")[1];
    if (kind == "trait") return "scripts/skills/traits/" + name + "_trait";
    if (_id == "injury.missing_nose") return "scripts/skills/injury_permanent/missing_nose_injury";
    return "scripts/skills/injury/" + name + "_injury";
}

// _spec: [background, level, [skill ids], gender]; a gender only under Legends, its setStartValuesEx takes one.
local function hire(_spec) {
    local bro;
    if (_spec.len() > 3) {
        bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
        bro.setStartValuesEx([_spec[0]], true, _spec[3]);
    } else {
        bro = ::Tales.hire(_spec[0]);
    }
    if (_spec.len() > 1 && _spec[1] > 1) {
        bro.m.Level = _spec[1];
        bro.m.XP = ::Const.LevelXP[_spec[1] - 1];
    }
    if (_spec.len() > 2) foreach (id in _spec[2]) {
        bro.getSkills().removeByID(id);
        bro.getSkills().add(::new(skill(id)));
    }
    return bro;
}

local function itemIds() {
    local ids = [];
    foreach (it in ::World.Assets.getStash().getItems()) if (it != null) ids.push(it.getID());
    foreach (bro in ::World.getPlayerRoster().getAll()) foreach (it in bro.getItems().getAllItems()) ids.push(it.getID());
    ids.sort();
    return ids;
}

local function stashItems() { return ::World.Assets.getStash().getItems().filter(@(_, it) it != null); }

local function baseProps(_bro) {
    local p = _bro.getBaseProperties();
    return [p.Bravery, p.Hitpoints, p.Stamina, p.MeleeDefense];
}

// Reforged wraps names read inside an event in its tooltip tags, so they stick in item names, vanilla's alike
local function plain(_s) {
    local re = regexp(@"\[/?[0-9=]+\]"), out = "", from = 0;
    while (true) {
        local m = re.search(_s, from);
        if (m == null) return out + _s.slice(from);
        out += _s.slice(from, m.begin);
        from = m.end;
    }
}

local function diff(_after, _before) {
    local out = [];
    foreach (i, v in _after) out.push(v - _before[i]);
    return out;
}

local function added(_before, _after) {
    local left = clone _before, out = [];
    foreach (id in _after) {
        local i = left.find(id);
        if (i == null) out.push(id); else left.remove(i);
    }
    return out;
}

// Math.rand(1, 100) drawn for a local `bro` answers _roll(bro); returns the undo.
local function pinRoll(_roll) {
    local rand = ::Math.rand;
    ::Math.rand = function (...) {
        if (vargv.len() == 0) return rand();
        local c = ::getstackinfos(2);
        if (vargv[0] != 1 || vargv[1] != 100 || c == null || !("bro" in c.locals)) return rand(vargv[0], vargv[1]);
        return _roll(c.locals.bro);
    };
    return function () { ::Math.rand = rand; };
}

// _spec: bros = [[background, level, [skill ids]], ...], items = [script tails], day = true/false/null,
// pad = roster size to fill with farmhands, battle = fight thugs first, storm = the weakest lair of that faction type stormed
// first, money and reputation added,
// grumpy = bros made unhappy, cart = the cart bought at the campfire, nearTown = the company moved into the nearest friendly northern village,
// or the nearest town a function takes, terrain = [TerrainType names] the company moved onto the nearest tile of one, ammo = [min, max] ammunition the event gives, counted from none,
// roll = function (bro) what Math.rand(1, 100) answers for him during the event,
// check = function (t, d) given what the event did: d = {items = [[id, name, stamina]], money, reputation, stash slots,
// name = the first bro's name, mood = his mood change, moods = each hired bro's, props = his base Bravery, Hitpoints, Stamina, MeleeDefense change},
// reload = saved and loaded before the check, d.stashAfterLoad the stash slots then.
::XBED.event <- function (_name, _spec) {
    return function (t) {
        local spec = _spec;
        if ("day" in spec) while (::World.getTime().IsDaytime != spec.day) yield t.days(0.1, {quiet = true});
        if ("battle" in spec) {
            ::Tales.toughen();
            yield t.battle({entities = ::Tales.thugs(2)});
        }
        if ("storm" in spec) {
            ::Tales.toughen(null, true);
            local undrop = ::Tales.tolerateRfAI();
            yield t.battle({location = ::Tales.lair(spec.storm)});
            undrop();
            t.probe("storm", t.result.survivors);
        }
        local hired = ("bros" in spec ? spec.bros : []).map(hire);
        while (::World.getPlayerRoster().getSize() < ("pad" in spec ? spec.pad : 5)) ::Tales.hire("farmhand_background");
        foreach (item in ("items" in spec ? spec.items : [])) ::World.Assets.getStash().add(::new("scripts/items/" + item));
        if ("money" in spec) ::World.Assets.addMoney(spec.money);
        if ("reputation" in spec) ::World.Assets.addBusinessReputation(spec.reputation);
        if ("nearTown" in spec) {
            local fits = spec.nearTown == true ? @(s) !s.isMilitary() && !s.isSouthern() && s.isAlliedWithPlayer() : spec.nearTown;
            local town = null, dist = 9999, tile = ::World.State.getPlayer().getTile();
            foreach (s in ::World.EntityManager.getSettlements())
                if (fits(s) && s.getTile().getDistanceTo(tile) < dist) {
                    town = s; dist = s.getTile().getDistanceTo(tile);
                }
            ::World.State.getPlayer().setPos(town.getPos());
            local faction = town.getFactionOfType(::Const.FactionType.Settlement);
            if (!::std.Util.isNull(faction)) faction.addPlayerRelation(50.0);
        }
        if ("terrain" in spec) {
            local types = spec.terrain.map(@(n) ::Const.World.TerrainType[n]), size = ::World.getMapSize();
            local from = ::World.State.getPlayer().getTile(), best = null, dist = 9999;
            for (local x = 0; x < size.X; x++) for (local y = 0; y < size.Y; y++) {
                local tile = ::World.getTileSquare(x, y);
                if (types.find(tile.Type) != null && tile.getDistanceTo(from) < dist) {
                    best = tile; dist = tile.getDistanceTo(from);
                }
            }
            ::World.State.getPlayer().setPos(best.Pos);
        }
        if ("cart" in spec) ::World.Retinue.upgradeInventory();
        if ("grumpy" in spec) foreach (i, bro in ::World.getPlayerRoster().getAll()) if (i < spec.grumpy) bro.worsenMood(5.0, "test");
        if ("ammo" in spec) ::World.Assets.m.Ammo = 0;
        local errors = [], stop = ::Tales.catchErrors(errors), vision = ::Const.World.TerrainTypeVisionRadiusMult;
        local id = _name.find(".") != null ? _name : "event.hackflows_" + _name, ev = ::World.Events.getEvent(id), screens = [], before = itemIds(), thrown = null;
        local a = ::World.Assets, items = stashItems(), was = {money = a.getMoney(), reputation = a.getBusinessReputation(), stash = a.getStash().getCapacity()};
        local bro = hired.len() > 0 ? hired[0] : null, mood = bro == null ? null : bro.getMood(), moods = hired.map(@(b) b.getMood());
        local props = bro == null ? null : baseProps(bro), unpin = @() null;
        try {
            ev.update();
            local score = ev.getScore();
            t.probe("score", score);
            if (score <= 0) { stop(); t.fail("score 0: not set up"); return; }
            ::Tales.Autoplay = false;
            if ("roll" in spec) unpin = pinRoll(spec.roll);
            if (!::World.Events.fire(id)) throw "didn't fire";
            while (::World.Events.m.ActiveEvent != null && screens.len() < 12) {
                screens.push(::World.Events.m.ActiveEvent.m.ActiveScreen.ID);
                ::World.Events.processInput(0);
            }
        } catch (e) { thrown = e; }
        unpin();
        ::Tales.Autoplay = true;
        stop();
        local visionLen = ::Const.World.TerrainTypeVisionRadiusMult.len();
        ::Const.World.TerrainTypeVisionRadiusMult = vision;  // a global: later tests' campaigns read it
        t.eq(visionLen, vision.len(), "terrain types in TerrainTypeVisionRadiusMult");
        t.probe("screens", screens);
        t.probe("items added", added(before, itemIds()));
        t.eq([thrown, errors, ::World.Events.m.ActiveEvent == null], [null, [], true], "[thrown, errors, event over]");
        if ("ammo" in spec) {
            local ammo = ::World.Assets.getAmmo();
            t.eq(ammo >= spec.ammo[0] && ammo <= spec.ammo[1], true, "ammo " + ammo + " in " + spec.ammo[0] + "-" + spec.ammo[1]);
        }
        if (!("check" in spec)) return;
        local d = {
            items = stashItems().filter(@(_, it) items.find(it) == null).map(@(it) [it.getID(), plain(it.getName()), it.getStaminaModifier()])
            money = a.getMoney() - was.money, reputation = a.getBusinessReputation() - was.reputation
            stash = a.getStash().getCapacity() - was.stash
            name = bro == null ? null : plain(bro.getNameOnly()), mood = bro == null ? null : bro.getMood() - mood
            moods = hired.map(@(b, i) b.getMood() - moods[i])
            props = bro == null ? null : diff(baseProps(bro), props)
        };
        if ("reload" in spec) {
            t.save("xbe_event");
            yield t.load("xbe_event");
            d.stashAfterLoad <- ::World.Assets.getStash().getCapacity() - was.stash;
        }
        spec.check(t, d);
    };
}

// Events with a bug open in FOUND_BUGS.md: their tests are named after it.
::XBED.EventBugs <- {
    fletcher_upgrades_large_quiver_of_arrows = 2, fletcher_upgrades_large_quiver_of_bolts = 2,
    town_watchman_improves_scouting = 3, herbalist_cures_sickness = 4, con_artist_scams_townsfolk = 11,
    historian_and_cartographer_pinpoint_famed = 12, carpenter_upgrades_cart = [14, 15],
    locksmith_unlocks_vault = 18, tailor_crafts_masterwork_armor = 16
};
::XBED.eventTest <- function (_name) {
    if (!(_name in ::XBED.EventBugs)) return "event: " + _name;
    local bugs = ::XBED.EventBugs[_name];
    if (typeof bugs != "array") bugs = [bugs];
    return bugs.map(@(n) "XBE-" + n).reduce(@(a, b) a + ", " + b) + ": event: " + _name;
}

local m = "hackflows/";
// The blacksmith's masterworks need the furnaces of a fortress or a southern city
local smithy = @(s) s.isMilitary() || s.isSouthern();
::XBED.Events <- {
    aging_master_archer = {bros = [[m + "master_archer_background", 9]]}
    aging_master_archer_preview = {bros = [[m + "master_archer_background", 6]]}
    arbalester_vs_hunter = {bros = [[m + "arbalester_background"], ["hunter_background"]]}
    atilliator_crafts_masterwork_crossbow = {bros = [[m + "atilliator_background", 8]], day = true, money = 13000}
    atilliator_upgrades_crossbow = {bros = [[m + "atilliator_background", 4]], items = ["weapons/crossbow"]}
    atilliator_upgrades_light_crossbow = {bros = [[m + "atilliator_background", 4]], items = ["weapons/light_crossbow"]}
    barkeep_cures_drunkard = {bros = [[m + "barkeep_background", 2], ["farmhand_background", 1, ["trait.drunkard"]]]}
    barkeep_provides_alcohol = {bros = [[m + "barkeep_background"]], day = true, nearTown = true}
    barkeep_provides_rounds = {bros = [[m + "barkeep_background"]], day = false, nearTown = true}
    blacksmith_crafts_masterwork_armor = {bros = [[m + "blacksmith_background", 8]], day = true, money = 12500, nearTown = smithy,
        check = @(t, d) t.eq([d.money, d.items, d.mood > 0],
            [-6000, [["armor.body.golden_scale", d.name + "'s Masterwork Chestplate of Heroes", -14]], true], "[money, items, mood up]")}
    blacksmith_crafts_masterwork_weapon = {bros = [[m + "blacksmith_background", 8]], day = true, money = 12500, nearTown = smithy,
        check = @(t, d) t.eq([d.money, d.items, d.mood > 0],
            [-6000, [["weapon.hackflows_masterwork_greatsword", d.name + "'s Masterwork Zweihander", -8]], true], "[money, items, mood up]")}
    blacksmith_repairs_armor = {bros = [[m + "blacksmith_background"]], day = true}
    blacksmith_repairs_weapons = {bros = [[m + "blacksmith_background"]], day = true}
    bounty_hunter_joins_company = {day = true, reputation = 2500}
    carpenter_aids_construction_effort = {bros = [[m + "carpenter_background"]], nearTown = true}
    carpenter_lumberjack_quality_wood = {bros = [[m + "carpenter_background"], ["lumberjack_background"]], day = true,
        terrain = ["Forest", "LeaveForest", "AutumnForest"],
        check = @(t, d) t.eq(d.items.map(@(it) it[0]), array(4, "misc.quality_wood"), "items")}
    carpenter_upgrades_cart = {bros = [[m + "carpenter_background", 6]], cart = true, reload = true,
        check = @(t, d) t.eq([d.stash, d.stashAfterLoad, d.mood > 0], [18, 18, true], "[stash slots, after a load, mood up]")}
    cartographer_discovers_location = {bros = [[m + "cartographer_background"]], day = false}
    cobbler_creates_boots = {bros = [[m + "cobbler_background", 7]], pad = 6}
    con_artist_scams_townsfolk = {bros = [[m + "con_artist_background"]], day = true, nearTown = true}
    cobbler_cures_clubfooted = {bros = [[m + "cobbler_background", 2], ["farmhand_background", 1, ["trait.clubfooted"]]]}
    cook_cures_fat = {bros = [[m + "cook_background", 2], ["farmhand_background", 1, ["trait.fat"]]]}
    cook_prepares_delicious_meals = {bros = [[m + "cook_background", 4]]}
    cook_vs_ratcatcher = {bros = [[m + "cook_background"], ["ratcatcher_background"]]}
    cultist_requests_nose_removal = {bros = [[m + "surgeon_background"], ["cultist_background"]]}
    dissenter_challenges_player = {bros = [[m + "dissenter_background"]], day = false, grumpy = 5}
    drifter_joins_company = {bros = [[m + "drifter_background"]], day = true}
    fletcher_recovers_arrows = {battle = true, bros = [[m + "fletcher_background"]], ammo = [25, 35]}
    fletcher_upgrades_large_quiver_of_arrows = {bros = [[m + "fletcher_background", 4]], items = ["ammo/large_quiver_of_arrows"],
        check = @(t, d) t.eq(d.items.map(@(it) it[1]), ["Fletcher's Quiver of Arrows"], "items")}
    fletcher_upgrades_large_quiver_of_bolts = {bros = [[m + "fletcher_background", 4]], items = ["ammo/large_quiver_of_bolts"],
        check = @(t, d) t.eq(d.items.map(@(it) it[1]), ["Fletcher's Quiver of Bolts"], "items")}
    gardener_provides_mysterious_herbs = {bros = [[m + "gardener_background"]]}
    hangman_hangs_wiederganger = {bros = [[m + "hangman_background"]]}
    hangman_vs_criminal = {bros = [[m + "hangman_background"], ["thief_background"]], day = false, grumpy = 5,
        roll = @(b) b.getBackground().getID() == "background.hackflows_hangman" ? 33 : 34,
        check = @(t, d) t.eq(d.moods, [1.0, 0.0], "[hangman's mood change on a roll of 33, thief's on 34]")}
    herbalist_cures_ailing = {bros = [[m + "herbalist_background", 4], ["farmhand_background", 1, ["trait.ailing"]]]}
    herbalist_cures_asthma = {bros = [[m + "herbalist_background", 4], ["farmhand_background", 1, ["trait.asthmatic"]]]}
    herbalist_cures_sickness = {bros = [[m + "herbalist_background", 4], ["farmhand_background", 1, ["injury.sickness"]]]}
    historian_and_cartographer_pinpoint_famed = {bros = [["historian_background"], [m + "cartographer_background"]]}
    lancer_gae_buidhe = {bros = [[m + "lancer_background", 10]]}
    leper_becomes_famous = {bros = [[m + "leper_background", 11]], day = true,
        nearTown = @(s) s.getSize() > 1 && !s.isMilitary() && !s.isSouthern() && s.isAlliedWithPlayer(),
        check = @(t, d) t.eq([d.reputation, d.props, d.mood > 0], [25, [20, 10, 4, 4], true], "[reputation, Bravery, Hitpoints, Stamina, MeleeDefense, mood up]")}
    leper_gets_sick = {bros = [[m + "leper_background"]]}
    locksmith_unlocks_vault = {storm = "Bandits", bros = [[m + "locksmith_background"]],
        check = @(t, d) t.eq([d.money, d.items.map(@(it) it[0]), d.mood > 0],
            [2000, ["weapon.three_headed_flail", "weapon.crypt_cleaver", "weapon.two_handed_hammer"], true], "[money, items, mood up]")}
    painter_and_herbalist_make_dyes = {bros = [[m + "painter_background"], [m + "herbalist_background"]]}
    painter_paints_masterpiece = {bros = [[m + "painter_background", 11]]}
    painter_provides_paint = {bros = [[m + "painter_background"]]}
    roofer_aids_construction_effort = {bros = [[m + "roofer_background"]], nearTown = true}
    skirmisher_trains_stealth = {bros = [[m + "skirmisher_background"]], pad = 6}
    surgeon_cures_temporary_injury = {bros = [[m + "surgeon_background"], ["farmhand_background", 1, ["injury.cut_arm"]]]}
    tailor_crafts_masterwork_armor = {bros = [["tailor_background", 8]], day = true, money = 5000,
        items = ["misc/werewolf_pelt_item", "misc/werewolf_pelt_item"],
        check = @(t, d) t.eq([d.money, d.items.map(@(it) it[1]), d.mood > 0],
            [-500, [d.name + "'s Masterwork Armor"], true], "[money, items, mood up]")}
    tailor_cures_clumsy = {bros = [["tailor_background", 5], ["farmhand_background", 1, ["trait.clumsy"]]]}
    torturer_bestows_bloodthirsty = {bros = [[m + "torturer_background", 3]], pad = 7}
    torturer_removes_craven = {bros = [[m + "torturer_background", 5], ["farmhand_background", 1, ["trait.craven"]]]}
    torturer_removes_fainthearted = {bros = [[m + "torturer_background", 3], ["farmhand_background", 1, ["trait.fainthearted"]]]}
    town_watchman_improves_scouting = {bros = [[m + "town_watchman_background", 10]]}
};

// The event's score with every lair faction but _keep stripped of its lairs: [score, screens, errors, thrown].
local function famedWithLairsOf(_keep) {
    local errors = [], stop = ::Tales.catchErrors(errors), saved = [], screens = [], thrown = null, score = null;
    foreach (type in ["Goblins", "Orcs", "Undead", "Zombies", "Bandits", "Barbarians"]) {
        local f = ::World.FactionManager.getFactionOfType(::Const.FactionType[type]);
        if (f == null || type == _keep) continue;
        saved.push([f, f.m.Settlements]);
        f.m.Settlements = [];
    }
    local id = "event.hackflows_historian_and_cartographer_pinpoint_famed", ev = ::World.Events.getEvent(id);
    try {
        ev.update();
        score = ev.getScore();
        if (score > 0) {
            ::Tales.Autoplay = false;
            if (!::World.Events.fire(id)) throw "didn't fire";
            while (::World.Events.m.ActiveEvent != null && screens.len() < 12) {
                screens.push(::World.Events.m.ActiveEvent.m.ActiveScreen.ID);
                ::World.Events.processInput(0);
            }
        }
    } catch (e) { thrown = e; }
    ::Tales.Autoplay = true;
    stop();
    foreach (s in saved) s[0].m.Settlements = s[1];
    return [score > 0, screens, errors, thrown];
}

::XBED.famedNoLairs <- function (t) {
    hire(["historian_background"]);
    hire([m + "cartographer_background"]);
    t.eq(famedWithLairsOf(null), [false, [], [], null], "[scored, screens, errors, thrown]");
    t.eq(famedWithLairsOf("Bandits"), [true, ["A", "B"], [], null], "[scored, screens, errors, thrown] with bandit lairs only");
}

// The scouting bonus widens the company's vision on top of the game's multipliers, kept in a save, others' vision intact.
::XBED.watchmanVision <- function (t) {
    local errors = [], stop = ::Tales.catchErrors(errors), terrain = clone ::Const.World.TerrainTypeVisionRadiusMult;
    // The company's vision over vanilla's player_party.getVisionRadius
    local function ratio() {
        local p = ::World.State.getPlayer();
        local vanilla = p.m.VisionRadius * ::World.Assets.m.VisionRadiusMult * ::World.getGlobalVisibilityMult()
            * ::Const.World.TerrainTypeVisionRadiusMult[p.getTile().Type] * (::World.Assets.isCamping() ? 0.75 : 1.0);
        return ::Math.round(p.getVisionRadius() / vanilla * 1000) / 1000.0;
    }
    hire([m + "town_watchman_background", 10]);
    local id = "event.hackflows_town_watchman_improves_scouting";
    ::World.Events.getEvent(id).update();
    ::Tales.Autoplay = false;
    ::World.Events.fire(id);
    while (::World.Events.m.ActiveEvent != null) ::World.Events.processInput(0);
    ::Tales.Autoplay = true;
    local got = [ratio(), ::Const.World.TerrainTypeVisionRadiusMult];
    ::Const.World.TerrainTypeVisionRadiusMult = terrain;  // a global: later tests' campaigns read it
    t.eq(got, [1.1, terrain], "[company's vision over vanilla's, terrain mults]");
    t.save("xbe_watchman");
    yield t.load("xbe_watchman");
    t.eq(ratio(), 1.1, "company's vision over vanilla's after load");
    ::World.Retinue.setFollower(0, ::World.Retinue.getFollower("follower.lookout"));
    t.eq([::World.Assets.m.VisionRadiusMult, ratio()], [1.25, 1.1], "[vision mult, company's vision over vanilla's] with the lookout");
    stop();
    t.eq(errors, [], "errors");
}

// --- Items ---

::XBED.Items <- ["ammo/hackflows/huge_quiver_of_arrows", "ammo/hackflows/huge_quiver_of_bolts", "armor/hackflows/paladin_chestplate",
    "helmets/hackflows/paladin_helmet", "weapons/hackflows/excalibur", "weapons/hackflows/gae_buidhe",
    "weapons/hackflows/masterwork_crossbow", "weapons/hackflows/masterwork_greatsword"];

// The item's tooltip in the stash, equipped by a bro and after; errors raise.
::XBED.item <- function (_script) {
    return function (t) {
        local item = ::new("scripts/items/" + _script), bro = ::Tales.hire("hackflows/paladin_commander_background");
        ::World.Assets.getStash().add(item);  // named items get their names there
        local got = [item.getTooltip()[0].text];
        ::World.Assets.getStash().remove(item);
        ::Tales.equip(bro, item);
        got.push(item.getContainer() == null ? null : item.getContainer().getActor().getID() == bro.getID());
        got.push(item.getTooltip()[0].text);
        bro.getItems().unequip(item);
        t.eq(got, [item.getName(), true, item.getName()], "[tooltip title, equipped, equipped tooltip title]");
        ::World.Assets.getStash().add(item);
        local errors = [], stop = ::Tales.catchErrors(errors), thrown = null;
        try { t.save("xbe_item"); } catch (e) { thrown = e; }
        stop();
        t.eq([thrown, errors], [null, []], "[thrown, errors] saving with it in the stash");
    };
}

// --- Bros in battle ---

::XBED.battle <- function (_from, _to) {
    return function (t) {
        local errors = [], stop = ::Tales.catchErrors(errors);
        local bgs = ::XBET.backgrounds().slice(_from, _to), ids = [];
        foreach (i, bg in bgs) {
            local bro = ::Tales.hireTough(bg);
            bro.setPlaceInFormation(i);
            ids.push(bro.getID());
        }
        foreach (bro in t.roster()) if (ids.find(bro.getID()) == null) ::World.getPlayerRoster().remove(bro);
        t.probe("in combat max", ::World.Assets.getBrothersMaxInCombat());
        yield t.battle({entities = ::Tales.thugs(4)});
        t.probe("survivors", t.result.survivors);
        local perks = [];
        foreach (bro in t.roster()) {
            bro.addXP(::Const.LevelXP[9]);
            bro.updateLevel();
            local bg = bro.getBackground();
            perks.push([bg.ClassName, bro.getLevel(), ::std.Util.isIn("CustomPerkTree", bg.m) && bg.m.CustomPerkTree != null ? bg.m.CustomPerkTree.len() : null]);
        }
        t.probe("[background, level, perk tree rows]", perks);
        local backgrounds = t.roster().map(@(b) b.getBackground().ClassName);
        t.save("xbe_battle");
        yield t.load("xbe_battle");
        stop();
        t.eq([backgrounds.len(), t.roster().map(@(b) b.getBackground().ClassName)], [bgs.len(), backgrounds], "[bros, backgrounds after load]");
        t.eq(errors, [], "errors");
    };
}
