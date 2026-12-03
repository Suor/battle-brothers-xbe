this.fletcher_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_fletcher";
		this.m.Name = "Fletcher";
		this.m.Icon = "ui/backgrounds/background_fletcher.png";
		this.m.BackgroundDescription = "Fletchers are the counterpart of bowyers, specializing in making and selling arrows.";
		this.m.GoodEnding = "Having enough of all the fighting, %name% the once-beggar retired from the %companyname%. You know the man made a pretty crown in his time with the mercenary company, yet the other day you saw him out begging again. You asked if he\'d wasted all his money and he laughed. He said he\'d purchased land and was doing just fine. Then he held out his little tin and asked for a crown. You gave him two.";
		this.m.BadEnding = "The fighting life is a rough one, and %name% the once-beggar saw fit to retire from it before it became a deadly one. Unfortunately, he went back to beggaring. Word has it that a nobleman cleaned a city of riff-raff and sent them marching north despite it being winter. Cold and hungry, %name% died on the side of a road, a tin cup frozen to his finger.";
		this.m.HiringCost = 150;
		this.m.DailyCost = 8;
		this.m.Excluded = [
			"trait.hate_undead",
			"trait.clumsy",
			"trait.short_sighted",
			"trait.cocky",
			"trait.dumb",
			"trait.brute",
			"trait.bloodthirsty"
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.Hitpoints,
			this.Const.Attributes.Bravery
		];
		this.m.Titles = [
			"the Arrowmaker",
			"the Arrow Seller",
			"the Craftsman"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Tidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsLowborn = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{A man of humble origins, %name% found a talent early on for crafting ammunition and has been at it ever since. Fortunately for him, the war and strife in the world had hitherto given him plenty of work. Despite this, %name% always felt that there was more to see in the world. You aren\'t sure if the man will be able to make a name for himself in the history books, but he should know his way around a bow, at the very least.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [-4, 0]
			Bravery = [-4, 0]
			Stamina = [0, 0]
			MeleeSkill = [0, 0]
			RangedSkill = [10, 13]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [5, 10]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		items.equip(::XBE.armor("apron"));
		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.helmet("feathered_hat"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Lowborn;
		this.m.PerkTreeDynamicMins.Defense = 1;
		this.m.PerkTreeDynamic = {
			Weapon = [::Const.Perks.BowTree, ::Const.Perks.CrossbowTree, ::Const.Perks.ThrowingTree, ::Const.Perks.DaggerTree],
			Defense = [::Const.Perks.ClothArmorTree],
			Traits = [::Const.Perks.CalmTree, ::Const.Perks.OrganisedTree, ::Const.Perks.FastTree, ::Const.Perks.AgileTree],
			Enemy = [],
			Class = [],
			Profession = [::Const.Perks.WoodworkingProfessionTree],
			Magic = []
		};
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [],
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
			case "pgc.rf_armor":
				return _collection.getMin() - 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_tough":
			case "pg.special.rf_leadership":	// was "pg.rf_leadership", which does not exist
				return 0.75;

			case "pg.rf_fast":
				return 3;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

