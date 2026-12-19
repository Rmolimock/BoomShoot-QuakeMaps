// knight.qc: walks; nothing but a sword, used standing or on the run.
entity def_knight;
enum { KN_STAND = 0, KN_RUN = 9, KN_RUNCUT = 17, KN_PAIN = 28, KN_PAINB = 31,
	KN_CUT = 42, KN_WALK = 53, KN_DEATH = 76, KN_DEATHB = 86 };
float kn_run[8] = { 16, 20, 13, 7, 16, 20, 14, 6 };
float kn_walk[14] = { 3, 2, 3, 4, 3, 3, 3, 4, 3, 3, 2, 3, 4, 3 };
float kn_cut[10] = { 0, 0, 4, 0, 3, 4, 1, 3, 1, 5 };
float kn_painb[11] = { 0, 3, 0, 0, 2, 4, 2, 5, 5, 0, 0 };
float(float i) Knight_RunStep = { return kn_run[i]; };
float(float i) Knight_WalkStep = { return kn_walk[i]; };
float(float i) Knight_CutStep = { return kn_cut[i]; };
float(float i) Knight_CutFrame = { return KN_CUT + (i ? i + 1 : 0); };
float(float i) Knight_RunCutStep = { return i == 10 ? 10 : 20; };
float(float i) Knight_PainStep = { return kn_painb[i]; };

// The same cut with either of two noises.
entity(float first, float count, float(float i) steps, float(float i) frames,
	float from, float to) Knight_Cut =
{
	entity list = world;
	for (float n = 0; n < 2; n += 1)
	{
		entity a = Beast_Anim(first, count, 0, steps);
		a.an_frame_fn = frames;
		Anim_On(a, from, to, Attack_Do);
		list = Beast_Variant(list, a, 1, 0,
			n ? "knight/sword2.wav" : "knight/sword1.wav");
	}
	return list;
};

void() Make_Knight =
{
	if (def_knight)
		return;
	entity d = def_knight =
		Beast_New("knight", "progs/knight.mdl", "progs/h_knight.mdl", 75, 41,
		TRIBE_KNIGHT);
	d.cd_flinch_gap = 1;
	d.cd_an_stand = Anim_New(KN_STAND, 9, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(KN_WALK, 14, AN_LOOP, Knight_WalkStep);
	d.cd_an_run = Beast_Anim(KN_RUN, 8, AN_LOOP, Knight_RunStep);
	d.cd_an_flinch = Beast_Variant(world, Anim_New(KN_PAIN, 3, 10, 0, 0), 85, 0, "");
	Beast_Variant(d.cd_an_flinch, Beast_Anim(KN_PAINB, 11, 0, Knight_PainStep), 15, 0,
		"");
	entity a = d.cd_an_die = Anim_New(KN_DEATH, 10, 10, 0, 0); a.an_clear = 3;
	a = a.an_alt = Anim_New(KN_DEATHB, 11, 10, 0, 0); a.an_clear = 3;
	d.cd_snd_see = "knight/ksight.wav"; d.cd_snd_idle = "knight/idle.wav";
	d.cd_snd_hurt = "knight/khurt.wav"; d.cd_snd_die = "knight/kdeath.wav";

	entity at = Attack_Add(d, Attack_Swing,
		Knight_Cut(KN_CUT, 10, Knight_CutStep, Knight_CutFrame, KN_CUT + 6, KN_CUT + 8),
		0, 70, 1);
	at.at_count = 3; at.at_damage_rand = 3; at.at_reach = 60; at.at_flags |= AT_CHAIN;
	at = Attack_Add(d, Attack_Swing,
		Knight_Cut(KN_RUNCUT, 11, Knight_RunCutStep, __NULL__, KN_RUNCUT + 4,
		KN_RUNCUT + 8), 70, 120, 1);
	at.at_count = 3; at.at_damage_rand = 3; at.at_reach = 60; at.at_flags |= AT_CHAIN;
};
void() monster_knight = { Make_Knight(); Beast_Place(def_knight, 1); };
