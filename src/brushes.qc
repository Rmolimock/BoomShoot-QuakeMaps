// brushes.qc: doors, buttons, lifts, trains, walls and gates.

// The sounds key picks a pair: one for going, one for coming to rest.
void(string go, string halt) Noise_Pair =
{
	self.mv_snd_go = go;
	self.mv_snd_stop = halt;
};

// spawnflags of a door
enumflags { DF_STARTS_OPEN, DF_UNUSED, DF_UNLINKED, DF_GOLD, DF_SILVER, DF_TOGGLES };

void() func_door =
{
	float f = self.spawnflags;
	Key_Travel();
	switch (self.sounds)
	{
	case 1: Noise_Pair("doors/doormv1.wav", "doors/drclos4.wav"); break;
	case 2: Noise_Pair("doors/hydro1.wav", "doors/hydro2.wav"); break;
	case 3: Noise_Pair("doors/stndr1.wav", "doors/stndr2.wav"); break;
	case 4: Noise_Pair("doors/ddoor1.wav", "doors/ddoor2.wav"); break;
	}
	if (f & DF_STARTS_OPEN)
		self.mv_flags |= MF_START_AWAY;
	if (f & DF_UNLINKED)
		self.mv_flags |= MF_ALONE | MF_SIGNAL_ONLY;  // such a door has no field either
	if (f & DF_TOGGLES)
		self.mv_flags |= MF_TOGGLE;
	if (f & (DF_GOLD | DF_SILVER))
	{
		self.mv_key = (f & DF_SILVER) ? itm_key1.it_kind : itm_key2.it_kind;
		self.mv_text_locked = (f & DF_SILVER)
			? By_Theme("Locked: silver key", "Locked: silver rune key",
				"Locked: silver key card")
			: By_Theme("Locked: gold key", "Locked: gold rune key",
				"Locked: gold key card");
		self.mv_snd_locked =
			By_Theme("doors/medtry.wav", "doors/runetry.wav", "doors/basetry.wav");
		self.mv_snd_unlock =
			By_Theme("doors/meduse.wav", "doors/runeuse.wav", "doors/baseuse.wav");
	}
	Door_Place();
};

// and of a secret door
enumflags { SF_ONCE, SF_LEFT_FIRST, SF_DOWN_FIRST, SF_DEAF, SF_HEARS_SHOTS };

void() func_door_secret =
{
	float f = self.spawnflags;
	Key_Travel();
	self.mv_speed = 0;                  // always the one speed, whatever the map says
	self.mv_lip = 0;
	self.mv_travel = self.t_length;
	self.sd_depth = self.t_width;
	self.sd_way = (f & SF_DOWN_FIRST) ? SD_DOWN : (f & SF_LEFT_FIRST) ? SD_LEFT
		: SD_RIGHT;
	if (f & SF_ONCE)
		self.mv_wait = -1;
	// One shot of any strength does it. A name makes it deaf
	// to shots, unless the map insists.
	if (!self.targetname)
		self.mv_health = 1;
	else
		self.mv_health = (f & SF_DEAF) ? 0
			: (self.mv_health || (f & SF_HEARS_SHOTS)) ? 1 : 0;
	if (self.sounds == 1)
	{
		self.mv_snd_unlock = "doors/latch2.wav";
		Noise_Pair("doors/winch2.wav", "doors/drclos4.wav");
	}
	else if (self.sounds == 2)
	{
		self.mv_snd_unlock = "doors/airdoor2.wav";
		Noise_Pair("doors/airdoor1.wav", "doors/airdoor2.wav");
	}
	else
	{
		self.mv_snd_unlock = "doors/basesec2.wav";
		Noise_Pair("doors/basesec1.wav", "doors/basesec2.wav");
	}
	SecretDoor_Place();
};

void() func_button =
{
	Key_Travel();
	self.mv_snd_go = self.sounds == 1 ? "buttons/switch21.wav"
		: self.sounds == 2 ? "buttons/switch02.wav"
		: self.sounds == 3 ? "buttons/switch04.wav" : "buttons/airbut1.wav";
	Button_Place();
};

// A lift with a name waits at the top. The first call brings it down; after that
// it is an ordinary lift, deaf to its name.
void(entity activator) Lift_First =
{
	self.on_signal = __NULL__;
	Lift_Down();
};

void() func_plat =
{
	Key_Travel();
	self.mv_wait = self.mv_lip = 0;             // lifts pay no attention to these keys
	self.mv_travel = self.height;
	if (self.sounds == 1)
		Noise_Pair("plats/plat1.wav", "plats/plat2.wav");
	else
		Noise_Pair("plats/medplat1.wav", "plats/medplat2.wav");
	if (self.targetname)
		self.mv_flags |= MF_START_AWAY;
	Lift_Place();
	if (self.targetname)
		self.on_signal = Lift_First;
	if (!(self.spawnflags & 1) || !self.mv_link)
		return;
	// Low field: only from the floor of the lift at rest to a step above it.
	entity field = self.mv_link;
	vector low = field.mins;
	vector high = field.maxs;
	low.z = self.mv_home.z + self.maxs.z;
	high.z = low.z + 8;
	setsize(field, low, high);
	setorigin(field, field.origin);
};

void() func_train =
{
	Key_Travel();
	self.mv_wait = 0;
	if (self.sounds == 1)
		Noise_Pair("plats/train1.wav", "plats/train2.wav");
	Train_Place();
};

// The way for trains, and for creatures on patrol.
void() path_corner =
{
	self.mv_wait = self.wait;
	Marker_Waypoint();
	Marker_Stop();
};

// A teleporter's far end that travels along a path.
void() misc_teleporttrain =
{
	self.mv_speed = self.speed;
	self.model = "progs/teleport.mdl";
	Asset_Model(self.model);
	Train_Place();
	self.solid = SOLID_NONE;                                // seen, but in nobody's way
	self.avelocity = '100 200 300';
	setorigin(self, self.origin);
	Teleport_Spot();
};

void() func_wall = { Wall_Place(); };

void() func_illusionary =
{
	self.angles = '0 0 0';
	Prop_Place();
};

// Solid once its episode has been won.
void() func_episodegate =
{
	if (serverflags & self.spawnflags & 15)
		Wall_Place();
	else
		Ent_Remove(self);
};

// Open only to whoever has won all four.
void() func_bossgate =
{
	if ((serverflags & 15) == 15)
		Ent_Remove(self);
	else
		Wall_Place();
};

// Most map compilers melt these into the world. Should one be
// left over, it is a wall or a picture of one.
void() func_group = { Wall_Place(); };
void() func_detail = { Wall_Place(); };
void() func_detail_wall = { Wall_Place(); };
void() func_detail_illusionary = { func_illusionary(); };
