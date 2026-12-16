// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, legends
// mods: mod_backgrounds_and_events@dev mod_nicknames@dev mod_hooks mod_msu stdlib@dev
//       legends: mod_legends==20.0.0
// needs: ui

// A screenshot for the mod page: a town's hiring roster of XBE backgrounds, named by Nicknames. Run by name, with
// --env app --config video.width=1920,video.height=1080.

local function settle(t) {
    t.state.wait <- 0;
    return t.until(function () { t.state.wait++; return t.state.wait > 60; }, 200, "settled");
}

// Legends opens a campaign with its legendary location check event: answered with its first button
local function passEvents(t) {
    while (::World.Events.m.ActiveEvent != null) ::World.Events.processInput(0);
    local ws = ::World.State;
    return t.until(@() !ws.getEventScreen().isVisible() && !ws.getEventScreen().isAnimating() && !ws.getMenuStack().hasBacksteps(),
        300, "the event screen closed");
}
local shot = @(_name) "xbe-" + (::Tales.factor("legends") ? "legends-" : "") + _name;

local recruits = ["falconer", "druid", "pirate", "lancer", "leper", "hangman", "master_archer", "con_artist",
    "surgeon", "folk_hero", "herbalist", "myrmidon"];

test("hiring roster", function (t) {
    yield passEvents(t);
    local town = null;
    foreach (s in ::World.EntityManager.getSettlements())
        if (s.isEnterable() && s.hasBuilding("building.crowd") && (town == null || s.getSize() > town.getSize())) town = s;
    town.updateRoster(true);
    local roster = ::World.getRoster(town.getID());
    roster.clear();
    foreach (bg in recruits) roster.create("scripts/entity/tactical/player").setStartValuesEx(["hackflows/" + bg + "_background"]);
    ::World.Assets.addMoney(6240 - ::World.Assets.getMoney());
    ::World.State.enterLocation(town);
    yield t.untilJs("$('.world-town-screen').css('opacity') == 1");
    town.getBuilding("building.crowd").onClicked(::World.State.getTownScreen());
    local entries = ".l-hire-dialog-container .list-entry";
    yield t.untilJs("$('" + entries + "').length > 0 && $('.l-hire-dialog-container').css('opacity') == 1");
    t.js("Screens.MSUPopup.setState(Screens.MSUPopup.mState.None), true");
    ::UI.setCursorPosition(1700, 1000);
    yield settle(t);
    t.shot(shot("hire"));
});
