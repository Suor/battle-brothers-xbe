// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_legends==19.4.23 mod_backgrounds_and_events@dev mod_hooks stdlib@dev
// include: lib/helpers.nut lib/drive.nut

// Legends 19.4.23: see FOUND_BUGS.md, XBE-6 to XBE-10.

test("XBE-6: hiring: XBE drafts in every settlement's list", ::XBED.townDrafts, {needs = ["worldgen"]});
test("hiring: buildings add their XBE drafts", ::XBED.buildingDrafts, {needs = ["worldgen"]});
test("hiring: attached locations add their XBE drafts", ::XBED.locationDrafts, {needs = ["worldgen"]});
test("hiring: an archery contest drafts arbalesters", ::XBED.archeryContest);
test("hiring: XBE recruits show up in towns", ::XBED.recruits, {needs = ["worldgen"]});
foreach (name, spec in ::XBED.Events) test(::XBED.eventTest(name), ::XBED.event(name, spec), {needs = ["worldgen"]});
foreach (item in ::XBED.Items) test("item: " + item, ::XBED.item(item));
test("battle: XBE bros 1-12 fight, level up, save and load", ::XBED.battle(0, 12), {needs = ["worldgen"]});
test("battle: XBE bros 13-24 fight, level up, save and load", ::XBED.battle(12, 24), {needs = ["worldgen"]});
test("battle: XBE bros 25-36 fight, level up, save and load", ::XBED.battle(24, 36), {needs = ["worldgen"]});

// Legends' own blacksmith, herbalist and master archer play XBE's events for ours.
foreach (name, spec in {
    blacksmith_repairs_armor = {bros = [["legend_blacksmith_background"]], day = true}
    herbalist_cures_ailing = {bros = [["legend_herbalist_background", 4], ["farmhand_background", 1, ["trait.ailing"]]]}
    aging_master_archer_preview = {bros = [["legend_master_archer_background", 6]]}
}) test("event by a Legends background: " + name, ::XBED.event(name, spec), {needs = ["worldgen"]});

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
