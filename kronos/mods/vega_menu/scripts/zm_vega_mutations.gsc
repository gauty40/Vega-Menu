#using scripts\common\utility;
#using scripts\common\callbacks;
#using scripts\common\powerups;
#using scripts\common\ai\aitypes\shared\zombie\zombie_utils;
#using scripts\mp\zm\systems\zm_round_logic;
#using scripts\mp\zm\systems\zm_round_spawning;
#using scripts\mp\currency;
#using scripts\mp\magicbox;
#namespace zm_vega_mutations;

autoexec vmu_init()
{
    level thread vmu_main();
}

function vmu_pick( n, list )
{
    level.vmu_i = 0;
    if ( isdefined( level.vmu_idx[ n ] ) ) level.vmu_i = int( level.vmu_idx[ n ] );
    if ( level.vmu_i < 0 || level.vmu_i >= list.size ) level.vmu_i = 0;
    return list[ level.vmu_i ];
}

function vmu_num( n, def, lo, hi )
{
    level.vmu_v = def;
    if ( isdefined( level.vmu_idx[ n ] ) ) level.vmu_v = int( level.vmu_idx[ n ] );
    if ( level.vmu_v != def && ( level.vmu_v < lo || level.vmu_v > hi ) ) level.vmu_v = def;
    return level.vmu_v;
}
function vmu_main()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    level.vmu_raw = "";
    level.vmu_off = 0;
    foreach ( entry in strtok( getdvar( "kronos_bo6_var", "" ), ";" ) )
    {
        level.vmu_parts = strtok( entry, "=" );
        if ( level.vmu_parts.size == 2 && level.vmu_parts[ 0 ] == "vmut" ) level.vmu_raw = level.vmu_parts[ 1 ];
        if ( level.vmu_parts.size == 2 && level.vmu_parts[ 0 ] == "vmutoff" && level.vmu_parts[ 1 ] == "1" ) level.vmu_off = 1;
    }
    if ( level.vmu_off )
    {
        return;
    }
    level.vmu_idx = strtok( level.vmu_raw, "," );
    level.vmu_speed = vmu_pick( 0, [ "", "walk", "run", "sprint", "super_sprint", "mixed" ] );
    level.vmu_zhp = vmu_num( 1, 100, 1, 2000 );
    level.vmu_zdmg = vmu_num( 2, 100, 0, 1000 );
    level.vmu_delay = vmu_num( 3, 100, 10, 500 );
    level.vmu_alive = vmu_num( 4, 0, 1, 64 );
    level.vmu_points = vmu_num( 5, 0, 0, 1000000 );
    level.vmu_round = vmu_num( 6, 1, 1, 999 );
    level.vmu_php = vmu_num( 7, 100, 10, 1000 );
    level.vmu_armor = vmu_pick( 8, [ 1, 0 ] );
    level.vmu_powerups = vmu_pick( 9, [ 1, 0 ] );
    level.vmu_drops = vmu_num( 10, 100, 0, 1000 );
    level.vmu_box = vmu_pick( 11, [ 1, 0 ] );
    level.vmu_box_price = vmu_num( 12, -1, 0, 100000 );
    level.vmu_wallbuy = vmu_num( 13, 100, 0, 1000 );
    level.vmu_pap = vmu_num( 14, 100, 0, 1000 );
    level.vmu_rule = vmu_pick( 15, [ 0, 1, 2, 3 ] );
    level.vmu_salvage = vmu_num( 16, 0, 0, 100000 );
    level.vmu_druid = vmu_pick( 17, [ 0, 1 ] );
    level.vmu_any = level.vmu_speed != "" || level.vmu_zhp != 100 || level.vmu_zdmg != 100 || level.vmu_delay != 100
        || level.vmu_alive != 0 || level.vmu_points != 0 || level.vmu_round != 1 || level.vmu_php != 100
        || level.vmu_armor != 1 || level.vmu_powerups != 1 || level.vmu_drops != 100 || level.vmu_box != 1
        || level.vmu_box_price != -1 || level.vmu_wallbuy != 100 || level.vmu_pap != 100 || level.vmu_rule != 0
        || level.vmu_salvage != 0 || level.vmu_druid != 0;
    if ( !level.vmu_any ) return;

    if ( isdefined( level.zm_mode_modifiers ) )
    {
        if ( level.vmu_armor == 0 ) level.zm_mode_modifiers.zmmodenoarmor = 1;
        if ( level.vmu_powerups == 0 ) level.zm_mode_modifiers.zmmodedisablepowerups = 1;
    }
    level callback::add( #"player_spawned", &vmu_player_spawned );
    foreach ( player in level.players )
    {
        if ( isdefined( player ) ) player thread vmu_player_setup();
    }

    if ( level.vmu_zhp != 100 || level.vmu_rule != 0 ) zombie_utils::register_zombie_agent_damage_callback( &vmu_zombie_damage );
    if ( level.vmu_zdmg != 100 ) level callback::add( #"hash_652eb614ba902b3d", &vmu_player_damaged );

    if ( level.vmu_speed != "" )
    {
        level.vmu_speed_prev = level.override_zombie_speed_set;
        level.override_zombie_speed_set = &vmu_speed_set;
    }
    if ( level.vmu_delay != 100 )
    {
        level.vmu_delay_prev = level.override_zombie_spawn_delay;
        level.override_zombie_spawn_delay = &vmu_spawn_delay;
    }
    if ( level.vmu_pap != 100 )
    {
        level.vmu_pap_prev = level.get_pap_cost_override;
        level.get_pap_cost_override = &vmu_pap_cost;
    }
    if ( level.vmu_box_price >= 0 )
    {
        level.vmu_box_prev = undefined;
        if ( utility::issharedfuncdefined( #"zombie", #"hash_f24224b472aa905" ) ) level.vmu_box_prev = level.sharedfuncs[ #"zombie" ][ #"hash_f24224b472aa905" ];
        utility::registersharedfunc( #"zombie", #"hash_f24224b472aa905", &vmu_box_cost );
    }
    if ( level.vmu_powerups == 1 && level.vmu_drops != 100 ) level thread vmu_drop_rate();
    if ( level.vmu_round > 1 ) level thread vmu_start_round();
    if ( level.vmu_druid == 1 ) level thread vmu_druid();
    level thread vmu_loop();
}

function vmu_loop()
{
    level endon( #"game_ended" );
    while ( true )
    {
        if ( level.vmu_alive > 0 && isdefined( level.var_a009ab14ee0d3223 ) )
        {
            level.var_a009ab14ee0d3223.zombiemaxactive = level.vmu_alive;
            level.var_d61fcb760217368 = level.vmu_alive;
        }
        if ( level.vmu_box == 0 && isdefined( level.var_1bbb5557537e2c0c ) )
        {
            foreach ( s in level.var_1bbb5557537e2c0c )
            {
                if ( isdefined( s ) && istrue( s.b_magicbox_enabled ) && isdefined( s.mdl_magicbox ) ) magicbox::on_magicbox_disabled( s );
            }
        }
        if ( level.vmu_zhp != 100 )
        {
            foreach ( ai in getaiarray() )
            {
                if ( !isdefined( ai ) || !isalive( ai ) || istrue( ai.vmu_hp ) || !isdefined( ai.subclass ) || ai.aicategory === "boss" ) continue;
                ai.vmu_hp = 1;
                ai.maxhealth = int( max( 1, ai.maxhealth * level.vmu_zhp / 100 ) );
                ai.health = int( max( 1, ai.health * level.vmu_zhp / 100 ) );
            }
        }
        wait 0.25;
    }
}
function vmu_player_spawned( params )
{
    self thread vmu_player_setup();
}

function vmu_player_setup()
{
    self endon( #"disconnect" );
    waitframe();
    if ( !isdefined( self ) || !isplayer( self ) ) return;
    if ( level.vmu_php != 100 && isdefined( self.maxhealth ) )
    {
        if ( !isdefined( self.vmu_base_hp ) ) self.vmu_base_hp = self.maxhealth;
        self.maxhealth = int( max( 1, self.vmu_base_hp * level.vmu_php / 100 ) );
        self.health = self.maxhealth;
    }
    if ( level.vmu_wallbuy != 100 && !istrue( self.vmu_wb ) )
    {
        self.vmu_wb = 1;
        if ( !isdefined( self.var_bc0b9e201dc8d785 ) ) self.var_bc0b9e201dc8d785 = [];
        self.var_bc0b9e201dc8d785[ self.var_bc0b9e201dc8d785.size ] = &vmu_wallbuy_cost;
    }
    if ( level.vmu_points > 0 && !istrue( self.vmu_pts ) )
    {
        self.vmu_pts = 1;
        wait 1;
        self.vmu_have = self currency::get_currency_amount( #"essence" ) ?? 0;
        if ( self.vmu_have < level.vmu_points ) self currency::add_currency_amount( #"essence", level.vmu_points - self.vmu_have, #"vega_mutation" );
    }
    if ( level.vmu_salvage > 0 && !istrue( self.vmu_slv ) )
    {
        self.vmu_slv = 1;
        while ( !isdefined( level.var_a009ab14ee0d3223 ) || !isdefined( level.var_a009ab14ee0d3223.state ) || level.var_a009ab14ee0d3223.state != 1 )
            wait 0.5;
        wait 2;
        self.vmu_have_s = self currency::get_currency_amount( #"salvage" ) ?? 0;
        if ( self.vmu_have_s < level.vmu_salvage ) self currency::set_currency_amount( #"salvage", level.vmu_salvage );
    }
}
function vmu_wallbuy_cost( usable )
{
    if ( !isdefined( usable ) || !isdefined( usable.cost ) ) return undefined;
    return int( usable.cost * level.vmu_wallbuy / 100 );
}
function vmu_pap_cost( item )
{
    level.vmu_pap_base = item.cost;
    if ( isdefined( level.vmu_pap_prev ) ) level.vmu_pap_base = [[ level.vmu_pap_prev ]]( item ) ?? item.cost;
    return int( level.vmu_pap_base * level.vmu_pap / 100 );
}

function vmu_box_cost( s_magicbox )
{
    if ( isdefined( level.vmu_box_prev ) )
    {
        level.vmu_box_r = [[ level.vmu_box_prev ]]( s_magicbox );
        if ( isdefined( level.vmu_box_r ) ) return level.vmu_box_r;
    }
    if ( utility::flag( "powerup_fire_sale_active" ) ) return undefined;
    return level.vmu_box_price;
}
function vmu_speed_set()
{
    if ( isdefined( level.vmu_speed_prev ) ) self [[ level.vmu_speed_prev ]]();
    self.vmu_speed_name = level.vmu_speed;
    if ( self.vmu_speed_name == "mixed" ) self.vmu_speed_name = [ "walk", "run", "sprint" ][ randomint( 3 ) ];
    self zombie_utils::function_a8ce00e0448cb6f0( self.vmu_speed_name, "vega_mutation", 40 );
}
function vmu_spawn_delay( roundnumber, specialroundstruct )
{
    level.vmu_d = undefined;
    if ( isdefined( level.vmu_delay_prev ) ) level.vmu_d = [[ level.vmu_delay_prev ]]( roundnumber, specialroundstruct );
    if ( !isdefined( level.vmu_d ) ) level.vmu_d = zm_round_spawning::get_zombie_spawn_delay_for_round( roundnumber, specialroundstruct );
    if ( !isdefined( level.vmu_d ) ) return undefined;
    return level.vmu_d * level.vmu_delay / 100;
}

function vmu_zombie_damage( params )
{
    if ( !isplayer( params.eattacker ) ) return params.idamage;
    if ( level.vmu_rule == 1 && ( !isdefined( params.shitloc ) || ( params.shitloc != "head" && params.shitloc != "helmet" && params.shitloc != "neck" ) ) ) return 0;
    if ( level.vmu_rule == 2 && !( params.smeansofdeath === "MOD_MELEE" ) ) return 0;
    if ( level.vmu_rule == 3 && !( params.smeansofdeath === "MOD_GRENADE" || params.smeansofdeath === "MOD_GRENADE_SPLASH" || params.smeansofdeath === "MOD_PROJECTILE" || params.smeansofdeath === "MOD_PROJECTILE_SPLASH" || params.smeansofdeath === "MOD_EXPLOSIVE" ) ) return 0;
    return params.idamage;
}

function vmu_player_damaged( params )
{
    if ( !isdefined( params ) || !isdefined( params.var_a87b62c261a8d114 ) ) return;
    if ( isdefined( params.var_917e21c98d80255e ) && isplayer( params.var_917e21c98d80255e ) ) return;
    params.var_a87b62c261a8d114 = int( params.var_a87b62c261a8d114 * level.vmu_zdmg / 100 );
}

function vmu_drop_rate()
{
    level utility::flag_wait( "zm_powerups_init_done" );
    if ( !isdefined( level.powerups_root ) ) return;
    level.powerups_root.powerup_droprate = level.powerups_root.powerup_droprate * level.vmu_drops / 100;
    level.powerups_root.drop_chance_min = level.powerups_root.drop_chance_min * level.vmu_drops / 100;
    level.vmu_cap = powerups::get_powerup_var( "powerup_drop_max_per_round" );
    if ( isdefined( level.vmu_cap ) ) powerups::set_powerup_var( "powerup_drop_max_per_round", int( max( 1, level.vmu_cap * level.vmu_drops / 100 ) ) );
}

function vmu_start_round()
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_a009ab14ee0d3223 ) || !isdefined( level.var_a009ab14ee0d3223.state ) || level.var_a009ab14ee0d3223.state != 1 )
        wait 0.5;
    if ( zm_round_logic::get_rb_round_number() >= level.vmu_round ) return;
    level.var_dc917abcf5b8f749 = level.vmu_round;
    if ( isdefined( level.var_6781718da4f78d1c ) ) level.var_6781718da4f78d1c notify( #"hash_ebf555762278f138" );
    foreach ( player in level.players )
    {
        if ( isdefined( player ) ) player iprintlnbold( "^3MUTATIONS: ^7starting at round " + level.vmu_round );
    }
}

function vmu_druid()
{
    level endon( #"game_ended" );
    wait 1;
    if ( !utility::issharedfuncdefined( #"zm_mode_modifiers", #"set_no_bleedout_bar" ) ) return;
    utility::callsharedfunc( #"zm_mode_modifiers", #"set_no_bleedout_bar" );
}
