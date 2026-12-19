// vore.qc: walks slowly; its ball finds you.
entity def_vore;
enum { VO_THROW = 0, VO_PAIN = 11, VO_DEATH = 16, VO_WALK = 23 };
float vo_walk[12] = { 5, 6, 4, 0, 0, 0, 0, 5, 6, 5, 0, 4 };
float(float i) Vore_WalkStep = { return vo_walk[i]; };

// turns round at once, however sharp the turn: only a corner or a wall gets rid of it
void() Ball_Follow =
{
	entity mark = Ref_Get(self, enemy, enemy_id);
	if (time >= self.sh_ends_at || !Is_Alive(mark))
	{
		Shot_GoOff(self);
		return;
	}
	self.velocity = normalize(CENTER(mark) - self.origin)
		* (level_skill >= 3 ? 350 : 250);
	self.nextthink = time + 0.2;
};

void() Vore_Throw =
{
	entity at = self.cr_attack;
	vector from = Attack_Muzzle(at);
	entity s = Shot_Launch(at.at_shot, self, from,
		Shot_Aim(at.at_shot, self.origin + CENTER(self.enemy) - self.enemy.origin,
		self.enemy, 0));
	if (!s)
		return;
	Ref_Set(s, enemy, enemy_id, self.enemy);
	s.sh_ends_at = time + 30;
	Ent_ThinkIn(s, 1.5, Ball_Follow);
};

void() Make_Vore =
{
	if (def_vore)
		return;
	entity d = def_vore =
		Beast_New("vore", "progs/shalrath.mdl", "progs/h_shal.mdl", 400, 91,
		TRIBE_VORE);
	Beast_Large(d);
	d.cd_flinch_gap = 3;
	d.cd_an_stand = Anim_New(VO_WALK, 1, 10, 0, AN_LOOP);
	d.cd_an_walk = d.cd_an_run = Beast_Anim(VO_WALK, 12, AN_LOOP, Vore_WalkStep);
	d.cd_an_flinch = Anim_New(VO_PAIN, 5, 10, 0, 0);
	d.cd_an_die = Anim_New(VO_DEATH, 7, 10, 0, 0);
	d.cd_snd_see = "shalrath/sight.wav"; d.cd_snd_idle = "shalrath/idle.wav";
	d.cd_snd_hurt = "shalrath/pain.wav"; d.cd_snd_die = "shalrath/death.wav";

	entity s = Def_New("vore_ball");
	s.sh_model = "progs/v_spike.mdl"; s.sh_speed = 400; s.sh_spin = '300 300 300';
	s.sh_blast = 40; s.sh_radius = 80; s.sh_impact = TE_EXPLOSION;
	s.sh_snd_hit = "weapons/r_exp3.wav";
	entity a = Anim_New(VO_THROW, 11, 10, 0, 0);
	Anim_On(a, VO_THROW + 8, VO_THROW + 8, Attack_Do);
	entity at = Attack_Add(d, Vore_Throw, a, 0, 1000, 0.09);
	at.at_shot = s; at.at_muzzle = '0 0 10'; at.at_flags = AT_FLASH;
	at.at_snd_start = "shalrath/attack.wav"; at.at_sound = "shalrath/attack2.wav";
};
void() monster_shalrath = { Make_Vore(); Beast_Place(def_vore, 1); };
