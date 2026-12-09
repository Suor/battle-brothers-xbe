this.carpenter_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_carpenter";
		this.m.Name = "Carpenter";
		this.m.Icon = "ui/backgrounds/background_carpenter.png";
		this.m.BackgroundDescription = "Carpenters can often be found in forest settlements, doing the critical work of converting logs to high quality planks.";
		this.m.GoodEnding = "%name% the carpenter retired from the %companyname% with enough crowns to open a workshop of his own. On one trip into the forest he finally learned what had become of his older brother, though he never told anyone what he found. He now makes the finest furniture in %randomtown%, and every piece bears a small carving of two brothers chopping wood.";
		this.m.BadEnding = "With the %companyname% falling apart, %name% the carpenter went back into the forest to learn the fate of his lost brother once and for all. He never came back either. Woodsmen speak of two axes found buried side by side in an old stump, and of whispers among the trees at dusk.";
		this.m.HiringCost = 70;
		this.m.DailyCost = 7;
		this.m.Excluded = [
			"trait.brute",
			"trait.clumsy",
			"trait.tiny",
		];
		this.m.Titles = [
			"the Craftsman",
			"the Carpenter",
			"the Woodworker"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.CommonMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Untidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsLowborn = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{From humble beginnings was raised a humble man. %name% the carpenter lived simply, taking up the fine work that his father and his grandfather had before. He and his older brother had made a great team. His brother had a much stronger build, and so chopped the wood that %name% would then cut into workable construction materials. One day %name%\'s brother ventured into the forests to chop wood, but never returned in the evening. %name%, seeking answers, small in stature but not in bravery, now seeks to solve the mystery of his older brother once and for all.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [4, 4]
			Bravery = [0, 0]
			Stamina = [-2, -2]
			MeleeSkill = [3, 3]
			RangedSkill = [0, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [0, 0]
		};
		return c;
	}

	function onSetAppearance()
	{
		local actor = this.getContainer().getActor();
		local dirt = actor.getSprite("dirt");
		dirt.Visible = true;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		items.equip(::XBE.armor("linen_tunic"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Lowborn;
		::XBE.legendsModifiers(this, {Stash = 1, Repair = 2, Salvage = 1, ToolConsumption = 1});
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["HammerTree", "AxeTree", "PolearmTree", "ThrowingTree"],
			Defense = ["LightArmorTree"],
			Traits = ["LargeTree", "SturdyTree", "OrganisedTree", "IndestructibleTree"],
			Enemy = [],
			Class = [],
			Profession = ["WoodworkingProfessionTree", "RepairProfessionTree"],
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
			case "pgc.rf_fighting_style":
				return _collection.getMin() - 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_vigorous":
				return 0.55;

			case "pg.rf_unstoppable":
				return 1.5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

