#using scripts\common\utility;
#using scripts\mp\currency;
#using scripts\mp\loot\common_item_weapon;
#using scripts\mp\pack_a_punch;
#namespace zm_vega_storage;

autoexec storage_init()
{
    level.vs_notice_texts = [ "BANK: Not enough stored Essence", "BANK: Withdrew 1000 Essence", "BANK: Full", "BANK: You need 1000 Essence", "BANK: Deposited 1000 Essence", "LOCKER: Retrieve the stored weapon first", "LOCKER: Keep another primary weapon before storing", "LOCKER: Special and melee weapons cannot be stored", "LOCKER: Weapon stored for a later match", "LOCKER: Empty", "LOCKER: Invalid saved weapon; nothing changed", "LOCKER: Weapon unavailable on this map", "LOCKER: You already carry this weapon", "LOCKER: Hold a primary weapon to replace", "LOCKER: Retrieval cancelled; weapon remains stored", "LOCKER: Could not give weapon; still stored", "LOCKER: Weapon retrieved", "BANK: Could not save; nothing changed", "BANK: Could not save; Essence returned", "LOCKER: Could not save; weapon kept", "LOCKER: Weapon retrieved, but the locker could not be saved", "BANK: Essence at maximum; nothing changed" ];
    setdvar( @"vega_storage_status", "waiting" );
    level thread storage_run();
}
function storage_run()
{
    level endon( #"game_ended" );
    level utility::flag_wait_all( "StartGameTypeCallbackFinished", "zombie_perks_init_complete" );
    if ( !level.zombie_perks_in_use ) { setdvar( @"vega_storage_status", "off_no_perks" ); return; }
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
            if ( istrue( level.ve_bank ) && !isdefined( level.vs_stations[0] ) ) storage_place( 0 );
            if ( istrue( level.ve_locker ) && !isdefined( level.vs_stations[1] ) ) storage_place( 1 );
            if ( !istrue( level.vs_status_on ) && ( isdefined( level.vs_stations[0] ) || isdefined( level.vs_stations[1] ) ) )
            { level.vs_status_on = 1; setdvar( @"vega_storage_status", "on" ); }
            if ( isdefined( level.vs_stations[0] ) )
            { if ( istrue( level.ve_bank ) ) level.vs_stations[0] show(); else level.vs_stations[0] hide(); }
            if ( isdefined( level.vs_stations[1] ) )
            { if ( istrue( level.ve_locker ) ) level.vs_stations[1] show(); else level.vs_stations[1] hide(); }
        }
        wait 1;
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
    if ( !isdefined( level.vs_model ) ) return;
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
}
function storage_notice( text )
{
    self.vs_notice = 0;
    foreach ( index, known in level.vs_notice_texts )
        if ( known == text ) self.vs_notice = index;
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
        wait 0.05;
        self.vs_use_now = self usebuttonpressed();
        self.vs_pressed = self.vs_use_now && !istrue( self.vs_was_use );
        self.vs_was_use = self.vs_use_now;
        self.vs_station = -1;
        if ( isalive( self ) && !istrue( self.inlaststand ) )
        {
            if ( istrue( level.ve_bank ) && isdefined( level.vs_stations[0] ) && distance(self.origin, level.vs_stations[0].origin) < 100 ) self.vs_station = 0;
            if ( istrue( level.ve_locker ) && isdefined( level.vs_stations[1] ) && distance(self.origin, level.vs_stations[1].origin) < 100 ) self.vs_station = 1;
        }

        if ( self.vs_station == 0 && self.vs_pressed )
        {
            if ( self adsbuttonpressed() ) self storage_bank( 1, 1000 );
            else self storage_bank( 0, 1000 );
        }
        if ( self.vs_station == 1 && self.vs_pressed && gettime() >= (self.vs_next ?? 0) )
        {
            self.vs_next = gettime() + 1000;
            self storage_locker();
        }
        if ( gettime() < (self.vs_notice_until ?? 0) ) self.vs_omni = 6 + 16 * self.vs_notice;
        else if ( self.vs_station == 0 ) self.vs_omni = 3 + 16 * self.vs_balance;
        else if ( self.vs_station == 1 ) self.vs_omni = self.vs_saved == "" ? 4 : 5;
        else self.vs_omni = 0;

        if ( !( self.vs_saved === self.vs_pub_last ) )
        {
            self.vs_pub_last = self.vs_saved;
            self.vs_pub_name = "";
            self.vs_pub_tok = self.vs_saved != "" ? strtok( self.vs_saved, "|" ) : [];
            if ( self.vs_pub_tok.size > 0 ) self.vs_pub_tok = strtok( self.vs_pub_tok[ 0 ], "+" );
            if ( self.vs_pub_tok.size > 0 ) self.vs_pub_name = self.vs_pub_tok[ 0 ];
            if ( self ishost() || level.players.size == 1 ) setdvar( @"vega_locker_weapon", self.vs_pub_name );
            else self setclientdvar( @"vega_locker_weapon", self.vs_pub_name );
        }
    }
}

function storage_bank( withdraw, amount )
{
    if ( withdraw )
    {
        if ( self.vs_balance < amount ) { self storage_notice("BANK: Not enough stored Essence"); return; }
        if ( ( self currency::get_currency_amount(#"essence") ?? 0 ) + amount > 999999 ) { self storage_notice("BANK: Essence at maximum; nothing changed"); return; }
        if ( !self storage_commit( "_bank", "" + ( self.vs_balance - amount ) ) ) { self storage_notice("BANK: Could not save; nothing changed"); return; }
        self.vs_balance -= amount;
        self currency::add_currency_amount(#"essence", amount, #"vega_bank");
        self storage_notice("BANK: Withdrew " + amount + " Essence");
    }
    else
    {
        if ( self.vs_balance + amount > 250000 ) { self storage_notice("BANK: Full"); return; }
        if ( !self currency::attempt_purchase(#"essence",amount,1,undefined,#"perk") ) { self storage_notice("BANK: You need " + amount + " Essence"); return; }
        if ( !self storage_commit( "_bank", "" + ( self.vs_balance + amount ) ) )
        {
            self currency::add_currency_amount(#"essence", amount, #"vega_bank");
            self storage_notice("BANK: Could not save; Essence returned");
            return;
        }
        self.vs_balance += amount;
        self storage_notice("BANK: Deposited " + amount + " Essence");
    }
}
function storage_locker()
{
    if ( self adsbuttonpressed() ) { self storage_retrieve(); return; }
    if ( self.vs_saved != "" ) { self storage_notice("LOCKER: Retrieve the stored weapon first"); return; }
    self.vs_count = self storage_real_guns();
    self.vs_gun = self getcurrentweapon();
    if ( self.vs_count < 2 || !arraycontains(self.vs_real,self.vs_gun) )
    { self storage_notice("LOCKER: Keep another primary weapon before storing"); return; }
    self.vs_rarity = self item_weapon::function_fb81bd2fe070faa6(self.vs_gun) ?? 0;
    if ( self.vs_rarity > 5 || istrue(self.vs_gun.ismeleeweapon) || istrue(self.vs_gun.ismelee) ) { self storage_notice("LOCKER: Special and melee weapons cannot be stored"); return; }
    self.vs_pap = self pack_a_punch::function_4076e550fc9264d1(self.vs_gun) ?? 0;

    nengine_store_set("vega_storage",self.vs_key + "_wrar","" + self.vs_rarity);
    nengine_store_set("vega_storage",self.vs_key + "_wpap","" + self.vs_pap);
    nengine_store_set("vega_storage",self.vs_key + "_wclip","" + self getweaponammoclip(self.vs_gun));
    nengine_store_set("vega_storage",self.vs_key + "_wstock","" + self getweaponammostock(self.vs_gun));
    if ( !self storage_commit( "_weapon", getcompleteweaponname(self.vs_gun) ) ) { self storage_notice("LOCKER: Could not save; weapon kept"); return; }
    self.vs_saved = getcompleteweaponname(self.vs_gun);
    self takeweapon(self.vs_gun);
    foreach ( gun in self.vs_real ) if ( gun != self.vs_gun ) { self switchtoweaponimmediate(gun); break; }
    self storage_notice("LOCKER: Weapon stored for a later match");
}
function storage_real_guns()
{
    self.vs_real = [];
    foreach ( gun in self getweaponslistprimaries() )
    {
        if ( !isdefined(gun) || isnullweapon(gun) ) continue;
        if ( istrue(gun.ismeleeweapon) || istrue(gun.ismelee) ) continue;
        self.vs_real[self.vs_real.size] = gun;
    }
    return self.vs_real.size;
}
function storage_commit( suffix, value )
{
    self.vs_commit_key = self.vs_key + suffix;
    self.vs_commit_old = nengine_store_get( "vega_storage", self.vs_commit_key );
    nengine_store_set( "vega_storage", self.vs_commit_key, value );
    self.vs_check = nengine_store_get( "vega_storage", self.vs_commit_key );
    self.vs_check_ok = isdefined( self.vs_check ) && isstring( self.vs_check ) && self.vs_check == value;
    if ( !self.vs_check_ok && !isdefined( self.vs_check ) && isstring( value ) && value.size == 0 ) self.vs_check_ok = 1;
    if ( self.vs_check_ok )
    {
        self.vs_save_ok = nengine_store_save( "vega_storage", "accounts" );
        if ( !isdefined( self.vs_save_ok ) || self.vs_save_ok ) return 1;
    }
    if ( isdefined( self.vs_commit_old ) && isstring( self.vs_commit_old ) )
        nengine_store_set( "vega_storage", self.vs_commit_key, self.vs_commit_old );
    else
        nengine_store_set( "vega_storage", self.vs_commit_key, "" );
    return 0;
}

function storage_num( key, fallback, low, high )
{
    self.vs_num = nengine_store_get("vega_storage", key);
    if ( !isdefined(self.vs_num) || !isstring(self.vs_num) || self.vs_num == "" ) return fallback;
    return clamp( int(self.vs_num), low, high );
}
function storage_retrieve()
{
    if ( self.vs_saved == "" ) { self storage_notice("LOCKER: Empty"); return; }

    self.vs_parts = [ self.vs_saved ];
    self.vs_parts[1] = self storage_num(self.vs_key + "_wrar", 0, 0, 5);
    self.vs_parts[2] = self storage_num(self.vs_key + "_wpap", 0, 0, 4);
    self.vs_parts[3] = self storage_num(self.vs_key + "_wclip", -1, -1, 9999);
    self.vs_parts[4] = self storage_num(self.vs_key + "_wstock", -1, -1, 9999);
    self.vs_restore = makeweaponfromstring(self.vs_parts[0]);
    if ( !isdefined(self.vs_restore) || isnullweapon(self.vs_restore) ) { self storage_notice("LOCKER: Weapon unavailable on this map"); return; }
    if ( self hasweapon(self.vs_restore) ) { self storage_notice("LOCKER: You already carry this weapon"); return; }
    self loadweaponsforplayer([self.vs_restore],1);
    self.vs_wait = 0;
    while ( !self hasloadedviewweapons([self.vs_restore]) && self.vs_wait < 50 ) { wait 0.1; self.vs_wait = self.vs_wait + 1; }
    if ( !self hasloadedviewweapons([self.vs_restore]) || !isalive(self) || istrue(self.inlaststand) ) { self storage_notice("LOCKER: Retrieval cancelled; weapon remains stored"); return; }
    if ( self hasweapon(self.vs_restore) ) { self storage_notice("LOCKER: You already carry this weapon"); return; }
    self storage_real_guns();
    self.vs_replace = undefined;
    self.vs_inventory = self getweaponslistprimaries();
    self.vs_capacity = self item_weapon::function_21fb8b54da9c5825();
    if ( self.vs_inventory.size >= self.vs_capacity )
    {
        self.vs_held = self getcurrentweapon();
        if ( arraycontains(self.vs_real,self.vs_held) ) self.vs_replace = self.vs_held;
        else if ( self.vs_real.size > 0 ) self.vs_replace = self.vs_real[0];
    }
    if ( isdefined(self.vs_replace) )
    {
        self.vs_dropped = self item_weapon::items_weapon_removeweapon( { #dontgivefists:1, #weapon:self.vs_replace } );
        if ( !isdefined(self.vs_dropped) && self hasweapon(self.vs_replace) ) { self storage_notice("LOCKER: Retrieval cancelled; weapon remains stored"); return; }
    }
    self giveweapon(self.vs_restore);
    if ( !self hasweapon(self.vs_restore) ) { self storage_notice("LOCKER: Could not give weapon; still stored"); return; }
    self.vs_saved = "";
    nengine_store_set("vega_storage",self.vs_key + "_wrar","");
    nengine_store_set("vega_storage",self.vs_key + "_wpap","");
    nengine_store_set("vega_storage",self.vs_key + "_wclip","");
    nengine_store_set("vega_storage",self.vs_key + "_wstock","");
    self.vs_clear_ok = self storage_commit( "_weapon", "" );
    self switchtoweaponimmediate(self.vs_restore);
    self pack_a_punch::set_pap_level(self.vs_restore,int(self.vs_parts[2]),1);
    self item_weapon::function_40e1cbd0e1f47d1a(self.vs_restore,int(self.vs_parts[1]),1);

    if ( self.vs_parts[3] >= 0 ) self setweaponammoclip(self.vs_restore,self.vs_parts[3]);
    if ( self.vs_parts[4] >= 0 ) self setweaponammostock(self.vs_restore,self.vs_parts[4]);
    if ( !self.vs_clear_ok ) self storage_notice("LOCKER: Weapon retrieved, but the locker could not be saved");
    else self storage_notice("LOCKER: Weapon retrieved");
}
