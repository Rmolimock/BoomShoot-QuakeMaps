// pickups.qc: what lies about: the looks and amounts of the
// stock definitions, then the map names.
entity old_nails; entity old_nails_big;     // for an old name with amounts of its own

void(entity d, string model, string snd, string text) Item_Set =
{
	d.it_model = model; d.it_sound = snd; d.it_text = text;
	d.it_mins = '-16 -16 0'; d.it_maxs = '16 16 56';
};

// health and ammo: the box starts at a corner
void(entity d, string model, string snd, string text, float amount) Item_SetBox =
{
	Item_Set(d, model, snd, text);
	d.it_mins = '0 0 0'; d.it_maxs = '32 32 56';
	d.it_amount = amount;
};

void(entity d, string model, string snd, string text) Item_SetTall =
{
	Item_Set(d, model, snd, text);
	d.it_mins = '-16 -16 -24'; d.it_maxs = '16 16 32';
};

void(entity d, string text, float skin_number, float points,
	float share) Item_SetArmor =
{
	Item_Set(d, "progs/armor.mdl", "items/armor1.wav", text);
	d.it_skin = skin_number; d.it_amount = points; d.it_share = share;
};

__accumulate void() Items_Setup =
{
	Item_SetBox(itm_health_small, "maps/b_bh10.bsp", "items/r_item1.wav", "+15 health",
		15);
	Item_SetBox(itm_health, "maps/b_bh25.bsp", "items/health1.wav", "+25 health", 25);
	Item_SetBox(itm_health_super, "maps/b_bh100.bsp", "items/r_item2.wav",
		"+100 health. What is over 100 will fade", 100);
	Item_SetArmor(itm_armor_light, "Green armor, 100", 0, 100, 0.3);
	Item_SetArmor(itm_armor_mid, "Yellow armor, 150", 1, 150, 0.6);
	Item_SetArmor(itm_armor_heavy, "Red armor, 200", 2, 200, 0.8);
	Item_SetBox(itm_shells, "maps/b_shell0.bsp", "weapons/lock4.wav", "+20 shells", 20);
	Item_SetBox(itm_shells_big, "maps/b_shell1.bsp", "weapons/lock4.wav", "+40 shells",
		40);
	Item_SetBox(itm_nails, "maps/b_nail0.bsp", "weapons/lock4.wav", "+25 nails", 25);
	Item_SetBox(itm_nails_big, "maps/b_nail1.bsp", "weapons/lock4.wav", "+50 nails",
		50);
	old_nails = Item_New("nails", "", Take_Ammo, AMMO_NAILS, 0);
	old_nails_big = Item_New("nails", "", Take_Ammo, AMMO_NAILS, 0);
	Item_SetBox(old_nails, "maps/b_nail0.bsp", "weapons/lock4.wav", "+20 nails", 20);
	Item_SetBox(old_nails_big, "maps/b_nail1.bsp", "weapons/lock4.wav", "+40 nails",
		40);
	Item_SetBox(itm_rockets, "maps/b_rock0.bsp", "weapons/lock4.wav", "+5 rockets", 5);
	Item_SetBox(itm_rockets_big, "maps/b_rock1.bsp", "weapons/lock4.wav", "+10 rockets",
		10);
	Item_SetBox(itm_cells, "maps/b_batt0.bsp", "weapons/lock4.wav", "+6 cells", 6);
	Item_SetBox(itm_cells_big, "maps/b_batt1.bsp", "weapons/lock4.wav", "+12 cells",
		12);
	string ring = By_Theme("misc/medkey.wav", "misc/runekey.wav", "misc/basekey.wav");
	Item_SetTall(itm_key1,
		By_Theme("progs/w_s_key.mdl", "progs/m_s_key.mdl", "progs/b_s_key.mdl"), ring,
		By_Theme("Silver key", "Silver rune key", "Silver key card"));
	Item_SetTall(itm_key2,
		By_Theme("progs/w_g_key.mdl", "progs/m_g_key.mdl", "progs/b_g_key.mdl"), ring,
		By_Theme("Gold key", "Gold rune key", "Gold key card"));
	// looks and words come from the map object
	Item_SetTall(itm_trophy, "", "misc/runekey.wav", "");
	Item_Set(itm_pack, "progs/backpack.mdl", "weapons/lock4.wav", "A pack with ammo");

	Item_SetTall(itm_fury, "progs/quaddama.mdl", "items/damage.wav",
		"Quad: your blows count four times");
	itm_fury.it_warn_text = "Quad ends in 3 seconds";
	itm_fury.it_warn_sound = "items/damage2.wav";
	itm_fury.it_use_sound = "items/damage3.wav";
	Item_SetTall(itm_guard, "progs/invulner.mdl", "items/protect.wav",
		"Pentagram: nothing can kill you");
	itm_guard.it_warn_text = "Pentagram ends in 3 seconds";
	itm_guard.it_warn_sound = "items/protect2.wav";
	itm_guard.it_use_sound = "items/protect3.wav";
	itm_guard.it_use_gap = 2;
	Item_SetTall(itm_veil, "progs/invisibl.mdl", "items/inv1.wav",
		"Ring: the monsters lose sight of you");
	itm_veil.it_warn_text = "Ring ends in 3 seconds";
	itm_veil.it_warn_sound = "items/inv2.wav"; itm_veil.it_use_sound = "items/inv3.wav";
	itm_veil.it_use_gap = 1.4; itm_veil.it_use_rand = 2.6;
	Item_SetTall(itm_suit, "progs/suit.mdl", "items/suit.wav",
		"Suit: air to breathe, and safe in slime");
	itm_suit.it_warn_text = "Suit ends in 3 seconds";
	itm_suit.it_warn_sound = "items/suit2.wav";
};

// ---- map names ----
void(entity d) Lay_Out =
{
	Key_Wiring();
	Item_Place(d);
};

void(entity small, entity large) Lay_Ammo =
{
	Lay_Out((self.spawnflags & 1) ? large : small);
};

void() item_shells = { Lay_Ammo(itm_shells, itm_shells_big); };
void() item_spikes = { Lay_Ammo(itm_nails, itm_nails_big); };
void() item_rockets = { Lay_Ammo(itm_rockets, itm_rockets_big); };
void() item_cells = { Lay_Ammo(itm_cells, itm_cells_big); };

// An early name for ammunition that a few maps still use: 1 shells, 2
// rockets, 4 nails, and 8 for the large box.
void() item_weapon =
{
	float large = self.spawnflags & 8;
	if (self.spawnflags & 1)
		Lay_Out(large ? itm_shells_big : itm_shells);
	else if (self.spawnflags & 2)
		Lay_Out(large ? itm_rockets_big : itm_rockets);
	else if (self.spawnflags & 4)
		Lay_Out(large ? old_nails_big : old_nails);
	else
		Ent_Remove(self);
};

void() item_health =
{
	Lay_Out((self.spawnflags & 2) ? itm_health_super
		: (self.spawnflags & 1) ? itm_health_small : itm_health);
};
void() item_armor1 = { Lay_Out(itm_armor_light); };
void() item_armor2 = { Lay_Out(itm_armor_mid); };
void() item_armorInv = { Lay_Out(itm_armor_heavy); };
void() item_key1 = { Lay_Out(itm_key1); };
void() item_key2 = { Lay_Out(itm_key2); };
void() item_artifact_super_damage = { Lay_Out(itm_fury); };
void() item_artifact_invulnerability = { Lay_Out(itm_guard); };
void() item_artifact_invisibility = { Lay_Out(itm_veil); };
void() item_artifact_envirosuit = { Lay_Out(itm_suit); };

void() weapon_supershotgun = { Lay_Out(wpn_twin); };
void() weapon_nailgun = { Lay_Out(wpn_stitcher); };
void() weapon_supernailgun = { Lay_Out(wpn_shredder); };
void() weapon_grenadelauncher = { Lay_Out(wpn_lobber); };
void() weapon_rocketlauncher = { Lay_Out(wpn_launcher); };
void() weapon_lightning = { Lay_Out(wpn_arc); };

__wrap float(entity who) Take_Trophy =
{
	Fx_Tell(who, "The rune is yours");
	return prior(who);
};

// The rune of an episode: spawnflags hold its bit.
void() item_sigil =
{
	float episode = self.spawnflags & 15;
	string look = episode == 8 ? "progs/end4.mdl" : episode == 4 ? "progs/end3.mdl"
		: episode == 2 ? "progs/end2.mdl" : "progs/end1.mdl";
	self.lv_trophy = episode ? episode : 1;
	Asset_Model(look);
	Lay_Out(itm_trophy);
	setmodel(self, look);
	setsize(self, itm_trophy.it_mins, itm_trophy.it_maxs);
};
