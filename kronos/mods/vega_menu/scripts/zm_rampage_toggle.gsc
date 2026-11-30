#using scripts\common\utility;
#using scripts\mp\hud_message;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\mp\zm\systems\zm_round_accelerant;
#namespace zm_rampage_toggle;
autoexec rampage_toggle_init()
{
    lui_game_event_aggregator::registeronluieventcallback( &rampage_toggle_on_lui_event );
}
function rampage_toggle_on_lui_event( channel, value )
{
    if ( !isplayer( self ) || !isdefined( channel ) || !isdefined( value ) )
    {
        return;
    }
    if ( channel != "perk_choice_purchase" )
    {
        return;
    }
    if ( value == 9100 || ( isstring( value ) && value == "9100" ) )
    {
        level.rampage_toggle_want = 1;
    }
    else if ( value == 9101 || ( isstring( value ) && value == "9101" ) )
    {
        level.rampage_toggle_want = 0;
    }
    else
    {
        return;
    }
    level thread rampage_toggle_apply();
}
function rampage_toggle_apply()
{
    level endon( #"game_ended" );
    if ( !isdefined( level.s_rampage ) )
    {
        return;
    }
    if ( utility::flag( "zm_vote_active" ) || utility::flag( "exfil_active" ) )
    {
        return;
    }
    if ( level.rampage_toggle_want == 1 )
    {
        if ( level utility::flag( "rampage_inducer_activated" ) )
        {
            return;
        }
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
            return;
        }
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
