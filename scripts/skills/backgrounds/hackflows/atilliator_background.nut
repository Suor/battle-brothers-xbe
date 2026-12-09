this.atilliator_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_atilliator";
		this.m.Name = "Atilliator";
		this.m.Icon = "ui/backgrounds/background_atilliator.png";
		this.m.BackgroundDescription = "Atilliators tend to have some knowledge about how to use the ranged weaponry they used to craft.";
		this.m.GoodEnding = "%name% the atilliator retired from the %companyname% a wealthy man. Tired of hiding from his old lord, he sold his services to the lord\'s rivals and built them siege engines the likes of which the land had never seen. His former master\'s castle fell within a fortnight. Last you heard, %name% was an honored guest at the court of a great noble house, tinkering with a crossbow that loads itself.";
		this.m.BadEnding = "As the %companyname% fell apart, %name% the atilliator slipped away, hoping to vanish into some quiet workshop. His old lord\'s men found him there within a year. They say the lord had him strapped to one of the catapults of his own design and hurled at the walls of a rebel town. Nobody claimed what was left.";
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
		return "{With deft fingers and a gift for linking together machinery, %name% actually began his career as an architect for siege engines. However, after his lord\'s castle was assailed by catapults and trebuchets of %name%\'s own design, %name% was forced to flee for his life and undergo a hasty career change. Fortunately for him his gift with machines applies just as well to crossbows as it does rockslingers. Having recently caught wind that his original lord has been on the hunt for him, %name% now seeks a more mobile occupation.}";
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
		::XBE.legendsModifiers(this, {Ammo = 2, Repair = 1, Barter = 1, ToolConsumption = 1, Fletching = 2});
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["CrossbowTree", "BowTree", "DaggerTree", "HammerTree"],
			Defense = ["ClothArmorTree"],
			Traits = ["CalmTree", "OrganisedTree", "IntelligentTree", "FastTree"],
			Enemy = [],
			Class = [],
			Profession = ["RepairProfessionTree", "WoodworkingProfessionTree"],
			Magic = []
		});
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

