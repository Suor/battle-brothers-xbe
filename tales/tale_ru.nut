// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_backgrounds_and_events@dev mod_hooks mod_msu stdlib@dev
// include: lib/helpers.nut
// langs: ru

// The event texts as the page gets them (getUITitle, the screen's Text, getUIButtons), Rosetta translating.

local function texts(_ev) {
    return {title = _ev.getUITitle(), text = _ev.m.ActiveScreen.Text.slice(0, 60),
        buttons = _ev.getUIButtons().map(@(b) b.text)};
}

test("hangman vs criminal reads in Russian", function (t) {
    t.eq(::Rosetta.active, "ru", "Rosetta is on");
    while (::World.getTime().IsDaytime) yield t.days(0.1, {quiet = true});
    local hangman = ::Tales.hire("hackflows/hangman_background");
    ::Tales.hire("thief_background");
    local ev = ::XBET.fireHangmanEvent();
    local name = hangman.getName();
    t.eq(texts(ev), {title = "Во время привала...",
        text = ("[img]gfx/ui/events/event_26.png[/img][M] После долгого дневного перехода люди собрались у костра").slice(0, 60),
        buttons = ["..."]}, "screen A");
    local text = ev.m.ActiveScreen.Text, at = text.find("доходит до "), want = "доходит до " + name + ", вешателя";
    t.eq(at == null ? null : text.slice(at, at + want.len()), want, "the name in it");
    ::World.Events.processInput(0);
    t.eq(texts(ev), {title = "Во время привала...",
        text = ("[img]gfx/ui/events/event_26.png[/img][M] Остальные хохочут над нелепостью всей этой истории").slice(0, 60),
        buttons = ["Всё хорошо, что хорошо кончается."]}, "screen B");
    ::World.Events.processInput(0);
    ::Tales.Autoplay = true;
});

test("XBE backgrounds are named in Russian", function (t) {
    local names = ["hackflows/hangman_background", "hackflows/druid_background", "hackflows/herbalist_background", "hackflows/surgeon_background"]
        .map(@(bg) ::Tales.hire(bg).getBackground().getNameOnly());
    t.eq(names, ["Вешатель", "Друид", "Травник", "Военный лекарь"]);
});

test("the fallen to XBE weapons' skills are killed in Russian", function (t) {
    local bro = ::Tales.hire("farmhand_background"), killer = ::Tales.hire("farmhand_background");
    local how = ["excalibur_split", "gae_buidhe_thrust", "gae_dearg_thrust"].map(function (_id) {
        local by = bro.getObituaryInfo(::new("scripts/skills/actives/" + _id), killer, ::Const.FatalityType.None).KilledBy;
        return by.slice(0, by.find(" / "));
    });
    t.eq(how, ["Разрублен надвое", "Пронзён", "Пронзён"]);
});

test("XBE background endings read in Russian", function (t) {
    local english = [];
    foreach (bg in ::XBET.backgrounds()) {
        local bro = ::XBET.recruit(bg);
        foreach (good in [true, false]) {
            local text = ::World.Assets.addBrotherEnding([bro], [], good);
            if (text == "" || text.find(" the ") != null) english.push(bg + (good ? " good" : " bad"));
        }
    }
    ::World.getTemporaryRoster().clear();
    t.eq(english, [], "endings left in English or empty");
});
