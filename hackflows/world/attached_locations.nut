local locations = ::XBE.Data.AttachedLocationDrafts <- {
    amber_collector_location = ["hackflows/pirate_background"]
    beekeeper_location = []
    blast_furnace_location = ["hackflows/blacksmith_background"]
    brewery_location = ["hackflows/barkeep_background"]
    dye_maker_location = [
        "hackflows/cartographer_background"
        "hackflows/painter_background"
        "hackflows/painter_background"
    ]
    // dye_maker_oriental_location inherits from dye_maker_location
    fishing_huts_location = []
    fishing_huts_oriental_location = []
    fletchers_hut_location = [
        "hackflows/arbalester_background"
        "hackflows/atilliator_background"
        "hackflows/atilliator_background"
        "hackflows/fletcher_background"
        "hackflows/fletcher_background"
        "hackflows/fletcher_background"
    ]

    fortified_outpost_location = [
        "hackflows/arbalester_background"
        "hackflows/arbalester_background"
        "hackflows/bodyguard_background"
        "hackflows/skirmisher_background"
    ]
    gatherers_hut_location = [
        "hackflows/druid_background"
        "hackflows/herbalist_background"
    ]
    gem_mine_location = ["hackflows/con_artist_background"]
    goat_herd_location = ["hackflows/cook_background"]
    goat_herd_oriental_location = []
    gold_mine_location = []
    guarded_checkpoint_location = [
        "hackflows/arbalester_background"
        "hackflows/bodyguard_background"
        "hackflows/skirmisher_background"
        "hackflows/town_watchman_background"
    ]
    harbor_location = [] // pirate ???
    herbalists_grove_location = [
        "hackflows/druid_background"
        "hackflows/gardener_background"
        "hackflows/herbalist_background"
        "hackflows/herbalist_background"
        "hackflows/leper_background"
    ]
    hunters_cabin_location = []
    incense_dryer_location = []
    leather_tanner_location = [
        "hackflows/cobbler_background"
        "hackflows/cobbler_background"
    ]
    militia_trainingcamp_location = []
    militia_trainingcamp_oriental_location = []
    lumber_camp_location = ["hackflows/carpenter_background"]
    mushroom_grove_location = [
        "hackflows/gardener_background"
        "hackflows/herbalist_background"
    ]
    orchard_location = ["hackflows/cook_background"]
    ore_smelters_location = ["hackflows/blacksmith_background"]
    peat_pit_location = ["hackflows/roofer_background"]
    pig_farm_location = ["hackflows/cook_background"]
    plantation_location = []
    salt_mine_location = []
    silk_farm_location = []
    stone_watchtower_location = ["hackflows/arbalester_background"]
    stone_watchtower_oriental_location = []
    surface_copper_vein_location = []
    surface_iron_vein_location = []
    trapper_location = []
    wheat_fields_location = ["hackflows/cook_background"]
    winery_location = []
    wooden_watchtower_location = [
        "hackflows/skirmisher_background"
        "hackflows/town_watchman_background"
        "hackflows/falconer_background"
    ]
    wool_spinner_location = []
    workshop_location = [
        "hackflows/blacksmith_background"
        "hackflows/carpenter_background"
    ]
}

// We defined data on include so that any other mod might change/update this before we patch
::XBE.mh.queue(function () {
    foreach (name, list in locations) {
        if (list.len() == 0) continue;
        local backgrounds = list;
        // By name, not hookTree: it comes to a parent after a child has copied its method
        ::XBE.mh.hook("scripts/entity/world/attached_location/" + name, function (q) {
            q.onUpdateDraftList = @(__original) function (_list) {
                __original(_list);
                if (this.isActive()) _list.extend(backgrounds);
            }
        })
    }
})
