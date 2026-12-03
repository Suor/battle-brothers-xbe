// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_backgrounds_and_events@dev mod_hooks stdlib@dev
//       reforged: mod_reforged==0.9.3
//       legends: mod_legends==19.4.23
// include: lib/helpers.nut lib/drive.nut

// Legends 19.4.23: see FOUND_BUGS.md, XBE-5 to XBE-10, XBE-13 and XBE-17.
local legends = ::Tales.factor("legends");

test((legends ? "XBE-6: " : "") + "hiring: XBE drafts in every settlement's list", ::XBED.townDrafts, {needs = ["worldgen"]});
test("hiring: buildings add their XBE drafts", ::XBED.buildingDrafts, {needs = ["worldgen"]});
test("hiring: attached locations add their XBE drafts", ::XBED.locationDrafts, {needs = ["worldgen"]});
test("hiring: an archery contest drafts arbalesters", ::XBED.archeryContest);
test("hiring: XBE recruits show up in towns", ::XBED.recruits, {needs = ["worldgen"]});
foreach (name, spec in ::XBED.Events) test(::XBED.eventTest(name), ::XBED.event(name, spec), {needs = ["worldgen"]});
test("XBE-3: the watchman's scouting widens the company's vision only, kept in a save", ::XBED.watchmanVision, {needs = ["worldgen"]});
test("XBE-12: event: historian_and_cartographer_pinpoint_famed with no lairs to pinpoint", ::XBED.famedNoLairs, {needs = ["worldgen"]});
foreach (item in ::XBED.Items) test((item.find("huge_quiver") != null ? "XBE-5: " : "") + "item: " + item, ::XBED.item(item));
test("battle: XBE bros 1-12 fight, level up, save and load", ::XBED.battle(0, 12), {needs = ["worldgen"]});
test("battle: XBE bros 13-24 fight, level up, save and load", ::XBED.battle(12, 24), {needs = ["worldgen"]});
test("battle: XBE bros 25-36 fight, level up, save and load", ::XBED.battle(24, 36), {needs = ["worldgen"]});

if (!legends) return;

// Legends' own blacksmith, herbalist and master archer play XBE's events for ours.
foreach (name, spec in {
    blacksmith_repairs_armor = {bros = [["legend_blacksmith_background"]], day = true}
    herbalist_cures_ailing = {bros = [["legend_herbalist_background", 4], ["farmhand_background", 1, ["trait.ailing"]]]}
    aging_master_archer_preview = {bros = [["legend_master_archer_background", 6]]}
}) test("event by a Legends background: " + name, ::XBED.event(name, spec), {needs = ["worldgen"]});

// Legends' druid events take ours.
test("XBE-17: Legends' event by an XBE druid: legends.adopt_warbear",
    ::XBED.event("event.legends.adopt_warbear", {bros = [["hackflows/druid_background", 8]], day = true}), {needs = ["worldgen"]});

// Legends has its own of these, so XBE's are never hired.
test("hiring: no XBE blacksmith, berserker, herbalist or master archer", function (t) {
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
}, {needs = ["worldgen"]});

// Legends' bowyer may be a female Fletcher: she plays our fletcher's events, the male one doesn't.
local function setGender(_value) { ::Legends.Mod.ModSettings.getSetting("GenderEquality").set(_value, false, false); }
foreach (name, spec in {
    fletcher_upgrades_large_quiver_of_arrows = {bros = [["bowyer_background", 4, [], 1]], items = ["ammo/large_quiver_of_arrows"]}
    fletcher_upgrades_large_quiver_of_bolts = {bros = [["bowyer_background", 4, [], 1]], items = ["ammo/large_quiver_of_bolts"]}
    fletcher_recovers_arrows = {battle = true, bros = [["bowyer_background", 1, [], 1]], ammo = [10, 20]}
}) test("XBE-13: event by a female bowyer: " + name, ::XBED.event(name, spec), {needs = ["worldgen"]});
test("XBE-13: event by a male bowyer: fletcher_recovers_arrows",
    ::XBED.event("fletcher_recovers_arrows", {battle = true, bros = [["bowyer_background", 1, [], 0]], ammo = [10, 20]}),
    {needs = ["worldgen"]});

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
test("XBE-13: a female bowyer keeps her events with GenderEquality turned off, a male one has none", function (t) {
    ::World.Assets.getStash().add(::new("scripts/items/ammo/large_quiver_of_arrows"));
    local male = bowyer(0), got = [quiverScore()];
    ::World.getPlayerRoster().remove(male);
    got.push(bowyer(1).getBackground().getName());
    got.push(quiverScore() > 0);
    setGender("Disabled");
    got.push(quiverScore() > 0);
    setGender("Enabled");
    t.eq(got, [0, "Background: Fletcher", true, true], "[male score, female's background, she scores, she scores with the setting off]");
}, {needs = ["worldgen"]});

// With GenderEquality on Legends' bowyer may be a Fletcher, so ours isn't hired; one asked for alone still is.
test("XBE-13: hiring: XBE fletcher only with GenderEquality off", function (t) {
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
    foreach (value in ["Enabled", "Enabled (Cosmetic)", "Disabled"]) {
        setGender(value);
        got.push([value, fletchers(both) > 0, fletchers(["hackflows/fletcher_background"])]);
    }
    setGender("Enabled");
    t.eq(got, [["Enabled", false, 20], ["Enabled (Cosmetic)", false, 20], ["Disabled", true, 20]],
        "[GenderEquality, XBE fletchers drafted with bowyers, XBE fletchers drafted alone of 20]");
});
