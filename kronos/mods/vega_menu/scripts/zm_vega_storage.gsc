#using scripts\common\utility;
#using scripts\mp\currency;
#using scripts\mp\loot\common_item_weapon;
#using scripts\mp\pack_a_punch;
#namespace zm_vega_storage;

autoexec storage_init()
{
    setdvar( @"vega_storage_hint", "" );
    setdvar( @"vega_storage_state", "starting" );
    level thread storage_run();
}
function storage_run()
{
    level endon( #"game_ended" );
    level utility::flag_wait_all( "StartGameTypeCallbackFinished", "zombie_perks_init_complete" );
    if ( !level.zombie_perks_in_use ) return;
    storage_state( "ready" );
    nengine_store_load( "vega_storage", "accounts" );
    level.vs_stations = [];

    wait 16;
    while ( true )
    {
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || isbot( player ) ) continue;
            if ( !isdefined( level.vs_origin ) && isalive( player ) )
            { level.vs_origin = player.origin; level.vs_angles = player getplayerangles(); }
            if ( !istrue( player.vs_started ) )
            { player.vs_started = true; player thread storage_player(); }
        }
        if ( isdefined( level.vs_origin ) )
        {
            if ( !istrue( level.ve_bank ) && !istrue( level.ve_locker ) ) storage_state( "options off" );
            if ( istrue( level.ve_bank ) && !isdefined( level.vs_stations[0] ) ) storage_place( 0 );
            if ( istrue( level.ve_locker ) && !isdefined( level.vs_stations[1] ) ) storage_place( 1 );
            if ( istrue( level.ve_bank ) && istrue( level.ve_locker ) && isdefined( level.vs_stations[0] ) && isdefined( level.vs_stations[1] ) ) storage_state( "both spawned" );
            if ( isdefined( level.vs_stations[0] ) )
            { if ( istrue( level.ve_bank ) ) level.vs_stations[0] show(); else level.vs_stations[0] hide(); }
            if ( isdefined( level.vs_stations[1] ) )
            { if ( istrue( level.ve_locker ) ) level.vs_stations[1] show(); else level.vs_stations[1] hide(); }
        }
        else storage_state( "waiting for player" );
        wait 1;
    }
}
function storage_state( text )
{
    level.vs_state = text;
    setdvar( @"vega_storage_state", text );
    if ( !isdefined( level.players ) ) return;
    foreach ( player in level.players )
    {
        if ( !isdefined( player ) || !isplayer( player ) || player.vs_state == text ) continue;
        player.vs_state = text;
        player setclientdvar( @"vega_storage_state", text );
    }
}
function storage_place( index )
{
    level.vs_model = undefined;
    if ( isdefined( level.a_s_arsenal_locations ) )
        foreach ( arsenal in level.a_s_arsenal_locations )
            if ( isdefined( arsenal.mdl_arsenal ) && isdefined( arsenal.mdl_arsenal.model ) )
            { level.vs_model = arsenal.mdl_arsenal.model; break; }
    if ( !isdefined( level.vs_model ) ) level.vs_model = level.gamemodebundle.arsenalmodel;
    if ( !isdefined( level.vs_model ) ) { storage_state( "model unavailable" ); return; }
    level.vs_candidate = level.vs_origin + anglestoforward( (0, level.vs_angles[1], 0) ) * 140 + anglestoforward( (0, level.vs_angles[1] + 90, 0) ) * (index == 0 ? -100 : 100);
    level.vs_pos = utility::drop_to_ground( level.vs_candidate + (0,0,50), 200 ) ?? level.vs_candidate;
    level.vs_stations[index] = spawn( "script_model", level.vs_pos );
    level.vs_stations[index].angles = (0, level.vs_angles[1] + 180, 0);
    if ( "" + level.mapname == "zm_sat_firefly" )
    {
        if ( index == 0 )
        {
            level.vs_stations[index].origin = (-12546, 3273, 428);
            level.vs_stations[index].angles = (0, 132, 0);
        }
        else
        {
            level.vs_stations[index].origin = (13410, -3209, 676);
            level.vs_stations[index].angles = (0, -135, 0);
        }
    }
    if ( "" + level.mapname == "zm_sat_ruby" )
    {
        if ( index == 0 )
        {
            level.vs_stations[index].origin = (475, 69, 242);
            level.vs_stations[index].angles = (0, 4, 0);
        }
        else
        {
            level.vs_stations[index].origin = (4362, -893, -79);
            level.vs_stations[index].angles = (0, -96, 0);
        }
    }
    if ( "" + level.mapname == "zm_sat_mantis" )
    {
        level.vs_stations[index].origin = index == 0 ? (54712, -32613, -124) : (56596, -30949, -128);
        level.vs_stations[index].angles = index == 0 ? (0, -135, 0) : (0, -161, 0);
    }
    if ( "" + level.mapname == "zm_sat_locust" )
    {
        level.vs_stations[index].origin = index == 0 ? (-1898, 5456, 352) : (1156, 6168, 64);
        level.vs_stations[index].angles = index == 0 ? (0, -150, 0) : (0, 8, 0);
    }
    if ( "" + level.mapname == "zm_sat_hornet" )
    {
        level.vs_stations[index].origin = index == 0 ? (574, -17370, 1346) : (97, -18758, 1184);
        level.vs_stations[index].angles = index == 0 ? (0, 102, 0) : (0, 10, 0);
    }
    if ( "" + level.mapname == "zm_sat_scarab" )
    {
        level.vs_stations[index].origin = index == 0 ? (729, 3720, 1728) : (3883, 2733, 2246);
        level.vs_stations[index].angles = index == 0 ? (0, -90, 0) : (0, -168, 0);
    }
    level.vs_stations[index] setmodel( level.vs_model );
    storage_state( index == 0 ? "bank spawned" : "locker spawned" );
}
function storage_publish( text )
{
    if ( isdefined( self.vs_last_hint ) && self.vs_last_hint == text ) return;
    self.vs_last_hint = text;
    if ( self ishost() || self == level.players[0] ) setdvar( @"vega_storage_hint", text );
    self setclientdvar( @"vega_storage_hint", text );
}
function storage_notice( text )
{
    self.vs_notice = text;
    self.vs_notice_until = gettime() + 4000;
}
function storage_player()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    self.vs_key = "player_" + self getxuid();
    self.vs_raw = nengine_store_get( "vega_storage", self.vs_key + "_bank" );
    self.vs_balance = 0;
    if ( isdefined( self.vs_raw ) && isstring( self.vs_raw ) && self.vs_raw != "" ) self.vs_balance = clamp( int(self.vs_raw), 0, 250000 );
    self.vs_saved = nengine_store_get( "vega_storage", self.vs_key + "_weapon" );
    if ( !isdefined( self.vs_saved ) || !isstring( self.vs_saved ) ) self.vs_saved = "";
    while ( true )
    {
        wait 0.1;
        self.vs_pressed = self usebuttonpressed() && !istrue( self.vs_was_use );
        self.vs_was_use = self usebuttonpressed();
        self.vs_station = -1;
        if ( isalive( self ) && !istrue( self.inlaststand ) )
        {
            if ( istrue( level.ve_bank ) && isdefined( level.vs_stations[0] ) && distance(self.origin, level.vs_stations[0].origin) < 100 ) self.vs_station = 0;
            if ( istrue( level.ve_locker ) && isdefined( level.vs_stations[1] ) && distance(self.origin, level.vs_stations[1].origin) < 100 ) self.vs_station = 1;
        }
        if ( self.vs_station >= 0 && self.vs_pressed && gettime() >= (self.vs_next ?? 0) && !istrue(self.slot_open) )
        {
            self.vs_next = gettime() + 1000;
            if ( self.vs_station == 0 ) self storage_bank();
            else self storage_locker();
        }
        if ( gettime() < (self.vs_notice_until ?? 0) ) self storage_publish( self.vs_notice );
        else if ( self.vs_station == 0 ) self storage_publish( "BANK: " + self.vs_balance + " / 250000 | Interact: deposit 1000 | Aim + Interact: withdraw 1000" );
        else if ( self.vs_station == 1 ) self storage_publish( "WEAPON LOCKER: " + (self.vs_saved == "" ? "EMPTY" : "OCCUPIED") + " | Interact: store | Aim + Interact: retrieve" );
        else self storage_publish( "" );
    }
}
function storage_bank()
{
    if ( self adsbuttonpressed() )
    {
        if ( self.vs_balance < 1000 ) { self storage_notice("BANK: Not enough stored Essence"); return; }
        self.vs_balance -= 1000;
        nengine_store_set("vega_storage", self.vs_key + "_bank", "" + self.vs_balance);
        nengine_store_save("vega_storage", "accounts");
        self currency::add_currency_amount(#"essence", 1000, #"vega_bank");
        self storage_notice("BANK: Withdrew 1000 Essence");
    }
    else
    {
        if ( self.vs_balance >= 250000 ) { self storage_notice("BANK: Full"); return; }
        if ( !self currency::attempt_purchase(#"essence",1000,1,undefined,#"perk") ) { self storage_notice("BANK: You need 1000 Essence"); return; }
        self.vs_balance += 1000;
        nengine_store_set("vega_storage", self.vs_key + "_bank", "" + self.vs_balance);
        nengine_store_save("vega_storage", "accounts");
        self storage_notice("BANK: Deposited 1000 Essence");
    }
}
function storage_locker()
{
    if ( self adsbuttonpressed() ) { self storage_retrieve(); return; }
    if ( self.vs_saved != "" ) { self storage_notice("LOCKER: Retrieve the stored weapon first"); return; }
    self.vs_guns = self getweaponslistprimaries();
    self.vs_gun = self getcurrentweapon();
    if ( self.vs_guns.size < 2 || !arraycontains(self.vs_guns,self.vs_gun) || isnullweapon(self.vs_gun) )
    { self storage_notice("LOCKER: Keep another primary weapon before storing"); return; }
    self.vs_rarity = self item_weapon::function_fb81bd2fe070faa6(self.vs_gun) ?? 0;
    if ( self.vs_rarity > 5 || istrue(self.vs_gun.ismeleeweapon) || istrue(self.vs_gun.ismelee) ) { self storage_notice("LOCKER: Special and melee weapons cannot be stored"); return; }
    self.vs_pap = self pack_a_punch::function_4076e550fc9264d1(self.vs_gun) ?? 0;

    self.vs_saved = getcompleteweaponname(self.vs_gun);
    nengine_store_set("vega_storage",self.vs_key + "_weapon",self.vs_saved);
    nengine_store_set("vega_storage",self.vs_key + "_wrar","" + self.vs_rarity);
    nengine_store_set("vega_storage",self.vs_key + "_wpap","" + self.vs_pap);
    nengine_store_set("vega_storage",self.vs_key + "_wclip","" + self getweaponammoclip(self.vs_gun));
    nengine_store_set("vega_storage",self.vs_key + "_wstock","" + self getweaponammostock(self.vs_gun));
    nengine_store_save("vega_storage","accounts");
    self takeweapon(self.vs_gun);
    foreach ( gun in self.vs_guns ) if ( gun != self.vs_gun ) { self switchtoweaponimmediate(gun); break; }
    self storage_notice("LOCKER: Weapon stored for a later match");
}
function storage_num( key, fallback )
{
    self.vs_num = nengine_store_get("vega_storage", key);
    if ( !isdefined(self.vs_num) || !isstring(self.vs_num) || self.vs_num == "" ) return fallback;
    return int(self.vs_num);
}
function storage_retrieve()
{
    if ( self.vs_saved == "" ) { self storage_notice("LOCKER: Empty"); return; }

    self.vs_parts = strtok(self.vs_saved,"|");
    if ( self.vs_parts.size < 1 ) { self storage_notice("LOCKER: Invalid saved weapon; nothing changed"); return; }
    self.vs_parts[1] = self storage_num(self.vs_key + "_wrar", 0);
    self.vs_parts[2] = self storage_num(self.vs_key + "_wpap", 0);
    self.vs_parts[3] = self storage_num(self.vs_key + "_wclip", -1);
    self.vs_parts[4] = self storage_num(self.vs_key + "_wstock", -1);
    self.vs_restore = makeweaponfromstring(self.vs_parts[0]);
    if ( !isdefined(self.vs_restore) || isnullweapon(self.vs_restore) ) { self storage_notice("LOCKER: Weapon unavailable on this map"); return; }
    if ( self hasweapon(self.vs_restore) ) { self storage_notice("LOCKER: You already carry this weapon"); return; }
    self.vs_replace = self getcurrentweapon();
    self.vs_guns = self getweaponslistprimaries();
    if ( self.vs_guns.size >= 2 && !arraycontains(self.vs_guns,self.vs_replace) ) { self storage_notice("LOCKER: Hold a primary weapon to replace"); return; }
    self loadweaponsforplayer([self.vs_restore],1);
    self.vs_wait = 0;
    while ( !self hasloadedviewweapons([self.vs_restore]) && self.vs_wait < 50 ) { wait 0.1; self.vs_wait++; }
    if ( !self hasloadedviewweapons([self.vs_restore]) || !isalive(self) || istrue(self.inlaststand) ) { self storage_notice("LOCKER: Retrieval cancelled; weapon remains stored"); return; }
    self giveweapon(self.vs_restore);
    if ( !self hasweapon(self.vs_restore) ) { self storage_notice("LOCKER: Could not give weapon; still stored"); return; }
    if ( self.vs_guns.size >= 2 ) self takeweapon(self.vs_replace);
    self switchtoweaponimmediate(self.vs_restore);
    self pack_a_punch::set_pap_level(self.vs_restore,int(self.vs_parts[2]),1);
    self item_weapon::function_40e1cbd0e1f47d1a(self.vs_restore,int(self.vs_parts[1]),1);

    if ( self.vs_parts[3] >= 0 ) self setweaponammoclip(self.vs_restore,self.vs_parts[3]);
    if ( self.vs_parts[4] >= 0 ) self setweaponammostock(self.vs_restore,self.vs_parts[4]);
    self.vs_saved = "";
    nengine_store_set("vega_storage",self.vs_key + "_weapon","");
    nengine_store_save("vega_storage","accounts");
    self storage_notice("LOCKER: Weapon retrieved");
}
