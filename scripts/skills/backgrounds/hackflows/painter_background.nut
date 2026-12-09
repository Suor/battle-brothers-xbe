this.painter_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_painter";
		this.m.Name = "Painter";
		this.m.Icon = "ui/backgrounds/background_painter.png";
		this.m.BackgroundDescription = "Unsuited to the hardships of both combat and reality as a whole, painters nevertheless create beautiful artwork capable of briefly staving off the bleakness of life.";
		this.m.GoodEnding = "%name% the painter retired from the %companyname% and went back to his easel. His paintings of the company\'s battles caused quite a stir, and collectors now pay fortunes for them. A great mural of the %companyname% hangs in the hall of a noble house, and if you look closely you\'ll find a frail-looking man with a brush tucked in among the fighters.";
		this.m.BadEnding = "%name% the painter left the dying %companyname% and tried to sell his paintings once more. Nobody wanted pictures of war in a land already full of it. He spent his last days painting the same battle over and over in a cold garret, and died penniless among canvases no one will ever see.";
		this.m.HiringCost = 140;
		this.m.DailyCost = 9;
		this.m.Excluded = [
			"trait.athletic",
			"trait.bloodthirsty",
			"trait.brute",
			"trait.cocky",
			"trait.dumb",
			"trait.hate_beasts",
			"trait.huge",
			"trait.impatient",
			"trait.iron_jaw",
			"trait.iron_lungs",
			"trait.irrational",
			"trait.strong",
			"trait.sure_footing",
			"trait.tough"
		];
		this.m.Titles = [
			"the Artist",
			"the Painter",
			"the Creator",
			"the Artisan"
		];
		this.m.Faces = this.Const.Faces.SmartMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Tidy;
		this.m.Bodies = this.Const.Bodies.Thick;
		this.m.IsOffendedByViolence = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{In better days, %name% the painter spent his time painting beautiful landscapes and selling them to rich art collectors. Sadly, in these difficult times demand for such artwork has dried up. Lacking much in the way of other worldly skills, the hapless painter has been forced to turn to mercenary work. Though he certainly looks a little frail, he appears to be able to know his way around a sword about as well as any other man.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [-8, -4]
			Bravery = [-5, 5]
			Stamina = [-2, 0]
			MeleeSkill = [0, 0]
			RangedSkill = [0, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [0, 5]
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
		this.m.BackgroundType = ::Const.BackgroundType.OffendedByViolence | ::Const.BackgroundType.Educated;
		::XBE.legendsModifiers(this, {Crafting = 1, Barter = 1});
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamicMins.Defense = 1;
		this.m.PerkTreeDynamicMins.Traits = 8;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["DaggerTree", "PolearmTree", "ThrowingTree", "SlingTree"],
			Defense = ["ClothArmorTree"],
			Traits = ["IntelligentTree", "InspirationalTree", "CalmTree", "FastTree"],
			Enemy = [],
			Class = [],
			Profession = [],
			Magic = []
		});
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
			case "pgc.rf_weapon":
				return _collection.getMin() - 1;

			case "pgc.rf_armor":
				return _collection.getMin() - 1;

			case "pgc.rf_shared_1":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_tough":
				return 0.33;

			case "pg.rf_fast":
				return 1.25;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

