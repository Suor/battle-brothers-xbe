this.myrmidon_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_myrmidon";
		this.m.Name = "Myrmidon";
		this.m.Icon = "ui/backgrounds/background_myrmidon.png";
		this.m.BackgroundDescription = "Not quite strong enough to be raiders, not quite sneaky enough to be thieves, myrmidons nevertheless make up for their lack of standout talents with their eagerness to commit unscrupulous acts.";
		this.m.GoodEnding = "%name% the myrmidon left the %companyname% with more coin than he ever made robbing caravans. He bought a tavern by the road where he once ambushed merchants, and now he feeds and guards them for a modest fee. Some say it\'s still robbery, only with soup.";
		this.m.BadEnding = "%name% the myrmidon left the failing %companyname% and drifted back to the only other life he knew. He became a right hand man once more, to a brigand leader even crueler than his last. When the lord\'s men came, it was %name% who had sold out the camp this time, but they hanged him with the rest anyway.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 15;
		this.m.Excluded = [
			"trait.brave",
			"trait.bright",
			"trait.clubfooted",
			"trait.craven",
			"trait.determined",
			"trait.fragile",
			"trait.loyal",
		];
		this.m.Titles = [
			"the Rat",
			"the Scummy",
			"the Brutal",
			"the Criminal",
			"the Highwayman"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.UntidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Raider;
		this.m.Bodies = this.Const.Bodies.Muscular;
		this.m.Level = this.Math.rand(1, 3);
		this.m.IsCombatBackground = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{Tough enough to be a bandit, but not tough enough to be a bandit leader, %name% the myrmidon spent much of his time as the right hand man of a notorious brigand leader. This came to an abrupt end when a fellow bandit betrayed the location of their base camp and the group was ambushed by a large noble force and cohort of mercenaries. With his leader and most of his comrades killed, %name% has decided that it is time for a career change.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [4, 4]
			Bravery = [-4, -4]
			Stamina = [4, 4]
			MeleeSkill = [5, 5]
			RangedSkill = [6, 8]
			MeleeDefense = [0, 3]
			RangedDefense = [0, 3]
			Initiative = [3, 3]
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
		local r;
		r = this.Math.rand(0, 5);

		if (r == 0)
		{
			items.equip(this.new("scripts/items/weapons/falchion"));
		}
		else if (r == 1)
		{
			items.equip(this.new("scripts/items/weapons/flail"));
		}
		else if (r == 2)
		{
			items.equip(this.new("scripts/items/weapons/hand_axe"));
		}
		else if (r == 3)
		{
			items.equip(this.new("scripts/items/weapons/morning_star"));
		}
		else if (r == 4)
		{
			items.equip(this.new("scripts/items/weapons/military_pick"));
		}
		else if (r == 5)
		{
			items.equip(this.new("scripts/items/weapons/boar_spear"));
		}

		r = this.Math.rand(0, 0);

		if (r == 0)
		{
			items.equip(this.new("scripts/items/shields/wooden_shield"));
		}

		r = this.Math.rand(0, 3);

		if (r == 0)
		{
			items.equip(::XBE.armor("padded_leather"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("patched_mail_shirt"));
		}
		else if (r == 2)
		{
			items.equip(::XBE.armor("worn_mail_shirt"));
		}
		else if (r == 3)
		{
			items.equip(::XBE.armor("leather_lamellar"));
		}

		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.helmet("dented_nasal_helmet"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.helmet("nasal_helmet_with_rusty_mail"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat | ::Const.BackgroundType.Outlaw;
		::XBE.legendsModifiers(this, {Scout = 1, Training = 1});
		this.m.PerkTreeDynamicMins.Weapon = 9;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["AxeTree", "FlailTree", "SpearTree", "HammerTree", "SwordTree", "ThrowingTree"],
			Defense = ["MediumArmorTree"],
			Traits = ["ViciousTree", "DeviousTree", "FitTree", "FastTree", "TrainedTree"],
			Enemy = ["CivilizationTree"],
			Class = [],
			Profession = [],
			Magic = []
		});
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [
					"pg.rf_raider"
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
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.special.rf_leadership":
				return 0.25;

			case "pg.rf_agile":
			case "pg.rf_trained":
			case "pg.rf_vicious":
				return 1.33;

			case "pg.rf_fast":
				return 1.5;

			case "pg.rf_tough":
			case "pg.rf_vigorous":
			case "pg.rf_throwing":
			case "pg.rf_tactician":
				return 2;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

