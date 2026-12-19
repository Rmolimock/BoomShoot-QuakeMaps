// finalboss.qc: the mother of them all. She does nothing, and nothing
// hurts her but someone who arrives inside her.
enum { FB_IDLE = 0, FB_SHAKE = 46 };
entity an_finalboss_idle; entity an_finalboss_end;

void(vector at) Finalboss_Scatter =                         // what is left of her
{
	for (float i = 0; i < 40; i += 1)
	{
		vector way = '0 0 1' * random();                    // up and to all sides
		way.x = random() * 2 - 1;
		way.y = random() * 2 - 1;
		entity e = Show_New(Asset_Pick(asset_gib_a, asset_gib_b, asset_gib_c, "", "",
			""), at + way * 80, MOVE_BOUNCE);
		e.velocity = way * 300 + '0 0 250';
		e.avelocity = '400 300 200' * way.x;
	}
};

// Her end is one animation, and what else there is to see and
// hear hangs on its pictures.
void() Finalboss_Farewell =             // whoever came is gone from inside her again
{
	Asset_Play(self, CH_VOICE, "misc/r_tele1.wav", ATT_NORMAL);
	Fx_Temp(TE_TELEPORT, self.origin);
};

void() Finalboss_Scream =
{
	Asset_Play(self, CH_VOICE, "boss2/death.wav", ATT_NORMAL);
};

void() Finalboss_Burst =
{
	Asset_Play(self, CH_VOICE, "boss2/pop2.wav", ATT_NORMAL);
	Finalboss_Scatter(self.origin);
	Level_ShowText("She is gone, and the pit is silent.\n\nWithout her the gates go dark,\none after another, and what came\nthrough them has nowhere to go back to.\n\nYou find your way up to the light.\n\nWell fought.", 3);
	Ent_Remove(self);
};

void() Finalboss_Setup =
{
	an_finalboss_idle = Anim_New(FB_IDLE, 46, 10, 0, AN_LOOP);
	entity a = an_finalboss_end = Anim_New(FB_IDLE, 31, 10, 0, 0);
	Anim_On(a, FB_IDLE + 10, FB_IDLE + 10, Finalboss_Farewell);
	a = a.an_next = Anim_New(FB_SHAKE, 15, 10, 0, 0);
	Anim_On(a, FB_SHAKE, FB_SHAKE, Finalboss_Scream);
	a = a.an_next = Anim_New(FB_SHAKE, 15, 10, 0, 0);
	a = a.an_next = Anim_New(FB_SHAKE, 20, 10, 0, 0);
	Anim_On(a, FB_SHAKE + 19, FB_SHAKE + 19, Finalboss_Burst);
};

void() Finalboss_Think = { Anim_Step(); };

float(entity attacker, float amount, float kind) Finalboss_Filter =
{
	return (kind & DMG_ARRIVE) ? amount : 0;
};

void(entity attacker, float kind) Finalboss_Death =
{
	Level_CountKill();
	Signal_Fire(self, attacker);
	if (level_phase != LEVEL_PLAY || !player)
		return;
	// the game ends here, and begins again with all the gates shut
	level_next = "start";
	serverflags = 0;
	Level_LookOn(player);
	Level_ShowText("", 0);
	// nobody skips this. Her last picture brings the words, and the keys back
	level_continue_at = time + 60;
	Anim_Play(self, an_finalboss_end);
};

void() Finalboss_Settle =
{
	setsize(self, '-160 -128 -24', '160 128 256');
	setorigin(self, self.origin);
	self.solid = SOLID_CREATURE;
	self.takedamage = HURT_YES;
	droptofloor();
	self.think = Finalboss_Think;
	Anim_Play(self, an_finalboss_idle);
};

void() monster_oldone =
{
	Ent_Register(self);
	Finalboss_Setup();
	Asset_Model("progs/oldone.mdl");
	Asset_Sound("boss2/death.wav"); Asset_Sound("boss2/pop2.wav");
	Asset_Sound("misc/r_tele1.wav");
	Asset_SetModel(self, "progs/oldone.mdl");
	self.health = 1000;
	self.push_scale = -1;
	self.on_filter = Finalboss_Filter;
	self.on_death = Finalboss_Death;
	Level_AddCreatures(1);
	Ent_OnSettle(Finalboss_Settle);
};
