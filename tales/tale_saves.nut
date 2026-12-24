// mode: campaign seed=bbtest-xbe fresh=1
// stages: old -> dev
// matrix: vanilla, reforged, hardened, legends
// mods: mod_backgrounds_and_events@dev mod_hooks stdlib@dev
//       old: mod_backgrounds_and_events==0.9
//       reforged: mod_reforged
//       hardened: mod_hardened
//       old-reforged: mod_backgrounds_and_events_reforged_patch==0.7.2
//       legends: mod_legends~=19.4

// Campaigns saved under XBE 0.9 load under this one as they were.

local legends = ::Tales.factor("legends");
local hardened = ::Tales.factor("hardened");
local Origins = ["paladin_commander", "treasure_hunters", "fearsome_foursome", "random_four"];

::SC <- {};

::SC.backgrounds <- function () {
    local prefix = "scripts/skills/backgrounds/";
    return ::IO.enumerateFiles(prefix + "hackflows/").map(@(f) f.slice(prefix.len()));
}

::SC.treeRows <- function (_bro) {
    if ("DynamicPerks" in ::getroottable()) return _bro.getPerkTree().getTree();
    local bg = _bro.getBackground();
    if (::std.Util.isIn("PerkTree", bg.m) && bg.m.PerkTree != null) return bg.m.PerkTree;
    return ::Const.Perks.Perks;
}

::SC.tree <- function (_bro) {
    return ::SC.treeRows(_bro).map(function (row) {
        local ids = row.map(@(p) p.ID);
        if (hardened) ids.sort();  // it reorders the perks of a row on a load
        return ::Tales.join(",", ids);
    });
}

::SC.ids <- function (_list) {
    local ids = _list.map(@(x) x.getID());
    ids.sort();
    return ids;
}

// What a save must keep of a bro; the background's id, types and camp modifiers apart: create() makes those
::SC.record <- function (_bro) {
    local bg = _bro.getBackground();
    return {
        script = bg.ClassName, level = _bro.getLevel(), xp = _bro.getXP(),
        perks = ::SC.ids(_bro.getSkills().getAllSkillsOfType(::Const.SkillType.Perk)),
        items = ::SC.ids(_bro.getItems().getAllItems()),
        tree = ::SC.tree(_bro)
    };
}

::SC.legendsData <- function (_bro) {
    local bg = _bro.getBackground(), types = [];
    foreach (name, bit in ::Const.BackgroundType) if (bit != 0 && bg.isBackgroundType(bit)) types.push(name);
    types.sort();
    local mods = [];
    foreach (k, v in bg.m.Modifiers) mods.push(k + "=" + v);
    mods.sort();
    return {types = types, mods = mods};
}

::SC.stamp <- function (_bro) {
    _bro.getFlags().set("sc_record", ::Tales.repr(::SC.record(_bro)));
    _bro.getFlags().set("sc_bgid", _bro.getBackground().getID());
}

::SC.company <- function () {
    local out = {
        stash = ::World.Assets.getStash().getCapacity(), roster = ::World.getPlayerRoster().getSize(),
        max = ::World.Assets.getBrothersMax(), inCombat = ::World.Assets.getBrothersMaxInCombat()
    };
    if (legends) {
        local o = ::World.Assets.getOrigin();
        out.tierMax <- ::Const.Roster.getSizeForTier(o.getRosterTierMax());
        out.tierMaxCombat <- o.m.RosterTierMaxCombat == null ? null
            : ::Const.Roster.getInCombatSizeForTier(o.m.RosterTierMaxCombat);
    }
    return out;
}

::SC.fire <- function (_id) {
    local ev = ::World.Events.getEvent(_id);
    ev.update();
    if (ev.getScore() <= 0) return "score 0";
    ::Tales.Autoplay = false;
    local fired = ::World.Events.fire(_id);
    while (::World.Events.m.ActiveEvent != null) ::World.Events.processInput(0);
    ::Tales.Autoplay = true;
    return fired ? "fired" : "not fired";
}

local function saveCompany(t, _name) {
    foreach (bro in t.roster()) ::SC.stamp(bro);
    local company = ::SC.company();
    ::World.Flags.set("sc_company", ::Tales.repr(company));
    t.probe("company", company);
    t.save(_name);
}

local function level(_bro, _level) {
    _bro.m.Level = _level;
    _bro.m.XP = ::Const.LevelXP[_level - 1];
}

stage("old", function () {
    test("save: every XBE background, the watchman's scouting and the carpenter's cart", function (t) {
        foreach (bg in ::SC.backgrounds()) {
            local bro = ::Tales.hire(bg);
            level(bro, bg == "hackflows/town_watchman_background" ? 10 : 6);
            bro.m.PerkPoints += 1;
            local perk = ::SC.treeRows(bro)[0][0].ID;
            t.ok(bro.unlockPerk(perk), bg + " unlocks " + perk);
        }
        // 0.9's event replaces a global and breaks loading in this session: it is put back after
        local vision = ::Const.World.TerrainTypeVisionRadiusMult;
        t.probe("watchman", ::SC.fire("event.hackflows_town_watchman_improves_scouting"));
        t.probe("watchman vision mults", ::Const.World.TerrainTypeVisionRadiusMult.len());
        ::Const.World.TerrainTypeVisionRadiusMult = vision;

        ::World.Ambitions.getAmbition("ambition.cart").setDone(true);
        local before = ::World.Assets.getStash().getCapacity();
        t.probe("cart", ::SC.fire("event.hackflows_carpenter_upgrades_cart"));
        t.probe("cart slots", ::World.Assets.getStash().getCapacity() - before);

        saveCompany(t, "sc_company");
        yield t.load("sc_company");
        local changed = [];
        foreach (bro in t.roster())
            if (::Tales.repr(::SC.record(bro)) != bro.getFlags().get("sc_record")) changed.push(bro.getName());
        t.eq(changed, [], "bros changed by a load on 0.9");
        t.probe("company after a load on 0.9", ::SC.company());
    });

    foreach (name in Origins) {
        local origin = name;
        test("save: origin " + origin, function (t) {
            yield t.newCampaign({origin = "scenario.hackflows_" + origin, seed = "bbtest-xbe"});
            saveCompany(t, "sc_" + origin);
        });
    }
});

local function asSaved(_s) { return compilestring("return " + _s)(); }

// Bros whose saved fields changed; under Legends the tree only must keep every old perk in its row
local function changedBros(t) {
    local changed = [];
    foreach (bro in t.roster()) {
        local was = asSaved(bro.getFlags().get("sc_record")), now = ::SC.record(bro), diff = [];
        foreach (k, v in was) {
            if (k == "tree" && legends) {
                foreach (i, row in v) foreach (p in split(row, ","))
                    if (split(now.tree[i], ",").find(p) == null) diff.push("lost " + p);
            } else if (!::Tales.equal(v, now[k])) diff.push(k);
        }
        if (diff.len() > 0) changed.push([bro.getName(), was.script, diff]);
    }
    return changed;
}

local function treeGrowth(t) {
    local out = {};
    foreach (bro in t.roster()) {
        local was = asSaved(bro.getFlags().get("sc_record")).tree, n = 0;
        foreach (i, row in ::SC.tree(bro)) n += split(row, ",").len() - split(was[i], ",").len();
        out[was.len() + ":" + bro.getBackground().ClassName + ":" + bro.getName()] <- n;
    }
    return out;
}

local function bgIds(t) {
    local out = [];
    foreach (bro in t.roster()) {
        local was = bro.getFlags().get("sc_bgid"), now = bro.getBackground().getID();
        if (was != now) out.push(was + " -> " + now);
    }
    return out;
}

local function afterLoad(t, _ids) {
    t.eq(changedBros(t), [], "bros changed by the load");
    t.eq(bgIds(t), legends ? _ids : [], "background ids changed");
    local company = ::SC.company(), was = asSaved(::World.Flags.get("sc_company"));
    t.probe("company now", company);
    t.probe("company was", was);
    if (!legends) t.eq(company, was, "company as saved");
    else t.eq([company.roster, company.max, company.inCombat], [was.roster, was.max, was.inCombat],
        "[roster, max, in combat] as saved");
}

test("load: every XBE background, the watchman's scouting and the carpenter's cart", function (t) {
    local errors = [], stop = ::Tales.catchErrors(errors);
    yield t.load("sc_company");
    afterLoad(t, ["background.hackflows_druid -> background.legend_druid"]);
    t.probe("watchman flag", ::World.Flags.get("XBE_WatchmanScouting"));
    t.probe("watchman event now", ::SC.fire("event.hackflows_town_watchman_improves_scouting"));
    t.probe("XBE_Stash", ::World.Flags.getAsInt("XBE_Stash"));
    if (legends) {
        t.probe("tree growth", treeGrowth(t));
        local types = {};
        foreach (bro in t.roster()) types[bro.getBackground().ClassName] <- ::SC.legendsData(bro);
        t.probe("legends types and modifiers", types);
    }
    local first = t.roster().map(::SC.tree);
    yield t.days(1);
    t.save("sc_company_again");
    yield t.load("sc_company_again");
    t.eq(changedBros(t), [], "bros changed by a day and a second load");
    t.eq(t.roster().map(::SC.tree), first, "trees after the second load as after the first");
    stop();
    t.eq(errors, [], "errors");
});

foreach (name in Origins) {
    local origin = name;
    test("load: origin " + origin, function (t) {
        local errors = [], stop = ::Tales.catchErrors(errors);
        yield t.load("sc_" + origin);
        afterLoad(t, []);
        yield t.days(1);
        t.save("sc_" + origin + "_again");
        yield t.load("sc_" + origin + "_again");
        t.eq(changedBros(t), [], "bros changed by a day and a second load");
        stop();
        t.eq(errors, [], "errors");
    });
}
