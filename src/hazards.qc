// hazards.qc: things that shoot, fall, burst and spark.
entity shot_spike; entity shot_spike_big;                   // from walls
// the enforcers' bolt; steady shooters send a slower one
entity shot_laser; entity shot_laser_slow;
entity shot_lavaball;

entity(string name, float pace, string look, float harm, float impact) Hazard_Shot =
{
	entity d = Def_New(name);
	d.sh_path = SHOT_STRAIGHT;
	d.sh_speed = pace;
	d.sh_model = look;
	d.sh_damage = harm;
	d.sh_impact = impact;
	return d;
};

__accumulate void() Weapons_Setup =
{
	shot_spike = Hazard_Shot("spike", 500, "progs/spike.mdl", 9, TE_SPIKE);
	shot_spike_big = Hazard_Shot("big spike", 500, "progs/s_spike.mdl", 18, TE_SPIKE2);
	shot_laser = Hazard_Shot("laser", 600, "progs/laser.mdl", 15, -1);
	shot_laser.sh_glow = GLOW_DIM;
	shot_laser.sh_snd_hit = "enforcer/enfstop.wav";
	shot_laser_slow = Hazard_Shot("slow laser", 500, "progs/laser.mdl", 15, -1);
	shot_laser_slow.sh_glow = GLOW_DIM;
	shot_laser_slow.sh_snd_hit = "enforcer/enfstop.wav";
	shot_lavaball = Hazard_Shot("lava ball", 1, "progs/lavaball.mdl", 20, -1);
	shot_lavaball.sh_path = SHOT_ARC;
};

void(entity laser) Shooter_Load =
{
	self.sc_shot = (self.spawnflags & 2) ? laser
		: (self.spawnflags & 1) ? shot_spike_big : shot_spike;
	self.sc_sound = (self.spawnflags & 2) ? "enforcer/enfire.wav"
		: "weapons/spike2.wav";
	Shot_Ready(self.sc_shot);
};

void() trap_spikeshooter =
{
	Shooter_Load(shot_laser);
	self.sc_gap = -1;                                       // once for each signal
	Trap_Place();
};

.float first_wait;

void() Shooter_Start =
{
	// counted from when the level was loaded, not from now
	self.nextthink = self.first_wait + self.sc_gap;
};

void() trap_shooter =
{
	Shooter_Load(shot_laser_slow);
	self.first_wait = self.nextthink;           // an engine field, used here as a key
	self.nextthink = 0;
	self.sc_gap = self.wait > 0 ? self.wait : 1;
	Trap_Place();
	Ent_OnSettle(Shooter_Start);
};

void() misc_fireball =
{
	self.sc_shot = shot_lavaball;
	Shot_Ready(shot_lavaball);
	self.movedir = '0 0 1';
	self.sc_speed = self.speed;
	self.sc_speed_rand = 200;
	self.sc_side = 50;
	self.sc_gap = 3;
	self.sc_gap_rand = 2.5;
	Dropper_Place();
};

// ---- exploding boxes ----
void(string look, float tall) Box_Place =
{
	self.model = look;
	self.solid = SOLID_BOX;
	self.mins = '0 0 0';
	self.maxs = '32 32 0' + '0 0 1' * tall;
	self.health = 20;
	self.sh_blast = 160;
	self.sh_radius = 200;
	self.br_sound = "weapons/r_exp3.wav";
	Key_Wiring();
	Breakable_Place();
};

void() misc_explobox = { Box_Place("maps/b_explob.bsp", 64); };
void() misc_explobox2 = { Box_Place("maps/b_exbox2.bsp", 32); };

// ---- bubbles: from vents, and from whoever is drowning ----
// A bubble rises swinging about the line it was let go on, so
// that a column of them stays a column.
.vector bu_line;
void(vector at, float half) Bubble_Make;

void() Bubble_Rise =
{
	vector v = self.bu_line - self.origin;
	v.x += random() * 16 - 8;
	v.y += random() * 16 - 8;
	v.z = 25;
	if (pointcontents(self.origin + v * self.pu_gap) != IN_WATER)
		Ent_Remove(self);                   // this beat would carry it out of the water
	else
		self.velocity = v;
};

void() Bubble_Halve =                                       // into two small ones
{
	Bubble_Make(self.origin, TRUE);
	self.frame = 1;
	Pulse_Start(self, 0, 0.5, 0, Bubble_Rise);
};

void(vector at, float half) Bubble_Make =
{
	entity b = Show_New("progs/s_bubble.spr", at, MOVE_NOCLIP);
	b.classname = "bubble";
	b.frame = half;
	b.bu_line = at;
	b.velocity = half ? '0 0 25' : '0 0 15';
	Pulse_Start(b, 0.5, 0.5, 0, Bubble_Rise);
	if (!half)
		Pulse_Limit(b, 3, Bubble_Halve);
};

void() Vent_Breathe =
{
	if (checkclient())                      // else nobody is in this part of the map
		Bubble_Make(self.origin, FALSE);
};

void() air_bubbles =
{
	Ent_Register(self);
	setorigin(self, self.origin);
	Pulse_Start(self, 1, 0.5, 1, Vent_Breathe);
};

__wrap void() Player_Choke =
{
	prior();
	if (Power_On(self, POWER_GUARD))
		return;
	// the breath leaves a moment later: a vent that works once
	entity mouth = Ent_New();
	setorigin(mouth, EYES(self));
	Pulse_Start(mouth, 0.1, 0.1, 0, Vent_Breathe);
	Pulse_Limit(mouth, 1, Pulse_Vanish);
};

// ---- explosions show a ball of fire as well as the engine's sparks ----
void() Fireball_Grow = { self.frame += 1; };

__wrap void(float te, vector at) Fx_Temp =
{
	prior(te, at);
	if (te != TE_EXPLOSION)
		return;
	entity e = Show_New("progs/s_explod.spr", at, MOVE_NONE);
	e.classname = "fireball";
	Pulse_Start(e, 0.1, 0.1, 0, Fireball_Grow);
	Pulse_Limit(e, 5, Pulse_Vanish);
};

__accumulate void() Boot_Extra =
{
	precache_model("progs/s_bubble.spr");
	precache_model("progs/s_explod.spr");
	// the engine plays these by itself: things falling into
	// water, and creatures landing
	precache_sound("misc/h2ohit1.wav");
	precache_sound("demon/dland2.wav");
};

// The blast of an exploding box counts from its lowest corner, not from its middle.
__wrap void(entity source, entity attacker, vector at, float amount, float radius,
	entity skip, float kind) Blast_At =
{
	if (source == self && source.br_sound && source.size.x == 32
		&& pointcontents(source.origin) != IN_SOLID)
		at = source.origin;
	prior(source, attacker, at, amount, radius, skip, kind);
};

// ---- the electrodes of the lava boss ----
// Two doors whose target is "lightning" are the electrodes, found once
// when the map is complete. When both stand still at the same end, a
// signal sends a current between them for a second; if that is the
// lowered end, it strikes the boss. Then they rise again.
void(entity source, entity who) Lavaboss_Shock;             // lavaboss.qc
.entity el_first; .float el_first_id; .entity el_second; .float el_second_id;
// the current; both stand still while it flows
.vector el_from; .vector el_to;
.float el_on;

void() Current_Flash = { Fx_Beam(TE_BEAM3, self, self.el_from, self.el_to); };

void(entity pole) Pole_Rise =
{
	if (pole && pole.mv_lead.mv_state == MV_AWAY)
		Door_Travel(pole.mv_lead, MV_RETURNING, FALSE);
};

void() Current_Over =
{
	self.el_on = FALSE;
	Pole_Rise(Ref_Get(self, el_first, el_first_id));
	Pole_Rise(Ref_Get(self, el_second, el_second_id));
};

vector(entity pole) Pole_Tip =
{
	return CENTER(pole) - '0 0 1' * (pole.size.z * 0.5 + 16);
};

void(entity who) Current_Signal =
{
	entity a = Ref_Get(self, el_first, el_first_id);
	entity b = Ref_Get(self, el_second, el_second_id);
	if (self.el_on || !a || !b || a.mv_lead.mv_state != b.mv_lead.mv_state || a.velocity
		|| b.velocity)
		return;
	self.el_on = TRUE;
	self.el_from = Pole_Tip(a);
	self.el_to = Pole_Tip(b);
	// it stops short of the far one
	self.el_to -= normalize(self.el_to - self.el_from) * 100;
	a.mv_lead.nextthink = b.mv_lead.nextthink = 0;      // they stay until it is over
	Asset_Play(self, CH_VOICE, "misc/power.wav", ATT_NORMAL);
	Current_Flash();
	Pulse_Start(self, 0.1, 0.1, 0, Current_Flash);
	Pulse_Limit(self, 10, Current_Over);
	if (a.mv_lead.mv_state == MV_AWAY)
		Lavaboss_Shock(self, who);
};

void() Current_Settle =
{
	entity a = find(world, target, "lightning");
	Ref_Set(self, el_first, el_first_id, a);
	Ref_Set(self, el_second, el_second_id, a ? find(a, target, "lightning") : world);
};

void() event_lightning =
{
	Ent_Register(self);
	Asset_Sound("misc/power.wav");
	Asset_Model("progs/bolt3.mdl");
	setorigin(self, self.origin);
	self.on_signal = Current_Signal;
	Ent_OnSettle(Current_Settle);
};
