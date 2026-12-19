// scenery.qc: lights, flames, background sound and odds and ends.

void(string path, float volume) Hum =
{
	Asset_Sound(path);
	ambientsound(self.origin, path, volume, ATT_STATIC);
};

void(string path, float volume) Background =
{
	self.sc_sound = path;
	self.sc_volume = volume;
	Ambient_Place();
};

void() ambient_drip = { Background("ambience/drip1.wav", 0.5); };
void() ambient_drone = { Background("ambience/drone6.wav", 0.5); };
void() ambient_comp_hum = { Background("ambience/comp1.wav", 1); };
void() ambient_flouro_buzz = { Background("ambience/buzz1.wav", 1); };
void() ambient_light_buzz = { Background("ambience/fl_hum1.wav", 0.5); };
void() ambient_suck_wind = { Background("ambience/suck1.wav", 1); };
void() ambient_swamp1 = { Background("ambience/swamp1.wav", 0.5); };
void() ambient_swamp2 = { Background("ambience/swamp2.wav", 0.5); };
void() ambient_thunder = { Background("ambience/thunder1.wav", 0.5); };

// ---- lights ----
// The map compiler has built the light in; only those with a
// name and a style of their own can be switched
void() light =
{
	self.sc_style = self.style;
	self.sc_off = self.spawnflags & 1;
	Light_Place();
};

void() light_fluoro = { Hum("ambience/fl_hum1.wav", 0.5); light(); };
void() light_fluorospark = { Hum("ambience/buzz1.wav", 0.5); light(); };

void(string path, float picture, string noise_path) Fixture =
{
	self.model = path;
	self.frame = picture;
	// a name means nothing to these, and without one they cost nothing
	self.targetname = "";
	if (noise_path)
		Hum(noise_path, 0.5);
	Prop_Place();
};

void() light_globe = { Fixture("progs/s_light.spr", 0, ""); };
void() light_torch_small_walltorch =
{
	Fixture("progs/flame.mdl", 0, "ambience/fire1.wav");
};
void() light_flame_large_yellow =
{
	Fixture("progs/flame2.mdl", 1, "ambience/fire1.wav");
};
void() light_flame_small_yellow =
{
	Fixture("progs/flame2.mdl", 0, "ambience/fire1.wav");
};
void() light_flame_small_white = { light_flame_small_yellow(); };

// How each numbered style moves, one letter a tenth of a second, a dark to z brightest,
// m the normal light. Written from what the map editor calls them.
void() Light_Styles =
{
	lightstyle(0, "m");
	lightstyle(1, "mnmlkmnommljmnmkonmm");          // flicker A
	lightstyle(2, "abdfhjlnprtvxyzzyxvtrpnljhfdba");  // slow, strong pulse
	lightstyle(3, "mmnnkkmmllnnhhmmoommllgg");      // candle A
	lightstyle(4, "maam");                          // fast strobe
	lightstyle(5, "jkllmmnooppqqppoonmmllkj");      // gentle pulse
	lightstyle(6, "nomkmnlomnkmomlnm");             // flicker B
	lightstyle(7, "mmmkmmhmmmnlmmmmjmmm");          // candle B
	lightstyle(8, "mnkmmflmmmamokmmnmmcmm");        // candle C
	lightstyle(9, "aaaaaaazzzzzzz");                // slow strobe
	lightstyle(10, "mmammmmamamm");                 // fluorescent flicker
	lightstyle(11, "ghijklmnoppoonmlkjihhg");       // slow pulse that never goes dark
	lightstyle(63, "a");                            // used by light compilers for tests
};

// ---- editor helpers ----
// only the light compiler aims at it
void() info_null = { Ent_Register(self); Ent_Remove(self); };
void() info_notnull =
{
	Ent_Register(self);
	self.think = __NULL__;
	self.nextthink = 0;
};

void() viewthing =
{
	self.model = asset_player_body;
	Prop_Place();
};

// A test of how many sounds go at once: each on a channel of its own.
const string din[7] = { "enforcer/pain1.wav", "enforcer/enfstop.wav",
	"enforcer/enfire.wav", "enforcer/sight4.wav", "enforcer/sight2.wav",
	"enforcer/sight3.wav", "enforcer/sight1.wav" };

void() Noisemaker_Din =
{
	for (float i = 0; i < 7; i += 1)
		Asset_Play(self, i + 1, din[i], ATT_NORMAL);
};

void() misc_noisemaker =
{
	Ent_Register(self);
	for (float i = 0; i < 7; i += 1)
		Asset_Sound(din[i]);
	Pulse_Start(self, 0.1, 0.5, 0, Noisemaker_Din);
};
