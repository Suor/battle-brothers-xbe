this.cartographer_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_cartographer";
		this.m.Name = "Cartographer";
		this.m.Icon = "ui/backgrounds/background_cartographer.png";
		this.m.BackgroundDescription = "Cartographers specialize in the creation of accurate maps. Unlike historians, they have modest experience outdoors from their time spent travelling with supply caravans to map the landscape.";
		this.m.GoodEnding = "%name% the cartographer left the %companyname% to chart the lands beyond the edges of every known map. The maps he sends back are so accurate that noble houses fight over the copies. The sickly boy his hometown once scorned now has a mountain pass named after him.";
		this.m.BadEnding = "%name% the cartographer left the failing %companyname% to map a stretch of wilderness no one had charted before. His frail health gave out somewhere in the marshes. A trapper found his body months later, curled around a satchel of maps, the last one ending abruptly halfway across the page.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 8;
		this.m.Excluded = [
			"trait.bloodthirsty",
			"trait.brute",
			"trait.cocky",
			"trait.dumb",
			"trait.hate_beasts",
			"trait.impatient",
			"trait.irrational",
		];
		this.m.Titles = [
			"the Studious",
			"the Cartographer",
			"the Mapmaker",
			"the Sketcher",
			"the Observant"
		];
		this.m.Faces = this.Const.Faces.SmartMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Tidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsOffendedByViolence = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{Plagued by a chronic illness since birth, %name% was never able to grow to the health and constitution of even an average man. Unable to help his hometown defend itself by joining the militia, %name% was scorned by his peers. Aghast at the shame he felt he was bringing upon his family, he one day risked life and limb by charting the local area and discovering locations of bandit hideouts. This information proved critical in repelling the next raid, and jeers turned quickly to praise for %name%\'s ability. Now he seeks to map places uncharted by man. He would be better suited to hire a mercenary band than join one; but nevertheless you muse that it would be nice to have another man with brains in the outfit.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [-10, -5]
			Bravery = [-2, -2]
			Stamina = [-3, -3]
			MeleeSkill = [0, 0]
			RangedSkill = [0, 0]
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
		items.equip(::XBE.armor("linen_tunic"));
		r = this.Math.rand(0, 3);

		if (r == 0)
		{
			items.equip(::XBE.helmet("feathered_hat"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.OffendedByViolence | ::Const.BackgroundType.Educated;
		::XBE.legendsModifiers(this, {Stash = 1, Scout = 3, Gathering = 1, Terrain = "messenger"});
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamicMins.Defense = 1;
		this.m.PerkTreeDynamicMins.Traits = 8;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["DaggerTree", "PolearmTree", "SpearTree", "SlingTree"],
			Defense = ["ClothArmorTree"],
			Traits = ["IntelligentTree", "OrganisedTree", "AgileTree", "CalmTree"],
			Enemy = [],
			Class = [],
			Profession = ["CaravaneerProfessionTree"],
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
			case "pgc.rf_shared_1":
				return _collection.getMin() + 1;

			case "pgc.rf_weapon":
				return _collection.getMin() - 1;

			case "pgc.rf_armor":
				return _collection.getMin() - 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_tough":
				return 0;

			case "pg.rf_vigorous":
				return 0.66;

			case "pg.rf_agile":
				return 2;

			case "pg.special.rf_student":
				return 4;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

