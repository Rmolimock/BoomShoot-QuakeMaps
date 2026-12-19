// rules.qc: Quake-like numbers, and paths to files the player already owns. All
// numbers were measured from the running game.
__accumulate void() Rules_Setup =
{
	// player
	tune_jump = 270;
	tune_fall_safe = 300; tune_fall_hurt = 650; tune_fall_damage = 5;
	tune_swim_water = 100; tune_swim_slime = 80; tune_swim_lava = 50;
	tune_stroke_gap = 1; tune_wet_drag = 0.8;
	tune_climb = 225; tune_climb_push = 50;
	tune_air = 12; tune_gasp_after = 2;
	tune_drown_gap = 1; tune_drown_damage = 4; tune_drown_more = 2;
	tune_drown_steps = 6; tune_drown_back = 3;
	tune_slime_damage = 4; tune_slime_gap = 1; tune_lava_damage = 10;
	tune_lava_gap = 0.2; tune_suit_lava_gap = 1;
	tune_health = 100; tune_heal_most = 250; tune_decay_wait = 5; tune_decay_gap = 1;
	tune_flinch_gap = 0.5;
	tune_gib_at = 40; tune_die_toss = 300; tune_dead_wait = 0;
	tune_dead_eyes = '0 0 -8'; tune_gib_eyes = '0 0 8';
	tune_gib_side = 100; tune_gib_up = 200; tune_gib_spin = 600;
	tune_gib_least = 0.7; tune_gib_most = 2; tune_gib_from = 40; tune_gib_force = 0.13;
	// carried
	tune_max_shells = 100; tune_max_nails = 200; tune_max_rockets = 100;
	tune_max_cells = 100;
	tune_start_weapons = 3; tune_start_weapon = 2; tune_start_shells = 25;
	tune_carry_health = 50; tune_carry_shells = 25;
	tune_empty_pause = 0.2; tune_wet_reach = 1.06;
	tune_power_time = 30; tune_power_warn = 3;
	tune_tally_wait = 2;
	// combat
	tune_push = 8; tune_push_max = 99999; tune_fury = 4;
	tune_self_blast = tune_self_push = 0.5;
	tune_blast_slope = 0.5; tune_blast_middle = TRUE;
	tune_swing_wide = 0; tune_beam_wide = 0;
	tune_blood = 2; tune_blood_color = 73; tune_sparks = 4; tune_sparks_color = 225;

	// map objects
	tune_door_speed = 100; tune_door_wait = 3; tune_door_lip = 8; tune_door_crush = 2;
	tune_door_field = 60; tune_door_field_up = 8; tune_door_field_gap = 1;
	tune_touch_gap = 2;
	tune_secret_speed = 50; tune_secret_wait = 5; tune_secret_pause = 1;
	tune_lift_speed = 150; tune_lift_wait = 3; tune_lift_lip = 8; tune_lift_linger = 1;
	tune_lift_inset = 25; tune_lift_over = 8;
	tune_button_speed = 40; tune_button_wait = 1; tune_button_lip = 4;
	tune_train_speed = 100; tune_train_rest = 0.1;
	tune_squeeze_gap = 0.5;
	tune_zone_gap = 0.2;
	tune_hurt_amount = 5; tune_hurt_gap = 1;
	tune_wind_speed = 10000; tune_wind_gap = 1.5;
	tune_leap_speed = 200; tune_leap_lift = 200;
	asset_secret_sound = "misc/secret.wav";
	tune_teleport_lift = 27; tune_teleport_throw = 300; tune_teleport_hold = 0.7;
	tune_teleport_open = 0.2; tune_teleport_echo = 0.2;
	asset_teleport_1 = "misc/r_tele1.wav"; asset_teleport_2 = "misc/r_tele2.wav";
	asset_teleport_3 = "misc/r_tele3.wav";
	asset_teleport_4 = "misc/r_tele4.wav"; asset_teleport_5 = "misc/r_tele5.wav";
	tune_counter_uses = 2;
	tune_tally_track = 3; tune_endtext_track = 2;

	asset_player_body = "progs/player.mdl"; asset_player_head = "progs/h_player.mdl";
	asset_player_veil = "progs/eyes.mdl";
	asset_gib_a = "progs/gib1.mdl"; asset_gib_b = "progs/gib2.mdl";
	asset_gib_c = "progs/gib3.mdl";
	asset_snd_message = "misc/talk.wav";
	asset_snd_pain_a = "player/pain1.wav"; asset_snd_pain_b = "player/pain2.wav";
	asset_snd_pain_c = "player/pain3.wav";
	asset_snd_pain_d = "player/pain4.wav"; asset_snd_pain_e = "player/pain5.wav";
	asset_snd_pain_f = "player/pain6.wav";
	asset_snd_die_a = "player/death1.wav"; asset_snd_die_b = "player/death2.wav";
	asset_snd_die_c = "player/death3.wav";
	asset_snd_die_d = "player/death4.wav"; asset_snd_die_e = "player/death5.wav";
	asset_snd_gib_a = "player/gib.wav"; asset_snd_gib_b = "player/udeath.wav";
	asset_snd_drown_a = "player/drown1.wav"; asset_snd_drown_b = "player/drown2.wav";
	asset_snd_burn_a = "player/lburn1.wav"; asset_snd_burn_b = "player/lburn2.wav";
	asset_snd_stroke_a = "misc/water1.wav"; asset_snd_stroke_b = "misc/water2.wav";
	asset_snd_jump = "player/plyrjmp8.wav"; asset_snd_land = "player/land.wav";
	asset_snd_land_hard = "player/land2.wav";
	asset_snd_wet_in = "player/inh2o.wav"; asset_snd_lava_in = "player/inlava.wav";
	asset_snd_wet_out = "misc/outwater.wav";
	asset_snd_die_wet = "player/h2odeath.wav";
	asset_snd_slime_in = "player/slimbrn2.wav";
	asset_snd_gasp = "player/gasp1.wav"; asset_snd_gasp_late = "player/gasp2.wav";
};

// Nobody cries out over a blow of his own; but over one that
// the armor stopped entirely, yes.
__wrap void(entity attacker, float amount, float kind) Player_Hurt =
{
	if (attacker != self || (kind & DMG_LIQUID))
		prior(attacker, amount, kind);
};

__wrap float(entity attacker, float amount, float kind) Player_Filter =
{
	float left = prior(attacker, amount, kind);
	if (amount > 0 && left <= 0.02 && !Power_On(self, POWER_GUARD))
		Player_Hurt(attacker, 0, kind);
	return left;
};
