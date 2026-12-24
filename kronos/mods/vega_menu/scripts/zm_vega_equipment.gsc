#using scripts\common\utility;
#using scripts\common\callbacks;
#using scripts\common\values;
#using scripts\mp\common\utility\weapon_utility;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\mp\common\equipment\thermite;
#using scripts\mp\common\equipment\claymore;
#using scripts\mp\common\equipment\at_mine;
#using scripts\mp\common\equipment\dart_mark_zero;
#using scripts\mp\common\equipment\bunkerbuster;
#using scripts\mp\crafting_table;
#using scripts\mp\currency;
#using scripts\mp\equipment;
#using scripts\mp\purchasemenu;

#namespace zm_vega_equipment;

autoexec vq_init()
{
    level thread vq_boot();
}

function vq_boot()
{
    if ( issubstr( ";" + getdvar( "kronos_bo6_var", "" ), ";vegaeq=0;" ) ) return;
    utility::flag_wait( "loadEquipmentBundles_finished" );
    level.vq_mode = level.gametype;
    if ( !isdefined( level.vq_mode ) || !isstring( level.vq_mode ) ) level.vq_mode = getdvar( @"g_gametype", "zm" );
    if ( level.vq_mode.size < 2 || getsubstr( level.vq_mode, 0, 2 ) != "zm" ) return;

    level.vq_refs = [ "equip_thermite", "equip_claymore", "equip_at_mine", "equip_dart_mark_zero", "equip_bunkerbuster", "equip_smoke" ];
    level.vq_costs = [ 300, 300, 350, 400, 350, 250 ];
    level.vq_slots = [ "primary", "primary", "primary", "primary", "primary", "secondary" ];
    level.vq_smokes = [];
    level callback::add( "smoke_grenade_explode", &vq_smoke_explode );
    for ( level.vq_n = 0; level.vq_n < 5; level.vq_n++ )
    {
        vq_add_equipment( level.vq_refs[ level.vq_n ], 201 + level.vq_n );
    }

    utility::flag_wait( "equipment_initialized" );
    level.vq_until = gettime() + 60000;
    while ( ( !isdefined( level.scripted_weapon_map ) || !isdefined( level.equipmentroundscalingarray ) || !isdefined( level.equipmentroundscalingarray[ #"c4" ] ) ) && gettime() < level.vq_until )
    {
        wait 0.25;
    }
    wait 1;
    if ( isdefined( level.scripted_weapon_map ) )
    {
        vq_sub_weapon( #"claymore_radial", "sat_claymore_radial_wz", "equip_claymore" );
        vq_sub_weapon( #"thermite_av", "sat_thermite_av_wz", "equip_thermite" );
        vq_sub_weapon( #"thermite_ap", "sat_thermite_av_wz", "equip_thermite" );
        vq_sub_weapon( #"at_mine_ap", "at_mine_ap_mp", "equip_at_mine" );
    }
    vq_scale( [ "sat_claymore_wz", "sat_claymore_radial_wz", "sat_at_mine_wz", "at_mine_ap_mp", "dart_mark_zero_uncontrolled_sat_wz",
        "sat_bunkerbuster_wz", "sat_bunkerbuster_burrowed_wz", "sat_bunkerbuster_not_burrowed_wz", "sat_bunkerbuster_round_wz" ], #"c4" );
    vq_scale( [ "sat_thermite_wz", "sat_thermite_av_wz" ], #"molotov" );
    if ( !isdefined( level.var_aa144e985816508e ) ) level.var_aa144e985816508e = &vq_is_scalable;

    if ( !vq_has_use( "thermite" ) ) level thread thermite::main();
    else level thread thermite::init_thermite_globalparams();
    if ( !vq_has_use( "at_mine" ) ) level thread at_mine::main();
    else level thread at_mine::init_at_mine_globalparams();
    if ( !vq_has_use( "claymore" ) ) level thread claymore::claymore_init();
    if ( !vq_has_use( "dart_mark_zero" ) ) level thread dart_mark_zero::main();
    if ( !vq_has_use( "bunkerbuster" ) ) level thread bunkerbuster::init();

    lui_game_event_aggregator::registeronluieventcallback( &vq_lui, "perk_choice_purchase" );
}

function vq_smoke_explode( params )
{
    if ( !isdefined( params ) || !isdefined( params.position ) || !isdefined( params.endtime ) ) return;
    level.vq_smokes[ level.vq_smokes.size ] = { #position:params.position, #radius:params.smokeradius ?? 330, #endtime:params.endtime };
    if ( !istrue( level.vq_smoke_running ) ) level thread vq_smoke_loop();
}

function vq_smoke_loop()
{
    level endon( #"game_ended" );
    level.vq_smoke_running = 1;
    while ( level.vq_smokes.size > 0 )
    {
        level.vq_live = [];
        foreach ( smoke in level.vq_smokes )
        {
            if ( gettime() < smoke.endtime ) level.vq_live[ level.vq_live.size ] = smoke;
        }
        level.vq_smokes = level.vq_live;
        foreach ( player in level.players ) player vq_smoke_cover();
        wait 0.25;
    }
    foreach ( player in level.players ) player vq_smoke_cover();
    level.vq_smoke_running = 0;
}

function vq_smoke_cover()
{
    if ( !isdefined( self ) ) return;
    self.vq_hid = 0;
    if ( isalive( self ) )
    {
        foreach ( smoke in level.vq_smokes )
        {
            if ( distancesquared( self.origin, smoke.position ) < smoke.radius * smoke.radius ) self.vq_hid = 1;
        }
    }
    if ( self.vq_hid == istrue( self.vq_in_smoke ) ) return;
    self.vq_in_smoke = self.vq_hid;
    if ( self.vq_hid ) self val::set( "vq_smoke", "ignoreme", 1 );
    else self val::reset( "vq_smoke", "ignoreme" );
}

function vq_has_use( name )
{
    return isdefined( level.grenadeusedcallbacks ) && isdefined( level.grenadeusedcallbacks[ getxhash( name ) ] );
}

function vq_add_equipment( ref, id )
{
    if ( isdefined( level.equipment.table[ ref ] ) ) return;
    level.vq_b = getscriptbundle( getxhashasset( "equipment:" + ref + "_sat_wz" ) );
    if ( !isdefined( level.vq_b ) || !isdefined( level.vq_b.useweapon ) ) return;
    level.vq_s = spawnstruct();
    level.vq_s.ref = ref;
    level.vq_s.id = id;
    level.vq_s.bundle = level.vq_b;
    level.vq_s.weaponname = level.vq_b.useweapon;
    level.vq_s.objweapon = weapon_utility::makeweaponwithdefaults( level.vq_b.useweapon );
    if ( !isdefined( level.vq_s.objweapon ) ) return;
    level.vq_s.blueprintcount = 0;
    level.vq_s.image = level.vq_b.image;
    level.vq_s.defaultslot = "primary";
    level.vq_s.scavengerammo = level.vq_b.scavengerammo ?? 0;
    level.vq_s.ammoboxammo = level.vq_b.ammoboxammo;
    level.vq_s.utilityboxammo = level.vq_b.utilityboxammo;
    level.vq_s.ispassive = false;
    level.vq_s.isselectable = true;
    level.vq_s.damageweaponnames = [ level.vq_b.useweapon ];
    if ( isdefined( level.vq_b.damageweapons ) ) level.vq_s.damageweaponnames[ 1 ] = level.vq_b.damageweapons;
    level.weaponreftoequipmentrefmap[ level.vq_s.objweapon.basenamehash ] = ref;
    if ( isdefined( level.vq_b.additionallethalweaponslist ) )
    {
        foreach ( extra in level.vq_b.additionallethalweaponslist )
        {
            if ( isdefined( extra.additionallethalweapon ) ) level.weaponreftoequipmentrefmap[ extra.additionallethalweapon ] = ref;
        }
    }
    level.equipment.table[ ref ] = level.vq_s;
}

function vq_sub_weapon( key, weaponname, ref )
{
    if ( !isdefined( level.scripted_weapon_map[ key ] ) ) level.scripted_weapon_map[ key ] = spawnstruct();
    if ( !isdefined( level.scripted_weapon_map[ key ].objweapon ) )
    {
        level.scripted_weapon_map[ key ].weaponref = weaponname;
        level.scripted_weapon_map[ key ].objweapon = makeweapon( weaponname );
    }
    level.weaponreftoequipmentrefmap[ level.scripted_weapon_map[ key ].objweapon.basenamehash ] = ref;
}

function vq_scale( names, donor )
{
    if ( !isdefined( level.vq_scaled ) ) level.vq_scaled = [];
    if ( !isdefined( level.equipmentroundscalingarray ) || !isdefined( level.equipmentroundscalingarray[ donor ] ) ) return;
    foreach ( name in names )
    {
        level.vq_root = getweaponrootstring( makeweapon( name ) );
        if ( !isdefined( level.vq_root ) ) continue;
        level.vq_root = getxhash( level.vq_root );
        level.vq_scaled[ level.vq_root ] = 1;
        if ( !isdefined( level.equipmentroundscalingarray[ level.vq_root ] ) ) level.equipmentroundscalingarray[ level.vq_root ] = level.equipmentroundscalingarray[ donor ];
    }
}

function vq_is_scalable( weapon )
{
    level.vq_hit = getweaponrootstring( weapon );
    return isdefined( level.vq_hit ) && isdefined( level.vq_scaled[ getxhash( level.vq_hit ) ] );
}

function vq_lui( channel, value )
{
    if ( !isplayer( self ) || !isdefined( value ) ) return;
    self.vq_i = int( value ) - 29601;
    if ( self.vq_i < 0 || self.vq_i >= level.vq_refs.size ) return;
    if ( gettime() < ( self.vq_next ?? 0 ) ) return;
    self.vq_next = gettime() + 250;
    self.vq_response = self vq_buy();
    self thread purchasemenu::function_93f934ea2f1c06f8( self.vq_response );
}

function vq_buy()
{
    if ( !isalive( self ) || istrue( self.inlaststand ) || !isdefined( level.equipment.table[ level.vq_refs[ self.vq_i ] ] ) ) return 2;
    if ( !self currency::can_afford( #"salvage", level.vq_costs[ self.vq_i ] ) ) return 3;
    self.vq_error = self crafting_table::craft_give_equipment( level.vq_refs[ self.vq_i ], level.vq_slots[ self.vq_i ] );
    if ( isdefined( self.vq_error ) ) return self.vq_error;
    self currency::sub_currency_amount( #"salvage", level.vq_costs[ self.vq_i ] );
    return 1;
}
