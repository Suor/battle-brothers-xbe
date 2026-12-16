// mode: menu
// matrix: vanilla, legends
// mods: mod_backgrounds_and_events@dev mod_hooks
//       legends: mod_legends==20.0.0
// needs: ui

// Screenshots for the mod page: an XBE origin picked in the New Campaign screen. Run by name, with
// --env app --config video.width=1920,video.height=1080.

local module = @() ::RootState.get("MainMenuState").m.MainMenuScreen.getNewCampaignMenuModule();

// The screen slides in again when a test before left it open: shot once the list stays put
local function untilStill(t) {
    t.state.left <- null; t.state.still <- 0;
    return t.until(function () {
        local left = t.js("$('#cb-scenario-0').closest('.ui-control.list').offset().left");
        t.state.still = left == t.state.left ? t.state.still + 1 : 0;
        t.state.left = left;
        return t.state.still > 30;
    }, 600, "the list in place");
}

local function shoot(_origin, _shot) {
    return function (t) {
        local id = "scenario.hackflows_" + _origin;
        ::RootState.get("MainMenuState").m.MainMenuScreen.getMainMenuModule().onNewCampaignButtonPressed();
        yield t.until(@() module().isVisible(), 600, "the New Campaign screen");
        yield t.untilJs("$('.new-campaign-menu-module').css('opacity') == 1 || Screens.MainMenuScreen.mNewCampaignModule.mScenarios != null");
        t.js("(function (m) { var i = m.mScenarios.map(function (s) { return s.ID; }).indexOf('" + id + "');"
            + " $('#cb-scenario-' + i).iCheck('check'); })(Screens.MainMenuScreen.mNewCampaignModule), true");
        yield t.frames(30);
        // Legends' list is longer than its view: the origin is scrolled to its middle
        t.js("(function (m) { var i = m.mScenarios.map(function (s) { return s.ID; }).indexOf('" + id + "');"
            + " var cb = $('#cb-scenario-' + i), cnt = cb.closest('.aciSb_cnt'), row = cb.closest('.control');"
            + " cnt.scrollTop(row.offset().top - cnt.offset().top + cnt.scrollTop() - (cnt.height() - row.height()) / 2);"
            + " cb.closest('.ui-control.list').trigger('update', true); })(Screens.MainMenuScreen.mNewCampaignModule), true");
        ::UI.setCursorPosition(1590, 890);
        yield untilStill(t);
        t.shot("xbe-" + (::Tales.factor("legends") ? "legends-" : "") + _shot);
    };
}
test("fearsome foursome origin", shoot("fearsome_foursome", "fearsome-foursome"));
test("treasure hunters origin", shoot("treasure_hunters", "treasure-hunters"));
