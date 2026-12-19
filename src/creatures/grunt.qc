// grunt.qc: walks; a shotgun that a runner outpaces.
entity def_grunt;
enum { GR_STAND = 0, GR_DEATH = 8, GR_DEATHC = 18, GR_PAIN = 40, GR_PAINB = 46,
	GR_PAINC = 60, GR_RUN = 73, GR_SHOOT = 81, GR_WALK = 90 };
float gr_walk[24] = { 1, 1, 1, 1, 2, 3, 4, 4, 2, 2, 2, 1, 0, 1, 1, 1, 3, 3, 3, 3, 2, 1,
	1, 1 };
float gr_run[8] = { 11, 15, 10, 10, 8, 15, 10, 8 };
float gr_deathc[11] = { 0, -5, -4, -13, -3, -4, 0, 0, 0, 0, 0 };
float(float i) Grunt_WalkStep = { return gr_walk[i]; };
float(float i) Grunt_RunStep = { return gr_run[i]; };
float(float i) Grunt_FallStep = { return gr_deathc[i]; };

entity(entity d, entity a, float low, float high, float chance) Grunt_Gun =
{
	entity at = Attack_Add(d, Attack_Bullets, a, low, high, chance);
	at.at_count = 4; at.at_damage = 4; at.at_side = 0.025; at.at_up = 0.12;
	at.at_lead = -0.2;
	at.at_muzzle = '10 0 16'; at.at_sound = "soldier/sattck1.wav"; at.at_reach = 2048;
	at.at_flags = AT_FLASH | AT_REPEAT_HARD; at.at_again = 0.7;
	// skill 3: again, 0.7 after the last
	at.at_anim_again = Anim_New(GR_SHOOT + 2, 7, 10, 0, 0);
	Anim_On(at.at_anim_again, GR_SHOOT + 4, GR_SHOOT + 4, Attack_Do);
	at.at_rest = 0.1; at.at_rest_rand = 1;
	return at;
};

void() Make_Grunt =
{
	if (def_grunt)
		return;
	entity d = def_grunt =
		Beast_New("grunt", "progs/soldier.mdl", "progs/h_guard.mdl", 30, 36,
		TRIBE_NONE);
	d.cd_an_stand = Anim_New(GR_STAND, 8, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(GR_WALK, 24, AN_LOOP, Grunt_WalkStep);
	d.cd_an_run = Beast_Anim(GR_RUN, 8, AN_LOOP, Grunt_RunStep);
	entity a = Beast_Variant(world, Anim_New(GR_PAIN, 6, 10, 0, 0), 19, 0.6,
		"soldier/pain1.wav");
	Beast_Variant(a, Anim_New(GR_PAINB, 14, 10, 0, 0), 43, 1.1, "soldier/pain2.wav");
	Beast_Variant(a, Anim_New(GR_PAINC, 13, 10, 0, 0), 38, 1.1, "soldier/pain2.wav");
	d.cd_an_flinch = a;
	a = d.cd_an_die = Anim_New(GR_DEATH, 10, 10, 0, 0); a.an_clear = 3;
	a = a.an_alt = Beast_Anim(GR_DEATHC, 11, 0, Grunt_FallStep); a.an_clear = 3;
	d.cd_snd_see = "soldier/sight1.wav"; d.cd_snd_idle = "soldier/idle.wav";
	d.cd_snd_die = "soldier/death1.wav";
	d.cd_drop = itm_pack; d.cd_drop_shells = 5;

	a = Anim_New(GR_SHOOT, 9, 10, 0, 0);
	Anim_On(a, GR_SHOOT + 4, GR_SHOOT + 4, Attack_Do);
	Grunt_Gun(d, a, 0, 500, 0.2);
	Grunt_Gun(d, a, 500, 1000, 0.05);
};
void() monster_army = { Make_Grunt(); Beast_Place(def_grunt, 1); };
