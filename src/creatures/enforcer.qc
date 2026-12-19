// enforcer.qc: walks; two slow bolts to an attack.
entity def_enforcer;
enum { EF_STAND = 0, EF_WALK = 7, EF_RUN = 23, EF_SHOOT = 31, EF_DEATH = 41,
	EF_FDEATH = 55, EF_PAINA = 66, EF_PAINB = 70, EF_PAINC = 75, EF_PAIND = 83 };
float ef_walk[16] = { 2, 4, 4, 3, 1, 2, 2, 1, 2, 4, 4, 1, 2, 3, 4, 2 };
float ef_run[8] = { 18, 14, 7, 12, 14, 14, 7, 11 };
float ef_paind[19] = { 0, 0, 0, 2, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0 };
float ef_death[14] = { 0, 0, 0, 14, 2, 0, 0, 0, 3, 5, 5, 5, 0, 0 };
float(float i) Enforcer_WalkStep = { return ef_walk[i]; };
float(float i) Enforcer_RunStep = { return ef_run[i]; };
float(float i) Enforcer_PainStep = { return ef_paind[i]; };
float(float i) Enforcer_FallStep = { return ef_death[i]; };
// after the first shot back to taking aim
float(float i) Enforcer_ShootFrame = { return EF_SHOOT + (i < 8 ? i : i - 4); };

float() Enforcer_Wake =                                     // one of four calls
{
	switch (Random_Below(4))
	{
	case 0: Asset_Play(self, CH_VOICE, "enforcer/sight1.wav", ATT_NORMAL); break;
	case 1: Asset_Play(self, CH_VOICE, "enforcer/sight2.wav", ATT_NORMAL); break;
	case 2: Asset_Play(self, CH_VOICE, "enforcer/sight3.wav", ATT_NORMAL); break;
	default: Asset_Play(self, CH_VOICE, "enforcer/sight4.wav", ATT_NORMAL);
	}
	return FALSE;
};

void(entity d) Enforcer_Ready =
{
	Asset_Sound("enforcer/sight1.wav"); Asset_Sound("enforcer/sight2.wav");
	Asset_Sound("enforcer/sight3.wav"); Asset_Sound("enforcer/sight4.wav");
};

// with either cry
entity(entity list, float first, float count, float rest,
	float(float i) steps) Enforcer_Pain =
{
	list = Beast_Variant(list, Beast_Anim(first, count, 0, steps), 1, rest,
		"enforcer/pain1.wav");
	return Beast_Variant(list, Beast_Anim(first, count, 0, steps), 1, rest,
		"enforcer/pain2.wav");
};

// Its bolt is a thin one: the engine lets what moves as a
// missile also hit those it passes close by.
void() Enforcer_Shoot =
{
	entity at = self.cr_attack;
	vector from = Attack_Muzzle(at);
	entity s = Shot_Launch(at.at_shot, self, from,
		Shot_Aim(at.at_shot, self.origin + CENTER(self.enemy) - self.enemy.origin,
		self.enemy, 0));
	if (s)
		s.movetype = MOVE_FLY;
};

void() Make_Enforcer =
{
	if (def_enforcer)
		return;
	entity d = def_enforcer =
		Beast_New("enforcer", "progs/enforcer.mdl", "progs/h_mega.mdl", 80, 36,
		TRIBE_ENFORCER);
	d.cd_an_stand = Anim_New(EF_STAND, 7, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(EF_WALK, 16, AN_LOOP, Enforcer_WalkStep);
	d.cd_an_run = Beast_Anim(EF_RUN, 8, AN_LOOP, Enforcer_RunStep);
	entity a = Enforcer_Pain(world, EF_PAINA, 4, 1, __NULL__);
	Enforcer_Pain(a, EF_PAINB, 5, 1, __NULL__);
	Enforcer_Pain(a, EF_PAINC, 8, 1, __NULL__);
	Enforcer_Pain(a, EF_PAIND, 19, 2, Enforcer_PainStep);
	d.cd_an_flinch = a;
	a = d.cd_an_die = Beast_Anim(EF_DEATH, 14, 0, Enforcer_FallStep); a.an_clear = 3;
	a = a.an_alt = Anim_New(EF_FDEATH, 11, 10, 0, 0); a.an_clear = 3;
	d.cd_on_wake = Enforcer_Wake; d.cd_on_ready = Enforcer_Ready;
	d.cd_snd_idle = "enforcer/idle1.wav"; d.cd_snd_die = "enforcer/death1.wav";
	d.cd_drop = itm_pack; d.cd_drop_cells = 5;

	entity bolt = Def_New("laser");
	bolt.sh_model = "progs/laser.mdl"; bolt.sh_speed = 600; bolt.sh_damage = 15;
	bolt.sh_glow = GLOW_DIM; bolt.sh_impact = TE_GUNSHOT;
	bolt.sh_snd_hit = "enforcer/enfstop.wav"; bolt.sh_life = 5;
	a = Beast_Anim(EF_SHOOT, 14, 0, __NULL__); a.an_frame_fn = Enforcer_ShootFrame;
	Anim_On(a, EF_SHOOT + 5, EF_SHOOT + 5, Attack_Do);
	entity at = Attack_Add(d, Enforcer_Shoot, a, 0, 1000, 0.095);
	at.at_shot = bolt; at.at_muzzle = '30 9 15'; at.at_sound = "enforcer/enfire.wav";
	at.at_flags = AT_FLASH | AT_REPEAT_HARD; at.at_again = 0.7;
	// skill 3: more, 0.6 apart
	a = at.at_anim_again = Anim_New(EF_SHOOT + 4, 6, 10, 0, 0);
	Anim_On(a, EF_SHOOT + 5, EF_SHOOT + 5, Attack_Do);
};
void() monster_enforcer = { Make_Enforcer(); Beast_Place(def_enforcer, 1); };
