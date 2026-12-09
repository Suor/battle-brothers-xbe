this.cook_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_cook";
		this.m.Name = "Cook";
		this.m.Icon = "ui/backgrounds/background_cook.png";
		this.m.BackgroundDescription = "Cooks have little combat or travel experience, having spent most of their careers indoors preparing delicious meals for the local nobility.";
		this.m.GoodEnding = "%name% the cook retired from the %companyname% and opened an inn whose kitchen became famous across the land. Lords travel for days to taste his stews, and on holidays he still sends a cart of food to the poor, as a lord once did for him. He is never hungry anymore, and judging by his waistline, he never will be again.";
		this.m.BadEnding = "%name% the cook left the declining %companyname% and found work in a nobleman\'s kitchen once more. Old habits die hard: when famine struck, he was caught in the larder again, this time with a whole ham under his arm. The lord had his hands cut off, and you hear he now begs at the gates of %randomtown%.";
		this.m.HiringCost = 150;
		this.m.DailyCost = 8;
		this.m.Excluded = [
			"trait.bleeder",
			"trait.clumsy",
			"trait.cocky",
			"trait.impatient",
			"trait.spartan",
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.Fatigue
		];
		this.m.Titles = [
			"the Cook",
			"the Chef",
			"the Fat",
			"the Jolly"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.CommonMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Thick;
		this.m.IsOffendedByViolence = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{%name% the cook has always liked food. Once, during better times, a local lord contributed several delicacies to a peasant holiday. Upon sampling the baked treats, %name% was so overcome with emotion that he begged the lord to allow his chef to accept him as an understudy, so that he may bring smiles to other poor folk in the future. The gracious nobleman accepted, and for a time %name% spent happy years honing his craft. Sadly, after being caught sampling food from the larder during times of hardship, %name% has been kicked to the curb. Oddly enough, this hasn\'t seemed to bother the cook very much. He now seeks mercenary work so that he \'doesn\'t have to be so damn hungry all the time.\'}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [8, 14]
			Bravery = [-5, -5]
			Stamina = [2, -5]
			MeleeSkill = [0, 0]
			RangedSkill = [-4, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [-4, -4]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		items.equip(::XBE.armor("apron"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.OffendedByViolence;
		::XBE.legendsModifiers(this, {Stash = 1, Hunting = 1, Gathering = 1, Cooking = 3});
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["CleaverTree", "DaggerTree", "MaceTree", "ThrowingTree"],
			Defense = ["ClothArmorTree"],
			Traits = ["LargeTree", "IndestructibleTree", "CalmTree", "OrganisedTree"],
			Enemy = [],
			Class = [],
			Profession = ["ChefProfessionTree"],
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
					"pg.rf_dagger"
				],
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
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.special.rf_leadership":
				return 0.5;

			case "pg.rf_fast":
				return 0.75;

			case "pg.rf_tough":
				return 3;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

