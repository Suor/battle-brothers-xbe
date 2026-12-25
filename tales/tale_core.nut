// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_backgrounds_and_events@dev mod_hooks mod_msu
// include: lib/helpers.nut

// A test named XBE-<n> fails while that bug of FOUND_BUGS.md is open. Under
// -r mod_backgrounds_and_events==0.8 the 0.8 bugs fail: no druids at the huts or groves, wage 14,
// the hangman event throws on candidates_town_watchman, HackMSU fails at load (queued before MSU).

test("druids and herbalists are drafted at gatherer's huts and herbalist's groves", {needs = ["worldgen"]}, function (t) {
    local drafts = {};
    foreach (name in ["gatherers_hut_location", "herbalists_grove_location"]) {
        local loc = ::XBET.location(name);
        if (loc == null) { t.fail("no active " + name + " in the world"); continue; }
        local list = [];
        loc.onUpdateDraftList(list);
        list.sort();
        drafts[name] <- list;
    }
    t.eq(drafts, {
        gatherers_hut_location = ["daytaler_background", "hackflows/druid_background", "hackflows/herbalist_background"]
        herbalists_grove_location = ["anatomist_background", "flagellant_background", "hackflows/druid_background", "hackflows/gardener_background",
            "hackflows/herbalist_background", "hackflows/herbalist_background", "hackflows/leper_background", "monk_background"]
    });
});

test("a druid shows up for hire in a town with a gatherer's hut", {needs = ["worldgen"]}, function (t) {
    local town = ::XBET.location("gatherers_hut_location").getSettlement();
    local roster = ::World.getRoster(town.getID()), druid = null;
    for (local i = 0; i < 200 && druid == null; i++) {
        town.updateRoster(true);
        foreach (bro in roster.getAll())
            if (bro.getBackground().getID() == "background.hackflows_druid") druid = bro;
    }
    t.probe("town", town.getName());
    t.eq(druid == null ? null : druid.getBackground().getID(), "background.hackflows_druid", "a druid among the recruits");
});

// Vanilla's background onAdded() adds a crown to DailyCost: 9 in the script is 10 here.
test("a druid's wage is figured off 9 crowns a day", function (t) {
    local bro = ::Tales.hire("hackflows/druid_background");
    local bg = bro.getBackground(), props = bro.getCurrentProperties();
    t.eq(bg.m.DailyCost, 10, "background daily cost");
    local expected = ::Math.round(10 * bg.m.DailyCostMult) * ::Math.pow(1.1, bro.getLevel() - 1)
        * props.DailyWageMult * ::World.Assets.m.DailyWageMult;
    t.near(bro.getDailyCost(), expected, 0.01, "daily cost");
});

// Fixed in 8d4ce85: picking a hangman threw on a missing candidates_town_watchman.
test("hangman vs criminal: fires at night with a hangman and a criminal", function (t) {
    while (::World.getTime().IsDaytime) yield t.days(0.1, {quiet = true});
    local hangman = ::Tales.hire("hackflows/hangman_background"), thief = ::Tales.hire("thief_background");
    local ev = ::XBET.fireHangmanEvent();
    t.eq([ev.m.Hangman.getID(), ev.m.Criminal.getID()], [hangman.getID(), thief.getID()], "[hangman, criminal]");
    t.eq(ev.m.ActiveScreen.ID, "A", "first screen");
    t.eq(ev.m.ActiveScreen.Text.find("%hangman%"), null, "hangman's name filled in");
    ::World.Events.processInput(0);
    t.eq(ev.m.ActiveScreen.ID, "B", "second screen");
    t.eq(ev.getUIButtons().map(@(b) b.text), [::Tales.tr({en = "All's well that ends well.", ru = "Всё хорошо, что хорошо кончается."})]);
    ::World.Events.processInput(0);
    ::Tales.Autoplay = true;
    t.eq(::World.Events.m.ActiveEvent, null, "event over");
});

test("hangman vs criminal: no hangman, no event", function (t) {
    while (::World.getTime().IsDaytime) yield t.days(0.1, {quiet = true});
    ::Tales.hire("thief_background");
    local ev = ::World.Events.getEvent("event.hackflows_hangman_vs_criminal");
    ev.update();  // as the event manager does every check
    t.eq(ev.getScore(), 0, "score");
});

test("with MSU: XBE is set up for the MSU update check", function (t) {
    t.eq(::HackMSU.mods.mod_backgrounds_and_events.version, ::XBE.Version, "registered in HackMSU");
    local urls = ::MSU.System.Registry.getModsForUpdateCheck();
    t.eq(urls.mod_backgrounds_and_events, "https://api.github.com/repos/Suor/battle-brothers-xbe/git/matching-refs/tags/?per_page=100", "update URL");
    // What the page gets back for GitHub's answer listing a newer tag
    local res = ::MSU.System.Registry.checkIfModVersionsAreNew({
        mod_backgrounds_and_events = [{ref = "refs/tags/0.7"}, {ref = "refs/tags/1.0"}, {ref = "refs/tags/1.99"}]});
    local info = res.mod_backgrounds_and_events.UpdateInfo;
    t.eq([info.availableVersion, info.currentVersion, info.updateType], ["1.99", ::XBE.Version.tostring(), "MINOR"], "update info");
});

// XBE-1: a speech opened while one is open shows the narration after it as the speaker's words.
test("XBE-1: XBE events pair their speech markers", function (t) {
    local unpaired = [], speech = regexp("%SPEECH_(ON|OFF)%");
    foreach (ev in ::World.Events.m.Events) {
        if (ev.getID().find("event.hackflows_") != 0) continue;
        foreach (screen in ev.m.Screens) {
            local open = false, pos = 0, ok = true, m;
            while ((m = speech.capture(screen.Text, pos)) != null) {
                local on = screen.Text.slice(m[1].begin, m[1].end) == "ON";
                if (on == open) ok = false;
                open = on;
                pos = m[0].end;
            }
            if (!ok || open) unpaired.push(ev.getID() + " " + screen.ID);
        }
    }
    t.eq(unpaired, [], "screens with a speech opened twice or left open");
});

test("every XBE background recruits and rolls no excluded trait", function (t) {
    local known = {};
    foreach (tr in ::Const.CharacterTraits) known[tr[0]] <- true;
    local bgs = ::XBET.backgrounds(), unknown = [], rolled = [], wrongBg = [];
    t.probe("backgrounds", bgs.len());
    foreach (bg in bgs) {
        for (local i = 0; i < 30; i++) {
            local bro = ::XBET.recruit(bg), b = bro.getBackground();
            if (b.ClassName != split(bg, "/").top()) wrongBg.push([bg, b.ClassName]);
            if (i == 0) foreach (ex in b.m.Excluded) if (!(ex in known)) unknown.push([b.getID(), ex]);
            foreach (id in ::XBET.traitIds(bro)) if (b.m.Excluded.find(id) != null) rolled.push([b.getID(), id]);
        }
        ::World.getTemporaryRoster().clear();
    }
    t.eq(wrongBg, [], "recruited with the background asked");
    t.eq(unknown, [], "excluded ids that are no trait");
    t.eq(::Tales.uniq(rolled), [], "excluded traits rolled");
});
