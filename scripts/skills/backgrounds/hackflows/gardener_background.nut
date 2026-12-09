this.gardener_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_gardener";
		this.m.Name = "Gardener";
		this.m.Icon = "ui/backgrounds/background_gardener.png";
		this.m.BackgroundDescription = "Gardeners are men with green thumbs often hired by noblemen to maintain extravagant gardens as status symbols.";
		this.m.GoodEnding = "%name% the gardener left the %companyname% with enough coin to buy a small estate of his own. The gardens he planted there soon outshone those of the castle he once fled, and noblemen now pay to stroll through them. Once the very lord whose household had accused him came to visit and did not recognize him. %name% had the courtesy not to remind him.";
		this.m.BadEnding = "%name% the gardener left the falling %companyname% and sought work tending gardens once more. He was hired at a castle not far from the one he had fled, and it did not take long for someone to recognize him. The old lord, still nursing his grudge, had him buried alive in his own flowerbed.";
		this.m.HiringCost = 80;
		this.m.DailyCost = 9;
		this.m.Excluded = [
			"trait.hate_undead",
			"trait.dumb",
			"trait.clumsy",
			"trait.asthmatic",
			"trait.brute",
			"trait.bloodthirsty",
			"trait.ailing"
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.Bravery
		];
		this.m.Titles = [
			"the Gardener",
			"Green Thumbed",
			"the Caretaker"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.UntidyMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.Untidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsOffendedByViolence = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{A somewhat meek individual by nature, %name% spent much of his life tending to the gardens in the lavish castles of higher nobility. When the lord\'s wife became pregnant while he was out on campaign, the household required a scapegoat. Poor %name% drew the short straw, and lacking the courage to prove his innocence, fled the estate. He does seem a bit more timid to you than normal, but nonetheless carries himself like an outdoorsman.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [-3, -3]
			Stamina = [4, 4]
			MeleeSkill = [0, 2]
			RangedSkill = [0, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [4, 4]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		items.equip(::XBE.armor("linen_tunic"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.OffendedByViolence | ::Const.BackgroundType.Lowborn;
		::XBE.legendsModifiers(this, {Stash = 1, Gathering = 2, Terrain = "farmhand"});
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamicMins.Traits = 8;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["PolearmTree", "CleaverTree", "SlingTree", "ThrowingTree"],
			Defense = ["ClothArmorTree"],
			Traits = ["FastTree", "FitTree", "CalmTree", "OrganisedTree"],
			Enemy = [],
			Class = [],
			Profession = ["HerbalistProfessionTree"],
			Magic = []
		});
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [
					"pg.rf_laborer"
				],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [],
				"pgc.rf_armor": [],
				"pgc.rf_fighting_style": []
			}
		});
	}

	function getPerkGroupCollectionMin( _collection )
	{
		switch (_collection.getID())
		{
			case "pgc.rf_weapon":
				return _collection.getMin() - 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() - 1;

			case "pgc.rf_shared_1":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			
			case "pg.rf_fast":
				return 2;

			case "pg.rf_unstoppable":
				return 1.25;

			case "pg.rf_vigorous":
				return 1.33;

			case "pg.special.rf_leadership":
				return 0.5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

