do
local G=_G
local R=rawget(G,"OWC_VARIANTS")
if type(R)~="table" then R={};rawset(G,"OWC_VARIANTS",R) end
R["wardens_lair_v1_3"]={
{row=1000088304,source=1000000006,menu=1000000008,label="wardens_lair_v1_3_solo",asset="sat_zm_rb",ui_from_menu=false,map="zm_sat_scarab",poi="owc_v_wardens_lair_v1_3",title="Wardens Lair",desc="Fight for your life in the Wardens arena, complete the easter egg to unlock secret rewards and trials."},
{row=1000088305,source=1000000007,menu=1000000009,label="wardens_lair_v1_3_squad",asset="sat_zm_rb",ui_from_menu=false,map="zm_sat_scarab",poi="owc_v_wardens_lair_v1_3",title="Wardens Lair",desc="Fight for your life in the Wardens arena, complete the easter egg to unlock secret rewards and trials."},
}
local A=rawget(G,"ONE_WINDOW_MENU")
if type(A)=="table" and type(A.publish)=="function" then pcall(A.publish,"frontEnd.playlists.category") end
end
