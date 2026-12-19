// dog.qc: walks, fast; bites and leaps.
entity def_dog;
enum { DG_BITE = 0, DG_DEATH = 8, DG_DEATHB = 17, DG_PAIN = 26, DG_PAINB = 32,
	DG_RUN = 48, DG_LEAP = 60, DG_STAND = 69, DG_WALK = 78 };
float dg_run[12] = { 16, 32, 32, 20, 64, 32, 16, 32, 32, 20, 64, 32 };
float dg_bite[8] = { 0, 0, 0, 0, 0, 10, 0, 0 };
float dg_painb[16] = { 0, 0, -4, -12, -12, -2, 0, -4, 0, -10, 0, 0, 0, 0, 0, 0 };
float(float i) Dog_RunStep = { return dg_run[i]; };
float(float i) Dog_BiteStep = { return dg_bite[i]; };
float(float i) Dog_PainStep = { return dg_painb[i]; };

void() Make_Dog =
{
	if (def_dog)
		return;
	entity d = def_dog =
		Beast_New("dog", "progs/dog.mdl", "progs/h_dog.mdl", 25, 36, TRIBE_DOG);
	d.cd_mins = '-32 -32 -24'; d.cd_maxs = '32 32 40';
	d.cd_an_stand = Anim_New(DG_STAND, 9, 10, 0, AN_LOOP);
	d.cd_an_walk = Anim_New(DG_WALK, 8, 10, 8, AN_LOOP);
	d.cd_an_run = Beast_Anim(DG_RUN, 12, AN_LOOP, Dog_RunStep);
	d.cd_an_flinch = Anim_New(DG_PAIN, 6, 10, 0, 0);
	d.cd_an_flinch.an_alt = Beast_Anim(DG_PAINB, 16, 0, Dog_PainStep);
	d.cd_an_die = Anim_New(DG_DEATH, 9, 10, 0, 0);
	d.cd_an_die.an_alt = Anim_New(DG_DEATHB, 9, 10, 0, 0);
	d.cd_snd_see = "dog/dsight.wav"; d.cd_snd_idle = "dog/idle.wav";
	d.cd_snd_hurt = "dog/dpain1.wav"; d.cd_snd_die = "dog/ddeath.wav";

	entity a = Anim_New(DG_LEAP, 5, 10, 0, AN_HOLD);
	Anim_On(a, DG_LEAP + 1, DG_LEAP + 1, Attack_Do);
	entity at = Attack_Add(d, Attack_Leap, a, 80, 150, 0.5);
	at.at_speed = 300; at.at_lift = 200; at.at_height = 40;
	at.at_damage = 10; at.at_damage_rand = 10;

	a = Beast_Anim(DG_BITE, 8, 0, Dog_BiteStep);
	Anim_On(a, DG_BITE + 3, DG_BITE + 3, Attack_Do);
	at = Attack_Add(d, Attack_Swing, a, 0, 100, 1);
	at.at_count = 3; at.at_damage_rand = 8; at.at_sound = "dog/dattack1.wav";
};
void() monster_dog = { Make_Dog(); Beast_Place(def_dog, 1); };
