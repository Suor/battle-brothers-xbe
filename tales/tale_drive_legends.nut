// mode: campaign seed=bbtest-xbe fresh=1
// mods: mod_legends==19.4.23 mod_backgrounds_and_events@dev mod_hooks stdlib@dev
// include: lib/helpers.nut lib/drive.nut

// Legends 19.4.23: see FOUND_BUGS.md, XBE-6 to XBE-8.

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
