this.atilliator_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_atilliator";
		this.m.Name = "Atilliator";
		this.m.Icon = "ui/backgrounds/background_atilliator.png";
		this.m.BackgroundDescription = "Atilliators tend to have some knowledge about how to use the ranged weaponry they used to craft.";
		this.m.GoodEnding = "While at a jousting tournament, a young boy was using an oddly shaped, yet perfectly crafted bow. His aiming hand was shaky, yet the arrows did not wobble upon being loosed. After he won the competition, you inquired about where the boy had gotten such an incredible bow. He stated that a bowyer by the name of %name% had crafted it. Apparently, he\'s known for making the finest bows in all the land!";
		this.m.BadEnding = "After you left the %companyname%, you sent a letter inquiring about the status of %name% the bowyer. You got word that he had discovered a way to craft the finest bow possible and, instead of giving this secret to the company, he departed to start his own business. He did not get far: whatever he had learned about his trade died with him on a muddy road out {north | south | west | east} of here, his body ironically skewered with what is said to have been a dozen arrows.";
		this.m.HiringCost = 80;
		this.m.DailyCost = 8;
		this.m.Excluded = [
			"trait.cocky",
			"trait.dumb",
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.MeleeSkill
		];
		this.m.Titles = [
			"the Crossbow Crafter",
			"the Atilliator",
			"the Crafter",
			"the Patient"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Tidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{With deft fingers and a gift for linking together machinery, %name% actually began his career as an architect for siege engines. However, after his lord\'s castle was assailed by catapaults and trebuchets of %name%\'s own design, %name% was forced to flee for his life and undergo a hasty career change. Fortunately for him his gift with machines applies just as well to crossbows as it does rockslingers. Having recently caught wind that his original lord has been on the hunt for him, %name% now seeks a more mobile occupation.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [-5, 0]
			Stamina = [-5, 0]
			MeleeSkill = [0, 0]
			RangedSkill = [10, 13]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [0, 0]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		r = this.Math.rand(0, 100);

		if (r > 60)
		{
			items.equip(this.new("scripts/items/weapons/crossbow"));
		}
		else
		{
			items.equip(this.new("scripts/items/weapons/light_crossbow"));
		}

		items.equip(this.new("scripts/items/ammo/quiver_of_bolts"));
		items.equip(::XBE.armor("apron"));
		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.helmet("feathered_hat"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Ranger;
		this.m.Modifiers.Ammo = ::Const.LegendMod.ResourceModifiers.Ammo[2];
		this.m.Modifiers.Repair = ::Const.LegendMod.ResourceModifiers.Repair[1];
		this.m.Modifiers.Barter = ::Const.LegendMod.ResourceModifiers.Barter[1];
		this.m.Modifiers.ToolConsumption = ::Const.LegendMod.ResourceModifiers.ToolConsumption[1];
		this.m.Modifiers.Fletching = ::Const.LegendMod.ResourceModifiers.Fletching[2];
		this.m.PerkTreeDynamic = {
			Weapon = [::Const.Perks.CrossbowTree, ::Const.Perks.BowTree, ::Const.Perks.DaggerTree, ::Const.Perks.HammerTree],
			Defense = [::Const.Perks.ClothArmorTree],
			Traits = [::Const.Perks.CalmTree, ::Const.Perks.OrganisedTree, ::Const.Perks.IntelligentTree, ::Const.Perks.FastTree],
			Enemy = [],
			Class = [],
			Profession = [::Const.Perks.RepairProfessionTree, ::Const.Perks.WoodworkingProfessionTree],
			Magic = []
		};
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [
					"pg.rf_crossbow"
				],
				"pgc.rf_armor": [],
				"pgc.rf_fighting_style": [
					"pg.rf_ranged"
				]
			}
		});
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_vigorous":
			case "pg.special.rf_leadership":
				return 0.5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

