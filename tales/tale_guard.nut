// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, legends-19, legends-20
// mods: mod_backgrounds_and_events@dev mod_hooks
//       reforged: mod_reforged==0.9.3
//       19: mod_legends==19.4.23
//       20: mod_legends==20.0.0
// include: lib/helpers.nut lib/golden.nut

// What XBE's backgrounds and origins give, kept through Legends compat changes.
// Legends 19.4.23 and 20.0.0: its tooltip lines and roster tiers, FOUND_BUGS.md XBE-7, XBE-8 and XBE-17.
local tag = @(_bug) ::Tales.factor("legends") ? _bug + ": " : "guard: ";

local function env() {
    if (::Tales.hasMod("mod_legends")) return "legends";
    return ::Tales.hasMod("mod_reforged") ? "reforged" : "vanilla";
}

// The value recorded for this env and mods on the code before the Legends compat changes, or null.
// Recorded in English only: a translation's mods draw random numbers of their own.
local function golden(_t, _key) {
    if (::Tales.Lang != "en") return null;
    local g = ::XBET.Golden;
    foreach (k in [_t.env, env(), _key]) { if (!(k in g)) return null; g = g[k]; }
    return g;
}

local function rf(_text) { return ::Reforged.Mod.Tooltips.parseString(_text); }

// The lines an XBE background adds after its title and description.
local function extraLines(_bg) {
    local id = _bg.ClassName, special = "ui/icons/special.png";
    if (id == "falconer_background") return [
        {id = 14, type = "text", icon = "ui/icons/action_points.png", text = "Can release falcons for no AP cost"},
        {id = 14, type = "text", icon = special, text = "Falcons released by the falconer reveal 16 tiles distance instead of 12"}];
    if (id == "herbalist_background") return [{id = 13, type = "text", icon = "ui/icons/xp_received.png",
        text = "[color=" + ::Const.UI.Color.PositiveValue + "]+10%[/color] Experience Gain"}];
    if (env() != "reforged") return [];
    local texts = {
        folk_hero_background = "Has access to the [Battle Fervor|Perk+perk_rf_battle_fervor] [perk|Concept.Perk] at tier 1 of the perk tree"
        lancer_background = "Has the [Polearm Mastery|Perk+perk_mastery_polearm] [perk|Concept.Perk] permanently for free"
        master_archer_background = "Has either [Bow Mastery|Perk+perk_mastery_bow] or [Crossbow Mastery|Perk+perk_mastery_crossbow] permanently for free"
        paladin_commander_background = "Has the [Exude Confidence|Perk+perk_rf_exude_confidence] [perk|Concept.Perk] permanently for free"
    };
    return id in texts ? [{id = 10, type = "text", icon = special, text = rf(texts[id])}] : [];
}

// What the framework puts after the background's own lines: Reforged's hookTree appends, Legends' base prepends.
local function frameworkLines(_bg) {
    local out = [];
    if (env() == "reforged") {
        local show = ::Reforged.Mod.ModSettings.getSetting("CharacterScreen_ShowBaseAttributeRangesRegular").getValue();
        local bro = _bg.getContainer().getActor();
        if (show == "Always" || show == "Only New Recruits" && bro.m.LevelUpsSpent == 0)
            out.extend(_bg.getBaseAttributesTooltip(false));
        if (::Reforged.Mod.ModSettings.getSetting("CharacterScreen_ShowAttributeProjection").getValue()
            && ::Const.XP.MaxLevelWithPerkpoints - bro.getLevel() + bro.getLevelUps() > 0)
            out.extend(_bg.getProjectedAttributesTooltip());
    }
    return out;
}

if (::Tales.Lang == "en") test(tag("XBE-7") + "XBE background tooltips", function (t) {
    t.probe("env", env());
    local wrong = [];
    foreach (path in ::XBET.backgrounds()) {
        local bg = ::XBET.recruit(path).getBackground();
        local expected = [{id = 1, type = "title", text = bg.getName()}, {id = 2, type = "description", text = bg.getDescription()}];
        if (env() == "legends") expected.extend(bg.getAttributesTooltip());
        expected.extend(extraLines(bg));
        expected.extend(frameworkLines(bg));
        local got = bg.getTooltip();
        if (!::Tales.equal(got, expected)) wrong.push([bg.ClassName, got, expected]);
    }
    ::World.getTemporaryRoster().clear();
    t.eq(wrong, [], "[background, tooltip, expected]");
});

test("guard: XBE backgrounds' start equipment", function (t) {
    local got = {};
    foreach (path in ::XBET.backgrounds()) {
        local rolls = [];
        for (local i = 0; i < 4; i++) rolls.push(::XBET.gear(::XBET.recruit(path)));
        got[split(path, "/").top()] <- rolls;
        ::World.getTemporaryRoster().clear();
    }
    local want = golden(t, "gear");
    if (want == null) { t.probe("gear", got); return; }
    t.eq(got, want, "[body, head, mainhand, offhand] x4 per background");
});

// Under Legends the leper's hood is its layered one, elsewhere vanilla's of the leper's look.
test(tag("XBE-24") + "XBE leper's hood", function (t) {
    t.rolls(array(4, 0), {range = [0, 4]});  // the hood's roll comes after others of its range
    local hood = ::XBET.recruit("hackflows/leper_background").getItems().getItemAtSlot(::Const.ItemSlot.Head);
    ::World.getTemporaryRoster().clear();
    t.eq([hood.getID(), hood.getVariant()], env() == "legends" ? ["armor.head.legend_helmet_patched_hood", 1] : ["armor.head.hood", 38], "[hood's id, variant]");
});

// A bro's body and head armor, their paladin parts: under Legends layers
local function paladinGear(_bro) {
    local body = _bro.getItems().getItemAtSlot(::Const.ItemSlot.Body), head = _bro.getItems().getItemAtSlot(::Const.ItemSlot.Head);
    local parts = env() == "legends" ? [body.getUpgrade(::Const.Items.ArmorUpgrades.Plate), head.getUpgrade(::Const.Items.HelmetUpgrades.Helm)] : [body, head];
    return {body = body, head = head, parts = parts,
        got = [body.getID(), parts[0].getID(), body.getArmorMax(), body.getStaminaModifier(),
               head.getID(), parts[1].getID(), head.getArmorMax(), head.getStaminaModifier()]};
}

local function countMoves(_item) {
    local count = {n = 0};
    _item.onMovementFinished = function () { count.n++; };
    return count;
}

// Under Legends the paladin's chestplate and helm are layers on a gambeson and a mail coif, to vanilla's numbers and effects.
test(tag("XBE-27") + "XBE paladin's chestplate and helm", function (t) {
    local legends = env() == "legends", mental = ::Const.MoraleCheckType.MentalAttack;
    local bro = ::Tales.hire("hackflows/paladin_commander_background"), id = bro.getID();
    local resolve = bro.getCurrentProperties().MoraleCheckBraveryMult[mental];
    ::Tales.equip(bro, ::XBE.armor("hackflows/paladin_chestplate"));
    ::Tales.equip(bro, ::XBE.helmet("hackflows/paladin_helmet"));
    local want = legends
        ? ["legend_armor.body.legend_armor_gambeson", "armor.body.hackflows_paladin_chestplate", 380, -28,
           "armor.head.legend_helmet_chain_hood", "armor.head.hackflows_paladin_helmet", 350, -18]
        : ["armor.body.hackflows_paladin_chestplate", "armor.body.hackflows_paladin_chestplate", 380, -28,
           "armor.head.hackflows_paladin_helmet", "armor.head.hackflows_paladin_helmet", 350, -18];
    local g = paladinGear(bro);
    t.eq(g.got, want, "[body, its plate, armor, fatigue, head, its helm, armor, fatigue]");
    local moved = countMoves(legends ? g.parts[0].m.Inner : g.parts[0]);
    bro.getItems().onMovementFinished();
    bro.setMoraleState(::Const.MoraleState.Steady);
    g.body.onTurnStart();  // as its generic item skill does
    local special = @(_item, _text) _item.getTooltip().filter(@(_, l) "text" in l && l.text == _text).len();
    t.eq([moved.n, bro.getMoraleState(), bro.getCurrentProperties().MoraleCheckBraveryMult[mental] / resolve,
          special(g.body, "Wearer's morale will always be set to Confident at the start of their turn."),
          special(g.head, "Triples your Resolve if defending against fear and mind control abilities")],
        [1, ::Const.MoraleState.Confident, 3.0, 1, 1], "[moves told, morale at turn start, resolve mult vs mind, tooltip lines]");
    t.save("xbe_paladin");
    yield t.load("xbe_paladin");
    local loaded = null;
    foreach (b in ::World.getPlayerRoster().getAll()) if (b.getID() == id) loaded = b;
    t.eq(paladinGear(loaded).got, want, "the same after a load");
});

test(tag("XBE-17") + "XBE druid's id", function (t) {
    local id = ::XBET.recruit("hackflows/druid_background").getBackground().getID();
    ::World.getTemporaryRoster().clear();
    t.eq(id, env() == "legends" ? "background.legend_druid" : "background.hackflows_druid", "XBE druid's id");
});

local function origin(_bros) {
    local a = ::World.Assets;
    return {
        roster = _bros.map(@(b) [b.getBackground().ClassName, ::XBET.gear(b), b.getLevel(), b.getFlags().get("IsPlayerCharacter")])
        brothersMax = a.getBrothersMax(), inCombat = a.getBrothersMaxInCombat(), scaleMax = a.m.BrothersScaleMax
        stash = a.getStash().getCapacity(), reputation = a.getBusinessReputation(), reputationRate = a.m.BusinessReputationRate
        money = a.getMoney(), armorParts = a.getArmorParts(), medicine = a.getMedicine(), ammo = a.getAmmo()
    };
}

// Legends sizes the roster by the origin's tiers and the stash by its modifier plus each bro's.
local function legendsOrigin(t, _id, _got) {
    local limits = {
        paladin_commander = {brothersMax = 6, inCombat = 6, maxSize = 25, stashModifier = -9}
        treasure_hunters = {brothersMax = 6, inCombat = 6, maxSize = 12, stashModifier = 0}
        fearsome_foursome = {brothersMax = 6, maxSize = 25, stashModifier = 0}
        random_four = {brothersMax = 6, maxSize = 25, stashModifier = 0}
    }[_id];
    local stash = ::Const.LegendMod.MaxResources[::World.Assets.getEconomicDifficulty()].Stash + limits.stashModifier;
    foreach (bro in t.roster()) stash += bro.getStashModifier();
    local origin = ::World.Assets.getOrigin();
    t.eq({brothersMax = _got.brothersMax, inCombat = "inCombat" in limits ? _got.inCombat : null,
          maxSize = ::Const.Roster.getSizeForTier(origin.getRosterTierMax()), stash = _got.stash},
         {brothersMax = limits.brothersMax, inCombat = "inCombat" in limits ? limits.inCombat : null,
          maxSize = limits.maxSize, stash = stash}, "roster and stash sizes");
    local set = {
        paladin_commander = {money = 1900, reputation = 0, ammo = 0, armorParts = 10, medicine = 6}
        treasure_hunters = {money = 700, reputation = 100, ammo = 50, armorParts = 10, medicine = 10}
        fearsome_foursome = {money = 2000, reputation = 0, ammo = 40, armorParts = 20, medicine = 20}
        random_four = {money = 2000, reputation = 0, ammo = 40, armorParts = 20, medicine = 20}
    }[_id];
    t.eq({money = _got.money, reputation = _got.reputation, ammo = _got.ammo, armorParts = _got.armorParts, medicine = _got.medicine},
        set, "resources");
    // Treasure Hunters start at 100 reputation, so they take manhunters' tiers, which start above it
    local tiers = _id == "treasure_hunters" ? ::new("scripts/scenarios/world/manhunters_scenario").getRosterReputationTiers()
        : ::Const.Roster.DefaultReputationTiers;
    t.eq(origin.getRosterReputationTiers(), tiers, "reputation tiers");
}

// A test starting the XBE origin "scenario.hackflows_<_id>".
local function originTest(_id) {
    local id = _id;
    return function (t) {
        yield t.newCampaign({origin = "scenario.hackflows_" + id, seed = "bbtest-xbe"});
        t.eq(::World.Assets.getOrigin().getID(), "scenario.hackflows_" + id, "origin");
        local bros = t.roster();
        local got = origin(bros);
        if (id == "random_four") {
            local all = ::Const.AllCharacterBackgrounds.map(@(p) split(p, "/").top());
            local stray = got.roster.filter(@(_, r) all.find(r[0]) == null);
            t.eq(stray, [], "random four come from AllCharacterBackgrounds");
            t.eq(bros.len(), 4, "four bros");
            got.roster = null;
        }
        if (env() == "legends") return legendsOrigin(t, id, got);
        local want = golden(t, id);
        if (want == null) { t.probe("origin", got); return; }
        t.eq(got, want, id);
    };
}

foreach (id in ["paladin_commander", "treasure_hunters", "fearsome_foursome", "random_four"])
    test(tag("XBE-8") + "origin " + id, {needs = ["worldgen"]}, originTest(id));
