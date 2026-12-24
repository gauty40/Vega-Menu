#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\common\ai\ai_utility;
#using scripts\common\shared_func_utility;
#using scripts\common\weapon;
#using scripts\mp\common\utility\weapon;
#using scripts\mp\weapons;
#using scripts\mp\currency;
#using scripts\mp\purchasemenu;
#using scripts\mp\ammomods\ammo_mod;
#using scripts\mp\common\utility\lui_game_event_aggregator;

#namespace zm_vega_thunderwall;

autoexec vtw_init()
{
    level thread vtw_mode_gate();
}

function vtw_mode_gate()
{
    level.vtw_mw = 0;
    while (!isdefined(level.gametype) && level.vtw_mw < 200)
    {
        level.vtw_mw = level.vtw_mw + 1;
        waitframe();
    }
    level.vtw_mode = level.gametype;
    if (!isdefined(level.vtw_mode) || !isstring(level.vtw_mode))
    {
        level.vtw_mode = getdvar(@"g_gametype", "zm");
    }
    if (isstring(level.vtw_mode) && level.vtw_mode.size >= 2 && getsubstr(level.vtw_mode, 0, 2) != "zm")
    {
        return;
    }
    level callback::add(#"player_spawned", &vtw_on_spawned);
}

function vtw_on_spawned(params)
{
    if (isdefined(level.vtw_started))
    {
        return;
    }
    level.vtw_started = 1;
    level thread vtw_boot();
}

function vtw_boot()
{
    level endon(#"game_ended");
    setdvar(@"vega_tw_fx", "6");
    setdvar(@"vega_tw_proc", "0.15");
    setdvar(@"vega_tw_proc_elite", "0.03");
    setdvar(@"vega_tw_cooldown", "40");
    setdvar(@"vega_tw_cooldown_global", "5");
    setdvar(@"vega_tw_range", "350");
    setdvar(@"vega_tw_cone", "30");
    setdvar(@"vega_tw_elite_mult", "3");
    vtw_tuning();
    level.vtw_until = gettime() + 30000;
    while (!isdefined(level.ammo_mods) && gettime() < level.vtw_until)
    {
        wait 0.5;
    }
    if (!istrue(level.ammo_mods_in_use) || !isdefined(level.ammo_mods))
    {
        return;
    }
    level._effect["vtw_wave"] = loadfxasset("vfx_t10_gameplay_zm_weapons_perk_shatterblast_lvl0_explo_100_units");
    level.vtw_code = 7700;
    lui_game_event_aggregator::registeronluieventcallback(&vtw_lui, "craft_purchase");
    level.vtw_ready = 1;
}

function vtw_register()
{
    if (isdefined(level.ammo_mods["thunderwall"]))
    {
        return 1;
    }
    if (!istrue(level.ammo_mods_in_use))
    {
        return 0;
    }
    level.vtw_fbi = "none";
    level.vtw_fbs = "none";
    if (isdefined(level.ammo_mods["shatterblast"]))
    {
        if (isstring(level.ammo_mods["shatterblast"].damage_feedback_icon))
        {
            level.vtw_fbi = level.ammo_mods["shatterblast"].damage_feedback_icon;
        }
        if (isstring(level.ammo_mods["shatterblast"].damage_feedback_sound))
        {
            level.vtw_fbs = level.ammo_mods["shatterblast"].damage_feedback_sound;
        }
    }
    vtw_tuning();
    ammo_mod::register_ammo_mod("thunderwall", 9, level.vtw_p, level.vtw_pe, 0, level.vtw_cd, level.vtw_cdg, 1, &vtw_proc, level.vtw_fbi, level.vtw_fbs, &vtw_can_proc, "none");
    return isdefined(level.ammo_mods["thunderwall"]);
}

function vtw_tuning()
{
    level.vtw_p = clamp(getdvarfloat(@"vega_tw_proc", 0.15), 0, 1);
    level.vtw_pe = clamp(getdvarfloat(@"vega_tw_proc_elite", 0.03), 0, 1);
    level.vtw_cd = clamp(getdvarfloat(@"vega_tw_cooldown", 40), 0, 600);
    level.vtw_cdg = clamp(getdvarfloat(@"vega_tw_cooldown_global", 5), 0, 600);
    level.vtw_full = clamp(getdvarfloat(@"vega_tw_range", 350), 50, 2000);
    level.vtw_cone = clamp(getdvarfloat(@"vega_tw_cone", 30), 5, 80);
    level.vtw_emult = clamp(getdvarfloat(@"vega_tw_elite_mult", 3), 0, 100);
    if (isdefined(level.ammo_mods) && isdefined(level.ammo_mods["thunderwall"]))
    {
        level.ammo_mods["thunderwall"].percentage = level.vtw_p;
        level.ammo_mods["thunderwall"].special_percentage = level.vtw_pe;
        level.ammo_mods["thunderwall"].cooldown_time_attacker = level.vtw_cd;
        level.ammo_mods["thunderwall"].cooldown_time_global = level.vtw_cdg;
    }
}

function vtw_price()
{
    if (isdefined(level.vtw_cost))
    {
        return;
    }
    level.vtw_cost = 500;
    level.vtw_cur = "salvage";
    level.vtw_k = 1;
    while (level.vtw_k <= 60)
    {
        level.vtw_it = purchasemenu::create_item_struct(#"arsenal", level.vtw_k);
        if (isdefined(level.vtw_it) && isdefined(level.vtw_it.itemref) && level.vtw_it.itemref == "shatterblast")
        {
            if (isdefined(level.vtw_it.cost))
            {
                level.vtw_cost = level.vtw_it.cost;
            }
            if (isdefined(level.vtw_it.currency))
            {
                level.vtw_cur = level.vtw_it.currency;
            }
            level.vtw_snd = level.vtw_it.soundpurchase;
            level.vtw_deny = level.vtw_it.soundpurchasedeny;
            return;
        }
        level.vtw_k = level.vtw_k + 1;
    }
}

function vtw_lui(channel, val)
{
    self.vtw_val = val;
    if (!isdefined(self.vtw_val) || !isplayer(self))
    {
        return;
    }
    self.vtw_val = int(self.vtw_val) - level.vtw_code;
    if (self.vtw_val < 0 || self.vtw_val > 63)
    {
        return;
    }
    if (!isdefined(self.s_arsenal_machine))
    {
        return;
    }
    self.vtw_major = int(self.vtw_val / 4) % 4;
    self.vtw_minor = self.vtw_val % 4;
    self.vtw_minor2 = int(self.vtw_val / 16);
    vtw_price();
    self.vtw_resp = vtw_craft();
    if (self.vtw_resp == 1)
    {
        if (isdefined(level.vtw_snd))
        {
            self playsoundtoplayer(level.vtw_snd, self);
        }
        if (isdefined(self.s_arsenal_machine) && isdefined(self.s_arsenal_machine.mdl_arsenal))
        {
            self.s_arsenal_machine.mdl_arsenal setscriptablepartstate("anim", "weapon_upgrade");
            self.s_arsenal_machine.mdl_arsenal setscriptablepartstate("audio_purchase", "ammomod");
        }
    }
    else if (self.vtw_resp == 3 && isdefined(level.vtw_deny))
    {
        self playsoundtoplayer(level.vtw_deny, self);
    }
    self thread purchasemenu::function_93f934ea2f1c06f8(self.vtw_resp);
}

function vtw_craft()
{
    if (istrue(level.bv_orrery))
    {
        return 4;
    }
    if (!self currency::can_afford(level.vtw_cur, level.vtw_cost))
    {
        return 3;
    }
    self.vtw_gun = self getcurrentweapon();
    if (!isdefined(self.vtw_gun))
    {
        return 4;
    }
    self.vtw_has = self ammo_mod::get_ammo_mod_name(self.vtw_gun);
    if (isdefined(self.vtw_has) && self.vtw_has == "thunderwall")
    {
        return 4;
    }
    if (!ammo_mod::can_get_ammo_mod(self.vtw_gun))
    {
        return 4;
    }
    if (!vtw_register())
    {
        return 4;
    }
    self ammo_mod::add_ammo_mod_to_weapon(self.vtw_gun, "thunderwall");
    self.vtw_params = spawnstruct();
    self.vtw_params.item = "thunderwall";
    self.vtw_params.currency = level.vtw_cur;
    self.vtw_params.cost = level.vtw_cost;
    self callback::callback("arsenal_craft_ammo_mod", self.vtw_params);
    self currency::sub_currency_amount(level.vtw_cur, level.vtw_cost);
    return 1;
}

function vtw_can_proc()
{
    return isalive(self);
}

function vtw_proc(result_params)
{
    self.vtw_rp = result_params;
    if (!isdefined(self.vtw_rp) || !isplayer(self.vtw_rp.attacker))
    {
        return;
    }
    vtw_tuning();
    self.vtw_rp.attacker thread vtw_blast(self.vtw_rp.sweapon);
}

function vtw_blast(weapon)
{
    level endon(#"game_ended");
    self endon(#"disconnect");
    if (isdefined(self.vtw_busy) && gettime() < self.vtw_busy)
    {
        return;
    }
    self.vtw_weap = weapon;
    self.vtw_maj = 0;
    if (isdefined(self.vtw_major))
    {
        self.vtw_maj = self.vtw_major;
    }
    self.vtw_min = 0;
    if (isdefined(self.vtw_minor))
    {
        self.vtw_min = self.vtw_minor;
    }
    self.vtw_min2 = 0;
    if (isdefined(self.vtw_minor2))
    {
        self.vtw_min2 = self.vtw_minor2;
    }
    self.vtw_busy = gettime() + 500;
    if (self.vtw_maj == 2)
    {
        self.vtw_busy = gettime() + 1600;
    }
    else if (self.vtw_maj == 3)
    {
        self.vtw_busy = gettime() + 1500;
    }
    self.vtw_full = level.vtw_full;
    self.vtw_deg = level.vtw_cone;
    if (self.vtw_min == 1 || self.vtw_min2 == 1)
    {
        self.vtw_deg = self.vtw_deg + 15;
    }
    self.vtw_cos = cos(self.vtw_deg);
    self.vtw_bd = 0;
    if (self.vtw_min == 3 || self.vtw_min2 == 3)
    {
        vtw_steady_gale();
    }
    vtw_aim();
    vtw_new_wave();
    if (self.vtw_maj == 3)
    {
        self.vtw_full = self.vtw_full * 1.5;
        self thread vtw_wave_fx(self.vtw_from + (0, 0, 50), self.vtw_face, self.vtw_full, 0.25);
        self.vtw_ps = 1;
        while (self.vtw_ps <= 10)
        {
            vtw_wave(self.vtw_full * self.vtw_ps / 10);
            self.vtw_ps = self.vtw_ps + 1;
            wait 0.1;
        }
        return;
    }
    self thread vtw_wave_fx(self.vtw_from + (0, 0, 50), self.vtw_face, self.vtw_full, 0.05);
    vtw_wave(self.vtw_full);
    if (self.vtw_maj == 2)
    {
        wait 1;
        if (!isalive(self))
        {
            return;
        }
        vtw_aim();
        vtw_new_wave();
        self thread vtw_wave_fx(self.vtw_from + (0, 0, 50), self.vtw_face, self.vtw_full / 2, 0.05);
        vtw_wave(self.vtw_full / 2);
    }
}

function vtw_aim()
{
    self.vtw_view = anglestoforward(self getplayerangles());
    self.vtw_face = vectornormalize((self.vtw_view[0], self.vtw_view[1], 0));
    self.vtw_from = self.origin;
}

function vtw_new_wave()
{
    if (!isdefined(level.vtw_seq))
    {
        level.vtw_seq = 0;
    }
    level.vtw_seq = level.vtw_seq + 1;
    self.vtw_wid = level.vtw_seq;
}

function vtw_wave(range)
{
    self.vtw_range = range;
    self.vtw_ais = getaiarrayinradius(self.vtw_from, self.vtw_range);
    self.vtw_i = 0;
    self.vtw_hits = 0;
    while (isdefined(self.vtw_ais) && self.vtw_i < self.vtw_ais.size)
    {
        self.vtw_ai = self.vtw_ais[self.vtw_i];
        self.vtw_i = self.vtw_i + 1;
        if (vtw_in_wave(self.vtw_ai))
        {
            self.vtw_ai.vtw_wid = self.vtw_wid;
            self.vtw_ai vtw_hit(self, self.vtw_weap, self.vtw_flat, self.vtw_full, self.vtw_push);
            self.vtw_hits = self.vtw_hits + 1;
            if (self.vtw_hits % 6 == 0)
            {
                waitframe();
            }
        }
    }
}

function vtw_in_wave(ai)
{
    self.vtw_cand = ai;
    if (!isdefined(self.vtw_cand) || !isalive(self.vtw_cand) || self.vtw_cand.team == self.team)
    {
        return 0;
    }
    if (isdefined(self.vtw_cand.vtw_wid) && self.vtw_cand.vtw_wid == self.vtw_wid)
    {
        return 0;
    }
    if (!vtw_may_hurt(self.vtw_cand))
    {
        return 0;
    }
    self.vtw_off = self.vtw_cand.origin - self.vtw_from;
    if (abs(self.vtw_off[2]) > 160)
    {
        return 0;
    }
    self.vtw_flatv = (self.vtw_off[0], self.vtw_off[1], 0);
    self.vtw_flat = length(self.vtw_flatv);
    self.vtw_push = self.vtw_face;
    if (self.vtw_flat > 24)
    {
        self.vtw_to = vectornormalize(self.vtw_flatv);
        if (vectordot(self.vtw_to, self.vtw_face) < self.vtw_cos)
        {
            return 0;
        }
        self.vtw_push = vectornormalize(self.vtw_to + self.vtw_face);
    }
    return 1;
}

function vtw_may_hurt(ai)
{
    self.vtw_mh = ai;
    if (isdefined(self.vtw_mh.aicategory) && (self.vtw_mh.aicategory == "hvt" || self.vtw_mh.aicategory == "boss"))
    {
        return 0;
    }
    if (utility::issharedfuncdefined(#"zm", #"hash_8e5cbc74839b479b"))
    {
        if (!level [[ utility::getsharedfunc(#"zm", #"hash_8e5cbc74839b479b") ]](self, self.vtw_mh))
        {
            return 0;
        }
    }
    return 1;
}

function vtw_hit(attacker, weapon, flat_dist, range, push_dir)
{
    self.vtw_by = attacker;
    self.vtw_w = weapon;
    self.vtw_dist = flat_dist;
    self.vtw_rng = range;
    self.vtw_dir = push_dir;
    self.vtw_tier = ai_utility::get_ai_tier();
    if (self.vtw_tier <= 1)
    {
        self.vtw_dmg = self.health + 666;
    }
    else
    {
        self.vtw_mult = level.vtw_emult;
        if (self.vtw_by.vtw_min == 2 || self.vtw_by.vtw_min2 == 2)
        {
            self.vtw_mult = self.vtw_mult * 2;
        }
        self.vtw_rd = shared_func_utility::getroundnumberdifficultysharedfunc(self.origin);
        self.vtw_base = shared_func_utility::function_870440d8340968c0("zombie_base", self.vtw_rd);
        if (!isdefined(self.vtw_base))
        {
            self.vtw_base = self.maxhealth / 12;
        }
        self.vtw_dmg = int(self.vtw_base * self.vtw_mult + 0.5);
    }
    if (self.vtw_dmg < 1)
    {
        return;
    }
    self dodamage(self.vtw_dmg, self.vtw_by.origin, self.vtw_by, self.vtw_by, "MOD_UNKNOWN", self.vtw_w, "torso_upper", undefined, 1610678272);
    if (!isdefined(self))
    {
        return;
    }
    if (!isalive(self))
    {
        self.vtw_bdby = undefined;
        if (self.vtw_by.vtw_maj == 1 && self.vtw_by.vtw_bd < 8)
        {
            self.vtw_by.vtw_bd = self.vtw_by.vtw_bd + 1;
            self.vtw_bdby = self.vtw_by;
        }
        self thread vtw_fling(self.vtw_dir, self.vtw_dist, self.vtw_rng);
    }
}

function vtw_backdraft()
{
    level endon(#"game_ended");
    wait 0.7;
    if (!isdefined(self.corpse) || !isdefined(self.by) || !isplayer(self.by))
    {
        return;
    }
    self.pos = self.corpse.origin;
    vtw_play_fx(self.pos, undefined, self.by);
    self.ais = getaiarrayinradius(self.pos, 100);
    self.i = 0;
    while (isdefined(self.ais) && self.i < self.ais.size)
    {
        self.ai = self.ais[self.i];
        self.i = self.i + 1;
        if (isdefined(self.ai) && isalive(self.ai) && self.ai.team != self.by.team && self.by vtw_may_hurt(self.ai))
        {
            self.tier = self.ai ai_utility::get_ai_tier();
            self.pct = 0.5;
            if (self.tier > 1)
            {
                if (isdefined(self.ai.vtw_bdwid) && self.ai.vtw_bdwid == self.wid)
                {
                    continue;
                }
                self.ai.vtw_bdwid = self.wid;
                self.pct = 0.05;
            }
            self.dmg = int(self.ai.maxhealth * self.pct);
            if (self.dmg >= 1)
            {
                self.ai dodamage(self.dmg, self.pos, self.by, self.by, "MOD_UNKNOWN", self.w, "torso_upper", undefined, 1610678272);
            }
        }
    }
}

function vtw_steady_gale()
{
    if (isdefined(self.ammo_mod_cooldown_start))
    {
        self.ammo_mod_cooldown_start["thunderwall"] = gettime() / 1000 - level.vtw_cd * 0.3;
    }
}

function vtw_fling(push_dir, flat_dist, range)
{
    self.vtw_fdir = push_dir;
    self.vtw_fdist = flat_dist;
    self.vtw_frng = range;
    self.vtw_corpse = self getcorpseentity();
    if (!isdefined(self.vtw_corpse))
    {
        waitframe();
        if (!isdefined(self))
        {
            return;
        }
        self.vtw_corpse = self getcorpseentity();
        if (!isdefined(self.vtw_corpse))
        {
            return;
        }
    }
    self.vtw_close = clamp(1 - self.vtw_fdist / self.vtw_frng, 0, 1);
    self.vtw_pow = 4500 + 3000 * self.vtw_close;
    self.vtw_lift = 2200 + 1500 * self.vtw_close;
    self.vtw_launch = (clamp(self.vtw_fdir[0] * self.vtw_pow, -8000, 8000), clamp(self.vtw_fdir[1] * self.vtw_pow, -8000, 8000), clamp(self.vtw_lift, 0, 4000));
    self.vtw_locs = ["head", "left_arm_upper", "right_arm_upper", "left_leg_upper", "right_leg_upper"];
    self.vtw_corpse startragdollfromimpact(self.vtw_locs[randomint(self.vtw_locs.size)], self.vtw_launch);
    if (isdefined(self.vtw_bdby))
    {
        self.vtw_bds = spawnstruct();
        self.vtw_bds.corpse = self.vtw_corpse;
        self.vtw_bds.by = self.vtw_bdby;
        self.vtw_bds.w = self.vtw_w;
        self.vtw_bds.wid = self.vtw_wid;
        self.vtw_bds thread vtw_backdraft();
    }
}

function vtw_wave_fx(start, facing, range, gap)
{
    self endon(#"disconnect");
    self.vtw_fxfrom = start;
    self.vtw_fxdir = facing;
    self.vtw_fxrng = range;
    self.vtw_fxgap = gap;
    self.vtw_step = 1;
    while (self.vtw_step <= 3)
    {
        vtw_play_fx(self.vtw_fxfrom + self.vtw_fxdir * (self.vtw_fxrng * self.vtw_step / 4), self.vtw_fxdir, self);
        self.vtw_step = self.vtw_step + 1;
        wait self.vtw_fxgap;
    }
}

function vtw_fx()
{
    level.vtw_fxn = getdvarint(@"vega_tw_fx", 6);
    level.vtw_fxk = "vtw_wave";
    if (level.vtw_fxn == 1 || level.vtw_fxn == 6)
    {
        level.vtw_fxk = "frost_blast_aoe";
    }
    if (level.vtw_fxn == 2)
    {
        level.vtw_fxk = "frost_blast_cast";
    }
    if (level.vtw_fxn == 3)
    {
        level.vtw_fxk = "bank_vault_blast";
        if (!isdefined(level._effect[level.vtw_fxk]))
        {
            level.vtw_fxk = "generator_blast";
        }
    }
    if (level.vtw_fxn == 4)
    {
        level.vtw_fxk = "flash_freeze_shatter_fx";
    }
    if (!isdefined(level._effect[level.vtw_fxk]))
    {
        level.vtw_fxk = "vtw_wave";
    }
    return level._effect[level.vtw_fxk];
}

function vtw_play_fx(pos, dir, owner)
{
    level.vtw_fxpos = pos;
    level.vtw_fxd = dir;
    level.vtw_fxo = owner;
    if (getdvarint(@"vega_tw_fx", 6) == 6 && isdefined(level.vtw_fxo) && isplayer(level.vtw_fxo) && vtw_emp_ready())
    {
        level.vtw_fxo thread vtw_emp(level.vtw_fxpos);
        return;
    }
    level.vtw_fxid = vtw_fx();
    if (!isdefined(level.vtw_fxid) || !isdefined(level.vtw_fxpos))
    {
        return;
    }
    level.vtw_fxent = spawn("script_model", level.vtw_fxpos);
    if (!isdefined(level.vtw_fxent))
    {
        return;
    }
    level.vtw_fxent.vtw_fx_id = level.vtw_fxid;
    level.vtw_fxent.vtw_fxe_dir = level.vtw_fxd;
    level.vtw_fxent thread vtw_fx_ent();
}

function vtw_fx_ent()
{
    self setmodel("tag_origin");
    if (isdefined(self.vtw_fxe_dir))
    {
        self.angles = vectortoangles(self.vtw_fxe_dir);
    }
    waitframe();
    if (isdefined(self) && isdefined(self.vtw_fx_id))
    {
        playfxontag(self.vtw_fx_id, self, "tag_origin");
    }
    wait 2;
    if (isdefined(self))
    {
        self delete();
    }
}

function vtw_emp_ready()
{
    if (!isdefined(level.vtw_empok))
    {
        level.vtw_empok = 0;
        level.vtw_empw = weapon::buildweapon("sat_emp_grenade_timir_mp");
        if (isdefined(level.vtw_empw) && !isnullweapon(level.vtw_empw))
        {
            level.vtw_empok = 1;
        }
    }
    return level.vtw_empok;
}

function vtw_emp(pos)
{
    self.vtw_emppos = pos;
    self.vtw_g = weapon::_launchgrenade(level.vtw_empw, self.vtw_emppos, (0, 0, 0));
    if (!isdefined(self.vtw_g))
    {
        return;
    }
    weapons::grenadeinitialize(self.vtw_g, level.vtw_empw);
    self.vtw_g.trophy_system_should_ignore = 1;
    self.vtw_g thread vtw_emp_pop();
}

function vtw_emp_pop()
{
    self endon(#"death");
    waitframe();
    if (isdefined(self))
    {
        self detonate();
    }
}

