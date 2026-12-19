// ogre.qc: walks; saw close by, bouncing grenades from afar.
entity def_ogre; entity shot_ogre;
enum { OG_STAND = 0, OG_WALK = 9, OG_RUN = 25, OG_SWING = 33, OG_SMASH = 47,
	OG_SHOOT = 61, OG_PAIN = 67, OG_PAINB = 72, OG_PAINC = 75, OG_PAIND = 81,
	OG_PAINE = 97, OG_DEATH = 112, OG_BDEATH = 126 };
float og_walk[16] = { 3, 2, 2, 2, 2, 5, 3, 2, 3, 1, 2, 3, 3, 3, 3, 4 };
float og_run[8] = { 9, 12, 8, 22, 16, 4, 13, 24 };
float og_swing[14] = { 11, 1, 4, 13, 19, 10, 10, 10, 10, 10, 10, 3, 8, 9 };
float og_smash[14] = { 6, 0, 0, 1, 4, 13, 14, 20, 22, 10, 12, 0, 4, 12 };
float og_bdeath[10] = { 0, 5, 0, 1, 3, 7, 25, 0, 0, 0 };
float(float i) Ogre_WalkStep = { return og_walk[i]; };
float(float i) Ogre_RunStep = { return og_run[i]; };
float(float i) Ogre_SwingStep = { return og_swing[i]; };
float(float i) Ogre_SmashStep = { return og_smash[i]; };
float(float i) Ogre_FallStep = { return og_bdeath[i]; };
float(float i) Ogre_PainStep = { return i == 1 ? 10 : i == 2 ? 9 : i == 3 ? 4 : 0; };

void() Ogre_Drag =                      // the saw scrapes over the floor now and then
{
	if (random() < 0.2)
		Asset_Play(self, CH_WEAPON, "ogre/ogdrag.wav", ATT_IDLE);
};
void() Ogre_Mutter =
{
	if (random() < 0.2)
		Asset_Play(self, CH_VOICE, "ogre/ogidle.wav", ATT_IDLE);
};
// at least two steps between throws, also on the highest skill
float() Ogre_Steady = { return self.anim_at > 0; };
void(entity d) Ogre_Ready =
{
	Asset_Sound("ogre/ogdrag.wav"); Asset_Sound("ogre/ogidle.wav");
};

void() Ogre_Cut =
{
	if (self.frame == OG_SWING + 5 || self.frame == OG_SWING + 9)
		Beast_Spray(self.frame == OG_SWING + 5 ? -200 : 200);
	else if (self.frame == OG_SMASH + 9)
		Beast_Spray(0);
};

void() Make_Ogre =
{
	if (def_ogre)
		return;
	entity d = def_ogre =
		Beast_New("ogre", "progs/ogre.mdl", "progs/h_ogre.mdl", 200, 81, TRIBE_OGRE);
	Beast_Large(d);
	d.cd_flinch_gap = 1;
	d.cd_an_stand = Anim_New(OG_STAND, 9, 10, 0, AN_LOOP);
	Anim_On(d.cd_an_stand, OG_STAND + 4, OG_STAND + 4, Ogre_Mutter);
	d.cd_an_walk = Beast_Anim(OG_WALK, 16, AN_LOOP, Ogre_WalkStep);
	Anim_On(d.cd_an_walk, OG_WALK + 2, OG_WALK + 2, Ogre_Mutter);
	Anim_On(d.cd_an_walk, OG_WALK + 5, OG_WALK + 5, Ogre_Drag);
	d.cd_an_run = Beast_Anim(OG_RUN, 8, AN_LOOP, Ogre_RunStep);
	entity a = Beast_Variant(world, Anim_New(OG_PAIN, 5, 10, 0, 0), 28, 1, "");
	Beast_Variant(a, Anim_New(OG_PAINB, 3, 10, 0, 0), 24, 1, "");
	Beast_Variant(a, Anim_New(OG_PAINC, 6, 10, 0, 0), 22, 1, "");
	Beast_Variant(a, Beast_Anim(OG_PAIND, 16, 0, Ogre_PainStep), 14, 2, "");
	Beast_Variant(a, Beast_Anim(OG_PAINE, 15, 0, Ogre_PainStep), 13, 2, "");
	d.cd_an_flinch = a;
	a = d.cd_an_die = Anim_New(OG_DEATH, 14, 10, 0, 0); a.an_clear = 3;
	a = a.an_alt = Beast_Anim(OG_BDEATH, 10, 0, Ogre_FallStep); a.an_clear = 3;
	d.cd_on_ready = Ogre_Ready;
	d.cd_snd_see = "ogre/ogwake.wav"; d.cd_snd_idle = "ogre/ogidle2.wav";
	d.cd_snd_hurt = "ogre/ogpain1.wav"; d.cd_snd_die = "ogre/ogdth.wav";
	d.cd_drop = itm_pack; d.cd_drop_rockets = 2;

	a = Beast_Anim(OG_SWING, 14, 0, Ogre_SwingStep);
	Anim_On(a, OG_SWING + 4, OG_SWING + 10, Attack_Do);
	a.an_alt = Beast_Anim(OG_SMASH, 14, 0, Ogre_SmashStep);
	Anim_On(a.an_alt, OG_SMASH + 5, OG_SMASH + 10, Attack_Do);
	entity at = Attack_Add(d, Attack_Swing, a, 0, 100, 1);
	at.at_count = 3; at.at_damage_rand = 4; at.at_on_hit = Ogre_Cut;
	at.at_snd_start = "ogre/ogsawatk.wav";

	entity s = shot_ogre = Def_New("grenade");
	s.sh_model = "progs/grenade.mdl"; s.sh_path = SHOT_BOUNCE;
	s.sh_speed = 600; s.sh_rise = 200; s.sh_spin = '300 300 300';
	s.sh_life = 2.5; s.sh_blast = 40; s.sh_radius = 80; s.sh_impact = TE_EXPLOSION;
	s.sh_snd_bounce = "weapons/bounce.wav"; s.sh_snd_hit = "weapons/r_exp3.wav";
	a = Anim_New(OG_SHOOT, 6, 10, 0, 0);
	Anim_On(a, OG_SHOOT + 2, OG_SHOOT + 2, Attack_Do);
	at = Attack_Add(d, Attack_Shot, a, 100, 1000, 0.6);
	at.at_shot = s; at.at_flags = AT_LEVEL | AT_FLASH;
	at.at_test = Ogre_Steady;
	at.at_sound = "weapons/grenade.wav";
	at.at_rest = 0.1; at.at_rest_rand = 2.6;
};
void() monster_ogre = { Make_Ogre(); Beast_Place(def_ogre, 1); };
void() monster_ogre_marksman = { monster_ogre(); };
