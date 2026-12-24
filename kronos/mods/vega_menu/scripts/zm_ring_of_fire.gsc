#using scripts\common\ai\aitypes\shared\zombie\zombie_utils;
#using scripts\common\callbacks;
#using scripts\common\values;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\common\status_effects\effect_slow;
#using scripts\common\status_effects\effect_burn;
#using scripts\mp\common\utility\perk;
#using scripts\common\utility;
#using scripts\mp\common\field_upgrades\field_upgrades;
#using scripts\mp\common\perks\perkpackage;
#using scripts\mp\supers;
#namespace zm_ring_of_fire;
autoexec zm_rof_autoexec()
{
    if ( issubstr( ";" + getdvar( "kronos_bo6_var", "" ), ";vegarof=0;" ) ) return;
    setdvar( @"bo7_rof_server_ready", "0" );
    level.zm_rof_standin = "super_boba";
    level.zm_rof_charge_like = "super_tesla_storm";
    level.zm_rof_wand_fx = "wand_on_ts";
    level.zm_rof_rings = [];
    level callback::add( #"player_spawned", &zm_rof_watch_start );
    level callback::add( #"hash_79b197636e7199f", &zm_rof_after_save_restore );
    level thread zm_rof_early();
    level thread zm_rof_init();
    level thread zm_rof_watch_all();
    level thread zm_rof_slow_loop();
    level thread zm_rof_setup_hooks();
    level thread zm_rof_screen_cleanup_on_end();
}
function zm_rof_duration()
{
    return 15;
}
function zm_rof_radius()
{
    return 250;
}
function zm_rof_edge_sink()
{
    return 12;
}
function zm_rof_damage_multiplier()
{
    return 2;
}
function zm_rof_slow_scale()
{
    return 0.4;
}
function zm_rof_setup_hooks()
{
    level endon( #"game_ended" );
    level utility::flag_wait_all( "StartGameTypeCallbackFinished", "zombie_perks_init_complete" );
    zombie_utils::register_zombie_agent_damage_callback( &zm_rof_on_zombie_damage );
    level thread zm_rof_load_effect( "rof_screen_fire", "vfx_sat_gameplay_zm_weapons_fld_wf_wild_fire_circle_base_loop_1p" );
    level thread zm_rof_load_effect( "rof_floor", "vfx_sat_gameplay_zm_weapons_fld_wf_wild_fire_circle_base_ground_ch01" );
    level thread zm_rof_load_effect( "rof_napalm", "vfx_t10_core_strk_napalm_fire_ground_med_1" );
    level.zm_rof_edge_names = [
        "vfx_sat_scarab_usurped_power_fireball_projectile_purple",
        "vfx_sat_zm_weapons_fireworks_fire_wheel_purple"
    ];
    for ( level.zm_rof_edge_i = 0; level.zm_rof_edge_i < level.zm_rof_edge_names.size; level.zm_rof_edge_i++ )
    {
        level thread zm_rof_load_effect( "rof_edge_" + level.zm_rof_edge_i, level.zm_rof_edge_names[ level.zm_rof_edge_i ] );
    }
}
function zm_rof_load_effect( key, name )
{
    level._effect[ key ] = loadfxasset( name );
}
function zm_rof_early()
{
    level endon( #"game_ended" );
    for ( i = 0; i < 1200; i++ )
    {
        if ( isdefined( level.superglobals ) && isdefined( level.superglobals.staticsuperdata ) )
        {
            zm_rof_take_over();
        }
        zm_rof_leave_blood_burner();
        waitframe();
    }
}
function zm_rof_init()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "supers_initialized" );
    wait 2;
    for ( i = 0; i < 10; i++ )
    {
        zm_rof_take_over();
        wait 3;
    }
}
function zm_rof_leave_blood_burner()
{
    if ( !isarray( level.zm_bb_standins ) )
    {
        return;
    }
    b_found = 0;
    foreach ( ref in level.zm_bb_standins )
    {
        if ( ref == level.zm_rof_standin )
        {
            b_found = 1;
        }
    }
    if ( !b_found )
    {
        return;
    }
    a_keep = [];
    foreach ( ref in level.zm_bb_standins )
    {
        if ( ref != level.zm_rof_standin )
        {
            a_keep[ a_keep.size ] = ref;
        }
    }
    level.zm_bb_standins = a_keep;
}
function zm_rof_take_over()
{
    if ( !isdefined( level.superglobals ) || !isdefined( level.superglobals.staticsuperdata ) )
    {
        return;
    }
    sd = level.superglobals.staticsuperdata[ level.zm_rof_standin ];
    if ( !isdefined( sd ) )
    {
        return;
    }
    zm_rof_patch( sd );
}
function zm_rof_patch( sd )
{
    sd.setfunc = undefined;
    sd.unsetfunc = undefined;
    sd.ongivefunc = undefined;
    sd.beginusefunc = &zm_rof_fu_begin;
    sd.endusefunc = &zm_rof_fu_end;
    sd.repeatusefunc = undefined;
    sd.useweapon = undefined;
    sd.getpointsneededfunc = &zm_rof_fu_points;
    sd.graceperiod = 0;
    like = undefined;
    if ( isdefined( level.zm_rof_charge_like ) && isdefined( level.superglobals.staticsuperdata ) )
    {
        like = level.superglobals.staticsuperdata[ level.zm_rof_charge_like ];
    }
    if ( isdefined( like ) && isdefined( like.weapon ) && !isdefined( sd.zm_rof_weapon_done ) )
    {
        sd.zm_rof_weapon_done = 1;
        sd.weapon = like.weapon;
        sd.weapontype = like.weapontype;
        sd.objweapon = like.objweapon;
        sd.weaponname = like.weaponname;
    }
}
function zm_rof_fu_points( superinfo )
{
    return field_upgrades::get_field_upgrade_points_needed( self, level.zm_rof_charge_like );
}
function zm_rof_watch_start( params )
{
    self thread zm_rof_fast_flame_events();
    self thread zm_rof_augment_listener();
    self thread zm_rof_watch();
}
function zm_rof_watch()
{
    self notify( #"zm_rof_watch" );
    self endon( #"zm_rof_watch" );
    self endon( #"disconnect" );
    for ( ;; )
    {
        wait 0.25;
        b_inside = isalive( self ) && !istrue( level.zm_rof_game_ended ) && zm_rof_in_ring( self.origin );
        self zm_rof_update_screen_fire( b_inside );
        self zm_rof_update_stock_ammo( b_inside );
        self zm_rof_update_fast_flame();
        self zm_rof_update_extra_hot();
        self.zm_rof_watch_time = gettime();
        superinfo = self.super;
        if ( !isdefined( superinfo ) || !isdefined( superinfo.staticdata ) )
        {
            continue;
        }
        if ( superinfo.staticdata.ref != level.zm_rof_standin )
        {
            continue;
        }
        before = self supers_mp::getsuperpointsneeded( superinfo );
        zm_rof_patch( superinfo.staticdata );
        after = self supers_mp::getsuperpointsneeded( superinfo );
        if ( isdefined( before ) && isdefined( after ) && before != after && !istrue( superinfo.isinuse ) && isdefined( superinfo.basepoints ) )
        {
            self supers_mp::setsuperbasepoints( superinfo.basepoints );
        }
    }
}
function zm_rof_watch_all()
{
    level endon( #"game_ended" );
    for ( ;; )
    {
        wait 1;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) )
            {
                continue;
            }
            if (!istrue(player.zm_rof_augment_listener_started))
            {
                player thread zm_rof_augment_listener();
            }
            if (!istrue(player.zm_rof_fast_events_started))
            {
                player thread zm_rof_fast_flame_events();
            }
            if ( !isdefined( player.zm_rof_watch_time ) || gettime() - player.zm_rof_watch_time > 2000 )
            {
                player.zm_rof_watch_time = gettime();
                player thread zm_rof_watch();
            }
        }
    }
}
function zm_rof_after_save_restore( params )
{
    self endon( #"death_or_disconnect" );
    waitframe();
    superinfo = self.super;
    if ( !isdefined( superinfo ) || !isdefined( superinfo.staticdata ) || superinfo.staticdata.ref != level.zm_rof_standin )
    {
        return;
    }
    ref = superinfo.staticdata.ref;
    pts = self supers_mp::getcurrentsuperpoints();
    self perkpackage::perkpackage_giveimmediate( ref );
    self perkpackage::perkpackage_reset();
    if ( isdefined( level.superglobals.staticsuperdata[ ref ] ) )
    {
        zm_rof_patch( level.superglobals.staticsuperdata[ ref ] );
    }
    wait 0.5;
    superinfo = self.super;
    if ( isdefined( superinfo ) && !istrue( superinfo.isinuse ) && isdefined( pts ) )
    {
        self supers_mp::setsuperbasepoints( pts );
    }
    self setclientomnvar( "ui_perk_package_super1", supers_mp::getsuperid( ref ) );
}
function zm_rof_fu_begin()
{
    self zm_rof_start_ring();
    self thread zm_rof_fu_wand();
    self thread zm_rof_fu_finish();
    return true;
}
function zm_rof_fu_end( fromdeath, attacker )
{
    return false;
}
function zm_rof_fu_wand()
{
    self endon( #"death_or_disconnect" );
    waited = 0;
    if ( isdefined( level.field_upgrade_bundles ) && isdefined( level.field_upgrade_bundles[ level.zm_rof_charge_like ] ) && isdefined( level.field_upgrade_bundles[ level.zm_rof_charge_like ].offhandweapon ) )
    {
        w = makeweapon( level.field_upgrade_bundles[ level.zm_rof_charge_like ].offhandweapon );
        if ( isdefined( w ) && isdefined( w.firetime ) && w.firetime > 0 )
        {
            waited = 1;
            wait w.firetime;
        }
    }
    if ( !waited )
    {
        wait 0.3;
    }
    self playrumbleonentity( "zombie_field_upgrade_wand_fire" );
    if ( isdefined( level.zm_rof_wand_fx ) && level.zm_rof_wand_fx != "" )
    {
        self utility::scriptable_setpartstate( "wand_fx", level.zm_rof_wand_fx );
    }
}
function zm_rof_fu_finish()
{
    self endon( #"disconnect" );
    wait 0.5;
    self supers_mp::superusefinished();
}
function zm_rof_start_ring()
{
    if ( isdefined( self.zm_rof_ring ) )
    {
        self.zm_rof_ring.done = 1;
    }
    ring = spawnstruct();
    ring.origin = self.origin;
    ring.owner = self;
    ring.done = 0;
    ring.major = self.zm_rof_major ?? 0;
    ring.minor = self.zm_rof_minor ?? 0;
    ring.bonus = self.zm_rof_bonus ?? 0;
    ring.radius = zm_rof_radius();
    if ( ring.minor == 1 || ring.bonus == 1 )
    {
        ring.radius = ring.radius * 1.15;
    }
    ring.start_time = gettime();
    ring.inside_time_ms = 0;
    ring.last_growth_time = ring.start_time;
    ring.end_time = ring.start_time + int( zm_rof_duration() * 1000 );
    self.zm_rof_ring = ring;
    level.zm_rof_rings[ level.zm_rof_rings.size ] = ring;
    level thread zm_rof_run_ring( ring );
    if ( ring.minor == 4 || ring.bonus == 4 )
    {
        self thread zombie_utils::function_607ff821e430d594( ring.origin, ring.radius, 1.75, "allies", 0 );
    }
}
function zm_rof_run_ring( ring )
{
    level endon( #"game_ended" );
    a_flames = [];
    a_fx_ents = [];
    floor_anchor = undefined;
    if ( isdefined( level._effect[ "rof_floor" ] ) )
    {
        floor_anchor = utility::spawn_tag_origin( ring.origin + ( 0, 0, 4 ), ( 0, 0, 0 ) );
        floor_anchor setscale( 2 );
        floor_anchor show();
        playfxontag( level._effect[ "rof_floor" ], floor_anchor, "tag_origin" );
    }
    a_edge = [];
    ring.edge_keys = [];
    ring.edge_mask = "";
    ring.edge_loaded = [];
    for ( i = 0; i < level.zm_rof_edge_names.size; i++ )
    {
        if ( isdefined( level._effect[ "rof_edge_" + i ] ) )
        {
            ring.edge_loaded[ ring.edge_loaded.size ] = i;
            ring.edge_mask += "1";
        }
        else
        {
            ring.edge_mask += "0";
        }
    }
    if ( ring.edge_loaded.size > 0 )
    {
        ring.edge_pick = ring.edge_loaded[ 0 ];
        ring.edge_keys[ 0 ] = "rof_edge_" + ring.edge_pick;
        ring.edge_name = level.zm_rof_edge_names[ ring.edge_pick ];
    }
    ring.edge_points = int( 2 * 3.14159 * ring.radius / 24 );
    if ( ring.edge_points < 24 ) ring.edge_points = 24;
    if ( ring.edge_points > 42 ) ring.edge_points = 42;
    n_points = 8;
    if ( ring.edge_keys.size > 0 )
    {
        for ( i = 0; i < ring.edge_points; i++ )
        {
            ring.edge_yaw = i * ( 360.0 / ring.edge_points );
            v_dir = anglestoforward( ( 0, ring.edge_yaw, 0 ) );
            v_point = ring.origin + v_dir * ring.radius;
            ring.edge_top = v_point + ( 0, 0, 72 );
            ring.edge_bottom = v_point - ( 0, 0, 128 );
            ring.edge_hit = physicstrace( ring.edge_top, ring.edge_bottom );
            if ( isdefined( ring.edge_hit ) && distancesquared( ring.edge_hit, ring.edge_bottom ) > 1 && distancesquared( ring.edge_hit, ring.edge_top ) > 1 )
            {
                v_point = ring.edge_hit;
            }
            if ( ring.edge_pick == 0 )
            {
                v_point = v_point - ( 0, 0, zm_rof_edge_sink() );
            }
            else
            {
                v_point = v_point + ( 0, 0, 4 );
            }
            ring.edge_angles = ( 90, ring.edge_yaw, 0 );
            ring.edge_key = ring.edge_keys[ i % ring.edge_keys.size ];
            flame_ent = spawnfx( level._effect[ ring.edge_key ], v_point, anglestoforward( ring.edge_angles ), anglestoup( ring.edge_angles ) );
            if ( isdefined( flame_ent ) )
            {
                triggerfx( flame_ent );
                a_fx_ents[ a_fx_ents.size ] = flame_ent;
                continue;
            }
            edge_anchor = utility::spawn_tag_origin( v_point, ring.edge_angles );
            if ( isdefined( edge_anchor ) )
            {
                edge_anchor show();
                edge_anchor.zm_rof_fx = level._effect[ ring.edge_key ];
                a_edge[ a_edge.size ] = edge_anchor;
            }
        }
        waitframe();
        foreach ( edge_anchor in a_edge )
        {
            if ( isdefined( edge_anchor ) )
            {
                playfxontag( edge_anchor.zm_rof_fx, edge_anchor, "tag_origin" );
            }
        }
    }
    ring.edge_purple = a_fx_ents.size;
    if ( a_fx_ents.size == 0 && a_edge.size == 0 && isdefined( level._effect[ "rof_napalm" ] ) )
    {
        for ( i = 0; i < n_points; i++ )
        {
            v_dir = anglestoforward( ( 0, i * ( 360 / n_points ), 0 ) );
            flame_fx = playfx( level._effect[ "rof_napalm" ], ring.origin + v_dir * ring.radius + ( 0, 0, 4 ), undefined, undefined, undefined, undefined, 1 );
            if ( isdefined( flame_fx ) )
            {
                a_flames[ a_flames.size ] = flame_fx;
            }
        }
    }
    while ( !istrue( ring.done ) && gettime() < ring.end_time )
    {
        zm_rof_update_duration( ring );
        wait 0.1;
    }
    if ( isdefined( floor_anchor ) )
    {
        stopfxontag( level._effect[ "rof_floor" ], floor_anchor, "tag_origin" );
        floor_anchor delete();
    }
    foreach ( flame_fx in a_flames )
    {
        if ( isdefined( flame_fx ) )
        {
            killfx( flame_fx );
        }
    }
    foreach ( flame_ent in a_fx_ents )
    {
        if ( isdefined( flame_ent ) )
        {
            flame_ent delete();
        }
    }
    foreach ( edge_anchor in a_edge )
    {
        if ( isdefined( edge_anchor ) )
        {
            stopfxontag( edge_anchor.zm_rof_fx, edge_anchor, "tag_origin" );
            edge_anchor delete();
        }
    }
    ring.done = 1;
    a_keep = [];
    foreach ( r in level.zm_rof_rings )
    {
        if ( isdefined( r ) && !istrue( r.done ) )
        {
            a_keep[ a_keep.size ] = r;
        }
    }
    level.zm_rof_rings = a_keep;
}
function zm_rof_flat_distance( v_a, v_b )
{
    return distance( ( v_a[ 0 ], v_a[ 1 ], 0 ), ( v_b[ 0 ], v_b[ 1 ], 0 ) );
}
function zm_rof_in_ring( v_origin )
{
    foreach ( ring in level.zm_rof_rings )
    {
        if ( isdefined( ring ) && !istrue( ring.done ) && gettime() < ring.end_time && zm_rof_flat_distance( v_origin, ring.origin ) <= ring.radius )
        {
            return true;
        }
    }
    return false;
}
function zm_rof_on_zombie_damage( params )
{
    n_damage = params.idamage;
    if ( istrue( self.zm_rof_dot_applying ) )
    {
        return n_damage;
    }
    e_attacker = params.eattacker;
    if ( !isdefined( n_damage ) || !isplayer( e_attacker ) || level.zm_rof_rings.size == 0 )
    {
        return n_damage;
    }
    player_bonus = 1;
    target_bonus = 1;
    foreach ( ring in level.zm_rof_rings )
    {
        if ( !isdefined( ring ) || istrue( ring.done ) || gettime() >= ring.end_time )
        {
            continue;
        }
        if ( zm_rof_flat_distance( e_attacker.origin, ring.origin ) <= ring.radius )
        {
            bonus = 2;
            if ( ring.major == 2 )
            {
                bonus = 2 + 0.5 * min( 1, ring.inside_time_ms / 10000.0 );
            }
            player_bonus = max( player_bonus, bonus );
        }
        if ( ring.major == 1 && ( self.aicategory == "special" || self.aicategory == "elite" ) && zm_rof_flat_distance( self.origin, ring.origin ) <= ring.radius )
        {
            target_bonus = 2;
        }
    }
    return n_damage * player_bonus * target_bonus;
}
function zm_rof_slow_loop()
{
    level endon( #"game_ended" );
    while ( true )
    {
        wait 0.25;
        if ( level.zm_rof_rings.size == 0 )
        {
            continue;
        }
        foreach ( ring in level.zm_rof_rings )
        {
            if ( !isdefined( ring ) || istrue( ring.done ) || gettime() >= ring.end_time )
            {
                continue;
            }
            foreach ( zombie in getaiarrayinradius( ring.origin, ring.radius ) )
            {
                if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) || zombie.type != "zombie" )
                {
                    continue;
                }
                if ( zombie.aicategory != "normal" && zombie.aicategory != "special" )
                {
                    continue;
                }
                if ( zm_rof_flat_distance( zombie.origin, ring.origin ) > ring.radius )
                {
                    continue;
                }
                if ( zombie.aicategory == "normal" )
                {
                    zombie zm_rof_burn_tick( ring );
                    if ( !isdefined( zombie ) || !isalive( zombie ) )
                    {
                        continue;
                    }
                }
                if ( isdefined( zombie.zm_rof_slow_until ) && gettime() < zombie.zm_rof_slow_until )
                {
                    continue;
                }
                zombie.zm_rof_slow_until = gettime() + 900;
                zombie effect_slow::slow( "ring_of_fire", zm_rof_slow_scale(), 1, ring.owner, &zm_rof_slow_ended );
            }
        }
    }
}
function zm_rof_slow_ended( ... )
{
}
function zm_rof_update_screen_fire( b_inside )
{
    if ( !isdefined( level._effect[ "rof_screen_fire" ] ) )
    {
        return;
    }
    if ( b_inside && !istrue( self.zm_rof_screen_fire_on ) )
    {
        playfxontagforclients( level._effect[ "rof_screen_fire" ], self, "tag_eye", self );
        self.zm_rof_screen_fire_on = 1;
    }
    else if ( !b_inside && istrue( self.zm_rof_screen_fire_on ) )
    {
        stopfxontagforclients( level._effect[ "rof_screen_fire" ], self, "tag_eye", self );
        self.zm_rof_screen_fire_on = 0;
    }
}
function zm_rof_screen_cleanup_on_end()
{
    level waittill( #"game_ended" );
    level.zm_rof_game_ended = 1;
    foreach ( player in level.players )
    {
        if ( isdefined( player ) )
        {
            player zm_rof_update_screen_fire( false );
            player zm_rof_update_stock_ammo( false );
            player zm_rof_clear_fast_flame();
            player zm_rof_set_extra_hot( false );
        }
    }
}
function zm_rof_update_duration( ring )
{
    now = gettime();
    elapsed = max( 0, now - ring.last_growth_time );
    ring.last_growth_time = now;
    if ( ring.inside_time_ms >= 10000 )
    {
        return;
    }
    occupied = false;
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && isalive( player ) && zm_rof_flat_distance( player.origin, ring.origin ) <= ring.radius )
        {
            occupied = true;
            break;
        }
    }
    if ( occupied )
    {
        ring.inside_time_ms = min( 10000, ring.inside_time_ms + elapsed );
        ring.end_time = ring.start_time + int( zm_rof_duration() * 1000 ) + int( ring.inside_time_ms * 0.5 );
    }
}
function zm_rof_burn_tick( ring )
{
    if ( !isdefined( ring.owner ) || !isplayer( ring.owner ) )
    {
        return;
    }
    now = gettime();
    if ( ring.major == 1 )
    {
        if ( !isdefined( self.zm_rof_execute_seen_at ) || now - self.zm_rof_execute_seen_at > 750 )
        {
            self.zm_rof_execute_at = now + 10000;
        }
        self.zm_rof_execute_seen_at = now;
        if ( now >= self.zm_rof_execute_at )
        {
            self.zm_rof_execute_at = now + 10000;
            if ( randomint( 100 ) < 5 )
            {
                self.zm_rof_dot_applying = true;
                self dodamage( self.health, self.origin, ring.owner, ring.owner, "MOD_ELEMENTAL_FIRE", "<explicitweaponnone>", "none", undefined, 65536 );
                if ( isdefined( self ) ) self.zm_rof_dot_applying = false;
                return;
            }
        }
    }
    if ( isdefined( self.zm_rof_next_burn_time ) && now < self.zm_rof_next_burn_time )
    {
        return;
    }
    base_health = self.maxhealth;
    if ( !isdefined( base_health ) || base_health <= 0 )
    {
        return;
    }
    self.zm_rof_next_burn_time = now + 1000;
    self effect_burn::burn( 1.1, 0, 1, ring.owner, "zm_rof_ignite", undefined, ring.owner, "fire", 1, undefined, 0, 1, 1, 0 );
    self.zm_rof_dot_applying = true;
    self dodamage( base_health * 0.02, self.origin, ring.owner, ring.owner, "MOD_ELEMENTAL_FIRE", "<explicitweaponnone>", "none", undefined, 65536 );
    if ( isdefined( self ) )
    {
        self.zm_rof_dot_applying = false;
    }
}
function zm_rof_update_stock_ammo( b_inside )
{
    if ( b_inside && !istrue( self.zm_rof_stock_ammo_on ) )
    {
        self perk::giveperk( "specialty_ammodrainsfromstockfirst" );
        self.zm_rof_stock_ammo_on = true;
    }
    else if ( !b_inside && istrue( self.zm_rof_stock_ammo_on ) )
    {
        if ( isdefined( self.perks ) && isdefined( self.perks[ "specialty_ammodrainsfromstockfirst" ] ) )
        {
            self perk::removeperk( "specialty_ammodrainsfromstockfirst" );
        }
        self.zm_rof_stock_ammo_on = false;
    }
}
function zm_rof_update_fast_flame()
{
    active = false;
    if ( isalive( self ) && !istrue( level.zm_rof_game_ended ) )
    {
        foreach ( ring in level.zm_rof_rings )
        {
            if ( isdefined( ring ) && !istrue( ring.done ) && gettime() < ring.end_time && ( ring.minor == 2 || ring.bonus == 2 ) && zm_rof_flat_distance( self.origin, ring.origin ) <= ring.radius )
            {
                active = true;
                break;
            }
        }
    }
    if ( active )
    {
        if (!istrue(self.zm_rof_fast_flame_on))
        {
            self namespace_214d79f87f4bf971::function_b2fc2925c70ceb16("zm_rof_fast_flame", "fire_time_scale", 10);
            self namespace_214d79f87f4bf971::function_b2fc2925c70ceb16("zm_rof_fast_flame", "reload_speed", 0.05);
            self.zm_rof_fast_flame_on = true;
        }
    }
    else if ( !active )
    {
        self zm_rof_clear_fast_flame();
    }
}
function zm_rof_clear_fast_flame()
{
    if ( istrue( self.zm_rof_fast_flame_on ) )
    {
        self namespace_214d79f87f4bf971::function_a5f16b9e67155bbd("zm_rof_fast_flame", "fire_time_scale");
        self namespace_214d79f87f4bf971::function_a5f16b9e67155bbd("zm_rof_fast_flame", "reload_speed");
        self.zm_rof_fast_flame_on = false;
    }
}
function zm_rof_fast_flame_events()
{
    self notify(#"zm_rof_fast_flame_events");
    self endon(#"zm_rof_fast_flame_events");
    self endon(#"disconnect");
    level endon(#"game_ended");
    self.zm_rof_fast_events_started = 1;
    for (;;)
    {
        self waittill(#"weapon_fired", gun);
        if (!istrue(self.zm_rof_fast_flame_on)) continue;
        if (!self zm_rof_fast_flame_gun_valid(gun)) continue;
        wait 0.10;
        self zm_rof_update_fast_flame();
        if (!istrue(self.zm_rof_fast_flame_on)) continue;
        if (!self zm_rof_fast_flame_gun_valid(gun)) continue;
        self switchtoweaponimmediate(gun);
    }
}
function zm_rof_fast_flame_gun_valid(gun)
{
    if (!isalive(self) || istrue(level.zm_rof_game_ended)) return false;
    if (!isdefined(gun) || isnullweapon(gun)) return false;
    if (!self hasweapon(gun) || self getcurrentweapon() != gun) return false;
    if (self isswitchingweapon() || self isreloading()) return false;
    if (isdefined(self.super) && isdefined(self.super.var_683845b1a62814eb) && self.super.var_683845b1a62814eb == gun) return false;
    return true;
}
function zm_rof_update_extra_hot()
{
    active = false;
    if ( !istrue( level.zm_rof_game_ended ) && isdefined( self.super ) && isdefined( self.super.staticdata ) && self.super.staticdata.ref == level.zm_rof_standin )
    {
        active = self.zm_rof_minor == 3 || self.zm_rof_bonus == 3;
    }
    self zm_rof_set_extra_hot( active );
}
function zm_rof_set_extra_hot( active )
{
    if ( active )
    {
        if ( !isalive( self ) ) return;
        if ( !isdefined( self.perks ) || !isdefined( self.perks[ "specialty_overcharge_field_upgrade" ] ) )
        {
            self perk::giveperk( "specialty_overcharge_field_upgrade" );
        }
        if ( !isdefined( self.overclockcharge ) ) self.overclockcharge = 0;
        self.zm_rof_extra_hot_on = true;
    }
    else if ( istrue( self.zm_rof_extra_hot_on ) )
    {
        self.zm_rof_extra_hot_on = false;
        if ( !isdefined( self.super ) || !isdefined( self.super.staticdata ) || self.super.staticdata.ref != level.zm_rof_standin ) return;
        if ( isdefined( self.perks ) && isdefined( self.perks[ "specialty_overcharge_field_upgrade" ] ) )
        {
            self perk::removeperk( "specialty_overcharge_field_upgrade" );
        }
        if ( !isdefined( self.perks ) || !isdefined( self.perks[ "specialty_overcharge_field_upgrade" ] ) )
        {
            self.overclockcharge = undefined;
            count = 0;
            if ( isdefined( self.super ) && isdefined( self.super.basepoints ) && self.super.basepoints >= self supers_mp::getsuperpointsneeded( self.super ) ) count = 1;
            self supers_mp::setsuperchargecount( count );
        }
    }
}
function zm_rof_receive_augments( channel, value )
{
    if ( !isplayer( self ) || !isdefined( channel ) || !isdefined( value ) || ( channel != "perk_choice_purchase" && channel != "custom_perk_choice_purchase" ) ) return;
    if ( value == 21000 || ( isstring( value ) && value == "21000" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:0" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:0" );
        return;
    }
    if ( value == 21001 || ( isstring( value ) && value == "21001" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:1" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:1" );
        return;
    }
    if ( value == 21002 || ( isstring( value ) && value == "21002" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:2" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:2" );
        return;
    }
    if ( value == 21003 || ( isstring( value ) && value == "21003" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:3" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:3" );
        return;
    }
    if ( value == 21004 || ( isstring( value ) && value == "21004" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:4" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:4" );
        return;
    }
    if ( value == 21010 || ( isstring( value ) && value == "21010" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:10" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:10" );
        return;
    }
    if ( value == 21011 || ( isstring( value ) && value == "21011" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:11" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:11" );
        return;
    }
    if ( value == 21012 || ( isstring( value ) && value == "21012" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:12" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:12" );
        return;
    }
    if ( value == 21013 || ( isstring( value ) && value == "21013" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:13" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:13" );
        return;
    }
    if ( value == 21014 || ( isstring( value ) && value == "21014" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:14" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:14" );
        return;
    }
    if ( value == 21020 || ( isstring( value ) && value == "21020" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:20" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:20" );
        return;
    }
    if ( value == 21021 || ( isstring( value ) && value == "21021" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:21" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:21" );
        return;
    }
    if ( value == 21022 || ( isstring( value ) && value == "21022" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:22" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:22" );
        return;
    }
    if ( value == 21023 || ( isstring( value ) && value == "21023" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:23" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:23" );
        return;
    }
    if ( value == 21024 || ( isstring( value ) && value == "21024" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 0;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:24" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:24" );
        return;
    }
    if ( value == 21100 || ( isstring( value ) && value == "21100" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:100" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:100" );
        return;
    }
    if ( value == 21102 || ( isstring( value ) && value == "21102" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:102" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:102" );
        return;
    }
    if ( value == 21103 || ( isstring( value ) && value == "21103" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:103" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:103" );
        return;
    }
    if ( value == 21104 || ( isstring( value ) && value == "21104" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:104" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:104" );
        return;
    }
    if ( value == 21110 || ( isstring( value ) && value == "21110" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:110" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:110" );
        return;
    }
    if ( value == 21112 || ( isstring( value ) && value == "21112" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:112" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:112" );
        return;
    }
    if ( value == 21113 || ( isstring( value ) && value == "21113" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:113" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:113" );
        return;
    }
    if ( value == 21114 || ( isstring( value ) && value == "21114" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:114" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:114" );
        return;
    }
    if ( value == 21120 || ( isstring( value ) && value == "21120" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:120" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:120" );
        return;
    }
    if ( value == 21122 || ( isstring( value ) && value == "21122" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:122" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:122" );
        return;
    }
    if ( value == 21123 || ( isstring( value ) && value == "21123" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:123" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:123" );
        return;
    }
    if ( value == 21124 || ( isstring( value ) && value == "21124" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 1;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:124" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:124" );
        return;
    }
    if ( value == 21200 || ( isstring( value ) && value == "21200" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:200" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:200" );
        return;
    }
    if ( value == 21201 || ( isstring( value ) && value == "21201" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:201" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:201" );
        return;
    }
    if ( value == 21203 || ( isstring( value ) && value == "21203" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:203" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:203" );
        return;
    }
    if ( value == 21204 || ( isstring( value ) && value == "21204" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:204" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:204" );
        return;
    }
    if ( value == 21210 || ( isstring( value ) && value == "21210" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:210" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:210" );
        return;
    }
    if ( value == 21211 || ( isstring( value ) && value == "21211" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:211" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:211" );
        return;
    }
    if ( value == 21213 || ( isstring( value ) && value == "21213" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:213" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:213" );
        return;
    }
    if ( value == 21214 || ( isstring( value ) && value == "21214" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:214" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:214" );
        return;
    }
    if ( value == 21220 || ( isstring( value ) && value == "21220" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:220" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:220" );
        return;
    }
    if ( value == 21221 || ( isstring( value ) && value == "21221" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:221" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:221" );
        return;
    }
    if ( value == 21223 || ( isstring( value ) && value == "21223" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:223" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:223" );
        return;
    }
    if ( value == 21224 || ( isstring( value ) && value == "21224" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 2;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:224" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:224" );
        return;
    }
    if ( value == 21300 || ( isstring( value ) && value == "21300" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:300" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:300" );
        return;
    }
    if ( value == 21301 || ( isstring( value ) && value == "21301" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:301" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:301" );
        return;
    }
    if ( value == 21302 || ( isstring( value ) && value == "21302" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:302" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:302" );
        return;
    }
    if ( value == 21304 || ( isstring( value ) && value == "21304" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:304" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:304" );
        return;
    }
    if ( value == 21310 || ( isstring( value ) && value == "21310" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:310" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:310" );
        return;
    }
    if ( value == 21311 || ( isstring( value ) && value == "21311" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:311" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:311" );
        return;
    }
    if ( value == 21312 || ( isstring( value ) && value == "21312" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:312" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:312" );
        return;
    }
    if ( value == 21314 || ( isstring( value ) && value == "21314" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:314" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:314" );
        return;
    }
    if ( value == 21320 || ( isstring( value ) && value == "21320" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:320" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:320" );
        return;
    }
    if ( value == 21321 || ( isstring( value ) && value == "21321" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:321" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:321" );
        return;
    }
    if ( value == 21322 || ( isstring( value ) && value == "21322" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:322" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:322" );
        return;
    }
    if ( value == 21324 || ( isstring( value ) && value == "21324" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 4;
        self.zm_rof_bonus = 3;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:324" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:324" );
        return;
    }
    if ( value == 21400 || ( isstring( value ) && value == "21400" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:400" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:400" );
        return;
    }
    if ( value == 21401 || ( isstring( value ) && value == "21401" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:401" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:401" );
        return;
    }
    if ( value == 21402 || ( isstring( value ) && value == "21402" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:402" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:402" );
        return;
    }
    if ( value == 21403 || ( isstring( value ) && value == "21403" ) )
    {
        self.zm_rof_major = 0;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:403" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:403" );
        return;
    }
    if ( value == 21410 || ( isstring( value ) && value == "21410" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:410" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:410" );
        return;
    }
    if ( value == 21411 || ( isstring( value ) && value == "21411" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:411" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:411" );
        return;
    }
    if ( value == 21412 || ( isstring( value ) && value == "21412" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:412" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:412" );
        return;
    }
    if ( value == 21413 || ( isstring( value ) && value == "21413" ) )
    {
        self.zm_rof_major = 1;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:413" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:413" );
        return;
    }
    if ( value == 21420 || ( isstring( value ) && value == "21420" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 0;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:420" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:420" );
        return;
    }
    if ( value == 21421 || ( isstring( value ) && value == "21421" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 1;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:421" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:421" );
        return;
    }
    if ( value == 21422 || ( isstring( value ) && value == "21422" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 2;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:422" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:422" );
        return;
    }
    if ( value == 21423 || ( isstring( value ) && value == "21423" ) )
    {
        self.zm_rof_major = 2;
        self.zm_rof_minor = 3;
        self.zm_rof_bonus = 4;
        self setclientdvar( @"bo7_rof_pick_ack", "accepted:423" ); if ( self == level.players[ 0 ] ) setdvar( @"bo7_rof_pick_ack", "accepted:423" );
        return;
    }
}
function zm_rof_augment_listener()
{
    self notify(#"zm_rof_augment_listener");
    self endon(#"zm_rof_augment_listener");
    self endon(#"disconnect");
    level endon(#"game_ended");
    self.zm_rof_augment_listener_started = 1;
    self setclientdvar(@"bo7_rof_server_ready", "1");
    setdvar(@"bo7_rof_server_ready", "1");
    for (;;)
    {
        self waittill(#"luinotifyserver", channel, value);
        if (!isdefined(channel) || !isdefined(value)) continue;
        if (channel != "perk_choice_purchase" && channel != "custom_perk_choice_purchase") continue;
        self zm_rof_receive_augments(channel, value);
    }
}
