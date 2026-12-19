// fiend.qc: walks; claws close by, and the leap.
entity def_fiend;
enum { FI_STAND = 0, FI_WALK = 13, FI_RUN = 21, FI_LEAP = 27, FI_PAIN = 39,
	FI_DEATH = 45, FI_CLAW = 54 };
float fi_walk[8] = { 8, 6, 6, 7, 4, 6, 10, 10 };
float fi_run[6] = { 20, 15, 36, 20, 15, 36 };
float fi_claw[15] = { 4, 0, 0, 1, 2, 1, 6, 8, 4, 2, 12, 5, 8, 4, 4 };
float(float i) Fiend_WalkStep = { return fi_walk[i]; };
float(float i) Fiend_RunStep = { return fi_run[i]; };
float(float i) Fiend_ClawStep = { return fi_claw[i]; };

void(entity d, entity a, entity land, float low, float high, float chance) Fiend_Leap =
{
	entity at = Attack_Add(d, Attack_Leap, a, low, high, chance);
	at.at_speed = 600; at.at_lift = 250; at.at_height = 40; at.at_land = land;
	at.at_damage = 40; at.at_damage_rand = 10;
	at.at_snd_start = "demon/djump.wav";
};

void() Fiend_Cut = { Beast_Spray(self.frame == FI_CLAW + 4 ? 200 : -200); };

void() Make_Fiend =
{
	if (def_fiend)
		return;
	entity d = def_fiend =
		Beast_New("fiend", "progs/demon.mdl", "progs/h_demon.mdl", 300, 81,
		TRIBE_FIEND);
	Beast_Large(d);
	d.cd_flinch = 290; d.cd_flinch_gap = 1;
	d.cd_an_stand = Anim_New(FI_STAND, 13, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(FI_WALK, 8, AN_LOOP, Fiend_WalkStep);
	d.cd_an_run = Beast_Anim(FI_RUN, 6, AN_LOOP, Fiend_RunStep);
	d.cd_an_flinch = Anim_New(FI_PAIN, 6, 10, 0, 0);
	d.cd_an_die = Anim_New(FI_DEATH, 9, 10, 0, 0); d.cd_an_die.an_clear = 6;
	d.cd_snd_see = "demon/sight2.wav"; d.cd_snd_idle = "demon/idle1.wav";
	d.cd_snd_hurt = "demon/dpain1.wav"; d.cd_snd_die = "demon/ddeath.wav";

	entity a = Beast_Anim(FI_CLAW, 15, 0, Fiend_ClawStep);
	Anim_On(a, FI_CLAW + 4, FI_CLAW + 4, Attack_Do);
	Anim_On(a, FI_CLAW + 10, FI_CLAW + 10, Attack_Do);
	entity at = Attack_Add(d, Attack_Swing, a, 0, 100, 1);
	at.at_damage = 10; at.at_damage_rand = 5; at.at_snd_hit = "demon/dhit2.wav";
	at.at_on_hit = Fiend_Cut;

	a = Anim_New(FI_LEAP, 10, 10, 0, AN_HOLD);
	Anim_On(a, FI_LEAP + 3, FI_LEAP + 3, Attack_Do);
	entity land = Anim_New(FI_LEAP + 10, 2, 10, 0, 0);
	Fiend_Leap(d, a, land, 120, 200, 0.35);
	Fiend_Leap(d, a, land, 200, 300, 0.2);
	Fiend_Leap(d, a, land, 300, 1000, 0.12);
};
void() monster_demon1 = { Make_Fiend(); Beast_Place(def_fiend, 1); };
