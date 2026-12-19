// keys.qc: the map keys that BoomShoot has no field for, and the steps
// every map object shares. The engine fills these in by name before it
// calls the function named after the object.
.float speed; .float wait; .float lip; .float dmg; .float delay; .float height;
.float count;
.float t_width; .float t_length;
.float style;
.float worldtype;                   // on the world: 0 medieval, 1 runic metal, 2 base
.string map; .string killtarget;
.vector mangle;

float world_theme;                                          // copy of worldtype

// Every object may pass a signal on, later if asked to, and remove things by name.
void() Key_Wiring =
{
	self.sig_kill = self.killtarget;
	self.sig_delay = self.delay;
};

// The "sounds" key of triggers: what is heard when they go off. Plain
// messages have their own noise in the core.
void() Key_Chime =
{
	if (self.sounds == 1)
		self.sig_sound = "misc/secret.wav";
	else if (self.sounds == 2)
		self.sig_sound = "misc/talk.wav";
	else if (self.sounds == 3)
		self.sig_sound = "misc/trigger1.wav";
};

// ---- what goes on and on ----
// Vents, bubbles, sparks, currents and noises do something, rest, and do it again: for
// ever, or so many times and then something else.
.void() pu_beat; .void() pu_end;
.float pu_gap; .float pu_spread;                    // the rest: gap + random * spread
.float pu_left;                                     // beats to come; below 0 = for ever

void() Pulse_Go =
{
	if (!self.pu_left)
	{
		self.pu_end();
		return;
	}
	self.pu_left -= 1;
	Ent_ThinkIn(self, self.pu_gap + (self.pu_spread ? random() * self.pu_spread : 0),
		Pulse_Go);
	self.pu_beat();                                         // last: it may end all this
};

void(entity e, float first, float gap, float spread, void() beat) Pulse_Start =
{
	e.pu_gap = gap;
	e.pu_spread = spread;
	e.pu_beat = beat;
	e.pu_left = -1;
	Ent_ThinkIn(e, first, Pulse_Go);
};

void(entity e, float beats, void() end) Pulse_Limit =       // call after Pulse_Start
{
	e.pu_left = beats;
	e.pu_end = end;
};

void() Pulse_Vanish = { Ent_Remove(self); };

// Something to look at, in nobody's way.
entity(string path, vector at, float movement) Show_New =
{
	entity e = Ent_New();
	e.movetype = movement;
	Asset_SetModel(e, path);
	setsize(e, '0 0 0', '0 0 0');
	setorigin(e, at);
	return e;
};

// Shared by everything that travels.
void() Key_Travel =
{
	Key_Wiring();
	self.mv_speed = self.speed;
	self.mv_wait = self.wait;
	self.mv_lip = self.lip;
	self.mv_crush = self.dmg;
	self.mv_health = self.health;
	self.health = 0;
};

string(string medieval, string metal, string base) By_Theme =
{
	return world_theme == 2 ? base : world_theme == 1 ? metal : medieval;
};
