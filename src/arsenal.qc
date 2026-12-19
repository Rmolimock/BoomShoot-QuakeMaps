// arsenal.qc: the eight weapons, made by changing the stock definitions.

// What the body does with a gun, and with the axe.
void(entity w, entity stand, entity run, entity pain, entity die) Body_Use =
{
	w.wp_stand = stand; w.wp_run = run; w.wp_pain = pain; w.wp_die = die;
};

// New firing pictures for a stock weapon, with the body's picture that goes along.
entity(entity w, float first, float count, float flags, float strike, float body,
	float body_count) Weapon_Show =
{
	entity a = Weapon_Act(w, first, count, 10, flags, strike);
	a.an_body = Anim_New(body, body_count, 10, 0, flags);
	return a;
};

void(entity w, string view, string snd, float refire, float kick,
	float flags) Weapon_Set =
{
	w.wp_act = world;
	w.wp_view = view; w.wp_sound = snd; w.wp_refire = refire; w.wp_kick = kick;
	w.wp_flags = flags;
	w.wp_from = '0 0 16';
	w.wp_side = w.wp_up = 0;
	w.it_maxs = '16 16 56'; w.it_sound = "weapons/pkup.wav";
};

void(entity d, string model, string hit, float speed, float damage, float extra,
	float blast) Shot_Set =
{
	d.sh_model = model; d.sh_snd_hit = hit; d.sh_speed = speed; d.sh_damage = damage;
	d.sh_damage_rand = extra;
	d.sh_blast = blast; d.sh_radius = blast ? blast + 40 : 0;
};

// Looking exactly level it flies without scatter; at any other pitch a little off.
void() Fire_Grenade =
{
	wpn_lobber.wp_side = wpn_lobber.wp_up = self.v_angle.x ? 10 : 0;
	Fire_Shot();
};

__accumulate void() Weapons_Setup =
{
	entity stand = Anim_New(12, 5, 10, 0, AN_LOOP);
	entity run = Anim_New(6, 6, 10, 0, AN_LOOP);
	entity pain = Anim_New(35, 6, 10, 0, 0);
	entity die = Anim_New(50, 11, 10, 0, 0);
	entity a = die.an_alt = Anim_New(61, 9, 10, 0, 0);
	a = a.an_alt = Anim_New(70, 15, 10, 0, 0);
	a = a.an_alt = Anim_New(85, 9, 10, 0, 0);
	a.an_alt = Anim_New(94, 9, 10, 0, 0);
	entity w = world;
	for (w = weapon_list; w; w = w.wp_next)
		Body_Use(w, stand, run, pain, die);
	Body_Use(wpn_cleaver, Anim_New(17, 12, 10, 0, AN_LOOP),
		Anim_New(0, 6, 10, 0, AN_LOOP), Anim_New(29, 6, 10, 0, 0),
		Anim_New(41, 9, 10, 0, 0));

	Shot_Set(sht_nail, "progs/spike.mdl", "", 1000, 9, 0, 0);
	Shot_Set(sht_nail_big, "progs/s_spike.mdl", "", 1000, 18, 0, 0);
	Shot_Set(sht_rocket, "progs/missile.mdl", "", 1000, 100, 20, 120);
	Shot_Set(sht_bomb, "progs/grenade.mdl", "", 600, 0, 0, 120);
	sht_bomb.sh_rise = 200; sht_bomb.sh_life = 2.5; sht_bomb.sh_spin = '300 300 300';
	sht_bomb.sh_snd_bounce = "weapons/bounce.wav";

	w = wpn_cleaver;
	Weapon_Set(w, "progs/v_axe.mdl", "", 0.5, 0, WP_SILENT);
	w.wp_damage = 20; w.wp_range = 64; w.wp_snd_start = "weapons/ax1.wav";
	w.wp_snd_wall = "player/axhit2.wav";
	Weapon_Show(w, 1, 4, 0, 3, 131, 4);
	Weapon_Show(w, 5, 4, 0, 7, 137, 4);

	w = wpn_scatter;
	Weapon_Set(w, "progs/v_shot.mdl", "weapons/guncock.wav", 0.5, 2, WP_FLASH);
	w.wp_damage = 4; w.wp_count = 6; w.wp_side = w.wp_up = 0.04; w.wp_range = 2048;
	Weapon_Show(w, 1, 6, 0, 1, 113, 6);

	w = wpn_twin;
	Weapon_Set(w, "progs/v_shot2.mdl", "weapons/shotgn2.wav", 0.7, 4, WP_FLASH);
	w.wp_damage = 4; w.wp_count = 14; w.wp_side = 0.14; w.wp_up = 0.08;
	w.wp_range = 2048;
	w.it_model = "progs/g_shot.mdl"; w.it_amount = 5;
	w.it_text = "Double shotgun, with 5 shells";
	Weapon_Show(w, 1, 6, 0, 1, 113, 6);

	w = wpn_stitcher;
	Weapon_Set(w, "progs/v_nail.mdl", "weapons/rocket1i.wav", 0.1, 2,
		WP_FLASH | WP_AUTO);
	w.wp_from = '0 4 16';
	w.it_model = "progs/g_nail.mdl"; w.it_amount = 30;
	w.it_text = "Nailgun, with 30 nails";
	Weapon_Show(w, 1, 8, AN_LOOP, 0, 103, 2);

	w = wpn_shredder;
	Weapon_Set(w, "progs/v_nail2.mdl", "weapons/spike2.wav", 0.1, 2,
		WP_FLASH | WP_AUTO);
	w.it_model = "progs/g_nail2.mdl"; w.it_amount = 30;
	w.it_text = "Super nailgun, with 30 nails";
	Weapon_Show(w, 1, 8, AN_LOOP, 0, 103, 2);

	w = wpn_lobber;
	Weapon_Set(w, "progs/v_rock.mdl", "weapons/grenade.wav", 0.6, 2, WP_FLASH);
	w.wp_from = '0 0 0'; w.wp_fire = Fire_Grenade;
	w.it_model = "progs/g_rock.mdl"; w.it_amount = 5;
	w.it_text = "Grenade launcher, with 5 rockets";
	Weapon_Show(w, 1, 6, 0, 1, 107, 6);

	w = wpn_launcher;
	Weapon_Set(w, "progs/v_rock2.mdl", "weapons/sgun1.wav", 0.8, 2, WP_FLASH);
	w.wp_from = '8 0 16';
	w.it_model = "progs/g_rock2.mdl"; w.it_amount = 5;
	w.it_text = "Rocket launcher, with 5 rockets";
	Weapon_Show(w, 1, 6, 0, 1, 107, 6);

	w = wpn_arc;
	Weapon_Set(w, "progs/v_light.mdl", "weapons/lhit.wav", 0.1, 2,
		WP_FLASH | WP_AUTO | WP_WET_UNSAFE);
	w.wp_snd_start = "weapons/lstart.wav"; w.wp_sound_gap = 0.6; w.wp_damage = 30;
	w.wp_range = 600; w.wp_wet_blast = 35;
	w.it_model = "progs/g_light.mdl"; w.it_amount = 15;
	w.it_text = "Lightning gun, with 15 cells";
	Weapon_Show(w, 1, 4, AN_LOOP, 0, 105, 2);
};
