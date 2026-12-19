// spawn.qc: a lump that hops about faster than anything else, and bursts when it dies.
entity def_spawn;
enum { SP_WALK = 0, SP_RUN = 25, SP_HOP = 50, SP_FLY = 56, SP_BURST = 60 };
float(float i) Spawn_Step = { return i < 10 ? 0 : 2; };

void() Spawn_Burst =
{
	Asset_Play(self, CH_VOICE, "blob/death1.wav", ATT_NORMAL);
	Fx_Temp(TE_TAR, self.origin);
	Blast_At(self, self, self.origin, 120, 160, self, DMG_BLAST);
};

void(entity d) Spawn_Ready = { Asset_Sound("blob/death1.wav"); };

void() Make_Spawn =
{
	if (def_spawn)
		return;
	entity d = def_spawn =
		Beast_New("spawn", "progs/tarbaby.mdl", "", 80, 0, TRIBE_SPAWN);
	d.cd_flinch = 0;
	d.cd_flags |= CD_NO_CORPSE;
	d.cd_an_stand = Anim_New(SP_WALK, 1, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(SP_WALK, 25, AN_LOOP, Spawn_Step);
	d.cd_an_run = Beast_Anim(SP_RUN, 25, AN_LOOP, Spawn_Step);
	d.cd_an_die = Anim_New(SP_BURST, 1, 10, 0, 0); d.cd_an_die.an_clear = 2;
	d.cd_on_gone = Spawn_Burst; d.cd_on_ready = Spawn_Ready;
	d.cd_snd_see = "blob/sight1.wav";

	entity a = Anim_New(SP_HOP, 6, 10, 0, 0);
	a.an_next = Anim_New(SP_FLY, 4, 10, 0, AN_LOOP);
	Anim_On(a, SP_HOP + 4, SP_HOP + 4, Attack_Do);
	entity at = Attack_Add(d, Attack_Leap, a, 0, 1000, 1);
	at.at_speed = 600; at.at_lift = 200;
	at.at_damage = 10; at.at_damage_rand = 10;
	at.at_flags = AT_BOUNCE | AT_REPEAT;
	at.at_snd_hit = "blob/hit1.wav"; at.at_snd_land = "blob/land1.wav";
};
void() monster_tarbaby = { Make_Spawn(); Beast_Place(def_spawn, 1); };
