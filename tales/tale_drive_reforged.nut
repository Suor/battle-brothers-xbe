// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_reforged==0.9.3 mod_backgrounds_and_events@dev mod_hooks stdlib@dev
// include: lib/helpers.nut lib/drive.nut

test("hiring: XBE drafts in every settlement's list", ::XBED.townDrafts, {needs = ["worldgen"]});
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
