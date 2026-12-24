#using scripts\common\utility;
#using scripts\common\callbacks;
#using scripts\mp\hud_message;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\mp\zm\systems\zm_round_accelerant;
#namespace zm_rampage_toggle;
autoexec rampage_toggle_init()
{
    if ( getdvarint( @"vega_rampage_forced", 0 ) == 1 )
    {
        setdvar( @"enable_rampage_inducer", getdvar( @"vega_rampage_prev", "0" ) );
        setdvar( @"vega_rampage_forced", "0" );
    }
    lui_game_event_aggregator::registeronluieventcallback( &rampage_toggle_on_lui_event, "perk_choice_purchase" );
}
function rampage_toggle_on_lui_event( channel, value )
{
    if ( !isplayer( self ) || !isdefined( channel ) || !isdefined( value ) )
    {
        return;
    }
    if ( value == 9100 || ( isstring( value ) && value == "9100" ) )
    {
        self.rampage_toggle_req = 1;
    }
    else if ( value == 9101 || ( isstring( value ) && value == "9101" ) )
    {
        self.rampage_toggle_req = 0;
    }
    else
    {
        return;
    }
    if ( level.players.size > 1 && !self ishost() )
    {
        self setclientdvar( @"vega_rampage_status", "host_only" );
        return;
    }
    level.rampage_toggle_want = self.rampage_toggle_req;
    setdvar( @"vega_rampage_status", "recv" + level.rampage_toggle_want );
    level thread rampage_toggle_apply();
}

function rampage_toggle_stub()
{
    level.s_rampage = spawnstruct();
    level.s_rampage.var_68f8b6d59d9f3560 = 0;
    level.s_rampage.var_e06b5c72f9591a0f = 0;
    level.s_rampage.n_round_count = 0;
    if ( istrue( level.rampage_toggle_hooked ) ) return;
    level.rampage_toggle_hooked = 1;
    level callback::add( "on_zombie_ai_spawned", &zm_round_accelerant::function_691eb243fc280e3e );
    level callback::add( "zm_exfil_started", &zm_round_accelerant::deactivate_rampage_inducer );
}
function rampage_toggle_apply()
{
    level endon( #"game_ended" );

    if ( !isdefined( level.s_rampage ) )
    {
        if ( level.rampage_toggle_want != 1 ) { setdvar( @"vega_rampage_status", "off_not_running" ); return; }
        if ( isdefined( utility::getstruct( "round_accelerant", "targetname" ) ) )
        {

            if ( getdvarint( @"vega_rampage_forced", 0 ) != 1 )
            {
                setdvar( @"vega_rampage_prev", getdvar( @"enable_rampage_inducer", "0" ) );
                setdvar( @"vega_rampage_forced", "1" );
            }
            setdvar( @"enable_rampage_inducer", 1 );
            zm_round_accelerant::init_round_accelerant();
            level.rampage_toggle_waits = 0;
            while ( !isdefined( level.s_rampage ) && level.rampage_toggle_waits < 100 )
            {
                level.rampage_toggle_waits++;
                wait 0.1;
            }
        }
        if ( !isdefined( level.s_rampage ) ) rampage_toggle_stub();
    }
    if ( utility::flag( "zm_vote_active" ) || utility::flag( "exfil_active" ) )
    {
        setdvar( @"vega_rampage_status", "blocked_vote_or_exfil" );
        return;
    }
    if ( level.rampage_toggle_want == 1 )
    {
        if ( level utility::flag( "rampage_inducer_activated" ) )
        {
            setdvar( @"vega_rampage_status", "already_on" );
            return;
        }
        setdvar( @"vega_rampage_status", "on" );
        zm_round_accelerant::set_round_accelerant( 1 );
        foreach ( e_player in level.players )
        {
            e_player thread hud_message::showsplash( "zm_rampage_inducer_activate" );
        }
    }
    else
    {
        if ( !level utility::flag( "rampage_inducer_activated" ) )
        {
            setdvar( @"vega_rampage_status", "already_off" );
            return;
        }
        setdvar( @"vega_rampage_status", "off" );
        zm_round_accelerant::set_round_accelerant( 0 );
        foreach ( e_player in level.players )
        {
            e_player thread hud_message::showsplash( "zm_rampage_inducer_deactivate" );
        }
    }
    if ( isdefined( level.s_rampage.interact ) )
    {
        level.s_rampage.interact.b_activate = level.rampage_toggle_want;
    }
}
