// levels.qc: where a level begins, where it ends, and what carries over.

void() info_player_start = { Marker_Start(); };
void() testplayerstart = { Marker_Start(); };

// Back from an episode: the start map has a place of its own for that.
void() info_player_start2 =
{
	self.lv_trophy = 15;
	Marker_Start();
};

// Starts for several players. One of them serves if the map has no other.
void() Start_Spare =
{
	if (!level_starts)
		Marker_Start();
};
void() info_player_deathmatch = { Ent_OnSettle(Start_Spare); };
void() info_player_coop = { Ent_OnSettle(Start_Spare); };

void() info_intermission =
{
	self.angles = self.mangle;
	Marker_Camera();
};

// Skill is read when the next level loads.
void() Skill_Touch =
{
	if (Zone_Admits(other))
		cvar_set("skill", self.message);
};

void() trigger_setskill =
{
	Ent_Register(self);
	Zone_Init();
	self.zn_gap = tune_zone_gap;
	self.touch = Skill_Touch;
};

// The last level of an episode leads back to the start, with a few words
// on the way. They are ours, not the game's.
string() Level_LastWords =
{
	switch (mapname)
	{
	case "e1m7": return "The thing in the lava is gone,\nand its rune is yours.\n\nBeyond the next gate it is darker still.";
	case "e2m6": return "The castle is quiet behind you.\nThe second source of their power is broken.\n\nThe other gates are waiting.";
	case "e3m6": return "What ruled these halls rules nothing now.\nYou carry the rune out into the open.\n\nIt is not over.";
	case "e4m7": return "The last of the elder places has fallen.\n\nBring the four runes together,\nand see what opens.";
	}
	return "";
};

void() trigger_changelevel =
{
	Key_Wiring();
	self.lv_map = self.map;
	self.lv_direct = self.spawnflags & 1;
	if (self.map == "start")
		self.lv_endtext = Level_LastWords();
	ZoneExit_Place();
};

// The start map hands out a new beginning; runes are kept elsewhere.
__wrap void() Carry_Load =
{
	if (mapname == "start")
		Carry_Fresh();
	prior();
};

// Key 9 also takes the rocket launcher in hand.
__wrap void(float n) Player_Impulse =
{
	prior(n);
	if (n == 9)
		Weapon_Select(self, wpn_launcher);
};

__wrap void() worldspawn =
{
	world_theme = self.worldtype;
	prior();
	Light_Styles();
};
