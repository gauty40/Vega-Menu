#using scripts\mp\zm\systems\zm_round_logic;
#using scripts\mp\zm\systems\zm_round_spawning;
#using scripts\common\utility;
#using scripts\common\callbacks;
#using scripts\mp\currency;
#using scripts\mp\loot\common_item;
#using scripts\mp\loot\common_item_database;
#using scripts\mp\common\perks\zombie\zombie_perks;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\mp\arsenal;
#using scripts\mp\loot\common_item_weapon;
#using scripts\mp\pack_a_punch;
#using scripts\mp\zm\systems\relics\zm_relics;
#using scripts\mp\purchasemenu;
#using scripts\mp\interaction;
#using scripts\mp\wallbuy_armor;
#using scripts\mp\zm\systems\zm_quest;
#using scripts\mp\common\killstreaks\killstreaks;
#using scripts\mp\common\killstreaks\killstreakdeploy;
#using scripts\common\trace;
#using scripts\common\scene;

#using scripts\mp\common\killstreaks\napalm_strike_shared;

#using scripts\common\values;

#using scripts\mp\common\killstreaks\gunship;
#using scripts\mp\common\killstreaks\chopper_support;
#using scripts\mp\common\killstreaks\chopper_support_mp;
#using scripts\mp\common\killstreaks\drone_formation_swarm;

#using scripts\mp\common\killstreaks\airdrop;
#using scripts\mp\common\killstreaks\missile_turret;
#using scripts\mp\common\utility\musicbank_utility;
#using scripts\mp\outofbounds;
#using scripts\mp\objidpoolmanager;
#using scripts\mp\common\utility\killstreak_utility;
#using scripts\common\ai\aitypes\shared\zombie\zombie_utils;
#using scripts\mp\zm\systems\zone_manager;
#using scripts\mp\zm\systems\time_travel_timewarps;
#using scripts\mp\common\utility\game_utility;
#using scripts\mp\operator;
#namespace zm_vega_enhancements;

autoexec enhancements_init()
{
    lui_game_event_aggregator::registeronluieventcallback( &enhancements_settings );

    setdvar( @"scr_show_damage_numbers_zombies", 1 );
    setdvar( @"scr_damage_numbers_active", 1 );
    setdvar( @"vega_peekfm_status", "0|" );
    setdvar( @"vega_peekfm_picker", "0" );
    setdvarifuninitialized( @"vega_ks_dmg", 100 );
    enhancements_load_mask();
    enhancements_force_tier();
    nengine_store_load( "vega_enh", "lists" );
    enhancements_classic_pap();
    level thread enhancements_ks_unlock();
    level thread enhancements_ks_craft_bootstrap();
    level thread enhancements_ks_craft_listener_bootstrap();
    level thread enhancements_run();
}

function enhancements_classic_pap()
{
    if ( !istrue( level.ve_classic_pap ) ) return;

    level.ve_pap_seed = nengine_store_get( "vega_enh", "pap_bundle" );
    if ( !isdefined( level.ve_pap_seed ) || !isstring( level.ve_pap_seed ) || level.ve_pap_seed == ""
        || !isdefined( getscriptbundle( "packapunch:" + level.ve_pap_seed ) ) )
    {
        level.ve_pap_seed = "packapunch_sat_zm";
    }
    if ( !isdefined( getscriptbundle( "packapunch:" + level.ve_pap_seed ) ) )
    {
        return;
    }
    level.str_pap_bundle_override = level.ve_pap_seed;
}

function enhancements_gold_walls()
{
    level endon( #"game_ended" );
    if ( !istrue( level.ve_gold_armor ) || ( level.zm_relic_power_total ?? 0 ) >= 3 ) return;
    level.ve_wg_waits = 0;
    level.ve_walls = [];

    while ( level.ve_walls.size == 0 && level.ve_wg_waits < 30 )
    {
        if ( isdefined( level.a_s_wallbuy_locations ) )
        {
            foreach ( s in level.a_s_wallbuy_locations )
            {
                if ( !isdefined( s ) || !isdefined( s.wallbuy_scriptable ) ) continue;
                level.ve_w = s.wallbuy_scriptable;
                if ( !( level.ve_w getscriptablepartstate( "wallbuy" ) === "universal" ) || !isdefined( level.ve_w.scriptablename ) ) continue;
                level.ve_walls[ level.ve_walls.size ] = level.ve_w;
            }
        }
        if ( level.ve_walls.size == 0 ) { level.ve_wg_waits++; wait 1; }
    }
    if ( level.ve_walls.size == 0 ) return;
    enhancements_armor_hint_hook();
    while ( true )
    {

        level.ve_wg_want = enhancements_armor_wall_state();
        foreach ( w in level.ve_walls )
        {
            if ( !isdefined( w ) || w getscriptablepartstate( "wallbuy" ) === level.ve_wg_want ) continue;
            w setscriptablepartstate( "wallbuy", level.ve_wg_want );
        }
        wait 1;
    }
}

function enhancements_armor_hint_hook()
{
    level.ve_hint_stock = utility::getsharedfunc( #"wallbuy_armor", #"hash_eb2053cea864e5ab" );
    if ( !isdefined( level.ve_hint_stock ) ) return;
    foreach ( w in level.ve_walls )
    {
        if ( !isdefined( w ) ) continue;
        w interaction::set_interact_hint_callback( &enhancements_armor_hint );
    }
}

function enhancements_armor_hint( usable, player )
{
    level.ve_hint = [[ level.ve_hint_stock ]]( usable, player );
    if ( !isdefined( level.ve_hint ) || !isplayer( player ) ) return level.ve_hint;
    if ( ( player.platecarrierlevel ?? 0 ) < 3 ) return level.ve_hint;
    level.ve_gold_bundle = wallbuy_armor::get_golden_armor_bundle();
    if ( !isdefined( level.ve_gold_bundle ) ) return level.ve_hint;

    if ( isdefined( level.ve_gold_bundle.wallbuyvarianthinttitle ) ) level.ve_hint.title = level.ve_gold_bundle.wallbuyvarianthinttitle;
    if ( isdefined( level.ve_gold_bundle.var_ecaed48dad41d0ff ) ) level.ve_hint.description = level.ve_gold_bundle.var_ecaed48dad41d0ff;
    return level.ve_hint;
}

function enhancements_armor_wall_state()
{

    level.ve_wl = undefined;
    level.ve_wl_cap = ( level.zm_relic_tier ?? 0 ) >= 1 ? 4 : 3;
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || isbot( player ) || !isdefined( player.platecarrierlevel ) ) continue;
        level.ve_wl_p = minint( level.ve_wl_cap, player.platecarrierlevel + 1 );
        if ( !isdefined( level.ve_wl ) || level.ve_wl_p < level.ve_wl ) level.ve_wl = level.ve_wl_p;
    }
    if ( !isdefined( level.ve_wl ) ) level.ve_wl = 2;

    if ( level.ve_wl >= 4 ) return "base";
    return "universal";
}

function enhancements_pap_mapname( params )
{
    if ( isdefined( level.ve_cam_b ) && isdefined( level.ve_cam_b.camolist ) ) level.pap_camos = level.ve_cam_b.camolist;
    if ( !isdefined( level.ve_real_mapname ) ) level.ve_real_mapname = level.mapname ?? getdvar( @"g_mapname" );
    if ( !isstring( level.ve_real_mapname ) || !issubstr( level.ve_real_mapname, "firefly" ) ) return;
    level.mapname = "vega_classic_pap";
    level thread enhancements_pap_mapname_restore();
}

function enhancements_pap_mapname_restore()
{

    waitframe();
    level.mapname = level.ve_real_mapname;
}

function enhancements_pap_name()
{
    if ( !isdefined( level.a_s_pap_locations ) || !isdefined( level.a_s_pap_locations[ 0 ] ) ) return "?";
    level.ve_ps = level.a_s_pap_locations[ 0 ];
    if ( isstring( level.ve_ps.script_modelname ) && isdefined( getscriptbundle( "packapunch:" + level.ve_ps.script_modelname ) ) )
        return level.ve_ps.script_modelname;
    level.ve_mi = getactivemapinfobundle();
    level.ve_pn = level.str_pap_bundle_override;
    if ( !isdefined( level.ve_pn ) && isdefined( level.ve_mi ) ) level.ve_pn = level.ve_mi.packapunchbundle;
    if ( !isdefined( level.ve_pn ) && isdefined( level.gametypebundle ) ) level.ve_pn = level.gametypebundle.packapunchbundle;
    if ( !isdefined( level.ve_pn ) && isdefined( level.gamemodebundle ) ) level.ve_pn = level.gamemodebundle.packapunchbundle;
    if ( !isdefined( level.ve_pn ) ) return "?";
    return "" + level.ve_pn;
}

function enhancements_pap4_attachments()
{
    if ( !istrue( level.ve_pap4 ) || !isdefined( level.weaponmetadata ) ) return;
    foreach ( key, entry in level.weaponmetadata )
    {
        if ( !isdefined( entry ) || !isdefined( entry.var_6ec5e9b28d8ba1f4 ) ) continue;
        if ( isdefined( entry.zombiepap4attachment ) ) continue;
        level.weaponmetadata[ key ].zombiepap4attachment = entry.var_6ec5e9b28d8ba1f4 + 3;
    }
}

function enhancements_ks_maxvehicles()
{
    return 256;
}

function enhancements_ks_deploy_guard()
{
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) ) continue;
        if ( !( istrue( player.isdeploying ) || istrue( player.interactions_disabled ) ) || isdefined( player.triggeringstreak ) ) { player.ve_dg = 0; continue; }

        player.ve_dg = ( player.ve_dg ?? 0 ) + 1;
        if ( player.ve_dg != 100 ) continue;
        player.isdeploying = 0;
        foreach ( ve_dg_group in [ "deploy", "firedDeploy", "trigger_killstreak", "killstreak_weapon_raise", "select_airstrike_location" ] )
            player val::reset_all( ve_dg_group );
        player setclientomnvar( "ui_mobile_killstreak_is_deploying", 0 );
    }
}

function enhancements_ks_device_protect()
{
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || !isplayer( player ) ) continue;

        player.ve_kp_gunship = istrue( level.gunshipinuse ) && isdefined( level.ve_ks_center_owner ) && level.ve_ks_center_owner == player;
        player.ve_kp_on = isalive( player ) && !istrue( player.inlaststand ) && ( isdefined( player.triggeringstreak ) || istrue( player.isdeploying ) || player utility::isusingremote() || ( isdefined( player.vehicle ) && isdefined( player.vehicle.streakinfo ) ) || player.ve_kp_gunship );

        if ( player.ve_kp_gunship != istrue( player.ve_kp_frozen ) )
        {
            player.ve_kp_frozen = player.ve_kp_gunship;
            if ( player.ve_kp_frozen ) { player val::set( "ve_ks_gunship", "allow_movement", 0 ); player val::set( "ve_ks_gunship", "allow_jump", 0 ); }
            else player val::reset_all( "ve_ks_gunship" );
        }

        if ( isdefined( player.triggeringstreak ) && player.triggeringstreak.streakname === "precision_airstrike" ) player.ve_kp_on = 0;
        if ( istrue( player.ismutantinjection ) || isdefined( player.micontext ) || ( isdefined( player.triggeringstreak ) && issubstr( "" + player.triggeringstreak.streakname, "minj" ) ) ) player.ve_kp_on = 0;
        if ( player.ve_kp_on )
        {
            if ( !isdefined( player.ve_kp_since ) ) player.ve_kp_since = gettime();
            if ( gettime() - player.ve_kp_since > 180000 ) player.ve_kp_on = 0;
        }
        else player.ve_kp_since = undefined;
        if ( player.ve_kp_on && ( player utility::isusingremote() || ( isdefined( player.vehicle ) && isdefined( player.vehicle.streakinfo ) ) || player.ve_kp_gunship ) ) player.ve_kp_remote = 1;
        if ( istrue( player.ve_kp_on ) == istrue( player.ve_kp_active ) ) continue;
        player.ve_kp_active = player.ve_kp_on;
        if ( player.ve_kp_active )
        {

            if ( !enhancements_ks_allow_targeting( player ) ) player val::set( "ve_ks_device", "ignoreme", 1 );

            player val::set( "ve_ks_device", "ignore_playable_area_check", 1 );

            player.ve_kp_oob = isdefined( player.oob );
            if ( player.ve_kp_oob ) outofbounds::enableoobimmunity( player );
            player.ve_kp_god = !istrue( player.ve_ks_control_god );
            if ( player.ve_kp_god ) player enhancements_ks_control_god( 1 );
        }
        else
        {
            player val::reset_all( "ve_ks_device" );
            if ( istrue( player.ve_kp_oob ) && ( player.oobimmunity ?? 0 ) > 0 ) outofbounds::disableoobimmunity( player );
            player.ve_kp_oob = 0;
            if ( istrue( player.ve_kp_god ) ) player enhancements_ks_control_god( 0 );
            player.ve_kp_god = 0;
            if ( istrue( player.ve_kp_remote ) && isalive( player ) ) player thread enhancements_ks_exit_grace();
            player.ve_kp_remote = 0;
        }
    }
}

function enhancements_mi_operator()
{
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || !isplayer( player ) || isbot( player ) ) continue;
        if ( !isalive( player ) ) { player.ve_mi_was = 0; continue; }
        if ( istrue( player.ismutantinjection ) )
        {
            player.ve_mi_was = 1;
            player.ve_mi_end = undefined;
            continue;
        }
        if ( istrue( player.ve_mi_was ) )
        {
            if ( !isdefined( player.ve_mi_end ) ) player.ve_mi_end = gettime();
            if ( istrue( player.inlaststand ) ) continue;
            if ( isdefined( player.micontext ) && gettime() - player.ve_mi_end < 10000 ) continue;
            player.ve_mi_was = 0;
            if ( isdefined( player.ve_mi_op ) && isdefined( player.ve_mi_skin ) ) player enhancements_mi_restore();
            continue;
        }
        if ( isdefined( player.micontext ) || !isdefined( player.operatorcustomization ) ) continue;
        player.ve_mi_op = player.operatorcustomization.operatorref;
        player.ve_mi_skin = player.operatorcustomization.skinref;
    }
}

function enhancements_mi_restore()
{
    self operator::createoperatorcustomization( self.ve_mi_op, self.ve_mi_skin );
    if ( !isdefined( self.operatorcustomization ) || !isdefined( self.operatorcustomization.body ) || !isdefined( self.operatorcustomization.vm ) ) return;
    if ( isdefined( self.headmodel ) ) self detach( self.headmodel );
    self.headmodel = undefined;
    self setmodel( self.operatorcustomization.body );
    self setviewmodel( self.operatorcustomization.vm );
    if ( isdefined( self.operatorcustomization.head ) )
    {
        self attach( self.operatorcustomization.head, "", 1 );
        self.headmodel = self.operatorcustomization.head;
    }
}

function enhancements_ks_exit_grace()
{
    self endon( #"disconnect" );
    self.ve_kx_until = gettime() + 8000;
    self val::set( "ve_ks_exit", "ignoreme", 1 );
    while ( isalive( self ) && gettime() < self.ve_kx_until ) wait 0.1;
    self val::reset( "ve_ks_exit", "ignoreme" );
}

function enhancements_ks_held()
{
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || isbot( player ) ) continue;
        player.ve_held = player killstreaks::getkillstreakinslot( 1 );
        player.ve_held_ref = "";
        if ( isdefined( player.ve_held ) && isdefined( player.ve_held.streakname ) ) player.ve_held_ref = "" + player.ve_held.streakname;
        if ( player ishost() || level.players.size == 1 )
        {
            if ( player.ve_held_ref === level.ve_held_last ) continue;
            level.ve_held_last = player.ve_held_ref;
            setdvar( @"vega_ks_held", player.ve_held_ref );
            continue;
        }
        if ( player.ve_held_sent === player.ve_held_ref ) continue;
        player.ve_held_sent = player.ve_held_ref;
        player setclientdvar( @"vega_ks_held", player.ve_held_ref );
    }
}

function enhancements_nuke_end_round()
{
    level endon( #"game_ended" );
    wait 1.5;
    if ( !isdefined( level.var_6781718da4f78d1c ) || !isdefined( level.var_a009ab14ee0d3223 ) ) return;
    if ( level.var_6781718da4f78d1c.state != 1 ) return;
    level.var_a009ab14ee0d3223.state = 2;
    foreach ( ai in getaiarray() )
    {
        if ( !isdefined( ai ) || !isalive( ai ) || ai.aicategory === "boss" || isplayer( ai ) ) continue;
        if ( isdefined( ai.team ) && isdefined( level.players[ 0 ] ) && ai.team == level.players[ 0 ].team ) continue;
        ai dodamage( ai.health + 999, ai.origin );
    }
}

function enhancements_ks_drop_install()
{
    if ( !isdefined( level.commonitem ) || !isdefined( level.commonitem.itemcallbacks ) ) return;
    level.ve_kd_cb = level.commonitem.itemcallbacks[ "killstreak" ];
    if ( !isdefined( level.ve_kd_cb ) || !isdefined( level.ve_kd_cb.funcs ) || !isdefined( level.ve_kd_cb.funcs[ #"use" ] ) ) return;
    level.ve_kd_orig = level.ve_kd_cb.funcs[ #"use" ];
    level.ve_kd_cb.funcs[ #"use" ] = &enhancements_ks_item_use;
    level.ve_kd_canuse = level.ve_kd_cb.funcs[ #"canuse" ];
    level.ve_kd_canauto = level.ve_kd_cb.funcs[ #"canautouse" ];
    if ( isdefined( level.ve_kd_canuse ) ) level.ve_kd_cb.funcs[ #"canuse" ] = &enhancements_ks_item_canuse;
    if ( isdefined( level.ve_kd_canauto ) ) level.ve_kd_cb.funcs[ #"canautouse" ] = &enhancements_ks_item_canauto;
    level.ve_kd_items = [];
    level.ve_kd_ready = 1;
}

function enhancements_ks_drop_name()
{
    if ( isdefined( level.ve_kd_name ) ) return level.ve_kd_name;
    foreach ( ve_kd_ref in [ "sentry_gun", "remote_turret", "war_machine_launcher", "death_machine_gun", "hand_cannon" ] )
    {
        level.ve_kd_try = common_item_database::function_a4f0a21951180013( ve_kd_ref );
        if ( isdefined( level.ve_kd_try ) )
        {
            level.ve_kd_name = level.ve_kd_try;
            break;
        }
    }
    return level.ve_kd_name;
}

function enhancements_ks_ported_held()
{
    if ( !isdefined( self.streakdata ) || !isdefined( self.streakdata.streaks ) ) return undefined;
    self.ve_kd_slot = self.streakdata.streaks[ 1 ];
    if ( !isdefined( self.ve_kd_slot ) || !isdefined( self.ve_kd_slot.streakname ) || !( self.ve_kd_slot.available === 1 ) ) return undefined;
    if ( isdefined( common_item_database::function_a4f0a21951180013( self.ve_kd_slot.streakname ) ) ) return undefined;
    return self.ve_kd_slot.streakname;
}

function enhancements_ks_spawn_drop( ref, spawnoptions )
{
    if ( !isdefined( ref ) || !isdefined( enhancements_ks_drop_name() ) ) return 0;
    level.ve_kd_keep = [];
    foreach ( entry in level.ve_kd_items ) { if ( isdefined( entry.item ) ) level.ve_kd_keep[ level.ve_kd_keep.size ] = entry; }
    level.ve_kd_items = level.ve_kd_keep;
    if ( level.ve_kd_items.size >= 32 ) return 0;
    if ( !isdefined( spawnoptions ) ) spawnoptions = common_item::items_initspawnoptions_spawnfromentity( self );
    self.ve_kd_spawned = self common_item::function_61c2c0251e742ffd( level.ve_kd_name, 1, spawnoptions );
    if ( isarray( self.ve_kd_spawned ) ) self.ve_kd_spawned = self.ve_kd_spawned[ 0 ];
    if ( !isdefined( self.ve_kd_spawned ) ) return 0;
    enhancements_ks_drop_track( self.ve_kd_spawned, ref );
    return 1;
}

function enhancements_ks_drop_track( item, ref )
{
    level.ve_kd_entry = spawnstruct();
    level.ve_kd_entry.item = item;
    level.ve_kd_entry.ref = ref;
    level.ve_kd_items[ level.ve_kd_items.size ] = level.ve_kd_entry;
}

function enhancements_ks_drop_ported( spawnoptions )
{
    self.ve_kd_ref = self enhancements_ks_ported_held();
    if ( !isdefined( self.ve_kd_ref ) ) return 1;
    if ( !self enhancements_ks_spawn_drop( self.ve_kd_ref, spawnoptions ) ) return 0;
    self.ve_kd_last = undefined;
    self killstreaks::removekillstreak( 1 );
    return 1;
}

function enhancements_ks_drop_native( spawnoptions )
{
    if ( !isdefined( level.ve_kd_cb.funcs[ #"getcurrent" ] ) ) return 1;
    self.ve_kd_cur = self [[ level.ve_kd_cb.funcs[ #"getcurrent" ] ]]( undefined );
    if ( !isdefined( self.ve_kd_cur ) || !isdefined( self.ve_kd_cur.name ) ) return 1;
    if ( !isdefined( spawnoptions ) ) spawnoptions = common_item::items_initspawnoptions_spawnfromentity( self );
    self.ve_kd_nat = self common_item::function_61c2c0251e742ffd( self.ve_kd_cur.name, self.ve_kd_cur.count ?? 1, spawnoptions );
    if ( isarray( self.ve_kd_nat ) ) self.ve_kd_nat = self.ve_kd_nat[ 0 ];
    if ( !isdefined( self.ve_kd_nat ) ) return 0;
    self killstreaks::removekillstreak( 1 );
    return 1;
}

function enhancements_ks_drop_forget( index )
{
    level.ve_kd_keep = [];
    for ( level.ve_kd_j = 0; level.ve_kd_j < level.ve_kd_items.size; level.ve_kd_j++ )
    {
        if ( level.ve_kd_j != index ) level.ve_kd_keep[ level.ve_kd_keep.size ] = level.ve_kd_items[ level.ve_kd_j ];
    }
    level.ve_kd_items = level.ve_kd_keep;
}

function enhancements_ks_dropped_ref( item )
{
    level.ve_kd_found = undefined;
    for ( level.ve_kd_i = 0; level.ve_kd_i < level.ve_kd_items.size; level.ve_kd_i++ )
    {
        if ( level.ve_kd_items[ level.ve_kd_i ].item === item )
        {
            level.ve_kd_found = level.ve_kd_items[ level.ve_kd_i ].ref;
            enhancements_ks_drop_forget( level.ve_kd_i );
            break;
        }
    }
    return level.ve_kd_found;
}

function enhancements_ks_item_use( itembundle, item, autouse, droppeditemspawnoptions )
{
    self.ve_kd_from = enhancements_ks_dropped_ref( item );
    if ( !self enhancements_ks_drop_ported( droppeditemspawnoptions ) ) return enhancements_ks_drop_refuse( item, self.ve_kd_from );
    if ( !isdefined( self.ve_kd_from ) ) return self [[ level.ve_kd_orig ]]( itembundle, item, autouse, droppeditemspawnoptions );
    if ( !self enhancements_ks_drop_native( droppeditemspawnoptions ) ) return enhancements_ks_drop_refuse( item, self.ve_kd_from );
    self killstreaks::awardkillstreak( self.ve_kd_from, "other", undefined, undefined, undefined, 1 );
    self.ve_kd_last = self enhancements_ks_ported_held();
    return 0;
}

function enhancements_ks_drop_refuse( item, ref )
{
    if ( isdefined( ref ) && isdefined( item ) ) enhancements_ks_drop_track( item, ref );
    if ( isdefined( item ) && isdefined( item.count ) ) return item.count;
    return 1;
}

function enhancements_ks_item_canuse( itembundle, item, autouse, allowswap )
{
    if ( isdefined( self enhancements_ks_ported_held() ) ) return !isdefined( self.triggeringstreak ) && !istrue( autouse );
    return self [[ level.ve_kd_canuse ]]( itembundle, item, autouse, allowswap );
}

function enhancements_ks_item_canauto( itembundle, item, autouse, allowswap )
{
    if ( isdefined( self enhancements_ks_ported_held() ) ) return 0;
    return self [[ level.ve_kd_canauto ]]( itembundle, item, autouse, allowswap );
}

function enhancements_ks_slot_refresh()
{
    self endon( #"disconnect" );
    self notify( #"ve_slot_refresh" );
    self endon( #"ve_slot_refresh" );
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.slotomnvars ) || !isdefined( level.streakglobals.slotomnvars[ 1 ] ) ) return;
    wait 0.15;
    self setclientomnvar( level.streakglobals.slotomnvars[ 1 ], 0 );
    wait 0.15;
    if ( isdefined( self ) && isalive( self ) ) self killstreaks::updatekillstreakuislot( 1 );
}

function enhancements_ks_drop_watch()
{
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || !isalive( player ) ) continue;
        player.ve_kd_now = player killstreaks::getkillstreakinslot( 1 );
        if ( isdefined( player.ve_kd_last ) && isdefined( player.ve_kd_now ) && isdefined( player.ve_kd_now.streakname ) && player.ve_kd_now.streakname != player.ve_kd_last )
            player enhancements_ks_spawn_drop( player.ve_kd_last, undefined );
        player.ve_kd_last = player enhancements_ks_ported_held();
        player.ve_kd_held_now = ( isdefined( player.ve_kd_now ) && isdefined( player.ve_kd_now.streakname ) ) ? "" + player.ve_kd_now.streakname : "";
        if ( isdefined( player.ve_kd_held_ui ) && player.ve_kd_held_ui != player.ve_kd_held_now && player.ve_kd_held_now != "" ) player thread enhancements_ks_slot_refresh();
        player.ve_kd_held_ui = player.ve_kd_held_now;
        player.ve_kd_omni = 0;
        if ( !isdefined( level.ve_ks_craft_refs ) || level.ve_kd_items.size == 0 ) continue;
        player.ve_kd_best = 110;
        foreach ( ve_kd_e in level.ve_kd_items )
        {
            if ( !isdefined( ve_kd_e.item ) || !isdefined( ve_kd_e.item.origin ) ) continue;
            level.ve_kd_d = distance( player.origin, ve_kd_e.item.origin );
            if ( level.ve_kd_d >= player.ve_kd_best ) continue;
            for ( level.ve_kd_k = 0; level.ve_kd_k < level.ve_ks_craft_refs.size; level.ve_kd_k++ )
            {
                if ( level.ve_ks_craft_refs[ level.ve_kd_k ] == "" + ve_kd_e.ref )
                {
                    player.ve_kd_best = level.ve_kd_d;
                    player.ve_kd_omni = 11 + 16 * level.ve_kd_k;
                    break;
                }
            }
        }
    }
}

function enhancements_arena_add( mapname, c1, c2, air, ground, nuke, gsz, gsr, rexbase )
{
    if ( !isdefined( level.ve_arenas ) ) level.ve_arenas = [];
    if ( "" + ( level.mapname ?? "" ) != mapname ) return;
    level.ve_arenas[ level.ve_arenas.size ] = {
        #mins:( min( c1[ 0 ], c2[ 0 ] ), min( c1[ 1 ], c2[ 1 ] ), min( c1[ 2 ], c2[ 2 ] ) - 400 ),
        #maxs:( max( c1[ 0 ], c2[ 0 ] ), max( c1[ 1 ], c2[ 1 ] ), max( c1[ 2 ], c2[ 2 ] ) ),
        #air:air, #ground:ground, #nuke:nuke, #gsz:gsz, #gsr:gsr, #ve_rex_base:rexbase };
}

function enhancements_arena_init()
{
    level.ve_arena_mapname = "" + ( level.mapname ?? "" );

    if ( level.ve_arena_mapname == "" ) return;
    if ( isdefined( level.ve_arenas ) && isdefined( level.ve_arenas_mapname ) && level.ve_arenas_mapname == level.ve_arena_mapname ) return;
    level.ve_arenas = [];
    level.ve_arenas_mapname = level.ve_arena_mapname;

    enhancements_arena_add( "zm_sat_firefly", ( 45005, -2234, -237 ), ( 48947, 2072, 1153 ), ( 46468, -368, 1375 ), ( 46520, -339, -45 ), ( 44265, -331, 252 ) );

    enhancements_arena_add( "zm_sat_scarab", ( 27847, 33945, 1629 ), ( 33193, 28002, 4031 ), ( 30798, 30813, 3223 ), ( 30820, 30496, 1522 ), ( -1982, 8083, 2763 ), undefined, undefined, 1 );

    enhancements_arena_add( "zm_sat_scarab", ( 30981, -25833, 2054 ), ( 28017, -28982, 3933 ), ( 29412, -27435, 3020 ), ( 29449, -27404, 2202 ), ( 30698, 25847, 1463 ), 1000, 1200 );

    enhancements_arena_add( "zm_sat_scarab", ( 30300, -28982, 2054 ), ( 28400, -30200, 3933 ), ( 29412, -27435, 3020 ), ( 29449, -27404, 2202 ), ( 30698, 25847, 1463 ), 1000, 1200 );

    enhancements_arena_add( "zm_sat_ruby", ( 5315, -42868, -13089 ), ( 2495, -39931, -11459 ), ( 4112, -41802, -11437 ), ( 3905, -41399, -13489 ), ( 4324, -45791, -13302 ) );

    enhancements_arena_add( "zm_sat_locust", ( 10625, 30886, 4388 ), ( 4399, 20414, 9933 ), ( 6542, 25737, 6754 ), ( 9406, 26042, 4900 ), ( 11209, 19311, 6433 ) );

    enhancements_arena_add( "zm_sat_hornet", ( 40090, 33962, 14914 ), ( 25439, 51592, 22627 ), ( 33201, 42188, 17626 ), ( 33201, 42188, 16626 ), ( 24250, 26727, 27654 ) );

    enhancements_arena_add( "zm_sat_mantis", ( 85665, -31266, -1006 ), ( 70501, -31352, 3018 ), ( 77644, -31444, 956 ), ( 78277, -30947, -134 ), ( 67150, -30009, 1815 ) );

    enhancements_arena_add( "zm_sat_mantis", ( 46845, -32932, -703 ), ( 61006, -29319, 3087 ), ( 54877, -31433, 835 ), ( 55148, -31483, -131 ), ( 67207, -29931, 1838 ) );
}

function enhancements_arena_vtol_entrance( owner )
{
    level.ve_av_arena = enhancements_arena_at( owner.origin );
    level.ve_av_goal = isdefined( level.ve_av_arena ) ? level.ve_av_arena.air : owner.origin + ( 0, 0, 1500 );
    return { #pathgoal:level.ve_av_goal, #angles:( 0, owner.angles[ 1 ], 0 ) };
}

function enhancements_arena_vtol_lift( owner )
{
    level.ve_al_arena = enhancements_arena_at( owner.origin );
    if ( !isdefined( level.ve_al_arena ) ) return 0;
    return max( 0, level.ve_al_arena.air[ 2 ] - owner.origin[ 2 ] );
}

function enhancements_arena_gunship( arena )
{
    level.ve_ag_bundle = level.streakglobals.streakbundles[ "gunship" ];
    if ( !isdefined( level.ve_ag_bundle ) ) return;
    level.ve_ag_list = [];
    if ( isdefined( arena ) )
        level.ve_ag_list[ 0 ] = { #name:"" + level.mapname, #gunship_zoffset:getdvarint( @"vega_arena_gs_z", arena.gsz ?? 2500 ) - 8000, #gunship_radiusoffset:getdvarint( @"vega_arena_gs_r", arena.gsr ?? 2500 ), #ve_arena:1 };

    if ( isdefined( level.ve_ag_bundle.var_5eff0b1b3fceefe8 ) )
        foreach ( entry in level.ve_ag_bundle.var_5eff0b1b3fceefe8 )
            if ( !istrue( entry.ve_arena ) && !istrue( entry.ve_default ) ) level.ve_ag_list[ level.ve_ag_list.size ] = entry;
    level.ve_ag_bundle.var_5eff0b1b3fceefe8 = level.ve_ag_list;
}

function enhancements_arena_ks_allowed( streakitem, slotnumber )
{
    if ( isdefined( streakitem ) && isdefined( level.ve_ks_craft_refs ) && arraycontains( level.ve_ks_craft_refs, streakitem.streakname ) && isdefined( enhancements_arena_at( self.origin ) ) ) return 1;
    return self [[ level.ve_map_ks_allowed ]]( streakitem, slotnumber );
}

function enhancements_arena_at( pos )
{
    if ( !isdefined( pos ) ) return undefined;
    enhancements_arena_init();
    foreach ( arena in level.ve_arenas )
    {
        if ( pos[ 0 ] < arena.mins[ 0 ] || pos[ 0 ] > arena.maxs[ 0 ] ) continue;
        if ( pos[ 1 ] < arena.mins[ 1 ] || pos[ 1 ] > arena.maxs[ 1 ] ) continue;
        if ( pos[ 2 ] < arena.mins[ 2 ] || pos[ 2 ] > arena.maxs[ 2 ] ) continue;
        return arena;
    }
    return undefined;
}

function enhancements_ks_allow_targeting( player )
{
    if ( !isdefined( player ) || !isplayer( player ) ) return 0;
    arena = enhancements_arena_at( player.origin );
    return isdefined( arena ) && !istrue( arena.ve_rex_base );
}

function enhancements_airdrop_multiple_drop( owner, team, position, angles, destination, reservevehicle, streakinfo, flyinheightoffset )
{
    return airdrop::dropkillstreakcratefromscriptedheli( owner, team, undefined, position, angles, destination, reservevehicle, streakinfo, flyinheightoffset ?? 0 );
}

function enhancements_ks_vehiclecount( extra )
{
    return 0;
}

function enhancements_ks_caps()
{
    level.sharedfuncs[ #"killstreak" ][ #"maxvehiclesallowed" ] = &enhancements_ks_maxvehicles;
    level.sharedfuncs[ #"killstreak" ][ #"currentactivevehiclecount" ] = &enhancements_ks_vehiclecount;
    if ( !isdefined( level.fauxvehiclecount ) || level.fauxvehiclecount < 0 ) level.fauxvehiclecount = 0;
}

function enhancements_ks_unlock()
{
    level endon( #"game_ended" );
    level.ve_ks_unl = 0;
    level.ve_ks_unlhit = 0;
    level.ve_ks_tot = 0;
    while ( level.ve_ks_tot < 36000 )
    {

        if ( !istrue( level.ve_ks_added ) && isdefined( level.streakglobals ) && isdefined( level.streakglobals.streakbundles ) )
        {
            level.ve_ks_added = 1;
            enhancements_ks_addbundle( "napalm_strike", "killstreak_napalm_strike_sat_mp" );
            enhancements_ks_addbundle( "vtol_warship", "killstreak_vtol_warship_sat_mp" );

            enhancements_ks_addbundle( "nuke", "killstreak_nuke_sat_wz" );
        }

        if ( istrue( level.killstreakdatainitialized ) ) level.ve_ks_unl++;
        if ( level.ve_ks_unl == 120 && istrue( level.ve_ks_added ) )
        {
            enhancements_ks_napalm();
            enhancements_ks_initstreak( "vtol_warship" );
            enhancements_ks_nuke();

            enhancements_ks_restore( "hellstorm_missile", "killstreak_hellstorm_missile_sat_mp" );
            enhancements_ks_restore( "bunker_buster", "killstreak_bunker_buster_sat_wz" );
            enhancements_ks_restore( "gas_strike", "killstreak_gas_strike_sat_mp" );
            enhancements_ks_restore( "isotope_core", "killstreak_isotope_core_sat_wz" );
            enhancements_ks_restore( "emp_blast", "killstreak_emp_blast_sat_mp" );
            enhancements_ks_restore( "radar_ping", "killstreak_radar_ping_sat_mp" );
            enhancements_ks_restore( "air_patrol", "killstreak_air_patrol_sat_mp" );
            enhancements_ks_restore( "sniper_drone", "killstreak_sniper_drone_sat_mp" );
            enhancements_ks_restore( "scrambler_drone_guard", "killstreak_scrambler_drone_guard_sat_wz" );
            enhancements_ks_restore( "missile_turret", "killstreak_missile_turret_sat_mp" );
            enhancements_ks_restore( "drone_formation_swarm", "killstreak_drone_formation_swarm_sat_mp" );

            enhancements_ks_restore( "skybreak", "killstreak_skybreak_sat_mp" );

            enhancements_ks_held_streaks();

            enhancements_ks_restore( "zm_bernard_primary", "killstreak_robot_controller_primary_sat_zm" );
            enhancements_ks_restore( "zm_bernard_secondary", "killstreak_robot_controller_secondary_sat_zm" );

            foreach ( ve_ks_r in [ "airdrop_escort", "assault_drone", "hover_jet", "radar_drone_overwatch", "cruise_predator" ] )
                enhancements_ks_restore_any( ve_ks_r );

            if ( isdefined( level.streakglobals.streakbundles[ "airdrop_escort" ] ) )
            {
                level.streakglobals.streakbundles[ "airdrop_escort" ].var_95c03ad691939ed9 = 0;

                killstreaks::registerkillstreakdamagedealingweapon( "airdrop_escort", level.streakglobals.streakbundles[ "airdrop_escort" ].var_442269833ef7493a ?? "airdrop_escort_turret_ballistics_mp", #"large" );
            }

            if ( !isdefined( level.sharedfuncs[ #"airdrop" ] ) ) level.sharedfuncs[ #"airdrop" ] = [];
            if ( !isdefined( level.sharedfuncs[ #"airdrop" ][ #"airdropmultipledropcrates" ] ) )
                level.sharedfuncs[ #"airdrop" ][ #"airdropmultipledropcrates" ] = &enhancements_airdrop_multiple_drop;
            enhancements_ks_multi_airstrike();
            enhancements_ks_watchdog();
            if ( isdefined( level.sharedfuncs ) && isdefined( level.sharedfuncs[ #"vehicle" ] ) )
                level.sharedfuncs[ #"vehicle" ][ #"spawnhelicopter" ] = &enhancements_spawnhelicopter;
            enhancements_ks_iron_rain();
            enhancements_ks_gunship();
            enhancements_ks_wrap_center( "hellstorm_missile" );
            enhancements_ks_wrap_center( "drone_swarm" );
            enhancements_ks_wrap_center( "drone_formation_swarm" );
            enhancements_ks_wrap_center( "air_patrol" );
            enhancements_ks_air_patrol_zombies();
            enhancements_ks_wrap_center( "chopper_support" );
            enhancements_ks_wrap_center( "attack_chopper" );
            enhancements_ks_wrap_center( "assault_chopper" );
            enhancements_ks_wrap_center( "dual_minigun_heli" );
            enhancements_ks_wrap_center( "chopper_gunner" );
            enhancements_ks_wrap_center( "chopper_door_gunner" );
            enhancements_ks_wrap_center( "gunship" );
            enhancements_ks_wrap_center( "vtol_warship" );
            enhancements_ks_wrap_center( "skybreak" );
            utility::registersharedfunc( #"vtol_warship", #"hash_cae65ac11ecaf3b7", &enhancements_arena_vtol_lift );

            if ( isdefined( level.mapiskillstreakallowed ) && !isdefined( level.ve_map_ks_allowed ) )
            {
                level.ve_map_ks_allowed = level.mapiskillstreakallowed;
                level.mapiskillstreakallowed = &enhancements_arena_ks_allowed;
            }
            enhancements_ks_hellstorm_zombies();

            enhancements_ks_slots();
            enhancements_ks_install_control_hooks();
            enhancements_ks_scaledmg();
            enhancements_ks_new_dmg();
        }

        if ( level.ve_ks_unl > 120 ) return;
        level.ve_ks_tot++;
        waitframe();
    }
}

function enhancements_mapcenter()
{
    if ( !isdefined( level.players ) || !isdefined( level.players[ 0 ] ) ) return;
    centerplayer = level.players[ 0 ];
    if ( isdefined( level.ve_ks_center_owner ) && isalive( level.ve_ks_center_owner )
        && gettime() < ( level.ve_ks_center_until ?? 0 ) )
        centerplayer = level.ve_ks_center_owner;
    level.mapcenter = centerplayer.origin;
    level.gunshiprotationorigin = centerplayer.origin;
    level.ve_mc_arena = enhancements_arena_at( centerplayer.origin );
    if ( isdefined( level.ve_mc_arena ) ) { level.mapcenter = level.ve_mc_arena.air; level.gunshiprotationorigin = level.ve_mc_arena.air; }
}

function enhancements_ks_wrap_center( ref )
{
    if ( !killstreaks::iskillstreakregistered( ref ) ) return;
    if ( !isdefined( level.ve_ks_center_triggers ) ) level.ve_ks_center_triggers = [];
    if ( isdefined( level.ve_ks_center_triggers[ ref ] ) ) return;
    level.ve_ks_center_triggers[ ref ] = level.killstreaksetups[ ref ].triggeredfunc;
    level.killstreaksetups[ ref ].triggeredfunc = &enhancements_ks_centered_trigger;
}

function enhancements_ks_centered_trigger( streakinfo )
{
    if ( !isdefined( streakinfo ) || !isdefined( streakinfo.streakname ) ) return false;
    original = level.ve_ks_center_triggers[ streakinfo.streakname ];
    if ( !isdefined( original ) ) return false;
    self enhancements_ks_clear_stale();
    level.ve_ks_center_owner = self;
    level.ve_ks_center_until = gettime() + 120000;
    level.ve_ct_center = self.origin;
    level.ve_ct_arena = enhancements_arena_at( self.origin );
    if ( isdefined( level.ve_ct_arena ) ) level.ve_ct_center = level.ve_ct_arena.air;

    level.mapcenter = level.ve_ct_center;
    level.gunshiprotationorigin = level.ve_ct_center;

    if ( isdefined( level.var_8b8da69164d7e6b9 ) )
        level.var_8b8da69164d7e6b9.cachelocation = level.ve_ct_center - ( 0, 0, 1000 );
    if ( streakinfo.streakname == "gunship" )
    {
        enhancements_arena_gunship( level.ve_ct_arena );
        foreach ( rig in level.gunshiprigs ?? [] )
        {
            if ( !isdefined( rig ) ) continue;
            rig dontinterpolate();
            rig.origin = level.ve_ct_center;
        }
    }

    if ( streakinfo.streakname == "vtol_warship" && isdefined( level.ve_ct_arena ) )
    {
        streakinfo.custom_entrance_func = &enhancements_arena_vtol_entrance;
        if ( !isdefined( level.ve_ct_structs ) ) level.ve_ct_structs = level.heli_structs_entrances;
        level.heli_structs_entrances = [];
        level.ve_ct_users = ( level.ve_ct_users ?? 0 ) + 1;
        self.ve_ct_vtol = 1;
        level.ve_ct_w = spawnstruct();
        level.ve_ct_w.player = self;
        level.ve_ct_w thread enhancements_ks_centered_restore();
    }

    if ( streakinfo.streakname == "skybreak" && isdefined( level.streakglobals.streakbundles[ "skybreak" ] ) )
    {
        if ( !isdefined( level.ve_sb_default ) ) level.ve_sb_default = level.streakglobals.streakbundles[ "skybreak" ].skybreakspawnheightoffset ?? 5000;
        level.streakglobals.streakbundles[ "skybreak" ].skybreakspawnheightoffset = isdefined( level.ve_ct_arena ) ? getdvarint( @"vega_arena_sb_z", 1500 ) : level.ve_sb_default;
    }
    self.ve_ct_result = self [[ original ]]( streakinfo );
    self.ve_ct_vtol = undefined;
    return self.ve_ct_result;
}

function enhancements_ks_clear_stale()
{
    if ( istrue( self.isjuggernaut ) || isdefined( self.vehicle ) || istrue( self.isdeploying ) ) return;
    self.usingremote = undefined;
    if ( !istrue( level.gunshipinuse ) ) self val::reset_all( "gunship_weap_swap_safety" );
    self val::reset_all( "driving_valkyrie_rocket" );
    self val::reset_all( "usingRemote" );
    level.ve_cs_tab = makeweapon( "sat_ks_remote_device_mp", getweapondefaultattachments( "sat_ks_remote_device_mp" ) );
    if ( self hasweapon( level.ve_cs_tab ) && self getcurrentweapon() != level.ve_cs_tab ) self takeweapon( level.ve_cs_tab );
}

function enhancements_ks_centered_restore()
{
    level endon( #"game_ended" );
    while ( isdefined( self.player ) && istrue( self.player.ve_ct_vtol ) ) wait 0.25;
    level.ve_ct_users = max( 0, ( level.ve_ct_users ?? 1 ) - 1 );
    if ( level.ve_ct_users == 0 && isdefined( level.ve_ct_structs ) ) { level.heli_structs_entrances = level.ve_ct_structs; level.ve_ct_structs = undefined; }
}

function enhancements_ks_air_patrol_zombies()
{
    if ( !killstreaks::iskillstreakregistered( "air_patrol" ) ) return;
    if ( isdefined( level.ve_air_patrol_trigger ) ) return;
    level.ve_air_patrol_trigger = level.killstreaksetups[ "air_patrol" ].triggeredfunc;
    level.killstreaksetups[ "air_patrol" ].triggeredfunc = &enhancements_air_patrol_trigger;
}

function enhancements_ks_watchdog()
{
    enhancements_ks_init_state();

    if ( !isdefined( level.choppersupports ) ) chopper_support::init();

    if ( !isdefined( level.heli_structs_entrances ) ) level.heli_structs_entrances = [];
    if ( !isdefined( level.heli_structs_goals ) ) level.heli_structs_goals = [];
    if ( !isdefined( level.heli_structs_paths ) ) level.heli_structs_paths = [];
    if ( !isdefined( level.killstreaksetups ) ) level.killstreaksetups = [];
    if ( !isdefined( level.killstreaksetups[ "chopper_support" ] ) )
        level.killstreaksetups[ "chopper_support" ] = { #triggeredfunc:&enhancements_watchdog_trigger };
    else
        level.killstreaksetups[ "chopper_support" ].triggeredfunc = &enhancements_watchdog_trigger;

    if ( isdefined( level.gametypebundle ) ) level.gametypebundle.chopperkillstreakexcludeplayers = 1;
}

function enhancements_ks_iron_rain()
{
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.streakbundles[ "drone_formation_swarm" ] ) ) return;
    if ( !istrue( level.ve_iron_state ) )
    {
        drone_formation_swarm::drone_formation_swarm_init();
        level.ve_iron_state = 1;
    }
    if ( !isdefined( level.killstreaksetups ) ) level.killstreaksetups = [];
    if ( !isdefined( level.killstreaksetups[ "drone_formation_swarm" ] ) )
        level.killstreaksetups[ "drone_formation_swarm" ] = { #triggeredfunc:&drone_formation_swarm::function_1a6d6bacdf54a2b9 };
    else
        level.killstreaksetups[ "drone_formation_swarm" ].triggeredfunc = &drone_formation_swarm::function_1a6d6bacdf54a2b9;
}

function enhancements_watchdog_trigger( streakinfo )
{

    enhancements_watchdog_prune();
    if ( level.choppersupports.size >= 2 )
    {
        return false;
    }

    level.ve_wd_off = ( 0, 0, 1750 );
    level.ve_wd_start = self.origin - anglestoforward( self.angles ) * 15000 + level.ve_wd_off;
    level.ve_wd_goal = self.origin + anglestoforward( self.angles ) * 2000 + level.ve_wd_off;

    level.ve_wd_c = utility::callsharedfunc( #"vehicle", #"spawnhelicopter", self, level.ve_wd_start, self.angles, "veh_chopper_support_mp", "veh_sat_mil_heli_light_attack_streak" );
    if ( !isdefined( level.ve_wd_c ) )
    {
        return false;
    }
    level.ve_wd_c.speed = 100;
    level.ve_wd_c.accel = 50;
    level.ve_wd_c.lifetime = 45;
    level.ve_wd_c.team = self.team;
    level.ve_wd_c.owner = self;
    level.ve_wd_c.angles = self.angles;
    level.ve_wd_c.streakinfo = streakinfo;
    level.ve_wd_c.streakname = streakinfo.streakname;
    level.ve_wd_c.flaresreservecount = 1;
    level.ve_wd_c.pathstart = level.ve_wd_start;
    level.ve_wd_c.pathgoal = level.ve_wd_goal;
    level.ve_wd_c.currentaction = "patrol";
    level.ve_wd_c.currenttarget = undefined;
    level.ve_wd_c.heightoffset = level.ve_wd_off;
    level.ve_wd_c.crashoffset = 1000;
    level.ve_wd_c.stage1accradius = 50;
    level.ve_wd_c.stage2accradius = 25;
    level.ve_wd_c.stage3accradius = undefined;
    level.ve_wd_c.minshotstostage2acc = 7;
    level.ve_wd_c.minshotstostage3acc = 12;
    level.ve_wd_c.health = 3500;
    level.ve_wd_c.maxhealth = 3500;
    level.ve_wd_c.currenthealth = 3500;
    level.ve_wd_c.patrolfunc = &enhancements_watchdog_patrol;
    level.ve_wd_c.gettargetfunc = &enhancements_watchdog_targets;
    level.choppersupports[ level.choppersupports.size ] = level.ve_wd_c;
    level.ve_wd_c thread enhancements_watchdog_build( self, streakinfo );
    return true;
}

function enhancements_watchdog_build( owner, streakinfo )
{
    self thread enhancements_watchdog_fly( owner );
    self thread enhancements_watchdog_turrets( owner, streakinfo );
    self thread enhancements_watchdog_patrol( 1 );
    self thread enhancements_watchdog_life();
}

function enhancements_watchdog_fly( owner )
{
    self endon( #"death" );
    self setvehicleteam( self.team );
    self setmaxpitchroll( 15, 15 );
    self vehicle_setspeed( self.speed, self.accel );
    self sethoverparams( 50, 5, 2.5 );
    self setturningability( 0.5 );
    self setyawspeed( 100, 25, 25, 0.1 );
    self setotherent( owner );
    self setcandamage( 1 );
    self setneargoalnotifydist( 768 );
    self setvehgoalpos( self.pathgoal, 1 );
    self setscriptablepartstate( "blinking_lights", "on", 0 );
    self setscriptablepartstate( "engine", "on", 0 );
}

function enhancements_watchdog_turrets( owner, streakinfo )
{
    self endon( #"death" );
    self.frontturret = enhancements_watchdog_turret( owner, streakinfo, "tag_turret_front", "front_turret" );
    self.rearturret = enhancements_watchdog_turret( owner, streakinfo, "tag_turret_rear", "rear_turret" );
}

function enhancements_watchdog_turret( owner, streakinfo, tag, name )
{
    turret = spawnturret( "misc_turret", self gettagorigin( tag ), "chopper_support_turret_mp" );
    if ( !isdefined( turret ) ) return undefined;
    turret setmodel( "veh9_mil_air_heli_ahotel64_turret" );
    turret.owner = owner;
    turret.team = owner.team;
    turret.angles = self.angles;
    turret.streakinfo = streakinfo;
    turret.turreton = 1;
    turret.name = name;
    turret.attackingtarget = undefined;
    turret linkto( self );
    turret setturretteam( owner.team );
    turret setturretmodechangewait( 0 );
    turret setmode( "manual" );
    turret setotherent( owner );
    turret setdefaultdroppitch( 45 );
    turret.groundtargetent = spawn( "script_model", self.origin );
    turret.groundtargetent setmodel( "tag_origin" );
    turret.groundtargetent dontinterpolate();
    return turret;
}

function enhancements_watchdog_life()
{
    level endon( #"game_ended" );
    self endon( #"death" );
    wait self.lifetime;
    self notify( #"leaving" );
    self setvehgoalpos( self.origin + anglestoforward( self.angles ) * 20000 + ( 0, 0, 4000 ), 1 );
    wait 8;
    if ( isdefined( self ) ) self delete();
}

function enhancements_watchdog_prune()
{
    if ( !isdefined( level.choppersupports ) ) level.choppersupports = [];
    live = [];
    foreach ( chopper in level.choppersupports )
    {
        if ( !isdefined( chopper ) ) continue;
        live[ live.size ] = chopper;
    }
    level.choppersupports = live;
}

function enhancements_watchdog_guard()
{
    if ( !isdefined( level.choppersupports ) || level.choppersupports.size == 0 ) return;
    level.ve_wd_stamped = undefined;
    foreach ( chopper in level.choppersupports )
    {
        if ( !isdefined( chopper ) || !isdefined( chopper.owner ) ) continue;
        if ( !istrue( chopper.ve_zm_targeting ) )
        {
            chopper.ve_zm_targeting = 1;
            chopper.patrolfunc = &enhancements_watchdog_patrol;
            chopper.gettargetfunc = &enhancements_watchdog_targets;
        }
        level.ve_wd_want = ( isdefined( chopper.owner.team ) && chopper.owner.team == "axis" ) ? "allies" : "axis";
        if ( level.ve_wd_stamped === level.ve_wd_want ) continue;
        level.ve_wd_stamped = level.ve_wd_want;
        enhancements_watchdog_stamp( chopper.owner );
    }
}

function enhancements_watchdog_stamp( owner )
{
    level.ve_wd_team = ( isdefined( owner.team ) && owner.team == "axis" ) ? "allies" : "axis";
    foreach ( zombie in getaiarray() )
    {
        if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
        zombie.sessionstate = "playing";
        if ( !isdefined( zombie.pers ) ) zombie.pers = [];
        zombie.pers[ "team" ] = level.ve_wd_team;
    }
}

function enhancements_watchdog_targets()
{
    targets = [];
    foreach ( zombie in getaiarray() )
    {
        if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
        if ( distance2dsquared( self.origin, zombie.origin ) > 36000000 ) continue;
        targets[ targets.size ] = zombie;
    }
    return targets;
}

function enhancements_watchdog_patrol( initialpatrol )
{
    self endon( #"death" );
    self endon( #"leaving" );
    self endon( #"crashing" );
    self endon( #"engaging_target" );
    if ( isdefined( self.owner ) ) self.owner endon( #"disconnect" );
    self.currentaction = "patrol";
    self clearlookatent();
    self setneargoalnotifydist( 500 );
    while ( true )
    {
        if ( self.currentaction == "attacking" )
        {
            waitframe();
            continue;
        }
        spot = enhancements_watchdog_center();
        if ( isdefined( spot ) ) chopper_support::choppersupport_movetolocation( spot );
        wait 0.1;
    }
}

function enhancements_watchdog_center()
{
    if ( isdefined( self.owner ) )
    {
        self.ve_wd_arena = enhancements_arena_at( self.owner.origin );
        if ( isdefined( self.ve_wd_arena ) ) return self.ve_wd_arena.air;
    }
    self.ve_wd_sum = ( 0, 0, 0 );
    self.ve_wd_count = 0;
    foreach ( zombie in getaiarray() )
    {
        if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
        self.ve_wd_sum = self.ve_wd_sum + zombie.origin;
        self.ve_wd_count = self.ve_wd_count + 1;
    }
    if ( self.ve_wd_count > 0 ) return self.ve_wd_sum / self.ve_wd_count;
    if ( isdefined( self.owner ) ) return self.owner.origin;
    return undefined;
}

function enhancements_air_patrol_trigger( streakinfo )
{
    if ( !isdefined( self ) || !isalive( self ) || !isdefined( level.ve_air_patrol_trigger ) ) return false;
    self.ve_ap_result = self [[ level.ve_air_patrol_trigger ]]( streakinfo );
    if ( istrue( self.ve_ap_result ) ) self thread enhancements_air_patrol_attack_zombies();
    return self.ve_ap_result;
}

function enhancements_air_patrol_attack_zombies()
{
    level endon( #"game_ended" );
    self endon( #"disconnect" );
    for ( self.ve_ap_pass = 0; self.ve_ap_pass < 15; self.ve_ap_pass++ )
    {
        self.ve_ap_hits = 0;
        foreach ( zombie in getaiarray() )
        {
            if ( self.ve_ap_hits >= 4 ) break;
            if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
            if ( isdefined( zombie.team ) && isdefined( self.team ) && zombie.team == self.team ) continue;
            if ( zombie.aicategory === "boss" ) continue;
            self.ve_ap_dmg = max( 250, int( zombie.maxhealth * 0.35 ) );
            zombie dodamage( self.ve_ap_dmg, zombie.origin, self, undefined, "MOD_EXPLOSIVE", undefined );
            self.ve_ap_hits = self.ve_ap_hits + 1;
        }
        wait 1;
    }
}

function enhancements_ks_hellstorm_zombies()
{
    if ( !isdefined( level.sharedfuncs ) ) return;
    if ( !isdefined( level.sharedfuncs[ #"killstreak" ] ) ) level.sharedfuncs[ #"killstreak" ] = [];
    if ( !isdefined( level.sharedfuncs[ #"hellstorm_missile" ] ) ) level.sharedfuncs[ #"hellstorm_missile" ] = [];
    level.sharedfuncs[ #"killstreak" ][ #"hash_b48d25f031e6955c" ] = &enhancements_ks_player_origin;
    level.sharedfuncs[ #"hellstorm_missile" ][ #"charactertargets" ] = &enhancements_ks_zombie_targets;

}

function enhancements_ks_player_origin()
{
    self.ve_hs_arena = enhancements_arena_at( self.origin );
    if ( isdefined( self.ve_hs_arena ) ) return self.ve_hs_arena.ground;
    return self.origin;
}

function enhancements_ks_zombie_targets()
{
    return getaiarray();
}

function enhancements_vtol_guard()
{
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || istrue( player.ve_vtol_watch ) ) continue;
        player.ve_vtol_watch = 1;
        player thread enhancements_vtol_watch();
    }
}

function enhancements_vtol_watch()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    while ( true )
    {
        self waittill( #"chopper_gunner_used" );

        if ( isdefined( self.vehicle ) && isdefined( self.vehicle.oob ) ) outofbounds::enableoobimmunity( self.vehicle );
        self enhancements_ks_control_god( 1 );
        if ( !enhancements_ks_allow_targeting( self ) ) self val::set( "ve_vtol_ignore", "ignoreme", 1 );
        self thread enhancements_vtol_failsafe();
        if ( getdvarint( @"vega_vtol_alt", 0 ) ) self thread enhancements_vtol_altitude();
        self waittill( #"vtolwarship_returning_player" );
        self notify( #"ve_vtol_done" );
        self val::reset( "ve_vtol_ignore", "ignoreme" );
        self enhancements_ks_control_god( 0 );
    }
}

function enhancements_vtol_altitude()
{
    self endon( #"disconnect" );
    self endon( #"ve_vtol_done" );
    ve_mode = 0;
    ve_held = 0;
    while ( isalive( self ) )
    {
        ve_veh = self.vehicle;
        if ( !isdefined( ve_veh ) )
        {
            break;
        }
        ve_asc = ve_veh vehicle_getinputvalue( 3 ) ?? 0;
        ve_up = istrue( self flyupbuttonpressed() );
        ve_down = istrue( self flydownbuttonpressed() );
        ve_dir = 0;
        if ( ve_asc > 0.2 || ve_up ) ve_dir = 1;
        else if ( ve_asc < -0.2 || ve_down ) ve_dir = -1;

        ve_veh.ve_alt_base = ve_veh.ve_alt_base ?? ve_veh.origin[ 2 ];
        ve_floor = ve_veh.ve_alt_base - 1500;
        ve_ceil = ve_veh.ve_alt_base + 4000;
        if ( ( ve_dir > 0 && ve_veh.origin[ 2 ] >= ve_ceil ) || ( ve_dir < 0 && ve_veh.origin[ 2 ] <= ve_floor ) ) ve_dir = 0;

        if ( ve_dir == 0 )
        {
            if ( ve_held && ve_mode == 1 ) ve_veh vehphys_setdefaultmotion();
            ve_held = 0;
            waitframe();
            continue;
        }

        if ( !ve_held )
        {
            ve_held = 1;
            ve_start_z = ve_veh.origin[ 2 ];
            ve_start_t = gettime();
            if ( ve_mode == 1 ) ve_veh vehphys_forcekeyframedmotion();
        }

        if ( ve_mode == 0 )
        {
            ve_veh vehphys_impulse( ( 0, 0, ve_dir ), 255, 1 );
            if ( gettime() - ve_start_t > 500 && abs( ve_veh.origin[ 2 ] - ve_start_z ) < 20 )
            {
                ve_mode = 1;
                ve_veh vehphys_forcekeyframedmotion();
            }
        }
        else
        {
            ve_veh VehPhys_SetKeyframeTransform( ve_veh.origin + ( 0, 0, ve_dir * 25 ), ve_veh.angles );
        }
        waitframe();
    }
    if ( ve_held && ve_mode == 1 && isdefined( self.vehicle ) ) self.vehicle vehphys_setdefaultmotion();
}

function enhancements_vtol_failsafe()
{
    self endon( #"disconnect" );
    self endon( #"ve_vtol_done" );
    for ( ve_vt = 0; ve_vt < 90; ve_vt++ )
    {
        if ( !isalive( self ) ) break;
        wait 1;
    }
    self val::reset( "ve_vtol_ignore", "ignoreme" );
    self enhancements_ks_control_god( 0 );
}

function enhancements_ks_nuke()
{

    if ( killstreaks::iskillstreakregistered( "nuke" ) )
    {

        level.killstreaksetups[ "nuke" ].triggeredfunc = &enhancements_zm_nuke;
    }
    else
        killstreaks::registerkillstreak( "nuke", &enhancements_zm_nuke );

    if ( isdefined( level.streakglobals ) && !isdefined( level.streakglobals.streakbundles[ "nuke_select_location" ] ) )
        level.streakglobals.streakbundles[ "nuke_select_location" ] = level.streakglobals.streakbundles[ "nuke" ];
    if ( killstreaks::iskillstreakregistered( "nuke_select_location" ) )
        level.killstreaksetups[ "nuke_select_location" ].triggeredfunc = &enhancements_zm_nuke;
    else
        killstreaks::registerkillstreak( "nuke_select_location", &enhancements_zm_nuke );
    level.ve_ks_unlhit++;
}

function enhancements_zm_nuke( streakinfo )
{
    if ( !isdefined( self ) || !isalive( self ) ) return false;
    self thread enhancements_nuke_run( streakinfo );
    return true;
}

function enhancements_nuke_run( streakinfo )
{
    level endon( #"game_ended" );
    level.ve_nk_bundle = undefined;
    if ( isdefined( level.streakglobals ) && isdefined( level.streakglobals.streakbundles[ "nuke" ] ) )
        level.ve_nk_bundle = level.streakglobals.streakbundles[ "nuke" ];
    level.ve_nk_goal = enhancements_nuke_pos( self );
    level.ve_nk_clock = spawn( "script_origin", level.ve_nk_goal + ( 0, 0, 100 ) );
    if ( !isdefined( level.ve_nk_clock ) ) return;
    level.ve_nk_clock.ve_goal = level.ve_nk_goal;
    level.ve_nk_clock.ve_bundle = level.ve_nk_bundle;
    level.ve_nk_clock.ve_owner_num = self getentitynumber();
    level.ve_nk_clock thread enhancements_nuke_strike();
}

function enhancements_nuke_strike()
{
    level endon( #"game_ended" );
    self.ve_travel = 7.9;
    if ( isdefined( self.ve_bundle ) && isdefined( self.ve_bundle.nukeprojectiletraveltime ) )
        self.ve_travel = self.ve_bundle.nukeprojectiletraveltime;
    if ( isdefined( level.ve_pw_goal ) ) self.ve_travel = 5;

    if ( isdefined( self.ve_bundle ) && isdefined( self.ve_bundle.nukesirensound ) )
        self playsound( self.ve_bundle.nukesirensound );
    else
        self playsound( #"ks_nuke_siren" );

    self.ve_hud = !isdefined( level.ve_pw_goal );
    if ( self.ve_hud )
    {
        level.ve_nk_live = ( level.ve_nk_live ?? 0 ) + 1;
        setomnvar( "ui_nuke_timer_type", 0 );
        setomnvar( "ui_nuke_countdown_active", 1 );
        setomnvar( "ui_nuke_player_id", self.ve_owner_num );
        setomnvar( "ui_nuke_end_milliseconds", int( gettime() + self.ve_travel * 1000 ) );
    }

    self.ve_weaponref = "nuke_multi_sat_mp";
    if ( isdefined( self.ve_bundle ) && isdefined( self.ve_bundle.nukeprojectileweapon ) )
        self.ve_weaponref = self.ve_bundle.nukeprojectileweapon;
    self.ve_start = self.ve_goal + ( 0, 0, 6000 );
    self.ve_gravity = ( 0, 0, -1 * getdvarfloat( @"bg_gravity", 800 ) );
    self.ve_velocity = ( self.ve_goal - 0.5 * self.ve_gravity * squared( self.ve_travel ) - self.ve_start ) / self.ve_travel;
    self.ve_warhead = magicgrenademanual( self.ve_weaponref, self.ve_start, self.ve_velocity, self.ve_travel );
    if ( isdefined( self.ve_warhead ) && self.ve_warhead getscriptablehaspart( #"launch" ) )
        self.ve_warhead setscriptablepartstate( #"launch", #"on", 0 );
    wait self.ve_travel;

    if ( self.ve_hud )
    {
        level.ve_nk_live = max( 0, ( level.ve_nk_live ?? 1 ) - 1 );
        if ( level.ve_nk_live == 0 ) setomnvar( "ui_nuke_countdown_active", -1 );
    }
    if ( isdefined( self.ve_warhead ) )
    {

        self.ve_warhead detonate();

    }

    enhancements_nuke_fx( self.ve_goal, self.ve_bundle );
    self.ve_ents = level.ve_nk_ents;

    earthquake( 0.4, 1.5, self.ve_goal, 100000 );
    visionsetnaked( "nuke_global_flash", 0.05 );

    pbgpostfxbundlestart( #"all", "sat_mp_nuke_ramp_up" );

    self.ve_mix = undefined;
    if ( isdefined( self.ve_bundle ) && isdefined( self.ve_bundle.var_78651b78e6419e7e ) )
    {
        self.ve_mix = self.ve_bundle.var_78651b78e6419e7e;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) ) continue;
            player setsoundsubmix( self.ve_mix, 6 );
        }
    }

    level thread zm_quest::nuke_zombies( 0 );
    level thread enhancements_nuke_end_round();
    wait 3;
    visionsetnaked( "", 2 );
    pbgpostfxbundleend( #"all", "sat_mp_nuke_ramp_up" );

    if ( isdefined( self.ve_mix ) )
    {
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) ) continue;
            player clearsoundsubmix( self.ve_mix );
        }
        self.ve_mix = undefined;
    }
    wait 10;
    foreach ( ent in self.ve_ents ?? [] )
        if ( isdefined( ent ) ) ent delete();
    self delete();
}

function enhancements_nuke_pos( owner )
{
    if ( isdefined( level.ve_pw_goal ) ) return level.ve_pw_goal;

    level.ve_nk_arena = enhancements_arena_at( owner.origin );
    if ( isdefined( level.ve_nk_arena ) && isdefined( level.ve_nk_arena.nuke ) ) return level.ve_nk_arena.nuke;
    level.ve_nk_dvar = getdvar( "vega_nuke_pos", "88 2633 688" );

    if ( level.ve_nk_dvar == "88 2633 688" )
    {
        if ( "" + level.mapname == "zm_sat_ruby" ) level.ve_nk_dvar = "-5241 -35 242";
        else if ( "" + level.mapname == "zm_sat_locust" ) level.ve_nk_dvar = "-6326 4926 3887";
    }
    level.ve_nk_p = strtok( level.ve_nk_dvar, " " );
    if ( level.ve_nk_p.size != 3 ) return owner.origin;
    return ( int( level.ve_nk_p[ 0 ] ), int( level.ve_nk_p[ 1 ] ), int( level.ve_nk_p[ 2 ] ) );
}

function enhancements_nuke_fx( goal, bundle )
{
    level.ve_nk_ents = [];
    level.ve_nk_hit = "";
    enhancements_nuke_try( "ks_nuke_mp", #"explode", #"on", goal, "ks_nuke_mp" );
    level.ve_nk_bomb = "veh_sat_mil_air_missile_mirv_warhead_rig";
    if ( isdefined( bundle ) && isdefined( bundle.nukebombmodel ) ) level.ve_nk_bomb = bundle.nukebombmodel;
    enhancements_nuke_try( level.ve_nk_bomb, #"payload", #"detonate", goal, "mirv-payload" );
    enhancements_nuke_try( level.ve_nk_bomb, #"blast", #"blast", goal, "mirv-blast" );
    enhancements_nuke_try( level.ve_nk_bomb, #"last_explode", #"on", goal, "mirv-last" );

    foreach ( player in level.players )
    {
        if ( !isdefined( player ) ) continue;

        player playsoundevent( %"sndevent_vault_clear_blast" );
        player playsoundevent( %"sndevent_powerup_nuke" );
    }
    if ( level.ve_nk_hit != "" ) return;

    foreach ( offset in [ ( 0, 0, 0 ), ( 600, 0, 0 ), ( -600, 0, 0 ), ( 0, 600, 0 ), ( 0, -600, 0 ) ] )
    {
        enhancements_nuke_try( "killstreak_napalm_strike_sat_mp", "explode", "on", goal + offset, "" );
        enhancements_nuke_try( "killstreak_napalm_strike_sat_mp", "explodeSFXLarge", "on", goal + offset, "" );
    }
}

function enhancements_nuke_try( model, part, state, pos, label )
{
    level.ve_nk_e = spawn( "script_model", pos );
    level.ve_nk_e setmodel( model );
    if ( !level.ve_nk_e getscriptablehaspart( part ) )
    {
        level.ve_nk_e delete();
        return;
    }
    level.ve_nk_e setscriptablepartstate( part, state, 0 );
    level.ve_nk_ents[ level.ve_nk_ents.size ] = level.ve_nk_e;
    if ( label != "" ) level.ve_nk_hit = level.ve_nk_hit + label + " ";
}

function enhancements_spawnhelicopter( owner, origin, angles, vehicletype, modelname )
{
    level.ve_heli = spawnhelicopter( owner, origin, angles, vehicletype, modelname );
    if ( vehicletype != "veh_chopper_support_mp" ) return level.ve_heli;
    if ( isdefined( level.ve_heli ) )
    {
        return level.ve_heli;
    }
    level.ve_heli = spawnhelicopter( owner, origin, angles, vehicletype, "veh_sat_mil_heli_light_attack_streak" );
    if ( isdefined( level.ve_heli ) )
    {
        return level.ve_heli;
    }
    level.ve_heli = spawnhelicopter( owner, origin, angles, "veh_sat_vtol_warship_mp", "veh_sat_mil_heli_light_attack_streak" );
    return level.ve_heli;
}

function enhancements_ks_gunship_interior_scene( scenename )
{
    if ( !isdefined( scenename ) ) return;
    scene::add_scene_func( scenename, &enhancements_ks_gunship_interior, "callback_play" );
}

function enhancements_ks_gunship_interior()
{
    self.ve_plane = self scene::get_entity( "Prop 3" );
    if ( !isdefined( self.ve_plane ) || isdefined( self.ve_interior ) ) return;

    self.ve_interior = spawn( "script_model", self.ve_plane.origin );
    if ( !isdefined( self.ve_interior ) ) return;
    self.ve_interior.angles = self.ve_plane.angles;
    self.ve_interior setmodel( "veh_t10_mil_air_gunboat_interior" );
    self.ve_interior linkto( self.ve_plane, "tag_origin", ( 0, 0, 0 ), ( 0, 0, 0 ) );

    while ( isdefined( self.ve_plane ) ) waitframe();
    if ( isdefined( self.ve_interior ) ) self.ve_interior delete();
}

function enhancements_ks_gunship()
{
    enhancements_ks_addbundle( "gunship", "killstreak_gunship_sat_mp" );
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.streakbundles[ "gunship" ] ) ) return;

    level.streakglobals.streakbundles[ "gunship" ].gunshipenablebombdrop = 1;
    enhancements_ks_gunship_interior_scene( level.streakglobals.streakbundles[ "gunship" ].gunshipintroscene );
    enhancements_ks_gunship_interior_scene( level.streakglobals.streakbundles[ "gunship" ].gunshipoutroscene );
    enhancements_ks_gunship_interior_scene( level.streakglobals.streakbundles[ "gunship" ].gunshipcrashsequencescene );
    if ( killstreaks::iskillstreakregistered( "gunship" ) )
    {
        if ( isdefined( level.gunshipsettings ) ) level.gunshipsettings.gunshipenablebombdrop = 1;
        return;
    }
    gunship::init();
    if ( isdefined( level.gunshipsettings ) ) level.gunshipsettings.gunshipenablebombdrop = 1;
    level.ve_ks_unlhit++;
}

function enhancements_ks_vehammo()
{
    if ( !isdefined( level.players ) ) return;
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || !isdefined( player.vehicle ) ) continue;
        level.ve_va_v = player.vehicle;
        if ( !isdefined( level.ve_va_v.streakinfo ) ) continue;

        if ( level.ve_va_v.streakinfo.streakname == "vtol_warship" )
        {
            if ( ( level.ve_va_v.nummissilesfired ?? 0 ) <= 0 ) { level.ve_va_v.ve_reload_at = undefined; continue; }
            if ( !isdefined( level.ve_va_v.ve_reload_at ) ) level.ve_va_v.ve_reload_at = gettime() + 3000;
            if ( gettime() < level.ve_va_v.ve_reload_at ) continue;
            level.ve_va_v.nummissilesfired--;
            level.ve_va_v.ve_reload_at = gettime() + 3000;
            player setclientomnvar( "ui_killstreak_weapon_1_ammo", ( level.ve_va_v.streakinfo.bundle.vtolwarship_nummissilesmax ?? 6 ) - level.ve_va_v.nummissilesfired );
            continue;
        }
        if ( level.ve_va_v.streakinfo.streakname != "sniper_drone" ) continue;
        level.ve_va_c = level.ve_va_v GetVehAmmoInClip();
        if ( !isdefined( level.ve_va_c ) ) continue;
        if ( level.ve_va_c > ( level.ve_va_v.ve_maxclip ?? 0 ) ) level.ve_va_v.ve_maxclip = level.ve_va_c;
        if ( level.ve_va_c < level.ve_va_v.ve_maxclip ) level.ve_va_v reloadvehweapon();
    }
}

function enhancements_ks_scaledmg()
{
    if ( !isdefined( level.weapon_specific_damage_modifiers ) ) level.weapon_specific_damage_modifiers = [];
    level.ve_dmg_n = 0;
    foreach ( weaponname, streakname in level.killstreakweaponmap ?? [] )
    {
        enhancements_ks_dmgweapon( weaponname );
        level.ve_dmg_n++;
    }
    level.ve_vtol_bundle = undefined;
    if ( isdefined( level.streakglobals ) && isdefined( level.streakglobals.streakbundles ) ) level.ve_vtol_bundle = level.streakglobals.streakbundles[ "vtol_warship" ];
    if ( isdefined( level.ve_vtol_bundle ) )
    {
        level.weapon_specific_damage_modifiers[ "sat_vtol_warship_proj_mp" ] = &enhancements_vtol_hit;
        level.weapon_specific_damage_modifiers[ "vtol_warship_turret_mp" ] = &enhancements_vtol_hit;
        level.weapon_specific_damage_modifiers[ level.ve_vtol_bundle.vtolwarship_turret ?? "vtol_warship_turret_mp" ] = &enhancements_vtol_hit;
        level.weapon_specific_damage_modifiers[ level.ve_vtol_bundle.vtolwarship_missile ?? "sat_vtol_warship_proj_mp" ] = &enhancements_vtol_hit;
    }
}

function enhancements_ks_new_dmg()
{
    foreach ( ve_nd_name in [ "cruise_proj_valkyrie_sat_mp", "sat_ks_sniper_briefcase_mp", "auto_drone_proj_mp", "skewer_proj_mp", "sat_ks_mega_deathmachine_zm" ] )
        enhancements_ks_dmgweapon( ve_nd_name );
    enhancements_ks_dmgweapon( utility::get_scripted_weapon_name( #"mega_death_machine_gun" ) );
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.streakbundles ) ) return;
    level.ve_nd_b = level.streakglobals.streakbundles;
    if ( isdefined( level.ve_nd_b[ "valkyrie_rocket" ] ) ) enhancements_ks_dmgweapon( level.ve_nd_b[ "valkyrie_rocket" ].valkyrierocketprojectileweapon );
    if ( isdefined( level.ve_nd_b[ "sniper_briefcase" ] ) ) enhancements_ks_dmgweapon( level.ve_nd_b[ "sniper_briefcase" ].deployweaponname );
    if ( isdefined( level.ve_nd_b[ "auto_drone" ] ) ) enhancements_ks_dmgweapon( level.ve_nd_b[ "auto_drone" ].auto_drone_weapon );
    if ( isdefined( level.ve_nd_b[ "skewer" ] ) ) enhancements_ks_dmgweapon( level.ve_nd_b[ "skewer" ].projectileweapon );
    if ( isdefined( level.ve_nd_b[ "mega_death_machine_gun" ] ) ) enhancements_ks_dmgweapon( level.ve_nd_b[ "mega_death_machine_gun" ].deathmachinebulletweapon );
}

function enhancements_ks_slots()
{
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.streakbundles ) ) return;
    if ( !isdefined( level.streakglobals.streakindexbyref ) ) level.streakglobals.streakindexbyref = [];

    level.ve_ks_ui_alias = [];
    level.ve_ks_ui_alias[ "napalm_strike" ] = "toma_strike";
    level.ve_ks_ui_alias[ "precision_airstrike" ] = "toma_strike";
    level.ve_ks_ui_alias[ "multi_airstrike" ] = "toma_strike";
    level.ve_ks_ui_alias[ "bunker_buster" ] = "toma_strike";
    level.ve_ks_ui_alias[ "isotope_core" ] = "hand_cannon";
    level.ve_ks_ui_alias[ "nuke" ] = "mangler_cannon";
    level.ve_ks_ui_alias[ "vtol_warship" ] = "remote_robot";
    level.ve_ks_ui_alias[ "sniper_drone" ] = "ground_drone_unit";
    level.ve_ks_ui_alias[ "remote_robot" ] = "remote_robot";
    level.ve_ks_ui_alias[ "emp_blast" ] = "remote_turret";
    level.ve_ks_ui_alias[ "gas_strike" ] = "toma_strike";
    level.ve_ks_ui_alias[ "air_patrol" ] = "dawg";
    level.ve_ks_ui_alias[ "missile_turret" ] = "remote_turret";
    level.ve_ks_ui_alias[ "hellstorm_missile" ] = "toma_strike";
    level.ve_ks_ui_alias[ "drone_formation_swarm" ] = "dawg";
    level.ve_ks_ui_alias[ "skybreak" ] = "remote_robot";
    level.ve_ks_ui_alias[ "gunship" ] = "remote_robot";
    level.ve_ks_ui_alias[ "valkyrie_rocket" ] = "war_machine_launcher";
    level.ve_ks_ui_alias[ "sniper_briefcase" ] = "hand_cannon";
    level.ve_ks_ui_alias[ "auto_drone" ] = "toma_strike";
    level.ve_ks_ui_alias[ "skewer" ] = "toma_strike";

    level.ve_slot_fallback = undefined;
    foreach ( native_ref, native_index in level.streakglobals.streakindexbyref )
    {
        if ( native_index > 0 && killstreaks::iskillstreakregistered( native_ref ) )
        {
            level.ve_slot_fallback = native_index;
            break;
        }
    }
    level.ve_slot_n = 0;
    level.ve_slot_fallbacks = 0;
    foreach ( ref, bundle in level.streakglobals.streakbundles )
    {

        if ( ( level.streakglobals.streakindexbyref[ ref ] ?? 0 ) > 0 ) continue;
        if ( !killstreaks::iskillstreakregistered( ref ) ) continue;

        native_ref = level.ve_ks_ui_alias[ ref ];
        index = isdefined( native_ref ) ? level.streakglobals.streakindexbyref[ native_ref ] : undefined;
        if ( !isdefined( index ) || index <= 0 || !killstreaks::iskillstreakregistered( native_ref ) )
        {
            index = level.ve_slot_fallback;
            level.ve_slot_fallbacks++;
        }
        if ( !isdefined( index ) ) continue;
        level.streakglobals.streakindexbyref[ ref ] = index;
        level.ve_slot_n++;
    }

    foreach ( ve_al_ref, ve_al_native in level.ve_ks_ui_alias )
    {
        if ( ( level.streakglobals.streakindexbyref[ ve_al_ref ] ?? 0 ) > 0 ) continue;
        if ( !killstreaks::iskillstreakregistered( ve_al_ref ) ) continue;
        if ( ( level.streakglobals.streakindexbyref[ ve_al_native ] ?? 0 ) <= 0 ) continue;
        level.streakglobals.streakindexbyref[ ve_al_ref ] = level.streakglobals.streakindexbyref[ ve_al_native ];
        level.ve_slot_n++;
    }

    foreach ( player in level.players )
    {
        if ( isdefined( player ) && isalive( player ) ) player killstreaks::updatekillstreakuislots();
    }
}

function enhancements_ks_control_ref( ref )
{
    return ref == "vtol_warship" || ref == "gunship" || ref == "sniper_drone"
        || ref == "remote_robot" || ref == "ground_drone_unit" || ref == "remote_turret"
        || ref == "missile_turret" || ref == "chopper_gunner" || ref == "chopper_door_gunner";
}

function enhancements_ks_control_god( on )
{
    if ( !isdefined( self ) || !isplayer( self ) ) return;
    if ( on )
    {
        if ( !istrue( self.ve_ks_control_god ) )
        {
            self.ve_ks_control_prev_damage = isdefined( self.takedamage ) ? self.takedamage : 1;
            self.ve_ks_control_god = 1;
        }
        self.takedamage = 0;
        if ( isdefined( self.maxhealth ) ) self.health = self.maxhealth;
        if ( !istrue( self.ve_ks_control_watch ) )
        {
            self.ve_ks_control_watch = 1;
            self thread enhancements_ks_control_god_watch();
        }
    }
    else
    {
        self.ve_ks_control_god = 0;
        self.takedamage = self.ve_ks_control_prev_damage ?? 1;
        self.ve_ks_control_prev_damage = undefined;
    }
}

function enhancements_ks_control_god_watch()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    while ( istrue( self.ve_ks_control_god ) )
    {
        if ( !isalive( self ) ) break;
        self.takedamage = 0;
        if ( isdefined( self.maxhealth ) && ( !isdefined( self.health ) || self.health < self.maxhealth ) ) self.health = self.maxhealth;
        wait 0.1;
    }
    if ( isdefined( self ) && isplayer( self ) )
    {
        self.takedamage = self.ve_ks_control_prev_damage ?? 1;
        self.ve_ks_control_prev_damage = undefined;
        self.ve_ks_control_watch = 0;
    }
}

function enhancements_ks_control_begin( streakinfo )
{
    if ( !isdefined( streakinfo ) || !enhancements_ks_control_ref( streakinfo.streakname ) )
    {
        if ( !isdefined( level.ve_ks_begin_original ) ) return true;
        return self [[ level.ve_ks_begin_original ]]( streakinfo );
    }

    level.ve_kb_player = streakinfo.owner ?? self;
    level.ve_kb_player enhancements_ks_control_god( 1 );
    if ( streakinfo.streakname == "remote_robot" ) level.ve_kb_player thread enhancements_ks_remote_robot_end_watch();
    if ( !isdefined( level.ve_ks_begin_original ) ) return true;
    level.ve_kb_result = self [[ level.ve_ks_begin_original ]]( streakinfo );
    if ( !istrue( level.ve_kb_result ) ) { level.ve_kb_player enhancements_ks_control_god( 0 ); level.ve_kb_player notify( #"ve_rr_abort" ); }
    return level.ve_kb_result;
}

function enhancements_ks_remote_robot_end_watch()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    self.ve_rr_pre = self.model;
    self thread enhancements_rr_hold();
    self utility::waittill_any( "remote_robot_ended", "ve_rr_abort" );
    self notify( #"ve_rr_done" );
    if ( isdefined( level.bo6ops_p ) && level.bo6ops_p == self ) level.bo6ops_want_skin = undefined;
    self enhancements_ks_control_god( 0 );

    wait 1;
    if ( !isalive( self ) ) return;
    self.ve_rr_prims = self getweaponslistprimaries();
    if ( self.ve_rr_prims.size == 0 ) return;
    foreach ( ve_rr_w in self.ve_rr_prims ) if ( self getcurrentweapon() == ve_rr_w ) return;
    self switchtoweapon( self.ve_rr_prims[ 0 ] );
}

function enhancements_rr_hold()
{
    self endon( #"disconnect" );
    self endon( #"ve_rr_done" );
    level endon( #"game_ended" );
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.streakbundles[ "remote_robot" ] ) ) return;
    level.ve_rr_b = level.streakglobals.streakbundles[ "remote_robot" ];
    self.ve_rr_skin = self.team == "axis" ? level.ve_rr_b.remoterobotskinguild : level.ve_rr_b.remoterobotskin;
    self.ve_rr_bo6 = isdefined( level.bo6ops_p ) && level.bo6ops_p == self;
    if ( self.ve_rr_bo6 ) level.bo6ops_want_skin = self.ve_rr_skin;
    self waittill( #"remote_robot_intro_ended" );
    wait 0.5;
    if ( self.ve_rr_bo6 ) level.bo6ops_want_skin = self.ve_rr_skin;
    if ( !isdefined( self.ve_rr_pre ) || self.model != self.ve_rr_pre ) return;
    if ( isdefined( self.headmodel ) ) self detach( self.headmodel );
    self setmodel( "body_c_sat_scorestreak_pl_juggerbot_base" );
    self.bodymodel = "body_c_sat_scorestreak_pl_juggerbot_base";
    self attach( "head_c_sat_scorestreak_pl_juggerbot_base", "", 1 );
    self.headmodel = "head_c_sat_scorestreak_pl_juggerbot_base";
}

function enhancements_ks_control_end( streakinfo )
{
    ref = isdefined( streakinfo ) ? streakinfo.streakname : undefined;
    if ( isdefined( level.ve_ks_end_original ) ) self [[ level.ve_ks_end_original ]]( streakinfo );
    if ( enhancements_ks_control_ref( ref ) ) self enhancements_ks_control_god( 0 );
}

function enhancements_ks_install_control_hooks()
{
    if ( !isdefined( level.killstreakbeginusefunc ) ) return;
    if ( !istrue( level.ve_ks_control_hooks ) )
    {
        level.ve_ks_begin_original = level.killstreakbeginusefunc;
        level.ve_ks_end_original = level.onkillstreakeffectendcallback;
        level.killstreakbeginusefunc = &enhancements_ks_control_begin;
        level.onkillstreakeffectendcallback = &enhancements_ks_control_end;
        level.ve_ks_control_hooks = 1;
    }
}

function enhancements_ks_dmgweapon( name )
{
    if ( !isdefined( name ) ) return;
    level.weapon_specific_damage_modifiers[ name ] = &enhancements_ks_rounddmg;
}

function enhancements_vtol_hit( dmg_struct )
{
    if ( !( self.aicategory === "normal" ) || !isdefined( self.maxhealth ) || self.maxhealth <= 0 || istrue( dmg_struct.bimmune ) )
        return enhancements_ks_rounddmg( dmg_struct );
    return max( dmg_struct.idamage, int( self.maxhealth * getdvarint( @"vega_ks_dmg", 100 ) / 100 ) );
}

function enhancements_ks_rounddmg( dmg_struct )
{
    if ( !isdefined( self ) || !isdefined( self.subclass ) ) return dmg_struct.idamage;
    if ( self.aicategory === "boss" || enhancements_ks_is_guardian_or_caltheris( self ) )
    {
        boss_cap = max( 1, int( ( self.maxhealth ?? 100000 ) * 0.01 ) );
        boss_dmg = min( dmg_struct.idamage, boss_cap );
        if ( enhancements_ks_is_guardian_or_caltheris( self ) && isdefined( self.health ) && self.health > 1 && boss_dmg >= self.health ) return self.health - 1;
        return boss_dmg;
    }
    if ( !utility::issharedfuncdefined( #"zombie", #"health_scaling_get_subclass_health" ) ) return dmg_struct.idamage;
    current_round = zm_round_logic::get_rb_round_number();
    if ( current_round < 30 && isdefined( enhancements_arena_at( self.origin ) ) ) current_round = 30;
    scaled_health = utility::callsharedfunc( #"zombie", #"health_scaling_get_subclass_health", self.subclass, current_round );
    if ( !isdefined( scaled_health ) || scaled_health < 1 ) return dmg_struct.idamage;
    scaled_damage = int( scaled_health * getdvarint( @"vega_ks_dmg", 100 ) / 100 );
    if ( scaled_damage < dmg_struct.idamage ) return dmg_struct.idamage;

    if ( enhancements_ks_is_guardian_or_caltheris( self ) && isdefined( self.health ) && self.health > 1 && scaled_damage >= self.health )
        return self.health - 1;
    return scaled_damage;
}

function enhancements_ks_is_guardian_or_caltheris( ent )
{
    if ( !isdefined( ent ) || "" + level.mapname != "zm_sat_scarab" ) return 0;
    if ( isdefined( ent.ra_boss_index ) ) return ent.ra_boss_index == 1 || ent.ra_boss_index == 2;
    if ( isdefined( level.ra_guardian_ai ) && ent == level.ra_guardian_ai ) return 1;
    if ( isdefined( level.ra_caltheris_ai ) && ent == level.ra_caltheris_ai ) return 1;
    return 0;
}

function enhancements_gas_guard()
{
    if ( !isdefined( level.gasstrike ) || !istrue( level.gasstrike.active ) || istrue( level.ve_gas_watch ) ) return;
    level.ve_gas_watch = 1;
    level thread enhancements_gas_damage_zombies();
}

function enhancements_gas_damage_zombies()
{
    level endon( #"game_ended" );
    while ( isdefined( level.gasstrike ) && istrue( level.gasstrike.active )
        && isdefined( level.gasstrike.circle ) && isdefined( level.gasstrike.owner ) )
    {
        gasradius = level.gasstrike.circle.radius;
        foreach ( zombie in getaiarray() )
        {
            if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
            if ( isdefined( zombie.team ) && zombie.team == level.gasstrike.owner.team ) continue;
            if ( distance2dsquared( level.gasstrike.circle.origin, zombie.origin ) < gasradius * gasradius ) continue;
            if ( zombie.aicategory === "boss" ) continue;
            gasdamage = max( level.gasstrikesettings.damage ?? 1, int( zombie.maxhealth * 0.1 ) );
            zombie dodamage( gasdamage, zombie.origin, level.gasstrike.owner, level.gasstrike.circle,
                "MOD_TRIGGER_HURT", level.gasstrike.projectile );
        }
        gasperiod = level.gasstrikesettings.damageperiod ?? 1;
        if ( gasperiod < 0.2 ) gasperiod = 0.2;
        wait gasperiod;
    }
    level.ve_gas_watch = 0;
}

function enhancements_sam_zombie_targets()
{
    if ( !isdefined( level.activekillstreaks ) || !isdefined( level.missilesettings ) ) return;
    level.ve_sam_ai = undefined;
    foreach ( turret in level.activekillstreaks )
    {
        if ( !isdefined( turret ) || turret.turrettype != "missile_turret" || istrue( turret.isdisabled ) ) continue;
        currenttarget = turret gettargetentity();
        if ( isdefined( currenttarget ) && isalive( currenttarget ) && isagent( currenttarget ) ) continue;
        besttarget = undefined;
        bestdistance = 100000000;
        if ( !isdefined( level.ve_sam_ai ) ) level.ve_sam_ai = getaiarray();
        foreach ( zombie in level.ve_sam_ai )
        {
            if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
            if ( isdefined( zombie.team ) && zombie.team == turret.team ) continue;
            targetdistance = distancesquared( turret.origin, zombie.origin );
            if ( targetdistance >= bestdistance ) continue;
            bestdistance = targetdistance;
            besttarget = zombie;
        }
        if ( !isdefined( besttarget ) ) continue;
        turret setmode( level.missilesettings[ turret.turrettype ].sentrymodeon );
        turret settargetentity( besttarget );
        turret.targetentityref = besttarget;
        turret.targetisnew = 1;
        turret.targetinitialhealth = besttarget.health;
        turret.targetinitialmaxhealth = besttarget.maxhealth;
        turret.var_8d7c59163952d631 = 1;
        turret.var_8cb1ce303473fc3d = 1;
        if ( !istrue( turret.ve_samfire ) ) turret thread enhancements_sam_fire();
    }
}

function enhancements_sam_fire()
{
    self endon( "death" );
    level endon( "game_ended" );
    self.ve_samfire = 1;
    wait 1;
    while ( isdefined( self ) && self.nummissilesleft > 0 )
    {
        if ( !istrue( self.isdisabled ) && isdefined( self.targetentityref ) && isalive( self.targetentityref ) && isagent( self.targetentityref ) )
        {
            self.canshootmissile = 1;
            if ( missile_turret::missileturret_handlemissilefire( self, self.owner ) ) self.nummissilesleft--;
        }
        self.ve_samwait = level.missilesettings[ self.turrettype ].cooldowntime ?? 1;
        wait max( self.ve_samwait, 0.5 );
    }
}

function enhancements_ks_restore( ref, assetname )
{
    enhancements_ks_addbundle( ref, assetname );
    enhancements_ks_initstreak( ref );
}

function enhancements_ks_restore_any( ref )
{
    foreach ( ve_ks_sfx in [ "_sat_mp", "_sat_wz", "_sat_zm", "_sat_ob" ] )
        enhancements_ks_addbundle( ref, "killstreak_" + ref + ve_ks_sfx );
    enhancements_ks_initstreak( ref );
}

function enhancements_ks_held_streaks()
{
    utility::registersharedfunc( #"valkyrie_rocket", #"overrideweaponname", &enhancements_valkyrie_weapon );
    utility::registersharedfunc( #"sniper_briefcase", #"overrideweaponname", &enhancements_sniper_weapon );
    enhancements_ks_restore( "valkyrie_rocket", "killstreak_valkyrie_rocket_sat_mp" );
    enhancements_ks_restore( "sniper_briefcase", "killstreak_sniper_briefcase_sat_mp" );
    enhancements_ks_restore( "skewer", "killstreak_skewer_sat_mp" );
    enhancements_ks_addbundle( "auto_drone", "killstreak_auto_drone_sat_mp" );

    if ( killstreaks::iskillstreakregistered( "valkyrie_rocket" ) && !isdefined( level.ve_valk_use ) )
    {
        level.ve_valk_use = level.killstreaksetups[ "valkyrie_rocket" ].weapontriggerfunc;
        level.killstreaksetups[ "valkyrie_rocket" ].weapontriggerfunc = &enhancements_valkyrie_use;
    }
    if ( killstreaks::iskillstreakregistered( "sniper_briefcase" ) && !isdefined( level.ve_sniper_use ) )
    {
        level.ve_sniper_use = level.killstreaksetups[ "sniper_briefcase" ].weapontriggerfunc;
        level.killstreaksetups[ "sniper_briefcase" ].weapontriggerfunc = &enhancements_sniper_use;
    }
    if ( killstreaks::iskillstreakregistered( "skewer" ) ) level.killstreaksetups[ "skewer" ].triggeredfunc = &enhancements_skewer_trigger;
    if ( killstreaks::iskillstreakregistered( "auto_drone" ) && isdefined( level.streakglobals.streakbundles[ "auto_drone" ] ) )
        killstreaks::registerkillstreakdamagedealingweapon( "auto_drone", level.streakglobals.streakbundles[ "auto_drone" ].auto_drone_weapon ?? "auto_drone_proj_mp", #"large" );
}

function enhancements_valkyrie_weapon()
{
    return "sat_ks_valkyrie";
}

function enhancements_sniper_weapon()
{
    return "sat_ks_sniper_briefcase_mp";
}

function enhancements_valkyrie_use( streakinfo )
{
    self [[ level.ve_valk_use ]]( streakinfo );
    self thread enhancements_valkyrie_wall_guard( streakinfo );
    self thread enhancements_valkyrie_empty( streakinfo );
}

function enhancements_valkyrie_empty( streakinfo )
{
    level endon( #"game_ended" );
    self endon( #"disconnect" );
    self notify( #"ve_valk_empty" );
    self endon( #"ve_valk_empty" );
    self.ve_ve_wpn = undefined;
    self.ve_ve_empty = 0;
    while ( isalive( self ) )
    {
        wait 0.25;
        if ( !isdefined( self.ve_ve_wpn ) )
        {
            if ( self getcurrentweapon().basename == ( streakinfo.weaponname ?? "sat_ks_valkyrie" ) ) self.ve_ve_wpn = self getcurrentweapon();
            continue;
        }
        if ( !self hasweapon( self.ve_ve_wpn ) ) return;
        if ( self getammocount( self.ve_ve_wpn ) > 0 || self utility::isusingremote() ) { self.ve_ve_empty = 0; continue; }
        self.ve_ve_empty++;
        if ( self.ve_ve_empty < 4 ) continue;
        streakinfo notify( self.ve_ve_wpn.basename + "_killstreak_ammo_used_all" );
        wait 1;
        if ( !self hasweapon( self.ve_ve_wpn ) ) return;
        self takeweapon( self.ve_ve_wpn );
        foreach ( ve_ve_gun in self getweaponslistprimaries() )
        {
            if ( ve_ve_gun.basename == self.ve_ve_wpn.basename ) continue;
            self switchtoweapon( ve_ve_gun );
            break;
        }
        return;
    }
}

function enhancements_valkyrie_wall_guard( streakinfo )
{
    level endon( #"game_ended" );
    self endon( #"disconnect" );
    self notify( #"ve_valk_guard" );
    self endon( #"ve_valk_guard" );
    self val::reset_all( "ve_valk_guard" );
    self.ve_vg_on = 0;
    while ( isalive( self ) && isdefined( self.valkyrierocketdata ) )
    {
        self.ve_vg_now = 0;
        if ( self getcurrentweapon().basename == ( streakinfo.weaponname ?? "sat_ks_valkyrie" ) && !self utility::isusingremote() )
        {
            self.ve_vg_from = self tagexists( "j_gun" ) ? self gettagorigin( "j_gun" ) : self geteye();
            self.ve_vg_hit = trace::sphere_trace( self.ve_vg_from, self.ve_vg_from + anglestoforward( self getgunangles() ) * 90, 3, level.players, trace::create_contents( 1, 1, 1, 1, 1, 1, 1, 0, 0 ) );
            self.ve_vg_now = self.ve_vg_hit[ "hittype" ] != "hittype_none";
        }
        if ( self.ve_vg_now != self.ve_vg_on )
        {
            self.ve_vg_on = self.ve_vg_now;
            if ( self.ve_vg_on ) self val::set( "ve_valk_guard", "ads", 0 );
            else self val::reset_all( "ve_valk_guard" );
        }
        waitframe();
    }
    self val::reset_all( "ve_valk_guard" );
}

function enhancements_sniper_use( streakinfo )
{
    if ( !isdefined( streakinfo.stowablestreakendtime ) )
    {
        streakinfo.stowablestreakendtime = gettime() + ( ( streakinfo.bundle.sniperbriefcaseduration ?? 35 ) + 4 ) * 1000;
        self thread enhancements_sniper_timer( streakinfo );
    }
    self [[ level.ve_sniper_use ]]( streakinfo );
}

function enhancements_sniper_timer( streakinfo )
{
    level endon( #"game_ended" );
    self endon( #"disconnect" );
    streakinfo endon( "sat_ks_sniper_briefcase_mp_killstreak_ammo_used_all" );
    if ( isdefined( level.killstreakbeginusefunc ) ) level [[ level.killstreakbeginusefunc ]]( streakinfo );
    while ( isdefined( streakinfo.stowablestreakendtime ) && gettime() < streakinfo.stowablestreakendtime ) wait 0.25;
    if ( !isdefined( streakinfo.stowablestreakendtime ) ) return;
    streakinfo.stowablestreakendtime = undefined;
    streakinfo notify( "sat_ks_sniper_briefcase_mp_killstreak_use_duration_expired" );
}

function enhancements_skewer_trigger( streakinfo )
{
    self endon( #"disconnect" );
    self.ve_sk_targets = self enhancements_skewer_targets();
    if ( self.ve_sk_targets.size == 0 )
    {
        self utility::callsharedfunc( #"hud", #"showerrormessage", %"killstreaks/skewer_failed_to_find_target" );
        return false;
    }
    if ( isdefined( level.killstreaktriggeredfunc ) && !level [[ level.killstreaktriggeredfunc ]]( streakinfo ) ) return false;
    if ( isdefined( level.killstreakbeginusefunc ) && !level [[ level.killstreakbeginusefunc ]]( streakinfo ) ) return false;
    if ( !self killstreakdeploy::streakdeploy_dogesturedeploy( streakinfo, makeweapon( streakinfo.bundle.deployweaponname ) ) ) return false;
    level thread enhancements_skewer_volley( self, streakinfo );
    return true;
}

function enhancements_skewer_targets()
{
    self.ve_sk_open = [];
    foreach ( zombie in getaiarray() )
    {
        if ( !isdefined( zombie ) || !isalive( zombie ) || !isagent( zombie ) ) continue;
        if ( isdefined( zombie.team ) && isdefined( self.team ) && zombie.team == self.team ) continue;
        if ( zombie.aicategory === "boss" || distancesquared( zombie.origin, self.origin ) > 16000000 ) continue;
        if ( !trace::ray_trace_passed( zombie.origin + ( 0, 0, 80 ), zombie.origin + ( 0, 0, 1500 ), [ zombie ], trace::create_contents( 0, 1, 0, 1 ) ) ) continue;
        self.ve_sk_open[ self.ve_sk_open.size ] = zombie;
    }
    self.ve_sk_picked = [];
    while ( self.ve_sk_picked.size < 8 && self.ve_sk_open.size > 0 )
    {
        self.ve_sk_best = self.ve_sk_open[ 0 ];
        foreach ( zombie in self.ve_sk_open )
        {
            if ( ( zombie.maxhealth ?? 0 ) > ( self.ve_sk_best.maxhealth ?? 0 ) ) self.ve_sk_best = zombie;
        }
        self.ve_sk_picked[ self.ve_sk_picked.size ] = self.ve_sk_best;
        self.ve_sk_open = arrayremove( self.ve_sk_open, self.ve_sk_best );
    }
    return self.ve_sk_picked;
}

function enhancements_skewer_volley( owner, streakinfo )
{
    level endon( #"game_ended" );
    owner endon( #"disconnect" );
    owner.ve_sk_targets = owner enhancements_skewer_targets();
    foreach ( zombie in owner.ve_sk_targets )
    {
        if ( isdefined( zombie ) && isalive( zombie ) ) level thread enhancements_skewer_missile( owner, streakinfo, zombie );
        wait 0.3;
    }
    owner killstreak_utility::recordkillstreakendstats( streakinfo );
    level callback::callback( #"killstreak_finish_use", { #streakinfo:streakinfo } );
}

function enhancements_skewer_missile( owner, streakinfo, zombie )
{
    level endon( #"game_ended" );
    owner endon( #"disconnect" );
    missile = utility::callsharedfunc( #"weapons", #"magicbullet", makeweapon( streakinfo.bundle.projectileweapon ), zombie.origin + ( 0, 0, 6000 ), zombie.origin, owner );
    if ( !isdefined( missile ) ) return;
    missile setentityowner( owner );
    missile setotherent( owner );
    missile.weapon_name = streakinfo.bundle.projectileweapon;
    missile.team = owner.team;
    missile.streakinfo = streakinfo;
    missile.forceskipcorpse = 1;
    missile missile_settargetent( zombie );
    missile setscriptablepartstate( #"blades", #"open", 0 );
    missile waittill( #"missile_impact", hitent, pos );
    if ( !isdefined( pos ) ) return;

    wreck = spawn( "script_model", pos + ( 0, 0, 25 ) );
    wreck setmodel( streakinfo.bundle.skewerdstmodel );
    wreck.angles = ( 90, 0, 0 );
    wreck notsolid();
    if ( isdefined( level._effect[ "skewer_impact_ground" ] ) ) playfx( utility::getfx( "skewer_impact_ground" ), pos, ( 0, 0, 1 ) );
    foreach ( near in getaiarray() )
    {
        if ( !isdefined( near ) || !isalive( near ) || !isagent( near ) ) continue;
        if ( isdefined( near.team ) && isdefined( owner.team ) && near.team == owner.team ) continue;
        if ( distancesquared( near.origin, pos ) > 32400 ) continue;
        near dodamage( 1000, pos, owner, wreck, "MOD_EXPLOSIVE", makeweapon( streakinfo.bundle.projectileweapon ) );
    }
    wreck thread enhancements_skewer_wreck_end();
    wreck setscriptablepartstate( #"sfx/vfx", #"hit" );
    wreck setscriptablepartstate( #"destroy", #"on" );
}

function enhancements_skewer_wreck_end()
{
    wait 3;
    if ( isdefined( self ) ) self delete();
}

function enhancements_ks_multi_airstrike()
{
    if ( !isdefined( level.sharedfuncs ) ) return;
    if ( !isdefined( level.sharedfuncs[ #"airstrike" ] ) ) level.sharedfuncs[ #"airstrike" ] = [];
    if ( isdefined( level.sharedfuncs[ #"airstrike" ][ #"getselectmappoint" ] ) ) return;
    level.sharedfuncs[ #"airstrike" ][ #"getselectmappoint" ] = &enhancements_airstrike_mappoints;
}

function enhancements_airstrike_mappoints( streakinfo, count, directional )
{

    self.ve_as_ang = self getplayerangles();
    self.ve_as_yaw = self.ve_as_ang[ 1 ];
    self.ve_as_pos = utility::drop_to_ground( self.origin + anglestoforward( ( 0, self.ve_as_yaw, 0 ) ) * 1200 + ( 0, 0, 200 ), 2000 );
    if ( !isdefined( self.ve_as_pos ) ) self.ve_as_pos = self.origin;
    self.ve_as_arena = enhancements_arena_at( self.origin );
    if ( isdefined( self.ve_as_arena ) ) self.ve_as_pos = self.ve_as_arena.ground;
    self.ve_as_pts = [];
    for ( self.ve_as_i = 0; self.ve_as_i < ( count ?? 3 ); self.ve_as_i++ )
    {
        self.ve_as_pts[ self.ve_as_i ] = { #location:self.ve_as_pos + anglestoright( ( 0, self.ve_as_yaw, 0 ) ) * ( ( self.ve_as_i - 1 ) * 400 ), #angles:self.ve_as_yaw };
    }
    return self.ve_as_pts;
}

function enhancements_ks_initstreak( ref )
{
    if ( killstreaks::iskillstreakregistered( ref ) ) return;
    if ( !isdefined( level.streakglobals ) || !isdefined( level.streakglobals.streakbundles[ ref ] ) ) return;
    if ( !isdefined( level.killstreakinitfuncs ) ) return;
    level.ve_ks_if = level.killstreakinitfuncs[ getxhash( ref ) ];

    if ( !isdefined( level.ve_ks_if ) )
    {
        level.ve_ks_missing = ( level.ve_ks_missing ?? "" ) + ref + " ";
        return;
    }
    level [[ level.ve_ks_if ]]();
    level.ve_ks_unlhit++;
}

function enhancements_ks_napalm()
{
    if ( killstreaks::iskillstreakregistered( "napalm_strike" ) ) return;
    if ( !isdefined( level.streakglobals ) ) return;
    level.ve_ks_nb = level.streakglobals.streakbundles[ "napalm_strike" ];
    if ( !isdefined( level.ve_ks_nb ) ) return;
    killstreaks::registerkillstreak( "napalm_strike", &napalm_strike_shared::napalmstrike_tryusefromstruct );
    killstreaks::registerkillstreakdamagedealingweapon( "napalm_strike", level.ve_ks_nb.napalmstrikeprojectileweapon, #"large" );
    killstreaks::registerkillstreakdamagedealingweapon( "napalm_strike", level.ve_ks_nb.napalmstrikefireweapon, #"large" );
    level.napalmstrikesettings = spawnstruct();
    level.napalmstrikesettings.napalmstrikeprojectileweapon = level.ve_ks_nb.napalmstrikeprojectileweapon;
    level.napalmstrikesettings.var_af1fca9e54d85b22 = level.ve_ks_nb.var_af1fca9e54d85b22;
    level.napalmstrikesettings.var_e563f409e186a794 = level.ve_ks_nb.var_e563f409e186a794;

    if ( !isdefined( level.ve_ks_nb.var_ec0c15d32256816f ) ) level.ve_ks_nb.var_ec0c15d32256816f = 9;
    if ( !isdefined( level.ve_ks_nb.var_7930185b06d1d229 ) ) level.ve_ks_nb.var_7930185b06d1d229 = 0;
    if ( !isdefined( level.ve_ks_nb.var_36b37d9327d827fd ) ) level.ve_ks_nb.var_36b37d9327d827fd = 3;
    if ( !isdefined( level.ve_ks_nb.var_2e328c466d3579b3 ) ) level.ve_ks_nb.var_2e328c466d3579b3 = 0;
    if ( !isdefined( level.ve_ks_nb.var_5484defa796b1d4b ) ) level.ve_ks_nb.var_5484defa796b1d4b = 0;
    if ( !isdefined( level.ve_ks_nb.var_ae8174a2a8e5018 ) ) level.ve_ks_nb.var_ae8174a2a8e5018 = 0.55;

    level.ve_ks_nb.napalmstrikeflameduration = 15;
    level.ve_ks_nb.napalmstrikebasemodel = "veh8_mil_air_alfa10";
    if ( isdefined( level.airstrikesettings ) && isdefined( level.airstrikesettings[ "precision_airstrike" ] ) && isdefined( level.airstrikesettings[ "precision_airstrike" ].modelbase ) )
        level.ve_ks_nb.napalmstrikebasemodel = level.airstrikesettings[ "precision_airstrike" ].modelbase;
    level thread napalm_strike_shared::napalmstrike_loadfx();
    level.ve_ks_unlhit++;
}

function enhancements_ks_addbundle( ref, assetname )
{
    if ( isdefined( level.streakglobals.streakbundles[ ref ] ) ) return;
    level.ve_ks_asset = getxhashasset( "killstreak:" + assetname );
    if ( !isdefined( level.ve_ks_asset ) ) return;
    level.ve_ks_b = getscriptbundle( level.ve_ks_asset );
    if ( !isdefined( level.ve_ks_b ) ) return;
    level.ve_ks_b.killstreakbundlexhashassetname = level.ve_ks_asset;
    level.streakglobals.streakbundles[ ref ] = level.ve_ks_b;
    level.ve_ks_unlhit++;
}

function enhancements_ks_init_state()
{

    if ( !isdefined( level.choppersupports ) ) level.choppersupports = [];
    if ( !isdefined( level.heli_structs_entrances ) ) level.heli_structs_entrances = [];
    if ( !isdefined( level.heli_structs_goals ) ) level.heli_structs_goals = [];
    if ( !isdefined( level.heli_structs_paths ) ) level.heli_structs_paths = [];
    if ( !isdefined( level.incomingallchoppersupports ) ) level.incomingallchoppersupports = 0;
    if ( !isdefined( level.incomingchoppersupports ) )
    {
        level.incomingchoppersupports = [];
        level.incomingchoppersupports[ "allies" ] = 0;
        level.incomingchoppersupports[ "axis" ] = 0;
    }

    if ( !isdefined( level.vehiclecount ) ) level.vehiclecount = 0;
    if ( !isdefined( level.maxvehiclecount ) ) level.maxvehiclecount = getdvarint( @"scr_maxvehiclecount", getmaxnumvehicles() );

    if ( !isdefined( level.debugvehiclespawns ) ) level.debugvehiclespawns = 0;

    if ( !isdefined( level.activewpzones ) ) level.activewpzones = [];
    if ( !isdefined( level.activewpinnerzones ) ) level.activewpinnerzones = [];
    if ( !isdefined( level.wpinprogress ) ) level.wpinprogress = 0;
}

function enhancements_load_mask()
{
    foreach ( entry in strtok( getdvar( "kronos_bo6_var", "" ), ";" ) )
    {
        level.ve_parts = strtok( entry, "=" );
        if ( level.ve_parts.size != 2 || level.ve_parts[ 0 ] != "vegaenh" ) continue;
        level.ve_saved_mask = int( level.ve_parts[ 1 ] );

        if ( level.ve_saved_mask < 0 || level.ve_saved_mask > 32767 ) { level.ve_saved_mask = undefined; continue; }
        level.ve_xmas = int( level.ve_saved_mask / 16384 ) % 2;
        level.ve_saved_mask = level.ve_saved_mask % 16384;
        level.ve_pwinter = int( level.ve_saved_mask / 8192 ) % 2;
        level.ve_peekpkg = int( level.ve_saved_mask / 2048 ) % 2;

        level.ve_peekfm = int( level.ve_saved_mask / 1024 ) % 2;
        level.ve_saved_mask = level.ve_saved_mask % 1024;
        enhancements_host_mask( level.ve_saved_mask );
    }
}

function enhancements_force_tier()
{
    level.ve_forced = istrue( level.ve_gold_armor ) || istrue( level.ve_ultra ) || istrue( level.ve_pap4 );
    setdvar( @"force_zm_relic_tier", level.ve_forced ? 3 : 0 );
}

function enhancements_settings( channel, value )
{
    if ( !isplayer( self ) || !isdefined( value ) || !isdefined( channel ) ) return;

    if ( gettime() >= ( self.ve_nf_until ?? 0 ) ) { self.ve_nf_until = gettime() + 1000; self.ve_nf_count = 0; }
    self.ve_nf_count = ( self.ve_nf_count ?? 0 ) + 1;
    if ( channel != "vega_enhancements" && channel != "perk_choice_purchase" && channel != "custom_perk_choice_purchase" ) return;

    if ( channel == "perk_choice_purchase" && int( value ) == 29400 )
    {
        self.ve_drop_amount = self adsbuttonpressed() ? 1000 : 500;
        self.ve_drop_requested = true;
        return;
    }
    if ( channel == "perk_choice_purchase" && int( value ) == 29401 )
    {
        self enhancements_peekfm_begin( true );
        return;
    }

    if ( channel == "perk_choice_purchase" && int( value ) > 29500 && int( value ) <= 29600 )
    {

        if ( gettime() < ( self.ve_kc_last_notify ?? 0 ) ) return;
        self.ve_kc_last_notify = gettime() + 250;
        self enhancements_ks_craft_buy_index( int( value ) - 29500 );
        return;
    }
    if ( channel == "perk_choice_purchase" && int( value ) > 32100 && int( value ) < 32164 )
    {
        if ( !self enhancements_peekfm_available( true ) || !isdefined( level.ve_fm_tracks ) || int( value ) - 32100 > level.ve_fm_tracks.size ) return;
        if ( gettime() < ( self.ve_fm_pause_last ?? 0 ) ) return;
        self.ve_fm_pause_last = gettime() + 1000;
        enhancements_peekfm_play( int( value ) - 32100 );
        return;
    }
    if ( channel == "perk_choice_purchase" && int( value ) >= 30032 && int( value ) <= 32047 )
    {
        self enhancements_peekfm_request( int( value ) - 30000 );
        return;
    }

    if ( channel == "perk_choice_purchase" && int( value ) >= 40000 && int( value ) < 48192 )
    {
        if ( int( value ) < 44096 ) self.ve_fp_vega = int( value ) - 40000;
        else self.ve_fp_cp = int( value ) - 44096;
        return;
    }
    self.ve_mask = int( value );
    if ( channel != "vega_enhancements" ) self.ve_mask = self.ve_mask - 28000;
    if ( self.ve_mask < 0 || self.ve_mask > 1023 ) return;
    self.ve_counter = self.ve_mask % 2;
    if ( self ishost() || level.players.size == 1 ) enhancements_host_mask( self.ve_mask );
}

function enhancements_fp_check()
{
    if ( level.players.size < 2 ) return;
    level.ve_fp_host = undefined;
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && player ishost() ) level.ve_fp_host = player;
    }
    if ( !isdefined( level.ve_fp_host ) || !isdefined( level.ve_fp_host.ve_fp_vega ) ) return;
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || isbot( player ) || player == level.ve_fp_host ) continue;
        if ( gettime() - ( player.ve_fp_since ?? gettime() ) < 25000 ) continue;
        level.ve_fp_msg = "";
        if ( !isdefined( player.ve_fp_vega ) ) level.ve_fp_msg = "is missing Vega or has an old build of it";
        else if ( player.ve_fp_vega != level.ve_fp_host.ve_fp_vega ) level.ve_fp_msg = "has a different Vega build from the host";
        else if ( isdefined( level.ve_fp_host.ve_fp_cp ) && !isdefined( player.ve_fp_cp ) ) level.ve_fp_msg = "is missing Custom Perks or has an old build of it";
        else if ( isdefined( level.ve_fp_host.ve_fp_cp ) && player.ve_fp_cp != level.ve_fp_host.ve_fp_cp ) level.ve_fp_msg = "has a different Custom Perks build from the host";
        if ( level.ve_fp_msg == "" || ( player.ve_fp_warned ?? "" ) == level.ve_fp_msg ) continue;
        player.ve_fp_warned = level.ve_fp_msg;
        foreach ( p in level.players )
        {
            if ( isdefined( p ) ) p iprintlnbold( "^3MOD MISMATCH: ^7" + player.name + " " + level.ve_fp_msg + ". Use the same mod files on both PCs." );
        }
    }
}
function enhancements_host_mask( mask )
{
    level.ve_drops = int( mask / 2 ) % 2;
    level.ve_gambler = int( mask / 4 ) % 2;
    level.ve_bank = int( mask / 8 ) % 2;
    level.ve_locker = int( mask / 16 ) % 2;
    level.ve_gold_armor = int( mask / 32 ) % 2;
    level.ve_ultra = int( mask / 64 ) % 2;
    level.ve_pap4 = int( mask / 128 ) % 2;
    level.ve_classic_pap = int( mask / 256 ) % 2;
}

function enhancements_start_relics()
{
    if ( !istrue( level.ve_forced ) ) return;
    if ( isdefined( level.zm_relic_power_total ) ) return;
    if ( !isdefined( level.active_relics ) ) level.active_relics = [];
    if ( !isdefined( level.zm_relics ) ) level.zm_relics = [];
    if ( !isdefined( level.var_88970ec02bececd1 ) ) level.var_88970ec02bececd1 = [];
    zm_relics::activate_relics();
}

function enhancements_rarity_count()
{
    level.ve_pm = purchasemenu::get_purchasemenu( #"arsenal" );
    if ( !isdefined( level.ve_pm ) || !isdefined( level.ve_pm.tabs ) ) return 0;
    foreach ( tab in level.ve_pm.tabs )
    {
        if ( isdefined( tab ) && tab.ref === #"hash_2a699cbbf39ea43b" && isdefined( tab.items ) ) return tab.items.size;
    }
    return 0;
}

function enhancements_ks_crafting()
{

    if ( istrue( level.ve_ks_craft_applied ) ) return;

    level.ve_ks_craft_refs = [ "precision_airstrike", "napalm_strike", "multi_airstrike", "gas_strike",
        "missile_turret", "remote_robot", "sniper_drone", "hellstorm_missile",
        "drone_formation_swarm", "vtol_warship", "skybreak", "gunship", "nuke", "zm_minj", "airdrop_escort",
        "valkyrie_rocket", "sniper_briefcase", "auto_drone", "skewer", "mega_death_machine_gun" ];
    level.ve_ks_craft_costs = [ 1000, 1250, 1500, 1500, 1250, 1500, 1750, 1750, 2000, 2500, 2500, 3000, 5000, 2500, 3000, 1750, 1500, 2250, 1500, 3000 ];
    level.ve_kc_menu = purchasemenu::get_purchasemenu( #"crafting_table" );
    if ( !isdefined( level.ve_kc_menu ) || !isdefined( level.ve_kc_menu.items ) ) { return; }
    level.ve_kc_donor = undefined;
    level.ve_kc_tab = undefined;
    foreach ( ve_kc_tab in level.ve_kc_menu.tabs )
    {
        if ( isdefined( ve_kc_tab ) && isdefined( ve_kc_tab.ref ) && ve_kc_tab.ref === #"hash_605929bc0f7f95c8" ) { level.ve_kc_tab = ve_kc_tab; break; }
    }
    foreach ( ve_kc_it in level.ve_kc_menu.items )
    {
        if ( isdefined( ve_kc_it ) && ve_kc_it.category === #"hash_605929bc0f7f95c8" ) { level.ve_kc_donor = ve_kc_it; break; }
    }
    if ( isdefined( level.ve_kc_donor ) && !isdefined( level.ve_kc_tab ) )
    {
        foreach ( ve_kc_tab in level.ve_kc_menu.tabs )
        {
            if ( isdefined( ve_kc_tab ) && ve_kc_tab.index == level.ve_kc_donor.tabindex ) { level.ve_kc_tab = ve_kc_tab; break; }
        }
    }

    if ( !isdefined( level.ve_kc_donor ) && isdefined( level.ve_kc_tab ) )
    {
        foreach ( ve_kc_it in level.ve_kc_tab.items )
        {
            if ( isdefined( ve_kc_it ) ) { level.ve_kc_donor = ve_kc_it; break; }
        }
    }
    if ( !isdefined( level.ve_kc_donor ) )
    {

        level.ve_ks_craft_applied = 1;
        return;
    }
    level.ve_kc_base = level.ve_kc_menu.items.size;
    for ( level.ve_kc_i = 0; level.ve_kc_i < level.ve_ks_craft_refs.size; level.ve_kc_i++ )
    {
        level.ve_kc_e = spawnstruct();
        level.ve_kc_e.asset = level.ve_kc_donor.asset;
        level.ve_kc_e.category = level.ve_kc_donor.category;
        level.ve_kc_e.tabindex = level.ve_kc_donor.tabindex;
        level.ve_kc_e.tabitemindex = isdefined( level.ve_kc_tab ) ? level.ve_kc_tab.items.size + 1 : level.ve_kc_donor.tabitemindex;
        level.ve_kc_e.globalindex = level.ve_kc_base + level.ve_kc_i + 1;
        level.ve_kc_e.craftfunc = &enhancements_ks_craft_buy;
        if ( isdefined( level.ve_kc_tab ) ) level.ve_kc_tab.items[ level.ve_kc_e.tabitemindex ] = level.ve_kc_e;
        level.ve_kc_menu.items[ level.ve_kc_e.globalindex ] = level.ve_kc_e;
    }
    level.ve_ks_craft_applied = 1;
}

function enhancements_ks_craft_bootstrap()
{
    level endon( #"game_ended" );

    wait 5;
    level.ve_kc_boot_wait = 0;
    while ( !istrue( level.ve_ks_craft_applied ) && level.ve_kc_boot_wait < 120 )
    {
        enhancements_ks_crafting();
        foreach ( ve_kc_player in level.players )
        {
            if ( isdefined( ve_kc_player ) && !istrue( ve_kc_player.ve_kc_listening ) )
            {
                ve_kc_player.ve_kc_listening = 1;
                ve_kc_player thread enhancements_ks_craft_listen();
            }
        }
        if ( !istrue( level.ve_ks_craft_applied ) ) wait 0.5;
        level.ve_kc_boot_wait++;
    }
    foreach ( ve_kc_player in level.players )
    {
        if ( isdefined( ve_kc_player ) && !istrue( ve_kc_player.ve_kc_listening ) )
        {
            ve_kc_player.ve_kc_listening = 1;
            ve_kc_player thread enhancements_ks_craft_listen();
        }
    }
}

function enhancements_ks_craft_listen()
{
    self endon( #"disconnect" );
    while ( 1 )
    {
        self waittill( #"luinotifyserver", ve_kc_channel, ve_kc_value );
        if ( !isdefined( ve_kc_channel ) || !isdefined( ve_kc_value ) ) continue;
        if ( ve_kc_channel != #"vega_ks_buy" && ( "" + ve_kc_channel ) != "vega_ks_buy" ) continue;
        if ( gettime() < ( self.ve_kc_last_notify ?? 0 ) ) continue;
        self.ve_kc_last_notify = gettime() + 250;
        self enhancements_ks_craft_buy_index( ve_kc_value );
    }
}

function enhancements_ks_craft_listener_bootstrap()
{
    level endon( #"game_ended" );
    wait 5;
    while ( 1 )
    {
        foreach ( ve_kc_player in level.players )
        {
            if ( isdefined( ve_kc_player ) && !istrue( ve_kc_player.ve_kc_listening ) )
            {
                ve_kc_player.ve_kc_listening = 1;
                ve_kc_player thread enhancements_ks_craft_listen();
            }
        }
        wait 0.5;
    }
}

function enhancements_ks_craft_buy( item )
{
    self enhancements_ks_craft_buy_index( ( item.globalindex ?? 0 ) - ( level.ve_kc_base ?? 18 ) );
    return 1;
}

function enhancements_ks_craft_buy_index( menuindex )
{

    self.ve_kc_i = menuindex - 1;
    if ( !isdefined( level.ve_ks_craft_refs ) || !isdefined( level.ve_ks_craft_refs[ self.ve_kc_i ] ) ) { return 2; }
    self.ve_kc_cost = level.ve_ks_craft_costs[ self.ve_kc_i ];
    if ( !self currency::can_afford( #"salvage", self.ve_kc_cost ) ) { return 3; }
    if ( !killstreaks::iskillstreakregistered( level.ve_ks_craft_refs[ self.ve_kc_i ] ) ) { return 2; }

    if ( istrue( level.ve_kd_ready ) )
    {
        if ( !self enhancements_ks_drop_ported( undefined ) ) { return 2; }
        if ( !self enhancements_ks_drop_native( undefined ) ) { return 2; }
    }
    if ( isdefined( self killstreaks::getkillstreakinslot( 1 ) ) ) self killstreaks::removekillstreak( 1 );

    self.ve_kc_item = self killstreaks::awardkillstreak( level.ve_ks_craft_refs[ self.ve_kc_i ], "other", undefined, undefined, undefined, 1 );
    if ( !isdefined( self.ve_kc_item ) || !( self killstreaks::getkillstreakinslot( 1 ) === self.ve_kc_item ) ) { return 2; }
    if ( self ishost() || level.players.size == 1 ) { level.ve_held_last = level.ve_ks_craft_refs[ self.ve_kc_i ]; setdvar( @"vega_ks_held", level.ve_held_last ); }
    self currency::sub_currency_amount( #"salvage", self.ve_kc_cost );

    return 1;
}

function enhancements_swap_arsenal( menulist )
{
    if ( !isdefined( menulist ) ) return false;
    level.ve_ml = getscriptbundle( menulist );
    if ( !isdefined( level.ve_ml ) || !isdefined( level.ve_ml.purchasemenus ) ) return false;
    level.ve_old = level.purchasemenu[ #"arsenal" ];
    if ( !isdefined( level.ve_old ) ) return false;
    foreach ( menu in level.ve_ml.purchasemenus )
    {
        if ( !isdefined( menu.menuref ) || menu.menuref != #"arsenal" ) continue;
        level.ve_new = purchasemenu::create_purchasemenu_struct( menu.purchasemenu, undefined );
        if ( !isdefined( level.ve_new ) ) return false;
        foreach ( tab in level.ve_new.tabs )
        {
            if ( !( tab.ref === #"hash_2a699cbbf39ea43b" ) ) continue;
            foreach ( entry in tab.items )
            {
                bundle = getscriptbundle( entry.asset );
                if ( !isdefined( bundle ) || !( bundle.tier == 5 ) || !isdefined( bundle.cost ) ) continue;
                foreach ( target in level.ve_old.tabs )
                {
                    if ( !( target.ref === tab.ref ) ) continue;
                    entry.tabindex = target.index;
                    entry.globalindex = level.ve_old.items.size + 1;
                    entry.tabitemindex = target.items.size + 1;
                    target.items[ entry.tabitemindex ] = entry;
                    level.ve_old.items[ entry.globalindex ] = entry;
                    level.ve_ultra_row = "" + entry.globalindex + "," + bundle.cost;
                    level.ve_ultra_index = entry.globalindex;
                    return true;
                }
            }
        }
        return false;
    }
    return false;
}

function enhancements_ultra_price()
{
    self.ve_up_rarity = self item_weapon::function_fb81bd2fe070faa6( self getcurrentweapon() ) ?? 0;
    self.ve_up_item = purchasemenu::create_item_struct( #"arsenal", level.ve_ultra_index );
    if ( !isdefined( self.ve_up_item ) || !isdefined( self.ve_up_item.cost ) ) return "";
    self.ve_up_cost = self.ve_up_item.cost;
    self.ve_up_tab = purchasemenu::get_purchasemenu_tab( #"arsenal", self.ve_up_item.tabindex );
    if ( isdefined( self.ve_up_tab ) )
    {
        foreach ( tabitem in self.ve_up_tab.items )
        {
            self.ve_up_s = purchasemenu::create_item_struct( #"arsenal", tabitem.globalindex );
            if ( !isdefined( self.ve_up_s ) || !isdefined( self.ve_up_s.cost ) || !isdefined( self.ve_up_s.tier ) ) continue;
            if ( self.ve_up_s.tier > 0 && self.ve_up_s.tier < self.ve_up_item.tier && self.ve_up_s.tier > self.ve_up_rarity )
                self.ve_up_cost += self.ve_up_s.cost;
        }
    }
    return "" + self.ve_up_cost + "," + self.ve_up_rarity;
}

function enhancements_show_ultra()
{
    if ( !istrue( level.ve_ultra ) ) return;
    level.ve_list = level.gametypebundle.purchasemenulist ?? level.gamemodebundle.purchasemenulist;

    if ( enhancements_rarity_count() >= 6 )
    {
        nengine_store_set( "vega_enh", "arsenal_list", "" + level.ve_list );
        nengine_store_save( "vega_enh", "lists" );
        return;
    }

    level.ve_seed = nengine_store_get( "vega_enh", "arsenal_list" );
    if ( !isdefined( level.ve_seed ) || !isstring( level.ve_seed ) || level.ve_seed == "" )
    {
        level.ve_seed = "#x432cf05ca6b147e9f";
    }
    level.ve_hex = level.ve_seed;
    if ( level.ve_hex.size > 2 && getsubstr( level.ve_hex, 0, 2 ) == "#x" ) level.ve_hex = getsubstr( level.ve_hex, 2, level.ve_hex.size );
    foreach ( cand in [ level.ve_seed, level.ve_hex, "hash_" + level.ve_hex, "#x" + level.ve_hex ] )
    {
        if ( enhancements_swap_arsenal( getxhashasset( cand ) ) ) return;
    }
}

function enhancements_save_classic_pap_bundle()
{
    level endon( #"game_ended" );
    while ( !istrue( level.ve_pap_saved ) )
    {
        wait 1;
        if ( !istrue( level.mrp_mode_enabled ) ) continue;
        level.ve_d_pb = enhancements_pap_name();
        if ( level.ve_d_pb == "?" ) continue;
        nengine_store_set( "vega_enh", "pap_bundle", level.ve_d_pb );
        nengine_store_save( "vega_enh", "lists" );
        level.ve_pap_saved = 1;
    }
}

function enhancements_unlocks()
{

    if ( istrue( level.ve_forced ) && !istrue( level.ve_ultra ) && ( level.zm_relic_power_total ?? 0 ) < 6 )
    {
        if ( ( level.arsenal_max_weapon_rarity ?? 4 ) > 4 ) level.arsenal_max_weapon_rarity = 4;
        setomnvar( "ui_show_weapon_upgrade_tier_5", 0 );
    }
    if ( istrue( level.ve_forced ) && !istrue( level.ve_pap4 ) && ( level.zm_relic_power_total ?? 0 ) < 9 )
    {
        if ( ( level.max_pack_a_punch_level ?? 3 ) > 3 ) level.max_pack_a_punch_level = 3;
    }

    if ( istrue( level.ve_forced ) && !istrue( level.ve_gold_armor ) && ( level.zm_relic_power_total ?? 0 ) < 3 )
    {
        if ( ( level.zm_relic_tier ?? 0 ) > 0 ) level.zm_relic_tier = 0;
    }
    if ( istrue( level.ve_gold_armor ) )
    {
        if ( utility::issharedfuncdefined( #"zombie", #"set_golden_armor" ) )
        {
            foreach ( player in level.players )
            {
                if ( !isdefined( player ) || isbot( player ) || istrue( player.hasgoldenarmorplate ) ) continue;
                if ( !isalive( player ) || ( player.platecarrierlevel ?? 0 ) < 4 ) continue;
                player utility::callsharedfunc( #"zombie", #"set_golden_armor" );
            }
        }
    }
    enhancements_ks_install_control_hooks();
    enhancements_ks_crafting();
}

function enhancements_drop_input()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    while ( true )
    {
        self waittill( "ve_drop_down" );
        self.ve_drop_amount = self adsbuttonpressed() ? 1000 : 500;
        self.ve_drop_requested = true;
    }
}

function enhancements_run()
{
    level endon( #"game_ended" );
    level utility::flag_wait_all( "StartGameTypeCallbackFinished", "zombie_perks_init_complete" );
    level.ve_gt = game_utility::getgametype();
    if ( isdefined( level.ve_gt ) && issubstr( level.ve_gt, "_r_mod" ) ) setdvar( @"scr_show_damage_numbers_zombies", 0 );
    if ( !level.zombie_perks_in_use ) return;

    enhancements_load_mask();

    enhancements_pap4_attachments();
    if ( istrue( level.ve_classic_pap ) && isdefined( level.gametypebundle ) )
    {
        level.gametypebundle.var_2a42ba6a1a4e260d = 1;
        level callback::add( "on_pap_machine_purchase", &enhancements_pap_mapname );
        level.ve_mi = getactivemapinfobundle();
        level.ve_cam_b = level.gametypebundle.packapunchbundle;
        if ( isdefined( level.ve_mi ) && isdefined( level.ve_mi.packapunchbundle ) ) level.ve_cam_b = level.ve_mi.packapunchbundle;
        if ( !isdefined( level.ve_cam_b ) && isdefined( level.gamemodebundle ) ) level.ve_cam_b = level.gamemodebundle.packapunchbundle;
        if ( isdefined( level.ve_cam_b ) ) level.ve_cam_b = getscriptbundle( "packapunch:" + level.ve_cam_b );
        if ( isdefined( level.ve_cam_b ) && isdefined( level.ve_cam_b.camolist ) ) level.pap_camos = level.ve_cam_b.camolist;
    }

    if ( !utility::issharedfuncdefined( #"game", #"returnobjectiveid" ) )
        utility::registersharedfunc( #"game", #"returnobjectiveid", &objidpoolmanager::returnobjectiveid );

    setdvar( @"hash_f2118dfbe39b015d", 1 );

    level.sharedfuncs[ #"killstreak" ][ #"maxvehiclesallowed" ] = &enhancements_ks_maxvehicles;

    if ( !isdefined( level.fauxvehiclecount ) ) level.fauxvehiclecount = 0;
    enhancements_ks_init_state();
    level.ve_has_tier_omnvar = hasomnvar( "ui_zm_relic_tier" );
    enhancements_start_relics();
    level.ve_ultra_row = "";
    enhancements_show_ultra();
    setdvar( @"vega_ultra_row", level.ve_ultra_row );
    enhancements_unlocks();
    level thread enhancements_gold_walls();
    level thread enhancements_save_classic_pap_bundle();
    level thread enhancements_peekpkg_loop();
    level thread enhancements_peekfm_input();
    level thread enhancements_pwinter();
    level thread enhancements_xmas();
    level.ve_ticks = 0;
    while ( true )
    {
        wait 0.1;
        level.ve_ticks++;
        enhancements_vtol_guard();
        enhancements_mapcenter();
        enhancements_gas_guard();
        enhancements_ks_vehammo();
        enhancements_ks_caps();
        enhancements_peekfm_adjust();
        enhancements_peekfm_status();
        enhancements_ks_deploy_guard();
        enhancements_ks_device_protect();
        enhancements_mi_operator();
        enhancements_ks_held();
        if ( !istrue( level.ve_kd_ready ) ) enhancements_ks_drop_install();
        else enhancements_ks_drop_watch();

        if ( level.ve_ticks % 2 == 0 ) enhancements_watchdog_guard();
        if ( level.ve_ticks % 50 == 0 ) enhancements_fp_check();
        if ( level.ve_ticks % 3 == 0 ) enhancements_sam_zombie_targets();
        if ( level.ve_ticks % 10 == 0 ) enhancements_unlocks();
        if ( level.ve_ticks % 5 == 0 )
        {
            level.ve_round_enemies = zm_round_spawning::get_round_enemies();
            level.ve_count = level.ve_round_enemies.size;
        }
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || isbot( player ) ) continue;
            if ( !istrue( player.ve_bound ) )
            {
                player setclientdvar( @"vega_ultra_row", level.ve_ultra_row );
                player.ve_bound = true;
                player.ve_fp_since = gettime();
                if ( !isdefined( player.ve_counter ) && isdefined( level.ve_saved_mask ) )
                    player.ve_counter = level.ve_saved_mask % 2;
                player notifyonplayercommand( "ve_drop_down", "+actionslot 2" );
                player thread enhancements_drop_input();
            }

            if ( istrue( level.ve_forced ) && ( level.zm_relic_power_total ?? 0 ) < 3 && level.ve_has_tier_omnvar )
            {
                player.ve_tier_now = 0;
                if ( istrue( level.ve_gold_armor ) ) player.ve_tier_now = level.zm_relic_tier ?? 0;
                if ( player.ve_tier_now != ( player.ve_tier_sent ?? -1 ) )
                {
                    player.ve_tier_sent = player.ve_tier_now;
                    player setclientomnvar( "ui_zm_relic_tier", player.ve_tier_now );
                }
            }
            if ( isdefined( level.ve_ultra_index ) && level.ve_ticks % 3 == 0 )
            {
                player.ve_up_now = player enhancements_ultra_price();
                if ( player.ve_up_now != ( player.ve_up_sent ?? "-" ) )
                {
                    player.ve_up_sent = player.ve_up_now;
                    player setclientdvar( @"vega_ultra_price", player.ve_up_now );
                }
            }
            player.ve_use_now = player usebuttonpressed();
            player.ve_ads_now = player adsbuttonpressed();
            player.ve_drop_now = istrue( player.ve_drop_requested );
            player.ve_pressed = player.ve_use_now && !istrue( player.ve_use );
            player.ve_use = player.ve_use_now;
            player.ve_drop_requested = false;
            player.ve_alive = isalive( player ) && !istrue( player.inlaststand );
            if ( istrue( level.ve_gambler ) && !isdefined( level.ve_gambler_origin ) && !istrue( level.ve_gambler_placing ) && player.ve_alive && ( player ishost() || level.players.size == 1 ) )
            {
                level.ve_gambler_placing = true;
                level thread enhancements_place( player );
            }
            player.ve_near = istrue( level.ve_gambler ) && player.ve_alive && isdefined( level.ve_gambler_origin ) && distance( player.origin, level.ve_gambler_origin ) < 100;
            if ( gettime() < ( player.ve_result_until ?? 0 ) ) player.ve_omni_g = 7 + 16 * player.ve_outcome_code;
            else if ( !player.ve_near ) player.ve_omni_g = 0;
            else if ( isdefined( player.ve_gambled_round ) && player.ve_gambled_round == zm_round_logic::get_rb_round_number() ) player.ve_omni_g = 2;
            else player.ve_omni_g = 1;

            if ( player.ve_omni_g == 0 && istrue( level.ve_peekfm ) && isdefined( level.ve_fm_origin ) && !( level.ve_fm_mode === "none" ) && player.ve_alive && distance( player.origin, level.ve_fm_origin ) < 90 )
                player.ve_omni_g = 8 + 16 * ( level.ve_fm_catalog ?? 0 );
            player enhancements_send();

            if ( istrue( level.ve_peekfm ) && !isdefined( level.ve_fm_spawn ) && player.ve_alive && ( player ishost() || level.players.size == 1 ) )
            {
                level.ve_fm_spawn = player.origin;
                level.ve_fm_yaw = player getplayerangles()[ 1 ];
                level.ve_fm_at = level.ve_ticks + 100;
            }
            if ( isdefined( level.ve_fm_spawn ) && !isdefined( level.ve_fm_origin ) && level.ve_ticks >= level.ve_fm_at ) enhancements_peekfm_place();
            if ( !player.ve_alive ) continue;
            if ( player.ve_near && player.ve_pressed && !player.ve_ads_now ) player enhancements_gamble();
            if ( istrue( level.ve_drops ) && player.ve_drop_now && !istrue( player.slot_open ) && !istrue( player.cp_machine_buying ) )
                player enhancements_drop();
        }
        if ( isdefined( level.ve_gambler_model ) )
        {
            if ( istrue( level.ve_gambler ) ) level.ve_gambler_model show();
            else level.ve_gambler_model hide();
        }
    }
}

function enhancements_peekfm_place()
{
    level.ve_fm_origin = utility::drop_to_ground( level.ve_fm_spawn + anglestoforward( ( 0, level.ve_fm_yaw, 0 ) ) * 80 + ( 0, 0, 50 ), 200 );
    if ( !isdefined( level.ve_fm_origin ) ) level.ve_fm_origin = level.ve_fm_spawn;
    level.ve_fm_angles = ( 0, level.ve_fm_yaw + 180, 0 );

    if ( "" + level.mapname == "zm_sat_firefly" ) { level.ve_fm_origin = ( 24819, -109, 452 ); level.ve_fm_angles = ( 0, 270, 0 ); }

    if ( "" + level.mapname == "zm_sat_scarab" ) { level.ve_fm_origin = ( -629, -1850, 1352 ); level.ve_fm_angles = ( 0, 65, 0 ); }

    if ( "" + level.mapname == "zm_sat_ruby" ) { level.ve_fm_origin = ( -1396, 493, 269 ); level.ve_fm_angles = ( 0, 298, 0 ); }

    if ( "" + level.mapname == "zm_sat_locust" ) { level.ve_fm_origin = ( 4013, -517, 232 ); level.ve_fm_angles = ( 0, 17, 0 ); }

    if ( "" + level.mapname == "zm_sat_hornet" ) { level.ve_fm_origin = ( 625, -24481, 242 ); level.ve_fm_angles = ( 0, 140, 0 ); }

    if ( "" + level.mapname == "zm_sat_mantis" ) { level.ve_fm_origin = ( 55165, -31613, -134 ); level.ve_fm_angles = ( 0, -28, 0 ); }
    level.ve_fm_z = getdvarint( @"vega_peekfm_z", 0 );
    if ( "" + level.mapname == "zm_sat_scarab" && level.ve_fm_z == 0 ) level.ve_fm_z = 32;
    if ( "" + level.mapname == "zm_sat_hornet" && level.ve_fm_z == 0 ) level.ve_fm_z = 28;

    if ( "" + level.mapname == "zm_sat_ruby" && level.ve_fm_z == 0 ) level.ve_fm_z = 5;
    level.ve_fm_mode = "none";
    level.ve_fm_list = getentitylessscriptablearray( "ee_headphones", #targetname );
    if ( isdefined( level.ve_fm_list ) && level.ve_fm_list.size > 0 && isdefined( level.ve_fm_list[ 0 ].type ) )
    {
        level.ve_fm_type = level.ve_fm_list[ 0 ].type;
        level.ve_fm_model = spawnscriptable( level.ve_fm_type, level.ve_fm_origin + ( 0, 0, level.ve_fm_z ), level.ve_fm_angles );
        if ( isdefined( level.ve_fm_model ) ) level.ve_fm_model setscriptablepartstate( "body", "useable" );
        level.ve_fm_mode = "headphones";
    }
    else if ( "" + level.mapname == "zm_sat_scarab" )
    {
        level.ve_fm_model = utility::spawn_model( "t10_zm_gramophone", level.ve_fm_origin, level.ve_fm_angles );
        level.ve_fm_mode = "gramophone";
    }
    else
    {

        level.ve_fm_model = utility::spawn_model( "tag_origin_rigid_care_package", level.ve_fm_origin, level.ve_fm_angles );
        if ( isdefined( level.ve_fm_model ) ) level.ve_fm_model notsolid();
        level.ve_fm_mode = "custom";
    }
    level.ve_fm_catalog = enhancements_peekfm_catalog();
    enhancements_peekfm_init_tracks();

}

function enhancements_peekfm_adjust()
{
    if ( !isdefined( level.ve_fm_type ) || !isdefined( level.ve_fm_model ) || !isdefined( level.ve_fm_origin ) ) return;
    level.ve_fm_live_z = getdvarint( @"vega_peekfm_z", 0 );
    if ( "" + level.mapname == "zm_sat_scarab" && level.ve_fm_live_z == 0 ) level.ve_fm_live_z = 32;
    if ( "" + level.mapname == "zm_sat_hornet" && level.ve_fm_live_z == 0 ) level.ve_fm_live_z = 28;
    if ( "" + level.mapname == "zm_sat_ruby" && level.ve_fm_live_z == 0 ) level.ve_fm_live_z = 5;
    if ( isdefined( level.ve_fm_z ) && level.ve_fm_live_z == level.ve_fm_z ) return;
    level.ve_fm_z = level.ve_fm_live_z;

    if ( isdefined( level.ve_fm_model ) ) level.ve_fm_model freescriptable();
    if ( isdefined( level.ve_fm_type ) )
    {
        level.ve_fm_model = spawnscriptable( level.ve_fm_type, level.ve_fm_origin + ( 0, 0, level.ve_fm_z ), level.ve_fm_angles );
        if ( isdefined( level.ve_fm_model ) ) level.ve_fm_model setscriptablepartstate( "body", "useable" );
    }
}

function enhancements_peekpkg_points()
{
    if ( isdefined( level.ve_pkg_points ) ) return level.ve_pkg_points;
    level.ve_pkg_points = [];

    if ( "" + level.mapname == "zm_sat_firefly" )
        level.ve_pkg_points = [ ( 23465, 297, 321 ), ( 14709, 1966, 914 ), ( 12054, 2003, 1024 ), ( 13722, 3304, 920 ), ( 3878, -1639, -340 ),
            ( 2397, -798, 508 ), ( -7249, -5890, 1576 ), ( -8459, -6335, 1649 ), ( -12117, 3379, 696 ), ( -11793, 4410, 411 ),
            ( 14655, -5759, 525 ), ( 14006, -3056, 638 ), ( 8274, -3596, 529 ), ( 9325, 3816, 747 ), ( -2872, -6833, 984 ),
            ( -8550, 2334, 269 ), ( -10923, -1866, 1191 ), ( 4035, -2764, 378 ), ( 20638, -5616, 42 ), ( 20784, 3215, 287 ) ];

    if ( "" + level.mapname == "zm_sat_ruby" )
        level.ve_pkg_points = [ ( -2691, 237, -13 ), ( 1002, 135, 241 ), ( 3386, 1299, -173 ), ( 4070, -2490, 0 ), ( 2487, -2819, -8 ),
            ( 1209, -1316, 135 ), ( 25, -1310, 240 ), ( 4590, -42457, -13029 ), ( 3446, -42301, -13058 ), ( -1347, 291, 309 ) ];

    if ( "" + level.mapname == "zm_sat_locust" )
        level.ve_pkg_points = [ ( 3320, -530, 206 ), ( 4347, 1167, 179 ), ( 6000, 1686, 112 ), ( 3459, 3488, 84 ), ( 1009, 3449, -151 ),
            ( -565, 5903, 304 ), ( -783, 7400, 267 ), ( 1547, 7618, 515 ), ( 1699, 5774, 62 ), ( 5034, 5411, 224 ),
            ( 5749, 6927, 217 ), ( 665, 1871, 160 ), ( 2246, 1277, 160 ), ( 3490, 2320, 225 ), ( 2665, 4922, 256 ),
            ( 1529, 6401, 253 ), ( 3405, 3801, 110 ), ( 981, 2730, 169 ) ];

    if ( "" + level.mapname == "zm_sat_scarab" )
        level.ve_pkg_points = [ ( -1999, -2304, 1535 ), ( 1798, -2281, 1274 ), ( 4690, 608, 1831 ), ( 62, 3540, 1861 ),
            ( -4940, -2336, 1488 ), ( 4074, -1724, 1408 ), ( 3407, 2533, 2527 ), ( -685, 850, 1913 ), ( -6029, -611, 1616 ),
            ( -2095, 3713, 1608 ), ( -119, 1809, 1701 ), ( 2469, 3421, 1814 ), ( -11, -936, 1470 ) ];

    if ( "" + level.mapname == "zm_sat_hornet" )
        level.ve_pkg_points = [ ( 199, -21664, 421 ), ( 168, -24364, 247 ), ( -1430, -23006, 107 ), ( -2965, -21220, 66 ), ( -1477, -21540, 263 ),
            ( -36, -21044, 615 ), ( 2705, -21297, 382 ), ( 178, -19649, 768 ), ( -637, -17329, 1416 ), ( -648, -19074, 1221 ),
            ( 173, -18130, 1185 ), ( -2092, -21294, 295 ), ( 3277, -21147, 389 ), ( 3644, -23769, 62 ), ( 2496, -23218, 287 ) ];

    if ( "" + level.mapname == "zm_sat_mantis" )
        level.ve_pkg_points = [ ( 55450, -31387, -131 ), ( 54163, -32430, -126 ), ( 54054, -33267, -125 ), ( 53876, -31783, -123 ),
            ( 57122, -32305, -126 ), ( 54468, -29534, -126 ), ( 55115, -29317, -128 ), ( 56634, -31736, 140 ),
            ( 76583, -32741, -104 ), ( 78393, -31336, -123 ), ( 79668, -32289, -133 ), ( 78874, -31233, 42 ),
            ( 77670, -29365, -140 ), ( 76939, -29543, -106 ) ];
    return level.ve_pkg_points;
}

function enhancements_peekpkg_loop()
{
    level endon( #"game_ended" );
    wait 5;

    level.ve_pkg_lastround = zm_round_logic::get_rb_round_number();
    while ( true )
    {
        wait 1;
        level.ve_pkg_nowround = zm_round_logic::get_rb_round_number();
        if ( level.ve_pkg_nowround == level.ve_pkg_lastround ) continue;
        level.ve_pkg_lastround = level.ve_pkg_nowround;

        level.ve_pkg_roll = randomint( 100 );
        if ( level.ve_pkg_roll >= 50 ) continue;
        if ( !istrue( level.ve_peekpkg ) || gettime() < ( level.ve_pkg_busy_until ?? 0 ) ) continue;
        level.ve_pkg_list = enhancements_peekpkg_points();
        if ( level.ve_pkg_list.size == 0 ) continue;
        level thread enhancements_peekpkg_drop( level.ve_pkg_list[ randomint( level.ve_pkg_list.size ) ] );
    }
}

function enhancements_peekpkg_drop( position )
{
    level.ve_pkg_owner = level.players[ 0 ];
    foreach ( player in level.players ) if ( isdefined( player ) && player ishost() ) level.ve_pkg_owner = player;
    if ( !isdefined( level.ve_pkg_owner ) ) return;

    if ( !istrue( level.ve_pkg_type_ready ) )
    {
        level.ve_pkg_leveldata = airdrop::getleveldata( "killstreak" );
        level.ve_pkg_cap_orig = level.ve_pkg_leveldata.capturecallback;
        level.ve_pkg_leveldata.capturecallback = &enhancements_peekpkg_capture;
        level.ve_pkg_type_ready = 1;
    }
    level.ve_pkg_busy_until = gettime() + 150000;

    level.ve_pkg_top = position + ( 0, 0, 1000 );
    level.ve_pkg_portal = spawnscriptable( "sat_zm_spawn_portal", level.ve_pkg_top + ( 0, 0, 20 ) );
    if ( isdefined( level.ve_pkg_portal ) ) level.ve_pkg_portal setscriptablepartstate( "portal", "on" );
    if ( isdefined( level._effect[ "portal_spawn" ] ) ) playfx( level._effect[ "portal_spawn" ], level.ve_pkg_top );
    iprintlnbold( "^3PEEK PACKAGE! ^7A care package has been dropped somewhere..." );

    wait 15;
    level.ve_pkg_streakinfo = killstreak_utility::createstreakinfo( "airdrop", level.ve_pkg_owner );

    level.ve_pkg_data = airdrop::getkillstreakcratedatabystreakname( "uav", 0 );
    level.ve_pkg_adb = level.streakglobals.streakbundles[ "airdrop" ];
    if ( isdefined( level.ve_pkg_adb ) && isdefined( level.ve_pkg_data ) )
    {
        level.ve_pkg_data.cratebasemodel = level.ve_pkg_adb.airdropcratebasemodel;
        if ( isdefined( level.ve_pkg_adb.var_80733e7476cf449e ) ) level.ve_pkg_data.crateclip = getent( level.ve_pkg_adb.var_80733e7476cf449e, #targetname );
    }
    level.ve_pkg_crate = undefined;
    if ( isdefined( level.ve_pkg_data ) && isdefined( level.ve_pkg_owner ) )
        level.ve_pkg_crate = airdrop::dropcrate( level.ve_pkg_owner, level.ve_pkg_owner.team, "killstreak", level.ve_pkg_top, ( 0, randomint( 360 ), 0 ), position, level.ve_pkg_data, 1, undefined, level.ve_pkg_streakinfo );
    if ( isdefined( level.ve_pkg_crate ) )
    {

        if ( !isdefined( level.ve_pkg_streakinfo.mpstreaksysteminfo ) ) level.ve_pkg_streakinfo.mpstreaksysteminfo = spawnstruct();
        if ( isdefined( level.ve_pkg_adb ) && istrue( level.ve_pkg_adb.var_ce0d70ea5df84ecb ) ) airdrop::function_4acf81c10675ced9( level.ve_pkg_crate, level.ve_pkg_streakinfo, level.ve_pkg_owner.team );
        else airdrop::function_4df55287e8514eb2( level.ve_pkg_crate, level.ve_pkg_streakinfo );
        level.ve_pkg_crate.ve_peek = 1;

        level.ve_pkg_crate.var_da903b1e8121ea2 = 1;
        level.ve_pkg_crate thread enhancements_peekpkg_peeks();

        if ( "" + level.mapname == "zm_sat_firefly" )
            level thread enhancements_peekpkg_trial_beam( level.ve_pkg_crate );
        level.ve_pkg_crate.skipminimapicon = 1;
        level.ve_pkg_crate.disallowheadiconid = 1;
    }
    else { level.ve_pkg_busy_until = 0; }
    wait 20;
    if ( isdefined( level.ve_pkg_portal ) )
    {
        level.ve_pkg_portal setscriptablepartstate( "portal", "sound_off" );
        waitframe();
        level.ve_pkg_portal freescriptable();
    }
}

function enhancements_peekpkg_trial_beam( crate )
{
    level endon( #"game_ended" );

    for ( beam_wait = 0; beam_wait < 60; beam_wait++ )
    {
        if ( !isdefined( crate ) || istrue( crate.ve_released ) ) return;
        if ( istrue( crate.isusable ) ) break;
        wait 0.2;
    }
    if ( !isdefined( crate ) || istrue( crate.ve_released ) ) return;

    beam_model = level.gametypebundle.taskaltmodelref;
    beam_scriptable = undefined;
    foreach ( beam_kind in [ "teddtask", "teddtask_killzone", "teddtask_holdzone", "teddtask_holdzone_and_killzone" ] )
    {
        beam_spots = utility::getstructarray( beam_kind, "script_noteworthy" );
        if ( !isdefined( beam_spots ) ) continue;
        foreach ( beam_spot in beam_spots )
        {
            if ( isdefined( beam_spot.var_84a62ee7b6bedad ) )
            {
                beam_scriptable = beam_spot.var_84a62ee7b6bedad;
                break;
            }
        }
        if ( isdefined( beam_scriptable ) ) break;
    }
    if ( !isdefined( beam_model ) && !isdefined( beam_scriptable ) && isdefined( level.gamemodebundle.var_5d18653129c81780 ) )
    {
        beam_bundle = getscriptbundle( level.gamemodebundle.var_5d18653129c81780 );
        if ( isdefined( beam_bundle ) ) beam_model = beam_bundle.model;
    }
    beam_is_scriptable = 0;
    if ( isdefined( beam_model ) )
    {
        beam = spawn( "script_model", crate.origin );
        if ( isdefined( beam ) ) beam setmodel( beam_model );
    }
    else if ( isdefined( beam_scriptable ) )
    {
        beam = spawnscriptable( beam_scriptable, crate.origin, ( 0, 0, 0 ) );
        beam_is_scriptable = 1;
    }
    else
    {
        return;
    }
    if ( !isdefined( beam ) ) { return; }
    beam notsolid();
    waitframe();
    if ( !isdefined( crate ) || istrue( crate.ve_released ) )
    {
        if ( beam_is_scriptable ) beam freescriptable();
        else beam delete();
        return;
    }

    beam show();
    beam utility::scriptable_setpartstate( "on", "static" );
    beam utility::scriptable_setpartstate( "cloud", "activate" );
    wait 1;
    if ( !beam utility::scriptable_setpartstate( "beam", "activate" ) )
    {
        if ( beam_is_scriptable ) beam freescriptable();
        else beam delete();
        return;
    }
    for ( beam_tick = 0; beam_tick < 120; beam_tick++ )
    {
        if ( !isdefined( crate ) || istrue( crate.ve_released ) ) break;
        wait 0.25;
    }
    beam utility::scriptable_setpartstate( "beam", "off" );
    beam utility::scriptable_setpartstate( "cloud", "off" );
    if ( beam_is_scriptable ) beam freescriptable();
    else beam delete();
}

function enhancements_peekpkg_peeks()
{
    level endon( #"game_ended" );

    while ( isdefined( self ) && !istrue( self.isusable ) ) wait 0.2;
    if ( !isdefined( self ) ) return;
    wait 0.5;
    if ( !isdefined( self ) ) return;
    level.ve_pkg_bundle = level.relic_mrp_event_bundle ?? getscriptbundle( %"relic_event:sat_zm_relic_mrp_event" );
    if ( !isdefined( level.ve_pkg_bundle ) ) { return; }
    level.ve_pkg_round = zm_round_logic::get_rb_round_number();
    self.ve_tier = level.ve_pkg_round < 15 ? 1 : ( level.ve_pkg_round < 30 ? 2 : 3 );
    self.ve_peeks = utility::spawn_model( level.ve_pkg_bundle.eventmodel, self.origin + ( 0, 0, getdvarint( @"vega_pkg_peeks_z", 40 ) ), ( 0, self.angles[ 1 ], 0 ) );
    if ( !isdefined( self.ve_peeks ) ) return;
    self.ve_peeks setscriptablepartstate( #"base", #"default", 0 );
    self.ve_peeks setscriptablepartstate( #"damage", #"alive", 0 );

    self.ve_peeks notsolid();
    self.ve_peeks.ve_crate = self;
    self.ve_peeks thread enhancements_peekpkg_peeks_cleanup();
}

function enhancements_peekpkg_peeks_cleanup()
{
    while ( isdefined( self ) && isdefined( self.ve_crate ) ) wait 0.5;
    if ( isdefined( self ) ) self delete();
}

function enhancements_peekpkg_capture( player )
{
    if ( !istrue( self.ve_peek ) )
    {
        if ( isdefined( level.ve_pkg_cap_orig ) ) self [[ level.ve_pkg_cap_orig ]]( player );
        return;
    }
    level.ve_pkg_busy_until = 0;
    if ( istrue( self.ve_released ) ) return;
    self.ve_released = 1;
    if ( !isdefined( self.ve_tier ) )
    {
        level.ve_pkg_round = zm_round_logic::get_rb_round_number();
        self.ve_tier = level.ve_pkg_round < 15 ? 1 : ( level.ve_pkg_round < 30 ? 2 : 3 );
    }
    if ( isdefined( self.ve_peeks ) )
    {
        if ( isdefined( level._effect[ #"mr_peeks_disappear" ] ) ) playfx( level._effect[ #"mr_peeks_disappear" ], self.ve_peeks.origin );
        self.ve_peeks delete();
    }
    enhancements_peekpkg_loot( self.origin + ( 0, 0, 20 ), self.ve_tier );
}

function enhancements_peekpkg_loot( origin, tier )
{
    level.ve_pkg_bundle = level.relic_mrp_event_bundle ?? getscriptbundle( %"relic_event:sat_zm_relic_mrp_event" );
    if ( !isdefined( level.ve_pkg_bundle ) ) { return; }
    if ( tier == 1 ) { level.ve_pkg_reward = level.ve_pkg_bundle.rewardstier1; level.ve_pkg_count = 10; }
    else if ( tier == 2 ) { level.ve_pkg_reward = level.ve_pkg_bundle.rewardstier2; level.ve_pkg_count = 22; }
    else { level.ve_pkg_reward = level.ve_pkg_bundle.rewardstier3; level.ve_pkg_count = 27; }
    if ( !isdefined( level.ve_pkg_reward ) || !isdefined( level.ve_pkg_reward.reliceventitemlist ) ) { return; }
    level.ve_pkg_opts = common_item::items_initspawnoptions_spawnfromposition( origin );
    common_item::function_577fe3f000fcb275( 0.1, level.ve_pkg_count, level.ve_pkg_reward.reliceventitemlist, level.ve_pkg_opts );
    if ( isdefined( level.ve_pkg_bundle.rewardeffect ) ) level thread enhancements_peekpkg_fx( origin, level.ve_pkg_bundle.rewardeffect );
}
function enhancements_peekpkg_fx( origin, effectname )
{
    self.ve_pkg_fx = spawnscriptable( effectname, origin, ( 0, 0, 0 ) );
    wait 5;
    if ( isdefined( self.ve_pkg_fx ) ) self.ve_pkg_fx setscriptablepartstate( #"base", #"hidden", 0 );
    wait 2;
    if ( isdefined( self.ve_pkg_fx ) ) self.ve_pkg_fx freescriptable();
}

function enhancements_peekfm_catalog()
{
    if ( level.ve_fm_mode == "gramophone" ) return 3;
    if ( level.ve_fm_mode != "headphones" ) return 9;
    switch ( "" + level.mapname )
    {
        case "zm_sat_ruby": return 1;
        case "zm_sat_scarab": return 2;
        case "zm_sat_firefly": return 4;
        case "zm_sat_locust": return 5;
        case "zm_sat_hornet": return 6;
        case "zm_sat_mantis": return 7;
        default: return 8;
    }
}

function enhancements_peekfm_init_tracks()
{

    sam = { #title:"Sam's Dream", #alias:"mus_scarab_phonography_sams_dream", #seconds:240 };
    switch ( level.ve_fm_catalog )
    {
        case 1:
            level.ve_fm_tracks = [
                { #title:"Magic", #event:#"headphone_song", #seconds:240 },
                { #title:"Pareidolia Instrumental", #event:#"zm_ruby_song_two", #seconds:240 },
                { #title:"Pareidolia", #event:#"zm_ruby_song_three", #seconds:350 }
            ];
            break;
        case 2: level.ve_fm_tracks = [ { #title:"All We Are", #event:#"headphone_song", #seconds:225 }, sam ]; break;
        case 3: level.ve_fm_tracks = [ sam ]; break;
        case 4: level.ve_fm_tracks = [ { #title:"Elena Siegman - Turn to Ashes", #event:#"headphone_song", #seconds:250 } ]; break;
        case 5: level.ve_fm_tracks = [ { #title:"Vicky Psarakis - No One There", #event:#"headphone_song", #seconds:284 } ]; break;
        case 6: level.ve_fm_tracks = [ { #title:"Malukah - Evencry", #event:#"headphone_song", #seconds:257 } ]; break;
        case 7: level.ve_fm_tracks = [ { #title:"Megan Rice - Come Back Down", #event:#"headphone_song", #seconds:304 } ]; break;
        case 8: level.ve_fm_tracks = [ { #title:"HEADPHONE SONG", #event:#"headphone_song", #seconds:240 } ]; break;
        default: level.ve_fm_tracks = []; break;
    }

    custom_tracks = [
        { #title:"Bring me the Horizon - Dehumanized", #alias:"mp_bodycount_tick_negative_final", #seconds:279 },
        { #title:"Bad Omens - Artificial Suicide", #alias:"mp_bodycount_tick_positive_final", #seconds:197 },
        { #title:"Malukah - Falling to Pieces", #alias:"mus_slaylist_entry_18_intro", #seconds:281 },
        { #title:"Cristina Scabbia - Destroy Something Beautiful", #alias:"mus_slaylist_entry_16_intro", #seconds:263 },
        { #title:"Vicky Psarakis - Slave", #alias:"mus_slaylist_entry_17_intro", #seconds:262 },
        { #title:"Malukah - Drowning", #alias:"mus_slaylist_entry_13_intro", #seconds:387 },
        { #title:"Elena Siegman - Archangel", #alias:"mus_slaylist_entry_10_intro", #seconds:311 },
        { #title:"Elena Siegman & Malukah - The Gift", #alias:"mus_slaylist_entry_12_intro", #seconds:270 },
        { #title:"Elena Siegman - 115", #alias:"mus_slaylist_entry_3_intro", #seconds:229 },
        { #title:"Elena Siegman - Beauty Of Annihilation", #alias:"mus_slaylist_entry_2_intro", #seconds:274 },
        { #title:"Vicky Psarakis - No One There", #alias:"mus_slaylist_entry_22_intro", #seconds:284, #exclude_catalog:5 },
        { #title:"Malukah - Evencry", #alias:"mus_slaylist_entry_23_intro", #seconds:268, #exclude_catalog:6 },
        { #title:"Elena Siegman - Turn to Ashes", #alias:"mus_slaylist_entry_20_intro", #seconds:251, #exclude_catalog:4 },
        { #title:"Megan Rice - Come Back Down", #alias:"mus_slaylist_entry_21_intro", #seconds:307, #exclude_catalog:7 },
        { #title:"Malukah - Where Are We Going", #alias:"mus_startingroom_roundend_intro", #seconds:144 },
        { #title:"Malukah - Always Running", #alias:"mus_startingroom_roundstart_intro", #seconds:356 },
        { #title:"Brian Tuey - Samantha's Desire", #alias:"mus_startingroom_gameover_intro", #seconds:101 },
        { #title:"Clark S. Nova - We All Fall Down", #alias:"mp_bodycount_tick_negative", #seconds:184 },
        { #title:"Avenged Sevenfold - Shepherd of Fire", #alias:"mp_bodycount_tick_positive", #seconds:353 },
        { #title:"Clark S. Nova - Carrion", #alias:"mus_slaylist_entry_6_intro", #seconds:257 },
        { #title:"James McCawley - Love Song For a Deadman", #alias:"mus_zm_exfil_1_exit", #seconds:130 },
        { #title:"Ultimis - Jingle Bells", #alias:"mus_slaylist_entry_8_intro", #seconds:119 },
        { #title:"Sledges - Disgusting", #alias:"mus_slaylist_entry_1_intro", #seconds:211 }
    ];
    foreach ( track in custom_tracks )
    {
        if ( track.exclude_catalog != level.ve_fm_catalog )
            level.ve_fm_tracks[ level.ve_fm_tracks.size ] = track;
    }
}

function enhancements_peekfm_available( from_pause )
{
    return istrue( level.ve_peekfm ) && isdefined( level.ve_fm_tracks ) && isdefined( level.ve_fm_origin )
        && isalive( self ) && !istrue( self.inlaststand ) && !istrue( self.slot_open ) && !istrue( self.cp_machine_buying )
        && ( from_pause || distance( self.origin, level.ve_fm_origin ) < 90 );
}

function enhancements_peekfm_begin( from_pause )
{
    if ( isdefined( self.ve_fm_ticket ) || !self enhancements_peekfm_available( from_pause ) ) return;
    self.ve_fm_catalog = level.ve_fm_catalog;
    self.ve_fm_from_pause = from_pause;

    self.ve_fm_serial = ( self.ve_fm_serial ?? 0 ) % 63 + 1;
    self.ve_fm_ticket = self.ve_fm_serial;
    self.ve_fm_expiry = gettime() + 6000;
    self val::set( "ve_peekfm_picker", "freezecontrols", 1 );
    self val::set( "ve_peekfm_picker", "ignoreme", 1 );
    self enhancements_peekfm_publish();
}

function enhancements_peekfm_publish()
{
    self.ve_fm_ui = self enhancements_peekfm_available( true ) ? "ready" : "0";
    if ( isdefined( self.ve_fm_ticket ) )
        self.ve_fm_ui = "" + self.ve_fm_ticket + "|" + self.ve_fm_catalog;
    if ( self.ve_fm_ui === self.ve_fm_sent ) return;
    if ( self ishost() || level.players.size == 1 ) setdvar( @"vega_peekfm_picker", self.ve_fm_ui );
    else self setclientdvar( @"vega_peekfm_picker", self.ve_fm_ui );
    self.ve_fm_code = self.ve_fm_ui == "ready" ? 2000 + ( level.ve_fm_catalog ?? 0 ) % 100 : 0;
    if ( isdefined( self.ve_fm_ticket ) ) self.ve_fm_code = 2 + 16 * ( self.ve_fm_ticket % 64 ) + ( ( self.ve_fm_catalog ?? 0 ) % 16 );
    self setclientomnvar( "ui_killcam_killedby_attachment1", self.ve_fm_code );
    self.ve_fm_sent = self.ve_fm_ui;
}

function enhancements_peekfm_close()
{
    self.ve_fm_ticket = undefined;
    self.ve_fm_from_pause = undefined;
    self val::reset( "ve_peekfm_picker", "freezecontrols" );
    self val::reset( "ve_peekfm_picker", "ignoreme" );
    self enhancements_peekfm_publish();
}

function enhancements_peekfm_request( request )
{

    ticket = int( request / 32 );
    action = request % 32;
    if ( !isdefined( self.ve_fm_ticket ) || self.ve_fm_ticket != ticket ) return;

    if ( action == 0 || gettime() >= self.ve_fm_expiry || !self enhancements_peekfm_available( self.ve_fm_from_pause ) )
    {
        self enhancements_peekfm_close();
        return;
    }
    if ( action == 1 ) self.ve_fm_expiry = gettime() + 6000;
    else if ( action - 1 <= level.ve_fm_tracks.size )
    {
        enhancements_peekfm_play( action - 1 );
        self enhancements_peekfm_close();
    }
}

function enhancements_peekfm_match_cleanup()
{
    level waittill( #"game_ended" );
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && isdefined( player.ve_fm_ticket ) )
            player enhancements_peekfm_close();
    }
}

function enhancements_peekfm_input()
{
    level endon( #"game_ended" );
    level thread enhancements_peekfm_match_cleanup();
    while ( true )
    {
        wait 0.05;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || isbot( player ) ) continue;

            player.ve_fm_use_was = istrue( player.ve_fm_use_held );
            player.ve_fm_use_held = player usebuttonpressed();
            player.ve_fm_press = player.ve_fm_use_held && !player.ve_fm_use_was;

            if ( isdefined( player.ve_fm_ticket ) )
            {
                if ( !player enhancements_peekfm_available( player.ve_fm_from_pause ) || gettime() >= player.ve_fm_expiry )
                    player enhancements_peekfm_close();
            }
            else
            {
                if ( player.ve_fm_press ) player enhancements_peekfm_begin( false );
                player enhancements_peekfm_publish();
            }
        }
    }
}

function enhancements_peekfm_play( selection )
{
    if ( !istrue( level.ve_peekfm ) ) return;
    track = level.ve_fm_tracks[ selection - 1 ];
    if ( !isdefined( track ) ) return;

    if ( !isdefined( level.ve_fm_played ) ) level.ve_fm_played = [];
    level.ve_fm_had_event = 0;
    foreach ( old in level.ve_fm_played )
    {
        if ( isdefined( old.event ) ) level.ve_fm_had_event = 1;
    }
    if ( level.ve_fm_had_event ) level musicbank_utility::clearmusicbankevent( level.players );

    foreach ( listener in level.players )
    {
        if ( !isdefined( listener ) || isbot( listener ) ) continue;
        foreach ( old in level.ve_fm_played )
        {
            if ( isdefined( old.alias ) ) listener stoplocalsound( old.alias );
        }
        if ( isdefined( track.alias ) ) listener playlocalsound( track.alias );
    }
    level.ve_fm_played = [ track ];
    if ( isdefined( track.event ) )
        level musicbank_utility::setmusicbankevent( level.players, track.event );

    level.ve_fm_track = track;
    level.ve_fm_sel = selection;
    level.ve_fm_next = gettime() + track.seconds * 1000;
    enhancements_peekfm_status();
    iprintlnbold( "^293.5 Peeks F.M." );
}

function enhancements_peekfm_status()
{
    remaining = max( 0, int( ( ( level.ve_fm_next ?? 0 ) - gettime() + 999 ) / 1000 ) );
    status = remaining + "|" + ( remaining > 0 ? level.ve_fm_track.title : "" );
    level.ve_fm_omni = remaining > 0 ? int( min( remaining, 1023 ) + 1024 * ( ( level.ve_fm_sel ?? 0 ) % 64 ) + 65536 * ( ( level.ve_fm_catalog ?? 0 ) % 16 ) ) : 0;
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || isbot( player ) || player.ve_fm_status === status ) continue;
        player.ve_fm_status = status;
        player setclientomnvar( "ui_killcam_killedby_progress", level.ve_fm_omni );
        if ( player ishost() || level.players.size == 1 ) setdvar( @"vega_peekfm_status", status );
        else player setclientdvar( @"vega_peekfm_status", status );
    }
}

function enhancements_place( player )
{
    level endon( #"game_ended" );
    wait 16;
    if ( !isdefined( player ) ) { level.ve_gambler_placing = false; return; }
    level.ve_gambler_angles = player getplayerangles();
    level.ve_gambler_origin = utility::drop_to_ground( player.origin + anglestoforward( ( 0, level.ve_gambler_angles[ 1 ], 0 ) ) * 150 + ( 0, 0, 50 ), 200 );
    if ( "" + level.mapname == "zm_sat_firefly" )
    {
        level.ve_gambler_origin = (25011, -84, 422);
        level.ve_gambler_angles = (0, -91, 0);
    }
    if ( "" + level.mapname == "zm_sat_ruby" )
    {
        level.ve_gambler_origin = (-1416, -542, 240);
        level.ve_gambler_angles = (0, -107, 0);
    }
    if ( "" + level.mapname == "zm_sat_mantis" )
    {
        level.ve_gambler_origin = (55098, -31084, -118);
        level.ve_gambler_angles = (0, -147, 0);
    }
    if ( "" + level.mapname == "zm_sat_locust" )
    {
        level.ve_gambler_origin = (3619, -247, 223);
        level.ve_gambler_angles = (0, -271, 0);
    }
    if ( "" + level.mapname == "zm_sat_hornet" )
    {
        level.ve_gambler_origin = (405, -23660, 167);
        level.ve_gambler_angles = (0, -273, 0);
    }
    if ( "" + level.mapname == "zm_sat_scarab" )
    {
        level.ve_gambler_origin = (405, -3423, 1684);
        level.ve_gambler_angles = (0, -297, 0);
    }
    if ( !isdefined( level.ve_gambler_origin ) ) { level.ve_gambler_placing = false; return; }
    if ( isarray( level.a_s_arsenal_locations ) )
    {
        foreach ( s_arsenal in level.a_s_arsenal_locations )
        {
            if ( isdefined( s_arsenal ) && isdefined( s_arsenal.mdl_arsenal ) && isdefined( s_arsenal.mdl_arsenal.model ) )
            {
                level.ve_gambler_xmodel = s_arsenal.mdl_arsenal.model;
                break;
            }
        }
    }
    if ( !isdefined( level.ve_gambler_xmodel ) ) level.ve_gambler_xmodel = level.gamemodebundle.arsenalmodel ?? "t10_zm_weapon_machine_fxanim";
    level.ve_gambler_model = spawn( "script_model", level.ve_gambler_origin );
    level.ve_gambler_model.angles = ( 0, level.ve_gambler_angles[ 1 ] + 180, 0 );
    level.ve_gambler_model setmodel( level.ve_gambler_xmodel );
    if ( !level.ve_gambler_model isscriptable() ) return;
    if ( level.ve_gambler_model getscriptablehaspart( "anim" ) && level.ve_gambler_model getscriptableparthasstate( "anim", "power_on" ) )
        level.ve_gambler_model setscriptablepartstate( "anim", "power_on" );
    if ( level.ve_gambler_model getscriptablehaspart( "base" ) && level.ve_gambler_model getscriptableparthasstate( "base", "arsenal_idle" ) )
        level.ve_gambler_model setscriptablepartstate( "base", "arsenal_idle" );
}

function enhancements_drop()
{
    self.ve_angles = self getplayerangles();
    self.ve_ground = utility::drop_to_ground( self.origin + anglestoforward( ( 0, self.ve_angles[ 1 ], 0 ) ) * 90 + ( 0, 0, 50 ), 150 );
    if ( !isdefined( self.ve_ground ) ) return;
    if ( !self currency::attempt_purchase( #"essence", self.ve_drop_amount, 1, undefined, #"perk" ) ) return;
    self.ve_drop_bundle = self.ve_drop_amount == 1000 ? %"itemspawnentry:zm_t10_item_essence_large_1000" : %"itemspawnentry:zm_t10_item_essence_small_500";
    self.ve_items = common_item::function_61c2c0251e742ffd( self.ve_drop_bundle, self.ve_drop_amount, common_item::function_f5dfaa3bbdf99a33( self.ve_ground, self.ve_ground + ( 0, 0, 25 ) ) );
    if ( !isdefined( self.ve_items ) || ( isarray( self.ve_items ) && self.ve_items.size == 0 ) )
        self currency::add_currency_amount( #"essence", self.ve_drop_amount, #"points_drop_failed" );
}

function enhancements_gamble()
{
    self.ve_round = zm_round_logic::get_rb_round_number();
    if ( ( isdefined( self.ve_gambled_round ) && self.ve_gambled_round == self.ve_round ) || gettime() < ( self.ve_next_gamble ?? 0 ) ) return;
    self.ve_next_gamble = gettime() + 1000;
    if ( !self currency::attempt_purchase( #"essence", 1000, 1, undefined, #"perk" ) )
    {
        self.ve_outcome_code = 6;
        self.ve_result_until = gettime() + 3000;
        return;
    }
    self.ve_gambled_round = self.ve_round;
    self.ve_outcome = randomint( 6 );
    if ( self.ve_outcome == 0 ) self currency::add_currency_amount( #"essence", 3000, #"gambler" );
    else if ( self.ve_outcome == 1 ) self currency::add_currency_amount( #"essence", 5000, #"gambler" );
    else if ( self.ve_outcome == 2 )
    {
        foreach ( gun in self getweaponslistprimaries() ) self givemaxammo( gun );
    }
    else if ( self.ve_outcome == 3 ) self zombie_perks::give_random_new_perk( undefined, 1 );
    else if ( self.ve_outcome == 4 ) self currency::sub_currency_amount( #"essence", int( ( self currency::get_currency_amount( #"essence" ) ?? 0 ) / 2 ) );
    self.ve_outcome_code = self.ve_outcome;
    self.ve_result_until = gettime() + 3000;
}

function enhancements_send()
{
    self.ve_omni_code = self.ve_omni_g;
    if ( self.ve_omni_code == 0 ) self.ve_omni_code = self.vs_omni ?? 0;
    if ( self.ve_omni_code == 0 ) self.ve_omni_code = self.ve_kd_omni ?? 0;
    if ( self.ve_omni_code == 0 ) self.ve_omni_code = self.owc_omni ?? 0;
    if ( self.ve_omni_code == 0 ) self.ve_omni_code = self.owc_portal_omni ?? 0;
    self.ve_omni_count = int( min( level.ve_count ?? 0, 511 ) );
    self.ve_omni_value = self.ve_omni_code + 4194304 * self.ve_omni_count;
    if ( isdefined( self.ve_omni_last ) && self.ve_omni_last == self.ve_omni_value ) return;

    self.ve_omni_kind = self.ve_omni_code % 16;
    if ( self.ve_omni_kind === self.ve_omni_lastkind && gettime() < ( self.ve_omni_next ?? 0 ) ) return;
    self.ve_omni_lastkind = self.ve_omni_kind;
    self.ve_omni_next = gettime() + 300;
    self.ve_omni_last = self.ve_omni_value;
    self setclientomnvar( "ui_killcam_killedby_operator_weapon_loot_id", self.ve_omni_value );
}

function enhancements_pwinter()
{
    level endon( #"game_ended" );
    if ( !istrue( level.ve_pwinter ) || "" + level.mapname != "zm_sat_mantis" ) return;
    utility::flag_wait( "timetravel_system_ready" );
    while ( !isdefined( level.var_6781718da4f78d1c ) ) wait 0.1;
    if ( level.var_6781718da4f78d1c.roundnumber != 1 || ( level.vmu_round ?? 1 ) > 1 || !isdefined( level.timetravel ) ) return;
    if ( !utility::issharedfuncdefined( #"sat_timetravel", #"timetravel" ) ) return;
    level.ve_pw_past = undefined;
    foreach ( t in level.timetravel.timelines )
    {
        if ( t.name == "past" ) level.ve_pw_past = t;
    }
    if ( !isdefined( level.ve_pw_past ) ) return;

    level.ve_pw_clear_prev = level.should_round_clear;
    level.should_round_clear = &enhancements_pw_round_clear;
    level.ve_pw_delay_prev = level.override_zombie_spawn_delay;
    level.override_zombie_spawn_delay = &enhancements_pw_spawn_delay;
    level.ve_pw_speed_prev = level.override_zombie_speed_set;
    level.override_zombie_speed_set = &enhancements_pw_zombie;
    level.ve_pw_speed = undefined;
    level.ve_pw_round = 1;
    level.ve_pw_t0 = gettime();
    level.ve_pw_on = 1;
    level.ve_pw_fired = 0;
    level.ve_pw_placed = 0;
    callback::add( #"player_spawned", &enhancements_pw_spawned );

    while ( !istrue( level.ve_pw_placed ) )
    {
        foreach ( player in level.players )
        {
            if ( isdefined( player ) && istrue( player.hasspawned ) ) player enhancements_pw_place();
        }
        if ( !istrue( level.ve_pw_placed ) ) wait 0.05;
    }
    enhancements_pw_set_past();
    level.ve_pw_t0 = gettime();
    level.ve_pw_shown = 1;
    level thread enhancements_pw_pump();
    level thread enhancements_pw_timer();
    level thread enhancements_pw_rift_hook();
}

function enhancements_pw_spawned( params )
{
    if ( istrue( level.ve_pw_on ) ) self enhancements_pw_place();
}

function enhancements_pw_place()
{
    if ( !isdefined( self ) || istrue( self.is_timetraveling ) ) return;
    level.ve_pw_near = undefined;
    foreach ( t in level.timetravel.timelines )
    {
        if ( !isdefined( level.ve_pw_near ) || distance( self.origin, t.origin ) < distance( self.origin, level.ve_pw_near.origin ) ) level.ve_pw_near = t;
    }
    if ( !isdefined( level.ve_pw_near ) || level.ve_pw_near == level.ve_pw_past ) return;
    self setorigin( self.origin + ( level.ve_pw_past.origin - level.ve_pw_near.origin ) );
    level.ve_pw_zone = zone_manager::get_zone_from_location( self.origin );
    if ( isdefined( level.ve_pw_zone ) && !zone_manager::function_65305a611c6226d9( self.origin ) )
        zone_manager::set_zone_enabled( level.ve_pw_zone.script_zone_name, 1 );
    if ( !istrue( level.ve_pw_placed ) ) level.ve_pw_from = level.ve_pw_near;
    level.ve_pw_placed = 1;
}

function enhancements_pw_set_past()
{
    if ( level.timetravel.timeline == level.ve_pw_past ) return;
    level callback::callback( "pre_timetravel_done", {} );
    level notify( #"pre_timetravel_done", level.ve_pw_past );
    foreach ( entity in level.timetravel.timetravel_entities )
    {
        if ( !isdefined( entity ) || !isdefined( entity.timetravel ) || istrue( entity.is_timetraveling ) ) continue;
        entity.origin = entity.origin + ( level.ve_pw_past.origin - level.ve_pw_from.origin );
    }
    level.timetravel.timeline = level.ve_pw_past;
    level callback::callback( "timetravel_done", {} );
    level notify( #"timetravel_done", level.ve_pw_past.name );
}

function enhancements_pw_nuke_spot()
{
    return ( 83667, -21919, 359 );
}

function enhancements_pw_host()
{
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && player ishost() ) return player;
    }
    return level.players[ 0 ];
}

function enhancements_pw_pump()
{
    level endon( #"game_ended" );
    level.ve_pw_tick = 0;
    while ( istrue( level.ve_pw_on ) )
    {
        if ( level.var_a009ab14ee0d3223.state == 1 )
            level.var_a009ab14ee0d3223.var_5c8829ccd69f3862 = level.var_a009ab14ee0d3223.zombiesspawnedthisround.size + 24;
        level.ve_pw_round = 1 + int( ( gettime() - level.ve_pw_t0 ) / 10000 );
        level.ve_pw_tick++;
        if ( level.ve_pw_tick % 5 == 0 ) enhancements_pw_speed_all();
        wait 0.2;
    }
}

function enhancements_pw_stage()
{
    level.ve_pw_el = gettime() - level.ve_pw_t0;
    if ( level.ve_pw_el >= 105000 ) return "super_sprint";
    if ( level.ve_pw_el >= 65000 ) return "sprint";
    if ( level.ve_pw_el >= 30000 ) return "run";
    return undefined;
}

function enhancements_pw_speed_all()
{
    level.ve_pw_speed = enhancements_pw_stage();
    if ( !isdefined( level.ve_pw_speed ) ) return;
    foreach ( ai in zm_round_spawning::get_round_enemies() )
    {
        if ( !isdefined( ai ) || !isdefined( ai.ve_pw_speed ) || ai.ve_pw_speed == level.ve_pw_speed ) continue;
        ai.ve_pw_speed = level.ve_pw_speed;
        ai zombie_utils::function_a8ce00e0448cb6f0( ai.ve_pw_speed, "vega_pwinter", 50 );
    }
}

function enhancements_pw_zombie()
{
    if ( isdefined( level.ve_pw_speed_prev ) ) self [[ level.ve_pw_speed_prev ]]();
    else zm_round_spawning::set_spawned_zombies_move_speed( self, 3 );
    if ( !istrue( level.ve_pw_on ) || !isdefined( self ) || !isalive( self ) ) return;
    if ( self.aicategory === "normal" && ( self.subclass === "zombie_base" || self.subclass === "zombie_vermin" ) )
    {
        self.var_76a3d9c353b6fc50 = self.kiastring;
        self.kiastring = #"zombie_task_kia";
        if ( self.subclass == "zombie_base" ) self utility::scriptable_setpartstate( "base", "base_purple_eyes" );
        else self utility::scriptable_setpartstate( "eyes", "purple_eyes" );
        self callback::add( #"on_ai_killed", &enhancements_pw_killed );
    }
    if ( level.ve_pw_round > 1 ) self zombie_utils::set_zombie_round_difficulty( level.ve_pw_round );
    self.ve_pw_speed = "walk";
    if ( !isdefined( level.ve_pw_speed ) ) return;
    self.ve_pw_speed = level.ve_pw_speed;
    self zombie_utils::function_a8ce00e0448cb6f0( self.ve_pw_speed, "vega_pwinter", 50 );
}

function enhancements_pw_killed( params )
{
    if ( self.subclass === "zombie_base" ) self utility::scriptable_setpartstate( "base", "base_on" );
    else if ( self.subclass === "zombie_vermin" ) self utility::scriptable_setpartstate( "eyes", "off" );
}

function enhancements_pw_spawn_delay( roundnumber, specialroundstruct )
{
    level.ve_pw_d = undefined;
    if ( isdefined( level.ve_pw_delay_prev ) ) level.ve_pw_d = [[ level.ve_pw_delay_prev ]]( roundnumber, specialroundstruct );
    if ( !istrue( level.ve_pw_on ) ) return level.ve_pw_d;
    if ( !isdefined( level.ve_pw_d ) ) level.ve_pw_d = zm_round_spawning::get_zombie_spawn_delay_for_round( roundnumber, specialroundstruct );
    level.ve_pw_f = 1 - ( gettime() - level.ve_pw_t0 ) / 400000;
    if ( level.ve_pw_f < 0.25 ) level.ve_pw_f = 0.25;
    return level.ve_pw_d * level.ve_pw_f;
}

function enhancements_pw_round_clear( roundnumber )
{
    if ( istrue( level.ve_pw_on ) ) return false;
    if ( istrue( level.ve_pw_restart ) )
    {
        level.ve_pw_restart = 0;
        return false;
    }
    if ( isdefined( level.ve_pw_clear_prev ) ) return [[ level.ve_pw_clear_prev ]]( roundnumber );
    return true;
}

function enhancements_pw_rift_hook()
{
    level endon( #"game_ended" );
    while ( !isdefined( level.scriptable_used_by_part_funcs ) || !isdefined( level.scriptable_used_by_part_funcs[ "base" ] ) || !isdefined( level.timewarps ) ) wait 0.5;
    level.ve_pw_uses = level.scriptable_used_by_part_funcs[ "base" ];
    level.scriptable_used_by_part_funcs[ "base" ] = [ &enhancements_pw_use ];
    level.ve_pw_cost = level.timewarps.data.cost;
    if ( istrue( level.ve_pw_on ) ) level.timewarps.data.cost = 0;
}

function enhancements_pw_use( instance, part, state, player, bypart, usestring )
{
    if ( istrue( level.ve_pw_on ) && !istrue( level.ve_pw_fired ) && isdefined( instance ) && instance.type === "sat_zm_timetravel_timewarp" )
    {
        if ( !istrue( instance.is_active ) || utility::flag( "timetravel_ongoing" ) ) return;
        level.ve_pw_fired = 1;
        foreach ( timewarp in level.timewarps.instances )
        {
            timewarp.is_active = 0;
            timewarp setscriptablepartstate( "effects", "warping" );
        }
        level thread enhancements_pw_end();
        return;
    }
    foreach ( func in level.ve_pw_uses )
    {
        if ( isdefined( func ) ) [[ func ]]( instance, part, state, player, bypart, usestring );
    }
}

function enhancements_pw_end()
{
    level endon( #"game_ended" );
    level.ve_pw_on = 0;
    level.ve_pw_restart = 1;
    level.var_a009ab14ee0d3223.var_5c8829ccd69f3862 = level.var_a009ab14ee0d3223.zombiesspawnedthisround.size;
    zm_round_spawning::pause_round_spawning( 1, "vega_pwinter" );
    level.ve_pw_host = enhancements_pw_host();
    level.ve_pw_goal = enhancements_pw_nuke_spot();
    if ( isdefined( level.ve_pw_host ) )
    {
        if ( !isdefined( level.ve_pw_goal ) ) level.ve_pw_goal = level.ve_pw_host.origin + anglestoforward( ( 0, level.ve_pw_host.angles[ 1 ], 0 ) ) * 3000;
        level.ve_pw_host thread enhancements_nuke_run( undefined );
    }
    for ( level.ve_pw_count = 5; level.ve_pw_count > 0; level.ve_pw_count-- )
    {
        enhancements_pw_omni();
        wait 1;
    }
    enhancements_pw_omni();
    wait 4;
    level.ve_pw_goal = undefined;
    enhancements_pw_stop_song();
    if ( level.timetravel.timeline.name != "future" )
    {
        level.timetravel.enabled = 1;
        level utility::callsharedfunc( #"sat_timetravel", #"timetravel", undefined, {} );
    }
    level.ve_pw_shown = 0;
    enhancements_pw_stop_song();
    setomnvar( "ui_game_type_kill_value", 0 );
    setomnvar( "ui_round_num", level.var_6781718da4f78d1c.roundnumber );
    if ( isdefined( level.ve_pw_cost ) ) level.timewarps.data.cost = level.ve_pw_cost;
    time_warps::activate();
    zm_round_spawning::pause_round_spawning( 0, "vega_pwinter" );
}

function enhancements_pw_stop_song()
{
    level.ve_pw_music_off = 1;
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && !isbot( player ) ) player stoplocalsound( "mus_slaylist_entry_3_intro" );
    }
}

function enhancements_pw_omni()
{
    level.ve_pw_secs = int( ( gettime() - level.ve_pw_t0 ) / 1000 ) % 80000;
    setomnvar( "ui_game_type_kill_value", 500000 + 80000 * ( level.ve_pw_count ?? 0 ) + level.ve_pw_secs );
}

function enhancements_pw_timer()
{
    level endon( #"game_ended" );
    while ( istrue( level.ve_pw_shown ) )
    {
        enhancements_pw_omni();
        if ( gettime() >= ( level.ve_pw_song_next ?? 0 ) )
        {
            level.ve_pw_song_next = gettime() + 230000;
            foreach ( player in level.players )
            {
                if ( isdefined( player ) ) player.ve_pw_song = undefined;
            }
        }
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || isbot( player ) || istrue( player.ve_pw_song ) || istrue( level.ve_pw_music_off ) ) continue;
            player.ve_pw_song = 1;
            player stoplocalsound( "mus_slaylist_entry_3_intro" );
            player playlocalsound( "mus_slaylist_entry_3_intro" );
        }
        wait 1;
    }
}

function enhancements_xmas()
{
    level endon( #"game_ended" );
    if ( !istrue( level.ve_xmas ) || !isdefined( level.bgb ) || !isdefined( level.bgb[ "holiday_cheer" ] ) ) return;
    while ( true )
    {
        foreach ( player in level.players )
        {
            if ( isdefined( player ) && isalive( player ) ) player enhancements_xmas_cheer();
        }
        wait 2;
    }
}

function enhancements_xmas_cheer()
{
    if ( !isdefined( self.bgb_enabled ) || isdefined( self.bgb_enabled[ "holiday_cheer" ] ) ) return;
    self.bgb_enabled[ "holiday_cheer" ] = spawnstruct();
    self.bgb_enabled[ "holiday_cheer" ].start_time = gettime();
    self.bgb_enabled[ "holiday_cheer" ].time_left_at_start = 999999;
    if ( isdefined( level.bgb[ "holiday_cheer" ].enable_func ) ) self thread [[ level.bgb[ "holiday_cheer" ].enable_func ]]();
}
