#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\common\trace;
#using scripts\mp\zm\systems\zone_manager;
#namespace zm_one_window_arena;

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

autoexec owca_init()
{
    // OWC_VARIANT_CALLS_BEGIN
    owc_register_dravakars_mountain();
    owc_register_my_one_window_variant();
    owc_register_rex_owc();
    owc_register_yellow_house_owc();
    owc_register_test_map();
    owc_register_wardens_lair_v1_3();
    // OWC_VARIANT_CALLS_END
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
    while ( getdvarint( @"owc_force", 0 ) == 0 && !owc_selected() ) wait 1;
    owca_start();
}
function owca_start()
{
    setdvar( @"owc_arena", "1" );
    level thread owca_main();
}

function owc_selected()
{
    if ( getdvarint( @"owc_force", 0 ) != 0 ) return true;
    level.owca_poi = getdvar( @"hash_dddf7dca1a52e591", "null" );
    level.owca_map = getdvar( "mapname" );
    if ( owca_variant() ) return true;
    if ( level.owca_poi == "one_window_challenge" && ( level.owca_map == "zm_sat_scarab" || getdvar( "ui_mapname" ) == "zm_sat_scarab" ) ) return true;
    return level.owca_poi == "owc_my_variant" && ( level.owca_map == "zm_sat_mantis" || getdvar( "ui_mapname" ) == "zm_sat_mantis" );
}
function owca_on()
{
    if ( getdvarint( @"owc_arena", 1 ) == 0 ) return false;
    level.owca_map = getdvar( "mapname", "" );
    level.owca_poi = getdvar( @"hash_dddf7dca1a52e591", "null" );
    if ( owca_variant() ) return true;
    if ( level.owca_poi == "owc_my_variant" ) return owc_selected() && ( level.owca_map == "zm_sat_mantis" || getdvar( "ui_mapname", "" ) == "zm_sat_mantis" );
    return owc_selected() && ( level.owca_map == "zm_sat_scarab" || getdvar( "ui_mapname", "" ) == "zm_sat_scarab" );
}
function owca_main()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );
    if ( !owca_on() )
    {
        return;
    }

    if ( owca_variant() || getdvar( @"hash_dddf7dca1a52e591", "null" ) == "owc_my_variant" )
    {
        owca_enable_all_zones();
        level.owca_ready = 1;
        level callback::add( #"player_spawned", &owca_spawned );
        foreach ( player in level.players )
        {
            if ( isdefined( player ) ) player thread owca_move();
        }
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
function owca_enable_all_zones()
{
    level utility::flag_wait( "zone_setup_finished" );
    level.owca_zone_names = getarraykeys( zone_manager::get_inited_zones() );
    foreach ( name in level.owca_zone_names )
    {
        if ( !isdefined( zone_manager::get_zone_struct( name ) ) ) continue;
        zone_manager::set_zone_enabled( name, 1 );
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
    self.owca_yaw = -90;
    if ( getdvar( @"hash_dddf7dca1a52e591", "null" ) == "owc_my_variant" )
    {
        self.owca_dest = ( 78825, -31623, -64 );
        self.owca_yaw = 0;
    }
    if ( owca_variant() )
    {
        self.owca_dest = level.owca_var.ps;
        self.owca_yaw = level.owca_var.psyaw;
    }

    self.owca_idx = 0;
    foreach ( player in level.players )
    {
        if ( player == self ) break;
        self.owca_idx++;
    }
    self.owca_slot = [ 0, -1, 1, -2, 2, -3, 3 ][ self.owca_idx % 7 ];
    self.owca_base = self.owca_dest;
    if ( self.owca_slot != 0 )
    {
        self.owca_dest = self.owca_base + anglestoright( ( 0, self.owca_yaw, 0 ) ) * ( self.owca_slot * getdvarint( @"owc_spawn_gap", 70 ) );
        self.owca_tr = trace::ray_trace( self.owca_base + ( 0, 0, 40 ), self.owca_dest + ( 0, 0, 40 ), [], undefined, 0, 0, 1 );
        if ( !isdefined( self.owca_tr ) || self.owca_tr[ "fraction" ] < 1 ) self.owca_dest = self.owca_base;
        else
        {
            self.owca_tr = trace::ray_trace( self.owca_dest + ( 0, 0, 40 ), self.owca_dest - ( 0, 0, 200 ), [], undefined, 0, 0, 1 );
            if ( !isdefined( self.owca_tr ) || self.owca_tr[ "fraction" ] <= 0 || self.owca_tr[ "fraction" ] >= 1 ) self.owca_dest = self.owca_base;
            else self.owca_dest = self.owca_tr[ "position" ];
        }
    }
    self setadditionalstreamposuntilcleared( self.owca_dest, 3 );

    if ( isdefined( level.owc_var ) && isdefined( level.owc_var.tpwait ) ) wait level.owc_var.tpwait;
    else wait getdvarint( @"owc_arena_wait", 10 );
    self dontinterpolate();
    self setorigin( self.owca_dest );
    self setplayerangles( ( 0, self.owca_yaw, 0 ) );
    wait 3;
    self clearadditionalstreampos();
}

function owca_variant()
{
    level.owca_vpoi = getdvar( @"hash_dddf7dca1a52e591", "null" );
    if ( !isdefined( level.owc_variants ) || !isdefined( level.owc_variants[ level.owca_vpoi ] ) ) return false;
    level.owca_var = level.owc_variants[ level.owca_vpoi ];
    return getdvar( "mapname" ) == level.owca_var.map || getdvar( "ui_mapname" ) == level.owca_var.map;
}
