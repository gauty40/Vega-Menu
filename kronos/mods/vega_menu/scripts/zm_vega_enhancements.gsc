#using scripts\mp\zm\systems\zm_round_logic;
#using scripts\mp\zm\systems\zm_round_spawning;
#using scripts\common\utility;
#using scripts\mp\currency;
#using scripts\mp\loot\common_item;
#using scripts\mp\common\perks\zombie\zombie_perks;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#namespace zm_vega_enhancements;


autoexec enhancements_init()
{
    setdvar( @"vega_enh_count", "" );
    setdvar( @"vega_enh_gambler_hint", "" );
    setdvar( @"vega_enh_gambler_result", "" );
    lui_game_event_aggregator::registeronluieventcallback( &enhancements_settings );
    setdvar( @"vega_enh_status", "initializing" );
    level thread enhancements_run();
}

function enhancements_settings( channel, value )
{
    if ( !isplayer( self ) || !isdefined( value ) || !isdefined( channel ) ) return;
    if ( channel != "vega_enhancements" && channel != "perk_choice_purchase" && channel != "custom_perk_choice_purchase" ) return;
    self.ve_mask = int( value );
    if ( channel != "vega_enhancements" ) self.ve_mask = self.ve_mask - 28000;
    if ( self.ve_mask < 0 || self.ve_mask > 31 ) return;
    self.ve_counter = self.ve_mask % 2;
    if ( self ishost() || level.players.size == 1 )
    {
        level.ve_drops = int( self.ve_mask / 2 ) % 2;
        level.ve_gambler = int( self.ve_mask / 4 ) % 2;
        level.ve_bank = int( self.ve_mask / 8 ) % 2;
        level.ve_locker = int( self.ve_mask / 16 ) % 2;
    }
}

function enhancements_drop_input()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    while ( true )
    {
        self waittill( "ve_drop_down" );
        self.ve_drop_amount = self adsbuttonpressed() ? 500 : 100;
        self.ve_drop_requested = true;
    }
}

function enhancements_run()
{
    level endon( #"game_ended" );
    level utility::flag_wait_all( "StartGameTypeCallbackFinished", "zombie_perks_init_complete" );
    if ( !level.zombie_perks_in_use ) return;

    foreach ( entry in strtok( getdvar( "kronos_bo6_var", "" ), ";" ) )
    {
        level.ve_parts = strtok( entry, "=" );
        if ( level.ve_parts.size != 2 || level.ve_parts[ 0 ] != "vegaenh" ) continue;
        level.ve_saved_mask = int( level.ve_parts[ 1 ] );
        if ( level.ve_saved_mask < 0 || level.ve_saved_mask > 31 ) { level.ve_saved_mask = undefined; continue; }
        level.ve_drops = int( level.ve_saved_mask / 2 ) % 2;
        level.ve_gambler = int( level.ve_saved_mask / 4 ) % 2;
        level.ve_bank = int( level.ve_saved_mask / 8 ) % 2;
        level.ve_locker = int( level.ve_saved_mask / 16 ) % 2;
    }
    setdvar( @"vega_enh_status", "running" );
    level.ve_ticks = 0;
    while ( true )
    {
        wait 0.1;
        level.ve_ticks++;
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
                player.ve_bound = true;
                if ( !isdefined( player.ve_counter ) && isdefined( level.ve_saved_mask ) )
                    player.ve_counter = level.ve_saved_mask % 2;
                player notifyonplayercommand( "ve_drop_down", "+actionslot 2" );
                player thread enhancements_drop_input();
            }
            player.ve_use_now = player usebuttonpressed();
            player.ve_reload_now = player reloadbuttonpressed();
            player.ve_ads_now = player adsbuttonpressed();
            player.ve_drop_now = istrue( player.ve_drop_requested );
            player.ve_pressed = player.ve_use_now && !istrue( player.ve_use );
            player.ve_reload = player.ve_reload_now;
            player.ve_use = player.ve_use_now;
            player.ve_drop_requested = false;
            player.ve_alive = isalive( player ) && !istrue( player.inlaststand );
            if ( istrue( level.ve_gambler ) && !isdefined( level.ve_gambler_origin ) && !istrue( level.ve_gambler_placing ) && player.ve_alive && ( player ishost() || level.players.size == 1 ) )
            {
                level.ve_gambler_placing = true;
                level thread enhancements_place( player );
            }
            player.ve_near = istrue( level.ve_gambler ) && player.ve_alive && isdefined( level.ve_gambler_origin ) && distance( player.origin, level.ve_gambler_origin ) < 100;
            if ( level.ve_ticks % 5 == 0 )
            {
                player enhancements_publish( @"vega_enh_count", istrue( player.ve_counter ) ? "" + level.ve_count : "" );
                if ( !player.ve_near ) player.ve_hint = "";
                else if ( isdefined( player.ve_gambled_round ) && player.ve_gambled_round == zm_round_logic::get_rb_round_number() ) player.ve_hint = "GAMBLER - Used this round. Come back next round.";
                else player.ve_hint = "GAMBLER - Press Interact: 1000 Essence | Random reward or penalty";
                player enhancements_publish( @"vega_enh_gambler_hint", player.ve_hint );
            }
            if ( !player.ve_alive ) continue;
            if ( player.ve_near && player.ve_pressed && !player.ve_ads_now ) player enhancements_gamble();
            if ( istrue( level.ve_drops ) && player.ve_drop_now && !istrue( player.slot_open ) && !istrue( player.cp_machine_buying ) && gettime() >= ( player.ve_next_drop ?? 0 ) )
                player enhancements_drop();
        }
        if ( isdefined( level.ve_gambler_model ) )
        {
            if ( istrue( level.ve_gambler ) ) level.ve_gambler_model show();
            else level.ve_gambler_model hide();
        }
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
    self.ve_next_drop = gettime() + 2000;
    self.ve_angles = self getplayerangles();
    self.ve_ground = utility::drop_to_ground( self.origin + anglestoforward( ( 0, self.ve_angles[ 1 ], 0 ) ) * 90 + ( 0, 0, 50 ), 150 );
    if ( !isdefined( self.ve_ground ) ) return;
    if ( !self currency::attempt_purchase( #"essence", self.ve_drop_amount, 1, undefined, #"perk" ) ) return;
    self.ve_drop_bundle = self.ve_drop_amount == 500 ? %"itemspawnentry:zm_t10_item_essence_small_500" : %"itemspawnentry:zm_t10_item_essence_small";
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
        self enhancements_publish( @"vega_enh_gambler_result", "6:" + gettime() );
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
    self enhancements_publish( @"vega_enh_gambler_result", "" + self.ve_outcome + ":" + gettime() );
}


function enhancements_publish( name, value )
{
    if ( level.players.size > 0 && self == level.players[ 0 ] ) setdvar( name, value );
    if ( !isdefined( self.ve_published ) ) self.ve_published = [];
    if ( isdefined( self.ve_published[ name ] ) && self.ve_published[ name ] == value ) return;
    self.ve_published[ name ] = value;
    self setclientdvar( name, value );
}
