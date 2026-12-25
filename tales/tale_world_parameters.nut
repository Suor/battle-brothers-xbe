// mode: campaign seed=bbtest-xbe snapshot=0
// mods: mod_backgrounds_and_events@dev mod_hooks mod_world_parameters
// needs: worldgen

// World Parameters creates and drops settlements while the world is generated, to learn their size.
beforeCampaign(function () {
    ::WorldParameters.Mod.ModSettings.getSetting("GlobalSettlementMult").set(1.5);
});

test("a campaign starts with more settlements by World Parameters", function (t) {
    local drafts = ::XBE.Data.SettlementDrafts;
    local towns = ::World.EntityManager.getSettlements();
    local missing = towns.filter(@(_, s) s.ClassName in drafts && drafts[s.ClassName].len() > 0
        && s.m.DraftList.find(drafts[s.ClassName][0]) == null);
    // The seed makes 21 without World Parameters
    t.eq([towns.len() > 21, missing.len()], [true, 0], "[more towns, without XBE's backgrounds]");
});
