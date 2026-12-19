// zombie.qc: walks slowly and throws bits of itself. Only a blow that takes all its
// health at once ends it; anything less staggers it or puts it on the floor for a
// while, and it is as good as new afterwards.
entity def_zombie;
enum { ZO_STAND = 0, ZO_WALK = 15, ZO_RUN = 34, ZO_THROWA = 52, ZO_THROWB = 65,
	ZO_THROWC = 79, ZO_PAINA = 91, ZO_PAINB = 103, ZO_PAINC = 131, ZO_PAIND = 149,
	ZO_FALL = 162, ZO_HANG = 192 };
float zo_walk[19] = { 0, 2, 3, 2, 1, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0, 0, 0, 0 };
float zo_run[18] = { 1, 1, 0, 1, 2, 3, 4, 4, 2, 0, 0, 0, 2, 4, 6, 7, 3, 8 };
float zo_paina[12] = { 0, -3, -1, -1, -3, -1, 0, 0, 0, 0, 0, 0 };
float zo_painb[28] = { 0, -2, -8, -6, -2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 1, 0, 0, 0 };
float zo_painc[18] = { 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0 };
float zo_fall[11] = { -1, -8, -5, -3, -1, -2, -1, -1, -2, 0, 0 };
float zo_rise[19] = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 3, 1, 1, 0, 0 };
float(float i) Zombie_WalkStep = { return zo_walk[i]; };
float(float i) Zombie_RunStep = { return zo_run[i]; };
float(float i) Zombie_PainAStep = { return zo_paina[i]; };
float(float i) Zombie_PainBStep = { return zo_painb[i]; };
float(float i) Zombie_PainCStep = { return zo_painc[i]; };
float(float i) Zombie_PainDStep = { return i == 8 ? -1 : 0; };
float(float i) Zombie_FallStep = { return zo_fall[i]; };
float(float i) Zombie_RiseStep = { return zo_rise[i]; };
// the last picture is held
float(float i) Zombie_LongFrame = { return ZO_THROWB + (i < 13 ? i : 12); };
const float ZO_TOPPLE = 25;                     // so much shock takes its legs away,
const float ZO_CALM = 5;                        // and so much wears off in a second
.float zo_shock; .float zo_shock_at;            // what was left of it, and when

void() Zombie_Thud = { Asset_Play(self, CH_BODY, "zombie/z_fall.wav", ATT_NORMAL); };
void() Zombie_Stir = { Asset_Play(self, CH_VOICE, "zombie/z_idle.wav", ATT_IDLE); };

// Every blow that does not end it is healed at once; what stays is the shock. Blows
// that come quickly add up until it falls. A smaller shock leaves the rest to the usual
// flinch, and while it staggers it feels nothing new.
float(entity attacker, float amount, float kind) Zombie_Hurt =
{
	self.health = self.max_health;
	if (self.cr_mood == MOOD_FLINCH && amount < ZO_TOPPLE)
		return TRUE;
	float left = self.zo_shock - (time - self.zo_shock_at) * ZO_CALM;
	self.zo_shock = left > 0 ? left + amount : amount;
	self.zo_shock_at = time;
	if (self.zo_shock < ZO_TOPPLE)
		return FALSE;
	Creature_Resent(attacker);                          // it will remember who it was
	if (!self.ent_id || self.deadflag)
		return TRUE;
	self.zo_shock = 0;
	Asset_Play(self, CH_VOICE, "zombie/z_pain.wav", ATT_NORMAL);
	Creature_Down();
	return TRUE;
};

void(entity d) Zombie_Ready =
{
	Asset_Sound("zombie/z_fall.wav"); Asset_Sound("zombie/z_idle.wav");
	Asset_Sound("zombie/z_pain.wav"); Asset_Sound("zombie/z_shot1.wav");
};

void() Zombie_Toss =
{
	if (self.anim.an_frame_fn && self.anim_at == 13)
		return;                                             // the held picture
	Asset_Play(self, CH_WEAPON, "zombie/z_shot1.wav", ATT_NORMAL);
	Attack_Shot();
};

void() Make_Zombie =
{
	if (def_zombie)
		return;
	entity d = def_zombie =
		Beast_New("zombie", "progs/zombie.mdl", "progs/h_zombie.mdl", 60, -1,
		TRIBE_ZOMBIE);
	d.cd_snd_gib = "zombie/z_gib.wav";
	d.cd_an_stand = Anim_New(ZO_STAND, 15, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(ZO_WALK, 19, AN_LOOP, Zombie_WalkStep);
	d.cd_an_run = Beast_Anim(ZO_RUN, 18, AN_LOOP, Zombie_RunStep);
	entity a = Beast_Variant(world, Beast_Anim(ZO_PAINA, 12, 0, Zombie_PainAStep), 1, 0,
		"zombie/z_pain.wav");
	entity b = Beast_Anim(ZO_PAINB, 28, 0, Zombie_PainBStep);
	Anim_On(b, ZO_PAINB + 8, ZO_PAINB + 8, Zombie_Thud);
	Beast_Variant(a, b, 1, 0, "zombie/z_pain1.wav");
	Beast_Variant(a, Beast_Anim(ZO_PAINC, 18, 0, Zombie_PainCStep), 1, 0,
		"zombie/z_pain1.wav");
	Beast_Variant(a, Beast_Anim(ZO_PAIND, 13, 0, Zombie_PainDStep), 1, 0,
		"zombie/z_pain.wav");
	d.cd_an_flinch = a;
	a = d.cd_an_down = Beast_Anim(ZO_FALL, 11, 0, Zombie_FallStep); a.an_clear = 10;
	Anim_On(a, ZO_FALL + 9, ZO_FALL + 9, Zombie_Thud);
	a = d.cd_an_rise = Beast_Anim(ZO_FALL + 11, 19, 0, Zombie_RiseStep);
	Anim_On(a, ZO_FALL + 11, ZO_FALL + 11, Zombie_Stir);
	d.cd_down_time = 5; d.cd_flinch = 26;
	d.cd_on_hurt = Zombie_Hurt; d.cd_on_ready = Zombie_Ready;
	d.cd_snd_see = "zombie/z_idle.wav"; d.cd_snd_idle = "zombie/z_idle.wav";

	entity s = Def_New("zombie_flesh");
	s.sh_model = "progs/zom_gib.mdl"; s.sh_path = SHOT_BOUNCE;
	s.sh_speed = 600; s.sh_rise = 200; s.sh_spin = '3000 1000 2000'; s.sh_life = 2.5;
	s.sh_damage = 10; s.sh_impact = -1;
	s.sh_snd_hit = "zombie/z_hit.wav"; s.sh_snd_bounce = "zombie/z_miss.wav";
	a = Anim_New(ZO_THROWA, 13, 10, 0, 0);
	Anim_On(a, ZO_THROWA + 12, ZO_THROWA + 12, Attack_Do);
	b = a.an_alt = Anim_New(ZO_THROWB, 14, 10, 0, 0); b.an_frame_fn = Zombie_LongFrame;
	Anim_On(b, ZO_THROWB + 12, ZO_THROWB + 12, Attack_Do);
	b = b.an_alt = Anim_New(ZO_THROWC, 12, 10, 0, 0);
	Anim_On(b, ZO_THROWC + 11, ZO_THROWC + 11, Attack_Do);
	entity at = Attack_Add(d, Zombie_Toss, a, 0, 500, 0.35);
	at.at_shot = s; at.at_flags = AT_LEVEL; at.at_muzzle = '0 14 8';
	at = Attack_Add(d, Zombie_Toss, a, 500, 1000, 0.11);
	at.at_shot = s; at.at_flags = AT_LEVEL; at.at_muzzle = '0 14 8';
};

// ---- the one on the wall: scenery that writhes for ever ----
void() Hanging_Writhe =
{
	self.frame = self.frame >= ZO_HANG + 5 ? ZO_HANG : self.frame + 1;
	if (random() < 0.015)
		Asset_Play(self, CH_VOICE, "zombie/idle_w2.wav", ATT_STATIC);
	self.nextthink = time + 0.1 + random() * 0.08;
};

void() Hanging_Place =
{
	Ent_Register(self);
	Asset_Model("progs/zombie.mdl"); Asset_Sound("zombie/idle_w2.wav");
	Asset_SetModel(self, "progs/zombie.mdl");
	setsize(self, '-16 -16 -24', '16 16 40');
	setorigin(self, self.origin);
	self.solid = SOLID_CREATURE;
	self.frame = ZO_HANG + Random_Below(6);
	Ent_ThinkIn(self, 0.2 + random() * 0.2, Hanging_Writhe);
};

void() monster_zombie =
{
	if (self.spawnflags & 1)
	{
		Hanging_Place();
		return;
	}
	Make_Zombie();
	Beast_Place(def_zombie, 2);
};
