local _ = "Rosetta" in getroottable() ? ::Rosetta._ : @(s) s;
this.paladin_commander_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_paladin_commander";
		this.m.Name = "Paladin";
		this.m.Icon = "ui/backgrounds/background_paladin.png";
		this.m.BackgroundDescription = "Paladins are men whose deeds have achieved legendary status. It is a rare sight to see one for hire, and rarer still for a mercenary group to be able to afford one.";
		this.m.GoodEnding = "Long after the %companyname% won its place in history, %name% the paladin hung up his armor, though never his sword. They say Excalibur still glows whenever darkness stirs. Peasants across the land swear that when monsters gather, a lone knight rides out of the dawn, and by dusk the monsters are gone.";
		this.m.BadEnding = "As the %companyname% faded, %name% the paladin rode out against the monster dens he had always known he could not clear alone. He went anyway. His body was found at the mouth of a cave among the slain, but the sword was gone. Some say it returned to wherever it came from, to wait for someone worthier.";
		this.m.HiringCost = 6000;
		this.m.DailyCost = 66;
		this.m.Excluded = [
			"trait.fear_beasts",
			"trait.fear_greenskins",
			"trait.fear_undead",
			"trait.ailing",
			"trait.asthmatic",
			"trait.bleeder",
			"trait.bloodthirsty",
			"trait.clubfooted",
			"trait.clumsy",
			"trait.cocky",
			"trait.craven",
			"trait.dastard",
			"trait.disloyal",
			"trait.dumb",
			"trait.fainthearted",
			"trait.fat",
			"trait.fragile",
			"trait.greedy",
			"trait.hesitant",
			"trait.impatient",
			"trait.insecure",
			"trait.irrational",
			"trait.superstitious",
			"trait.tiny",
			"trait.weasel"
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.Initiative,
			this.Const.Attributes.RangedSkill,
			this.Const.Attributes.RangedDefense
		];
		this.m.Titles = [
			"the Hero",
			"the Legend",
			"the Paladin",
			"the Lionhearted",
			"the Just",
			"the Smiter",
			"the Blessed",
			"the Heroic",
			"Lightsworn",
			"Darkslayer",
			"Lightbringer",
			"the Knight"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.AllMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Muscular;
		this.m.Level = this.Math.rand(5, 6);
		this.m.IsCombatBackground = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function getTooltip()
	{
		local ret = this.character_background.getTooltip();
		if ("Reforged" in getroottable()) {
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString(_("Has the [Exude Confidence|Perk+perk_rf_exude_confidence] [perk|Concept.Perk] permanently for free"))
			});
		}
		return ret;
	}

	function onBuildDescription()
	{
		return "{A popular saying states, there are two types of men: good men, and powerful ones. %name% is a true diamond in the rough, his very existence perfectly contradicting the idiom. Peasants herald the man as a hero, for wherever he goes monster attacks invariably lessen, and then disappear, in intensity. You ask why he is even looking for a mercenary company. He merely tells you that he knows of dens of monsters that even he cannot handle alone. His exorbitant asking salary is simply to cover his services for non monster related contracts in the meantime.}";
	}

	function onSetAppearance()
	{
		local actor = this.getContainer().getActor();
		local tattoo_body = actor.getSprite("tattoo_body");
		local tattoo_head = actor.getSprite("tattoo_head");

		if (this.Math.rand(1, 100) <= 25)
		{
			local body = actor.getSprite("body");
			tattoo_body.setBrush("scar_02_" + body.getBrush().Name);
			tattoo_body.Visible = true;
		}

		if (this.Math.rand(1, 100) <= 25)
		{
			tattoo_head.setBrush("scar_02_head");
			tattoo_head.Visible = true;
		}
	}

	function updateAppearance()
	{
		local actor = this.getContainer().getActor();
		local tattoo_body = actor.getSprite("tattoo_body");

		if (tattoo_body.HasBrush)
		{
			local body = actor.getSprite("body");
			tattoo_body.setBrush("scar_02_" + body.getBrush().Name);
		}
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [
				14,
				20
			],
			Bravery = [
				15,
				23
			],
			Stamina = [
				14,
				18
			],
			MeleeSkill = [
				14,
				14
			],
			RangedSkill = [
				0,
				0
			],
			MeleeDefense = [
				8,
				8
			],
			RangedDefense = [
				-4,
				0
			],
			Initiative = [
				-8,
				0
			]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		items.equip(this.new("scripts/items/weapons/named/named_greatsword"));
		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.equip(::XBE.armor("coat_of_plates"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("coat_of_scales"));
		}

		items.equip(::XBE.helmet("full_helm"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat | ::Const.BackgroundType.Crusader;
		local levels = {ArmorParts = 2, Repair = 2, Salvage = 1, ToolConsumption = 1, Training = 3};
		// Legends 19 has no paladin background
		if ("BackgroundModifiers" in ::Legends) levels.Terrain <- "paladin";
		::XBE.legendsModifiers(this, levels);
		this.m.PerkTreeDynamicMins.Weapon = 10;
		this.m.PerkTreeDynamicMins.Traits = 9;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["SwordTree", "HammerTree", "MaceTree", "FlailTree", "ShieldTree"],
			Defense = ["HeavyArmorTree"],
			Traits = ["TrainedTree", "LargeTree", "SturdyTree", "FitTree", "IndestructibleTree", "MartyrTree"],
			Enemy = ["UndeadTree", "OccultTree"],
			Class = ["FaithClassTree"],
			Profession = [],
			Magic = []
		});
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [
					"pg.rf_soldier"
				],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [],
				"pgc.rf_armor": [
					"pg.rf_heavy_armor"
				],
				"pgc.rf_fighting_style": []
			}
		});
	}

	function getPerkGroupCollectionMin( _collection )
	{
		switch (_collection.getID())
		{
			case "pgc.rf_shared_1":
				return _collection.getMin() + 2;

			case "pgc.rf_weapon":
				return _collection.getMin() + 2;

			case "pgc.rf_fighting_style":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		if (::Reforged.Skills.getPerkGroupMultiplier_MeleeOnly(_groupID, _perkTree) == 0)
			return 0;

		switch(_groupID)
		{
			case "pg.special.rf_back_to_basics":
			case "pg.special.rf_professional":
				return -1;

			case "pg.special.rf_leadership":
			case "pg.rf_tactician":
			case "pg.rf_vicious":
			case "pg.rf_dagger":
			case "pg.rf_polearm":
			case "pg.rf_light_armor":
				return 0;

			case "pg.rf_agile":
				return 0.5;

			case "pg.rf_fast":
				return 0.25;

			case "pg.rf_trained":
				return 4;

			case "pg.rf_tough":
				return 5;

			case "pg.rf_unstoppable":
				return 7;

			case "pg.rf_vigorous":
				return 8;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}

	function onAdded()
	{
		if (this.m.IsNew && ("Reforged" in getroottable()))
		{
			this.getContainer().add(::Reforged.new("scripts/skills/perks/perk_rf_exude_confidence", function(o) {
				o.m.IsRefundable = false;
			}));
		}
		return this.character_background.onAdded();
	}
});

