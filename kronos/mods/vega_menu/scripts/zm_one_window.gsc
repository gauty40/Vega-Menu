#using scripts\common\utility;
#using scripts\common\callbacks;
#using scripts\common\values;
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
#using scripts\mp\zm\systems\zm_quest;
#using scripts\mp\zm\systems\agent_manager;
#using scripts\mp\zm\systems\zm_loot_buddy_chompy;
#using scripts\mp\zm\systems\zm_store_chompy;
#using scripts\mp\ammo_cache;
#using scripts\mp\zm\systems\zm_round_accelerant;
#using scripts\common\vote_system_shared;
#using scripts\mp\currency;
#using scripts\mp\common\perks\zombie\zombie_perks;
#using scripts\mp\doorbuy;
#using scripts\mp\outofbounds;
#namespace zm_one_window;

// OWC_VARIANT_DATA_BEGIN:dravakars_mountain
function owc_register_dravakars_mountain()
{
    if ( !isdefined( level.owc_variants ) ) level.owc_variants = [];
    level.owc_vd = spawnstruct();
    level.owc_vd.map = "zm_sat_locust";
    level.owc_vd.center = ( -36400, -1088, 4841 );
    level.owc_vd.ps = ( 9136, 25888, 4841 );
    level.owc_vd.psyaw = 0;
    level.owc_vd.wall = "scriptable:sat_zm_locust_door_blocker";
    level.owc_vd.corridor = 1;
    level.owc_vd.ncfd = 0;
    level.owc_vd.floor = 1;
    level.owc_vd.schedule = 1;
    level.owc_vd.nodoors = 0;
    level.owc_vd.opendoors = 0;
    level.owc_vd.nooob = 0;
    level.owc_vd.tpwait = 3;
    level.owc_vd.measure = [ "decor_rebirth_island_document_01", "sat_zm_actor_dewey_02", "sat_zm_constellation_evan", "sat_zm_constellation_evan_center", "sat_zm_effect_wisp", "sat_zm_pops_beam_end", "sat_zm_pops_beam_start", "sat_zm_prop_uther_arrow", "sat_zm_prop_william_wisp", "sat_zm_zombie_virgil_metabone_ping", "sat_zombie_virgil_totem_mouth", "tag_origin_woodrow_projectile", "vfx_mgl_crystal_tempest_shard_02_blue" ];
    level.owc_vd.zones = [];
    level.owc_vd.el = [];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "player", 9136, 25888, 4841, 0, 9136, 25888, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4615, 4866, 224, 0, 4524, 4848, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -60, 7355, 252, -173, -106, 7433, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 112, 2443, 39, 30, -378, 3249, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2366, 4872, 290, -90, 2381, 4904, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 3028, 6293, 290, -4, 3007, 6277, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2366, 4872, 290, -90, 2642, 3897, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1159, 5686, 354, 30, -1112, 5710, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 6540, 2433, 97, -11, 6435, 1433, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4733, 2820, 184, -90, 6089, 2453, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4279, 7037, 340, 135, 4300, 7056, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -497, 4103, 161, -59, -422, 4148, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1159, 5686, 354, 30, -1104, 4796, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4733, 2820, 184, -90, 4684, 2768, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1159, 5686, 354, 30, -1024, 6136, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 3378, 8087, 252, 7, 3420, 8009, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 5016, 3654, 241, 89, 4212, 3928, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 6540, 2433, 97, -11, 6596, 2422, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 5016, 3654, 241, 89, 5016, 3600, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4389, 228, 232, -90, 4338, 176, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1199, 4000, 184, -91, 1367, 5144, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 3342, 1749, 284, -89, 3376, 1744, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4996, 6638, 280, -90, 5228, 6888, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1199, 4000, 184, -91, 1192, 3990, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 5016, 3654, 241, 89, 4840, 4272, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 783, 6128, 302, -175, 796, 6132, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4996, 6638, 280, -90, 4944, 6596, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4389, 228, 232, -90, 5559, 978, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2872, 1046, 284, -179, 2880, 1012, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 4996, 6638, 280, -90, 4652, 6884, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -552, 6894, 328, -60, -547, 6900, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 112, 2443, 39, 30, 152, 2396, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 4944, 5700, 224, -150, 4944, 5700, "", 0, 0, 0, "specialty_z_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 3811, 403, 158, -90, 3811, 403, "", 0, 0, 0, "specialty_quickrevive", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 2508, 6168, 256, -125, 2508, 6168, "", 0, 0, 0, "specialty_juggernog", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -180, 2784, 112, 30, -180, 2784, "", 0, 0, 0, "specialty_speedcola", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 4252, 2286, 176, 152, 4252, 2286, "", 0, 0, 0, "specialty_staminup", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -746, 6681, 304, -20, -746, 6681, "", 0, 0, 0, "specialty_d_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1500, 7524, 522, 45, 1500, 7524, "", 0, 0, 0, "specialty_deadshot", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1505, 2142, 160, -115, 1505, 2142, "", 0, 0, 0, "specialty_m_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1205, 3613, -151, -150, 1205, 3613, "", 0, 0, 0, "specialty_phd_flopper", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 5880, 3928, 176, -180, 5880, 3928, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 6686, 2203, 102, -165, 6686, 2203, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 5710, 1737, 103, -14, 5710, 1737, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 874, 7440, 466, 97, 874, 7440, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 8075, 2203, 104, -177, 8075, 2203, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 1532, 3526, 104, -180, 1532, 3526, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 1980, 772, 216, 49, 1980, 772, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 4388, 584, 224, 179, 4388, 584, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 9668, 26148, 4840, -172, 9668, 26148, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -802, 4959, 160, -59, -802, 4959, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 2378, 5230, 256, -90, 2378, 5230, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3961, 3822, 99, -103, 3961, 3822, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 4159, 6190, 222, -69, 4159, 6190, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "pap", 10260, 26100, 5057, -171, 10260, 26100, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "wunderfizz", 9642, 24861, 5243, -94, 9642, 24861, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "arsenal", 9024, 24112, 5218, 90, 9024, 24112, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "crafting", 9642, 27782, 5112, -160, 9642, 27782, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "box", 9281, 26708, 4957, 95, 9281, 26708, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "gobblegum", 9320, 25948, 4841, 0, 9320, 25948, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "rampage", 9228, 26336, 4871, 0, 9228, 26336, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "armor", 10084, 26856, 4982, -48, 10084, 26856, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_variants[ "owc_v_dravakars_mountain" ] ) ) level.owc_variants[ "owc_v_dravakars_mountain" ] = level.owc_vd;
}
// OWC_VARIANT_DATA_END:dravakars_mountain

// OWC_VARIANT_DATA_BEGIN:my_one_window_variant
function owc_register_my_one_window_variant()
{
    if ( !isdefined( level.owc_variants ) ) level.owc_variants = [];
    level.owc_vd = spawnstruct();
    level.owc_vd.map = "zm_sat_mantis";
    level.owc_vd.center = ( 78825, -31623, -121 );
    level.owc_vd.ps = ( 78825, -31623, -121 );
    level.owc_vd.psyaw = 0;
    level.owc_vd.wall = "big_crate_72x64";
    level.owc_vd.corridor = 1;
    level.owc_vd.ncfd = 0;
    level.owc_vd.floor = 1;
    level.owc_vd.schedule = 1;
    level.owc_vd.nodoors = 0;
    level.owc_vd.opendoors = 0;
    level.owc_vd.nooob = 0;
    level.owc_vd.tpwait = 10;
    level.owc_vd.measure = [ "accessory_locker_key_02", "(sat)veh9_mil_air_gunship_interior_for_lighting", "accessory_table_vintage_plate_metal", "big_crate_72x64", "cp_town_playground_swingset_part01", "decor_barrels_gameplay_flammable", "decor_christmas_gift_04_big", "decor_misc_props_01_bucket_metal", "decor_rebirth_island_document_01", "decor_suitcase_01", "door_wood_panels_six_02_right_zm_dyn", "eu_furniture_grandfather_clock_01", "fence_wood_planks_01_64", "food_meat_01", "jup_ball_fanshop_01", "jup_zm_ammo_mod_brainrot", "jup_zm_ammo_mod_cryofreeze", "jup_zm_ammo_mod_deadwire", "jup_zm_ammo_mod_lightmend", "jup_zm_ammo_mod_napalmburst", "jup_zm_ammo_mod_shadowrift", "jup_zm_ammo_mod_shatterblast", "jup_zm_crystal_rarity_small_epic", "jup_zm_crystal_rarity_small_legendary", "jup_zm_crystal_rarity_small_rare", "jup_zm_heart_seed_solid", "jup_zm_relic_hunt_collar", "jup_zm_tube_essence_01", "jup_zm_wrench_epic", "kitchen_cookware_pan_01", "military_cp_crafting_crate_metal", "offhand_sat_vm_zmb_wand", "offhand_sat_vm_zmb_wand_wiley_fox", "offhand_sat_wm_zmb_perk_mystery_can", "offhand_t10_vm_zmb_perk_juggernog_can", "offhand_t10_vm_zmb_wand_aether_shroud", "offhand_t10_vm_zmb_wand_dog_fox", "offhand_t10_vm_zmb_wand_energy_mine", "offhand_t10_vm_zmb_wand_frenzied_guard", "offhand_t10_vm_zmb_wand_frost_blast", "offhand_t10_vm_zmb_wand_healing_aura", "offhand_t10_vm_zmb_wand_mary_paris", "offhand_t10_vm_zmb_wand_tesla_storm", "offhand_t10_vm_zmb_wand_toxic_growth", "p7_skulls_bones_arm_lower", "player32x32x256", "prop_sat_pi_orion_richtofen", "prop_sat_sm_otter_maya", "prop_wpn_sat_vm_ww_raygun", "sat_foliage_tree_aleppopine_small_10w_01", "sat_foliage_tree_bonsai_large_zm", "sat_sfh_furniture_upright_piano_wood_01_fxanim", "sat_vm_ww_mantis_pap_static", "sat_vm_ww_mantis_rec_static", "sat_vm_ww_mantis_sundergat_static", "sat_zm_ammo_mod_fireworks", "sat_zm_antique_music_box", "sat_zm_antique_music_box_fxanim", "sat_zm_black_ichor_dome", "sat_zm_chalk_buy_ar_condor", "sat_zm_chalk_buy_ar_eagle_uncommon", "sat_zm_chalk_buy_dm_oman_epic", "sat_zm_chalk_stick", "sat_zm_chalk_stick_fxanim", "sat_zm_d_b", "sat_zm_doomsday_support_clock_hour", "sat_zm_doomsday_support_clock_minute", "sat_zm_door_garage_wood_burnt_01_dyn", "sat_zm_door_garage_wood_burnt_02_dyn", "sat_zm_door_nuclear_blast_metal_01", "sat_zm_door_wood_burnt_01_dyn", "sat_zm_fireplace_stone_dmg_01_fxanim", "sat_zm_gameplay_twins_collision_proxy", "sat_zm_h_col", "sat_zm_headgear_headphones", "sat_zm_ichor_wall_01", "sat_zm_ichor_wall_02", "sat_zm_ichor_wall_03", "sat_zm_intel_mantis_doc_05", "sat_zm_intel_mantis_doc_06", "sat_zm_intel_mantis_doc_07", "sat_zm_intel_mantis_doc_08", "sat_zm_irradiated_seeds_packet", "sat_zm_machine_weapon_crafting_table_fxanim", "sat_zm_mantis_papq_knot", "sat_zm_methone_ranged_attack_model", "sat_zm_monkey_cymbals_fxanim", "sat_zm_music_sheet_fxnaim", "sat_zm_mystery_box", "sat_zm_pap_clean_body", "sat_zm_pap_clean_bottom_gears", "sat_zm_pap_clean_panel", "sat_zm_pap_clean_top_gears", "sat_zm_relic_system_01_ingame_fxanim", "sat_zm_school_bus_debri_burnt_01", "sat_zm_sealant_canister_close", "sat_zm_signage_graphic_chalk_drawing_01", "sat_zm_signage_graphic_chalk_drawing_02", "sat_zm_signage_graphic_chalk_drawing_03", "sat_zm_signage_graphic_chalk_drawing_04", "sat_zm_tb_cm", "sat_zm_town_playground_swingset_01_fxanim", "sat_zm_toy_chest_fxanim", "sat_zm_toy_chest_wallbuy_01", "sat_zm_toy_chest_wallbuy_01_noems", "sat_zm_toy_chest_wallbuy_02", "sat_zm_toy_chest_wallbuy_02_noems", "sat_zm_toy_chest_wallbuy_03", "sat_zm_toy_chest_wallbuy_03_noems", "sat_zm_toy_chest_wallbuy_04", "sat_zm_toy_chest_wallbuy_05", "sat_zm_truck_semi_debri_burnt_01", "sat_zm_vials_flask_ammomod_brainrot", "sat_zm_vials_flask_ammomod_cryofreeze", "sat_zm_vials_flask_ammomod_deadwire", "sat_zm_vials_flask_ammomod_fireworks", "sat_zm_vials_flask_ammomod_lightmend", "sat_zm_vials_flask_ammomod_napalmburst", "sat_zm_vials_flask_ammomod_shadowvortex", "sat_zm_vials_flask_ammomod_shatterblast", "sat_zm_vials_flask_perk_a_mod", "sat_zm_vials_flask_perk_d_mod", "sat_zm_vials_flask_perk_deadshot", "sat_zm_vials_flask_perk_death_perception", "sat_zm_vials_flask_perk_elemental_pop", "sat_zm_vials_flask_perk_juggernog", "sat_zm_vials_flask_perk_m_mod", "sat_zm_vials_flask_perk_phd_flopper", "sat_zm_vials_flask_perk_quickrevive", "sat_zm_vials_flask_perk_speedcola", "sat_zm_vials_flask_perk_staminup", "sat_zm_vials_flask_perk_w_mod", "sat_zm_vials_flask_perk_y_mod", "sat_zm_vials_flask_super_aether_shroud", "sat_zm_vials_flask_super_bunny", "sat_zm_vials_flask_super_dark_flare", "sat_zm_vials_flask_super_energy_mine", "sat_zm_vials_flask_super_frenzied_guard", "sat_zm_vials_flask_super_frost_blast", "sat_zm_vials_flask_super_healing_aura", "sat_zm_vials_flask_super_tesla_storm", "sat_zm_vials_flask_super_toxic_growth", "sat_zm_zombie_aeon_flame_tornado", "t10_ava_signage_board_document_sheet_01", "t10_barrier_concrete_t_wall_01_full", "t10_decor_mannequin_female_clothing_01_full", "t10_decor_mannequin_male_clothing_01_full", "t10_food_market_goods_raw_meat_04", "t10_signage_wood_welcome_wheel", "t10_tableware_cutlery_fork_dinner_01_silver", "t10_zm_gameplay_collision_07", "t10_zm_gore_organs_pile_11", "t10_zm_junk_parts_pile", "t10_zm_lost_key_model", "t10_zm_ltgd_machine_full_fxanim", "t10_zm_power_up_armor_vest_01_half_size", "t10_zm_power_up_bonus_points_half_size", "t10_zm_power_up_double_points_half_size", "t10_zm_power_up_full_power_half_size", "t10_zm_power_up_insta_kill_half_size", "t10_zm_power_up_max_ammo_half_size", "t10_zm_power_up_nuke_half_size", "t10_zm_power_up_perk_can_half_size", "tag_origin_aeon_weakpoint", "tag_origin_mantis_boss_black_ichor_ball", "tag_origin_mantis_boss_black_ichor_puddle", "tag_origin_mantis_boss_death_energy", "tag_origin_mantis_boss_spirit", "toy_stuffed_animal_bunny_dmg_01", "uk_automotive_car_battery_01", "uk_foliage_plant_potted_fern_01_hanging", "veh_sat_civ_nt7_school_bus_stop_base_dst", "veh_sat_civ_nt7_school_bus_stop_sign_dst", "veh_sat_civ_nt7_school_bus_wheel_hub_left_dst_dyn", "veh_sat_civ_nt7_school_bus_wheel_hub_right_dst_dyn", "veh_sat_civ_nt7_school_bus_windows_broken_aband", "veh_sat_civ_nt7_truck_semi_door_left_dst_dyn", "veh_sat_civ_nt7_truck_semi_door_right_dst_dyn", "veh_sat_civ_nt7_truck_semi_wheel_dual_dst_dyn", "veh_sat_civ_nt7_truck_semi_wheel_dual_shred_dst_dyn", "veh_sat_civ_nt7_truck_semi_wheel_single_dst_dyn", "veh_sat_civ_nt7_truck_semi_wheel_single_shred_dst_dyn", "veh_sat_mantis_truck_base", "veh_sat_zm_truck_mil_us_truck_large_dst_fxanim", "veh_sat_zm_truck_mil_us_truck_large_fxanim", "veh_t10_civ_nt7_school_bus_seats_full_aband_dyn", "vest_prototype_nophys", "vest_prototype_nophys_gold", "wpn_sat_wm_ww_mantis_prop", "wpn_sat_wm_ww_mantis_upgrade_prop", "x1_rcxd_controller_01", "zm_sat_mantis_golf_powerup_ee_ball_01" ];
    level.owc_vd.zones = [];
    level.owc_vd.el = [];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "chompy", 55424, -31456, -121, 0, 55424, -31456, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "model", 55536, -31456, -92, 35, 55536, -31456, "decor_christmas_gift_04_big", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 55472, -31360, -121, 0, -1, 1, "accessory_locker_key_02", 1, 1, 0, "", "", 1, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 77856, -30583, 29, -141, 77780, -30330, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78282, -31019, -56, 0, 78282, -31019, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55321, -30583, 28, 178, 55252, -30330, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55903, -31790, -126, -28, 56266, -31476, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78459, -30852, -55, 0, 78459, -30852, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78430, -31791, -126, -32, 78764, -31474, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78090, -30187, -125, -65, 77723, -30432, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78400, -31091, -56, 0, 78400, -31091, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55555, -30172, -125, -65, 55191, -30425, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78543, -31607, 25, 72, 78858, -31587, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55114, -30542, -121, -65, 54997, -30472, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 56016, -31616, 33, 41, 56330, -31587, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55847, -30974, -55, 0, 55847, -30974, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 77641, -30540, -122, -65, 77525, -30472, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 55518, -30970, -133, 59, 55518, -30970, "", 0, 0, 0, "specialty_quickrevive", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 77863, -30309, -121, -67, 77863, -30309, "", 0, 0, 0, "specialty_phd_flopper", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 54499, -29663, -125, -63, 54499, -29663, "", 0, 0, 0, "specialty_w_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 57082, -32530, -126, 98, 57082, -32530, "", 0, 0, 0, "specialty_y_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 56334, -31539, 15, -75, 56334, -31539, "", 0, 0, 0, "specialty_z_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 76118, -31529, -124, -45, 76118, -31529, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 55168, -30407, 15, 24, 55168, -30407, "", 0, 0, 0, "specialty_death_perception", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 79609, -32530, -125, 114, 79609, -32530, "", 0, 0, 0, "specialty_m_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 78051, -30968, -134, 57, 78051, -30968, "", 0, 0, 0, "specialty_juggernog", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 78853, -31485, -121, -119, 78853, -31485, "", 0, 0, 0, "specialty_deadshot", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 77526, -29318, -128, -66, 77526, -29318, "", 0, 0, 0, "specialty_speedcola", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 53576, -31524, -124, -45, 53576, -31524, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 77421, -29482, -128, 24, 77421, -29482, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 55623, -31376, -134, -120, 55623, -31376, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 54891, -29484, -129, 22, 54891, -29484, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 77233, -32463, -123, 134, 77233, -32463, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 56751, -32366, -127, 60, 56751, -32366, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 79287, -32370, -128, 60, 79287, -32370, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 54882, -32420, -125, 89, 54882, -32420, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 78152, -31378, -134, -120, 78152, -31378, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_variants[ "owc_v_my_one_window_variant" ] ) ) level.owc_variants[ "owc_v_my_one_window_variant" ] = level.owc_vd;
}
// OWC_VARIANT_DATA_END:my_one_window_variant

// OWC_VARIANT_DATA_BEGIN:rex_owc
function owc_register_rex_owc()
{
    if ( !isdefined( level.owc_variants ) ) level.owc_variants = [];
    level.owc_vd = spawnstruct();
    level.owc_vd.map = "zm_sat_scarab";
    level.owc_vd.center = ( 29430, -29535, 2120 );
    level.owc_vd.ps = ( 29936, -29484, 2120 );
    level.owc_vd.psyaw = 90;
    level.owc_vd.wall = "sat_scarab_zm_temple_barrier_group_02";
    level.owc_vd.corridor = 0;
    level.owc_vd.ncfd = 0;
    level.owc_vd.floor = 1;
    level.owc_vd.schedule = 1;
    level.owc_vd.nodoors = 0;
    level.owc_vd.opendoors = 0;
    level.owc_vd.nooob = 0;
    level.owc_vd.tpwait = 5;
    level.owc_vd.measure = [ "player32x32x256", "sat_neptune_armor_piece_ping", "sat_zm_scarab_pedestal_clip", "sat_zombie_neptune_trail", "t10_debris_rusty_metal_lock_01", "t10_zm_gramophone_record", "tag_origin_weyward_wipe_attack", "veh_sat_wc_truck_pluto_tedd_attach_nodraw", "veh_sat_wc_truck_pluto_turret_attach_nodraw", "xmodel_ww_scarab_cyclone" ];
    level.owc_vd.zones = [];
    level.owc_vd.el = [];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "player", 29936, -29484, 2120, 90, 29936, -29484, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 28985, -29782, 2120, 90, 28985, -29782, "", 0, 0, 0, "specialty_juggernog", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29144, -29783, 2120, 88, 29144, -29783, "", 0, 0, 0, "specialty_quickrevive", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29219, -29779, 2120, 89, 29219, -29779, "", 0, 0, 0, "specialty_speedcola", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 28839, -29635, 2120, 0, 28839, -29635, "", 0, 0, 0, "specialty_staminup", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 28848, -29504, 2120, 0, 28848, -29504, "", 0, 0, 0, "specialty_deadshot", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 28848, -29440, 2120, 0, 28848, -29440, "", 0, 0, 0, "specialty_elemental_pop", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 28944, -29424, 2120, -90, 28944, -29424, "", 0, 0, 0, "specialty_phd_flopper", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29008, -29424, 2120, -90, 29008, -29424, "", 0, 0, 0, "specialty_death_perception", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29136, -29440, 2120, -88, 29136, -29440, "", 0, 0, 0, "specialty_vulture_aid", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29344, -29440, 2120, -92, 29344, -29440, "", 0, 0, 0, "specialty_m_mod", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29600, -29782, 2120, 90, 29600, -29782, "", 0, 0, 0, "specialty_d_mod", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29655, -29782, 2120, 90, 29655, -29782, "", 0, 0, 0, "specialty_w_mod", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29709, -29782, 2120, 89, 29709, -29782, "", 0, 0, 0, "specialty_y_mod", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 29876, -29782, 2120, 88, 29876, -29782, "", 0, 0, 0, "specialty_z_mod", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "gobblegum", 29072, -29440, 2120, -90, 29072, -29440, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "armor", 29248, -29424, 2120, 0, 29248, -29424, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "box", 29600, -29440, 2120, 180, 29600, -29440, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "rampage", 29733, -29558, 2120, 4, 29733, -29558, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 29689, -27109, 2201, -96, 29689, -27109, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30096, -28640, 2120, 0, -1, 1, "sat_zm_huge_damage_wall_01", 1, 1, 0, "", "", 1, 150, 25, 150, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 28672, -28608, 2120, 0, -1, 1, "sat_zm_huge_damage_wall_04", 1, 1, 0, "", "", 1, 150, 10, 150, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29696, -29376, 2105, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29476, -29376, 2105, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29248, -29376, 2105, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29024, -29376, 2105, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 28800, -29376, 2105, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29696, -29376, 2300, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29468, -29376, 2300, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29248, -29376, 2300, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29024, -29376, 2300, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 28800, -29376, 2300, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 29931, -28996, 2108, -90, 29931, -28996, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29808, -29252, 2230, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29808, -29260, 2075, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29808, -29044, 2075, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29808, -29044, 2230, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30004, -29040, 2380, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29884, -29260, 2380, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29928, -28952, 2230, 0, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30048, -29260, 2079, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30048, -29260, 2238, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30048, -29048, 2230, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30048, -29048, 2075, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29928, -28952, 2075, 0, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29876, -29044, 2380, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30000, -29260, 2380, 90, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29924, -29376, 2260, -180, -1, 1, "sat_zm_rock_sliding_door", 1, 1, 0, "", "", 2, 229, 28, 162, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_variants[ "owc_v_rex_owc" ] ) ) level.owc_variants[ "owc_v_rex_owc" ] = level.owc_vd;
}
// OWC_VARIANT_DATA_END:rex_owc

// OWC_VARIANT_DATA_BEGIN:yellow_house_owc
function owc_register_yellow_house_owc()
{
    if ( !isdefined( level.owc_variants ) ) level.owc_variants = [];
    level.owc_vd = spawnstruct();
    level.owc_vd.map = "zm_sat_mantis";
    level.owc_vd.center = ( 78272, -30576, -121 );
    level.owc_vd.ps = ( 78960, -31680, 15 );
    level.owc_vd.psyaw = 150;
    level.owc_vd.wall = "zm_sat_mantis";
    level.owc_vd.corridor = 1;
    level.owc_vd.ncfd = 0;
    level.owc_vd.floor = 0;
    level.owc_vd.schedule = 1;
    level.owc_vd.nodoors = 0;
    level.owc_vd.opendoors = 1;
    level.owc_vd.nooob = 0;
    level.owc_vd.tpwait = 3;
    level.owc_vd.measure = [ "decor_rebirth_island_document_01", "player32x32x256", "sat_zm_chalk_stick", "sat_zm_chalk_stick_fxanim", "sat_zm_gameplay_twins_collision_proxy", "sat_zm_methone_ranged_attack_model", "sat_zm_music_sheet_fxnaim", "sat_zm_signage_graphic_chalk_drawing_01", "sat_zm_signage_graphic_chalk_drawing_02", "sat_zm_signage_graphic_chalk_drawing_03", "sat_zm_signage_graphic_chalk_drawing_04", "sat_zm_zombie_aeon_flame_tornado", "t10_zm_gameplay_collision_07", "tag_origin_aeon_weakpoint", "tag_origin_mantis_boss_black_ichor_ball", "tag_origin_mantis_boss_black_ichor_puddle", "tag_origin_mantis_boss_death_energy", "tag_origin_mantis_boss_spirit" ];
    level.owc_vd.zones = [];
    level.owc_vd.el = [];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 79023, -31832, -121, -120, -1, 1, "door_wood_panels_six_02_right_zm_dyn", 1, 1, 0, "", "", 1, 52, 7, 94, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 78536, -31532, -121, -120, -1, 1, "t10_barrier_concrete_t_wall_01_full", 1, 1, 0, "", "", 1, 100, 25, 92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 78490, -31588, 33, -120, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "player", 78960, -31680, 15, 150, 78960, -31680, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 78352, -31568, -121, 0, 78352, -31568, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 78504, -31564, 33, -120, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 55518, -30970, -133, 59, 55518, -30970, "", 0, 0, 0, "specialty_quickrevive", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 79615, -32527, -125, 97, 79615, -32527, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 76194, -31629, -124, -45, 76123, -31534, "", 0, 0, 0, "specialty_speedcola", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 54502, -29669, -125, -63, 54502, -29669, "", 0, 0, 0, "specialty_elemental_pop", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 78853, -31485, -121, -119, 78853, -31485, "", 0, 0, 0, "specialty_staminup", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 57082, -32530, -123, 98, 57082, -32530, "", 0, 0, 0, "specialty_w_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 78047, -30973, -134, 57, 78047, -30973, "", 0, 0, 1, "specialty_phd_flopper", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 77525, -29315, -128, -66, 77525, -29315, "", 0, 0, 0, "specialty_m_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 56328, -31529, 15, -75, 56328, -31529, "", 0, 0, 0, "specialty_d_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 55168, -30407, 15, 24, 55168, -30407, "", 0, 0, 0, "specialty_death_perception", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 77864, -30311, -121, -67, 77864, -30311, "", 0, 0, 0, "specialty_juggernog", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 79023, -31781, 15, 149, 53576, -31524, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 77421, -29482, -128, 24, 77421, -29482, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 55623, -31376, -134, -120, 55623, -31376, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 54891, -29484, -129, 22, 54891, -29484, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 77236, -32463, -123, 134, 77233, -32463, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 56751, -32366, -127, 60, 56751, -32366, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 79287, -32370, -128, 60, 79287, -32370, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 54882, -32420, -125, 89, 54882, -32420, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 78674, -31403, -121, -120, 78152, -31378, "", 0, 0, 0, "", "stock", 1, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 77856, -30583, 29, -141, 77780, -30330, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78282, -31019, -56, 0, 78282, -31019, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55321, -30583, 28, 178, 55252, -30330, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55903, -31790, -126, -28, 56266, -31476, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78459, -30852, -55, 0, 78459, -30852, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78430, -31791, -126, -32, 78764, -31474, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78090, -30187, -125, -65, 77723, -30432, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78400, -31091, -56, 0, 78400, -31091, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55555, -30172, -125, -65, 55191, -30425, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 78543, -31607, 25, 72, 78858, -31587, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55114, -30542, -121, -65, 54997, -30472, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 56016, -31616, 33, 41, 56330, -31587, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 55847, -30974, -55, 0, 55847, -30974, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 77641, -30540, -122, -65, 77525, -30472, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 76286, -31572, -124, -45, 76119, -31529, "", 0, 0, 0, "specialty_m_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 54503, -29671, -125, -63, 54503, -29671, "", 0, 0, 0, "specialty_speedcola", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 78051, -30968, -134, 57, 78051, -30968, "", 0, 0, 0, "specialty_juggernog", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 55162, -30410, 15, 24, 55162, -30410, "", 0, 0, 0, "specialty_phd_flopper", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 77523, -29312, -128, -66, 77523, -29312, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 56334, -31539, 15, -75, 56334, -31539, "", 0, 0, 0, "specialty_z_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 79615, -32520, -126, 97, 79615, -32520, "", 0, 0, 0, "specialty_y_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 78850, -31489, -121, -119, 78850, -31489, "", 0, 0, 0, "specialty_d_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 54501, -29667, -125, -63, 54501, -29667, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 79616, -32534, -125, 97, 79616, -32534, "", 0, 0, 0, "specialty_w_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 57081, -32525, -123, 98, 57081, -32525, "", 0, 0, 0, "specialty_elemental_pop", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 77528, -29321, -128, -66, 77528, -29321, "", 0, 0, 0, "specialty_y_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 78868, -31360, -130, -299, -1, 1, "", 1, 1, 0, "", "sat_zm_sat_scriptable_mantis_garage_door", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 79044, -31799, 15, -120, -1, 1, "door_wood_panels_six_02_right_zm_dyn", 1, 1, 0, "", "", 2, 52, 7, 94, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 79223, -31412, -121, -120, -1, 1, "door_wood_panels_six_02_right_zm_dyn", 1, 1, 0, "", "", 1, 52, 7, 94, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "pap", 78789, -31419, -131, -121, 78789, -31419, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "box", 78894, -31373, -121, -120, 78894, -31373, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "armor", 78820, -31532, 10, 60, 78820, -31532, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "crafting", 79175, -31341, -121, -121, 79175, -31341, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 79092, -31306, -121, -120, 79092, -31306, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "arsenal", 79025, -31275, -121, -120, 79025, -31275, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "wunderfizz", 78992, -31888, -121, -210, 78992, -31888, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "rampage", 79072, -31696, 24, 0, 79072, -31696, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 56495, -31832, -121, -120, -1, 1, "door_wood_panels_six_02_right_zm_dyn", 1, 1, 0, "", "", 1, 52, 7, 94, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 56008, -31532, -121, -120, -1, 1, "t10_barrier_concrete_t_wall_01_full", 1, 1, 0, "", "", 1, 100, 25, 92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 55962, -31588, 33, -120, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 55824, -31568, -121, 0, 55824, -31568, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 55976, -31564, 33, -120, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 56340, -31360, -130, -299, -1, 1, "", 1, 1, 0, "", "sat_zm_sat_scriptable_mantis_garage_door", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 56516, -31799, 15, -120, -1, 1, "door_wood_panels_six_02_right_zm_dyn", 1, 1, 0, "", "", 2, 52, 7, 94, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 56695, -31412, -121, -120, -1, 1, "door_wood_panels_six_02_right_zm_dyn", 1, 1, 0, "", "", 1, 52, 7, 94, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "pap", 56261, -31419, -131, -121, 56261, -31419, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "box", 56366, -31373, -121, -120, 56366, -31373, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "crafting", 56647, -31341, -121, -121, 56647, -31341, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 56564, -31306, -121, -120, 56564, -31306, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "arsenal", 56497, -31275, -121, -120, 56497, -31275, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "wunderfizz", 56464, -31888, -121, -210, 56464, -31888, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "rampage", 56544, -31696, 24, 0, 56544, -31696, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "gobblegum", 56256, -31684, -121, 149, 56256, -31684, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "gobblegum", 78783, -31685, -121, 148, 78783, -31685, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_variants[ "owc_my_variant" ] ) ) level.owc_variants[ "owc_my_variant" ] = level.owc_vd;
}
// OWC_VARIANT_DATA_END:yellow_house_owc

// OWC_VARIANT_DATA_BEGIN:test_map
function owc_register_test_map()
{
    if ( !isdefined( level.owc_variants ) ) level.owc_variants = [];
    level.owc_vd = spawnstruct();
    level.owc_vd.map = "zm_sat_scarab";
    level.owc_vd.center = ( 29430, -29535, 2120 );
    level.owc_vd.ps = ( 30576, 29856, 2160 );
    level.owc_vd.psyaw = 0;
    level.owc_vd.wall = "01::sat_zm_forge_engine_door_01";
    level.owc_vd.corridor = 1;
    level.owc_vd.ncfd = 0;
    level.owc_vd.floor = 1;
    level.owc_vd.schedule = 1;
    level.owc_vd.nodoors = 0;
    level.owc_vd.opendoors = 0;
    level.owc_vd.nooob = 0;
    level.owc_vd.tpwait = 10;
    level.owc_vd.measure = [ "player32x32x256", "sat_neptune_armor_piece_ping", "sat_zm_scarab_pedestal_clip", "sat_zombie_neptune_trail", "t10_debris_rusty_metal_lock_01", "t10_zm_gramophone_record", "tag_origin_weyward_wipe_attack", "veh_sat_wc_truck_pluto_tedd_attach_nodraw", "veh_sat_wc_truck_pluto_turret_attach_nodraw", "xmodel_ww_scarab_cyclone" ];
    level.owc_vd.zones = [];
    level.owc_vd.el = [];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -5982, -3138, 1488, 90, -3721, -3946, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -62, -3914, 1925, 8, -64, -3902, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 68, -3874, 1915, 8, 322, -4028, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1856, 1050, 1664, -44, -1939, 975, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -62, -3914, 1925, 8, -32, -4134, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1434, 596, 1542, -135, 1852, 1828, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1123, -1790, 1370, -179, 1136, -1728, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1434, 596, 1542, -135, 2660, 1008, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3928, -3840, 1487, 0, -3722, -3945, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 967, -154, 1346, -139, 984, -144, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 3592, 2738, 1636, 0, 3592, 2738, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -5512, -2480, 1488, 0, -6104, -1560, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3734, 2117, 1512, -135, -2931, 1957, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -4128, -3615, 1488, 90, -3837, -3968, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 2344, 2430, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2571, -1615, 1452, -180, 3868, -664, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1148, -1808, 1346, 36, -1198, -1764, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 3262, 1508, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -192, -3707, 1826, -169, -134, -3712, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -5512, -2480, 1488, 0, -5512, -2376, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2571, -1615, 1452, -180, 2572, -1728, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 2800, 1962, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 2830, 3250, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -814, -112, 1346, -53, -812, -100, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 68, -3874, 1915, 8, 96, -3886, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1434, 596, 1542, -135, 1444, 600, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3734, 2117, 1512, -135, -3784, 2067, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3734, 2117, 1512, -135, -2272, 3552, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3078, -2256, 1424, 0, -3088, -2368, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 4545, 943, 1643, -120, 4545, 943, "", 0, 0, 0, "specialty_phd_flopper", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 217, 3214, 1856, 0, 217, 3214, "", 0, 0, 0, "specialty_y_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 4373, -1098, 1499, -180, 4373, -1098, "", 0, 0, 0, "specialty_elemental_pop", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 422, -3750, 1731, -170, 422, -3750, "", 0, 0, 0, "specialty_quickrevive", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -5201, -2749, 1488, 46, -5201, -2749, "", 0, 0, 0, "specialty_d_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 2574, -2304, 1451, 118, 2574, -2304, "", 0, 0, 0, "specialty_w_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1, -163, 974, -90, 1, -163, "", 0, 0, 0, "specialty_deadshot", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1446, 164, 1448, -180, 1446, 164, "", 0, 0, 0, "specialty_speedcola", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -5094, 1220, 1660, -18, -5094, 1220, "", 0, 0, 0, "specialty_juggernog", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -2374, -2989, 1264, 46, -2374, -2989, "", 0, 0, 0, "specialty_staminup", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1706, 1950, 1902, -45, 1706, 1950, "", 0, 0, 0, "specialty_death_perception", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -957, 1160, 1640, -144, -957, 1160, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -3262, 3469, 1656, -45, -3262, 3469, "", 0, 0, 0, "specialty_z_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 30040, -29561, 2120, -180, 30040, -29561, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1, -151, 974, -90, 1, -151, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 33586, 28947, 1992, 148, 33586, 28947, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3978, 646, 1579, -45, 3978, 646, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -28470, 30124, 960, 41, -28470, 30124, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 29454, 27701, 1904, 64, 29454, 27701, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -1404, -1720, 1326, -89, -1404, -1720, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -4670, -1882, 1489, -90, -4670, -1882, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 2446, 858, 1694, 134, 2446, 858, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 28090, -27411, 2104, 0, 28090, -27411, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 28079, 28952, 1982, 34, 28079, 28952, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 867, -1439, 1311, -127, 867, -1439, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3502, -1043, 1307, 0, 3502, -1043, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31280, 29504, 1584, 114, 31280, 29504, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -2271, 1840, 1584, -135, -2271, 1840, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31283, 31863, 1584, -112, 31283, 31863, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3270, 2123, 2246, 78, 3270, 2123, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3420, 1968, 1685, 135, 3420, 1968, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31945, 27627, 2064, 110, 31945, 27627, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31290, -27445, 2104, -180, 31290, -27445, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -5076, 805, 1697, -64, -5076, 805, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 28842, -29561, 2120, 0, 28842, -29561, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 29413, -25993, 2012, 90, 29413, -25993, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -839, -832, 1150, 0, -839, -832, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 170, 4037, 1856, -90, 170, 4037, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "player", 30576, 29856, 2160, 0, 30576, 29856, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30640, 30384, 1471, 0, -1, 1, "ice::sat_zm_rock_rotate_pillar_middle", 1, 1, 0, "", "clip64x64x256", 2, 87, 87, 450, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30880, 30304, 2120, 0, -1, 1, "01::sat_zm_forge_engine_door_01", 1, 1, 0, "", "", 1, 164, 8, 174, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_variants[ "owc_v_test_map" ] ) ) level.owc_variants[ "owc_v_test_map" ] = level.owc_vd;
}
// OWC_VARIANT_DATA_END:test_map

// OWC_VARIANT_DATA_BEGIN:wardens_lair_v1_3
function owc_register_wardens_lair_v1_3()
{
    if ( getdvar( @"hash_dddf7dca1a52e591", "null" ) == "owc_v_wardens_lair_v1_3" )
    {
        if ( getdvar( @"vega_scarab_ee_forced", "0" ) != "1" ) { setdvar( @"vega_scarab_ee_prev", getdvar( @"enable_scarab_ee", "0" ) ); setdvar( @"vega_scarab_ee_forced", "1" ); }
        setdvar( @"vega_scarab_ee_poi", "owc_v_wardens_lair_v1_3" );
        setdvar( @"enable_scarab_ee", "1" );
    }
    if ( !isdefined( level.owc_variants ) ) level.owc_variants = [];
    level.owc_vd = spawnstruct();
    level.owc_vd.map = "zm_sat_scarab";
    level.owc_vd.center = ( 3600, 4657, 1520 );
    level.owc_vd.ps = ( 30768, 30560, 1520 );
    level.owc_vd.psyaw = 0;
    level.owc_vd.wall = "";
    level.owc_vd.corridor = 1;
    level.owc_vd.ncfd = 1;
    level.owc_vd.floor = 1;
    level.owc_vd.schedule = 1;
    level.owc_vd.nodoors = 0;
    level.owc_vd.opendoors = 0;
    level.owc_vd.nooob = 1;
    level.owc_vd.tpwait = 5;
    level.owc_vd.measure = [ "player32x32x256", "sat_neptune_armor_piece_ping", "sat_zm_scarab_pedestal_clip", "sat_zombie_neptune_trail", "t10_debris_rusty_metal_lock_01", "t10_zm_gramophone_record", "tag_origin_weyward_wipe_attack", "veh_sat_wc_truck_pluto_tedd_attach_nodraw", "veh_sat_wc_truck_pluto_turret_attach_nodraw", "xmodel_ww_scarab_cyclone" ];
    level.owc_vd.zones = [];
    level.owc_vd.el = [];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -5982, -3138, 1488, 90, -3721, -3946, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -62, -3914, 1925, 8, -64, -3902, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 68, -3874, 1915, 8, 322, -4028, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1856, 1050, 1664, -44, -1939, 975, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -62, -3914, 1925, 8, -32, -4134, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1434, 596, 1542, -135, 1852, 1828, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1123, -1790, 1370, -179, 1136, -1728, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1434, 596, 1542, -135, 2660, 1008, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3928, -3840, 1487, 0, -3722, -3945, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 967, -154, 1346, -139, 984, -144, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 3592, 2738, 1636, 0, 3592, 2738, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -5512, -2480, 1488, 0, -6104, -1560, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3734, 2117, 1512, -135, -2931, 1957, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -4128, -3615, 1488, 90, -3837, -3968, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 2344, 2430, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2571, -1615, 1452, -180, 3868, -664, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -1148, -1808, 1346, 36, -1198, -1764, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 3262, 1508, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -192, -3707, 1826, -169, -134, -3712, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -5512, -2480, 1488, 0, -5512, -2376, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2571, -1615, 1452, -180, 2572, -1728, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 2800, 1962, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 2796, 1958, 1638, -135, 2830, 3250, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -814, -112, 1346, -53, -812, -100, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 68, -3874, 1915, 8, 96, -3886, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", 1434, 596, 1542, -135, 1444, 600, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3734, 2117, 1512, -135, -3784, 2067, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3734, 2117, 1512, -135, -2272, 3552, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "door", -3078, -2256, 1424, 0, -3088, -2368, "", 0, 0, 0, "normal", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 4545, 943, 1643, -120, 4545, 943, "", 0, 0, 0, "specialty_phd_flopper", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 217, 3214, 1856, 0, 217, 3214, "", 0, 0, 0, "specialty_y_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 4373, -1098, 1499, -180, 4373, -1098, "", 0, 0, 0, "specialty_elemental_pop", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 422, -3750, 1731, -170, 422, -3750, "", 0, 0, 0, "specialty_quickrevive", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -5201, -2749, 1488, 46, -5201, -2749, "", 0, 0, 0, "specialty_d_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 2574, -2304, 1451, 118, 2574, -2304, "", 0, 0, 0, "specialty_w_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1, -163, 974, -90, 1, -163, "", 0, 0, 0, "specialty_deadshot", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1446, 164, 1448, -180, 1446, 164, "", 0, 0, 0, "specialty_speedcola", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -5094, 1220, 1660, -18, -5094, 1220, "", 0, 0, 0, "specialty_juggernog", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -2374, -2989, 1264, 46, -2374, -2989, "", 0, 0, 0, "specialty_staminup", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1706, 1950, 1902, -45, 1706, 1950, "", 0, 0, 0, "specialty_death_perception", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -957, 1160, 1640, -144, -957, 1160, "", 0, 0, 0, "specialty_vulture_aid", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", -3262, 3469, 1656, -45, -3262, 3469, "", 0, 0, 0, "specialty_z_mod", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 30040, -29561, 2120, -180, 30040, -29561, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 1, -151, 974, -90, 1, -151, "", 0, 0, 0, "?", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 33586, 28947, 1992, 148, 33586, 28947, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3978, 646, 1579, -45, 3978, 646, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -28470, 30124, 960, 41, -28470, 30124, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 29454, 27701, 1904, 64, 29454, 27701, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -1404, -1720, 1326, -89, -1404, -1720, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -4670, -1882, 1489, -90, -4670, -1882, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 2446, 858, 1694, 134, 2446, 858, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 28090, -27411, 2104, 0, 28090, -27411, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 28079, 28952, 1982, 34, 28079, 28952, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 867, -1439, 1311, -127, 867, -1439, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3502, -1043, 1307, 0, 3502, -1043, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31280, 29504, 1584, 114, 31280, 29504, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -2271, 1840, 1584, -135, -2271, 1840, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31283, 31863, 1584, -112, 31283, 31863, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3270, 2123, 2246, 78, 3270, 2123, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 3420, 1968, 1685, 135, 3420, 1968, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31945, 27627, 2064, 110, 31945, 27627, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 31290, -27445, 2104, -180, 31290, -27445, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -5076, 805, 1697, -64, -5076, 805, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 28842, -29561, 2120, 0, 28842, -29561, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 29413, -25993, 2012, 90, 29413, -25993, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", -839, -832, 1150, 0, -839, -832, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ammo", 170, 4037, 1856, -90, 170, 4037, "", 0, 0, 0, "", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31312, 29456, 219, 0, -1, 1, "", 1, 1, 0, "", "", 1, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "pap", 30798, 33979, 1789, -90, 30798, 33979, "c_sat_zmb_scarab_shadow_soul", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_vd.pfx ) ) level.owc_vd.pfx = [];
    level.owc_vd.pfx[ "30798,33979" ] = "vfx_t10_emotes_mtx_time_machine_portal";
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "wunderfizz", 31951, 30111, 1584, 154, 31951, 30111, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "rampage", 30302, 31893, 1561, -66, 30302, 31893, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "box", 29602, 31177, 1584, -120, 29602, 31177, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "arsenal", 29600, 30192, 1584, 21, 29600, 30192, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "crafting", 31976, 31177, 1584, -158, 31976, 31177, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30296, 29472, 1580, -22, -1, 1, "sat_zm_head_stone_floor_01", 1, 1, 0, "", "", 2, 71, 70, 8, -8, -96, 0, 0, 0, 1, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "armor", 30300, 29480, 1583, -202, 30300, 29480, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30816, 33568, 1758, 0, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30892, 33576, 1758, 15, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30704, 33584, 1758, -15, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30816, 34500, 1758, -180, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30928, 34484, 1758, 165, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31008, 33624, 1758, 30, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31108, 33700, 1758, 45, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31184, 33800, 1758, 60, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31232, 33916, 1758, 75, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31248, 34040, 1758, 90, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30752, 34492, 1758, -165, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30636, 34444, 1758, -150, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30536, 34368, 1758, -135, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30460, 34268, 1758, -120, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30412, 34152, 1758, -105, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30396, 34028, 1758, -90, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30416, 33912, 1758, -75, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30464, 33796, 1758, -60, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30540, 33696, 1758, -45, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30640, 33620, 1758, -30, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30756, 33572, 1758, -15, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30880, 33556, 1758, 0, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31232, 34160, 1758, 105, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31184, 34276, 1758, 120, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31108, 34376, 1758, 135, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31008, 34452, 1758, 150, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30892, 34500, 1758, 165, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30768, 34516, 1758, -180, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30868, 34064, 1789, -90, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30740, 34068, 1789, -90, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30804, 34124, 1789, -180, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30804, 34004, 1789, -180, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "special_spawn", 30816, 30480, 1530, 0, 30816, 30480, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 30192, 29952, 1520, 0, 30192, 29952, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 31536, 30000, 1520, 135, 31536, 30000, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 31632, 31136, 1520, -150, 31632, 31136, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 30096, 31296, 1520, -45, 30096, 31296, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 30784, 31344, 1520, -90, 30784, 31344, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 30080, 30656, 1520, 0, 30080, 30656, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 31552, 30624, 1520, 180, 31552, 30624, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 30784, 29888, 1520, 90, 30784, 29888, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "spawn", 30560, 30560, 1520, 15, 30560, 30560, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.zones[ level.owc_vd.zones.size ] = [ 30272, 33408, 31536, 34672, 1616, 128, "notarget", 200, 0, 30272, 33408, 31536, 33408, 31536, 34672, 30272, 34672, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "anvil", 30784, 30768, 1520, 90, 30784, 30768, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.anvmet = 1;
    if ( !isdefined( level.owc_vd.eer ) ) level.owc_vd.eer = [];
    level.owc_vd.eer[ "anvil,30784,30768" ] = 1;
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31661, 30688, 1612, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31661, 30688, 1571, 0, -1, 1, "sat_zm_rock_rotate_pillar_middle_base", 1, 1, 0, "", "", 2, 103, 102, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31661, 30688, 1740, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29925, 30688, 1612, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29924, 30688, 1571, 0, -1, 1, "sat_zm_rock_rotate_pillar_middle_base", 1, 1, 0, "", "", 2, 103, 102, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 29925, 30688, 1740, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30800, 31552, 1571, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30800, 31555, 1530, 0, -1, 1, "sat_zm_rock_rotate_pillar_middle_base", 1, 1, 0, "", "", 1, 103, 102, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30800, 31551, 1699, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30800, 29821, 1571, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30800, 29824, 1530, 0, -1, 1, "sat_zm_rock_rotate_pillar_middle_base", 1, 1, 0, "", "", 1, 103, 102, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30800, 29821, 1699, 0, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.zones[ level.owc_vd.zones.size ] = [ 28808, 29336, 32120, 32616, 1296, 999, "lowgravity", 25, 0, 28808, 29336, 32120, 29336, 32120, 32616, 28808, 32616, 3, 3 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 31951, 30111, 1584, 154, 31951, 30111, "", 0, 0, 0, "t10_zm_machine_wunderfizz", "stock", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", -27300, -29056, 2120, 0, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30176, 30188, 1562, -12, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, -45, -90, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30172, 30070, 1571, 0, -1, 1, "sat_zm_rock_rotate_pillar_middle_base", 1, 1, 0, "", "", 2, 103, 102, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30176, 30348, 1562, 23, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, 45, -90, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "player", 30768, 30560, 1520, 0, 30768, 30560, "", 0, 0, 0, "", "", 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30176, 30508, 1562, -22, -1, 1, "sat_zm_rock_rotate_pillar_main", 1, 1, 0, "", "", 2, 71, 71, 133, 0, 0, 0, 0, 0, 0, -45, -90, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30784, 30688, 1520, 0, -1, 1, "sat_zm_rock_rotate_pillar_middle_base", 1, 1, 0, "", "", 2, 103, 102, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30784, 30688, 1520, 0, -1, 1, "ice::sat_zm_rock_rotate_pillar_middle", 1, 1, 0, "", "", 2, 87, 87, 450, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31238, 30044, 1650, 0, -1, 1, "sat_scarab_zm_float_platform_02", 1, 1, 0, "", "clip64x64x256", 2, 287, 266, 110, -3024, 2152, 0, 0, 0, 0, 0, 180, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_target", 28678, 28552, 2030, 0, 28678, 28552, "sat_zm_ztron_props_diamond_red", 0, 0, 0, "", "2", 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_place", 30800, 31600, 1540, 0, 30800, 31600, "", 0, 0, 0, "", "", 0, 0, 0, 0, "0 0 8", 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_target", 31780, 28704, 2933, 0, 31780, 28704, "sat_zm_ztron_props_diamond_red", 0, 0, 0, "", "1", 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_place", 30784, 30719, 1602, 90, 30784, 30719, "sat_zm_light_prism_crystal_rotation_fxanim", 0, 0, 0, "", "1", 0, 90, 270, 0, "25 0 0", 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_place", 30816, 30688, 1650, 0, 30816, 30688, "sat_zm_light_prism_crystal_rotation_fxanim", 0, 0, 0, "", "2", 0, 90, 180, 0, "25 0 0", 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_place", 30752, 30688, 1850, 180, 30752, 30688, "sat_zm_light_prism_crystal_rotation_fxanim", 0, 0, 0, "", "4", 0, 90, 0, 0, "25 0 0", 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_place", 30784, 30655, 1754, -90, 30784, 30655, "sat_zm_light_prism_crystal_rotation_fxanim", 0, 0, 0, "", "3", 0, 90, 90, 0, "25 0 0", 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_target", 28876, 34128, 1716, 0, 28876, 34128, "sat_zm_ztron_props_diamond_red", 0, 0, 0, "", "3", 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "ee_target", 31705, 35172, 2740, 0, 31705, 35172, "sat_zm_ztron_props_diamond_red", 0, 0, 0, "", "4", 0, 0, 0 ];
    level.owc_vd.zones[ level.owc_vd.zones.size ] = [ 30064, 33168, 31744, 34768, 1312, 999, "ee", 125, 0, 30064, 34768, 31744, 34768, 31744, 33168, 30064, 33168, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "boss_altar", 30704, 31888, 1568, -90, 30704, 31888, "sat_zm_ncfd_pedestal", 0, 0, 0, "phobos", "", 0, 0, 0 ];
    if ( !isdefined( level.owc_vd.eer ) ) level.owc_vd.eer = [];
    level.owc_vd.eer[ "boss_altar,30704,31888" ] = 1;
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "boss_spawn", 30752, 30368, 1520, 90, 30752, 30368, "", 0, 0, 0, "", "", 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "portal", 30792, 33616, 1787, 90, 30800, 31904, "scarab_phone_portal", 0, 0, 0, "", "", 0, 1560, -90, 1, 0, 0, "" ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "portal", 30800, 31904, 1560, -90, 30792, 33616, "exfil_booth_portal", 0, 0, 0, "", "", 0, 1787, 90, 1, 5, 5, "To the Throne~v_ui_icon_pap_white" ];
    if ( !isdefined( level.owc_vd.sfx ) ) level.owc_vd.sfx = [];
    level.owc_vd.sfx[ "portal,30800,31904" ] = "vfx_sat_exec_mtx_300_portal_spawn";
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "boss_altar", 30912, 31888, 1568, -90, 30912, 31888, "sat_zm_ncfd_pedestal", 0, 0, 0, "triton", "", 0, 0, 0 ];
    if ( !isdefined( level.owc_vd.eer ) ) level.owc_vd.eer = [];
    level.owc_vd.eer[ "boss_altar,30912,31888" ] = 1;
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "boss_altar", 30992, 31888, 1568, -90, 30992, 31888, "sat_zm_ncfd_pedestal", 0, 0, 0, "neptune", "", 0, 0, 0 ];
    if ( !isdefined( level.owc_vd.eer ) ) level.owc_vd.eer = [];
    level.owc_vd.eer[ "boss_altar,30992,31888" ] = 1;
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "boss_altar", 30624, 31888, 1568, -90, 30624, 31888, "sat_zm_ncfd_pedestal", 0, 0, 0, "weyward", "", 0, 0, 0 ];
    if ( !isdefined( level.owc_vd.eer ) ) level.owc_vd.eer = [];
    level.owc_vd.eer[ "boss_altar,30624,31888" ] = 1;
    level.owc_vd.zones[ level.owc_vd.zones.size ] = [ 30132, 30016, 30196, 30080, 1436, 999, "ee", 125, 0, 30132, 30080, 30196, 30080, 30196, 30016, 30132, 30016, 0, 0 ];
    level.owc_vd.zones[ level.owc_vd.zones.size ] = [ 29677, 31038, 30756, 31282, 1520, 128, "lowgravity", 125, 0, 29677, 31038, 30756, 31038, 30756, 31282, 29677, 31282, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30224, 31016, 1650, 0, -1, 1, "sat_scarab_zm_float_platform_02", 1, 1, 0, "", "clip64x64x256", 2, 287, 266, 110, -3024, 2152, 0, 0, 0, 0, 0, 180, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30220, 30907, 1638, 0, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30125, 30970, 1635, -75, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30232, 31118, 1631, 0, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30142, 31065, 1653, -120, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30317, 31056, 1625, 105, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 30300, 30959, 1643, 60, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31238, 30045, 1650, 0, -1, 1, "sat_scarab_zm_float_platform_02", 1, 1, 0, "", "clip64x64x256", 2, 287, 266, 110, -3024, 2152, 0, 0, 0, 0, 0, 180, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31234, 29936, 1638, 0, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31139, 29999, 1635, -75, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31246, 30147, 1631, 0, -1, 1, "", 1, 0, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31156, 30094, 1653, -120, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31331, 30085, 1625, 105, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "piece", 31314, 29988, 1643, 60, -1, 1, "", 1, 1, 0, "", "", 2, 128, 16, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ];
    level.owc_vd.el[ level.owc_vd.el.size ] = [ "perk", 30797, 30172, 1520, 0, 30797, 30172, "", 0, 0, 0, "specialty_juggernog", "", 0, 0, 0, 0, 0 ];
    if ( !isdefined( level.owc_variants[ "owc_v_wardens_lair_v1_3" ] ) ) level.owc_variants[ "owc_v_wardens_lair_v1_3" ] = level.owc_vd;
}
// OWC_VARIANT_DATA_END:wardens_lair_v1_3

autoexec owc_scarab_ee_restore()
{
    if ( getdvar( @"vega_scarab_ee_forced", "0" ) != "1" ) return;
    level.owc_seepoi = getdvar( @"hash_dddf7dca1a52e591", "null" );
    if ( level.owc_seepoi == getdvar( @"vega_scarab_ee_poi", "null" ) ) return;
    setdvar( @"enable_scarab_ee", getdvar( @"vega_scarab_ee_prev", "0" ) );
    setdvar( @"vega_scarab_ee_forced", "0" );
}

autoexec owc_init()
{
    // OWC_VARIANT_CALLS_BEGIN
    owc_register_dravakars_mountain();
    owc_register_my_one_window_variant();
    owc_register_rex_owc();
    owc_register_yellow_house_owc();
    owc_register_test_map();
    owc_register_wardens_lair_v1_3();
    // OWC_VARIANT_CALLS_END
    level thread owc_stock_dump();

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
    while ( getdvarint( @"owc_force", 0 ) == 0 && !owc_selected() ) wait 1;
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
    level.owc_clips = 0;
    level thread owc_main();
}

function owc_selected()
{
    if ( getdvarint( @"owc_force", 0 ) != 0 ) return true;
    level.owc_poi = getdvar( @"hash_dddf7dca1a52e591", "null" );
    level.owc_mapname = getdvar( "mapname" );
    if ( owc_variant_on() ) return true;
    if ( level.owc_poi == "one_window_challenge" && ( level.owc_mapname == "zm_sat_scarab" || getdvar( "ui_mapname" ) == "zm_sat_scarab" ) ) return true;
    return level.owc_poi == "owc_my_variant" && ( level.owc_mapname == "zm_sat_mantis" || getdvar( "ui_mapname" ) == "zm_sat_mantis" );
}

function owc_presets()
{
    level.owc_presets = [];

    level.owc_presets[ "zm_sat_scarab" ] = ( 29430, -29535, 2120 );
    level.owc_presets[ "zm_sat_mantis" ] = ( 78825, -31623, -32 );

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
    for ( self.owc_pw = 0; self.owc_pw < 120 && !( isdefined( level._custom_perks ) && isdefined( level._custom_perks[ self.script_noteworthy ] ) && isdefined( level.perk_machine_func ) ); self.owc_pw++ ) wait 0.5;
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
    if ( getdvarint( @"owc", 1 ) == 0 && !owc_variant_on() )
    {
        return;
    }
    while ( !isdefined( level.zone_spawn_locations ) || level.zone_spawn_locations.size == 0 || level.players.size == 0 )
    {
        wait 0.5;
    }
    level.owc_map = getdvar( @"g_mapname" );
    owc_presets();
    if ( owc_variant_on() )
    {
        level thread owc_hide_quest_hud();
        owc_build_variant();
        while ( true )
        {
            owc_variant_spawns();
            if ( isdefined( level.owc_box ) && getdvarint( @"owc_box_pin", 1 ) != 0 ) level.var_5542fc8f8eafa0c0 = 1;
            owc_apply();
            wait 1;
        }
    }
    if ( level.owc_map == "zm_sat_mantis" && getdvar( @"hash_dddf7dca1a52e591", "null" ) == "owc_my_variant" )
    {
        setdvar( @"owc_radius", "500" );
        setdvar( @"owc_sides", "8" );
        setdvar( @"owc_wall_layers", "2" );
        setdvar( @"owc_wall_step", "0" );
        setdvar( @"owc_wall_model", "sat_zm_ichor_wall_01" );
        setdvar( @"owc_wall_look", "sat_zm_ichor_wall_01" );
    }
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
    if ( isdefined( level.owc_built ) && level.owc_map == "zm_sat_mantis" && getdvar( @"hash_dddf7dca1a52e591", "null" ) == "owc_my_variant" ) owc_spawn_mantis_props();
}

function owc_spawn_mantis_props()
{
    if ( isdefined( level.owc_mantis_props_done ) ) return;
    level.owc_mantis_props_done = 1;

    level.owc_pap = spawnstruct();
    level.owc_pap.origin = level.owc_center + ( 0, 512, 0 );
    level.owc_pap.angles = ( 0, 0, 0 );
    level.owc_pap.script_start = 1;
    level.owc_pap pack_a_punch::init_pap_machine( undefined );

    level.owc_gum = spawnstruct();
    level.owc_gum.origin = level.owc_center + ( 128, 0, -32 );
    level.owc_gum.angles = ( 0, 0, 0 );
    level.owc_gum bgb_machine::function_9a3e81eb8357ad32( undefined );

    owc_spawn_box( level.owc_center + ( 0, 256, -32 ), 0 );
    owc_spawn_box( level.owc_center + ( -128, 0, -32 ), 0 );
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
    level.owc_built = 1;

    wait 0.1;
}
function owc_apply()
{
    if ( !isdefined( level.spawner_zone_map ) ) return;
    if ( ( !isdefined( level.owc_locs ) || level.owc_locs.size == 0 ) && ( !isdefined( level.owc_vspecial_by_zone ) || level.owc_vspecial_by_zone.size == 0 ) ) return;
    level.owc_keys = getarraykeys( level.spawner_zone_map );
    foreach ( key in level.owc_keys )
    {
        level.owc_apply_locs = isdefined( level.owc_locs ) ? arraycombine( [], level.owc_locs ) : [];
        if ( isdefined( level.owc_vspecial_by_zone ) && isdefined( level.owc_vspecial_by_zone[ key ] ) )
            level.owc_apply_locs = arraycombine( level.owc_apply_locs, level.owc_vspecial_by_zone[ key ] );
        level.spawner_zone_map[ key ] = level.owc_apply_locs;
    }
}

function owc_v_is_standard_spawn_subclass( subclass )
{
    return issubstr( subclass, "zombie_base" ) || issubstr( subclass, "zombie_parasite" ) || issubstr( subclass, "zombie_vermin" );
}

function owc_v_prepare_special_spawns()
{
    level.owc_vspecial_by_zone = [];
    level.owc_vspecial_counts = [];
    level.owc_vspecial_points = [];
    if ( !isdefined( level.zone_spawn_locations ) ) return;
    foreach ( e in level.owc_var.el )
    {
        if ( e[ 0 ] == "special_spawn" )
            level.owc_vspecial_points[ level.owc_vspecial_points.size ] = [ ( e[ 1 ], e[ 2 ], e[ 3 ] ), e[ 4 ] ];
    }
    if ( level.owc_vspecial_points.size == 0 ) return;
    foreach ( loc in level.zone_spawn_locations )
    {
        if ( !isdefined( loc ) || !isdefined( loc.ai_subclasses ) ) continue;
        level.owc_vspecial = false;
        foreach ( subclass in loc.ai_subclasses )
        {
            if ( !owc_v_is_standard_spawn_subclass( subclass ) ) { level.owc_vspecial = true; break; }
        }
        if ( !level.owc_vspecial ) continue;
        loc.owc_vspecial = 1;
        level.owc_vspecial_zone = isdefined( loc.zone_name ) ? loc.zone_name : "owc_special_default";
        if ( !isdefined( level.owc_vspecial_counts[ level.owc_vspecial_zone ] ) ) level.owc_vspecial_counts[ level.owc_vspecial_zone ] = 0;
        level.owc_vspecial_index = level.owc_vspecial_counts[ level.owc_vspecial_zone ] % level.owc_vspecial_points.size;
        loc.origin = level.owc_vspecial_points[ level.owc_vspecial_index ][ 0 ];
        loc.angles = ( 0, level.owc_vspecial_points[ level.owc_vspecial_index ][ 1 ], 0 );
        level.owc_vspecial_counts[ level.owc_vspecial_zone ]++;
        if ( !isdefined( level.owc_vspecial_by_zone[ level.owc_vspecial_zone ] ) ) level.owc_vspecial_by_zone[ level.owc_vspecial_zone ] = [];
        level.owc_vspecial_by_zone[ level.owc_vspecial_zone ][ level.owc_vspecial_by_zone[ level.owc_vspecial_zone ].size ] = loc;
    }
}

function owc_wall_models()
{
    if ( getdvar( @"owc_wall_model", "" ) != "" ) return [ getdvar( @"owc_wall_model", "" ) ];

    if ( level.owc_map == "zm_sat_mantis" ) return [ "sat_zm_ichor_wall_01", "sat_zm_ichor_wall_02", "sat_zm_ichor_wall_03", "t10_barrier_concrete_t_wall_01_full" ];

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
        level.owc_test delete();
        level.owc_mdlh = isdefined( level.owc_th ) && level.owc_th[ 2 ] > 1 ? level.owc_th : ( 125, 20, 96 );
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
        level.owc_test delete();
        level.owc_tried = level.owc_tried + ( level.owc_ok ? "+" : "-" );
        if ( level.owc_ok )
        {

            level.owc_mdlh = isdefined( level.owc_th ) && level.owc_th[ 2 ] > 1 ? level.owc_th : ( 125, 20, 96 );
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
    owc_pick_model();
    level.owc_wr = level.owc_radius_now;

    level.owc_step = getdvarint( @"owc_wall_step", 0 );
    if ( level.owc_step == 0 && isdefined( level.owc_mdlh ) ) level.owc_step = int( 2 * max( level.owc_mdlh[ 0 ], level.owc_mdlh[ 1 ] ) );
    if ( level.owc_step < 16 ) level.owc_step = 250;
    level.owc_clips = 0;

    level.owc_spawnfail = 0;
    level.owc_colpos = undefined;
    owc_clip_pick();

    level.owc_sides = getdvarint( @"owc_sides", 8 );
    if ( level.owc_sides < 3 ) level.owc_sides = 3;
    level.owc_gap_dir = vectortoangles( level.owc_window_pos - level.owc_center )[ 1 ];
    level.owc_gap_side = int( ( level.owc_gap_dir + 360 + 180 / level.owc_sides ) / ( 360 / level.owc_sides ) ) % level.owc_sides;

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
                continue;
            }

            level.owc_wall = spawn( "script_model", level.owc_pos );
            if ( !isdefined( level.owc_wall ) ) continue;
            level.owc_wall setmodel( getdvar( @"owc_wall_look", "sat_zm_huge_damage_wall_03" ) );
            level.owc_wall.angles = ( 0, level.owc_segyaw + 90 + getdvarint( @"owc_wall_yaw", 0 ), 0 );

            level.owc_wall notsolid();
            level.owc_walls[ level.owc_walls.size ] = level.owc_wall;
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
    if ( !isdefined( level.owc_cleanup_wb ) ) level.owc_cleanup_wb = [];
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
    foreach ( name in level.owc_armor_names )
    {
        level.owc_w = spawnstruct();
        level.owc_w.origin = level.owc_armor_pos + ( getdvarint( @"owc_armor_x", 0 ), getdvarint( @"owc_armor_y", 0 ), 48 + getdvarint( @"owc_armor_z", 0 ) );
        level.owc_w.angles = ( 0, level.owc_armor_yaw, 0 );
        level.owc_w.script_noteworthy = name;
        wallbuy::function_d925a3a846d30612( level.owc_w, undefined, name );
        if ( isdefined( level.owc_w.wallbuy_scriptable ) )
        {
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

function owc_rampage_ready()
{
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
}

function owc_spawn_rampage( pos, yaw )
{
    level.owc_rampage = spawnstruct();
    level.owc_rampage.zmo_copy = 1;
    level.owc_rampage.origin = pos;
    level.owc_rampage.angles = ( 0, yaw, 0 );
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

function owc_rampage_queue()
{
    level endon( #"game_ended" );
    if ( !isdefined( level._effect[ "rampage_inducer_despawn" ] ) )
    {
        setdvar( @"enable_rampage_inducer", 1 );
        zm_round_accelerant::init_round_accelerant();
    }
    utility::flag_wait( "scriptables_ready" );
    wait 5;
    level.owc_rqi = 0;
    if ( !isdefined( level.s_rampage ) || !isdefined( level.s_rampage.interact ) )
    {
        owc_rampage_own( level.owc_rq[ 0 ][ 0 ], level.owc_rq[ 0 ][ 1 ] );
        level.owc_rqi = 1;
    }
    owc_rampage_ready();
    if ( !isdefined( level.owc_rampage_source ) ) return;
    for ( ; level.owc_rqi < level.owc_rq.size; level.owc_rqi++ ) owc_spawn_rampage( level.owc_rq[ level.owc_rqi ][ 0 ], level.owc_rq[ level.owc_rqi ][ 1 ] );
    level.owc_rq_done = 1;
}

function owc_rampage_own( pos, yaw )
{
    level.s_rampage = spawnstruct();
    level.s_rampage.origin = pos;
    level.s_rampage.angles = ( 0, yaw, 0 );
    level.s_rampage.var_68f8b6d59d9f3560 = 20;
    level.s_rampage.var_e06b5c72f9591a0f = 0;
    level.s_rampage.n_round_count = 0;
    level.s_rampage.mdl = utility::spawn_model( "t10_zm_essence_container_orange", pos, ( 0, yaw, 0 ) );
    level.s_rampage.interact = interaction::register_interact( pos + ( 0, 0, 30 ), 64, &zm_round_accelerant::on_interact_round_accelerant, undefined, undefined, undefined, undefined, "HINT_BUTTON" );
    level.s_rampage.interact.b_activate = 0;
    level.s_rampage.interact.b_cool_down = 1;
    level.s_rampage.interact.b_can_use = 1;
    level.s_rampage.interact.b_voting = 0;
    level.s_rampage.interact setusefov( 130 );
    level.s_rampage.interact interaction::set_interact_hint_callback( &owc_rampage_hint );
    level.s_rampage.vote_hud = vote_system_shared::register_vote_hud();
}

function owc_rampage_hint( usable, player )
{
    if ( utility::flag( "zm_vote_active" ) || utility::flag( "exfil_active" ) ) return { #string:&"", #type:"HINT_NOBUTTON" };
    if ( isdefined( player ) && istrue( player.interactions_disabled ) ) return { #string:&"", #type:"HINT_NOBUTTON" };
    if ( istrue( usable.b_voting ) || !usable.b_cool_down || !usable.b_can_use ) return { #string:&"", #type:"HINT_NOBUTTON" };
    if ( level utility::flag( "rampage_inducer_activated" ) ) return { #icon:"ui_icon_zm_ping_rampage_indicator", #buttoncallout:&"shared_hintstrings/deactivate_rampage", #description:&"shared_hintstrings/rampage_inducer_description", #title:&"shared_hintstrings/rampage_inducer", #string:&"shared_hintstrings/deactivate_rampage", #type:"HINT_BUTTON" };
    return { #icon:"ui_icon_zm_ping_rampage_indicator", #buttoncallout:&"shared_hintstrings/activate_rampage", #description:&"shared_hintstrings/rampage_inducer_description", #title:&"shared_hintstrings/rampage_inducer", #string:&"shared_hintstrings/activate_rampage", #type:"HINT_BUTTON" };
}

function owc_copies_when_ready()
{
    level endon( #"game_ended" );
    for ( level.owc_rw = 0; level.owc_rw < 240 && !( isdefined( level.var_6781718da4f78d1c ) && level.var_6781718da4f78d1c.state == 1 ); level.owc_rw++ ) wait 0.5;
    owc_rampage_ready();
    if ( isdefined( level.owc_rampage_source ) ) owc_spawn_rampage( ( 29733 + getdvarint( @"owc_rampage_x", 0 ), -29558 + getdvarint( @"owc_rampage_y", 0 ), 2121 + getdvarint( @"owc_rampage_z", 0 ) ), 4 + getdvarint( @"owc_rampage_yaw", 0 ) );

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
    level callback::add( "on_zombie_ai_spawned", &owc_stray_spawned );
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
        }
    }
}

function owc_stray_spawned( params )
{
    self.owc_checked = undefined;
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
    for ( level.owc_cj2 = 0; level.owc_cj2 < level.owc_locs.size; level.owc_cj2++ )
    {

        if ( !isdefined( level.owc_locs[ level.owc_cj2 ] ) ) continue;
        if ( isdefined( level.owc_locs[ level.owc_cj2 ].owc_corr ) && level.owc_locs[ level.owc_cj2 ].owc_corr == level.owc_corr_id ) continue;
        level.owc_locs[ level.owc_cj2 ].owc_corr = level.owc_corr_id;
        level.owc_cpt = level.owc_cfar + level.owc_cside * ( ( level.owc_cj2 % 3 - 1 ) * level.owc_cspread ) + level.owc_cn * ( ( int( level.owc_cj2 / 3 ) % 2 ) * -60 );
        level.owc_cnav = getclosestpointonnavmesh( level.owc_cpt );
        if ( isdefined( level.owc_cnav ) && distance( level.owc_cnav, level.owc_cpt ) < level.owc_csnapmax )
        {
            level.owc_cpt = level.owc_cnav;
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
        foreach ( ent in getentarray( "script_model", "classname" ) )
        {
            if ( !isdefined( ent ) || !isdefined( ent.model ) || ent.model != level.owc_roof_force ) continue;
            level.owc_rmh = ent getboundshalfsize();
            if ( isdefined( level.owc_rmh ) && level.owc_rmh[ 2 ] > 1 ) { level.owc_rh = level.owc_rmh; level.owc_rmid = ent getboundsmidpoint(); break; }
        }
        if ( !isdefined( level.owc_rh ) )
        {
            level.owc_rtest = spawn( "script_model", level.owc_center + ( 0, 0, 1500 ) );
            level.owc_rtest setmodel( level.owc_roof_force );
            wait 0.05;
            level.owc_rmh = level.owc_rtest getboundshalfsize();
            level.owc_rtest delete();
            if ( isdefined( level.owc_rmh ) && level.owc_rmh[ 2 ] > 1 ) { level.owc_rh = level.owc_rmh; }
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

function owc_variant_on()
{
    level.owc_vpoi = getdvar( @"hash_dddf7dca1a52e591", "null" );
    if ( !isdefined( level.owc_variants ) || !isdefined( level.owc_variants[ level.owc_vpoi ] ) ) return false;
    level.owc_var = level.owc_variants[ level.owc_vpoi ];
    return getdvar( "mapname" ) == level.owc_var.map || getdvar( "ui_mapname" ) == level.owc_var.map;
}

function owc_build_variant()
{
    level.owc_vfloor = !isdefined( level.owc_var.floor ) || level.owc_var.floor != 0;
    level.owc_center = owc_v_floor( level.owc_var.center );
    level.owc_walls = [];
    level.owc_navobs = [];
    level.owc_cleanup_wb = [];
    level.owc_msz = [];
    level.owc_mok = [];
    level.owc_vsp = [];
    level.owc_vbase_spawns = [];
    foreach ( loc in level.zone_spawn_locations ?? [] )
    {
        if ( !isdefined( loc ) ) { level.owc_vbase_spawns[ level.owc_vbase_spawns.size ] = undefined; continue; }
        level.owc_vbase_spawns[ level.owc_vbase_spawns.size ] = [ loc.origin, loc.angles, loc.script_animation, loc.script_aianimset, loc.owc_walk ];
    }
    owc_v_prepare_special_spawns();
    level.owc_vpc = [];
    level.owc_vround_sessions = [];
    level.owc_vkept = [];
    level.owc_vnocol = 0;
    level.owc_clen = 0;
    level.owc_spawnfail = 0;
    level.owc_clips = 0;
    level.owc_layers = 1;
    level.owc_wall_h = getdvarint( @"owc_wall_h", 150 );
    level.owc_line = true;
    level.owc_col_on = true;
    level.owc_col_skip = false;
    level.owc_vwin = undefined;
    level.owc_wr = 300;
    foreach ( e in level.owc_var.el )
    {
        level.owc_ve = e;
        level.owc_wr = max( level.owc_wr, distance2d( level.owc_center, ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], 0 ) ) + 64 );
        level.owc_wr = max( level.owc_wr, distance2d( level.owc_center, ( level.owc_ve[ 5 ], level.owc_ve[ 6 ], 0 ) ) + 64 );
    }
    if ( !istrue( level.owc_wfp_started ) )
    {
        level.owc_wfp_started = 1;
        level thread owc_power_wunderfizz();
    }
    if ( level.owc_map == "zm_sat_scarab" ) level thread owc_v_craft_unlock();
    if ( level.owc_map == "zm_sat_scarab" && isdefined( level.owc_var.ncfd ) && level.owc_var.ncfd ) utility::registersharedfunc( #"ncfd", #"check_ncfd_ready", &owc_v_ncfd_ready );
    level thread owc_v_measure_all();
    if ( istrue( level.owc_var.nodoors ) ) level thread owc_v_nodoors();
    if ( istrue( level.owc_var.opendoors ) ) level thread owc_v_opendoors();
    if ( isdefined( level.owc_var.nooob ) && istrue( level.owc_var.nooob ) ) level thread owc_v_no_oob();
    level thread owc_v_stock();
    level.owc_probe_pt = owc_v_probe_point();
    level.owc_solid = [];
    foreach ( e in level.owc_var.el )
    {
        level.owc_me = e;
        if ( ( level.owc_me[ 0 ] == "piece" || level.owc_me[ 0 ] == "wall" ) && level.owc_me[ 7 ] != "" && !issubstr( level.owc_me[ 7 ], "scriptable:" ) ) owc_v_solidtest( level.owc_me[ 7 ] );
    }
    owc_v_pick_donor();
    if ( level.owc_vdlist.size == 0 )
    {
        foreach ( name in [ "care_package_col", "tactical_ladder_col", "clip64x64x256", "clip128x128x256", "clip32x32x256", "clip256x256x256", "clip64x64x128", "clip128x128x128", "clip256x256x128", "clip64x64x64", "clip32x32x128", "clip32x32x32", "clip64x64x8", "clip128x128x8", "tactical_cover_col", "riotshield_col" ] )
        {
            level.owc_vdna = getentarray( name, "targetname" );
            if ( level.owc_vdna.size > 0 && level.owc_vdna[ 0 ].classname == "script_brushmodel" ) owc_v_take_donor( level.owc_vdna[ 0 ], name );
        }
    }
    level.owc_col_on = true;
    level.owc_col_skip = false;
    for ( level.owc_vi = 0; level.owc_vi < level.owc_var.el.size; level.owc_vi++ )
    {
        level.owc_ve = level.owc_var.el[ level.owc_vi ];
        if ( owc_v_spawn_on( level.owc_ve ) > 0 ) continue;
        if ( owc_ee_is_reward( level.owc_ve ) ) continue;
        level.owc_vground = level.owc_ve.size > 13 && level.owc_ve[ 13 ];
        owc_v_dispatch();
    }
    if ( isdefined( level.owc_vwin ) && getdvarint( @"owc_corridor", 1 ) != 0 && level.owc_var.corridor ) owc_v_corridor();
    if ( level.owc_vsp.size > 0 )
    {
        level.owc_cfar = level.owc_vsp[ 0 ][ 0 ];
        owc_variant_spawns();
        if ( !istrue( level.owc_stray_started ) && getdvarint( @"owc_stray", 1 ) != 0 )
        {
            level.owc_stray_started = 1;
            level thread owc_stray_watch();
        }
    }
    level.owc_built = 1;
    if ( !isdefined( level.owc_vround ) ) level.owc_vround = level.var_6781718da4f78d1c.roundnumber ?? 1;
    if ( !isdefined( level.owc_vround_open ) ) level.owc_vround_open = 1;
    if ( istrue( level.owc_var.schedule ) )
    {
        level callback::add( "on_round_start", &owc_v_round_start );
        level callback::add( "on_round_end", &owc_v_round_end );
        if ( isdefined( level.var_6781718da4f78d1c ) && level.var_6781718da4f78d1c.state == 1 )
        {
            level.owc_vlate = spawnstruct();
            level.owc_vlate.roundnumber = level.var_6781718da4f78d1c.roundnumber;
            level thread owc_v_round_start( level.owc_vlate );
        }
    }
    if ( isdefined( level.owc_var.zones ) && level.owc_var.zones.size > 0 ) level thread owc_v_zone_watch();
}

function owc_v_zone_watch()
{
    level endon( #"game_ended" );
    while ( true )
    {
        wait 0.1;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) ) continue;
            level.owc_zid = -1;
            if ( isalive( player ) )
            {
                for ( level.owc_zi = 0; level.owc_zi < level.owc_var.zones.size; level.owc_zi++ )
                {
                    level.owc_ze = level.owc_var.zones[ level.owc_zi ];
                    if ( !owc_v_zone_active( level.owc_ze ) ) continue;
                    level.owc_zinside = player.origin[ 0 ] >= level.owc_ze[ 0 ] && player.origin[ 0 ] <= level.owc_ze[ 2 ] && player.origin[ 1 ] >= level.owc_ze[ 1 ] && player.origin[ 1 ] <= level.owc_ze[ 3 ];
                    if ( level.owc_zinside && level.owc_ze.size >= 17 )
                    {
                        level.owc_zinside = false;
                        level.owc_zj = 3;
                        for ( level.owc_zk = 0; level.owc_zk < 4; level.owc_zk++ )
                        {
                            level.owc_zx0 = level.owc_ze[ 9 + 2 * level.owc_zk ];
                            level.owc_zy0 = level.owc_ze[ 10 + 2 * level.owc_zk ];
                            level.owc_zx1 = level.owc_ze[ 9 + 2 * level.owc_zj ];
                            level.owc_zy1 = level.owc_ze[ 10 + 2 * level.owc_zj ];
                            if ( ( level.owc_zy0 > player.origin[ 1 ] ) != ( level.owc_zy1 > player.origin[ 1 ] ) )
                            {
                                level.owc_zcross = ( level.owc_zx1 - level.owc_zx0 ) * ( player.origin[ 1 ] - level.owc_zy0 ) / ( level.owc_zy1 - level.owc_zy0 ) + level.owc_zx0;
                                if ( player.origin[ 0 ] < level.owc_zcross ) level.owc_zinside = !level.owc_zinside;
                            }
                            level.owc_zj = level.owc_zk;
                        }
                    }
                    if ( level.owc_zinside && player.origin[ 2 ] >= level.owc_ze[ 4 ] && player.origin[ 2 ] <= level.owc_ze[ 4 ] + level.owc_ze[ 5 ] )
                    {
                        level.owc_zid = level.owc_zi;
                        break;
                    }
                }
            }
            if ( isdefined( player.owc_zone_id ) && player.owc_zone_id == level.owc_zid )
            {
                if ( level.owc_zid >= 0 && level.owc_var.zones[ level.owc_zid ][ 6 ] == "lowgravity" && ( !isdefined( player.owc_zone_gravity_at ) || gettime() >= player.owc_zone_gravity_at ) )
                {
                    player setgravityscale( owc_v_zone_gravity_scale( level.owc_var.zones[ level.owc_zid ] ) );
                    player.owc_zone_gravity_at = gettime() + 500;
                }
                if ( level.owc_zid >= 0 && level.owc_var.zones[ level.owc_zid ][ 6 ] == "damage" && ( !isdefined( player.owc_zone_damage_at ) || level.time >= player.owc_zone_damage_at ) )
                {
                    player dodamage( max( 1, level.owc_var.zones[ level.owc_zid ][ 7 ] ), player.origin, player, player, "MOD_FIRE" );
                    player.owc_zone_damage_at = level.time + 1000;
                }
                continue;
            }
            if ( isdefined( player.owc_zone_id ) && player.owc_zone_id >= 0 )
            {
                level.owc_zo = level.owc_var.zones[ player.owc_zone_id ];
                if ( level.owc_zo[ 6 ] == "lowgravity" ) { player setgravityscale( 1 ); player.owc_zone_gravity_at = undefined; }
                if ( level.owc_zo[ 6 ] == "notarget" ) player val::reset( "owc_zone", "ignoreme" );
            }
            player.owc_zone_id = level.owc_zid;
            player.owc_zone_damage_at = level.time + 1000;
            if ( level.owc_zid < 0 ) continue;
            level.owc_ze = level.owc_var.zones[ level.owc_zid ];
            if ( level.owc_ze.size > 8 && istrue( level.owc_ze[ 8 ] ) )
            {
                level.owc_zmsg = "ZONE " + ( level.owc_zid + 1 ) + ": " + level.owc_ze[ 6 ];
                if ( level.owc_ze[ 6 ] == "damage" ) level.owc_zmsg = level.owc_zmsg + " (" + int( level.owc_ze[ 7 ] ) + ")";
                player iprintlnbold( "^3" + level.owc_zmsg + " ^7active" );
            }
            if ( level.owc_ze[ 6 ] == "lowgravity" )
            {
                player setgravityscale( owc_v_zone_gravity_scale( level.owc_ze ) );
                player.owc_zone_gravity_at = gettime() + 500;
            }
            else if ( level.owc_ze[ 6 ] == "notarget" ) player val::set( "owc_zone", "ignoreme", 1 );
            else if ( level.owc_ze[ 6 ] == "teleport" ) player setorigin( ( ( level.owc_ze[ 0 ] + level.owc_ze[ 2 ] ) / 2, ( level.owc_ze[ 1 ] + level.owc_ze[ 3 ] ) / 2, level.owc_ze[ 4 ] + 8 ) );
            else if ( level.owc_ze[ 6 ] == "damage" ) player dodamage( max( 1, level.owc_ze[ 7 ] ), player.origin, player, player, "MOD_FIRE" );
        }
    }
}

function owc_v_zone_active( zone )
{
    if ( !istrue( level.owc_var.schedule ) || !isdefined( zone ) || zone.size < 19 ) return true;
    level.owc_zspawn = max( 0, zone[ 17 ] );
    level.owc_zrepeat = max( 0, zone[ 18 ] );
    if ( level.owc_zspawn < 1 ) return true;
    if ( !istrue( level.owc_vround_open ) ) return false;
    level.owc_zround = level.owc_vround ?? level.var_6781718da4f78d1c.roundnumber ?? 1;
    if ( level.owc_zround < level.owc_zspawn ) return false;
    if ( level.owc_zrepeat > 0 ) return ( level.owc_zround - level.owc_zspawn ) % level.owc_zrepeat == 0;
    return level.owc_zround == level.owc_zspawn;
}

function owc_v_point_in_zone( pos, zone )
{
    if ( !owc_v_zone_active( zone ) ) return false;
    if ( pos[ 0 ] < zone[ 0 ] || pos[ 0 ] > zone[ 2 ] || pos[ 1 ] < zone[ 1 ] || pos[ 1 ] > zone[ 3 ] ) return false;
    if ( pos[ 2 ] < zone[ 4 ] || pos[ 2 ] > zone[ 4 ] + zone[ 5 ] ) return false;
    if ( zone.size < 17 ) return true;
    level.owc_pzin = false;
    level.owc_pzj = 3;
    for ( level.owc_pzk = 0; level.owc_pzk < 4; level.owc_pzk++ )
    {
        level.owc_pzx0 = zone[ 9 + 2 * level.owc_pzk ];
        level.owc_pzy0 = zone[ 10 + 2 * level.owc_pzk ];
        level.owc_pzx1 = zone[ 9 + 2 * level.owc_pzj ];
        level.owc_pzy1 = zone[ 10 + 2 * level.owc_pzj ];
        if ( ( level.owc_pzy0 > pos[ 1 ] ) != ( level.owc_pzy1 > pos[ 1 ] ) )
        {
            if ( pos[ 0 ] < ( level.owc_pzx1 - level.owc_pzx0 ) * ( pos[ 1 ] - level.owc_pzy0 ) / ( level.owc_pzy1 - level.owc_pzy0 ) + level.owc_pzx0 ) level.owc_pzin = !level.owc_pzin;
        }
        level.owc_pzj = level.owc_pzk;
    }
    return level.owc_pzin;
}

function owc_v_zone_gravity_scale( zone )
{
    if ( !isdefined( zone[ 7 ] ) || zone[ 7 ] < 1 || zone[ 7 ] > 1000 ) return 0.125;
    return zone[ 7 ] / 1000.0;
}

function owc_v_spawn_on( e )
{
    if ( !istrue( level.owc_var.schedule ) || !isdefined( e ) || e.size < 16 ) return 0;
    if ( e[ 0 ] == "portal" && e.size == 20 ) return max( 0, e[ 17 ] );
    if ( e[ 0 ] != "piece" && ( e.size == 18 || e.size == 21 || e.size == 22 ) ) return max( 0, e[ e.size - 4 ] );
    return max( 0, e[ e.size - 2 ] );
}

function owc_v_spawn_every( e )
{
    if ( !istrue( level.owc_var.schedule ) || !isdefined( e ) || e.size < 16 ) return 0;
    if ( e[ 0 ] == "portal" && e.size == 20 ) return max( 0, e[ 18 ] );
    if ( e[ 0 ] != "piece" && ( e.size == 18 || e.size == 21 || e.size == 22 ) ) return max( 0, e[ e.size - 3 ] );
    return max( 0, e[ e.size - 1 ] );
}

function owc_v_dispatch()
{
    level.owc_vms = undefined;
    level.owc_box = undefined;
    level.owc_vam = undefined;
    level.owc_portal_visual = undefined;
    level.owc_portal_use = undefined;
    owc_v_spawn_fx();
    if ( level.owc_ve[ 0 ] == "boss_spawn" ) return;
    if ( level.owc_ve[ 0 ] == "boss_altar" ) { owc_v_boss_altar(); return; }
    if ( level.owc_ve[ 0 ] == "anvil" ) owc_v_anvil();
    else if ( level.owc_ve[ 0 ] == "chompy" ) owc_v_chompy();
    else if ( level.owc_ve[ 0 ] == "model" )
    {
        if ( issubstr( level.owc_ve[ 12 ], "stock" ) ) return;
        if ( issubstr( level.owc_ve[ 7 ], "scriptable:" ) )
        {
            level.owc_vss = spawnscriptable( getsubstr( level.owc_ve[ 7 ], 11 ), ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ), ( 0, level.owc_ve[ 4 ], 0 ) );
            if ( isdefined( level.owc_vss ) && level.owc_ve[ 11 ] != "" ) level.owc_vss thread owc_scr_states( level.owc_ve[ 11 ] );
            return;
        }
        level.owc_vms = spawn( "script_model", ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
        if ( isdefined( level.owc_vms ) )
        {
            level.owc_vms setmodel( level.owc_ve[ 7 ] );
            level.owc_vpitch = level.owc_ve.size > 16 ? level.owc_ve[ 16 ] : 0;
            level.owc_vroll = level.owc_ve.size > 17 ? level.owc_ve[ 17 ] : 0;
            level.owc_vms.angles = ( level.owc_vpitch, level.owc_ve[ 4 ], level.owc_vroll );
            level.owc_vms notsolid();
            if ( !istrue( level.owc_built ) ) level.owc_walls[ level.owc_walls.size ] = level.owc_vms;
        }
    }
    else if ( level.owc_ve[ 0 ] == "piece" ) owc_v_piece();
    else if ( level.owc_ve[ 0 ] == "wall" || level.owc_ve[ 0 ] == "window" ) owc_v_wall();
    else if ( level.owc_ve[ 0 ] == "spawn" ) owc_v_spawn();
    else if ( level.owc_ve[ 0 ] == "portal" ) owc_v_portal();
    else if ( level.owc_ve[ 0 ] == "fx" ) owc_v_fx();
    else if ( level.owc_ve[ 0 ] == "ee_target" ) owc_ee_target();
    else if ( level.owc_ve[ 0 ] == "ee_place" ) owc_ee_place();
        else if ( level.owc_ve[ 0 ] == "door" || level.owc_ve[ 0 ] == "player" || level.owc_ve[ 0 ] == "special_spawn" ) return;
    else if ( owc_v_spawn_on( level.owc_ve ) == 0 && level.owc_ve[ 12 ] == "stock" && ( level.owc_ve[ 10 ] || distance2d( ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], 0 ), ( level.owc_ve[ 5 ], level.owc_ve[ 6 ], 0 ) ) < 8 ) ) return;
    else owc_v_machine();
}

function owc_v_anvil()
{
    level.owc_anvil_row = level.owc_ve;
    if ( level.owc_map != "zm_sat_scarab" ) { level.owc_spawnfail++; return; }
    if ( istrue( level.owc_var.anvmet ) ) owc_v_anvil_meteor( ( level.owc_anvil_row[ 1 ], level.owc_anvil_row[ 2 ], level.owc_anvil_row[ 3 ] ) );
    for ( level.owc_anvil_wait = 0; level.owc_anvil_wait < 300; level.owc_anvil_wait++ )
    {
        if ( isdefined( level.scarab_ww_quest ) && isdefined( level.scarab_ww_quest.anvil ) ) break;
        wait 0.1;
    }
    level.owc_anvil_old_origin = ( 30796, 30668, 1560 );
    if ( isdefined( level.scarab_ww_quest ) && isdefined( level.scarab_ww_quest.anvil ) )
    {
        level.owc_anvil_stock = level.scarab_ww_quest.anvil;
        level.owc_anvil_old_origin = level.owc_anvil_stock.origin;
        if ( isdefined( level.owc_anvil_stock.nav_obstacle ) ) { destroynavobstacle( level.owc_anvil_stock.nav_obstacle ); level.owc_anvil_stock.nav_obstacle = undefined; }
        level.owc_vanvil = spawnscriptable( %"sat_zm_scarab_zx_d_a", ( level.owc_anvil_row[ 1 ], level.owc_anvil_row[ 2 ], level.owc_anvil_row[ 3 ] ), ( 0, level.owc_anvil_row[ 4 ], 0 ) );
        if ( !isdefined( level.owc_vanvil ) ) { level.owc_spawnfail++; return; }
        level.owc_anvil_use = isdefined( level.owc_anvil_stock.interact_use_callbacks ) ? level.owc_anvil_stock.interact_use_callbacks[ 0 ] : undefined;
        level.owc_vanvil.interaction = interaction::register_scriptable_interact( level.owc_vanvil, level.owc_anvil_use, undefined, undefined, level.owc_anvil_stock.interact_hint_callback );
        if ( level.owc_anvil_stock getscriptablehaspart( "usable" ) ) level.owc_vanvil setscriptablepartstate( "usable", level.owc_anvil_stock getscriptablepartstate( "usable" ) );
        level.interacts = arrayremove( level.interacts, level.owc_anvil_stock );
        level.scarab_ww_quest.anvil = level.owc_vanvil;
        if ( isdefined( level.anvil_ee ) && isdefined( level.anvil_ee.anvil ) ) level.anvil_ee.anvil = level.owc_vanvil;
        level.owc_anvil_stock freescriptable();
        level thread owc_anvil_quest_ready();
    }
    else
    {
        level.owc_vanvil = spawnscriptable( %"sat_zm_scarab_zx_d_a", ( level.owc_anvil_row[ 1 ], level.owc_anvil_row[ 2 ], level.owc_anvil_row[ 3 ] ), ( 0, level.owc_anvil_row[ 4 ], 0 ) );
        if ( !isdefined( level.owc_vanvil ) ) { level.owc_spawnfail++; return; }
    }
    level.owc_anvil_new_origin = ( level.owc_anvil_row[ 1 ], level.owc_anvil_row[ 2 ], level.owc_anvil_row[ 3 ] );
    level.owc_anvil_yaw_delta = level.owc_anvil_row[ 4 ] - level.owc_vanvil.angles[ 1 ];
    level.owc_vanvil.nav_obstacle = createnavobstaclebybounds( level.owc_vanvil.origin, ( 20, 35, 75 ), level.owc_vanvil.angles );
    if ( isdefined( level.owc_vdlist ) && level.owc_vdlist.size > 0 ) owc_v_boxcol( owc_v_fit_donor( ( 35, 20, 40 ) ), level.owc_vanvil.origin, level.owc_anvil_row[ 4 ] + 90, ( 35, 20, 40 ), 0 );
    if ( isdefined( level.owc_vanvil.nav_obstacle ) ) level.owc_navobs[ level.owc_navobs.size ] = level.owc_vanvil.nav_obstacle;
    if ( !isdefined( level.scarab_ww_quest ) || !isdefined( level.scarab_ww_quest.anvil ) ) return;
    level.owc_anvil_offer = utility::getstruct( "ee_anvil_offer_loc", "script_noteworthy" );
    owc_v_anvil_move_struct( level.owc_anvil_offer, level.owc_anvil_old_origin, level.owc_anvil_new_origin, level.owc_anvil_yaw_delta );
    level.owc_anvil_rewards = utility::getstructarray( "ee_anvil_reward_loc", "script_noteworthy" );
    foreach ( reward_struct in level.owc_anvil_rewards ?? [] ) owc_v_anvil_move_struct( reward_struct, level.owc_anvil_old_origin, level.owc_anvil_new_origin, level.owc_anvil_yaw_delta );
    owc_v_anvil_move_struct( utility::getstruct( "dx_m_start", "targetname" ), level.owc_anvil_old_origin, level.owc_anvil_new_origin, level.owc_anvil_yaw_delta );
    owc_v_anvil_move_struct( utility::getstruct( "tn_m_end", "targetname" ), level.owc_anvil_old_origin, level.owc_anvil_new_origin, level.owc_anvil_yaw_delta );
    level.owc_anvil_gauntlet = utility::getstruct( "ee_anvil_gunlet_loc", "script_noteworthy" );
    owc_v_anvil_move_struct( level.owc_anvil_gauntlet, level.owc_anvil_old_origin, level.owc_anvil_new_origin, level.owc_anvil_yaw_delta );
}

function owc_anvil_quest_ready()
{
    level endon( #"game_ended" );
    level utility::flag_wait_all( "zm_quest_initialized", "scriptables_ready", "begin_round_logic" );
    wait 1;
    level.owc_wwq = zm_quest::function_bf48db63228e7ef( #"scarab_ww_quest" );
    if ( !isdefined( level.owc_wwq ) ) { return; }
    foreach ( step in level.owc_wwq.var_541f59354e1e2ddd ) zm_quest::function_e65609834444650c( step, 1 );
    if ( !level.owc_wwq utility::ent_flag( "zm_quest_completed" ) ) level.owc_wwq utility::ent_flag_set( "zm_quest_completed" );
    if ( isdefined( level.scarab_ww_quest ) && !level.scarab_ww_quest utility::ent_flag( "zm_quest_completed" ) ) level.scarab_ww_quest utility::ent_flag_set( "zm_quest_completed" );
    if ( !level utility::flag( "WWQ_ASSET_INIT_COMPLETE" ) ) level utility::flag_set( "WWQ_ASSET_INIT_COMPLETE" );
    for ( level.owc_anvil_t = 0; level.owc_anvil_t < 40; level.owc_anvil_t++ )
    {
        wait 0.5;
        if ( !isdefined( level.scarab_ww_quest.wonder_weapon_item ) ) continue;
        if ( isent( level.scarab_ww_quest.wonder_weapon_item ) ) level.scarab_ww_quest.wonder_weapon_item delete();
        level.scarab_ww_quest.wonder_weapon_item = undefined;
    }
}

function owc_v_anvil_meteor( impact )
{
    level.owc_mts = utility::getstruct( "dx_m_start", "targetname" );
    level.owc_mte = utility::getstruct( "tn_m_end", "targetname" );
    level.owc_mtd = ( -1500, 0, 3000 );
    if ( isdefined( level.owc_mts ) && isdefined( level.owc_mte ) ) level.owc_mtd = level.owc_mts.origin - level.owc_mte.origin;
    level.owc_mtstart = impact + level.owc_mtd;
    level.owc_mtang = vectortoangles( impact - level.owc_mtstart );
    level.owc_mtmover = utility::spawn_model( "tag_origin", level.owc_mtstart, level.owc_mtang );
    level.owc_mtrock = spawnscriptable( %"sat_zm_scarab_by_meteor", level.owc_mtstart, level.owc_mtang );
    if ( isdefined( level.owc_mtmover ) && isdefined( level.owc_mtrock ) )
    {
        level.owc_mtrock scriptablesetparententity( level.owc_mtmover );
        level.owc_mtmover moveto( impact, 1, 0.6 );
        level.owc_mtmover waittill( #"movedone" );
    }
    level.owc_mthit = spawnscriptable( %"sat_zm_scarab_ce_meteor_impact", impact, ( 0, 0, 1 ) );
    earthquake( 0.7, 1, impact, 500 );
    playrumbleonposition( "heavy_1s", impact );
    if ( isdefined( level.owc_mtmover ) ) level.owc_mtmover delete();
    if ( isdefined( level.owc_mtrock ) ) level.owc_mtrock freescriptable();
    if ( isdefined( level.owc_mthit ) ) level.owc_mthit thread owc_v_free_later( 5 );
}

function owc_v_free_later( secs )
{
    wait secs;
    if ( isdefined( self ) ) self freescriptable();
}

function owc_v_anvil_move_struct( item, old_origin, new_origin, yaw_delta )
{
    if ( !isdefined( item ) ) return;
    level.owc_anvil_offset = item.origin - old_origin;
    level.owc_anvil_c = cos( yaw_delta );
    level.owc_anvil_s = sin( yaw_delta );
    item.origin = new_origin + ( level.owc_anvil_offset[ 0 ] * level.owc_anvil_c - level.owc_anvil_offset[ 1 ] * level.owc_anvil_s, level.owc_anvil_offset[ 0 ] * level.owc_anvil_s + level.owc_anvil_offset[ 1 ] * level.owc_anvil_c, level.owc_anvil_offset[ 2 ] );
    item.angles = ( item.angles[ 0 ], item.angles[ 1 ] + yaw_delta, item.angles[ 2 ] );
}

function owc_v_chompy()
{
    level.owc_chompy_pos = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
    level.owc_chompy_ang = ( 0, level.owc_ve[ 4 ], 0 );
    if ( getdvarint( @"hash_1a200a5b437d0133", 0 ) )
    {
        for ( level.owc_chompy_wait = 0; level.owc_chompy_wait < 300 && !isdefined( level.a_store_chompy ); level.owc_chompy_wait++ ) wait 0.1;
        if ( !isdefined( level.a_store_chompy ) )
        {
            owc_v_chompy_fail( "Rogue Run Chompy system did not initialize after 30 seconds. Verify this map supports it." );
            return;
        }
        level.owc_vms = spawnscriptable( getdvarint( @"hash_4d0a6f6852a2b04e", 0 ) ? "zm_sat_loot_chompy_orange" : "zm_sat_loot_chompy", level.owc_chompy_pos, level.owc_chompy_ang );
        if ( !isdefined( level.owc_vms ) )
        {
            owc_v_chompy_fail( "Chompy scriptable failed to spawn on this map." );
            return;
        }
        level.owc_vms.zone = "owc_variant";
        level.a_store_chompy[ level.a_store_chompy.size ] = level.owc_vms;
        level.owc_vms zm_store_chompy::activate_chompy();
    }
    else
    {
        if ( level.owc_map != "zm_sat_firefly" )
        {
            owc_v_chompy_fail( "Standard Chompy is only available on Ashes; use Rogue Run mode on this map." );
            return;
        }
        for ( level.owc_chompy_wait = 0; level.owc_chompy_wait < 300 && ( !isdefined( level.a_zm_loot_chompy ) || !isdefined( level._effect[ "chompy_eliminate_equipment" ] ) ); level.owc_chompy_wait++ ) wait 0.1;
        if ( !isdefined( level.a_zm_loot_chompy ) || !isdefined( level._effect[ "chompy_eliminate_equipment" ] ) )
        {
            owc_v_chompy_fail( "Ashes Chompy system did not initialize. Retry after the match starts." );
            return;
        }
        level.owc_vms = spawnscriptable( "zm_sat_loot_chompy", level.owc_chompy_pos, level.owc_chompy_ang );
        if ( !isdefined( level.owc_vms ) )
        {
            owc_v_chompy_fail( "Chompy scriptable failed to spawn on this map." );
            return;
        }
        level.owc_vms.zone = "owc_variant";
        level.a_zm_loot_chompy[ level.a_zm_loot_chompy.size ] = level.owc_vms;
        level.owc_vms zm_loot_buddy_chompy::active_chompy();
    }
    level.owc_nav = createnavobstaclebybounds( level.owc_chompy_pos, ( 16, 16, 80 ), level.owc_chompy_ang );
    if ( isdefined( level.owc_nav ) ) level.owc_navobs[ level.owc_navobs.size ] = level.owc_nav;
    if ( !istrue( level.owc_built ) ) level.owc_walls[ level.owc_walls.size ] = level.owc_vms;
}

function owc_v_chompy_fail( message )
{
    level.owc_spawnfail++;
}

function owc_v_round_start( params )
{
    if ( !istrue( level.owc_built ) || !istrue( level.owc_var.schedule ) ) return;
    level.owc_vround = params.roundnumber ?? level.var_6781718da4f78d1c.roundnumber ?? 1;
    level.owc_vround_open = 1;
    level.owc_vdidspawn = 0;
    for ( level.owc_vri = 0; level.owc_vri < level.owc_var.el.size; level.owc_vri++ )
    {
        level.owc_vre = level.owc_var.el[ level.owc_vri ];
        level.owc_vron = owc_v_spawn_on( level.owc_vre );
        level.owc_vrep = owc_v_spawn_every( level.owc_vre );
        if ( level.owc_vron < 1 || level.owc_vround < level.owc_vron ) continue;
        if ( level.owc_vrep > 0 && ( level.owc_vround - level.owc_vron ) % level.owc_vrep != 0 ) continue;
        if ( level.owc_vrep == 0 && level.owc_vround != level.owc_vron ) continue;
        if ( owc_ee_is_reward( level.owc_vre ) && !( isdefined( level.owc_ee ) && istrue( level.owc_ee.done ) ) ) continue;
        if ( level.owc_vrep > 0 && owc_v_kept_machine( level.owc_vre ) && istrue( level.owc_vkept[ level.owc_vri ] ) ) continue;
        level.owc_vi = level.owc_vri;
        level.owc_ve = level.owc_vre;
        level.owc_vground = level.owc_ve.size > 13 && level.owc_ve[ 13 ];
        level.owc_vsession = spawnstruct();
        level.owc_vsession.walls = level.owc_walls.size;
        level.owc_vsession.navobs = level.owc_navobs.size;
        level.owc_vsession.wb = level.owc_cleanup_wb.size;
        level.owc_vsession.spawn = level.owc_vsp.size;
        level.owc_vsession.perks = isdefined( level.a_s_perk_machines ) ? level.a_s_perk_machines.size : 0;
        level.owc_vsession.ammo = isdefined( level._ammo_cache_info ) && isdefined( level._ammo_cache_info.a_s_ammo_cache_locations ) ? level._ammo_cache_info.a_s_ammo_cache_locations.size : 0;
        level.owc_vsession.type = level.owc_ve[ 0 ];
        level.owc_vsession.pos = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
        level.owc_vsession.ptl = isdefined( level.owc_ptl ) ? level.owc_ptl.size : 0;
        level.owc_vsession.fxents = isdefined( level.owc_fxents ) ? level.owc_fxents.size : 0;
        level.owc_vsession.fxreps = isdefined( level.owc_fxreps ) ? level.owc_fxreps.size : 0;
        level.owc_pps = undefined;
        level.owc_ebs = undefined;
        level.owc_vss = undefined;
        level.owc_vramp = undefined;
        owc_v_dispatch();
        if ( level.owc_vrep > 0 && owc_v_kept_machine( level.owc_ve ) ) level.owc_vkept[ level.owc_vri ] = 1;
        if ( level.owc_ve[ 0 ] == "spawn" ) level.owc_vdidspawn = 1;
        if ( level.owc_ve[ 0 ] == "window" && getdvarint( @"owc_corridor", 1 ) != 0 && level.owc_var.corridor ) owc_v_corridor();
        if ( level.owc_ve[ 0 ] == "portal" ) { level.owc_vsession.portal_visual = level.owc_portal_visual; level.owc_vsession.portal_use = level.owc_portal_use; }
        if ( isdefined( level.owc_vms ) && isdefined( level.owc_vms.classname ) ) level.owc_walls[ level.owc_walls.size ] = level.owc_vms;
        if ( isdefined( level.owc_box ) && isdefined( level.owc_box.classname ) ) level.owc_walls[ level.owc_walls.size ] = level.owc_box;
        if ( isdefined( level.owc_vam ) && isdefined( level.owc_vam.classname ) ) level.owc_walls[ level.owc_walls.size ] = level.owc_vam;
        level.owc_vsession.walls_end = level.owc_walls.size;
        level.owc_vsession.navobs_end = level.owc_navobs.size;
        level.owc_vsession.wb_end = level.owc_cleanup_wb.size;
        level.owc_vsession.spawn_end = level.owc_vsp.size;
        level.owc_vsession.ptl_end = isdefined( level.owc_ptl ) ? level.owc_ptl.size : 0;
        level.owc_vsession.fxents_end = isdefined( level.owc_fxents ) ? level.owc_fxents.size : 0;
        level.owc_vsession.fxreps_end = isdefined( level.owc_fxreps ) ? level.owc_fxreps.size : 0;
        level.owc_vsession.pps = level.owc_pps;
        level.owc_vsession.ebs = level.owc_ebs;
        level.owc_vsession.vss = level.owc_vss;
        level.owc_vsession.ramp = level.owc_vramp;
        if ( level.owc_vrep > 0 ) level.owc_vround_sessions[ level.owc_vround_sessions.size ] = level.owc_vsession;
    }
    if ( level.owc_vdidspawn ) owc_variant_spawns();
}

function owc_v_kept_machine( e )
{
    return e[ 0 ] == "box" || e[ 0 ] == "pap" || e[ 0 ] == "gobblegum" || e[ 0 ] == "crafting" || e[ 0 ] == "arsenal";
}

function owc_v_round_end( params )
{
    level.owc_vround_open = 0;
    level.owc_vgone_perks = [];
    foreach ( session in level.owc_vround_sessions )
    {
        for ( level.owc_vri = session.walls; level.owc_vri < ( session.walls_end ?? level.owc_walls.size ); level.owc_vri++ )
        {
            if ( !isdefined( level.owc_walls[ level.owc_vri ] ) ) continue;
            if ( level.owc_walls[ level.owc_vri ] isscriptableinstance() ) level.owc_walls[ level.owc_vri ] freescriptable();
            else level.owc_walls[ level.owc_vri ] delete();
        }
        for ( level.owc_vri = session.navobs; level.owc_vri < ( session.navobs_end ?? level.owc_navobs.size ); level.owc_vri++ )
        {
            if ( isdefined( level.owc_navobs[ level.owc_vri ] ) ) destroynavobstacle( level.owc_navobs[ level.owc_vri ] );
        }
        for ( level.owc_vri = session.wb; level.owc_vri < ( session.wb_end ?? level.owc_cleanup_wb.size ); level.owc_vri++ )
        {
            if ( isdefined( level.owc_cleanup_wb[ level.owc_vri ] ) ) level.owc_cleanup_wb[ level.owc_vri ] freescriptable();
        }
        for ( level.owc_vri = session.perks; level.owc_vri < ( level.a_s_perk_machines ?? [] ).size; level.owc_vri++ )
        {
            level.owc_vmachine = level.a_s_perk_machines[ level.owc_vri ];
            if ( !isdefined( level.owc_vmachine.origin ) || distance2d( level.owc_vmachine.origin, session.pos ) > 32 ) continue;
            if ( isdefined( level.owc_vmachine.interact ) ) level.owc_vmachine.interact delete();
            if ( isdefined( level.owc_vmachine.mdl_perk_machine ) )
            {
                if ( isent( level.owc_vmachine.mdl_perk_machine ) ) level.owc_vmachine.mdl_perk_machine delete();
                else level.owc_vmachine.mdl_perk_machine freescriptable();
            }
            level.owc_vmachine.mdl_perk_machine = undefined;
            level.owc_vgone_perks[ level.owc_vgone_perks.size ] = level.owc_vmachine;
        }
        if ( isdefined( level._ammo_cache_info ) )
        {
            for ( level.owc_vri = session.ammo; level.owc_vri < ( level._ammo_cache_info.a_s_ammo_cache_locations ?? [] ).size; level.owc_vri++ )
            {
                level.owc_vmachine = level._ammo_cache_info.a_s_ammo_cache_locations[ level.owc_vri ];
                if ( !isdefined( level.owc_vmachine.origin ) || distance2d( level.owc_vmachine.origin, session.pos ) > 32 ) continue;
                if ( isdefined( level.owc_vmachine.mdl_ammo_cache ) )
                {
                    if ( isent( level.owc_vmachine.mdl_ammo_cache ) ) level.owc_vmachine.mdl_ammo_cache delete();
                    else level.owc_vmachine.mdl_ammo_cache freescriptable();
                }
                if ( isdefined( level.owc_vmachine.ammocache_trigger ) )
                {
                    level.owc_vmachine.ammocache_trigger notify( #"death" );
                    level.owc_vmachine.ammocache_trigger freescriptable();
                }
            }
        }
        if ( isdefined( session.portal_use ) ) session.portal_use zm_quest::delete_scriptable_interaction();
        for ( level.owc_vri = session.ptl ?? 0; level.owc_vri < ( session.ptl_end ?? 0 ); level.owc_vri++ )
        {
            if ( isdefined( level.owc_ptl ) && isdefined( level.owc_ptl[ level.owc_vri ] ) ) level.owc_ptl[ level.owc_vri ].owc_gone = 1;
        }
        for ( level.owc_vri = session.fxreps ?? 0; level.owc_vri < ( session.fxreps_end ?? 0 ); level.owc_vri++ )
        {
            if ( isdefined( level.owc_fxreps[ level.owc_vri ] ) ) level.owc_fxreps[ level.owc_vri ].owc_off = 1;
        }
        for ( level.owc_vri = session.fxents ?? 0; level.owc_vri < ( session.fxents_end ?? 0 ); level.owc_vri++ )
        {
            if ( isdefined( level.owc_fxents[ level.owc_vri ] ) ) level.owc_fxents[ level.owc_vri ] delete();
        }
        if ( isdefined( session.portal_visual ) )
        {
            if ( session.portal_visual isscriptableinstance() ) session.portal_visual freescriptable();
            else session.portal_visual delete();
        }
        if ( isdefined( session.ebs ) ) session.ebs freescriptable();
        if ( isdefined( session.pps ) ) session.pps freescriptable();
        if ( isdefined( session.vss ) ) session.vss freescriptable();
        if ( isdefined( session.ramp ) )
        {
            if ( isdefined( session.ramp.interact ) ) { level.interacts = arrayremove( level.interacts, session.ramp.interact ); session.ramp.interact delete(); }
            if ( isdefined( session.ramp.mdl ) ) session.ramp.mdl delete();
            if ( isdefined( level.zrp_copies ) ) level.zrp_copies = arrayremove( level.zrp_copies, session.ramp );
        }
        for ( level.owc_vri = session.spawn; level.owc_vri < ( session.spawn_end ?? level.owc_vsp.size ); level.owc_vri++ )
        {
            level.owc_vsp[ level.owc_vri ] = undefined;
        }
    }
    foreach ( machine in level.owc_vgone_perks )
    {
        if ( isdefined( level.owc_perk_list ) ) level.owc_perk_list = arrayremove( level.owc_perk_list, machine );
        if ( isdefined( level.a_s_perk_machines ) ) level.a_s_perk_machines = arrayremove( level.a_s_perk_machines, machine );
    }
    if ( isdefined( level.owc_ptl ) )
    {
        level.owc_ptl_live = [];
        level.owc_ptxt = "";
        foreach ( pt in level.owc_ptl )
        {
            if ( !isdefined( pt ) || istrue( pt.owc_gone ) ) continue;
            pt.idx = level.owc_ptl_live.size;
            level.owc_ptxt = pt.idx ? level.owc_ptxt + "|" + pt.owc_text : pt.owc_text;
            level.owc_ptl_live[ level.owc_ptl_live.size ] = pt;
        }
        level.owc_ptl = level.owc_ptl_live;
        setdvar( @"vega_owc_ptxt", level.owc_ptxt );
    }
    level.owc_vsp_live = [];
    foreach ( spawnpoint in level.owc_vsp )
    {
        if ( isdefined( spawnpoint ) ) level.owc_vsp_live[ level.owc_vsp_live.size ] = spawnpoint;
    }
    level.owc_vsp = level.owc_vsp_live;
    if ( level.owc_vsp.size > 0 ) owc_variant_spawns();
    else if ( isdefined( level.owc_vbase_spawns ) && isdefined( level.zone_spawn_locations ) )
    {
        for ( level.owc_vri = 0; level.owc_vri < min( level.owc_vbase_spawns.size, level.zone_spawn_locations.size ); level.owc_vri++ )
        {
            if ( !isdefined( level.owc_vbase_spawns[ level.owc_vri ] ) || !isdefined( level.zone_spawn_locations[ level.owc_vri ] ) ) continue;
            level.zone_spawn_locations[ level.owc_vri ].origin = level.owc_vbase_spawns[ level.owc_vri ][ 0 ];
            level.zone_spawn_locations[ level.owc_vri ].angles = level.owc_vbase_spawns[ level.owc_vri ][ 1 ];
            level.zone_spawn_locations[ level.owc_vri ].script_animation = level.owc_vbase_spawns[ level.owc_vri ][ 2 ];
            level.zone_spawn_locations[ level.owc_vri ].script_aianimset = level.owc_vbase_spawns[ level.owc_vri ][ 3 ];
            level.zone_spawn_locations[ level.owc_vri ].owc_walk = level.owc_vbase_spawns[ level.owc_vri ][ 4 ];
        }
    }
    level.owc_vround_sessions = [];
}

function owc_v_scrstep( name )
{
    if ( isdefined( level.owc_msz[ "scr:" + name ] ) ) return level.owc_msz[ "scr:" + name ];
    level.owc_msz[ "scrt:" + name ] = 0;
    level.owc_ssv = getdvarint( @"owc_clip_w", 64 ) * getdvarint( @"owc_clip_overlap", 85 ) / 100;
    level.owc_sst = spawnscriptable( name, level.owc_center + ( 0, 0, 2000 ), ( 0, 0, 0 ) );
    if ( isdefined( level.owc_sst ) )
    {
        wait 0.05;
        level.owc_ssh = level.owc_sst getboundshalfsize();
        if ( isdefined( level.owc_ssh ) && max( level.owc_ssh[ 0 ], level.owc_ssh[ 1 ] ) > 8 ) level.owc_ssv = 2 * max( level.owc_ssh[ 0 ], level.owc_ssh[ 1 ] ) * 0.95;
        if ( isdefined( level.owc_ssh ) && level.owc_ssh[ 1 ] > level.owc_ssh[ 0 ] ) level.owc_msz[ "scrt:" + name ] = 90;
        level.owc_sst freescriptable();
    }
    if ( issubstr( name, "garage_door" ) ) level.owc_msz[ "scrt:" + name ] = 90;
    if ( level.owc_ssv < 8 ) level.owc_ssv = 8;
    level.owc_msz[ "scr:" + name ] = level.owc_ssv;
    return level.owc_ssv;
}

function owc_v_scrcol( p0, p1, segyaw, name )
{
    level.owc_scw = owc_v_scrstep( name );
    segyaw = segyaw + level.owc_msz[ "scrt:" + name ];
    level.owc_sclen = distance2d( p0, p1 );
    level.owc_sck = int( level.owc_sclen / level.owc_scw + 0.5 );
    if ( level.owc_sck < 1 ) level.owc_sck = 1;
    level.owc_scdir = anglestoforward( ( 0, vectortoangles( p1 - p0 )[ 1 ], 0 ) );
    for ( level.owc_scj = 0; level.owc_scj < level.owc_sck; level.owc_scj++ )
    {
        level.owc_scp = spawnscriptable( name, p0 + level.owc_scdir * ( level.owc_sclen * ( level.owc_scj + 0.5 ) / level.owc_sck ) + ( 0, 0, 8 ), ( 0, segyaw, 0 ) );
        if ( !isdefined( level.owc_scp ) ) { level.owc_spawnfail++; continue; }
        level.owc_clips++;
        level.owc_walls[ level.owc_walls.size ] = level.owc_scp;
    }
}

function owc_v_size( model )
{
    if ( isdefined( level.owc_msz[ model ] ) ) return level.owc_msz[ model ];
    level.owc_mres = [ ( 64, 8, 64 ), ( 0, 0, 64 ) ];
    level.owc_msz[ model ] = level.owc_mres;
    level.owc_mh = getxmodelboundshalfsize( model );
    level.owc_mm = getxmodelboundsmidpoint( model );
    if ( isdefined( level.owc_mh ) && level.owc_mh[ 2 ] > 0.5 )
    {
        level.owc_mres = [ level.owc_mh, isdefined( level.owc_mm ) ? level.owc_mm : ( 0, 0, level.owc_mh[ 2 ] ) ];
        level.owc_mok[ model ] = 1;
        level.owc_msz[ model ] = level.owc_mres;
    }
    return level.owc_mres;
}

function owc_v_wall()
{
    level.owc_vp0 = owc_v_floor( ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
    level.owc_vp1 = ( level.owc_ve[ 5 ], level.owc_ve[ 6 ], level.owc_vp0[ 2 ] );
    level.owc_vlen = distance2d( level.owc_vp0, level.owc_vp1 );
    if ( level.owc_vlen < 1 ) return;
    level.owc_vyaw = vectortoangles( level.owc_vp1 - level.owc_vp0 )[ 1 ];
    level.owc_vwindow = level.owc_ve[ 0 ] == "window";
    if ( level.owc_vwindow && !isdefined( level.owc_vwin ) ) level.owc_vwin = level.owc_ve;
    level.owc_vvish = undefined;
    level.owc_vcol = level.owc_ve.size > 12 ? level.owc_ve[ 12 ] : "";
    level.owc_vself = !level.owc_vwindow && level.owc_ve[ 8 ] && level.owc_vcol == "" && level.owc_ve[ 7 ] != "" && istrue( level.owc_solid[ level.owc_ve[ 7 ] ] );
    level.owc_vselfzm = level.owc_vself && level.owc_ve[ 9 ];
    level.owc_vpitch = level.owc_ve.size > 16 ? level.owc_ve[ 16 ] : 0;
    level.owc_vroll = level.owc_ve.size > 17 ? level.owc_ve[ 17 ] : 0;
    if ( !level.owc_vwindow && level.owc_ve[ 7 ] != "" ) owc_v_visual( level.owc_ve[ 7 ], level.owc_vp0, level.owc_vp1, level.owc_ve[ 4 ], level.owc_ve[ 10 ], level.owc_vpitch, level.owc_vroll );
    level.owc_vnamed = undefined;
    if ( level.owc_vcol != "" ) { level.owc_vna = getentarray( level.owc_vcol, "targetname" ); if ( level.owc_vna.size > 0 ) level.owc_vnamed = level.owc_vna[ 0 ]; }
    level.owc_vcolh = level.owc_vwindow ? 150 : ( isdefined( level.owc_vvish ) ? level.owc_vvish : level.owc_ve[ 10 ] );
    if ( !level.owc_ve[ 8 ] || level.owc_vself ) return owc_v_nav_only();
    if ( isdefined( level.owc_vnamed ) && level.owc_vnamed.classname == "script_brushmodel" ) owc_v_brushcol( level.owc_vnamed, level.owc_vp0, level.owc_vp1, level.owc_vcolh, level.owc_vwindow || !level.owc_ve[ 9 ] );
    else if ( level.owc_vcol != "" ) owc_v_scrcol( level.owc_vp0, level.owc_vp1, level.owc_vyaw + level.owc_ve[ 4 ], level.owc_vcol );
    else if ( isdefined( level.owc_vdonor ) ) owc_v_brushcol( level.owc_vdonor, level.owc_vp0, level.owc_vp1, level.owc_vcolh, level.owc_vwindow || !level.owc_ve[ 9 ] );
    else level.owc_vnocol++;
    owc_v_nav_only();
}

function owc_v_nav_only()
{
    if ( level.owc_ve[ 9 ] && !level.owc_vwindow ) owc_v_navblock( level.owc_vp0, level.owc_vp1 );
}

function owc_v_visual( model, p0, p1, turn, height, pitch, roll )
{
    level.owc_vs = owc_v_size( model );
    level.owc_vh = level.owc_vs[ 0 ];
    level.owc_vm = level.owc_vs[ 1 ];
    level.owc_vlen2 = distance2d( p0, p1 );
    level.owc_vdir = anglestoforward( ( 0, vectortoangles( p1 - p0 )[ 1 ], 0 ) );
    level.owc_vmyaw = vectortoangles( p1 - p0 )[ 1 ] + turn;
    level.owc_vstep = 2 * max( level.owc_vh[ 0 ], level.owc_vh[ 1 ] );
    if ( level.owc_vh[ 1 ] > level.owc_vh[ 0 ] ) level.owc_vmyaw = level.owc_vmyaw + 90;
    if ( int( abs( turn ) + 0.5 ) % 180 == 90 ) level.owc_vstep = 2 * min( level.owc_vh[ 0 ], level.owc_vh[ 1 ] );
    if ( level.owc_vstep < 8 ) level.owc_vstep = 8;
    level.owc_vk = int( level.owc_vlen2 / level.owc_vstep + 0.5 );
    if ( level.owc_vk < 1 ) level.owc_vk = 1;
    level.owc_vrows = int( height / ( 2 * level.owc_vh[ 2 ] ) + 0.5 );
    if ( level.owc_vrows < 1 ) level.owc_vrows = 1;
    level.owc_vvish = level.owc_vrows * 2 * level.owc_vh[ 2 ];
    level.owc_vc = cos( level.owc_vmyaw );
    level.owc_vsn = sin( level.owc_vmyaw );
    level.owc_voff = ( level.owc_vm[ 0 ] * level.owc_vc - level.owc_vm[ 1 ] * level.owc_vsn, level.owc_vm[ 0 ] * level.owc_vsn + level.owc_vm[ 1 ] * level.owc_vc, level.owc_vm[ 2 ] - level.owc_vh[ 2 ] );
    for ( level.owc_vr = 0; level.owc_vr < level.owc_vrows; level.owc_vr++ )
    {
        for ( level.owc_vj = 0; level.owc_vj < level.owc_vk; level.owc_vj++ )
        {
            level.owc_vpos = p0 + level.owc_vdir * ( level.owc_vlen2 * ( level.owc_vj + 0.5 ) / level.owc_vk ) + ( 0, 0, 2 * level.owc_vh[ 2 ] * level.owc_vr ) - level.owc_voff;
            level.owc_vw = spawn( "script_model", level.owc_vpos );
            if ( !isdefined( level.owc_vw ) ) { level.owc_spawnfail++; continue; }
            level.owc_vw setmodel( model );
            level.owc_vw.angles = ( pitch, level.owc_vmyaw, roll );
            if ( istrue( level.owc_vself ) )
            {
                level.owc_vw solid();
                if ( level.owc_vselfzm ) level.owc_vw disconnectpaths();
                level.owc_clips++;
            }
            else level.owc_vw notsolid();
            level.owc_walls[ level.owc_walls.size ] = level.owc_vw;
        }
    }
}

function owc_v_navblock( p0, p1 )
{
    level.owc_nlen = distance2d( p0, p1 );
    level.owc_nk = int( level.owc_nlen / 128 ) + 1;
    level.owc_nyaw = vectortoangles( p1 - p0 )[ 1 ];
    level.owc_ndir = anglestoforward( ( 0, level.owc_nyaw, 0 ) );
    for ( level.owc_nj = 0; level.owc_nj < level.owc_nk; level.owc_nj++ )
    {
        level.owc_npt = p0 + level.owc_ndir * ( level.owc_nlen * ( level.owc_nj + 0.5 ) / level.owc_nk );
        level.owc_nnm = getclosestpointonnavmesh( level.owc_npt );
        if ( !isdefined( level.owc_nnm ) || distance2d( level.owc_nnm, level.owc_npt ) > 96 || abs( level.owc_nnm[ 2 ] - level.owc_npt[ 2 ] ) > 96 ) continue;
        level.owc_nav = createnavobstaclebybounds( level.owc_npt + ( 0, 0, 60 ), ( level.owc_nlen / level.owc_nk + 8, 40, 140 ), ( 0, level.owc_nyaw, 0 ) );
        if ( isdefined( level.owc_nav ) ) level.owc_navobs[ level.owc_navobs.size ] = level.owc_nav;
    }
}

function owc_v_spawn()
{
    level.owc_vsp_o = owc_v_floor( ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
    level.owc_vsp_n = getclosestpointonnavmesh( level.owc_vsp_o );
    if ( isdefined( level.owc_vsp_n ) && distance( level.owc_vsp_n, level.owc_vsp_o ) < getdvarint( @"owc_spawn_snap", 96 ) ) level.owc_vsp_o = level.owc_vsp_n;
    if ( level.owc_ve.size > 17 && level.owc_ve[ 17 ] )
    {
        level.owc_vsp_o = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
        level.owc_vsp_w = ( level.owc_ve[ 14 ], level.owc_ve[ 15 ], level.owc_ve[ 16 ] );
        level.owc_vsp_n = getclosestpointonnavmesh( level.owc_vsp_w );
        if ( isdefined( level.owc_vsp_n ) && distance( level.owc_vsp_n, level.owc_vsp_w ) < 128 ) level.owc_vsp_w = level.owc_vsp_n;
        level.owc_vsp[ level.owc_vsp.size ] = [ level.owc_vsp_o, ( 0, level.owc_ve[ 4 ], 0 ), level.owc_vsp_w ];
        if ( !istrue( level.owc_walk_cb ) ) { level.owc_walk_cb = 1; level callback::add( "on_zombie_ai_spawned", &owc_walk_spawned ); }
        return;
    }
    level.owc_vsp[ level.owc_vsp.size ] = [ level.owc_vsp_o, ( 0, level.owc_ve[ 4 ], 0 ) ];
}

function owc_walk_spawned( params )
{
    if ( !isdefined( self.spawn_loc ) || !isdefined( self.spawn_loc.owc_walk ) ) return;
    self thread owc_walk_run( self.spawn_loc.owc_walk );
}

function owc_walk_run( dest )
{
    self endon( #"death" );
    self.owc_wd = dest;
    wait getdvarint( @"owc_walk_delay_ms", 1000 ) / 1000;
    self.owc_wm = utility::spawn_tag_origin( self.origin, ( 0, vectortoangles( self.owc_wd - self.origin )[ 1 ], 0 ) );
    if ( !isdefined( self.owc_wm ) ) return;
    self.owc_wm thread owc_walk_tag_watch( self );
    self val::set( "owc_walk", "ignore_cleanup", 1 );
    self linkto( self.owc_wm );
    self.owc_wt = max( 0.2, distance( self.origin, self.owc_wd ) / getdvarint( @"owc_walk_speed", 90 ) );
    self.owc_wm moveto( self.owc_wd, self.owc_wt );
    wait self.owc_wt;
    self unlink();
    self.owc_wm delete();
    self val::reset( "owc_walk", "ignore_cleanup" );
}

function owc_walk_tag_watch( ai )
{
    self endon( #"death" );
    ai waittill( #"death" );
    self delete();
}

function owc_variant_spawns()
{
    if ( !isdefined( level.owc_vsp ) || level.owc_vsp.size == 0 || !isdefined( level.zone_spawn_locations ) ) return;
    level.owc_locs = [];
    level.owc_vsi = 0;
    foreach ( loc in level.zone_spawn_locations )
    {
        if ( !isdefined( loc ) || isdefined( loc.owc_vspecial ) ) continue;
        loc.origin = level.owc_vsp[ level.owc_vsi % level.owc_vsp.size ][ 0 ];
        loc.angles = level.owc_vsp[ level.owc_vsi % level.owc_vsp.size ][ 1 ];
        loc.script_animation = undefined;
        loc.script_aianimset = undefined;
        loc.owc_walk = level.owc_vsp[ level.owc_vsi % level.owc_vsp.size ][ 2 ];
        level.owc_locs[ level.owc_locs.size ] = loc;
        level.owc_vsi++;
    }
    owc_apply();
}

function owc_v_corridor()
{
    level.owc_hole_pa = ( level.owc_vwin[ 1 ], level.owc_vwin[ 2 ], level.owc_vwin[ 3 ] );
    level.owc_hole_pb = ( level.owc_vwin[ 5 ], level.owc_vwin[ 6 ], level.owc_vwin[ 3 ] );
    level.owc_cam = vectortoangles( level.owc_hole_pb - level.owc_hole_pa )[ 1 ] + 90;
    if ( vectordot( anglestoforward( ( 0, level.owc_cam, 0 ) ), ( level.owc_hole_pa + level.owc_hole_pb ) / 2 - level.owc_center ) < 0 ) level.owc_cam = level.owc_cam + 180;
    level.owc_vcm = level.owc_vwin[ 7 ] != "" ? level.owc_vwin[ 7 ] : level.owc_var.wall;
    if ( level.owc_vcm != "" ) setdvar( @"owc_wall_look", level.owc_vcm );
    level.owc_step = 250;
    if ( level.owc_vcm != "" )
    {
        level.owc_vs = owc_v_size( level.owc_vcm );
        level.owc_step = int( 2 * max( level.owc_vs[ 0 ][ 0 ], level.owc_vs[ 0 ][ 1 ] ) );
        if ( level.owc_step < 32 ) level.owc_step = 32;
    }
    if ( getdvar( @"owc_corr_z", "" ) == "" ) setdvar( @"owc_corr_z", "0" );
    if ( getdvar( @"owc_corr_in", "" ) == "" ) setdvar( @"owc_corr_in", "0" );
    owc_build_corridor();
}

function owc_v_machine()
{
    level.owc_xnosink = 0;
    level.owc_vo = owc_v_floor( ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
    level.owc_vy = level.owc_ve[ 4 ];
    level.owc_vt = level.owc_ve[ 0 ];
    if ( level.owc_vt == "box" )
    {
        owc_spawn_box( level.owc_vo, level.owc_vy );
        if ( level.owc_vdlist.size > 0 ) owc_v_boxcol( owc_v_fit_donor( ( 100, 44, 48 ) ), level.owc_vo, level.owc_vy, ( 100, 44, 48 ), 0 );
        return;
    }
    if ( level.owc_vt == "armor" ) { owc_spawn_armor( level.owc_vo, level.owc_vy ); return; }
    if ( level.owc_vt == "rampage" )
    {
        if ( istrue( level.owc_rq_done ) && isdefined( level.owc_rampage_source ) )
        {
            owc_spawn_rampage( ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] + 24 ), level.owc_vy );
            if ( isdefined( level.owc_rampage ) && isdefined( level.owc_rampage.interact ) ) level.owc_vramp = level.owc_rampage;
            return;
        }
        if ( !isdefined( level.owc_rq ) ) { level.owc_rq = []; level thread owc_rampage_queue(); }
        level.owc_rq[ level.owc_rq.size ] = [ ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] + 24 ), level.owc_vy ];
        return;
    }
    if ( level.owc_vt == "ammo" )
    {
        level.owc_vam = spawnstruct();
        level.owc_vam.origin = level.owc_vo;
        level.owc_vam.angles = ( 0, level.owc_vy, 0 );
        level.owc_vam.zmo_copy = 1;
        level thread ammo_cache::spawn_ammo_cache_at_struct( level.owc_vam );
        if ( level.owc_vdlist.size > 0 ) owc_v_boxcol( owc_v_fit_donor( ( 32, 48, 40 ) ), level.owc_vo, level.owc_vy, ( 32, 48, 40 ), 0 );
        return;
    }
    level.owc_vms = spawnstruct();
    level.owc_vms.origin = level.owc_vo;
    level.owc_vms.angles = ( 0, level.owc_vy, 0 );
    if ( level.owc_vt == "perk" )
    {
        level.owc_vrefs = [ "specialty_juggernog", "specialty_quickrevive", "specialty_speedcola", "specialty_staminup",
            "specialty_deadshot", "specialty_elemental_pop", "specialty_phd_flopper", "specialty_death_perception",
            "specialty_vulture_aid", "specialty_m_mod", "specialty_d_mod", "specialty_w_mod", "specialty_y_mod", "specialty_z_mod" ];
        level.owc_vms.script_noteworthy = level.owc_ve[ 11 ];
        level.owc_vms.owc_always_on = 1;
        level.owc_vms.owc_idx = 0;
        for ( level.owc_vpi = 0; level.owc_vpi < level.owc_vrefs.size; level.owc_vpi++ )
        {
            if ( level.owc_vrefs[ level.owc_vpi ] == level.owc_ve[ 11 ] ) level.owc_vms.owc_idx = level.owc_vpi;
        }
        level.owc_vms thread owc_perk_machine();
    }
     else if ( level.owc_vt == "pap" )
    {
        level.owc_vms.script_start = 1;
        if ( level.owc_var.map == "zm_sat_scarab" ) standard_pap_bundle();
        level.owc_vms pack_a_punch::init_pap_machine( undefined );
        owc_v_pap_fx_add( level.owc_vms.origin, level.owc_vms.angles, level.owc_ve[ 1 ] + "," + level.owc_ve[ 2 ] );
        if ( isdefined( level.owc_ve[ 7 ] ) && level.owc_ve[ 7 ] != "" )
        {
            level.owc_vms thread owc_v_pap_custom_model( level.owc_ve[ 7 ] );
        }
    }
    else if ( level.owc_vt == "gobblegum" ) level.owc_vms bgb_machine::function_9a3e81eb8357ad32( undefined );
    else if ( level.owc_vt == "wunderfizz" )
    {
        if ( !isdefined( level.var_1d3d915cc555bf38 ) ) level.var_1d3d915cc555bf38 = [];
        level.var_1d3d915cc555bf38[ "specialty_choice" ] = 1;
        level.owc_paid = spawnstruct();
        level.owc_paid.script_currency = #"essence";
        level.var_865fa84b8f7cc220 = 1;
        level.owc_vms thread perk_machines::function_e3d3bfcc06c89350( level.owc_paid );
    }
    else if ( level.owc_vt == "crafting" ) level.owc_vms crafting_table::spawn_crafting_table();
    else if ( level.owc_vt == "arsenal" )
    {
        level.owc_vms.script_start = 1;
        level.owc_vms thread arsenal::init_arsenal_machine( undefined );
    }
}

function owc_v_spawn_fx()
{
    if ( !isdefined( level.owc_var.sfx ) ) return;
    level.owc_sfxk = level.owc_ve[ 0 ] + "," + level.owc_ve[ 1 ] + "," + level.owc_ve[ 2 ];
    if ( !isdefined( level.owc_var.sfx[ level.owc_sfxk ] ) ) return;
    if ( !isdefined( level.owc_sfxdone ) ) level.owc_sfxdone = [];
    if ( isdefined( level.owc_sfxdone[ level.owc_sfxk ] ) ) return;
    level.owc_sfxdone[ level.owc_sfxk ] = 1;
    level.owc_sfxh = loadfxasset( level.owc_var.sfx[ level.owc_sfxk ] );
    if ( isdefined( level.owc_sfxh ) ) playfx( level.owc_sfxh, ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
}

function owc_v_pap_fx_add( pos, ang, key )
{
    if ( !isdefined( level.owc_var.pfx ) || !isdefined( level.owc_var.pfx[ key ] ) ) return;
    level.owc_pfxh = loadfxasset( level.owc_var.pfx[ key ] );
    if ( !isdefined( level.owc_pfxh ) ) return;
    if ( !isdefined( level.owc_papfx ) ) { level.owc_papfx = []; level thread owc_v_pap_fx_watch(); }
    level.owc_pfxs = spawnstruct();
    level.owc_pfxs.origin = pos;
    level.owc_pfxs.angles = isdefined( ang ) ? ang : ( 0, 0, 0 );
    level.owc_pfxs.fx = level.owc_pfxh;
    level.owc_papfx[ level.owc_papfx.size ] = level.owc_pfxs;
}

function owc_v_pap_fx_watch()
{
    level endon( #"game_ended" );
    while ( true )
    {
        level waittill( #"pap_used" );
        level.owc_pfxbest = undefined;
        level.owc_pfxd = 40000;
        foreach ( m in level.owc_papfx )
        {
            foreach ( player in level.players )
            {
                if ( isdefined( player ) && distancesquared( player.origin, m.origin ) < level.owc_pfxd ) { level.owc_pfxd = distancesquared( player.origin, m.origin ); level.owc_pfxbest = m; }
            }
        }
        if ( isdefined( level.owc_pfxbest ) ) playfx( level.owc_pfxbest.fx, level.owc_pfxbest.origin + ( 0, 0, 48 ), anglestoforward( level.owc_pfxbest.angles ), ( 0, 0, 1 ) );
    }
}

function owc_v_ncfd_ready()
{
    return true;
}

function owc_v_boss_altar()
{
    level.owc_bap = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
    if ( level.owc_ve[ 7 ] != "" )
    {
        level.owc_bam = spawn( "script_model", level.owc_bap );
        if ( isdefined( level.owc_bam ) ) { level.owc_bam setmodel( level.owc_ve[ 7 ] ); level.owc_bam.angles = ( 0, level.owc_ve[ 4 ], 0 ); level.owc_walls[ level.owc_walls.size ] = level.owc_bam; }
    }
    level.owc_bname = [];
    level.owc_bname[ "phobos" ] = "Z-Rex"; level.owc_bname[ "triton" ] = "The Guardian"; level.owc_bname[ "neptune" ] = "Caltheris"; level.owc_bname[ "weyward" ] = "The Warden";
    level.owc_bkey = isdefined( level.owc_bname[ level.owc_ve[ 11 ] ] ) ? level.owc_ve[ 11 ] : "phobos";
    level.owc_btoy = [];
    level.owc_btoy[ "phobos" ] = [ "sat_zm_phobos_tiny", 3.7, 90 ]; level.owc_btoy[ "triton" ] = [ "sat_zm_triton_gtoy", 3, 0 ];
    level.owc_btoy[ "neptune" ] = [ "sat_zm_neptune_1_tiny", 3.3, 0 ]; level.owc_btoy[ "weyward" ] = [ "sat_zm_npc_obsidian_tiny", 2, 0 ];
    level.owc_bt = level.owc_btoy[ level.owc_bkey ];
    level.owc_btm = spawn( "script_model", level.owc_bap + ( 0, 0, level.owc_ve[ 7 ] != "" ? 34.6 : 0 ) );
    if ( isdefined( level.owc_btm ) )
    {
        level.owc_btm setscale( level.owc_bt[ 1 ] );
        level.owc_btm setmodel( level.owc_bt[ 0 ] );
        level.owc_btm.angles = ( 0, level.owc_ve[ 4 ] + 90 + level.owc_bt[ 2 ], 0 );
        level.owc_btm notsolid();
        level.owc_walls[ level.owc_walls.size ] = level.owc_btm;
    }
    if ( !isdefined( level.owc_ptl ) ) level.owc_ptl = [];
    level.owc_pt = spawnstruct();
    level.owc_pt.origin = level.owc_bap;
    level.owc_pt.owc_boss = level.owc_bkey;
    level.owc_pt.owc_yaw = level.owc_ve[ 4 ];
    level.owc_pt.idx = level.owc_ptl.size;
    level.owc_ptl[ level.owc_ptl.size ] = level.owc_pt;
    level.owc_btxt = level.owc_ve[ 12 ] != "" ? level.owc_ve[ 12 ] : "Summon " + level.owc_bname[ level.owc_bkey ];
    level.owc_pt.owc_text = level.owc_btxt;
    level.owc_ptxt = ( level.owc_pt.idx ? level.owc_ptxt + "|" : "" ) + level.owc_btxt;
    setdvar( @"vega_owc_ptxt", level.owc_ptxt );
    if ( !istrue( level.owc_pt_loop ) ) { level.owc_pt_loop = 1; level thread owc_portal_text_loop(); }
}

function owc_v_boss_use( player )
{
    if ( isdefined( self.owc_boss_ai ) && isalive( self.owc_boss_ai ) ) { player iprintlnbold( "The boss is already here" ); return; }
    level.owc_bsp = self.origin + anglestoforward( ( 0, self.owc_yaw, 0 ) ) * 200;
    level.owc_bsy = self.owc_yaw + 180;
    level.owc_bsd = -1;
    foreach ( row in level.owc_var.el )
    {
        if ( row[ 0 ] != "boss_spawn" ) continue;
        level.owc_bsr = ( row[ 1 ], row[ 2 ], row[ 3 ] );
        if ( level.owc_bsd >= 0 && distancesquared( level.owc_bsr, self.origin ) >= level.owc_bsd ) continue;
        level.owc_bsd = distancesquared( level.owc_bsr, self.origin );
        level.owc_bsp = level.owc_bsr;
        level.owc_bsy = row[ 4 ];
    }
    level.owc_bspn = [];
    level.owc_bspn[ "phobos" ] = "sat_spawner_zombie_phobos_zm"; level.owc_bspn[ "triton" ] = "t10_spawner_zombie_triton"; level.owc_bspn[ "neptune" ] = "sat_spawner_zombie_neptune_zm"; level.owc_bspn[ "weyward" ] = "sat_spawner_zombie_weyward_zm";
    level.owc_bteam = isdefined( level.zombie_team ) ? level.zombie_team : "team_two_hundred";
    self.owc_boss_ai = agent_manager::spawn_agent( level.owc_bspn[ self.owc_boss ], level.owc_bsp, ( 0, level.owc_bsy, 0 ), level.owc_bteam );
    if ( !isdefined( self.owc_boss_ai ) && self.owc_boss == "weyward" ) self.owc_boss_ai = agent_manager::spawn_agent( "zombie_weyward", level.owc_bsp, ( 0, level.owc_bsy, 0 ), level.owc_bteam );
    if ( !isdefined( self.owc_boss_ai ) ) { player iprintlnbold( "The boss could not be summoned" ); return; }
    self.owc_boss_ai.ignore_enemy_count = 0;
    self.owc_boss_ai.b_ignore_round_timeout_cleanup = 1;
}

function owc_v_pap_custom_model( model )
{
    level endon( #"game_ended" );
    wait 0.5;
    level.owc_pap_src = undefined;
    if ( isdefined( self.interact ) ) level.owc_pap_src = self;
    if ( isdefined( self.mdl_pap_machine ) )
    {
        if ( !isdefined( level.owc_pap_src ) && isdefined( self.mdl_pap_machine.interact ) ) level.owc_pap_src = self.mdl_pap_machine;
        self.mdl_pap_machine setorigin( self.origin - ( 0, 0, 160 ) );
    }
    foreach ( s in getscriptablearray( "scriptable", "code_classname" ) )
    {
        if ( isdefined( s ) && isdefined( s.origin ) && distance( s.origin, self.origin ) < 32 )
        {
            if ( !isdefined( level.owc_pap_src ) && isdefined( s.interact ) ) level.owc_pap_src = s;
            s setorigin( s.origin - ( 0, 0, 160 ) );
        }
    }
    foreach ( ent in getentarray( "script_model", "classname" ) )
    {
        if ( isdefined( ent ) && isdefined( ent.origin ) && distance( ent.origin, self.origin ) < 32 )
        {
            if ( !isdefined( level.owc_pap_src ) && isdefined( ent.interact ) ) level.owc_pap_src = ent;
            ent hide();
        }
    }
    self.owc_pap_custom = spawn( "script_model", self.origin );
    if ( isdefined( self.owc_pap_custom ) )
    {
        self.owc_pap_custom setmodel( model );
        self.owc_pap_custom.angles = self.angles;
        self.owc_pap_custom notsolid();
        level.owc_walls[ level.owc_walls.size ] = self.owc_pap_custom;
        self.owc_pap_use = zm_quest::spawn_scriptable_interaction( self.origin + ( 0, 0, 40 ), &owc_v_pap_proxy_use, &owc_v_pap_proxy_hint, "medium_anyanglefov" );
        if ( isdefined( self.owc_pap_use ) )
        {
            self.owc_pap_use.pap_src = level.owc_pap_src;
            self.owc_pap_use.pap_struct = self;
        }
    }
}

function owc_v_pap_proxy_hint( interact, player )
{
    if ( isdefined( player ) && istrue( player.interactions_disabled ) ) return { #string:&"", #type:"HINT_NOBUTTON" };
    if ( isdefined( interact.pap_src ) && isdefined( interact.pap_src.interact ) && isdefined( interact.pap_src.interact.interact_hint_callback ) )
    {
        return [[ interact.pap_src.interact.interact_hint_callback ]]( interact.pap_src.interact, player );
    }
    return { #string:&"ZOMBIE/PACK_A_PUNCH_WEAPON", #type:"HINT_BUTTON" };
}

function owc_v_pap_proxy_use( player )
{
    if ( isdefined( self.pap_src ) && isdefined( self.pap_src.interact ) && isdefined( self.pap_src.interact.interact_use_callbacks ) && self.pap_src.interact.interact_use_callbacks.size > 0 )
    {
        self.pap_src [[ self.pap_src.interact.interact_use_callbacks[ 0 ] ]]( player );
        return;
    }
    if ( isdefined( self.pap_struct ) )
    {
        self.pap_struct notify( #"trigger", { #activator:player } );
    }
}

function owc_v_portal()
{
    if ( level.owc_ve.size < 17 || !level.owc_ve[ 16 ] ) return;
    level.owc_portal_pos = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
    level.owc_portal_dst = ( level.owc_ve[ 5 ], level.owc_ve[ 6 ], level.owc_ve[ 14 ] );
    level.owc_portal_yaw = level.owc_ve[ 15 ];
    level.owc_portal_model = level.owc_ve[ 7 ];
    if ( level.owc_var.map == "zm_sat_scarab" && level.owc_portal_model == "sat_zm_scarab_we_a_p_e" )
    {
        level.owc_portal_visual = spawnscriptable( %"sat_zm_scarab_we_a_p_e", level.owc_portal_pos, ( 0, level.owc_ve[ 4 ], 0 ) );
        if ( isdefined( level.owc_portal_visual ) ) level.owc_portal_visual setscriptablepartstate( "base", "idle" );
    }
    else if ( issubstr( level.owc_portal_model, "relic_portal:" ) )
    {
        level.owc_portal_visual = spawnscriptable( "zm_relic_portals", level.owc_portal_pos, ( 0, level.owc_ve[ 4 ], 0 ) );
        if ( isdefined( level.owc_portal_visual ) ) level.owc_portal_visual thread owc_relic_portal_color( getsubstr( level.owc_portal_model, 13 ) + "_portal" );
    }
    else if ( level.owc_portal_model == "scarab_phone_portal" ) level thread owc_portal_phone_visual( level.owc_portal_pos, level.owc_ve[ 4 ] );
    else if ( level.owc_portal_model == "exfil_booth_portal" || level.owc_portal_model == "exfil_booth_portal_blue" )
    {
        level.owc_ebs = spawnscriptable( "zm_sat_exfil_phone_booth_scarab", level.owc_portal_pos, ( 0, level.owc_ve[ 4 ], 0 ) );
        if ( !isdefined( level.owc_ebs ) ) level.owc_ebs = spawnscriptable( "zm_sat_exfil_phone_booth", level.owc_portal_pos, ( 0, level.owc_ve[ 4 ], 0 ) );
        if ( isdefined( level.owc_ebs ) ) level.owc_ebs thread owc_exfil_booth_on( level.owc_portal_model == "exfil_booth_portal_blue" ? "exit_custom" : "exit" );
    }
    else if ( issubstr( level.owc_portal_model, "scriptable:" ) ) level.owc_portal_visual = spawnscriptable( getsubstr( level.owc_portal_model, 11 ), level.owc_portal_pos, ( 0, level.owc_ve[ 4 ], 0 ) );
    else if ( level.owc_portal_model != "" )
    {
        level.owc_portal_visual = spawn( "script_model", level.owc_portal_pos );
        if ( isdefined( level.owc_portal_visual ) )
        {
            level.owc_portal_visual setmodel( level.owc_portal_model );
            level.owc_portal_visual.angles = ( 0, level.owc_ve[ 4 ], 0 );
            level.owc_portal_visual notsolid();
        }
    }
    if ( level.owc_ve.size > 19 && isstring( level.owc_ve[ 19 ] ) && level.owc_ve[ 19 ] != "" )
    {
        if ( !isdefined( level.owc_ptl ) ) level.owc_ptl = [];
        level.owc_pt = spawnstruct();
        level.owc_pt.origin = level.owc_portal_pos;
        level.owc_pt.owc_dest = level.owc_portal_dst;
        level.owc_pt.owc_dest_yaw = level.owc_portal_yaw;
        level.owc_pt.idx = level.owc_ptl.size;
        level.owc_ptl[ level.owc_ptl.size ] = level.owc_pt;
        level.owc_pt.owc_text = level.owc_ve[ 19 ];
        level.owc_ptxt = ( level.owc_pt.idx ? level.owc_ptxt + "|" : "" ) + level.owc_ve[ 19 ];
        setdvar( @"vega_owc_ptxt", level.owc_ptxt );
        if ( !istrue( level.owc_pt_loop ) ) { level.owc_pt_loop = 1; level thread owc_portal_text_loop(); }
        return;
    }
    level.owc_portal_use = zm_quest::spawn_scriptable_interaction( level.owc_portal_pos, &owc_portal_interact, &owc_portal_hint, "medium_anyanglefov" );
    if ( isdefined( level.owc_portal_use ) )
    {
        level.owc_portal_use.owc_dest = level.owc_portal_dst;
        level.owc_portal_use.owc_dest_yaw = level.owc_portal_yaw;
    }
}

function owc_portal_interact( player )
{
    if ( !isplayer( player ) || !isalive( player ) || !isdefined( self.owc_dest ) ) return;
    level.owc_exit = self.owc_dest + anglestoforward( ( 0, self.owc_dest_yaw, 0 ) ) * 48;
    level.owc_exit_yaw = ( 0, self.owc_dest_yaw, 0 );
    player setorigin( level.owc_exit );
    player setplayerangles( level.owc_exit_yaw );
    player setvelocity( ( 0, 0, 0 ) );
}

function owc_portal_phone_visual( pos, yaw )
{
    level.owc_pps = spawnscriptable( "sat_zm_scarab_portal", pos, ( 0, yaw, 0 ) );
    if ( !isdefined( level.owc_pps ) ) level.owc_pps = spawnscriptable( %"sat_zm_scarab_portal", pos, ( 0, yaw, 0 ) );
    if ( isdefined( level.owc_pps ) )
    {
        level.owc_pps thread owc_portal_states_later();
        return;
    }
    level.owc_pph = loadfxasset( "vfx_sat_levels_scarab_outro_portal_sh0370" );
    if ( !isdefined( level.owc_pph ) ) { return; }
    level.owc_ppe = spawnfx( level.owc_pph, pos, anglestoforward( ( 0, yaw, 0 ) ) );
    if ( !isdefined( level.owc_ppe ) ) { return; }
    triggerfx( level.owc_ppe );
    if ( !isdefined( level.owc_fxents ) ) level.owc_fxents = [];
    level.owc_fxents[ level.owc_fxents.size ] = level.owc_ppe;
}

function owc_portal_states()
{
    if ( self getscriptablehaspart( "base" ) && self getscriptableparthasstate( "base", "on" ) ) self setscriptablepartstate( "base", "on" );
    if ( self getscriptablehaspart( "portal_anim" ) && self getscriptableparthasstate( "portal_anim", "idle" ) ) self setscriptablepartstate( "portal_anim", "idle" );
    else if ( self getscriptablehaspart( "portal_anim" ) && self getscriptableparthasstate( "portal_anim", "on" ) ) self setscriptablepartstate( "portal_anim", "on" );
}

function owc_portal_states_later()
{
    waitframe();
    if ( isdefined( self ) ) owc_portal_states();
}

function owc_ee_is_reward( row )
{
    return isdefined( level.owc_var.eer ) && isdefined( level.owc_var.eer[ row[ 0 ] + "," + row[ 1 ] + "," + row[ 2 ] ] );
}

function owc_ee_init()
{
    if ( isdefined( level.owc_ee ) ) return;
    level.owc_ee = spawnstruct();
    level.owc_ee.targets = [];
    level.owc_ee.total = 0;
    level.owc_ee.placed = 0;
    level.owc_ee.done = 0;
    level thread owc_ee_watch();
}

function owc_ee_target()
{
    if ( level.owc_ve[ 7 ] == "" || issubstr( level.owc_ve[ 7 ], "::" ) ) return;
    owc_ee_init();
    if ( issubstr( level.owc_ve[ 7 ], "scriptable:" ) )
    {
        level.owc_eet = spawn( "script_model", ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
        if ( !isdefined( level.owc_eet ) ) return;
        level.owc_eet setmodel( "tag_origin" );
        level.owc_eet.owc_scrname = getsubstr( level.owc_ve[ 7 ], 11 );
        level.owc_eet.owc_yaw = level.owc_ve[ 4 ];
        level.owc_eet.owc_fx = level.owc_ve[ 11 ];
        level.owc_eet.owc_eeid = level.owc_ve[ 12 ];
        level.owc_eet.owc_shot = 0;
        level.owc_eet.owc_scr = spawnscriptable( level.owc_eet.owc_scrname, level.owc_eet.origin, ( 0, level.owc_eet.owc_yaw, 0 ) );
        level.owc_eet.owc_shown = 1;
        level.owc_eet.owc_fixed = 1;
        level.owc_ee.targets[ level.owc_ee.targets.size ] = level.owc_eet;
        level.owc_ee.total++;
        level.owc_eet thread owc_ee_scr_wait();
        if ( !istrue( level.owc_ee.firewatch ) ) { level.owc_ee.firewatch = 1; level thread owc_ee_fire_watch(); }
        return;
    }
    level.owc_eet = spawn( "script_model", ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] ) );
    if ( !isdefined( level.owc_eet ) ) return;
    level.owc_eet setmodel( level.owc_ve[ 7 ] );
    level.owc_eet.angles = ( 0, level.owc_ve[ 4 ], 0 );
    level.owc_eet.owc_fx = level.owc_ve[ 11 ];
        level.owc_eet.owc_eeid = level.owc_ve[ 12 ];
    level.owc_eet.owc_shown = 0;
    level.owc_eet.owc_shot = 0;
    level.owc_eet hide();
    level.owc_ee.targets[ level.owc_ee.targets.size ] = level.owc_eet;
    level.owc_ee.total++;
    level.owc_eet thread owc_ee_target_wait();
}

function owc_ee_scr_wait()
{
    self endon( #"death" );
    self waittill( #"owc_ee_hit", attacker );
    self.owc_hitby = attacker;
    self owc_ee_collect();
}

function owc_ee_fire_watch()
{
    level endon( #"game_ended" );
    while ( true )
    {
        if ( level.owc_ee.done ) return;
        foreach ( player in level.players ) if ( isdefined( player ) && !istrue( player.owc_ee_firing ) ) player thread owc_ee_player_fire();
        wait 2;
    }
}

function owc_ee_player_fire()
{
    self endon( #"disconnect" );
    if ( istrue( self.owc_ee_firing ) ) return;
    self.owc_ee_firing = 1;
    while ( true )
    {
        self waittill( #"weapon_fired" );
        if ( level.owc_ee.done ) return;
        self.owc_ee_eye = self geteye();
        self.owc_ee_fwd = anglestoforward( self getplayerangles() );
        foreach ( t in level.owc_ee.targets )
        {
            if ( !isdefined( t ) || !t.owc_shown || t.owc_shot || !isdefined( t.owc_scrname ) ) continue;
            self.owc_ee_to = t.origin + ( 0, 0, 8 ) - self.owc_ee_eye;
            self.owc_ee_d = length( self.owc_ee_to );
            if ( self.owc_ee_d > 3000 || self.owc_ee_d < 1 ) continue;
            if ( length( self.owc_ee_to - self.owc_ee_fwd * vectordot( self.owc_ee_to, self.owc_ee_fwd ) ) > 12 || vectordot( self.owc_ee_to, self.owc_ee_fwd ) <= 0 ) continue;
            t notify( #"owc_ee_hit", self );
            break;
        }
    }
}

function owc_ee_target_wait()
{
    self endon( #"death" );
    self solid();
    self setcandamage( 1 );
    self.health = 999999;
    while ( true )
    {
        self waittill( #"damage", amount, attacker );
        self.owc_hitby = attacker;
        self.health = 999999;
        if ( self.owc_shown && isplayer( self.owc_hitby ) ) break;
    }
    self owc_ee_collect();
}

function owc_ee_collect()
{
    self.owc_shot = 1;
    if ( isdefined( self.owc_scr ) ) { self.owc_scr freescriptable(); self.owc_scr = undefined; }
    self.owc_shown = 0;
    if ( self.owc_fx != "" )
    {
        self.owc_fxh = loadfxasset( self.owc_fx );
        if ( isdefined( self.owc_fxh ) ) playfx( self.owc_fxh, self.origin );
    }
    if ( !isdefined( self.owc_hitby.owc_ee_ids ) ) { self.owc_hitby.owc_ee_ids = []; self.owc_hitby.owc_ee_models = []; }
    self.owc_hitby.owc_ee_ids[ self.owc_hitby.owc_ee_ids.size ] = self.owc_eeid ?? "";
    self.owc_hitby.owc_ee_models[ self.owc_hitby.owc_ee_models.size ] = isdefined( self.owc_scrname ) ? "scriptable:" + self.owc_scrname : self.model;
    if ( !isdefined( self.owc_hitby.owc_ee_tgts ) ) self.owc_hitby.owc_ee_tgts = [];
    self.owc_hitby.owc_ee_tgts[ self.owc_hitby.owc_ee_ids.size - 1 ] = self;
    self.owc_carrier = self.owc_hitby;
    self.owc_hitby iprintln( "Item collected (" + self.owc_hitby.owc_ee_ids.size + " carried)" );
    self hide();
    self notsolid();
    self setcandamage( 0 );
}

function owc_ee_watch()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "scriptables_ready" );
    while ( true )
    {
        wait 0.25;
        if ( level.owc_ee.done ) return;
        level.owc_eein = 1;
        foreach ( z in level.owc_var.zones ?? [] ) if ( z[ 6 ] == "ee" ) level.owc_eein = 0;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || !isalive( player ) ) continue;
            foreach ( z in level.owc_var.zones ?? [] ) if ( z[ 6 ] == "ee" && owc_v_point_in_zone( player.origin, z ) ) level.owc_eein = 1;
        }
        foreach ( t in level.owc_ee.targets )
        {
            if ( isdefined( t ) && t.owc_shot && !istrue( t.owc_placed ) && !isdefined( t.owc_carrier ) ) t owc_ee_reset();
            if ( !isdefined( t ) || t.owc_shot || istrue( t.owc_fixed ) || t.owc_shown == level.owc_eein ) continue;
            t.owc_shown = level.owc_eein;
            if ( isdefined( t.owc_scrname ) )
            {
                if ( level.owc_eein ) { t.owc_scr = spawnscriptable( t.owc_scrname, t.origin, ( 0, t.owc_yaw, 0 ) ); }
                else if ( isdefined( t.owc_scr ) ) { t.owc_scr freescriptable(); t.owc_scr = undefined; }
            }
            else if ( level.owc_eein ) t show();
            else t hide();
        }
    }
}

function owc_ee_reset()
{
    self.owc_shot = 0;
    self.owc_hitby = undefined;
    self.owc_carrier = undefined;
    if ( isdefined( self.owc_scrname ) )
    {
        if ( !isdefined( self.owc_scr ) ) self.owc_scr = spawnscriptable( self.owc_scrname, self.origin, ( 0, self.owc_yaw, 0 ) );
        self.owc_shown = 1;
        self thread owc_ee_scr_wait();
        return;
    }
    self.owc_shown = 0;
    self hide();
    self thread owc_ee_target_wait();
}

function owc_ee_place()
{
    owc_ee_init();
    level.owc_eepat = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
    if ( issubstr( level.owc_ve[ 7 ], "scriptable:" ) ) spawnscriptable( getsubstr( level.owc_ve[ 7 ], 11 ), level.owc_eepat, ( 0, level.owc_ve[ 4 ], 0 ) );
    else if ( level.owc_ve[ 7 ] != "" && !issubstr( level.owc_ve[ 7 ], "::" ) )
    {
        level.owc_eepm = spawn( "script_model", level.owc_eepat );
        if ( isdefined( level.owc_eepm ) ) { level.owc_eepm setmodel( level.owc_ve[ 7 ] ); level.owc_eepm.angles = ( 0, level.owc_ve[ 4 ], 0 ); }
        level.owc_eeph = GetXModelBoundsHalfSize( level.owc_ve[ 7 ] );
        if ( level.owc_ve[ 8 ] && isdefined( level.owc_eeph ) && isdefined( level.owc_vdlist ) && level.owc_vdlist.size > 0 )
        {
            level.owc_eeps = ( max( 8, 2 * level.owc_eeph[ 0 ] ), max( 8, 2 * level.owc_eeph[ 1 ] ), max( 8, 2 * level.owc_eeph[ 2 ] ) );
            owc_v_boxcol( owc_v_fit_donor( level.owc_eeps ), level.owc_eepat, level.owc_ve[ 4 ], level.owc_eeps, 0 );
        }
    }
    level.owc_eep = zm_quest::spawn_scriptable_interaction( level.owc_eepat, &owc_ee_place_use, &owc_ee_place_hint, "medium_anyanglefov" );
    if ( !isdefined( level.owc_eep ) ) return;
    level.owc_eep.owc_at = level.owc_eepat;
    level.owc_eep.owc_accept = level.owc_ve[ 12 ];
    level.owc_eep.owc_rot = level.owc_ve.size > 16 ? ( level.owc_ve[ 14 ], level.owc_ve[ 15 ], level.owc_ve[ 16 ] ) : ( 0, 0, 0 );
    level.owc_eep.owc_off = ( 0, 0, 8 );
    if ( level.owc_ve.size > 19 && isstring( level.owc_ve[ 17 ] ) )
    {
        level.owc_eeo = strtok( level.owc_ve[ 17 ], " " );
        if ( level.owc_eeo.size == 3 )
        {
            level.owc_eeox = int( level.owc_eeo[ 0 ] ); level.owc_eeoy = int( level.owc_eeo[ 1 ] );
            level.owc_eep.owc_off = ( level.owc_eeox * cos( level.owc_ve[ 4 ] ) - level.owc_eeoy * sin( level.owc_ve[ 4 ] ), level.owc_eeox * sin( level.owc_ve[ 4 ] ) + level.owc_eeoy * cos( level.owc_ve[ 4 ] ), int( level.owc_eeo[ 2 ] ) );
        }
    }
}

function owc_ee_place_count( player )
{
    level.owc_eepn = 0;
    foreach ( id in player.owc_ee_ids ?? [] ) if ( self.owc_accept == "" || id == self.owc_accept ) level.owc_eepn++;
    return level.owc_eepn;
}

function owc_ee_place_hint( interact, player )
{
    if ( !isplayer( player ) || level.owc_ee.done || interact owc_ee_place_count( player ) <= 0 ) return { #string:&"", #type:"HINT_NOBUTTON" };
    return { #string:&"", #type:"HINT_BUTTON" };
}

function owc_ee_place_use( player )
{
    if ( !isplayer( player ) || level.owc_ee.done || self owc_ee_place_count( player ) <= 0 ) return;
    level.owc_eekeep_i = [];
    level.owc_eekeep_m = [];
    level.owc_eekeep_t = [];
    for ( level.owc_eek = 0; level.owc_eek < player.owc_ee_ids.size; level.owc_eek++ )
    {
        level.owc_eetg = isdefined( player.owc_ee_tgts ) ? player.owc_ee_tgts[ level.owc_eek ] : undefined;
        if ( self.owc_accept != "" && player.owc_ee_ids[ level.owc_eek ] != self.owc_accept )
        {
            level.owc_eekeep_t[ level.owc_eekeep_i.size ] = level.owc_eetg;
            level.owc_eekeep_i[ level.owc_eekeep_i.size ] = player.owc_ee_ids[ level.owc_eek ];
            level.owc_eekeep_m[ level.owc_eekeep_m.size ] = player.owc_ee_models[ level.owc_eek ];
            continue;
        }
        if ( isdefined( level.owc_eetg ) ) level.owc_eetg.owc_placed = 1;
        level.owc_ee.placed++;
        self.owc_n = ( self.owc_n ?? 0 ) + 1;
        level.owc_eepos = self.owc_at + self.owc_off;
        if ( self.owc_n > 1 ) level.owc_eepos = self.owc_at + self.owc_off + ( 16 * cos( self.owc_n * 45 ), 16 * sin( self.owc_n * 45 ), 0 );
        level.owc_eemd = player.owc_ee_models[ level.owc_eek ];
        if ( issubstr( level.owc_eemd, "scriptable:" ) ) spawnscriptable( getsubstr( level.owc_eemd, 11 ), level.owc_eepos, self.owc_rot );
        else
        {
            level.owc_eem = spawn( "script_model", level.owc_eepos );
            if ( isdefined( level.owc_eem ) ) { level.owc_eem setmodel( level.owc_eemd ); level.owc_eem.angles = self.owc_rot; }
        }
    }
    player.owc_ee_ids = level.owc_eekeep_i;
    player.owc_ee_models = level.owc_eekeep_m;
    player.owc_ee_tgts = level.owc_eekeep_t;
    player iprintln( "Placed " + level.owc_ee.placed + " / " + level.owc_ee.total );
    if ( level.owc_ee.placed >= level.owc_ee.total && level.owc_ee.total > 0 ) level thread owc_ee_done();
}

function owc_ee_done()
{
    level.owc_ee.done = 1;
    foreach ( player in level.players ) if ( isdefined( player ) ) player iprintlnbold( "Easter egg complete" );
    foreach ( row in level.owc_var.el )
    {
        if ( !owc_ee_is_reward( row ) ) continue;
        if ( owc_v_spawn_on( row ) > 0 && ( owc_v_spawn_every( row ) > 0 || ( level.owc_vround ?? 1 ) < owc_v_spawn_on( row ) ) ) continue;
        level.owc_ve = row;
        level.owc_vground = level.owc_ve.size > 13 && level.owc_ve[ 13 ];
        owc_v_dispatch();
    }
}

function owc_relic_portal_color( state )
{
    waitframe();
    if ( !isdefined( self ) ) return;
    if ( !self getscriptableparthasstate( "vfx", state ) ) state = "green_portal";
    self setscriptablepartstate( "vfx", state );
}

function owc_exfil_booth_on( state )
{
    waitframe();
    if ( !isdefined( self ) ) return;
    if ( self getscriptableparthasstate( "fx", state ) ) self setscriptablepartstate( "fx", state );
    if ( self getscriptableparthasstate( "anim", "open" ) ) self setscriptablepartstate( "anim", "open" );
    if ( self getscriptableparthasstate( "sfx", "off" ) ) self setscriptablepartstate( "sfx", "off" );
}

function owc_scr_states( list )
{
    waitframe();
    if ( !isdefined( self ) ) return;
    foreach ( pair in strtok( list, ";" ) )
    {
        level.owc_kv = strtok( pair, "=" );
        if ( level.owc_kv.size == 2 && self getscriptablehaspart( level.owc_kv[ 0 ] ) && self getscriptableparthasstate( level.owc_kv[ 0 ], level.owc_kv[ 1 ] ) ) self setscriptablepartstate( level.owc_kv[ 0 ], level.owc_kv[ 1 ] );
    }
}

function owc_v_fx()
{
    if ( level.owc_ve.size < 17 || level.owc_ve[ 7 ] == "" ) return;
    level.owc_fxh = loadfxasset( level.owc_ve[ 7 ] );
    if ( !isdefined( level.owc_fxh ) ) return;
    level.owc_fxp = ( level.owc_ve[ 1 ], level.owc_ve[ 2 ], level.owc_ve[ 3 ] );
    if ( level.owc_ve[ 14 ] > 0 )
    {
        if ( !isdefined( level.owc_fxreps ) ) level.owc_fxreps = [];
        level.owc_fxr = spawnstruct();
        level.owc_fxreps[ level.owc_fxreps.size ] = level.owc_fxr;
        level.owc_fxr thread owc_fx_repeat( level.owc_fxh, level.owc_fxp, level.owc_ve[ 14 ] );
        return;
    }
    level.owc_fxe = spawnfx( level.owc_fxh, level.owc_fxp, anglestoforward( ( 0, level.owc_ve[ 4 ], 0 ) ) );
    if ( !isdefined( level.owc_fxe ) ) return;
    triggerfx( level.owc_fxe );
    if ( !isdefined( level.owc_fxents ) ) level.owc_fxents = [];
    level.owc_fxents[ level.owc_fxents.size ] = level.owc_fxe;
}

function owc_fx_repeat( fx, pos, secs )
{
    level endon( #"game_ended" );
    level endon( #"owc_fx_stop" );
    while ( !istrue( self.owc_off ) )
    {
        playfx( fx, pos );
        wait secs;
    }
}

function owc_portal_text_loop()
{
    level endon( #"game_ended" );
    while ( true )
    {
        wait 0.1;
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) || isbot( player ) ) continue;
            if ( !player ishost() && ( !isdefined( player.owc_ptxt_sent ) || player.owc_ptxt_sent != level.owc_ptxt ) ) { player.owc_ptxt_sent = level.owc_ptxt; player setclientdvar( @"vega_owc_ptxt", level.owc_ptxt ); }
            player.owc_pt_was = istrue( player.owc_pt_held );
            player.owc_pt_held = player usebuttonpressed();
            player.owc_portal_omni = 0;
            if ( !isalive( player ) || istrue( player.inlaststand ) || !isdefined( level.owc_ptl ) ) continue;
            foreach ( pt in level.owc_ptl )
            {
                if ( distance( player.origin, pt.origin ) > 72 ) continue;
                player.owc_portal_omni = 13 + 16 * pt.idx;
                if ( player.owc_pt_held && !player.owc_pt_was && isdefined( pt.owc_boss ) ) pt owc_v_boss_use( player );
                else if ( player.owc_pt_held && !player.owc_pt_was ) pt owc_portal_interact( player );
                break;
            }
        }
    }
}

function owc_portal_hint( interact, player )
{
    if ( isdefined( player ) && player.interactions_disabled ) return { #string:&"", #type:"HINT_NOBUTTON" };
    return { #string:&"SAT_OB_ACTIVITIES/ACTIVITY_FLIGHT_SCHOOL_USE_PORTAL", #type:"HINT_BUTTON" };
}

function owc_v_floor( pos )
{
    if ( !istrue( level.owc_vfloor ) && !istrue( level.owc_vground ) ) return pos;
    level.owc_fl = playerphysicstrace( pos + ( 0, 0, 8 ), pos - ( 0, 0, 200 ) );
    if ( !isdefined( level.owc_fl ) || level.owc_fl[ 2 ] < pos[ 2 ] - 199 ) return pos;
    return ( pos[ 0 ], pos[ 1 ], level.owc_fl[ 2 ] );
}

function owc_v_donor_ok( brush )
{
    if ( !isdefined( brush ) || !isdefined( brush.angles ) || length( brush.angles ) > 1 ) return false;
    level.owc_vdh2 = brush getboundshalfsize();
    if ( !isdefined( level.owc_vdh2 ) || level.owc_vdh2[ 2 ] < 16 || max( level.owc_vdh2[ 0 ], level.owc_vdh2[ 1 ] ) < 4 || max( level.owc_vdh2[ 0 ], level.owc_vdh2[ 1 ] ) > 300 ) return false;
    level.owc_vdtested++;
    return owc_donor_blocks( brush, level.owc_probe_pt );
}

function owc_v_take_donor( brush, name )
{
    level.owc_vdlist[ level.owc_vdlist.size ] = brush;
    if ( isdefined( level.owc_vdonor ) ) return;
    level.owc_vdonor = brush;
    level.owc_vdname = name;
    level.owc_vdh = brush getboundshalfsize();
}

function owc_v_pick_donor()
{
    level.owc_vdonor = undefined;
    level.owc_vdname = "";
    level.owc_vdlist = [];
    level.owc_vdtested = 0;
    if ( !isdefined( level.owc_probe_pt ) ) level.owc_probe_pt = owc_v_probe_point();
    level.owc_vdall = getentarray( "script_brushmodel", "classname" );
    level.owc_vdcount = level.owc_vdall.size;
    foreach ( name in [ "care_package_col", "tactical_ladder_col", "clip64x64x256", "clip128x128x256", "clip32x32x256", "clip256x256x256", "clip64x64x128", "clip128x128x128", "clip256x256x128", "clip64x64x64", "clip32x32x128", "clip32x32x32", "clip64x64x8", "clip128x128x8", "tactical_cover_col", "riotshield_col" ] )
    {
        level.owc_vdn = undefined;
        level.owc_vdna = getentarray( name, "targetname" );
        if ( level.owc_vdna.size > 0 ) level.owc_vdn = level.owc_vdna[ 0 ];
        if ( owc_v_donor_ok( level.owc_vdn ) ) owc_v_take_donor( level.owc_vdn, name );
    }
    for ( level.owc_vdpass = 0; level.owc_vdpass < 3; level.owc_vdpass++ )
    {
        foreach ( brush in level.owc_vdall )
        {
            if ( level.owc_vdtested > 60 || level.owc_vdlist.size >= 10 ) return;
            if ( !isdefined( brush ) ) continue;
            level.owc_vdh3 = brush getboundshalfsize();
            if ( !isdefined( level.owc_vdh3 ) ) continue;
            level.owc_vdcls = 2;
            if ( level.owc_vdh3[ 2 ] >= 32 && min( level.owc_vdh3[ 0 ], level.owc_vdh3[ 1 ] ) <= 10 && max( level.owc_vdh3[ 0 ], level.owc_vdh3[ 1 ] ) >= 16 ) level.owc_vdcls = 0;
            else if ( level.owc_vdh3[ 2 ] >= 32 && min( level.owc_vdh3[ 0 ], level.owc_vdh3[ 1 ] ) >= 12 ) level.owc_vdcls = 1;
            if ( level.owc_vdcls != level.owc_vdpass ) continue;
            level.owc_vdtn = isdefined( brush.targetname ) && isstring( brush.targetname ) ? brush.targetname : "";
            if ( issubstr( level.owc_vdtn, "trigger" ) || issubstr( level.owc_vdtn, "volume" ) || issubstr( level.owc_vdtn, "portal" ) ) continue;
            if ( owc_v_donor_ok( brush ) ) owc_v_take_donor( brush, level.owc_vdtn == "" ? "unnamed brush" : level.owc_vdtn );
        }
    }
}

function owc_v_brush_longx( brush )
{
    if ( isdefined( brush.owc_longx ) ) return brush.owc_longx;
    brush.owc_longx = 1;
    level.owc_lxp = level.owc_probe_pt;
    level.owc_lxe = spawn( "script_model", level.owc_lxp - brush getboundsmidpoint() );
    if ( !isdefined( level.owc_lxe ) ) return 1;
    level.owc_lxe dontinterpolate();
    level.owc_lxe.angles = ( 0, 0, 0 );
    level.owc_lxe clonebrushmodeltoscriptmodel( brush );
    level.owc_lxe solid();
    waitframe();
    level.owc_lxdx = distance( level.owc_lxp + ( 150, 0, 0 ), playerphysicstrace( level.owc_lxp + ( 150, 0, 0 ), level.owc_lxp ) ) + distance( level.owc_lxp - ( 150, 0, 0 ), playerphysicstrace( level.owc_lxp - ( 150, 0, 0 ), level.owc_lxp ) );
    level.owc_lxdy = distance( level.owc_lxp + ( 0, 150, 0 ), playerphysicstrace( level.owc_lxp + ( 0, 150, 0 ), level.owc_lxp ) ) + distance( level.owc_lxp - ( 0, 150, 0 ), playerphysicstrace( level.owc_lxp - ( 0, 150, 0 ), level.owc_lxp ) );
    level.owc_lxe delete();
    brush.owc_longx = level.owc_lxdx <= level.owc_lxdy;
    return brush.owc_longx;
}

function owc_v_brushcol( brush, p0, p1, height, passable )
{
    level.owc_bch = brush getboundshalfsize();
    level.owc_bcm = brush getboundsmidpoint();
    if ( !isdefined( level.owc_bch ) ) { level.owc_vnocol++; return; }
    if ( !isdefined( level.owc_bcm ) ) level.owc_bcm = ( 0, 0, 0 );
    level.owc_bclong = max( level.owc_bch[ 0 ], level.owc_bch[ 1 ] );
    level.owc_bcyaw = vectortoangles( p1 - p0 )[ 1 ];
    if ( !owc_v_brush_longx( brush ) ) level.owc_bcyaw = level.owc_bcyaw + 90;
    level.owc_bcc = cos( level.owc_bcyaw );
    level.owc_bcs = sin( level.owc_bcyaw );
    level.owc_bcoff = ( level.owc_bcm[ 0 ] * level.owc_bcc - level.owc_bcm[ 1 ] * level.owc_bcs, level.owc_bcm[ 0 ] * level.owc_bcs + level.owc_bcm[ 1 ] * level.owc_bcc, level.owc_bcm[ 2 ] );
    level.owc_bclen = distance2d( p0, p1 );
    level.owc_bck = int( level.owc_bclen / ( 2 * level.owc_bclong * 0.95 ) + 0.999 );
    if ( level.owc_bck < 1 ) level.owc_bck = 1;
    if ( level.owc_bck > 80 ) level.owc_bck = 80;
    level.owc_bcrows = int( height / ( 2 * level.owc_bch[ 2 ] ) + 0.999 );
    if ( level.owc_bcrows < 1 ) level.owc_bcrows = 1;
    if ( level.owc_bcrows > 6 ) level.owc_bcrows = 6;
    level.owc_bcdir = anglestoforward( ( 0, vectortoangles( p1 - p0 )[ 1 ], 0 ) );
    for ( level.owc_bcr = 0; level.owc_bcr < level.owc_bcrows; level.owc_bcr++ )
    {
        level.owc_bcz = level.owc_bch[ 2 ] + 2 * level.owc_bch[ 2 ] * level.owc_bcr;
        if ( level.owc_bcz + level.owc_bch[ 2 ] > height && level.owc_bcr > 0 ) level.owc_bcz = height - level.owc_bch[ 2 ];
        for ( level.owc_bcj = 0; level.owc_bcj < level.owc_bck; level.owc_bcj++ )
        {
            level.owc_bcp = p0 + level.owc_bcdir * ( level.owc_bclen * ( level.owc_bcj + 0.5 ) / level.owc_bck ) + ( 0, 0, level.owc_bcz ) - level.owc_bcoff;
            level.owc_bce = spawn( "script_model", level.owc_bcp );
            if ( !isdefined( level.owc_bce ) ) { level.owc_spawnfail++; continue; }
            level.owc_bce dontinterpolate();
            level.owc_bce.angles = ( 0, level.owc_bcyaw, 0 );
            level.owc_bce clonebrushmodeltoscriptmodel( brush );
            level.owc_bce solid();
            if ( !passable ) level.owc_bce disconnectpaths();
            level.owc_clips++;
            level.owc_walls[ level.owc_walls.size ] = level.owc_bce;
        }
    }
}

function owc_v_piece()
{
    level.owc_pe = level.owc_ve;
    level.owc_pm = level.owc_pe[ 7 ];
    level.owc_psz = ( 128, 16, 128 );
    if ( level.owc_pe.size > 16 && level.owc_pe[ 14 ] > 0 ) level.owc_psz = ( level.owc_pe[ 14 ], level.owc_pe[ 15 ], level.owc_pe[ 16 ] );
    level.owc_pms = undefined;
    if ( level.owc_pm != "" ) level.owc_pms = owc_v_size( level.owc_pm );
    level.owc_preal = level.owc_pm != "" && istrue( level.owc_mok[ level.owc_pm ] );
    if ( level.owc_preal ) level.owc_psz = ( 2 * max( level.owc_pms[ 0 ][ 0 ], level.owc_pms[ 0 ][ 1 ] ), 2 * min( level.owc_pms[ 0 ][ 0 ], level.owc_pms[ 0 ][ 1 ] ), 2 * level.owc_pms[ 0 ][ 2 ] );
    level.owc_pw = level.owc_psz[ 0 ];
    level.owc_ppar = level.owc_pe[ 5 ];
    if ( level.owc_ppar >= 0 && isdefined( level.owc_vpc[ level.owc_ppar ] ) )
    {
        level.owc_ppd = level.owc_vpc[ level.owc_ppar ];
        level.owc_pyaw = level.owc_ppd[ 1 ];
        level.owc_pc = level.owc_ppd[ 0 ] + anglestoforward( ( 0, level.owc_pyaw, 0 ) ) * ( ( level.owc_ppd[ 2 ] / 2 + level.owc_pw / 2 ) * level.owc_pe[ 6 ] );
    }
    else
    {
        level.owc_pyaw = level.owc_pe[ 4 ];
        level.owc_vground = !( level.owc_pe.size > 13 && level.owc_pe[ 13 ] == 2 );
        level.owc_pc = owc_v_floor( ( level.owc_pe[ 1 ], level.owc_pe[ 2 ], level.owc_pe[ 3 ] ) );
    }
    level.owc_vpc[ level.owc_vi ] = [ level.owc_pc, level.owc_pyaw, level.owc_pw ];
    level.owc_pself = level.owc_pe[ 8 ] && level.owc_pe[ 12 ] == "" && level.owc_pm != "" && istrue( level.owc_solid[ level.owc_pm ] );
    if ( level.owc_pm != "" )
    {
        level.owc_pmyaw = level.owc_pyaw + level.owc_pe[ 10 ] + 90;
        level.owc_pmoff = ( 0, 0, 0 );
        if ( level.owc_preal )
        {
            level.owc_pmyaw = level.owc_pyaw + level.owc_pe[ 10 ];
            if ( level.owc_pms[ 0 ][ 1 ] > level.owc_pms[ 0 ][ 0 ] ) level.owc_pmyaw = level.owc_pmyaw + 90;
            level.owc_pmc = cos( level.owc_pmyaw );
            level.owc_pmsn = sin( level.owc_pmyaw );
            level.owc_pmm = level.owc_pms[ 1 ];
            level.owc_pmoff = ( level.owc_pmm[ 0 ] * level.owc_pmc - level.owc_pmm[ 1 ] * level.owc_pmsn, level.owc_pmm[ 0 ] * level.owc_pmsn + level.owc_pmm[ 1 ] * level.owc_pmc, level.owc_pmm[ 2 ] - level.owc_pms[ 0 ][ 2 ] );
        }
        level.owc_pvm = spawn( "script_model", level.owc_pc - level.owc_pmoff );
        if ( isdefined( level.owc_pvm ) )
        {
            level.owc_pvm setmodel( level.owc_pm );
            level.owc_pflat = level.owc_pe.size > 22 ? level.owc_pe[ 22 ] : 0;
            level.owc_ppitch = level.owc_pe.size > 25 ? level.owc_pe[ 23 ] : 0;
            level.owc_proll = level.owc_pe.size > 25 ? level.owc_pe[ 24 ] : 0;
            level.owc_pangles = ( 0, level.owc_pmyaw, 0 );
            if ( level.owc_pflat > 0 && level.owc_preal )
            {
                level.owc_pangles = level.owc_pms[ 0 ][ 1 ] > level.owc_pms[ 0 ][ 0 ] ? ( 90, level.owc_pmyaw, 0 ) : ( 0, level.owc_pmyaw, 90 );
            }
            level.owc_pvm.angles = ( level.owc_pangles[ 0 ] + level.owc_ppitch, level.owc_pangles[ 1 ], level.owc_pangles[ 2 ] + level.owc_proll );
            if ( level.owc_pflat > 0 && level.owc_preal )
            {
                level.owc_pmm = level.owc_pms[ 1 ];
                level.owc_pvm.origin = level.owc_pc + ( 0, 0, level.owc_psz[ 1 ] / 2 ) - ( anglestoforward( level.owc_pvm.angles ) * level.owc_pmm[ 0 ] - anglestoright( level.owc_pvm.angles ) * level.owc_pmm[ 1 ] + anglestoup( level.owc_pvm.angles ) * level.owc_pmm[ 2 ] );
            }
            else if ( level.owc_preal )
            {
                level.owc_pmm = level.owc_pms[ 1 ];
                level.owc_pvm.origin = level.owc_pc - ( anglestoforward( level.owc_pvm.angles ) * level.owc_pmm[ 0 ] - anglestoright( level.owc_pvm.angles ) * level.owc_pmm[ 1 ] + anglestoup( level.owc_pvm.angles ) * ( level.owc_pmm[ 2 ] - level.owc_pms[ 0 ][ 2 ] ) );
            }
            if ( level.owc_pself ) { level.owc_pvm solid(); if ( level.owc_pe[ 9 ] ) level.owc_pvm disconnectpaths(); level.owc_clips++; }
            else level.owc_pvm notsolid();
            level.owc_walls[ level.owc_walls.size ] = level.owc_pvm;
        }
        else level.owc_spawnfail++;
    }
    level.owc_pdir = anglestoforward( ( 0, level.owc_pyaw, 0 ) ) * ( level.owc_pw / 2 );
    level.owc_pea = level.owc_pc - level.owc_pdir;
    level.owc_peb = level.owc_pc + level.owc_pdir;
    level.owc_pcc = level.owc_pc;
    level.owc_pcs = level.owc_psz;
    level.owc_pflat = level.owc_pe.size > 22 ? level.owc_pe[ 22 ] : 0;
    if ( level.owc_pflat > 0 ) level.owc_pcs = ( level.owc_psz[ 0 ], level.owc_psz[ 2 ], level.owc_psz[ 1 ] );
    level.owc_xnosink = level.owc_pflat == 2;
    if ( level.owc_pe.size > 21 )
    {
        level.owc_pcc = level.owc_pc + anglestoforward( ( 0, level.owc_pyaw, 0 ) ) * level.owc_pe[ 17 ] + anglestoforward( ( 0, level.owc_pyaw + 90, 0 ) ) * level.owc_pe[ 18 ];
        if ( level.owc_pe[ 19 ] > 0 || level.owc_pe[ 20 ] > 0 || level.owc_pe[ 21 ] > 0 ) level.owc_pcs = ( level.owc_pe[ 19 ] > 0 ? level.owc_pe[ 19 ] : level.owc_pcs[ 0 ], level.owc_pe[ 20 ] > 0 ? level.owc_pe[ 20 ] : level.owc_pcs[ 1 ], level.owc_pe[ 21 ] > 0 ? level.owc_pe[ 21 ] : level.owc_pcs[ 2 ] );
    }
    if ( level.owc_pe[ 8 ] && !level.owc_pself )
    {
        level.owc_pnamed = undefined;
        if ( level.owc_pe[ 12 ] != "" ) { level.owc_pna = getentarray( level.owc_pe[ 12 ], "targetname" ); if ( level.owc_pna.size > 0 ) level.owc_pnamed = level.owc_pna[ 0 ]; }
        if ( level.owc_pflat > 0 && level.owc_pe[ 12 ] == "" && level.owc_vdlist.size > 0 ) owc_v_flatcol( owc_v_flat_donor( level.owc_pcs ), level.owc_pcc, level.owc_pyaw, level.owc_pcs, 1, level.owc_pflat == 2 );
        else if ( isdefined( level.owc_pnamed ) && level.owc_pnamed.classname == "script_brushmodel" ) owc_v_boxcol( level.owc_pnamed, level.owc_pcc, level.owc_pyaw, level.owc_pcs, !level.owc_pe[ 9 ] );
        else if ( level.owc_pe[ 12 ] != "" ) owc_v_scrcol( level.owc_pea, level.owc_peb, level.owc_pyaw + level.owc_pe[ 10 ], level.owc_pe[ 12 ] );
        else if ( level.owc_vdlist.size > 0 ) owc_v_boxcol( owc_v_fit_donor( level.owc_pcs ), level.owc_pcc, level.owc_pyaw, level.owc_pcs, !level.owc_pe[ 9 ] );
        else level.owc_vnocol++;
    }
    if ( level.owc_pe[ 9 ] && level.owc_pflat == 0 ) owc_v_navblock( level.owc_pea, level.owc_peb );
}

function owc_v_fit_donor( size )
{
    level.owc_fbest = level.owc_vdlist[ 0 ];
    level.owc_fscore = 999999;
    foreach ( brush in level.owc_vdlist )
    {
        level.owc_fb = brush;
        level.owc_fh = level.owc_fb getboundshalfsize();
        if ( !isdefined( level.owc_fh ) ) continue;
        level.owc_fl = 2 * max( level.owc_fh[ 0 ], level.owc_fh[ 1 ] );
        level.owc_fs = 2 * min( level.owc_fh[ 0 ], level.owc_fh[ 1 ] );
        level.owc_fnl = int( size[ 0 ] / level.owc_fl + 0.999 );
        level.owc_fnd = int( size[ 1 ] / level.owc_fs + 0.999 );
        level.owc_fnr = int( size[ 2 ] / ( 2 * level.owc_fh[ 2 ] ) + 0.999 );
        if ( level.owc_fnl < 1 ) level.owc_fnl = 1;
        if ( level.owc_fnd < 1 ) level.owc_fnd = 1;
        if ( level.owc_fnr < 1 ) level.owc_fnr = 1;
        level.owc_fsc = 4 * max( 0, level.owc_fs - size[ 1 ] ) + 0.05 * max( 0, 2 * level.owc_fh[ 2 ] - size[ 2 ] ) + max( 0, level.owc_fl - size[ 0 ] ) + 0.5 * level.owc_fnl * level.owc_fnd * level.owc_fnr;
        if ( level.owc_fnl * level.owc_fnd * level.owc_fnr > 120 ) level.owc_fsc = level.owc_fsc + 100000;
        if ( level.owc_fsc < level.owc_fscore ) { level.owc_fscore = level.owc_fsc; level.owc_fbest = level.owc_fb; }
    }
    return level.owc_fbest;
}

function owc_v_flush( total, block, n, i )
{
    if ( n <= 1 ) return 0;
    return ( 0 - total / 2 + block / 2 ) + i * ( total - block ) / ( n - 1 );
}

function owc_v_flat_donor( size )
{
    level.owc_fbest = level.owc_vdlist[ 0 ];
    level.owc_fscore = 999999;
    foreach ( brush in level.owc_vdlist )
    {
        level.owc_fh = brush getboundshalfsize();
        if ( !isdefined( level.owc_fh ) ) continue;
        level.owc_fnl = int( size[ 0 ] / ( 2 * max( level.owc_fh[ 0 ], level.owc_fh[ 1 ] ) ) + 0.999 );
        level.owc_fna = int( size[ 1 ] / ( 2 * level.owc_fh[ 2 ] ) + 0.999 );
        level.owc_fsc = max( 1, level.owc_fnl ) * max( 1, level.owc_fna ) + 2 * min( level.owc_fh[ 0 ], level.owc_fh[ 1 ] );
        if ( level.owc_fsc < level.owc_fscore ) { level.owc_fscore = level.owc_fsc; level.owc_fbest = brush; }
    }
    return level.owc_fbest;
}

function owc_v_flatcol( brush, c, yaw, size, passable, roof )
{
    level.owc_xh = brush getboundshalfsize();
    level.owc_xm = brush getboundsmidpoint();
    if ( !isdefined( level.owc_xh ) ) { level.owc_vnocol++; return; }
    if ( !isdefined( level.owc_xm ) ) level.owc_xm = ( 0, 0, 0 );
    level.owc_xang = ( 0, yaw, 90 );
    if ( !owc_v_brush_longx( brush ) ) level.owc_xang = ( 90, yaw + 90, 0 );
    level.owc_xl = 2 * max( level.owc_xh[ 0 ], level.owc_xh[ 1 ] );
    level.owc_xt = 2 * min( level.owc_xh[ 0 ], level.owc_xh[ 1 ] );
    level.owc_xa = 2 * level.owc_xh[ 2 ];
    level.owc_xnl = int( size[ 0 ] / level.owc_xl + 0.999 );
    level.owc_xna = int( size[ 1 ] / level.owc_xa + 0.999 );
    if ( level.owc_xnl < 1 ) level.owc_xnl = 1;
    if ( level.owc_xna < 1 ) level.owc_xna = 1;
    if ( level.owc_xnl > 12 ) level.owc_xnl = 12;
    if ( level.owc_xna > 5 ) level.owc_xna = 5;
    level.owc_xz = roof ? level.owc_xt / 2 : size[ 2 ] - level.owc_xt / 2;
    level.owc_xf = anglestoforward( ( 0, yaw, 0 ) );
    level.owc_xr = anglestoforward( ( 0, yaw + 90, 0 ) );
    level.owc_xoff = anglestoforward( level.owc_xang ) * level.owc_xm[ 0 ] - anglestoright( level.owc_xang ) * level.owc_xm[ 1 ] + anglestoup( level.owc_xang ) * level.owc_xm[ 2 ];
    for ( level.owc_xj = 0; level.owc_xj < level.owc_xnl; level.owc_xj++ )
    {
        for ( level.owc_xk = 0; level.owc_xk < level.owc_xna; level.owc_xk++ )
        {
            level.owc_xp = c + level.owc_xf * owc_v_flush( size[ 0 ], level.owc_xl, level.owc_xnl, level.owc_xj ) + level.owc_xr * owc_v_flush( size[ 1 ], level.owc_xa, level.owc_xna, level.owc_xk ) + ( 0, 0, level.owc_xz ) - level.owc_xoff;
            level.owc_xe = spawn( "script_model", level.owc_xp );
            if ( !isdefined( level.owc_xe ) ) { level.owc_spawnfail++; continue; }
            level.owc_xe dontinterpolate();
            level.owc_xe.angles = level.owc_xang;
            level.owc_xe clonebrushmodeltoscriptmodel( brush );
            level.owc_xe solid();
            if ( !passable ) level.owc_xe disconnectpaths();
            level.owc_clips++;
            level.owc_walls[ level.owc_walls.size ] = level.owc_xe;
        }
    }
}

function owc_v_boxcol( brush, c, yaw, size, passable )
{
    level.owc_xh = brush getboundshalfsize();
    level.owc_xm = brush getboundsmidpoint();
    if ( !isdefined( level.owc_xh ) ) { level.owc_vnocol++; return; }
    if ( !isdefined( level.owc_xm ) ) level.owc_xm = ( 0, 0, 0 );
    level.owc_xyaw = yaw;
    if ( !owc_v_brush_longx( brush ) ) level.owc_xyaw = yaw + 90;
    level.owc_xl = 2 * max( level.owc_xh[ 0 ], level.owc_xh[ 1 ] );
    level.owc_xs = 2 * min( level.owc_xh[ 0 ], level.owc_xh[ 1 ] );
    level.owc_xhh = 2 * level.owc_xh[ 2 ];
    level.owc_xbl = level.owc_xl;
    level.owc_xbs = level.owc_xs;
    level.owc_xbh = level.owc_xhh;
    level.owc_xnl = int( size[ 0 ] / level.owc_xbl + 0.999 );
    level.owc_xnd = int( size[ 1 ] / level.owc_xbs + 0.999 );
    level.owc_xnr = int( size[ 2 ] / level.owc_xbh + 0.999 );
    if ( level.owc_xnl < 1 ) level.owc_xnl = 1;
    if ( level.owc_xnd < 1 ) level.owc_xnd = 1;
    if ( level.owc_xnr < 1 ) level.owc_xnr = 1;
    if ( level.owc_xnl > 30 ) level.owc_xnl = 30;
    if ( level.owc_xnd > 6 ) level.owc_xnd = 6;
    if ( level.owc_xnr > 8 ) level.owc_xnr = 8;
    if ( level.owc_xnl * level.owc_xnd * level.owc_xnr > 60 ) level.owc_xnd = 1;
    while ( level.owc_xnl * level.owc_xnr > 60 && level.owc_xnr > 1 ) level.owc_xnr--;
    level.owc_xf = anglestoforward( ( 0, yaw, 0 ) );
    level.owc_xr = anglestoforward( ( 0, yaw + 90, 0 ) );
    level.owc_xc = cos( level.owc_xyaw );
    level.owc_xsn = sin( level.owc_xyaw );
    level.owc_xoff = ( level.owc_xm[ 0 ] * level.owc_xc - level.owc_xm[ 1 ] * level.owc_xsn, level.owc_xm[ 0 ] * level.owc_xsn + level.owc_xm[ 1 ] * level.owc_xc, level.owc_xm[ 2 ] );
    for ( level.owc_xi = 0; level.owc_xi < level.owc_xnr; level.owc_xi++ )
    {
        level.owc_xz = level.owc_xbh / 2;
        if ( level.owc_xnr > 1 ) level.owc_xz = level.owc_xbh / 2 + level.owc_xi * ( size[ 2 ] - level.owc_xbh ) / ( level.owc_xnr - 1 );
        else if ( level.owc_xbh > size[ 2 ] && !istrue( level.owc_xnosink ) ) level.owc_xz = size[ 2 ] - level.owc_xbh / 2;
        for ( level.owc_xj = 0; level.owc_xj < level.owc_xnl; level.owc_xj++ )
        {
            for ( level.owc_xk = 0; level.owc_xk < level.owc_xnd; level.owc_xk++ )
            {
                level.owc_xp = c + level.owc_xf * owc_v_flush( size[ 0 ], level.owc_xbl, level.owc_xnl, level.owc_xj ) + level.owc_xr * owc_v_flush( size[ 1 ], level.owc_xbs, level.owc_xnd, level.owc_xk ) + ( 0, 0, level.owc_xz ) - level.owc_xoff;
                level.owc_xe = spawn( "script_model", level.owc_xp );
                if ( !isdefined( level.owc_xe ) ) { level.owc_spawnfail++; continue; }
                level.owc_xe dontinterpolate();
                level.owc_xe.angles = ( 0, level.owc_xyaw, 0 );
                level.owc_xe clonebrushmodeltoscriptmodel( brush );
                level.owc_xe solid();
                if ( !passable ) level.owc_xe disconnectpaths();
                level.owc_clips++;
                level.owc_walls[ level.owc_walls.size ] = level.owc_xe;
            }
        }
    }
}

function owc_v_probe_point()
{
    level.owc_ppc = [ level.owc_center + ( 0, 0, 40 ), level.owc_center + ( 0, 0, 200 ), level.owc_center + ( 0, 0, 600 ), level.owc_center + ( 0, 0, 1500 ) ];
    if ( isdefined( level.players[ 0 ] ) ) level.owc_ppc[ level.owc_ppc.size ] = level.players[ 0 ].origin + ( 0, 0, 300 );
    foreach ( pt in level.owc_ppc )
    {
        level.owc_ppt = pt;
        level.owc_pb = [];
        level.owc_pv = [];
        owc_pprobe( level.owc_ppt, 1 );
        if ( level.owc_pb[ 0 ] >= 39 && level.owc_pb[ 1 ] >= 39 && level.owc_pb[ 2 ] >= 39 && level.owc_pb[ 3 ] >= 39 ) return level.owc_ppt;
    }
    return level.owc_center + ( 0, 0, 1500 );
}

function owc_v_solidtest( model )
{
    if ( isdefined( level.owc_solid[ model ] ) ) return;
    level.owc_solid[ model ] = 0;
    level.owc_pb = [];
    level.owc_pv = [];
    owc_pprobe( level.owc_probe_pt, 1 );
    level.owc_st = spawn( "script_model", level.owc_probe_pt - ( 0, 0, 24 ) );
    if ( !isdefined( level.owc_st ) ) return;
    level.owc_st dontinterpolate();
    level.owc_st setmodel( model );
    level.owc_st solid();
    waitframe();
    waitframe();
    owc_pprobe( level.owc_probe_pt, 0 );
    level.owc_st delete();
    if ( owc_probe_verdict() ) level.owc_solid[ model ] = 1;
}

function owc_v_measure_all()
{
    level endon( #"game_ended" );
    level.owc_szn = 0;
    foreach ( m in level.owc_var.measure ?? [] )
    {
        owc_v_size( m );
        level.owc_szn++;
        if ( level.owc_szn % 20 == 0 ) waitframe();
    }
    level.owc_szc = [ "", "", "", "", "", "", "", "", "", "", "", "" ];
    level.owc_szi = 0;
    foreach ( key in getarraykeys( level.owc_mok ) )
    {
        if ( !isstring( key ) ) continue;
        level.owc_szh = level.owc_msz[ key ][ 0 ];
        level.owc_sze = key + " " + int( 2 * max( level.owc_szh[ 0 ], level.owc_szh[ 1 ] ) + 0.5 ) + " " + int( 2 * min( level.owc_szh[ 0 ], level.owc_szh[ 1 ] ) + 0.5 ) + " " + int( 2 * level.owc_szh[ 2 ] + 0.5 ) + "; ";
        if ( level.owc_szc[ level.owc_szi ].size + level.owc_sze.size > 900 && level.owc_szi < 11 ) level.owc_szi++;
        level.owc_szc[ level.owc_szi ] = level.owc_szc[ level.owc_szi ] + level.owc_sze;
    }
    setdvar( @"owc_sizes", level.owc_szc[ 0 ] );
    setdvar( @"owc_sizes1", level.owc_szc[ 1 ] );
    setdvar( @"owc_sizes2", level.owc_szc[ 2 ] );
    setdvar( @"owc_sizes3", level.owc_szc[ 3 ] );
    setdvar( @"owc_sizes4", level.owc_szc[ 4 ] );
    setdvar( @"owc_sizes5", level.owc_szc[ 5 ] );
    setdvar( @"owc_sizes6", level.owc_szc[ 6 ] );
    setdvar( @"owc_sizes7", level.owc_szc[ 7 ] );
    setdvar( @"owc_sizes8", level.owc_szc[ 8 ] );
    setdvar( @"owc_sizes9", level.owc_szc[ 9 ] );
    setdvar( @"owc_sizes10", level.owc_szc[ 10 ] );
    setdvar( @"owc_sizes11", level.owc_szc[ 11 ] );
}

function owc_v_nodoors()
{
    level endon( #"game_ended" );
    while ( true )
    {
        foreach ( player in level.players )
        {
            if ( isdefined( player ) ) player.doorbuy_disabled = 1;
        }
        wait 1;
    }
}

function owc_v_opendoors()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    doorbuy::open_all_doorbuys();
}

function owc_v_no_oob()
{
    level endon( #"game_ended" );
    trigs = getentarray( "trigger_hurt", #classname );
    trigs = arraycombine( trigs, getentarray( "kill_border_trigger", #targetname ) );
    trigs = arraycombine( trigs, getentarray( "OutOfBounds", #targetname ) );
    foreach ( t in trigs )
    {
        if ( isdefined( t ) ) t triggerdisable();
    }
    while ( true )
    {
        foreach ( player in level.players )
        {
            if ( !isdefined( player ) ) continue;
            if ( !istrue( player.owc_nooob ) )
            {
                player.owc_nooob = 1;
                player val::set( "owc_nooob", "ignore_playable_area_check", 1 );
            }
            player.b_ignore_playable_area_check = 1;
            if ( !isdefined( player.oob ) ) continue;
            if ( !isdefined( player.oobimmunity ) || player.oobimmunity <= 0 ) outofbounds::enableoobimmunity( player );
        }
        wait 1;
    }
}

function owc_stock_dump()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    for ( level.owc_sdw = 0; level.owc_sdw < 60 && !utility::flag_exist( "doorbuy_init_complete" ); level.owc_sdw++ ) wait 1;
    if ( utility::flag_exist( "doorbuy_init_complete" ) ) level utility::flag_wait( "doorbuy_init_complete" );
    wait 15;
    for ( level.owc_sdw = 0; level.owc_sdw < 30 && ( level.a_s_doorbuys ?? [] ).size == 0; level.owc_sdw++ ) wait 1;
    level.owc_sdm = "";
    if ( isdefined( level.mapcorners ) && level.mapcorners.size == 2 ) level.owc_sdm = " nw " + int( level.mapcorners[ 0 ].origin[ 0 ] ) + " " + int( level.mapcorners[ 0 ].origin[ 1 ] ) + " se " + int( level.mapcorners[ 1 ].origin[ 0 ] ) + " " + int( level.mapcorners[ 1 ].origin[ 1 ] ) + " north " + int( getnorthyaw() );
    level.owc_sdn = getdvar( "ui_mapname", "" );
    if ( level.owc_sdn == "" ) level.owc_sdn = getdvar( "mapname", "" );
    level.owc_sd = [];
    for ( level.owc_sdi = 0; level.owc_sdi < 64; level.owc_sdi++ ) level.owc_sd[ level.owc_sdi ] = "";
    level.owc_sd[ 0 ] = level.owc_sdn + level.owc_sdm + " |";
    level.owc_sdi = 0;
    level.owc_stock_modelseen = [];
    foreach ( s in level.a_s_doorbuys ?? [] ) owc_stock_door( s );
    if ( ( level.a_s_doorbuys ?? [] ).size == 0 ) foreach ( t in getentarray( "zombie_door", "targetname" ) ) owc_stock_add( "door", t.origin, t.angles, "" );
    foreach ( s in level.a_s_perk_machines ?? [] ) owc_stock_add( "perk", s.origin, s.angles, isstring( s.script_noteworthy ) ? s.script_noteworthy : isstring( s.str_scriptable ) ? s.str_scriptable : "?" );
    if ( isdefined( level._ammo_cache_info ) ) foreach ( s in level._ammo_cache_info.a_s_ammo_cache_locations ?? [] ) { if ( !istrue( s.zmo_copy ) ) owc_stock_add( "ammo", s.origin, s.angles, "" ); }
    foreach ( s in getentarray( "script_model", #classname ) ) owc_stock_model( s );
    level utility::flag_wait( "scriptables_ready" );
    foreach ( s in getscriptablearray( "scriptable", #code_classname ) ) owc_stock_model( s );
    for ( level.owc_sdi = 0; level.owc_sdi < 64; level.owc_sdi++ ) setdvar( "owc_stock" + level.owc_sdi, level.owc_sd[ level.owc_sdi ] );
}

function owc_stock_door( s )
{
    level.owc_sdo = s.origin;
    if ( !isdefined( level.owc_sdo ) && isdefined( s.interact ) ) level.owc_sdo = s.interact.origin;
    if ( !isdefined( level.owc_sdo ) ) return;
    level.owc_sdl = int( level.owc_sdo[ 0 ] ) + "," + int( level.owc_sdo[ 1 ] );
    level.owc_sdc = 0;
    if ( isdefined( s.interact ) && isarray( s.interact.doors ) )
    {
        foreach ( d in s.interact.doors )
        {
            if ( !isdefined( d ) || !isdefined( d.origin ) || !isdefined( d.model ) || d.model == "" ) continue;
            level.owc_sdc++;
            owc_stock_add( "door", d.origin, d.angles, level.owc_sdl );
        }
    }
    if ( level.owc_sdc == 0 ) owc_stock_add( "door", level.owc_sdo, s.angles, level.owc_sdl );
}

function owc_stock_add( type, org, ang, ref )
{
    if ( !isdefined( org ) ) return;
    if ( type == "model" )
    {
        level.owc_stock_model_key = ref + " " + int( org[ 0 ] ) + " " + int( org[ 1 ] ) + " " + int( org[ 2 ] );
        if ( isdefined( level.owc_stock_modelseen[ level.owc_stock_model_key ] ) ) return;
        level.owc_stock_modelseen[ level.owc_stock_model_key ] = 1;
    }
    level.owc_sda = isdefined( ang ) ? int( ang[ 1 ] ) : 0;
    level.owc_sde = " " + type + " " + int( org[ 0 ] ) + " " + int( org[ 1 ] ) + " " + int( org[ 2 ] ) + " " + level.owc_sda + " " + ref + ";";
    if ( level.owc_sd[ level.owc_sdi ].size + level.owc_sde.size > 900 && level.owc_sdi < 63 ) level.owc_sdi++;
    level.owc_sd[ level.owc_sdi ] = level.owc_sd[ level.owc_sdi ] + level.owc_sde;
}

function owc_stock_model( model_ent )
{
    if ( !isdefined( model_ent ) || !isdefined( model_ent.origin ) || !isdefined( model_ent.model ) || !isdefined( model_ent.model.script_modelname ) ) return;
    if ( !isstring( model_ent.model.script_modelname ) || model_ent.model.script_modelname == "" ) return;
    owc_stock_add( "model", model_ent.origin, model_ent.angles, model_ent.model.script_modelname );
}

function owc_v_stock()
{
    level endon( #"game_ended" );
    if ( utility::flag_exist( "doorbuy_init_complete" ) ) level utility::flag_wait( "doorbuy_init_complete" );
    level utility::flag_wait( "begin_round_logic" );
    wait 1;
    foreach ( e in level.owc_var.el )
    {
        level.owc_se = e;
        if ( level.owc_se[ 0 ] == "piece" || level.owc_se.size < 13 || !issubstr( level.owc_se[ 12 ], "stock" ) ) continue;
        level.owc_sorg = ( level.owc_se[ 5 ], level.owc_se[ 6 ], 0 );
        level.owc_smoved = level.owc_se[ 10 ] || distance2d( ( level.owc_se[ 1 ], level.owc_se[ 2 ], 0 ), level.owc_sorg ) >= 8;
        if ( level.owc_se[ 0 ] == "door" ) owc_v_stock_door();
        else if ( ( level.owc_smoved || owc_v_spawn_on( level.owc_se ) > 0 ) && level.owc_se[ 0 ] == "perk" ) owc_v_stock_perk();
        else if ( ( level.owc_smoved || owc_v_spawn_on( level.owc_se ) > 0 ) && level.owc_se[ 0 ] == "ammo" ) owc_v_stock_ammo();
        else if ( ( level.owc_smoved || level.owc_se[ 10 ] ) && level.owc_se[ 0 ] == "model" ) owc_v_stock_model();
    }
}

function owc_v_stock_model()
{
    level.owc_stock_model_source = strtok( level.owc_se[ 12 ], "|" )[ 1 ];
    level.owc_stock_model_origin = ( level.owc_se[ 5 ], level.owc_se[ 6 ], level.owc_se[ 13 ] );
    level.owc_stock_model_pitch = level.owc_se.size > 16 ? level.owc_se[ 16 ] : 0;
    level.owc_stock_model_roll = level.owc_se.size > 17 ? level.owc_se[ 17 ] : 0;
    foreach ( s in getentarray( "script_model", #classname ) )
    {
        if ( !isdefined( s.model ) || !isdefined( s.model.script_modelname ) || s.model.script_modelname != level.owc_stock_model_source ) continue;
        if ( distance( s.origin, level.owc_stock_model_origin ) > 12 ) continue;
        if ( level.owc_se[ 10 ] ) s delete();
        else
        {
            s setorigin( ( level.owc_se[ 1 ], level.owc_se[ 2 ], level.owc_se[ 3 ] ) );
            s.angles = ( level.owc_stock_model_pitch, level.owc_se[ 4 ], level.owc_stock_model_roll );
            if ( level.owc_se[ 7 ] != level.owc_stock_model_source ) s setmodel( level.owc_se[ 7 ] );
        }
        return;
    }
    foreach ( s in getscriptablearray( "scriptable", #code_classname ) )
    {
        if ( !isdefined( s.model ) || !isdefined( s.model.script_modelname ) || s.model.script_modelname != level.owc_stock_model_source ) continue;
        if ( distance( s.origin, level.owc_stock_model_origin ) > 12 ) continue;
        if ( level.owc_se[ 10 ] ) s freescriptable();
        else
        {
            s setorigin( ( level.owc_se[ 1 ], level.owc_se[ 2 ], level.owc_se[ 3 ] ) );
            s.angles = ( level.owc_stock_model_pitch, level.owc_se[ 4 ], level.owc_stock_model_roll );
            if ( level.owc_se[ 7 ] != level.owc_stock_model_source ) s setmodel( level.owc_se[ 7 ] );
        }
        return;
    }
}

function owc_v_stock_door()
{
    if ( level.owc_se[ 11 ] == "normal" ) return;
    foreach ( s in level.a_s_doorbuys ?? [] )
    {
        if ( !isdefined( s.origin ) || !isdefined( s.interact ) || distance2d( ( s.origin[ 0 ], s.origin[ 1 ], 0 ), level.owc_sorg ) > 32 ) continue;
        if ( level.owc_se[ 11 ] == "locked" ) s.interact.b_disabled = 1;
        else
        {
            level.b_skip_doorbuy_power_check = 1;
            s.interact thread doorbuy::doorbuy_used();
            level.b_skip_doorbuy_power_check = undefined;
        }
    }
}

function owc_v_stock_perk()
{
    foreach ( s in level.a_s_perk_machines ?? [] )
    {
        if ( !isdefined( s.origin ) || !isdefined( s.mdl_perk_machine ) || distance2d( ( s.origin[ 0 ], s.origin[ 1 ], 0 ), level.owc_sorg ) > 32 ) continue;
        if ( istrue( s.owc_always_on ) ) continue;
        if ( isent( s.mdl_perk_machine ) )
        {
            if ( isdefined( s.mdl_perk_machine.interact ) ) s.mdl_perk_machine.interact delete();
            s.mdl_perk_machine delete();
        }
        else s.mdl_perk_machine freescriptable();
    }
}

function owc_v_stock_ammo()
{
    if ( !isdefined( level._ammo_cache_info ) ) return;
    foreach ( s in level._ammo_cache_info.a_s_ammo_cache_locations ?? [] )
    {
        if ( istrue( s.zmo_copy ) || !isdefined( s.origin ) || distance2d( ( s.origin[ 0 ], s.origin[ 1 ], 0 ), level.owc_sorg ) > 32 ) continue;
        if ( isent( s.mdl_ammo_cache ) )
        {
            s.mdl_ammo_cache delete();
            if ( isdefined( s.ammocache_trigger ) ) s.ammocache_trigger freescriptable();
        }
        if ( isdefined( s.ammocache_trigger ) && s.ammocache_trigger isscriptableinstance() )
        {
            s.ammocache_trigger notify( #"death" );
            s.ammocache_trigger freescriptable();
        }
    }
}

function owc_v_craft_unlock()
{
    level endon( #"game_ended" );
    while ( 1 )
    {
        wait 1;
        if ( !isdefined( level.a_s_crafting_tables ) ) continue;
        boss = 0;
        foreach ( t in level.a_s_crafting_tables )
        {
            if ( isdefined( t.model_table ) && isdefined( t.model_table.interact ) && isdefined( t.model_table.interact.craftingtabledisabledstringoverride ) )
            {
                t.model_table.interact.craftingtabledisabledstringoverride = undefined;
                boss = 1;
            }
        }
        if ( !boss ) continue;
        crafting_table::set_crafting_table_vfx( "static" );
        foreach ( player in level.players )
        {
            player.crafting_table_disabled = 0;
            player.b_close_craftingtable = 0;
        }
    }
}
