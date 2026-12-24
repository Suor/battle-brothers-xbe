// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, hardened, legends-19, legends-20
// mods: mod_backgrounds_and_events@dev mod_hooks stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened
//       19: mod_legends~=19.4
//       20: mod_legends
// include: lib/helpers.nut

// Legends 19.4.23 and 20.0.0: see FOUND_BUGS.md, XBE-5 to XBE-10, XBE-13, XBE-17 and XBE-21.
local legends = ::Tales.factor("legends");

// Legends 20 lists its own backgrounds as ids, ours stay script names
local function isXbe(_bg) { return typeof _bg == "string" && _bg.find("hackflows/") == 0; }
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

test((legends ? "XBE-6: " : "") + "hiring: XBE drafts in every settlement's list", {needs = ["worldgen"]}, function (t) {
    local noData = [], short = [];
    foreach (town in ::World.EntityManager.getSettlements()) {
        local name = town.ClassName, list = xbeList(town);
        if (list == null) { noData.push(name); continue; }
        local got = countXbe(draftList(town)), want = list.len();
        if (got < want) short.push([name, got, want]);
    }
    t.eq(::Tales.uniq(noData, true), [], "settlement classes XBE has no drafts for");
    t.eq(short, [], "[settlement, XBE drafts, XBE's list]");
});

local function drafts(_thing) {
    local list = [];
    _thing.onUpdateDraftList(list);
    return list;
}

test("hiring: buildings add their XBE drafts", {needs = ["worldgen"]}, function (t) {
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
});

test("hiring: attached locations add their XBE drafts", {needs = ["worldgen"]}, function (t) {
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
});

test("hiring: an archery contest drafts arbalesters", function (t) {
    local s = ::new("scripts/entity/world/settlements/situations/archery_contest_situation");
    local list = drafts(s);
    t.eq(list.filter(@(_, bg) bg == "hackflows/arbalester_background").len(), 11, "arbalesters in an archery contest's drafts");
});

// Rosters of every town rolled a few times: XBE recruits show up, made with their own background.
test("hiring: XBE recruits show up in towns", {needs = ["worldgen"]}, function (t) {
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
});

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

// _spec: bros = [[background, level, [skill ids]], ...], items = [script tails], day = true/false/null,
// alone = the roster only these bros, pad = roster size to fill with farmhands, battle = fight thugs first (2, or that many), storm = the weakest lair of that faction type stormed
// first, money and reputation added,
// grumpy = bros made unhappy, cart = the cart bought at the campfire, nearTown = the company moved into the nearest friendly northern village,
// or the nearest town a function takes, terrain = [TerrainType names] the company moved onto the nearest tile of one, ammo = [min, max] ammunition the event gives, counted from none,
// rolls = what the event's Math.rand(1, 100) draws answer, in order,
// check = function (t, d) given what the event did: d = {items = [[id, name, stamina]], money, reputation, stash slots,
// name = the first bro's name, mood = his mood change, moods = each hired bro's, props = his base Bravery, Hitpoints, Stamina, MeleeDefense change},
// reload = saved and loaded before the check, d.stashAfterLoad the stash slots then,
// after = seconds passed since the battle before the event scores.
local function event(_name, _spec) {
    return function (t) {
        local spec = _spec;
        if ("day" in spec) while (::World.getTime().IsDaytime != spec.day) yield t.days(0.1, {quiet = true});
        if ("battle" in spec) {
            ::Tales.toughen();
            yield t.battle({entities = ::Tales.thugs(spec.battle == true ? 2 : spec.battle)});
        }
        if ("storm" in spec) {
            ::Tales.toughen(null, true);
            local undrop = ::Tales.tolerateRfAI();
            yield t.battle({location = ::Tales.lair(spec.storm)});
            undrop();
            t.probe("storm", t.result.survivors);
        }
        if ("after" in spec) while (::Time.getVirtualTimeF() - ::World.Events.getLastBattleTime() < spec.after) yield t.days(0.02, {quiet = true});
        local hired = ("bros" in spec ? spec.bros : []).map(hire);
        if ("alone" in spec) foreach (b in clone ::World.getPlayerRoster().getAll()) if (hired.find(b) == null) ::World.getPlayerRoster().remove(b);
        while (::World.getPlayerRoster().getSize() < ("pad" in spec ? spec.pad : "alone" in spec ? 0 : 5)) ::Tales.hire("farmhand_background");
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
        local props = bro == null ? null : baseProps(bro);
        try {
            ev.update();
            local score = ev.getScore();
            t.probe("score", score);
            if (score <= 0) { stop(); t.fail("score 0: not set up"); return; }
            ::Tales.Autoplay = false;
            if ("rolls" in spec) t.rolls(spec.rolls, {range = [1, 100]});
            if (!::World.Events.fire(id)) throw "didn't fire";
            while (::World.Events.m.ActiveEvent != null && screens.len() < 12) {
                screens.push(::World.Events.m.ActiveEvent.m.ActiveScreen.ID);
                ::World.Events.processInput(0);
            }
        } catch (e) { thrown = e; }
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
            items = stashItems().filter(@(_, it) items.find(it) == null).map(@(it) [it.getID(), plain(::XBE.itemName(it)), it.getStaminaModifier()])
            money = a.getMoney() - was.money, reputation = a.getBusinessReputation() - was.reputation
            stash = a.getStash().getCapacity() - was.stash
            name = bro == null ? null : plain(bro.getNameOnly()), mood = bro == null ? null : bro.getMood() - mood
            moods = diff(hired.map(@(b) b.getMood()), moods)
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
local eventBugs = {
    fletcher_upgrades_large_quiver_of_arrows = 2, fletcher_upgrades_large_quiver_of_bolts = 2,
    town_watchman_improves_scouting = 3, herbalist_cures_sickness = 4, con_artist_scams_townsfolk = 11,
    historian_and_cartographer_pinpoint_famed = [12, 22], carpenter_upgrades_cart = [14, 15],
    locksmith_unlocks_vault = [18, 23], tailor_crafts_masterwork_armor = [16, 24], fletcher_recovers_arrows = 23,
    blacksmith_crafts_masterwork_armor = [24, 26], cartographer_discovers_location = 25
};
local function eventTest(_name) {
    if (!(_name in eventBugs)) return "event: " + _name;
    local bugs = eventBugs[_name];
    if (typeof bugs != "array") bugs = [bugs];
    return bugs.map(@(n) "XBE-" + n).reduce(@(a, b) a + ", " + b) + ": event: " + _name;
}

local m = "hackflows/";
// The blacksmith's masterworks need the furnaces of a fortress or a southern city
local smithy = @(s) s.isMilitary() || s.isSouthern();
local events = {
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
        reload = true,
        check = function (t, d) {
            local name = d.name + "'s Masterwork Chestplate of Heroes";
            // under Legends a layered set on a random base, its named layer's name leading
            local prefix = legends ? name + " on " : name;
            t.eq([d.money, d.items.map(@(it) [it[0].slice(0, legends ? 13 : it[0].len()), it[1].slice(0, prefix.len())]), d.mood > 0],
                [-6000, [[legends ? "legend_armor." : "armor.body.golden_scale", prefix]], true], "[money, items: id, name, mood up]");
            // the fatigue and the description are where the name is: under Legends the named layer
            local descs = [];
            foreach (it in ::World.Assets.getStash().getItems()) {
                if (it == null) continue;
                if (!legends) { if (plain(it.getName()) == name) descs.push([it.getStaminaModifier(), it.m.Description]); continue; }
                if (::std.Util.isKindOf(it, "legend_armor"))
                    foreach (u in it.m.Upgrades) if (u != null && u.getName() == name) descs.push([u.getStaminaModifier(), u.m.Description, u.getArmorDescription() == ::new(::IO.scriptFilenameByHash(u.ClassNameHash)).getArmorDescription()]);
            }
            local text = "A gleaming chestpiece that shimmers brilliantly when worn. The ability to craft armor of this quality was thought to be a lost art, but clearly it is not. It is much lighter than it appears, but provides incredible protection. Truly the work of a master smith!";
            t.eq(descs, [legends ? [-10, text, true] : [-20, text]], "the masterwork's [fatigue, description, its layer's own line in the armor's] after a load");
        }}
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
    fletcher_recovers_arrows = {battle = true, after = 10, bros = [[m + "fletcher_background"]], ammo = [25, 35]}
    fletcher_upgrades_large_quiver_of_arrows = {bros = [[m + "fletcher_background", 4]], items = ["ammo/large_quiver_of_arrows"],
        check = @(t, d) t.eq(d.items.map(@(it) it[1]), ["Fletcher's Quiver of Arrows"], "items")}
    fletcher_upgrades_large_quiver_of_bolts = {bros = [[m + "fletcher_background", 4]], items = ["ammo/large_quiver_of_bolts"],
        check = @(t, d) t.eq(d.items.map(@(it) it[1]), ["Fletcher's Quiver of Bolts"], "items")}
    gardener_provides_mysterious_herbs = {bros = [[m + "gardener_background"]]}
    hangman_hangs_wiederganger = {bros = [[m + "hangman_background"]]}
    hangman_vs_criminal = {bros = [[m + "hangman_background"], ["thief_background"]], alone = true, day = false, grumpy = 5,
        rolls = [33, 34],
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
    locksmith_unlocks_vault = {storm = "Bandits", after = 10, bros = [[m + "locksmith_background"]],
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
        check = function (t, d) {
            // under Legends its named base, under a random mail shirt
            local name = (legends ? " on " : "") + d.name + "'s Masterwork Armor";
            t.eq([d.money, d.items.map(@(it) [it[0].slice(0, legends ? 13 : it[0].len()), it[1].slice(-name.len())]), d.mood > 0],
                [-500, [[legends ? "legend_armor." : "armor.body.black_leather", name]], true], "[money, items: id, name, mood up]");
        }}
    tailor_cures_clumsy = {bros = [["tailor_background", 5], ["farmhand_background", 1, ["trait.clumsy"]]]}
    torturer_bestows_bloodthirsty = {bros = [[m + "torturer_background", 3]], pad = 7}
    torturer_removes_craven = {bros = [[m + "torturer_background", 5], ["farmhand_background", 1, ["trait.craven"]]]}
    torturer_removes_fainthearted = {bros = [[m + "torturer_background", 3], ["farmhand_background", 1, ["trait.fainthearted"]]]}
    town_watchman_improves_scouting = {bros = [[m + "town_watchman_background", 10]]}
};

// Their item names are English; a translation's mods draw random numbers, the locksmith's camp storm fails then
local enOnly = ["blacksmith_crafts_masterwork_armor", "blacksmith_crafts_masterwork_weapon", "tailor_crafts_masterwork_armor",
    "fletcher_upgrades_large_quiver_of_arrows", "fletcher_upgrades_large_quiver_of_bolts", "locksmith_unlocks_vault"];
foreach (name, spec in events)
    if (::Tales.Lang == "en" || enOnly.find(name) == null) test(eventTest(name), {needs = ["worldgen"]}, event(name, spec));

// The scouting bonus widens the company's vision on top of the game's multipliers, kept in a save, others' vision intact.
test("XBE-3: the watchman's scouting widens the company's vision only, kept in a save", {needs = ["worldgen"]}, function (t) {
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
    // Legends 20 hides the lookout: its effect went to a profession
    local lookout = ::World.Retinue.getFollower("follower.lookout");
    if (lookout.isVisible()) {
        ::World.Retinue.setFollower(0, lookout);
        // Hardened's lookout gives no vision
        local mult = ::Tales.factor("hardened") ? 1.0 : 1.25;
        t.eq([::World.Assets.m.VisionRadiusMult, ratio()], [mult, 1.1],
            "[vision mult, company's vision over vanilla's] with the lookout");
    }
    stop();
    t.eq(errors, [], "errors");
});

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

test("XBE-12: event: historian_and_cartographer_pinpoint_famed with no lairs to pinpoint", {needs = ["worldgen"]}, function (t) {
    hire(["historian_background"]);
    hire([m + "cartographer_background"]);
    t.eq(famedWithLairsOf(null), [false, [], [], null], "[scored, screens, errors, thrown]");
    t.eq(famedWithLairsOf("Bandits"), [true, ["A", "B"], [], null], "[scored, screens, errors, thrown] with bandit lairs only");
});

test("event: historian_and_cartographer_pinpoint_famed scores 15 a bro, cools down 5 days longer each time up to 40", {needs = ["worldgen"]}, function (t) {
    hire(["historian_background"]);
    hire([m + "cartographer_background"]);
    local ev = ::World.Events.getEvent("event.hackflows_historian_and_cartographer_pinpoint_famed"), got = [];
    ::World.Flags.set("XBE_FamedPinpointed", 0);
    for (local i = 0; i < 8; i++) {
        ev.m.CooldownUntil = 0;
        ev.update();
        local score = ev.getScore(), run = famedWithLairsOf("Bandits");
        got.push([score, run[0], ::Math.round((ev.m.CooldownUntil - ::Time.getVirtualTimeF()) / ::World.getTime().SecondsPerDay)]);
    }
    t.eq(got, [[30, true, 10], [30, true, 15], [30, true, 20], [30, true, 25], [30, true, 30], [30, true, 35], [30, true, 40], [30, true, 40]],
        "[score, scored, cooldown days] of each firing");
});

// The cartographer tells only of lairs yet unknown, and not at all when every lair is known.
test("XBE-25: event: cartographer_discovers_location with one lair or none left unknown", {needs = ["worldgen"]}, function (t) {
    while (::World.getTime().IsDaytime) yield t.days(0.1, {quiet = true});
    hire([m + "cartographer_background"]);
    local lairs = [];
    foreach (type in ["Goblins", "Orcs", "Undead", "Zombies", "Bandits", "Barbarians"]) {
        local f = ::World.FactionManager.getFactionOfType(::Const.FactionType[type]);
        if (f != null) lairs.extend(f.getSettlements());
    }
    local left = ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits).getSettlements()[0];
    foreach (l in lairs) l.setDiscovered(l != left);
    local id = "event.hackflows_cartographer_discovers_location", ev = ::World.Events.getEvent(id);
    local errors = [], stop = ::Tales.catchErrors(errors), screens = [], thrown = null;
    try {
        ::Tales.Autoplay = false;
        if (!::World.Events.fire(id)) throw "didn't fire";
        while (::World.Events.m.ActiveEvent != null && screens.len() < 12) {
            screens.push(::World.Events.m.ActiveEvent.m.ActiveScreen.ID);
            ::World.Events.processInput(0);
        }
    } catch (e) { thrown = e; }
    ::Tales.Autoplay = true;
    stop();
    ev.m.CooldownUntil = 0;
    ev.update();
    t.eq([screens, errors, thrown, left.isDiscovered(), ev.getScore()], [["A", "B"], [], null, true, 0],
        "[screens, errors, thrown, the last lair discovered, score with none left]");
});

local function lootItems(_lairs) {
    local r = [];
    foreach (l in _lairs) foreach (i in l.m.Loot.getItems()) if (i != null) r.push(i);
    return r;
}

// The event run with _first heading ::Const.Items[_list] and its type rolled: [[scored, screens, errors, thrown], bandit loot added].
local function famedLoot(_t, _list, _type, _first) {
    hire(["historian_background"]);
    hire([m + "cartographer_background"]);
    local named = ::Const.Items[_list];
    ::Const.Items[_list] = [_first];
    ::Const.Items[_list].extend(named);
    local lairs = ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits).getSettlements();
    local before = lootItems(lairs);
    _t.rolls([_type], {range = [20, 100]});
    _t.rolls([0]);  // the first of the list
    local got = famedWithLairsOf("Bandits");
    ::Const.Items[_list] = named;
    return [got, lootItems(lairs).filter(@(_, i) before.find(i) == null)];
}

// Legends' named stag and swan helmets have no script: only its pickHelmet builds them from layers.
test("XBE-22: event: historian_and_cartographer_pinpoint_famed gives Legends' layered named helmets", {needs = ["worldgen"]}, function (t) {
    local first = ::Const.Items.NamedHelmets[0];
    // under Legends its stag, whose set has the swan helm layer
    local got = famedLoot(t, "NamedHelmets", 70, legends ? "helmets/named/legend_helm_stag_named" : first);
    local added = got[1].map(@(i) legends
        ? i.getUpgrade(::Const.Items.HelmetUpgrades.Helm).getID() : ::IO.scriptFilenameByHash(i.ClassNameHash));
    t.eq([got[0], added], [[true, ["A", "B"], [], null], [legends ? "armor.head.legend_helmet_swan_helm" : "scripts/items/" + first]],
        "[[scored, screens, errors, thrown], loot added: its helm layer under Legends]");
});

// Under Legends a lair's named armor is layered, as its pickArmor builds it, not the vanilla script's.
test("XBE-22: event: historian_and_cartographer_pinpoint_famed gives Legends' layered named armor", {needs = ["worldgen"]}, function (t) {
    local first = ::Const.Items.NamedArmors[0];
    // under Legends the sellswords armor, whose only plate layer is the named heavy lamellar
    local got = famedLoot(t, "NamedArmors", 90, legends ? "armor/named/named_sellswords_armor" : first);
    local added = got[1].map(@(i) legends
        ? i.getUpgrade(::Const.Items.ArmorUpgrades.Plate).getID() : ::IO.scriptFilenameByHash(i.ClassNameHash));
    t.eq([got[0], added], [[true, ["A", "B"], [], null],
        [legends ? "legend_armor.body.legend_armor_leather_lamellar_heavy_named" : "scripts/items/" + first]],
        "[[scored, screens, errors, thrown], loot added: its plate layer under Legends]");
});

// --- Items ---

local xbeItems = ["ammo/hackflows/huge_quiver_of_arrows", "ammo/hackflows/huge_quiver_of_bolts", "armor/hackflows/paladin_chestplate",
    "helmets/hackflows/paladin_helmet", "weapons/hackflows/excalibur", "weapons/hackflows/gae_buidhe",
    "weapons/hackflows/masterwork_crossbow", "weapons/hackflows/masterwork_greatsword"];

// The item's tooltip in the stash, equipped by a bro and after; errors raise.
local function itemTest(_script) {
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

foreach (item in xbeItems) test((item.find("huge_quiver") != null ? "XBE-5: " : "") + "item: " + item, itemTest(item));

// --- Bros in battle ---

local function battle(_from, _to) {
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
        t.eq(::Tales.withoutRfAI(errors), [], "errors");
    };
}

test("battle: XBE bros 1-12 fight, level up, save and load", {needs = ["worldgen"]}, battle(0, 12));
test("battle: XBE bros 13-24 fight, level up, save and load", {needs = ["worldgen"]}, battle(12, 24));
test("battle: XBE bros 25-36 fight, level up, save and load", {needs = ["worldgen"]}, battle(24, 36));

if (!legends) return;

// Legends' own blacksmith, herbalist and master archer play XBE's events for ours.
foreach (name, spec in {
    blacksmith_repairs_armor = {bros = [["legend_blacksmith_background"]], day = true}
    herbalist_cures_ailing = {bros = [["legend_herbalist_background", 4], ["farmhand_background", 1, ["trait.ailing"]]]}
    aging_master_archer_preview = {bros = [["legend_master_archer_background", 6]]}
}) test("event by a Legends background: " + name, {needs = ["worldgen"]}, event(name, spec));

// Legends' druid events take ours.
test("XBE-17: Legends' event by an XBE druid: legends.adopt_warbear", {needs = ["worldgen"]},
    event("event.legends.adopt_warbear", {bros = [["hackflows/druid_background", 8]], day = true}));

// Legends' surgeon, from the Holy War crisis, plays XBE's surgeon events.
local function count(_skill) {
    return ::World.getPlayerRoster().getAll().filter(@(_, b) b.getSkills().hasSkill(_skill)).len();
}
foreach (name, spec in {
    surgeon_cures_temporary_injury = {bros = [["legend_surgeon_background"], ["farmhand_background", 1, ["injury.cut_arm"]]],
        check = @(t, d) t.eq([d.moods, count("injury.cut_arm")], [[1.0, 0.0], 0], "[surgeon's and injured's mood change, cut arms left]")}
    cultist_requests_nose_removal = {bros = [["legend_surgeon_background"], ["cultist_background"]],
        check = @(t, d) t.eq([d.money, d.moods, count("injury.missing_nose")], [-200, [1.0, 3.0], 1],
            "[money, surgeon's and cultist's mood change, missing noses]")}
}) test("XBE-21: event by Legends' surgeon: " + name, {needs = ["worldgen"]}, event(name, spec));

// Legends has its own of these, so XBE's are never hired.
test("hiring: no XBE blacksmith, berserker, herbalist or master archer", {needs = ["worldgen"]}, function (t) {
    local names = ["blacksmith", "berserker", "herbalist", "master_archer"];
    local scripts = names.map(@(n) "hackflows/" + n + "_background"), ids = names.map(@(n) "background.hackflows_" + n);
    local found = [];
    local function check(_where, _list) { foreach (bg in _list) if (scripts.find(bg) != null) found.push([_where, bg]); }
    local function drafts(_thing) { local list = []; _thing.onUpdateDraftList(list); return list; }
    foreach (name in ["CharacterBackgrounds", "CharacterVillageBackgrounds", "RandomFourGroupABackgrounds",
                      "RandomFourGroupBBackgrounds", "AllCharacterBackgrounds"])
        check(name, ::Const[name]);
    foreach (town in ::World.EntityManager.getSettlements()) {
        check(town.ClassName, town.getDraftList());
        foreach (b in town.m.Buildings) if (b != null) check(b.ClassName, drafts(b));
        foreach (loc in town.getAttachedLocations()) check(loc.ClassName, drafts(loc));
        if (!town.isEnterable()) continue;
        for (local i = 0; i < 3; i++) {
            town.updateRoster(true);
            foreach (bro in ::World.getRoster(town.getID()).getAll())
                if (ids.find(bro.getBackground().getID()) != null) found.push(["recruit", bro.getBackground().getID()]);
        }
    }
    t.eq(::Tales.uniq(found, true), [], "[where, XBE background Legends has its own of]");
});

// Legends' bowyer may be a female Fletcher: she plays our fletcher's events, the male one doesn't.
// Female bros on or off: Legends 19's GenderEquality, Legends 20's FemaleGenderPercent
local function setGender(_on) {
    local settings = ::Legends.Mod.ModSettings;
    if (settings.hasSetting("GenderEquality")) settings.getSetting("GenderEquality").set(_on ? "Enabled" : "Disabled", false, false);
    else settings.getSetting("FemaleGenderPercent").set(_on ? 25 : 0, false, false);
}
foreach (name, spec in {
    fletcher_upgrades_large_quiver_of_arrows = {bros = [["bowyer_background", 4, [], 1]], items = ["ammo/large_quiver_of_arrows"]}
    fletcher_upgrades_large_quiver_of_bolts = {bros = [["bowyer_background", 4, [], 1]], items = ["ammo/large_quiver_of_bolts"]}
    fletcher_recovers_arrows = {battle = true, bros = [["bowyer_background", 1, [], 1]], ammo = [10, 20]}
}) test("XBE-13: event by a female bowyer: " + name, {needs = ["worldgen"]}, event(name, spec));
// Two thugs on this seed deadlock the AI with SSU on Legends 20: a knife thrown twice and a wait while travelling.
test("XBE-13: event by a male bowyer: fletcher_recovers_arrows", {needs = ["worldgen"]},
    event("fletcher_recovers_arrows", {battle = 3, bros = [["bowyer_background", 1, [], 0]], ammo = [10, 20]}));

local function quiverScore() {
    local ev = ::World.Events.getEvent("event.hackflows_fletcher_upgrades_large_quiver_of_arrows");
    ev.update();
    return ev.getScore();
}
local function bowyer(_gender) {
    local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx(["bowyer_background"], true, _gender);
    bro.m.Level = 4;
    return bro;
}
if (::Tales.Lang == "en") test("XBE-13: a female bowyer keeps her events with female bros turned off, a male one has none", {needs = ["worldgen"]}, function (t) {
    ::World.Assets.getStash().add(::new("scripts/items/ammo/large_quiver_of_arrows"));
    local male = bowyer(0), got = [quiverScore()];
    ::World.getPlayerRoster().remove(male);
    got.push(bowyer(1).getBackground().getName());
    got.push(quiverScore() > 0);
    setGender(false);
    got.push(quiverScore() > 0);
    setGender(true);
    t.eq(got, [0, "Background: Fletcher", true, true], "[male score, female's background, she scores, she scores with the setting off]");
});

// With female bros on Legends' bowyer may be a Fletcher, so ours isn't hired; one asked for alone still is.
test("XBE-13: hiring: XBE fletcher only with female bros off", function (t) {
    local function fletchers(_list) {
        local n = 0;
        for (local i = 0; i < 20; i++) {
            local bro = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
            bro.setStartValuesEx(clone _list);
            if (bro.getBackground().getID() == "background.hackflows_fletcher") n++;
        }
        ::World.getTemporaryRoster().clear();
        return n;
    }
    local both = ["hackflows/fletcher_background", "bowyer_background"], got = [];
    foreach (on in [true, false]) {
        setGender(on);
        got.push([on, fletchers(both) > 0, fletchers(["hackflows/fletcher_background"])]);
    }
    setGender(true);
    t.eq(got, [[true, false, 20], [false, true, 20]],
        "[female bros, XBE fletchers drafted with bowyers, XBE fletchers drafted alone of 20]");
});
