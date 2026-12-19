// scrag.qc: flies; two spikes to an attack, one from each hand.
entity def_scrag;
enum { SC_HOVER = 0, SC_FLY = 15, SC_THROW = 29, SC_PAIN = 42, SC_DEATH = 46 };
// there and back
float(float i) Scrag_ThrowFrame = { return SC_THROW + (i < 6 ? i : 10 - i); };

// the same model frames pass twice, so the picture is asked, not the frame
void() Scrag_Throw =
{
	if (self.anim_at != 3 && self.anim_at != 8)
		return;
	entity s = self.cr_attack.at_shot;
	makevectors(self.angles);
	vector from = self.origin + v_right * (self.anim_at == 3 ? 14 : -14) + '0 0 30';
	self.effects |= GLOW_FLASH;
	Shot_Launch(s, self, from, Shot_Aim(s, from, self.enemy, 0));
};

void() Make_Scrag =
{
	if (def_scrag)
		return;
	entity d = def_scrag =
		Beast_New("scrag", "progs/wizard.mdl", "progs/h_wizard.mdl", 80, 41,
		TRIBE_SCRAG);
	d.cd_loco = loco_fly; d.cd_turn = 100; d.fl_hover = 35; d.fl_climb = 80;
	d.cd_keep = 400; d.cd_back_off = -1;
	d.cd_flinch = 60;
	d.cd_an_stand = Anim_New(SC_HOVER, 8, 10, 0, AN_LOOP);
	d.cd_an_walk = d.cd_an_circle = Anim_New(SC_HOVER, 8, 10, 8, AN_LOOP);
	d.cd_an_run = Anim_New(SC_FLY, 14, 10, 16, AN_LOOP);
	d.cd_an_flinch = Anim_New(SC_PAIN, 4, 10, 0, 0);
	d.cd_an_die = Anim_New(SC_DEATH, 8, 10, 0, 0); d.cd_an_die.an_clear = 3;
	d.cd_snd_see = "wizard/wsight.wav"; d.cd_snd_idle = "wizard/widle1.wav";
	d.cd_snd_hurt = "wizard/wpain.wav"; d.cd_snd_die = "wizard/wdeath.wav";

	entity s = Def_New("wizspike");
	s.sh_model = "progs/w_spike.mdl"; s.sh_speed = 600; s.sh_damage = 9;
	s.sh_impact = TE_ACID; s.sh_snd_hit = "wizard/hit.wav";
	entity a = Anim_New(SC_THROW, 10, 10, 0, 0); a.an_frame_fn = Scrag_ThrowFrame;
	Anim_On(a, SC_THROW, SC_THROW + 5, Attack_Do);
	entity at = Attack_Add(d, Scrag_Throw, a, 0, 1000, 0.5);
	at.at_shot = s; at.at_snd_start = "wizard/wattack.wav";
	at.at_rest = 1.9;
};
void() monster_wizard = { Make_Scrag(); Beast_Place(def_scrag, 1); };
