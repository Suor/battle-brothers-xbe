// mode: campaign seed=bbtest-xbe fresh=1
// matrix: vanilla, legends
// mods: mod_backgrounds_and_events@dev mod_hooks
//       legends: mod_legends==20.0.0
// needs: ui

// Screenshots for the mod page: the legendary items, the lancer's event. Run by name, with
// --env app --config video.width=1920,video.height=1080.

local function settle(t) {
    t.state.wait <- 0;
    return t.until(function () { t.state.wait++; return t.state.wait > 60; }, 200, "settled");
}
// Tooltips fade in to 0.99, never quite 1; the frame drawn lags the page by one, so a shot needs a frame more
local function untilTooltip(t) {
    local tip = "$('.tooltip-module')";
    return t.untilJs(tip + ".hasClass('display-block') && !" + tip + ".hasClass('velocity-animating') && +" + tip + ".css('opacity') >= 0.99", 300);
}
local function pointAt(t, _selector) {
    local at = t.js("(function (e) { var o = e.offset(); return [o.left + e.outerWidth() * 0.55, o.top + e.outerHeight() * 0.6]; })($(\"" + _selector + "\"))");
    ::UI.setCursorPosition(at[0].tointeger(), at[1].tointeger());
}
// Legends opens a campaign with its legendary location check event: answered with its first button
local function passEvents(t) {
    while (::World.Events.m.ActiveEvent != null) ::World.Events.processInput(0);
    local ws = ::World.State;
    ws.getMenuStack().popAll(true);  // a screen a test before left open
    t.js("if (Screens.MSUPopup) Screens.MSUPopup.setState(Screens.MSUPopup.mState.None)");  // MSU's update check
    return t.until(@() !ws.getEventScreen().isVisible() && !ws.getEventScreen().isAnimating() && !ws.getMenuStack().hasBacksteps(),
        300, "the event screen closed");
}
local shot = @(_name) "xbe-" + (::Tales.factor("legends") ? "legends-" : "") + _name;
local function hoverTip(t, _selector) {
    t.hover(_selector);
    pointAt(t, _selector);
    return untilTooltip(t);
}

test("legendary items", function (t) {
    yield passEvents(t);
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    local paladin = ::Tales.hire("hackflows/paladin_commander_background", 4);
    ::Tales.equip(paladin, "scripts/items/weapons/hackflows/excalibur");
    ::Tales.equip(paladin, ::XBE.armor("hackflows/paladin_chestplate"));
    ::Tales.equip(paladin, ::XBE.helmet("hackflows/paladin_helmet"));
    local champion = ::Tales.hire("hackflows/champion_background", 3);
    ::Tales.equip(champion, "scripts/items/weapons/hackflows/masterwork_greatsword");
    ::Tales.equip(champion, ::XBE.armor("coat_of_plates"));
    ::Tales.equip(champion, ::XBE.helmet("full_helm"));
    local stash = ::World.Assets.getStash();
    foreach (item in ["weapons/hackflows/gae_buidhe", "weapons/hackflows/masterwork_crossbow",
                      "ammo/hackflows/huge_quiver_of_bolts", "supplies/bread_item", "supplies/smoked_ham_item"])
        stash.add(::new("scripts/items/" + item));
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.is-brother-slot .brother').length > 0");
    local slot = t.js("$('.is-brother-slot .brother').map(function () { return $(this).data('ID'); }).get().indexOf(" + paladin.getID() + ")");
    t.js("$('.is-brother-slot .brother:eq(" + slot + ")').trigger('mousedown').trigger('mouseup').trigger('click')");
    yield settle(t);
    local spear = "div:has(> .image-layer > img[src$='melee/gae_buidhe_stash.png'])";
    // Under Legends the first hover after the screen opens leaves its tooltip hidden
    t.hover(spear);
    yield t.frames(60);
    yield hoverTip(t, spear);
    yield t.frames(1);
    t.shot(shot("legendary"));
});

// The lancer unveils his Gae Buidhe: the event's second screen
test("lancer event", function (t) {
    yield passEvents(t);
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    local lancer = ::Tales.hire("hackflows/lancer_background", 3);
    lancer.m.XP = ::Const.LevelXP[9];
    lancer.updateLevel();
    ::Tales.Autoplay = false;
    if (!::World.Events.fire("event.hackflows_lancer_gae_buidhe")) throw "didn't fire";
    yield t.until(@() ::World.State.getEventScreen().isVisible(), 600, "the event screen");
    yield settle(t);
    ::World.Events.processInput(0);
    ::UI.setCursorPosition(1700, 1000);
    yield settle(t);
    t.shot(shot("event"));
});
