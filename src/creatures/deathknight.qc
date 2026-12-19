// deathknight.qc: walks; three sword cuts in turn, a charge, and a fan of spikes.
entity def_deathknight;
enum { HK_STAND = 0, HK_WALK = 9, HK_RUN = 29, HK_PAIN = 37, HK_DEATH = 42,
	HK_DEATHB = 54, HK_CHARGE = 63, HK_SLICE = 112, HK_SMASH = 122, HK_WIDE = 133,
	HK_SPIKES = 155 };
float hk_walk[20] = { 2, 5, 5, 4, 4, 2, 2, 3, 3, 4, 3, 4, 6, 2, 2, 4, 3, 3, 3, 2 };
float hk_run[8] = { 20, 25, 18, 16, 14, 25, 21, 13 };
float hk_charge[16] = { 20, 25, 18, 16, 14, 20, 21, 13, 20, 20, 18, 16, 14, 25, 21,
	13 };
float hk_slice[10] = { 9, 6, 13, 4, 7, 15, 8, 2, 0, 3 };
float hk_smash[11] = { 1, 13, 9, 11, 10, 7, 12, 2, 3, 0, 0 };
float hk_wide[22] = { 2, 0, 0, 0, 0, 0, 1, 4, 5, 3, 2, 2, 0, 0, 0, 1, 1, 3, 4, 6, 7,
	3 };
float hk_death[12] = { 10, 8, 7, 0, 0, 0, 0, 10, 11, 0, 0, 0 };
float(float i) Deathknight_WalkStep = { return hk_walk[i]; };
float(float i) Deathknight_RunStep = { return hk_run[i]; };
float(float i) Deathknight_ChargeStep = { return hk_charge[i]; };
float(float i) Deathknight_SliceStep = { return hk_slice[i]; };
float(float i) Deathknight_SmashStep = { return hk_smash[i]; };
float(float i) Deathknight_WideStep = { return hk_wide[i]; };
float(float i) Deathknight_FallStep = { return hk_death[i]; };

// Three cuts, one after the other: each is an attack that is
// only considered when it is its turn.
.float hk_turn;
void(entity d, entity a, float() turn) Deathknight_Cut =
{
	entity at = Attack_Add(d, Attack_Swing, a, 0, 80, 1);
	at.at_test = turn;
	at.at_count = 3; at.at_damage_rand = 3; at.at_reach = 60;
	at.at_snd_start = "hknight/slash1.wav"; at.at_flags |= AT_CHAIN;
};
float(float n) Deathknight_Turn =
{
	if (self.hk_turn != n)
		return FALSE;
	self.hk_turn = n == 2 ? 0 : n + 1;
	return TRUE;
};
float() Deathknight_Turn0 = { return Deathknight_Turn(0); };
float() Deathknight_Turn1 = { return Deathknight_Turn(1); };
float() Deathknight_Turn2 = { return Deathknight_Turn(2); };

// Six spikes, one a picture, from right to left, some a little high and some low.
void() Deathknight_Spike =
{
	entity s = self.cr_attack.at_shot;
	float turn = (self.frame - HK_SPIKES - 5) * 6 - 12;
	vector way = Shot_Aim(s, self.origin + CENTER(self.enemy) - self.enemy.origin,
		self.enemy, 0);
	way.z += random() * 0.1 - 0.05;
	Shot_Launch(s, self, self.origin + '0 0 15',
		normalize(Attack_Aside(way, 0 - turn)));
};

void() Make_Deathknight =
{
	if (def_deathknight)
		return;
	entity d = def_deathknight =
		Beast_New("deathknight", "progs/hknight.mdl", "progs/h_hellkn.mdl", 250, 41,
		TRIBE_DEATHKNIGHT);
	d.cd_flinch = 31; d.cd_flinch_gap = 1;
	d.cd_an_stand = Anim_New(HK_STAND, 9, 10, 0, AN_LOOP);
	d.cd_an_walk = Beast_Anim(HK_WALK, 20, AN_LOOP, Deathknight_WalkStep);
	d.cd_an_run = Beast_Anim(HK_RUN, 8, AN_LOOP, Deathknight_RunStep);
	d.cd_an_flinch = Anim_New(HK_PAIN, 5, 10, 0, 0);
	entity a = d.cd_an_die = Beast_Anim(HK_DEATH, 12, 0, Deathknight_FallStep);
	a.an_clear = 3;
	a = a.an_alt = Anim_New(HK_DEATHB, 9, 10, 0, 0); a.an_clear = 3;
	d.cd_snd_see = "hknight/sight1.wav"; d.cd_snd_idle = "hknight/idle.wav";
	d.cd_snd_hurt = "hknight/pain1.wav"; d.cd_snd_die = "hknight/death1.wav";

	a = Beast_Anim(HK_SLICE, 10, 0, Deathknight_SliceStep);
	Anim_On(a, HK_SLICE + 4, HK_SLICE + 8, Attack_Do);
	Deathknight_Cut(d, a, Deathknight_Turn0);
	a = Beast_Anim(HK_SMASH, 11, 0, Deathknight_SmashStep);
	Anim_On(a, HK_SMASH + 4, HK_SMASH + 8, Attack_Do);
	Deathknight_Cut(d, a, Deathknight_Turn1);
	a = Beast_Anim(HK_WIDE, 22, 0, Deathknight_WideStep);
	Anim_On(a, HK_WIDE + 3, HK_WIDE + 5, Attack_Do);
	Anim_On(a, HK_WIDE + 9, HK_WIDE + 11, Attack_Do);
	Anim_On(a, HK_WIDE + 16, HK_WIDE + 18, Attack_Do);
	Deathknight_Cut(d, a, Deathknight_Turn2);

	a = Beast_Anim(HK_CHARGE, 16, 0, Deathknight_ChargeStep);
	Anim_On(a, HK_CHARGE + 5, HK_CHARGE + 10, Attack_Do);
	entity at = Attack_Add(d, Attack_Swing, a, 160, 1000, 0.22);
	at.at_flags = 0; at.at_height = 40;
	at.at_count = 3; at.at_damage_rand = 3; at.at_reach = 60;

	entity s = Def_New("knightspike");
	s.sh_model = "progs/k_spike.mdl"; s.sh_speed = 300; s.sh_damage = 9;
	s.sh_impact = TE_FLAME;
	a = Anim_New(HK_SPIKES, 11, 10, 0, 0);
	Anim_On(a, HK_SPIKES + 5, HK_SPIKES + 10, Attack_Do);
	for (float far = 0; far < 2; far += 1)
	{
		at = Attack_Add(d, Deathknight_Spike, a, far ? 500 : 80, far ? 1000 : 500,
			far ? 0.05 : 0.16);
		at.at_shot = s;
		at.at_sound = "hknight/attack1.wav";
		at.at_rest_rand = 0.7;
	}
};
void() monster_hell_knight = { Make_Deathknight(); Beast_Place(def_deathknight, 1); };
