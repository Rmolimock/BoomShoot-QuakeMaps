// fish.qc: swims; three bites in a row.
entity def_fish;
enum { FS_BITE = 0, FS_DEATH = 18, FS_SWIM = 39, FS_PAIN = 57 };
float fs_bite[18] = { 10, 10, 0, 10, 10, 10, 10, 10, 0, 0, 0, 10, 0, 0, 0, 10, 10, 0 };
float(float i) Fish_BiteStep = { return fs_bite[i]; };
float(float i) Fish_FastFrame = { return FS_SWIM + i * 2; };

void() Make_Fish =
{
	if (def_fish)
		return;
	entity d = def_fish = Beast_New("fish", "progs/fish.mdl", "", 25, 0, TRIBE_FISH);
	d.cd_maxs = '16 16 24'; d.cd_eye = 10;
	d.cd_loco = loco_swim;
	d.cd_an_stand = Anim_New(FS_SWIM, 18, 10, 0, AN_LOOP);
	d.cd_an_walk = Anim_New(FS_SWIM, 18, 10, 8, AN_LOOP);
	d.cd_an_run = Anim_New(FS_SWIM, 9, 10, 12, AN_LOOP);
	d.cd_an_run.an_frame_fn = Fish_FastFrame;
	d.cd_an_flinch = Anim_New(FS_PAIN, 9, 10, 0, 0);
	d.cd_an_die = Anim_New(FS_DEATH, 21, 10, 0, 0); d.cd_an_die.an_clear = 21;
	d.cd_snd_idle = "fish/idle.wav"; d.cd_snd_die = "fish/death.wav";

	entity a = Beast_Anim(FS_BITE, 18, 0, Fish_BiteStep);
	Anim_On(a, FS_BITE + 2, FS_BITE + 2, Attack_Do);
	Anim_On(a, FS_BITE + 8, FS_BITE + 8, Attack_Do);
	Anim_On(a, FS_BITE + 14, FS_BITE + 14, Attack_Do);
	entity at = Attack_Add(d, Attack_Swing, a, 0, 100, 1);
	at.at_reach = 60; at.at_count = 2; at.at_damage_rand = 3;
	at.at_sound = "fish/bite.wav";
};
void() monster_fish = { Make_Fish(); Beast_Place(def_fish, 1); };
