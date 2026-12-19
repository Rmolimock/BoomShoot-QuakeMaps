// lavaboss.qc: the thing in the lava. Nothing to see until a signal calls it; only the
// electrodes of its map can hurt it (hazards.qc).
entity def_lavaboss;
enum { LB_RISE = 0, LB_WALK = 17, LB_DEATH = 48, LB_THROW = 57, LB_SHOCKA = 80,
	LB_SHOCKB = 90, LB_SHOCKC = 96 };
float(float i) Lavaboss_ShockFrame = { return LB_SHOCKB + (i < 6 ? i : i - 6); };

void() Lavaboss_Splash =
{
	Asset_Play(self, CH_BODY, "boss1/out1.wav", ATT_NORMAL);
	Fx_Temp(TE_LAVA, self.origin);
};
void() Lavaboss_Roar = { Asset_Play(self, CH_VOICE, "boss1/sight1.wav", ATT_NORMAL); };
void() Lavaboss_Cry = { Asset_Play(self, CH_VOICE, "boss1/death.wav", ATT_NORMAL); };

// Called by a signal: first it comes up out of the lava. From
// now on the electrodes find it.
entity an_lavaboss_rise;
entity lavaboss_up; float lavaboss_up_id;
float() Lavaboss_Wake =
{
	lavaboss_up = self;
	lavaboss_up_id = self.ent_id;
	// anything that plays to its end and goes on to the hunt
	self.cr_mood = MOOD_FLINCH;
	Anim_Play(self, an_lavaboss_rise);
	return TRUE;
};

void(entity source, entity who) Lavaboss_Shock =
{
	if (lavaboss_up && lavaboss_up.ent_id == lavaboss_up_id)
		Damage_Deal(lavaboss_up, source, who, 1, DMG_SCRIPT | DMG_PIERCE | DMG_STILL,
			'0 0 0');
};

float(entity attacker, float amount, float kind) Lavaboss_Filter =
{
	return (kind & DMG_SCRIPT) ? amount : 0;
};

entity an_lavaboss_shock[2];
float(entity attacker, float amount, float kind) Lavaboss_Hurt =
{
	Creature_SetMood(MOOD_FLINCH);
	Anim_Play(self, an_lavaboss_shock[self.health > 1 ? 0 : 1]);
	Asset_Play(self, CH_VOICE, "boss1/pain.wav", ATT_NORMAL);
	return TRUE;
};

// One last shock, then it sinks. The kill counts, and the way
// out opens, when it is gone.
float(entity attacker, float kind) Lavaboss_Death =
{
	Asset_Play(self, CH_VOICE, "boss1/pain.wav", ATT_NORMAL);
	Ref_Set(self, sig_by, sig_by_id, attacker);
	self.enemy = world;
	Creature_SetMood(MOOD_DEAD);
	return TRUE;
};

void() Lavaboss_Gone =
{
	Lavaboss_Splash();
	if (self.cr_flags & CR_COUNTED)
		Level_CountKill();
	Signal_Fire(self, Ref_Get(self, sig_by, sig_by_id));
};

void(entity d) Lavaboss_Ready =
{
	Asset_Sound("boss1/out1.wav"); Asset_Sound("boss1/sight1.wav");
	Asset_Sound("boss1/pain.wav"); Asset_Sound("boss1/death.wav");
};

void() Make_Lavaboss =
{
	if (def_lavaboss)
		return;
	entity d = def_lavaboss =
		Beast_New("lavaboss", "progs/boss.mdl", "", level_skill ? 3 : 1, 0, TRIBE_NONE);
	d.cd_mins = '-128 -128 -24'; d.cd_maxs = '128 128 256'; d.cd_eye = 200;
	d.cd_loco = world;
	d.cd_flags = CD_BOSS | CD_NO_CORPSE; d.cd_push = -1; d.cd_flinch = 0;
	d.cd_sight = 8000; d.cd_fov = -1;
	d.cd_an_stand = Anim_New(LB_WALK, 31, 10, 0, AN_LOOP);
	d.cd_an_run = d.cd_an_walk = d.cd_an_stand;
	an_lavaboss_rise = Anim_New(LB_RISE, 17, 10, 0, 0);
	Anim_On(an_lavaboss_rise, LB_RISE + 1, LB_RISE + 1, Lavaboss_Roar);
	d.cd_an_flinch = an_lavaboss_shock[0] = Anim_New(LB_SHOCKA, 10, 10, 0, 0);
	an_lavaboss_shock[1] = Anim_New(LB_SHOCKB, 10, 10, 0, 0);
	an_lavaboss_shock[1].an_frame_fn = Lavaboss_ShockFrame;
	entity a = d.cd_an_die = Anim_New(LB_SHOCKC, 10, 10, 0, 0); a.an_clear = 99;
	a = a.an_next = Anim_New(LB_DEATH, 9, 10, 0, 0); a.an_clear = 99;
	Anim_On(a, LB_DEATH, LB_DEATH, Lavaboss_Cry);
	d.cd_on_wake = Lavaboss_Wake; d.cd_on_appear = Lavaboss_Splash;
	d.cd_on_ready = Lavaboss_Ready;
	d.cd_on_filter = Lavaboss_Filter; d.cd_on_hurt = Lavaboss_Hurt;
	d.cd_on_death = Lavaboss_Death; d.cd_on_gone = Lavaboss_Gone;

	entity s = Def_New("lavaball");
	s.sh_model = "progs/lavaball.mdl"; s.sh_speed = 300; s.sh_spin = '200 100 300';
	s.sh_damage = 100; s.sh_damage_rand = 20; s.sh_blast = 120; s.sh_radius = 160;
	s.sh_impact = TE_EXPLOSION; s.sh_snd_hit = "weapons/r_exp3.wav"; s.sh_life = 10;
	a = Anim_New(LB_THROW, 23, 10, 0, 0);
	Anim_On(a, LB_THROW + 8, LB_THROW + 8, Attack_Do);
	Anim_On(a, LB_THROW + 19, LB_THROW + 19, Attack_Do);
	entity at = Attack_Add(d, Attack_Shot, a, 0, 8000, 1);
	at.at_shot = s; at.at_sound = "boss1/throw.wav";
	at.at_muzzle = '100 100 200';                           // one hand, then the other
	// the ball is slow. Enough for whoever runs straight on,
	// good for whoever turns round
	at.at_lead = level_skill >= 2 ? 0.72 : 0;
	at.at_flags = AT_BLIND | AT_QUICK | AT_REPEAT | AT_HANDS;
};

void() monster_boss =
{
	Make_Lavaboss();
	self.cr_flags |= CR_ASLEEP;
	Creature_Place(def_lavaboss);
};
