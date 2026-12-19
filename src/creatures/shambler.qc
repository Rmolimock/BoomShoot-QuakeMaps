// shambler.qc: walks; three ways with its claws, and lightning.
entity def_shambler;
enum { SH_STAND = 0, SH_WALK = 17, SH_RUN = 29, SH_SMASH = 35, SH_RIGHT = 47,
	SH_LEFT = 56, SH_MAGIC = 65, SH_PAIN = 77, SH_DEATH = 83 };
float sh_walk[12] = { 10, 9, 9, 5, 6, 12, 8, 3, 13, 9, 7, 7 };
float sh_run[6] = { 20, 24, 20, 20, 24, 20 };
float sh_smash[12] = { 2, 6, 6, 5, 4, 1, 0, 0, 0, 0, 5, 4 };
float sh_right[9] = { 1, 8, 14, 7, 3, 6, 6, 3, 11 };
float sh_left[9] = { 5, 3, 7, 3, 7, 9, 5, 4, 8 };
// the third picture is held
float sh_magic[12] = { 0, 1, 2, 2, 2, 3, 4, 5, 8, 9, 10, 11 };
float(float i) Shambler_WalkStep = { return sh_walk[i]; };
float(float i) Shambler_RunStep = { return sh_run[i]; };
float(float i) Shambler_SmashStep = { return sh_smash[i]; };
float(float i) Shambler_RightStep = { return sh_right[i]; };
float(float i) Shambler_LeftStep = { return sh_left[i]; };
float(float i) Shambler_MagicFrame = { return SH_MAGIC + sh_magic[i]; };

// the light between its hands, gone with the first bolt or with its maker
void() Light_Grow =
{
	entity maker = Ref_Get(self, shooter, shooter_id);
	if (self.frame == 2 || maker.cr_mood != MOOD_ATTACK)
	{
		Ent_Remove(self);
		return;
	}
	self.frame += 1;
	self.nextthink = time + 0.1;
};

void() Shambler_Glow =
{
	self.effects |= GLOW_FLASH;
	if (self.anim_at != 2)
		return;
	entity e = Ent_New();
	e.classname = "shambler_light";
	Ref_Set(e, shooter, shooter_id, self);
	Asset_SetModel(e, "progs/s_light.mdl");
	setorigin(e, self.origin);
	e.angles = self.angles;
	Ent_ThinkIn(e, 0.3, Light_Grow);
};

void() Shambler_Bolt =
{
	if (self.frame == SH_MAGIC + 5)
		Asset_Play(self, CH_WEAPON, "shambler/sboom.wav", ATT_NORMAL);
	// a fourth one on the highest skill
	if (self.frame != SH_MAGIC + 10 || level_skill >= 3)
		Attack_Beam();
};

void(entity d) Shambler_Ready =
{
	Asset_Model("progs/s_light.mdl"); Asset_Model("progs/bolt.mdl");
	Asset_Sound("shambler/sboom.wav");
};

void() Shambler_Cut =
{
	if (self.frame == SH_SMASH + 9)
	{
		Beast_Spray(0);
		Beast_Spray(0);
	}
	else
		Beast_Spray(self.frame == SH_LEFT + 6 ? 250 : -250);
};

entity(entity d, entity a, float strike, string snd, float chance, float rolls,
	float damage, float extra) Shambler_Claw =
{
	Anim_On(a, strike, strike, Attack_Do);
	entity at = Attack_Add(d, Attack_Swing, a, 0, 100, chance);
	at.at_count = rolls; at.at_damage = damage; at.at_damage_rand = extra;
	at.at_snd_start = snd; at.at_snd_hit = "shambler/smack.wav";
	at.at_on_hit = Shambler_Cut;
	return at;
};

void() Make_Shambler =
{
	if (def_shambler)
		return;
	entity d = def_shambler =
		Beast_New("shambler", "progs/shambler.mdl", "progs/h_shams.mdl", 600, 61,
		TRIBE_SHAMBLER);
	Beast_Large(d);
	d.cd_flinch = 400; d.cd_flinch_gap = 2;
	d.cd_an_stand = Anim_New(SH_STAND, 17, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(SH_WALK, 12, AN_LOOP, Shambler_WalkStep);
	d.cd_an_run = Beast_Anim(SH_RUN, 6, AN_LOOP, Shambler_RunStep);
	d.cd_an_flinch = Anim_New(SH_PAIN, 6, 10, 0, 0);
	d.cd_an_die = Anim_New(SH_DEATH, 11, 10, 0, 0); d.cd_an_die.an_clear = 3;
	d.cd_on_ready = Shambler_Ready;
	d.cd_snd_see = "shambler/ssight.wav"; d.cd_snd_idle = "shambler/sidle.wav";
	d.cd_snd_hurt = "shambler/shurt2.wav"; d.cd_snd_die = "shambler/sdeath.wav";

	Shambler_Claw(d, Beast_Anim(SH_SMASH, 12, 0, Shambler_SmashStep), SH_SMASH + 9,
		"shambler/melee1.wav", 0.22, 3, 0, 40);
	Shambler_Claw(d, Beast_Anim(SH_RIGHT, 9, 0, Shambler_RightStep), SH_RIGHT + 6,
		"shambler/melee1.wav", 0.42, 3, 0, 20);
	Shambler_Claw(d, Beast_Anim(SH_LEFT, 9, 0, Shambler_LeftStep), SH_LEFT + 6,
		"shambler/melee2.wav", 1, 3, 0, 20);

	entity a = Anim_New(SH_MAGIC, 12, 10, 0, 0); a.an_frame_fn = Shambler_MagicFrame;
	Anim_On(a, SH_MAGIC + 2, SH_MAGIC + 2, Shambler_Glow);
	Anim_On(a, SH_MAGIC + 5, SH_MAGIC + 5, Attack_Do);
	Anim_On(a, SH_MAGIC + 8, SH_MAGIC + 10, Attack_Do);
	entity at = Attack_Add(d, Shambler_Bolt, a, 100, 600, 0.6);
	at.at_damage = 10; at.at_beam = TE_BEAM1; at.at_muzzle = '0 0 40';
	at.at_reach = 600;
	at.at_snd_start = "shambler/sattck1.wav";
	at.at_flags = AT_FLASH;
	at.at_rest = 0.6; at.at_rest_rand = 2.4;
};
void() monster_shambler = { Make_Shambler(); Beast_Place(def_shambler, 1); };
