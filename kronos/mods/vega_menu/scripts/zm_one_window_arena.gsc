#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\zm\systems\zone_manager;
#namespace zm_one_window_arena;

autoexec owca_init()
{
    if ( !owc_selected() )
    {
        level thread owca_wait_force();
        return;
    }
    owca_start();
}

function owca_wait_force()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    while ( getdvarint( @"owc_force", 0 ) == 0 ) wait 1;
    owca_start();
}
function owca_start()
{
    if ( getdvar( @"owc_arena", "" ) == "" ) setdvar( @"owc_arena", "1" );
    level thread owca_main();
}

function owc_selected()
{
    if ( getdvarint( @"owc_force", 0 ) != 0 ) return true;
    return getdvar( @"hash_dddf7dca1a52e591", "null" ) == "one_window_challenge" && ( getdvar( "mapname" ) == "zm_sat_scarab" || getdvar( "ui_mapname" ) == "zm_sat_scarab" );
}
function owca_on()
{
    return owc_selected() && getdvarint( @"owc_arena", 1 ) != 0 && ( getdvar( @"mapname", "" ) == "zm_sat_scarab" || getdvar( @"ui_mapname", "" ) == "zm_sat_scarab" );
}
function owca_main()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    if ( !owca_on() )
    {
        return;
    }

    level.owca_wait = 0;
    while ( !isdefined( zone_manager::get_zone_struct( "zone_boss_arena_ff" ) ) && level.owca_wait < 1200 )
    {
        level.owca_wait++;
        waitframe();
    }
    if ( !isdefined( zone_manager::get_zone_struct( "zone_boss_arena_ff" ) ) )
    {
        return;
    }
    zone_manager::set_zone_enabled( "zone_boss_arena_ff", 1 );
    level.owca_ready = 1;
    level callback::add( #"player_spawned", &owca_spawned );
    foreach ( player in level.players )
    {
        if ( isdefined( player ) ) player thread owca_move();
    }
}
function owca_spawned( params )
{
    if ( !istrue( level.owca_ready ) ) return;
    self thread owca_move();
}

function owca_move()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );

    self.owca_dest = ( 29430, -29535, 2120 );

    self.owca_idx = 0;
    foreach ( player in level.players )
    {
        if ( player == self ) break;
        self.owca_idx++;
    }
    self.owca_slot = [ 0, -1, 1, -2, 2, -3, 3 ][ self.owca_idx % 7 ];
    self.owca_dest = self.owca_dest + ( self.owca_slot * getdvarint( @"owc_spawn_gap", 70 ), 0, 0 );
    self setadditionalstreamposuntilcleared( self.owca_dest, 3 );

    wait getdvarint( @"owc_arena_wait", 10 );
    self dontinterpolate();
    self setorigin( self.owca_dest );
    self setplayerangles( ( 0, -90, 0 ) );
    wait 3;
    self clearadditionalstreampos();
}
