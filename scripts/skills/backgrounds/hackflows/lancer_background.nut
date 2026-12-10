local _ = "Rosetta" in getroottable() ? ::Rosetta._ : @(s) s;
this.lancer_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_lancer";
		this.m.Name = "Lancer";
		this.m.Icon = "ui/backgrounds/background_lancer.png";
		this.m.BackgroundDescription = "Lancers, true to their namesake, are extremely proficient with lances and polearms. Though they perform well in jousting tournaments, in terms of general combat hardiness they fall short of true knights.";
		this.m.GoodEnding = "%name% the lancer left the %companyname% having found the glory the jousting ring never gave him. He returned to the tournaments anyway, and now rides with such skill that few knights are willing to face him. Noble houses pay him handsomely to ride under their colors, and the heralds announce him as the lance of the %companyname%.";
		this.m.BadEnding = "With the %companyname% in decline, %name% the lancer went back to the tournaments. His heart was no longer in it, and he had grown careless. A splintered lance caught him through the visor in front of a cheering crowd, and he was carried from the lists on his own shield.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 22;
		this.m.Excluded = [
			"trait.fear_beasts",
			"trait.fear_greenskins",
			"trait.fear_undead",
			"trait.ailing",
			"trait.asthmatic",
			"trait.bleeder",
			"trait.clubfooted",
			"trait.clumsy",
			"trait.craven",
			"trait.dastard",
			"trait.fragile",
			"trait.hesitant",
			"trait.impatient",
			"trait.insecure",
			"trait.irrational",
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.RangedSkill,
			this.Const.Attributes.RangedDefense
		];
		this.m.Titles = [
			"the Lancer",
			"the Lance",
			"the Jouster",
			"the Spearman",
			"the Child of Light",
			"the Stabber"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsCombatBackground = true;
		this.m.Level = this.Math.rand(2, 4);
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
				text = ::Reforged.Mod.Tooltips.parseString(_("Has the [Polearm Mastery|Perk+perk_mastery_polearm] [perk|Concept.Perk] permanently for free"))
			});
		}
		return ret;
	}

	function onBuildDescription()
	{
		return "{Having received special combat training in his youth, %name% used his spear proficiency to earn his living by entering and winning jousting tournaments. Yet as time went on the lancer felt the glory in the jousting ring to be incomplete. Now he seeks to make a name for himself in no holds barred combat.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [10, 3]
			Stamina = [4, 8]
			MeleeSkill = [13, 10]
			RangedSkill = [0, 0]
			MeleeDefense = [2, 4]
			RangedDefense = [0, 4]
			Initiative = [5, 5]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		items.equip(this.new("scripts/items/weapons/fighting_spear"));
		items.addToBag(this.new("scripts/items/weapons/throwing_spear"));
		r = this.Math.rand(1, 100);

		if (r > 95)
		{
			items.equip(::XBE.helmet("sallet_helmet"));
		}
		else if (r > 70)
		{
			items.equip(::XBE.helmet("closed_mail_coif"));
		}
		else if (r > 30)
		{
			items.equip(::XBE.helmet("rusty_mail_coif"));
		}

		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.armor("leather_lamellar"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("leather_scale_armor"));
		}
		else if (r == 2)
		{
			items.equip(::XBE.armor("gambeson"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat;
		local levels = {ArmorParts = 1, Stash = 1, Training = 2};
		if ("BackgroundModifiers" in ::Legends) levels.Terrain <- "legend_horserider";
		::XBE.legendsModifiers(this, levels);
		// Legends 19's horserider script lacks the _background suffix ::XBE.legendsModifiers() looks for
		if (!("BackgroundModifiers" in ::Legends))
			this.m.Modifiers.Terrain = ::new("scripts/skills/backgrounds/legend_horserider").m.Modifiers.Terrain;
		this.m.PerkTreeDynamicMins.Weapon = 10;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["PolearmTree", "SpearTree", "ShieldTree", "MaceTree"],
			Defense = ["HeavyArmorTree", "MediumArmorTree"],
			Traits = ["TrainedTree", "InspirationalTree", "IntelligentTree", "FitTree"],
			Enemy = ["SwordmastersTree"],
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
					"pg.rf_soldier"
				],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [
					"pg.rf_polearm",
					"pg.rf_spear"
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
				return _collection.getMin() + 2;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		if (::Reforged.Skills.getPerkGroupMultiplier_MeleeOnly(_groupID, _perkTree) == 0)
			return 0;

		switch(_groupID)
		{
			case "pg.rf_cleaver":
			case "pg.rf_dagger":
			case "pg.rf_sword":
				return 0;
			case "pg.rf_throwing":
				return 0;

			case "pg.rf_agile":
				return 1.5;

			case "pg.rf_fast":
			case "pg.rf_unstoppable":
			case "pg.rf_vicious":
				return 2;

			case "pg.rf_vigorous":
				return 2.5;

			case "pg.special.rf_leadership":
				return 4;

			case "pg.rf_tactician":
				return 7.5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}

	function onBuildPerkTree()
	{
		local perkTree = this.getContainer().getActor().getPerkTree();
		if (perkTree.hasPerk("perk.rf_professional"))
		{
			perkTree.removePerk("perk.rf_professional");
		}
	}

	function onAdded()
	{
		if (this.m.IsNew && ("Reforged" in getroottable()))
		{
			this.getContainer().add(::Reforged.new("scripts/skills/perks/perk_mastery_polearm", function(o) {
				o.m.IsRefundable = false;
			}));
		}
		return this.character_background.onAdded();
	}
});

