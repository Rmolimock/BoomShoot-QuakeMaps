// tuning.qc: what the original's creatures share: numbers, tribes and two helpers. All
// of it was measured from the running game.
__accumulate void() Rules_Setup =
{
	tune_wake_start = 0.1;
	tune_first_attack = 1; tune_first_rand = 1;
	tune_sense_near = 120;
	tune_noise_time = 1; tune_noise_range = 500;
	tune_alarm_time = 0.15; tune_alarm_range = 500;
	tune_water_hides = TRUE;
	tune_lose_after = 0;                            // it never gives up
	tune_attack_facing = -1;
	tune_rest_hard = 0;
	tune_gib_drop = FALSE;
	tune_idle_gap = 6; tune_idle_waiting = FALSE;
	tune_patrol_on = TRUE;
	tune_drop_life = 120;
	tune_push_creature = 0;                         // what stands is not moved by hits
};

const float SENSE_CONE = 0.3;               // noticed up to 72.5 degrees either side
// Grunts have no tribe: they fight each other too.
enum { TRIBE_NONE, TRIBE_OGRE, TRIBE_FIEND, TRIBE_SCRAG, TRIBE_ENFORCER, TRIBE_DOG,
	TRIBE_KNIGHT, TRIBE_DEATHKNIGHT, TRIBE_SHAMBLER, TRIBE_ZOMBIE,
	TRIBE_VORE, TRIBE_SPAWN, TRIBE_FISH };

// the engine's own landing noise
__accumulate void() Boot_Extra =
{
	Asset_Sound("demon/dland2.wav");
	Asset_Model("progs/zom_gib.mdl");
};

// What every kind has in common. Changed afterwards where it does not fit.
entity(string name, string model, string head, float health, float burst,
	float tribe) Beast_New =
{
	entity d = Def_New(name);
	d.cd_model = model; d.cd_head = head;
	d.cd_mins = '-16 -16 -24'; d.cd_maxs = '16 16 40'; d.cd_eye = 25;
	d.cd_health = health; d.cd_gib = burst;
	d.cd_loco = loco_walk; d.cd_turn = 200;
	d.cd_sight = 1000; d.cd_fov = SENSE_CONE;
	d.cd_flags = CD_GRUDGE; d.cd_tribe = tribe;
	d.cd_flinch = 1;
	d.cd_snd_gib = "player/udeath.wav";
	return d;
};

void(entity d) Beast_Large =
{
	d.cd_mins = '-32 -32 -24'; d.cd_maxs = '32 32 64';
};

// Ten pictures a second, like everything that walks in these maps.
entity(float first, float count, float flags, float(float i) steps) Beast_Anim =
{
	entity a = Anim_New(first, count, 10, 0, flags);
	a.an_move_fn = steps;
	return a;
};

// Adds a variant to a list of animations: its share, the rest after it, its own sound.
entity(entity list, entity a, float share, float rest, string snd) Beast_Variant =
{
	a.an_share = share; a.an_rest = rest; a.an_sound = snd;
	if (!list)
		return a;
	entity last = list;
	while (last.an_alt)
		last = last.an_alt;
	last.an_alt = a;
	return list;
};

// The map's keys into the framework's fields. "quiet" is the spawnflag
// of one that ignores what wakes the others.
void(entity d, float quiet) Beast_Place =
{
	if (self.spawnflags & quiet)
		self.cr_flags |= CR_AMBUSH;
	Creature_Place(d);
};

// A hit pushes the player straight away from what struck, wherever it struck: a shot
// that meets the face pushes down more than back.
__wrap void(entity victim, entity source, entity attacker, float amount, float kind,
	vector dir) Damage_Deal =
{
	if ((victim.flags & FL_CLIENT) && dir && source && source != victim
		&& Is_Shot(source))
		dir = normalize(victim.origin - source.origin);
	prior(victim, source, attacker, amount, kind, dir);
};

void() Spray_Gone = { Ent_Remove(self); };

// A bit of flesh flies off a deep cut: to the left or right
// of the one who cuts, or, with 0, anywhere.
void(float side) Beast_Spray =
{
	makevectors(self.angles);
	entity e = Ent_New();
	e.movetype = MOVE_BOUNCE;
	Asset_SetModel(e, "progs/zom_gib.mdl");
	setorigin(e, self.origin + v_forward * 16);
	e.velocity = v_right * (side ? side : random() * 200 - 100) + '0 0 240'
		+ '0 0 50' * random();
	e.avelocity = '3000 1000 2000';
	Ent_ThinkIn(e, 1, Spray_Gone);
};
