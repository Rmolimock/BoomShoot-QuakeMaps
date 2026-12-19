// volumes.qc: triggers, teleporters and the logic between them.

// Keys of the triggers a visitor sets off. Returns nothing; the caller places it.
void() Volume_Keys =
{
	Key_Wiring();
	Key_Chime();
	self.zn_gap = self.wait;
	if (self.spawnflags & 1)
		self.zn_flags |= ZN_OFF;                // works by name alone
	if (self.health > 0)
		self.zn_flags |= ZN_DAMAGE;
	if (self.angles)
		self.zn_flags |= ZN_FACING;             // notices only those who look that way
};

void() trigger_multiple =
{
	Volume_Keys();
	Zone_Place();
};

void() trigger_once =
{
	Volume_Keys();
	self.zn_gap = -1;
	Zone_Place();
};

void() trigger_secret =
{
	if (!self.sounds)
		self.sounds = 1;
	Volume_Keys();
	ZoneSecret_Place();
};

// With the full game this is an ordinary trigger that works
// once. Without it, only the message is for you.
void() Volume_Refuse =
{
	if (time < self.dr_told_at || !(other.flags & FL_CLIENT) || !Is_Alive(other)
		|| level_phase != LEVEL_PLAY)
		return;
	self.dr_told_at = time + tune_touch_gap;
	Fx_Tell(other, self.message);
	if (self.message)
		Asset_Play(other, CH_ITEM, asset_snd_message, ATT_NORMAL);
};

void() trigger_onlyregistered =
{
	Volume_Keys();
	self.zn_gap = -1;
	if (cvar("registered"))
	{
		self.message = "";
		Zone_Place();
		return;
	}
	Ent_Register(self);
	Zone_Init();
	self.touch = Volume_Refuse;
};

void() trigger_relay =
{
	Key_Wiring();
	Key_Chime();
	Relay_Place();
};

void() trigger_counter =
{
	Key_Wiring();
	Key_Chime();
	self.rl_count = self.count;
	self.rl_quiet = self.spawnflags & 1;
	Counter_Place();
};

void() trigger_teleport =
{
	Key_Wiring();
	if (self.spawnflags & 1)
		self.zn_flags |= ZN_PLAYER;
	// until its name is called, and then only for a moment
	if (self.targetname)
		self.zn_flags |= ZN_OFF;
	self.angles = '0 0 0';
	Teleport_Place();
	if (self.spawnflags & 2)
		return;
	Asset_Sound("ambience/hum1.wav");
	ambientsound(CENTER(self), "ambience/hum1.wav", 0.5, ATT_STATIC);
};

void() info_teleport_destination = { Teleport_Spot(); };

void() trigger_push =
{
	self.zn_amount = self.speed * 10;
	self.zn_gap = (self.spawnflags & 1) ? -1 : 0;
	self.sig_sound = "ambience/windfly.wav";
	ZonePush_Place();
};

void() trigger_hurt =
{
	self.zn_amount = self.dmg;
	ZoneHurt_Place();
};

void() trigger_monsterjump =
{
	self.zn_amount = self.speed;
	self.zn_lift = self.height;
	ZoneLeap_Place();
};
