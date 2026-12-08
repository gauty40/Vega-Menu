#using scripts\common\utility;
#using scripts\common\trace;
#using scripts\mp\perk_machines;
#using scripts\mp\pack_a_punch;
#using scripts\mp\magicbox;
#using scripts\mp\crafting_table;
#using scripts\mp\arsenal;
#using script_4478f81b31480314;
#using script_aa3bac81ad4fc8e;
#using scripts\mp\wallbuy_armor;
#using scripts\mp\zm\systems\zm_armor;
#using scripts\mp\wallbuy;
#using scripts\mp\interaction;
#using scripts\mp\ammo_cache;
#using scripts\mp\zm\systems\zm_round_accelerant;
#using scripts\mp\currency;
#using scripts\mp\common\perks\zombie\zombie_perks;
#namespace zm_one_window;

autoexec owc_init()
{

    if ( getdvar( @"owc_force", "" ) == "" ) setdvar( @"owc_force", "0" );
    if ( !owc_selected() )
    {
        level thread owc_wait_force();
        return;
    }
    owc_start();
}

function owc_wait_force()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    while ( getdvarint( @"owc_force", 0 ) == 0 ) wait 1;
    owc_start();
}
function owc_start()
{
    if ( getdvar( @"owc", "" ) == "" ) setdvar( @"owc", "1" );
    if ( getdvar( @"owc_radius", "" ) == "" ) setdvar( @"owc_radius", "500" );

    if ( getdvar( @"owc_wall_z", "" ) == "" ) setdvar( @"owc_wall_z", "-40" );
    if ( getdvar( @"owc_wall_model", "" ) == "" ) setdvar( @"owc_wall_model", "" );
    if ( getdvar( @"owc_wall_yaw", "" ) == "" ) setdvar( @"owc_wall_yaw", "0" );

    if ( getdvar( @"owc_confine", "" ) == "" ) setdvar( @"owc_confine", "0" );
    level.owc_walls = [];
    level.owc_src = [];
    level.owc_clips = 0;
    level thread owc_main();
}

function owc_selected()
{
    if ( getdvarint( @"owc_force", 0 ) != 0 ) return true;
    return getdvar( @"hash_dddf7dca1a52e591", "null" ) == "one_window_challenge" &&
        ( getdvar( "mapname" ) == "zm_sat_scarab" || getdvar( "ui_mapname" ) == "zm_sat_scarab" );
}

function owc_presets()
{
    level.owc_presets = [];

    level.owc_presets[ "zm_sat_scarab" ] = ( 29430, -29535, 2120 );

    level.owc_line_presets = [];
    level.owc_line_presets[ "zm_sat_scarab" ] = [ 28500, 30400, -29365, 29913, 90 ];

    level.owc_line_extras = [];
    level.owc_line_extras[ "zm_sat_scarab" ] = [ 29050, -29440, -90, 29250, -29390, 0, 29600, -29440, 180 ];
}

function owc_spawn_line_extras()
{
    if ( istrue( level.owc_extras_done ) || !isdefined( level.owc_line_extras[ level.owc_map ] ) ) return;
    level.owc_extras_done = 1;
    level.owc_le = level.owc_line_extras[ level.owc_map ];
    level.owc_lez = level.owc_center[ 2 ];
    owc_spawn_line_perks();
    level.owc_gum = spawnstruct();
    level.owc_gum.origin = ( level.owc_le[ 0 ] + getdvarint( @"owc_gum_x", 0 ), level.owc_le[ 1 ] + getdvarint( @"owc_gum_y", 0 ), level.owc_lez + getdvarint( @"owc_gum_z", 0 ) );
    level.owc_gum.angles = ( 0, level.owc_le[ 2 ] + getdvarint( @"owc_gum_yaw", 0 ), 0 );
    level.owc_gum bgb_machine::function_9a3e81eb8357ad32( undefined );
    owc_spawn_armor( ( level.owc_le[ 3 ], level.owc_le[ 4 ], level.owc_lez ), level.owc_le[ 5 ] );
    if ( getdvarint( @"owc_box", 1 ) != 0 ) owc_spawn_box( ( level.owc_le[ 6 ], level.owc_le[ 7 ], level.owc_lez ), level.owc_le[ 8 ] );
}

function owc_spawn_line_perks()
{
    if ( level.owc_map != "zm_sat_scarab" || getdvarint( @"owc_perks", 1 ) == 0 ) return;
    level.owc_perk_refs = [ "specialty_juggernog", "specialty_quickrevive", "specialty_speedcola", "specialty_staminup",
        "specialty_deadshot", "specialty_elemental_pop", "specialty_phd_flopper", "specialty_death_perception",
        "specialty_vulture_aid", "specialty_m_mod", "specialty_d_mod", "specialty_w_mod", "specialty_y_mod", "specialty_z_mod" ];
    level.owc_perk_spots = [ ( 28985, -29782, 90 ), ( 29144, -29783, 88 ), ( 29219, -29779, 89 ), ( 28839, -29635, 0 ),
        ( 28839, -29486, 0 ), ( 28839, -29413, 0 ), ( 28944, -29410, -90 ), ( 29009, -29411, -90 ), ( 29136, -29410, -88 ),
        ( 29335, -29410, -92 ), ( 29600, -29782, 90 ), ( 29655, -29782, 90 ), ( 29709, -29782, 89 ), ( 29876, -29782, 88 ) ];
    for ( level.owc_pi2 = 0; level.owc_pi2 < level.owc_perk_refs.size; level.owc_pi2++ )
    {
        level.owc_ps2 = spawnstruct();
        level.owc_ps2.origin = ( level.owc_perk_spots[ level.owc_pi2 ][ 0 ], level.owc_perk_spots[ level.owc_pi2 ][ 1 ], 2120 );
        level.owc_ps2.angles = ( 0, level.owc_perk_spots[ level.owc_pi2 ][ 2 ] + getdvarint( @"owc_perk_yaw", 0 ), 0 );
        level.owc_ps2.script_noteworthy = level.owc_perk_refs[ level.owc_pi2 ];
        level.owc_ps2.owc_always_on = 1;
        level.owc_ps2.owc_idx = level.owc_pi2;
        level.owc_ps2 thread owc_perk_machine();
    }
}

function owc_perk_model( ref )
{
    if ( isdefined( level._custom_perks[ ref ] ) && isdefined( level._custom_perks[ ref ].str_scriptable ) ) return level._custom_perks[ ref ].str_scriptable;
    level.owc_pm_any = undefined;
    foreach ( machine in level.a_s_perk_machines ?? [] )
    {
        if ( !isdefined( machine ) || istrue( machine.owc_always_on ) || !isdefined( machine.mdl_perk_machine ) || isent( machine.mdl_perk_machine ) || !isdefined( machine.mdl_perk_machine.scriptablename ) ) continue;
        if ( isdefined( machine.script_noteworthy ) && ( machine.script_noteworthy == ref || machine.script_noteworthy == getxhash( ref ) ) ) return machine.mdl_perk_machine.scriptablename;
        if ( !istrue( machine.is_wunderfizz ) && !isdefined( level.owc_pm_any ) ) level.owc_pm_any = machine.mdl_perk_machine.scriptablename;
    }
    return level.owc_pm_any ?? "t10_zm_machine_juggernog";
}

function owc_perk_machine()
{
    level endon( #"game_ended" );
    for ( level.owc_pw = 0; level.owc_pw < 120 && !( isdefined( level._custom_perks ) && isdefined( level._custom_perks[ self.script_noteworthy ] ) && isdefined( level.perk_machine_func ) ); level.owc_pw++ ) wait 0.5;
    if ( !isdefined( level._custom_perks ) || !isdefined( level._custom_perks[ self.script_noteworthy ] ) || !isdefined( level.perk_machine_func ) ) return;
    self.mdl_perk_machine = spawnscriptable( owc_perk_model( self.script_noteworthy ), self.origin, self.angles );
    if ( !isdefined( self.mdl_perk_machine ) ) self.mdl_perk_machine = spawnscriptable( "t10_zm_machine_juggernog", self.origin, self.angles );
    if ( !isdefined( self.mdl_perk_machine ) ) return;
    if ( !isdefined( level.a_s_perk_machines ) ) level.a_s_perk_machines = [];
    level.a_s_perk_machines[ level.a_s_perk_machines.size ] = self;
    self.script_currency = #"essence";
    self.script_cost = level._custom_perks[ self.script_noteworthy ].cost;
    self.radius = level._custom_perks[ self.script_noteworthy ].machine_radius ?? 64;
    self.mdl_perk_machine.script_notify = self.script_noteworthy;
    self.mdl_perk_machine.s_perk_machine = self;
    self.mdl_perk_machine.interact = interaction::register_scriptable_interact( self.mdl_perk_machine, &owc_perk_noop );
    self.mdl_perk_machine.interact interaction::set_interact_hint_callback( level.perk_machine_func[ "per_player_hint" ] );
    if ( self.mdl_perk_machine getscriptablehaspart( "base" ) && self.mdl_perk_machine getscriptableparthasstate( "base", "power_activate" ) ) self.mdl_perk_machine setscriptablepartstate( "base", "power_activate" );
    if ( self.mdl_perk_machine getscriptablehaspart( "icon" ) && self.mdl_perk_machine getscriptableparthasstate( "icon", "active" ) ) self.mdl_perk_machine setscriptablepartstate( "icon", "active" );
    if ( self.mdl_perk_machine getscriptablehaspart( "use" ) && self.mdl_perk_machine getscriptableparthasstate( "use", "default" ) ) self.mdl_perk_machine setscriptablepartstate( "use", "default" );
    self.mdl_perk_machine thread [[ level.perk_machine_func[ "think" ] ]]( self.script_noteworthy, self.mdl_perk_machine.interact );
    self.mdl_perk_machine perk_machines::function_ebf0534612bd6968( self.script_noteworthy, self.mdl_perk_machine.interact );
    if ( !isdefined( level.owc_perk_list ) ) level.owc_perk_list = [];
    level.owc_perk_list[ level.owc_perk_list.size ] = self;
    if ( istrue( level.owc_perk_loop ) ) return;
    level.owc_perk_loop = 1;
    level thread owc_perk_use_loop();
}

function owc_perk_noop( player )
{
}

function owc_perk_use_loop()
{
    level endon( #"game_ended" );
    while ( true )
    {
        wait 0.1;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || isbot( player ) ) continue;
            player.owc_pk_was = istrue( player.owc_pk_held );
            player.owc_pk_held = player usebuttonpressed();
            player.owc_pk_best = undefined;
            player.owc_pk_bd = 90;
            player.owc_pk_fwd = anglestoforward( ( 0, player getplayerangles()[ 1 ], 0 ) );
            foreach ( machine in level.owc_perk_list )
            {
                if ( !isdefined( machine ) || !isdefined( machine.mdl_perk_machine ) ) continue;
                level.owc_pk_d = distance2d( player.origin, machine.origin );
                if ( level.owc_pk_d >= player.owc_pk_bd ) continue;
                level.owc_pk_dir = vectornormalize( ( machine.origin[ 0 ] - player.origin[ 0 ], machine.origin[ 1 ] - player.origin[ 1 ], 0 ) );
                if ( vectordot( level.owc_pk_dir, player.owc_pk_fwd ) < 0.3 ) continue;
                player.owc_pk_bd = level.owc_pk_d;
                player.owc_pk_best = machine;
            }
            player owc_perk_prompt();
            if ( !player.owc_pk_held || player.owc_pk_was || !isalive( player ) || istrue( player.inlaststand ) || istrue( player.owc_pk_buying ) ) continue;
            if ( isdefined( player.owc_pk_best ) ) player owc_perk_try_purchase( player.owc_pk_best );
        }
    }
}

function owc_perk_prompt()
{
    self.owc_omni = 0;
    if ( self ishost() || level.players.size < 2 || !isdefined( self.owc_pk_best ) || !isalive( self ) || istrue( self.inlaststand ) ) return;
    self.owc_pk_idx = self.owc_pk_best.owc_idx ?? 0;
    self.owc_pk_cost = self zombie_perks::function_77331fd62580dd0a();
    self.owc_pk_state = 0;
    if ( self zombie_perks::has_perk( self.owc_pk_best.script_noteworthy ) ) self.owc_pk_state = 1;
    else if ( !self currency::can_afford( currency::get_perk_machine_currency( self.owc_pk_best.script_noteworthy ), self.owc_pk_cost ) ) self.owc_pk_state = 2;
    self.owc_omni = 12 + 16 * ( self.owc_pk_idx + 16 * self.owc_pk_state + 64 * int( min( self.owc_pk_cost, 40000 ) / 10 ) );
}

function owc_perk_try_purchase( machine )
{
    level.owc_pk_ref = machine.script_noteworthy;
    if ( self zombie_perks::has_perk( level.owc_pk_ref ) || self zombie_perks::has_all_perks() ) return;
    if ( isdefined( level.gametypebundle ) && isdefined( level.gametypebundle.perklimit ) && level.gametypebundle.perklimit > 0 && ( self.num_perks ?? 0 ) >= level.gametypebundle.perklimit ) return;
    self.owc_pk_cost = self zombie_perks::function_77331fd62580dd0a();
    if ( !self currency::attempt_purchase( currency::get_perk_machine_currency( level.owc_pk_ref ), self.owc_pk_cost, 1, undefined, #"perk", level.owc_pk_ref ) ) return;
    self.owc_pk_buying = 1;
    if ( machine.mdl_perk_machine getscriptablehaspart( "use" ) && machine.mdl_perk_machine getscriptableparthasstate( "use", "purchase" ) )
    {
        machine.mdl_perk_machine setscriptablepartstate( "use", "purchase" );
        machine.mdl_perk_machine thread owc_perk_reset_use();
    }
    self.owc_pk_gesture = 0;
    if ( !self isgestureplaying() && isdefined( level._custom_perks[ level.owc_pk_ref ].perk_bottle_weapon ) )
    {
        self thread zombie_perks::play_perk_drinking_gesture( level._custom_perks[ level.owc_pk_ref ].perk_bottle_weapon );
        self.owc_pk_gesture = 1;
    }
    self zombie_perks::give_perk( level.owc_pk_ref, 1, self.owc_pk_gesture );
    self.owc_pk_buying = undefined;
}

function owc_perk_reset_use()
{
    self endon( #"death" );
    wait 2;
    if ( isdefined( self ) && self getscriptablehaspart( "use" ) && self getscriptableparthasstate( "use", "default" ) ) self setscriptablepartstate( "use", "default" );
}

function owc_hide_quest_hud()
{
    level endon( #"game_ended" );
    if ( getdvarint( @"owc_quest_hud", 0 ) != 0 || !hasomnvar( "ui_zm_quest_hide_hud" ) ) return;
    while ( true )
    {
        foreach ( player in level.players )
        {
            if ( isdefined( player ) && !isbot( player ) ) player setclientomnvar( "ui_zm_quest_hide_hud", 1 );
        }
        wait 1;
    }
}
function owc_line_on()
{
    return isdefined( level.owc_line_presets ) && isdefined( level.owc_map ) && isdefined( level.owc_line_presets[ level.owc_map ] ) && getdvarint( @"owc_line", 1 ) != 0;
}

function owc_build_line()
{
    level.owc_lp = level.owc_line_presets[ level.owc_map ];
    level.owc_lx0 = level.owc_lp[ 0 ] + getdvarint( @"owc_line_x0", 0 );
    level.owc_lx1 = level.owc_lp[ 1 ] + getdvarint( @"owc_line_x1", 0 );
    level.owc_ly = level.owc_lp[ 2 ] + getdvarint( @"owc_line_y", 0 );
    level.owc_lwx = level.owc_lp[ 3 ] + getdvarint( @"owc_window_x", 0 );
    level.owc_cam = level.owc_lp[ 4 ];
    level.owc_lhalf = getdvarint( @"owc_window_w", 184 ) / 2;
    level.owc_lz = level.owc_center[ 2 ];
    for ( level.owc_layer = 0; level.owc_layer < level.owc_layers; level.owc_layer++ )
    {
        level.owc_lzz = level.owc_lz + level.owc_wall_h * level.owc_layer + getdvarint( @"owc_wall_z", -40 );
        level.owc_col_on = level.owc_layer == 0;
        level.owc_la = ( level.owc_lx0, level.owc_ly, level.owc_lzz );
        level.owc_lb = ( level.owc_lx1, level.owc_ly, level.owc_lzz );
        level.owc_pa = ( level.owc_lwx - level.owc_lhalf, level.owc_ly, level.owc_lzz );
        level.owc_pb = ( level.owc_lwx + level.owc_lhalf, level.owc_ly, level.owc_lzz );
        if ( level.owc_layer == 0 )
        {
            owc_wall_stub( level.owc_pa, 1, distance2d( level.owc_la, level.owc_pa ), 0 );
            owc_wall_stub( level.owc_pb, 0, distance2d( level.owc_pb, level.owc_lb ), 0 );
            owc_collider_side( level.owc_pa, level.owc_pb, 0, 1 );
            if ( level.owc_map == "zm_sat_scarab" )
            {
                owc_collider_side( ( 29300, level.owc_ly, level.owc_lzz ), ( 29560, level.owc_ly, level.owc_lzz ), 0, 0 );
                foreach ( ve_nx in [ 29365, 29495 ] )
                {
                    level.owc_nav = createnavobstaclebybounds( ( ve_nx, level.owc_ly, level.owc_lz + 60 ), ( 130, 40, 140 ), ( 0, 0, 0 ) );
                    if ( isdefined( level.owc_nav ) ) level.owc_navobs[ level.owc_navobs.size ] = level.owc_nav;
                }
            }
        }
        else owc_corr_wall( level.owc_la, level.owc_lb, 0 );
    }
    level.owc_col_on = true;
    level.owc_hole_pa = ( level.owc_lwx - level.owc_lhalf, level.owc_ly, level.owc_lz );
    level.owc_hole_pb = ( level.owc_lwx + level.owc_lhalf, level.owc_ly, level.owc_lz );
}
function owc_main()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    if ( getdvarint( @"owc", 1 ) == 0 )
    {
        return;
    }
    while ( !isdefined( level.zone_spawn_locations ) || level.zone_spawn_locations.size == 0 || level.players.size == 0 )
    {
        wait 0.5;
    }
    level.owc_map = getdvar( @"g_mapname" );
    owc_presets();
    level thread owc_hide_quest_hud();
    if ( owc_line_on() )
    {

        if ( getdvar( @"owc_corr_z", "" ) == "" ) setdvar( @"owc_corr_z", "0" );
        if ( getdvar( @"owc_corr_in", "" ) == "" ) setdvar( @"owc_corr_in", "80" );

        if ( getdvar( @"owc_croof_yaw", "" ) == "" ) setdvar( @"owc_croof_yaw", "90" );
        if ( getdvar( @"owc_croof_mirror", "" ) == "" ) setdvar( @"owc_croof_mirror", "1" );
    }
    level thread owc_confine();
    if ( isdefined( level.owc_presets[ level.owc_map ] ) )
    {

        level.owc_auto = level.owc_presets[ level.owc_map ];
        level.owc_wait2 = 0;
        while ( level.owc_wait2 < 80 && ( level.players.size == 0 || !isdefined( level.players[ 0 ] ) || distance2d( level.players[ 0 ].origin, level.owc_auto ) > 1500 ) )
        {
            level.owc_wait2++;
            wait 0.5;
        }
        owc_set_room( level.owc_auto );
    }

    while ( true )
    {

        if ( istrue( level.owc_corr_ready ) ) owc_corridor_spawns( 1 );

        if ( isdefined( level.owc_box ) && getdvarint( @"owc_box_pin", 1 ) != 0 ) level.var_5542fc8f8eafa0c0 = 1;
        owc_apply();
        wait 1;
    }
}

function owc_power_wunderfizz()
{
    level endon( #"game_ended" );
    if ( getdvarint( @"owc_wf_power", 1 ) == 0 ) return;
    level.owc_wfp_count = 0;
    while ( true )
    {
        foreach ( s in level.a_s_perk_machines ?? [] )
        {
            level.owc_wfp_s = s;
            if ( !isdefined( level.owc_wfp_s ) || !( istrue( level.owc_wfp_s.is_wunderfizz ) || istrue( level.owc_wfp_s.owc_always_on ) ) || !isdefined( level.owc_wfp_s.mdl_perk_machine ) ) continue;
            level.owc_wfp_m = level.owc_wfp_s.mdl_perk_machine;
            if ( !( level.owc_wfp_m isscriptableinstance() ) || level.owc_wfp_m getscriptablepartstate( "base" ) != "power_off" ) continue;
            level.owc_wfp_key = istrue( level.owc_wfp_s.is_wunderfizz ) ? "specialty_choice" : level.owc_wfp_s.script_noteworthy;
            level.owc_wfp_m notify( level.owc_wfp_key + "_power_thread_end" );
            level.owc_wfp_m perk_machines::function_ebf0534612bd6968( level.owc_wfp_key, level.owc_wfp_m.interact );
            level notify( level.owc_wfp_key + "_power_on" );
            level.owc_wfp_count++;
        }
        wait 1;
    }
}
function owc_set_room( pos )
{
    if ( !istrue( level.owc_wfp_started ) )
    {
        level.owc_wfp_started = 1;
        level thread owc_power_wunderfizz();
    }
    level.owc_center = pos;
    foreach ( player in level.players )
    {
        if ( isdefined( player ) ) player.owc_last = undefined;
    }
    owc_pick_window( level.owc_center, 1 );
}

function owc_pick_window( pos, outside_only )
{
    level.owc_radius_now = getdvarint( @"owc_radius", 650 );
    level.owc_best = undefined;
    level.owc_best_d = 999999999;
    foreach ( loc in level.zone_spawn_locations )
    {
        if ( !isdefined( loc ) || !isdefined( loc.origin ) ) continue;
        if ( outside_only && distance2d( loc.origin, level.owc_center ) <= level.owc_radius_now ) continue;
        level.owc_d = distancesquared( loc.origin, pos );
        if ( level.owc_d < level.owc_best_d )
        {
            level.owc_best_d = level.owc_d;
            level.owc_best = loc;
        }
    }
    if ( !isdefined( level.owc_best ) )
    {
        return;
    }
    level.owc_window_pos = level.owc_best.origin;
    level.owc_locs = [];
    foreach ( loc in level.zone_spawn_locations )
    {
        if ( isdefined( loc ) && isdefined( loc.origin ) && distance( loc.origin, level.owc_window_pos ) <= 128 )
        {
            level.owc_locs[ level.owc_locs.size ] = loc;
        }
    }
    owc_apply();
    owc_build_walls();

    wait 0.1;
}
function owc_apply()
{
    if ( !isdefined( level.owc_locs ) || level.owc_locs.size == 0 || !isdefined( level.spawner_zone_map ) ) return;
    level.owc_keys = getarraykeys( level.spawner_zone_map );
    foreach ( key in level.owc_keys )
    {
        level.spawner_zone_map[ key ] = level.owc_locs;
    }
}

function owc_wall_models()
{
    if ( getdvar( @"owc_wall_model", "" ) != "" ) return [ getdvar( @"owc_wall_model", "" ) ];

    return [ "sat_scarab_zm_temple_barrier_group_02", "sat_scarab_zm_temple_barrier_group_01",
        "sat_scarab_zm_temple_barrier_group_03", "sat_scarab_zm_temple_barrier_group_04",
        "me_structural_wall_stone_a_07_simple", "me_structural_wall_stone_a_08_simple",
        "me_structural_wall_stone_a_09_simple", "sat_zm_damaged_temple_wall_base", "sat_zm_huge_damage_wall_03" ];
}

function owc_blocks( e )
{
    foreach ( h in [ 16, 40 ] )
    {
        foreach ( dir in [ ( 1, 0, 0 ), ( 0, 1, 0 ) ] )
        {
            level.owc_tc = e.origin + ( 0, 0, h );
            level.owc_tr = trace::ray_trace( level.owc_tc - dir * 120, level.owc_tc + dir * 120, [], undefined, 0, 0, 1 );
            if ( isdefined( level.owc_tr ) && isdefined( level.owc_tr[ "entity" ] ) && level.owc_tr[ "entity" ] == e ) return true;
        }
    }
    return false;
}

function owc_pick_model()
{
    level.owc_mdlh = undefined;
    level.owc_tried = "";

    if ( getdvar( @"owc_wall_model", "" ) != "" )
    {
        level.owc_test = spawn( "script_model", level.owc_center + ( 0, 0, 8 ) );
        level.owc_test setmodel( getdvar( @"owc_wall_model", "" ) );
        wait 0.05;
        level.owc_th = level.owc_test getboundshalfsize();
        level.owc_toff = level.owc_test getboundsmidpoint() - level.owc_test.origin;
        level.owc_test delete();
        level.owc_mdlh = isdefined( level.owc_th ) && level.owc_th[ 2 ] > 1 ? level.owc_th : ( 125, 20, 96 );
        level.owc_mdloff = isdefined( level.owc_toff ) ? level.owc_toff : ( 0, 0, 0 );
        level.owc_tried = "pinned";
        return getdvar( @"owc_wall_model", "" );
    }
    foreach ( name in owc_wall_models() )
    {
        level.owc_test = spawn( "script_model", level.owc_center + ( 0, 0, 8 ) );
        if ( !isdefined( level.owc_test ) ) continue;
        level.owc_test setmodel( name );
        level.owc_test solid();

        wait 0.05;
        level.owc_ok = owc_blocks( level.owc_test );
        level.owc_th = level.owc_test getboundshalfsize();
        level.owc_toff = level.owc_test getboundsmidpoint() - level.owc_test.origin;
        level.owc_test delete();
        level.owc_tried = level.owc_tried + ( level.owc_ok ? "+" : "-" );
        if ( level.owc_ok )
        {

            level.owc_mdlh = isdefined( level.owc_th ) && level.owc_th[ 2 ] > 1 ? level.owc_th : ( 125, 20, 96 );
            level.owc_mdloff = isdefined( level.owc_toff ) ? level.owc_toff : ( 0, 0, 0 );
            return name;
        }
    }
    return owc_wall_models()[ 0 ];
}

function owc_build_walls()
{
    foreach ( wall in level.owc_walls )
    {
        if ( isdefined( wall ) ) wall delete();
    }
    foreach ( nav in level.owc_navobs ?? [] ) destroynavobstacle( nav );
    level.owc_navobs = [];

    wait 0.1;
    level.owc_walls = [];
    level.owc_model = owc_pick_model();
    level.owc_models = [ level.owc_model ];
    level.owc_wr = level.owc_radius_now;

    level.owc_step = getdvarint( @"owc_wall_step", 0 );
    if ( level.owc_step == 0 && isdefined( level.owc_mdlh ) ) level.owc_step = int( 2 * max( level.owc_mdlh[ 0 ], level.owc_mdlh[ 1 ] ) );
    if ( level.owc_step < 16 ) level.owc_step = 250;
    level.owc_clips = 0;
    level.owc_col_first = undefined;

    level.owc_spawnfail = 0;
    level.owc_colpos = undefined;
    level.owc_vis = [];
    owc_clip_pick();
    level.owc_cliph = undefined;

    level.owc_sides = getdvarint( @"owc_sides", 8 );
    if ( level.owc_sides < 3 ) level.owc_sides = 3;
    level.owc_n = 0;
    level.owc_gap_dir = vectortoangles( level.owc_window_pos - level.owc_center )[ 1 ];
    level.owc_gap_side = int( ( level.owc_gap_dir + 360 + 180 / level.owc_sides ) / ( 360 / level.owc_sides ) ) % level.owc_sides;
    level.owc_gap_pos = level.owc_center;

    level.owc_layers = getdvarint( @"owc_wall_layers", 2 );
    if ( level.owc_layers < 1 ) level.owc_layers = 1;
    level.owc_wall_h = getdvarint( @"owc_wall_h", 150 );

    level.owc_line = owc_line_on();
    if ( level.owc_line ) owc_build_line();
    for ( level.owc_layer = 0; !level.owc_line && level.owc_layer < level.owc_layers; level.owc_layer++ )
    {

    level.owc_zoff = ( 0, 0, level.owc_wall_h * level.owc_layer + getdvarint( @"owc_wall_z", -40 ) );

    level.owc_col_on = level.owc_layer == 0;
    for ( level.owc_side = 0; level.owc_side < level.owc_sides; level.owc_side++ )
    {

        level.owc_a0 = 360 * level.owc_side / level.owc_sides - 180 / level.owc_sides;
        level.owc_a1 = level.owc_a0 + 360 / level.owc_sides;
        level.owc_p0 = level.owc_center + level.owc_zoff + ( cos( level.owc_a0 ) * level.owc_wr, sin( level.owc_a0 ) * level.owc_wr, 0 );
        level.owc_p1 = level.owc_center + level.owc_zoff + ( cos( level.owc_a1 ) * level.owc_wr, sin( level.owc_a1 ) * level.owc_wr, 0 );
        level.owc_hole = level.owc_side == level.owc_gap_side && level.owc_layer == 0;
        level.owc_seglen = distance2d( level.owc_p0, level.owc_p1 );
        level.owc_segyaw = vectortoangles( level.owc_p1 - level.owc_p0 )[ 1 ];

        level.owc_segdir = anglestoforward( ( 0, level.owc_segyaw, 0 ) );
        level.owc_segext = level.owc_seglen * getdvarint( @"owc_wall_extend", 20 ) / 200;
        level.owc_p0 = level.owc_p0 - level.owc_segdir * level.owc_segext;
        level.owc_p1 = level.owc_p1 + level.owc_segdir * level.owc_segext;
        level.owc_seglen = distance2d( level.owc_p0, level.owc_p1 );
        level.owc_k2 = int( level.owc_seglen / level.owc_step ) + 1;
        for ( level.owc_i = 0; level.owc_i < level.owc_k2; level.owc_i++ )
        {
            level.owc_f2 = ( level.owc_i + 0.5 ) / level.owc_k2;
            level.owc_pos = level.owc_p0 + ( level.owc_p1 - level.owc_p0 ) * level.owc_f2;

            if ( level.owc_hole )
            {
                if ( level.owc_i == 0 ) level.owc_gap_pos = level.owc_pos;
                continue;
            }

            level.owc_wall = spawn( "script_model", level.owc_pos );
            if ( !isdefined( level.owc_wall ) ) continue;
            level.owc_wall setmodel( getdvar( @"owc_wall_look", "sat_zm_huge_damage_wall_03" ) );
            level.owc_wall.angles = ( 0, level.owc_segyaw + 90 + getdvarint( @"owc_wall_yaw", 0 ), 0 );

            level.owc_wall notsolid();
            level.owc_walls[ level.owc_walls.size ] = level.owc_wall;
            level.owc_n++;
        }

        if ( level.owc_hole )
        {

            level.owc_edge = ( 1 - getdvarint( @"owc_window_frac", 40 ) / 100 ) / 2;
            level.owc_pa = level.owc_p0 + ( level.owc_p1 - level.owc_p0 ) * level.owc_edge;
            level.owc_pb = level.owc_p0 + ( level.owc_p1 - level.owc_p0 ) * ( 1 - level.owc_edge );

            level.owc_hole_pa = ( level.owc_pa[ 0 ], level.owc_pa[ 1 ], level.owc_center[ 2 ] );
            level.owc_hole_pb = ( level.owc_pb[ 0 ], level.owc_pb[ 1 ], level.owc_center[ 2 ] );

            owc_wall_stub( level.owc_pa, 1, distance2d( level.owc_p0, level.owc_pa ), level.owc_segyaw );
            owc_wall_stub( level.owc_pb, 0, distance2d( level.owc_pb, level.owc_p1 ), level.owc_segyaw );
            owc_collider_side( level.owc_pa, level.owc_pb, level.owc_segyaw, 1 );
        }
        else owc_collider_side( level.owc_p0, level.owc_p1, level.owc_segyaw, 0 );
    }
    }
    owc_build_corridor();

    if ( getdvarint( @"owc_roof", 0 ) != 0 ) owc_build_roof();

    level.owc_wf_side = ( level.owc_gap_side + int( level.owc_sides / 2 ) ) % level.owc_sides;
    level.owc_wf_am = 360 * level.owc_wf_side / level.owc_sides;
    level.owc_wf_ap = level.owc_wr * cos( 180 / level.owc_sides ) - getdvarint( @"owc_wf_inset", 35 );
    level.owc_wf_pos = level.owc_center + ( cos( level.owc_wf_am ) * level.owc_wf_ap, sin( level.owc_wf_am ) * level.owc_wf_ap, 0 );
    level.owc_wf_yaw = level.owc_wf_am + 180;

    if ( level.owc_line ) level thread owc_spawn_line_extras();

    if ( !istrue( level.owc_wf_started ) && getdvarint( @"owc_machines", 0 ) != 0 )
    {
        level.owc_wf_started = 1;

        level thread owc_spawn_machines();
    }
}
function owc_machine_spot( side )
{
    level.owc_ma = 360 * side / level.owc_sides;
    level.owc_md = level.owc_wr * cos( 180 / level.owc_sides ) - getdvarint( @"owc_machine_inset", 80 );
    level.owc_mp = level.owc_center + ( cos( level.owc_ma ) * level.owc_md, sin( level.owc_ma ) * level.owc_md, 0 );
    level.owc_my = level.owc_ma + 180;
}
function standard_pap_bundle()
{
    if ( isdefined( level.gametypebundle ) && isdefined( level.gametypebundle.packapunchbundle ) )
    {
        level.var_9afe2a15c55fcc5 = level.gametypebundle.packapunchbundle;
        return;
    }
    if ( isdefined( level.gamemodebundle ) && isdefined( level.gamemodebundle.packapunchbundle ) )
        level.var_9afe2a15c55fcc5 = level.gamemodebundle.packapunchbundle;
}
function owc_spawn_machines()
{
    if ( isdefined( level.owc_machines_done ) ) return;
    level.owc_machines_done = 1;
    level.owc_cleanup_wb = [];
    level.owc_cleanup_items = [];
    level.owc_wf_side = ( level.owc_gap_side + int( level.owc_sides / 2 ) ) % level.owc_sides;
    owc_machine_spot( level.owc_wf_side );

    level.owc_md = level.owc_wr * cos( 180 / level.owc_sides ) - getdvarint( @"owc_wf_inset", 35 );
    level.owc_mp = level.owc_center + ( cos( level.owc_ma ) * level.owc_md, sin( level.owc_ma ) * level.owc_md, 0 );
    level.owc_wf = spawnstruct();

    level.owc_wf.origin = level.owc_mp + ( getdvarint( @"owc_wf_x", 0 ), getdvarint( @"owc_wf_y", 0 ), getdvarint( @"owc_wf_z", 0 ) );
    level.owc_wf.angles = ( 0, level.owc_my, 0 );

    if ( !isdefined( level.var_1d3d915cc555bf38 ) ) level.var_1d3d915cc555bf38 = [];
    level.var_1d3d915cc555bf38[ "specialty_choice" ] = 1;
    level.owc_paid = spawnstruct();
    level.owc_paid.script_currency = #"essence";
    level.var_865fa84b8f7cc220 = 1;
    level.owc_wf thread perk_machines::function_e3d3bfcc06c89350( level.owc_paid );

    level.owc_pap_side = ( level.owc_gap_side + 1 ) % level.owc_sides;
    if ( level.owc_pap_side == level.owc_wf_side ) level.owc_pap_side = ( level.owc_pap_side + 1 ) % level.owc_sides;
    owc_machine_spot( level.owc_pap_side );
    level.owc_pap = spawnstruct();
    level.owc_pap.origin = level.owc_mp + ( getdvarint( @"owc_pap_x", 0 ), getdvarint( @"owc_pap_y", 0 ), getdvarint( @"owc_pap_z", 0 ) );
    level.owc_pap.angles = ( 0, level.owc_my, 0 );
    level.owc_pap.script_start = 1;
    if ( level.owc_map == "zm_sat_scarab" ) standard_pap_bundle();
    level.owc_pap pack_a_punch::init_pap_machine( undefined );

    level.owc_box_side = ( level.owc_gap_side + 2 ) % level.owc_sides;
    if ( level.owc_box_side == level.owc_wf_side || level.owc_box_side == level.owc_pap_side ) level.owc_box_side = ( level.owc_box_side + 1 ) % level.owc_sides;
    owc_machine_spot( level.owc_box_side );
    owc_spawn_box( level.owc_mp, level.owc_ma + 90 );

    if ( level.owc_map == "zm_sat_scarab" )
    {
        level.owc_table = spawnstruct();

        level.owc_tdir = vectornormalize( ( 29752 - level.owc_center[ 0 ], -27365 - level.owc_center[ 1 ], 0 ) );
        level.owc_tdist = level.owc_wr * cos( 180 / level.owc_sides ) - getdvarint( @"owc_table_inset", 45 );
        level.owc_table.origin = ( level.owc_center[ 0 ], level.owc_center[ 1 ], 2201 ) + level.owc_tdir * level.owc_tdist + ( getdvarint( @"owc_table_x", 0 ), getdvarint( @"owc_table_y", 0 ), getdvarint( @"owc_table_z", 0 ) );
        level.owc_table.angles = ( 0, vectortoangles( level.owc_center - level.owc_table.origin )[ 1 ] + getdvarint( @"owc_table_yaw", 0 ), 0 );
        level.owc_table crafting_table::spawn_crafting_table();

        level.owc_tside = ( level.owc_tdir[ 1 ] * -1, level.owc_tdir[ 0 ], 0 );
        level.owc_arsenal = spawnstruct();
        level.owc_arsenal.origin = level.owc_table.origin + level.owc_tside * getdvarint( @"owc_arsenal_gap", 110 ) + ( getdvarint( @"owc_arsenal_x", 0 ), getdvarint( @"owc_arsenal_y", 0 ), getdvarint( @"owc_arsenal_z", 0 ) );
        level.owc_arsenal.angles = ( 0, vectortoangles( level.owc_center - level.owc_arsenal.origin )[ 1 ] + getdvarint( @"owc_arsenal_yaw", 0 ), 0 );
        level.owc_arsenal.script_start = 1;
        level.owc_arsenal thread arsenal::init_arsenal_machine( undefined );

        level.owc_gum = spawnstruct();
        level.owc_gum.origin = level.owc_table.origin - level.owc_tside * getdvarint( @"owc_gum_gap", 110 ) + ( getdvarint( @"owc_gum_x", 0 ), getdvarint( @"owc_gum_y", 0 ), getdvarint( @"owc_gum_z", 0 ) );
        level.owc_gum.angles = ( 0, vectortoangles( level.owc_center - level.owc_gum.origin )[ 1 ] + getdvarint( @"owc_gum_yaw", 0 ), 0 );
        level.owc_gum bgb_machine::function_9a3e81eb8357ad32( undefined );
    }
    owc_spawn_wb_copies();
    level.owc_armor_side = ( level.owc_gap_side + 3 ) % level.owc_sides;
    if ( level.owc_armor_side == level.owc_wf_side || level.owc_armor_side == level.owc_pap_side || level.owc_armor_side == level.owc_box_side )
        level.owc_armor_side = ( level.owc_armor_side + 1 ) % level.owc_sides;
    owc_machine_spot( level.owc_armor_side );
    level.owc_md = level.owc_wr * cos( 180 / level.owc_sides ) - getdvarint( @"owc_wallbuy_inset", 8 );
    level.owc_mp = level.owc_center + ( cos( level.owc_ma ) * level.owc_md, sin( level.owc_ma ) * level.owc_md, 0 );
    owc_spawn_armor( level.owc_mp, level.owc_my + 90 );
}

function owc_spawn_box( pos, yaw )
{
    if ( !isdefined( level.var_1bbb5557537e2c0c ) || level.var_1bbb5557537e2c0c.size == 0 )
    {
        return;
    }
    level.owc_box_template = level.var_1bbb5557537e2c0c[ 0 ];
    level.owc_box = spawnstruct();
    level.owc_box.origin = pos + ( getdvarint( @"owc_box_x", 0 ), getdvarint( @"owc_box_y", 0 ), getdvarint( @"owc_box_z", 0 ) );
    level.owc_box.angles = ( 0, yaw + getdvarint( @"owc_box_yaw", 0 ), 0 );
    level.owc_box.targetname = "one_window_box";
    level.owc_box.var_16c78d02bcf00cbc = level.owc_box_template.var_16c78d02bcf00cbc;
    level.owc_box.script_parameters = level.owc_box_template.script_parameters;
    level.owc_box magicbox::function_ab59e6993557d5b6();
    level.owc_box thread magicbox::show_magicbox( 1 );
    level.owc_box.var_f14b2b4820b635e7 = 1;
    level.var_5542fc8f8eafa0c0 = 1;
}

function owc_spawn_armor( pos, yaw )
{
    level.owc_armor_pos = pos;
    level.owc_armor_yaw = yaw;
    level.owc_armor_names = [];
    if ( isdefined( level.var_49911708ccd031bf ) )
    {
        foreach ( name, variant in level.var_49911708ccd031bf )
        {
            if ( isstring( name ) && isdefined( variant.armorlevel ) )
                level.owc_armor_names[ level.owc_armor_names.size ] = name;
        }
    }
    if ( level.owc_armor_names.size == 0 )
    {
        return;
    }
    if ( wallbuy::function_3401a0a7b55ffbdb() ) level.owc_armor_names = [ level.owc_armor_names[ 0 ] ];
    if ( !utility::issharedfuncdefined( hashcat( #"hash_98a94353ec1044cc", "armor" ), #"hash_aabdea2170a670c7" ) )
    {
        wallbuy_armor::function_c3daf070dd67a8ad();
        waitframe();
    }
    level.owc_armor_flag = level.gametypebundle.var_c1e5bbace58c9528;
    level.gametypebundle.var_c1e5bbace58c9528 = 0;
    level.owc_armor_made = 0;
    foreach ( name in level.owc_armor_names )
    {
        level.owc_w = spawnstruct();
        level.owc_w.origin = level.owc_armor_pos + ( getdvarint( @"owc_armor_x", 0 ), getdvarint( @"owc_armor_y", 0 ), 48 + getdvarint( @"owc_armor_z", 0 ) );
        level.owc_w.angles = ( 0, level.owc_armor_yaw, 0 );
        level.owc_w.script_noteworthy = name;
        wallbuy::function_d925a3a846d30612( level.owc_w, undefined, name );
        if ( isdefined( level.owc_w.wallbuy_scriptable ) )
        {
            level.owc_armor_made++;
            level.owc_cleanup_wb[ level.owc_cleanup_wb.size ] = level.owc_w.wallbuy_scriptable;
        }
    }
    level.gametypebundle.var_c1e5bbace58c9528 = level.owc_armor_flag;
}
function owc_spawn_wb_copies()
{
    if ( level.owc_map != "zm_sat_scarab" ) return;
    level thread owc_copies_when_ready();
}

function owc_copies_when_ready()
{
    level endon( #"game_ended" );
    for ( level.owc_rw = 0; level.owc_rw < 240 && !( isdefined( level.var_6781718da4f78d1c ) && level.var_6781718da4f78d1c.state == 1 ); level.owc_rw++ ) wait 0.5;
    if ( !isdefined( level.s_rampage ) && isdefined( utility::getstruct( "round_accelerant", "targetname" ) ) )
    {
        setdvar( @"enable_rampage_inducer", 1 );
        zm_round_accelerant::init_round_accelerant();
    }
    for ( level.owc_rw = 0; level.owc_rw < 240 && !( isdefined( level.s_rampage ) && isdefined( level.s_rampage.interact ) ); level.owc_rw++ ) wait 0.5;
    level.owc_rampage_source = undefined;
    if ( isdefined( level.s_rampage ) && isdefined( level.s_rampage.interact ) && isdefined( level.s_rampage.interact.interact_use_callbacks ) && level.s_rampage.interact.interact_use_callbacks.size > 0 )
    {
        level.owc_rampage_source = level.s_rampage.interact;
    }
    if ( isdefined( level.owc_rampage_source ) )
    {
        level.owc_rampage = spawnstruct();
        level.owc_rampage.zmo_copy = 1;
        level.owc_rampage.origin = ( 29733 + getdvarint( @"owc_rampage_x", 0 ), -29558 + getdvarint( @"owc_rampage_y", 0 ), 2121 + getdvarint( @"owc_rampage_z", 0 ) );
        level.owc_rampage.angles = ( 0, 4 + getdvarint( @"owc_rampage_yaw", 0 ), 0 );
        level.owc_rampage.mdl = utility::spawn_model( "t10_zm_essence_container_orange", level.owc_rampage.origin, level.owc_rampage.angles );
        if ( isdefined( level.owc_rampage.mdl ) )
        {
            level.owc_rampage.interact = interaction::register_interact( level.owc_rampage.origin + ( 0, 0, 30 ), 64, level.owc_rampage_source.interact_use_callbacks[ 0 ], undefined, undefined, undefined, undefined, "HINT_BUTTON" );
            if ( isdefined( level.owc_rampage.interact ) )
            {
                level.owc_rampage.interact.b_activate = 0;
                level.owc_rampage.interact.b_cool_down = 1;
                level.owc_rampage.interact.b_can_use = 1;
                level.owc_rampage.interact setusefov( 130 );
                if ( isdefined( level.owc_rampage_source.interact_hint_callback ) ) level.owc_rampage.interact interaction::set_interact_hint_callback( level.owc_rampage_source.interact_hint_callback );
                level.owc_rampage.mdl.interact = level.owc_rampage.interact;
                if ( !isdefined( level.zrp_copies ) ) level.zrp_copies = [];
                level.zrp_copies[ level.zrp_copies.size ] = level.owc_rampage;
            }
            else
            {
                level.owc_rampage.mdl delete();
            }
        }
    }

    level.owc_ammo_source = undefined;
    if ( isdefined( level._ammo_cache_info ) && isdefined( level._ammo_cache_info.a_s_ammo_cache_locations ) )
    {
        foreach ( owc_ammo_candidate in level._ammo_cache_info.a_s_ammo_cache_locations )
        {
            level.owc_ammo_candidate = owc_ammo_candidate;
            if ( isdefined( level.owc_ammo_candidate ) && ( isdefined( level.owc_ammo_candidate.ammocache_trigger ) || isdefined( level.owc_ammo_candidate.mdl_ammo_cache ) ) )
            {
                level.owc_ammo_source = level.owc_ammo_candidate;
                break;
            }
        }
    }
    if ( isdefined( level.owc_ammo_source ) )
    {
        level.owc_ammo = spawnstruct();
        level.owc_ammo.origin = ( 29689 + getdvarint( @"owc_ammo_x", 0 ), -27109 + getdvarint( @"owc_ammo_y", 0 ), 2201 + getdvarint( @"owc_ammo_z", 0 ) );
        level.owc_ammo.angles = ( 0, vectortoangles( level.owc_center - level.owc_ammo.origin )[ 1 ], 0 );
        level.owc_ammo.zmo_copy = 1;
        level thread ammo_cache::spawn_ammo_cache_at_struct( level.owc_ammo );
    }
}

function owc_wall_stub( edge, back, len, segyaw )
{
    level.owc_sdir = anglestoforward( ( 0, segyaw, 0 ) );
    if ( back ) level.owc_sdir = level.owc_sdir * -1;
    level.owc_sk = int( len / level.owc_step ) + 1;
    for ( level.owc_sj = 0; level.owc_sj < level.owc_sk; level.owc_sj++ )
    {
        level.owc_spos = edge + level.owc_sdir * ( level.owc_step * ( level.owc_sj + 0.5 ) );

        level.owc_sw = spawn( "script_model", level.owc_spos + anglestoforward( ( 0, segyaw, 0 ) ) * getdvarint( @"owc_wall_shift", -80 ) );
        if ( !isdefined( level.owc_sw ) ) continue;
        level.owc_sw setmodel( getdvar( @"owc_wall_look", "sat_zm_huge_damage_wall_03" ) );
        level.owc_sw.angles = ( 0, segyaw + 90 + getdvarint( @"owc_wall_yaw", 0 ), 0 );
        level.owc_sw notsolid();
        level.owc_walls[ level.owc_walls.size ] = level.owc_sw;
        level.owc_n++;
    }
    level.owc_send = edge + level.owc_sdir * ( level.owc_step * level.owc_sk );

    if ( back ) owc_collider_side( level.owc_send, edge, segyaw, 0 );
    else owc_collider_side( edge, level.owc_send, segyaw, 0 );
}

function owc_build_corridor()
{
    if ( getdvarint( @"owc_corridor", 1 ) == 0 || !isdefined( level.owc_hole_pa ) ) return;

    if ( !istrue( level.owc_line ) ) level.owc_cam = 360 * level.owc_gap_side / level.owc_sides;
    level.owc_cn = anglestoforward( ( 0, level.owc_cam, 0 ) );
    level.owc_clen = level.owc_step * getdvarint( @"owc_corridor_len", 4 );
    level.owc_cap_yaw = vectortoangles( level.owc_hole_pb - level.owc_hole_pa )[ 1 ];

    level.owc_cshift = level.owc_cn * ( 0 - getdvarint( @"owc_corr_in", 75 ) ) + ( 0, 0, getdvarint( @"owc_corr_z", -125 ) );
    for ( level.owc_cl = 0; level.owc_cl < level.owc_layers; level.owc_cl++ )
    {
        level.owc_cz = ( 0, 0, level.owc_wall_h * level.owc_cl + getdvarint( @"owc_wall_z", -40 ) );
        level.owc_col_on = level.owc_cl == 0;

        level.owc_col_skip = level.owc_cl > 0 || getdvarint( @"owc_corridor_col", 0 ) == 0;
        level.owc_ca = level.owc_hole_pa + level.owc_cz + level.owc_cshift;
        level.owc_cb = level.owc_hole_pb + level.owc_cz + level.owc_cshift;
        owc_corr_wall( level.owc_ca, level.owc_ca + level.owc_cn * level.owc_clen, level.owc_cam );
        owc_corr_wall( level.owc_cb, level.owc_cb + level.owc_cn * level.owc_clen, level.owc_cam );

        level.owc_capdir = anglestoforward( ( 0, level.owc_cap_yaw, 0 ) ) * getdvarint( @"owc_cap_extra", 80 );

        level.owc_capshift = anglestoforward( ( 0, level.owc_cap_yaw, 0 ) ) * getdvarint( @"owc_cap_shift", -70 );
        owc_corr_wall( level.owc_ca + level.owc_cn * level.owc_clen - level.owc_capdir + level.owc_capshift, level.owc_cb + level.owc_cn * level.owc_clen + level.owc_capdir + level.owc_capshift, level.owc_cap_yaw );
    }
    level.owc_col_on = true;
    level.owc_col_skip = false;
    if ( getdvarint( @"owc_corridor_roof", 1 ) != 0 ) owc_corridor_roof();

    level.owc_corr_id = gettime();
    level.owc_corr_ready = 1;
    owc_corridor_spawns( 0 );
    if ( !istrue( level.owc_drop_started ) && getdvarint( @"owc_drop_move", 1 ) != 0 )
    {
        level.owc_drop_started = 1;
        level thread owc_drop_watch();
    }
    if ( !istrue( level.owc_stray_started ) && getdvarint( @"owc_stray", 1 ) != 0 )
    {
        level.owc_stray_started = 1;
        level thread owc_stray_watch();
    }
}

function owc_corridor_roof()
{
    level.owc_crz = level.owc_center[ 2 ] + level.owc_wall_h * level.owc_layers + getdvarint( @"owc_wall_z", -40 ) + getdvarint( @"owc_roof_z", 0 ) + level.owc_cshift[ 2 ];
    level.owc_crw = distance2d( level.owc_hole_pa, level.owc_hole_pb ) / 2 + getdvarint( @"owc_cap_extra", 80 );
    level.owc_crs = anglestoforward( ( 0, level.owc_cam + 90, 0 ) );
    level.owc_crb = ( level.owc_hole_pa + level.owc_hole_pb ) / 2 + level.owc_cshift;

    level.owc_crx = getdvarint( @"owc_croof_along", 180 );
    level.owc_cry = getdvarint( @"owc_croof_across", 240 );
    if ( level.owc_crx < 32 ) level.owc_crx = 32;
    if ( level.owc_cry < 32 ) level.owc_cry = 32;

    level.owc_cra0 = getdvarint( @"owc_corr_in", 75 ) + level.owc_crx / 2;
    level.owc_crn = int( ( level.owc_crw * 2 ) / level.owc_cry ) + 1;
    if ( getdvarint( @"owc_croof_mirror", 0 ) != 0 ) level.owc_crn = 2;
    for ( level.owc_cra = level.owc_cra0; level.owc_cra - level.owc_crx / 2 < level.owc_clen; level.owc_cra += level.owc_crx )
    {
        for ( level.owc_cri = 0; level.owc_cri < level.owc_crn; level.owc_cri++ )
        {

            level.owc_crc = ( level.owc_crn == 1 ) ? 0 : ( 0 - level.owc_crw + level.owc_cry / 2 ) + ( level.owc_crw * 2 - level.owc_cry ) * level.owc_cri / ( level.owc_crn - 1 );

            level.owc_crflip = 0;
            if ( getdvarint( @"owc_croof_mirror", 0 ) != 0 )
            {
                level.owc_crflip = 180 * ( level.owc_cri % 2 );
                level.owc_crc = ( level.owc_cri % 2 == 0 ? -1 : 1 ) * getdvarint( @"owc_croof_off", 0 );
            }
            level.owc_crp = level.owc_crb + level.owc_cn * level.owc_cra + level.owc_crs * level.owc_crc;
            level.owc_crt = spawn( "script_model", ( level.owc_crp[ 0 ], level.owc_crp[ 1 ], level.owc_crz ) );
            if ( !isdefined( level.owc_crt ) ) { level.owc_spawnfail++; continue; }
            level.owc_crt setmodel( getdvar( @"owc_wall_look", "sat_zm_huge_damage_wall_03" ) );
            level.owc_crt.angles = ( getdvarint( @"owc_roof_pitch", 90 ), level.owc_cam + getdvarint( @"owc_croof_yaw", 0 ) + level.owc_crflip, 0 );
            level.owc_crt notsolid();
            level.owc_walls[ level.owc_walls.size ] = level.owc_crt;
        }
    }
}

function owc_corr_wall( p0, p1, segyaw )
{
    level.owc_wlen = distance2d( p0, p1 );
    level.owc_wk = int( level.owc_wlen / level.owc_step + 0.5 );
    if ( level.owc_wk < 1 ) level.owc_wk = 1;
    level.owc_wdir = anglestoforward( ( 0, segyaw, 0 ) );
    for ( level.owc_wj = 0; level.owc_wj < level.owc_wk; level.owc_wj++ )
    {
        level.owc_wpos = p0 + level.owc_wdir * ( level.owc_wlen * ( level.owc_wj + 0.5 ) / level.owc_wk );
        level.owc_ww = spawn( "script_model", level.owc_wpos );
        if ( !isdefined( level.owc_ww ) ) continue;
        level.owc_ww setmodel( getdvar( @"owc_wall_look", "sat_zm_huge_damage_wall_03" ) );
        level.owc_ww.angles = ( 0, segyaw + 90 + getdvarint( @"owc_wall_yaw", 0 ), 0 );
        level.owc_ww notsolid();
        level.owc_walls[ level.owc_walls.size ] = level.owc_ww;
        level.owc_n++;
    }
    owc_collider_side( p0, p1, segyaw, 0 );
}

function owc_drop_watch()
{
    level endon( #"game_ended" );
    foreach ( e in getentarray( "script_model", "classname" ) )
    {
        if ( isdefined( e ) ) e.owc_seen = 1;
    }
    level.owc_dmoved = 0;
    while ( true )
    {
        wait 0.5;
        if ( !isdefined( level.owc_hole_pa ) || !isdefined( level.owc_cn ) ) continue;
        foreach ( w in level.owc_walls )
        {
            if ( isdefined( w ) ) w.owc_seen = 1;
        }
        level.owc_dmid = ( level.owc_hole_pa + level.owc_hole_pb ) / 2;
        level.owc_dside = anglestoforward( ( 0, level.owc_cam + 90, 0 ) );
        level.owc_dhalf = distance2d( level.owc_hole_pa, level.owc_hole_pb ) / 2 + getdvarint( @"owc_cap_extra", 80 ) + 40;
        level.owc_dexit = level.owc_dmid - level.owc_cn * getdvarint( @"owc_drop_in", 70 );
        foreach ( e in getentarray( "script_model", "classname" ) )
        {
            if ( !isdefined( e ) || isdefined( e.owc_seen ) ) continue;
            e.owc_seen = 1;

            level.owc_dv = e.origin - level.owc_dmid;
            level.owc_dt = level.owc_dv[ 0 ] * level.owc_cn[ 0 ] + level.owc_dv[ 1 ] * level.owc_cn[ 1 ];
            level.owc_dl = level.owc_dv[ 0 ] * level.owc_dside[ 0 ] + level.owc_dv[ 1 ] * level.owc_dside[ 1 ];
            if ( level.owc_dt < 0 || level.owc_dt > level.owc_clen + 60 || abs( level.owc_dl ) > level.owc_dhalf ) continue;

            e.origin = ( level.owc_dexit[ 0 ], level.owc_dexit[ 1 ], level.owc_center[ 2 ] + 8 ) + level.owc_dside * ( ( level.owc_dmoved % 5 - 2 ) * 25 );
            level.owc_dmoved++;
        }
    }
}

function owc_stray_watch()
{
    level endon( #"game_ended" );
    level.owc_strays = 0;
    while ( true )
    {
        wait 0.25;
        if ( !isdefined( level.owc_cfar ) || !isdefined( level.owc_center ) ) continue;
        if ( !isdefined( level.owc_cfar_nav ) ) level.owc_cfar_nav = getclosestpointonnavmesh( level.owc_cfar );
        level.owc_skeep = level.owc_wr + level.owc_clen + getdvarint( @"owc_stray_margin", 300 );
        foreach ( ai in getaiarray() )
        {
            if ( !isdefined( ai ) || isdefined( ai.owc_checked ) ) continue;
            ai.owc_checked = 1;
            if ( !isalive( ai ) || distance2d( ai.origin, level.owc_center ) <= level.owc_skeep ) continue;
            ai setorigin( isdefined( level.owc_cfar_nav ) ? level.owc_cfar_nav : level.owc_cfar );
            level.owc_strays++;
        }
    }
}

function owc_corridor_spawns( quiet )
{

    if ( !isdefined( level.zone_spawn_locations ) || level.zone_spawn_locations.size == 0 ) return;
    level.owc_locs = level.zone_spawn_locations;
    level.owc_cmid = ( level.owc_hole_pa + level.owc_hole_pb ) / 2 + level.owc_cshift;

    level.owc_cfar = level.owc_cmid + level.owc_cn * ( level.owc_clen * getdvarint( @"owc_spawn_depth", 60 ) / 100 );
    level.owc_cspread = getdvarint( @"owc_spawn_spread", 25 );
    level.owc_csnapmax = getdvarint( @"owc_spawn_snap", 48 );
    level.owc_cside = anglestoforward( ( 0, level.owc_cam + 90, 0 ) );
    level.owc_csnap = 0;
    level.owc_cmoved = 0;
    for ( level.owc_cj2 = 0; level.owc_cj2 < level.owc_locs.size; level.owc_cj2++ )
    {

        if ( !isdefined( level.owc_locs[ level.owc_cj2 ] ) ) continue;
        if ( isdefined( level.owc_locs[ level.owc_cj2 ].owc_corr ) && level.owc_locs[ level.owc_cj2 ].owc_corr == level.owc_corr_id ) continue;
        level.owc_locs[ level.owc_cj2 ].owc_corr = level.owc_corr_id;
        level.owc_cmoved++;
        level.owc_cpt = level.owc_cfar + level.owc_cside * ( ( level.owc_cj2 % 3 - 1 ) * level.owc_cspread ) + level.owc_cn * ( ( int( level.owc_cj2 / 3 ) % 2 ) * -60 );
        level.owc_cnav = getclosestpointonnavmesh( level.owc_cpt );
        if ( isdefined( level.owc_cnav ) && distance( level.owc_cnav, level.owc_cpt ) < level.owc_csnapmax )
        {
            level.owc_cpt = level.owc_cnav;
            level.owc_csnap++;
        }
        level.owc_locs[ level.owc_cj2 ].origin = level.owc_cpt;
        level.owc_locs[ level.owc_cj2 ].angles = ( 0, level.owc_cam + 180, 0 );
    }
}

function owc_pick_roof_model()
{
    if ( isdefined( level.owc_roof_mdl ) ) return;

    level.owc_roof_force = getdvar( @"owc_roof_model", "sat_zm_door_temple_larger_02_left" );
    if ( level.owc_roof_force != "" )
    {

        level.owc_rh = undefined;
        level.owc_rmid = undefined;
        level.owc_rsrc = "fallback";
        foreach ( ent in getentarray( "script_model", "classname" ) )
        {
            if ( !isdefined( ent ) || !isdefined( ent.model ) || ent.model != level.owc_roof_force ) continue;
            level.owc_rmh = ent getboundshalfsize();
            if ( isdefined( level.owc_rmh ) && level.owc_rmh[ 2 ] > 1 ) { level.owc_rh = level.owc_rmh; level.owc_rmid = ent getboundsmidpoint(); level.owc_rsrc = "map door"; break; }
        }
        if ( !isdefined( level.owc_rh ) )
        {
            level.owc_rtest = spawn( "script_model", level.owc_center + ( 0, 0, 1500 ) );
            level.owc_rtest setmodel( level.owc_roof_force );
            wait 0.05;
            level.owc_rmh = level.owc_rtest getboundshalfsize();
            level.owc_rtest delete();
            if ( isdefined( level.owc_rmh ) && level.owc_rmh[ 2 ] > 1 ) { level.owc_rh = level.owc_rmh; level.owc_rsrc = "spawned copy"; }
        }

        if ( !isdefined( level.owc_rh ) ) level.owc_rh = ( 8, getdvarint( @"owc_roof_w", 260 ) / 2, getdvarint( @"owc_roof_l", 520 ) / 2 );

        level.owc_rtip = level.owc_rh[ 0 ] < level.owc_rh[ 1 ];
        if ( getdvarint( @"owc_roof_flip", 0 ) != 0 ) level.owc_rtip = !level.owc_rtip;
        if ( level.owc_rtip )
        {
            level.owc_roof_ang = ( 90, 0, 0 );
            level.owc_roof_fx = level.owc_rh[ 2 ] * 2;
            level.owc_roof_fy = level.owc_rh[ 1 ] * 2;
        }
        else
        {
            level.owc_roof_ang = ( 0, 0, 90 );
            level.owc_roof_fx = level.owc_rh[ 0 ] * 2;
            level.owc_roof_fy = level.owc_rh[ 2 ] * 2;
        }
        level.owc_roof_mdl = level.owc_roof_force;
        level.owc_roof_mid = ( 0, 0, 0 );
        return;
    }
    level.owc_roof_area = 0;
    level.owc_roof_cap = level.owc_wr + getdvarint( @"owc_roof_cap", 300 );
    foreach ( ent in getentarray( "script_model", "classname" ) )
    {
        if ( !isdefined( ent ) || !isdefined( ent.model ) || !isstring( ent.model ) || ent.model == "" ) continue;
        if ( isdefined( ent.angles ) && length( ent.angles ) > 1 ) continue;
        level.owc_rh = ent getboundshalfsize();
        if ( !isdefined( level.owc_rh ) ) continue;
        if ( level.owc_rh[ 0 ] < 64 || level.owc_rh[ 1 ] < 64 ) continue;
        if ( level.owc_rh[ 0 ] > level.owc_roof_cap || level.owc_rh[ 1 ] > level.owc_roof_cap ) continue;
        if ( level.owc_rh[ 2 ] > min( level.owc_rh[ 0 ], level.owc_rh[ 1 ] ) * 0.3 ) continue;
        if ( level.owc_rh[ 0 ] * level.owc_rh[ 1 ] <= level.owc_roof_area ) continue;
        level.owc_roof_area = level.owc_rh[ 0 ] * level.owc_rh[ 1 ];
        level.owc_roof_mdl = ent.model;
        level.owc_roof_h = level.owc_rh;
        level.owc_roof_mid = ent getboundsmidpoint();
        level.owc_roof_ang = ( 0, 0, 0 );
        level.owc_roof_fx = level.owc_rh[ 0 ] * 2;
        level.owc_roof_fy = level.owc_rh[ 1 ] * 2;
    }
}
function owc_build_roof()
{
    owc_pick_roof_model();

    if ( isdefined( level.owc_roof_mdl ) && getdvarint( @"owc_roof_single", 1 ) != 0 )
    {
        level.owc_rz2 = level.owc_center[ 2 ] + level.owc_wall_h * level.owc_layers + getdvarint( @"owc_wall_z", -40 ) + getdvarint( @"owc_roof_z", 0 );

        level.owc_s1 = level.owc_wr * 2 * 1.15 / min( level.owc_roof_fx, level.owc_roof_fy ) * getdvarint( @"owc_roof_scale_pct", 200 ) / 100;

        level.owc_lm = isdefined( level.owc_rmid ) ? level.owc_rmid : ( 0, 0, level.owc_rh[ 2 ] );
        if ( level.owc_roof_ang[ 0 ] != 0 ) level.owc_wm = ( level.owc_lm[ 2 ], level.owc_lm[ 1 ], level.owc_lm[ 0 ] * -1 );
        else if ( level.owc_roof_ang[ 2 ] != 0 ) level.owc_wm = ( level.owc_lm[ 0 ], level.owc_lm[ 2 ] * -1, level.owc_lm[ 1 ] );
        else level.owc_wm = level.owc_lm;
        level.owc_bt = spawn( "script_model", ( level.owc_center[ 0 ] + getdvarint( @"owc_roof_ox", 0 ), level.owc_center[ 1 ] + getdvarint( @"owc_roof_oy", 0 ), level.owc_rz2 ) - level.owc_wm * level.owc_s1 );
        if ( !isdefined( level.owc_bt ) ) { level.owc_spawnfail++; return; }
        level.owc_bt.angles = level.owc_roof_ang;
        level.owc_bt setmodel( level.owc_roof_mdl );
        level.owc_bt setscale( level.owc_s1 );
        level.owc_bt notsolid();
        level.owc_walls[ level.owc_walls.size ] = level.owc_bt;
        return;
    }
    if ( isdefined( level.owc_roof_mdl ) )
    {

        level.owc_rz2 = level.owc_center[ 2 ] + level.owc_wall_h * level.owc_layers + getdvarint( @"owc_wall_z", -40 ) + getdvarint( @"owc_roof_z", 0 );

        level.owc_bx = level.owc_roof_fx * getdvarint( @"owc_roof_sx", 50 ) / 100;
        level.owc_by = level.owc_roof_fy * getdvarint( @"owc_roof_sy", 95 ) / 100;
        if ( level.owc_bx < 32 ) level.owc_bx = 32;
        if ( level.owc_by < 32 ) level.owc_by = 32;
        level.owc_bnx = int( level.owc_wr * 2 / level.owc_bx ) + 1;
        level.owc_bny = int( level.owc_wr * 2 / level.owc_by ) + 1;
        for ( level.owc_bi = 0; level.owc_bi < level.owc_bnx; level.owc_bi++ )
        {
            for ( level.owc_bj = 0; level.owc_bj < level.owc_bny; level.owc_bj++ )
            {
                level.owc_bo = ( ( level.owc_bi + 0.5 ) * level.owc_bx - level.owc_bnx * level.owc_bx / 2, ( level.owc_bj + 0.5 ) * level.owc_by - level.owc_bny * level.owc_by / 2, 0 );
                if ( length( level.owc_bo ) > level.owc_wr + max( level.owc_bx, level.owc_by ) / 2 ) continue;

                level.owc_bwin = isdefined( level.owc_cam ) ? anglestoforward( ( 0, level.owc_cam, 0 ) ) * getdvarint( @"owc_roof_win", 150 ) : ( 0, 0, 0 );
                level.owc_bt = spawn( "script_model", ( level.owc_center[ 0 ] + level.owc_bo[ 0 ] + level.owc_bwin[ 0 ] + getdvarint( @"owc_roof_ox", 0 ), level.owc_center[ 1 ] + level.owc_bo[ 1 ] + level.owc_bwin[ 1 ] + getdvarint( @"owc_roof_oy", 0 ), level.owc_rz2 ) - level.owc_roof_mid );
                if ( !isdefined( level.owc_bt ) ) { level.owc_spawnfail++; continue; }
                level.owc_bt.angles = level.owc_roof_ang;
                level.owc_bt setmodel( level.owc_roof_mdl );
                level.owc_bt notsolid();
                level.owc_walls[ level.owc_walls.size ] = level.owc_bt;
            }
        }
        return;
    }
    level.owc_rz = level.owc_center[ 2 ] + level.owc_wall_h * level.owc_layers + getdvarint( @"owc_wall_z", -40 ) + getdvarint( @"owc_roof_z", 0 );

    level.owc_rsx = getdvarint( @"owc_roof_step_x", 120 );
    level.owc_rsy = getdvarint( @"owc_roof_step_y", 120 );
    if ( level.owc_rsx < 32 ) level.owc_rsx = 32;
    if ( level.owc_rsy < 32 ) level.owc_rsy = 32;
    level.owc_rnx = int( level.owc_wr / level.owc_rsx ) + 1;
    level.owc_rny = int( level.owc_wr / level.owc_rsy ) + 1;
    for ( level.owc_rx = 0 - level.owc_rnx; level.owc_rx <= level.owc_rnx; level.owc_rx++ )
    {
        for ( level.owc_ry = 0 - level.owc_rny; level.owc_ry <= level.owc_rny; level.owc_ry++ )
        {
            level.owc_roff = ( level.owc_rx * level.owc_rsx, level.owc_ry * level.owc_rsy, 0 );
            if ( length( level.owc_roff ) > level.owc_wr + 100 ) continue;
            level.owc_rt = spawn( "script_model", ( level.owc_center[ 0 ] + level.owc_roff[ 0 ], level.owc_center[ 1 ] + level.owc_roff[ 1 ], level.owc_rz ) );
            if ( !isdefined( level.owc_rt ) ) { level.owc_spawnfail++; continue; }
            level.owc_rt setmodel( getdvar( @"owc_wall_look", "sat_zm_huge_damage_wall_03" ) );
            level.owc_rt.angles = ( getdvarint( @"owc_roof_pitch", 90 ), 0, 0 );
            level.owc_rt notsolid();
            level.owc_walls[ level.owc_walls.size ] = level.owc_rt;
        }
    }
}

function owc_collider_side( p0, p1, segyaw, window )
{

    if ( istrue( level.owc_col_skip ) ) return;
    if ( isdefined( level.owc_col_on ) && !level.owc_col_on ) window = 1;

    level.owc_usescr = !isdefined( level.owc_mc );
    if ( level.owc_usescr && !isdefined( level.owc_scr ) ) return;
    if ( window && getdvarint( @"owc_window_open", 0 ) != 0 ) return;
    level.owc_cw = level.owc_usescr ? getdvarint( @"owc_clip_w", 64 ) : 2 * max( level.owc_mch[ 0 ], level.owc_mch[ 1 ] );
    level.owc_cstep = level.owc_cw * getdvarint( @"owc_clip_overlap", 85 ) / 100;
    if ( level.owc_cstep < 8 ) level.owc_cstep = 8;
    level.owc_slen = distance2d( p0, p1 );
    level.owc_ck = int( level.owc_slen / level.owc_cstep ) + 2;
    level.owc_along = anglestoforward( ( 0, segyaw, 0 ) );
    for ( level.owc_cj = 0; level.owc_cj < level.owc_ck; level.owc_cj++ )
    {
        level.owc_cp = p0 + level.owc_along * ( level.owc_slen * level.owc_cj / ( level.owc_ck - 1 ) );
        level.owc_cp = level.owc_cp + vectornormalize( level.owc_center - level.owc_cp ) * getdvarint( @"owc_clip_push", 0 );
        if ( !level.owc_usescr )
        {
            level.owc_col = spawn( "script_model", level.owc_cp + ( 0, 0, 8 ) - level.owc_mcoff );
            if ( !isdefined( level.owc_col ) ) { level.owc_spawnfail++; continue; }
            level.owc_col dontinterpolate();

            level.owc_col.angles = level.owc_mc.angles + ( 0, segyaw + getdvarint( @"owc_clip_yaw", 0 ), 0 );
            level.owc_col clonebrushmodeltoscriptmodel( level.owc_mc );
            level.owc_col solid();
            if ( !window ) level.owc_col disconnectpaths();
        }
        else
        {
            level.owc_col = spawnscriptable( level.owc_scr, level.owc_cp + ( 0, 0, 8 ), ( 0, segyaw + getdvarint( @"owc_clip_yaw", 0 ), 0 ) );
            if ( !isdefined( level.owc_col ) ) { level.owc_spawnfail++; continue; }
        }

        if ( !isdefined( level.owc_colpos ) ) level.owc_colpos = level.owc_cp + ( 0, 0, 8 );
        level.owc_clips++;
        level.owc_walls[ level.owc_walls.size ] = level.owc_col;
    }
}

function owc_clip_pick()
{
    level.owc_mc = undefined;
    level.owc_scr = undefined;
    level.owc_tested = 0;
    level.owc_probe_pt = level.owc_center + ( 0, 0, 8 );

    foreach ( brush in getentarray( "script_brushmodel", "classname" ) )
    {
        if ( !isdefined( brush ) || !isdefined( brush.angles ) ) continue;

        if ( length( brush.angles ) > 1 ) continue;
        level.owc_bn = isdefined( brush.targetname ) && isstring( brush.targetname ) ? brush.targetname : "";
        if ( issubstr( level.owc_bn, "portal" ) || issubstr( level.owc_bn, "trigger" ) || issubstr( level.owc_bn, "volume" ) ) continue;
        level.owc_bh2 = brush getboundshalfsize();
        if ( !isdefined( level.owc_bh2 ) ) continue;

        if ( level.owc_bh2[ 2 ] < 24 || level.owc_bh2[ 2 ] > 200 ) continue;
        if ( min( level.owc_bh2[ 0 ], level.owc_bh2[ 1 ] ) < 4 || min( level.owc_bh2[ 0 ], level.owc_bh2[ 1 ] ) > getdvarint( @"owc_clip_thick", 24 ) ) continue;
        if ( max( level.owc_bh2[ 0 ], level.owc_bh2[ 1 ] ) < 24 || max( level.owc_bh2[ 0 ], level.owc_bh2[ 1 ] ) > 200 ) continue;
        level.owc_tested++;
        if ( level.owc_tested > 80 ) break;
        if ( owc_donor_blocks( brush, level.owc_probe_pt ) )
        {
            level.owc_mch = level.owc_bh2;
            level.owc_mc = brush;

            level.owc_mcoff = brush getboundsmidpoint();
            break;
        }
    }

    foreach ( name in [ "clip256x256x256", "clip128x128x256", "clip64x64x256", "sat_zm_hotfix_doorbuy_clip" ] )
    {
        if ( owc_scriptable_blocks( name, level.owc_probe_pt ) )
        {
            level.owc_scr = name;
            if ( !isdefined( level.owc_mc ) ) level.owc_mch = ( 32, 32, 128 );
            return;
        }
    }
}

function owc_pprobe( p, store )
{
    for ( level.owc_pk = 0; level.owc_pk < 4; level.owc_pk++ )
    {
        level.owc_pd = level.owc_pk == 0 ? ( 1, 0, 0 ) : ( level.owc_pk == 1 ? ( -1, 0, 0 ) : ( level.owc_pk == 2 ? ( 0, 1, 0 ) : ( 0, -1, 0 ) ) );
        level.owc_ps = p + level.owc_pd * 40;
        level.owc_pe = playerphysicstrace( level.owc_ps, p );
        if ( store ) level.owc_pb[ level.owc_pk ] = distance( level.owc_ps, level.owc_pe );
        else level.owc_pv[ level.owc_pk ] = distance( level.owc_ps, level.owc_pe );
    }
}
function owc_scriptable_blocks( name, p )
{
    level.owc_pb = [];
    level.owc_pv = [];
    owc_pprobe( p, 1 );
    level.owc_ts = spawnscriptable( name, p, ( 0, 0, 0 ) );
    if ( !isdefined( level.owc_ts ) ) return false;
    waitframe();
    owc_pprobe( p, 0 );
    level.owc_ts freescriptable();
    return owc_probe_verdict();
}
function owc_probe_verdict()
{
    level.owc_clear = 0;
    level.owc_hit = 0;
    for ( level.owc_pk = 0; level.owc_pk < 4; level.owc_pk++ )
    {
        if ( level.owc_pb[ level.owc_pk ] < 39 ) continue;
        level.owc_clear++;
        if ( level.owc_pv[ level.owc_pk ] < 35 ) level.owc_hit++;
    }
    return level.owc_clear >= 2 && level.owc_hit >= 2;
}

function owc_donor_blocks( brush, p )
{
    level.owc_pb = [];
    level.owc_pv = [];
    owc_pprobe( p, 1 );

    level.owc_t2 = spawn( "script_model", p - brush getboundsmidpoint() );
    if ( !isdefined( level.owc_t2 ) ) return false;
    level.owc_t2 dontinterpolate();
    level.owc_t2.angles = brush.angles;
    level.owc_t2 clonebrushmodeltoscriptmodel( brush );
    level.owc_t2 solid();
    waitframe();
    owc_pprobe( p, 0 );
    level.owc_t2 delete();
    return owc_probe_verdict();
}

function owc_gap_side()
{
    level.owc_dx = level.owc_window_pos[ 0 ] - level.owc_center[ 0 ];
    level.owc_dy = level.owc_window_pos[ 1 ] - level.owc_center[ 1 ];
    if ( abs( level.owc_dx ) > abs( level.owc_dy ) ) return level.owc_dx > 0 ? 2 : 3;
    return level.owc_dy > 0 ? 0 : 1;
}

function owc_confine()
{
    level endon( #"game_ended" );
    while ( true )
    {
        wait 0.05;
        if ( !isdefined( level.owc_center ) || getdvarint( @"owc_confine", 0 ) == 0 ) continue;
        level.owc_r = getdvarint( @"owc_radius", 650 );
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || !isalive( player ) ) continue;
            level.owc_inside = abs( player.origin[ 0 ] - level.owc_center[ 0 ] ) <= level.owc_r && abs( player.origin[ 1 ] - level.owc_center[ 1 ] ) <= level.owc_r && abs( player.origin[ 2 ] - level.owc_center[ 2 ] ) <= 200;
            if ( level.owc_inside )
            {
                player.owc_last = player.origin;
            }
            else
            {
                player setorigin( player.owc_last ?? level.owc_center );
            }
        }
    }
}

