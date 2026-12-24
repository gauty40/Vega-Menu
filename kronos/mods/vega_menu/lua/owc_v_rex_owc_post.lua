do
local G=_G
local R=rawget(G,"OWC_VARIANTS")
if type(R)~="table" then R={};rawset(G,"OWC_VARIANTS",R) end
R["rex_owc"]={
{row=1000014960,source=1000000006,menu=1000000008,label="rex_owc_solo",asset="sat_zm_rb",ui_from_menu=false,map="zm_sat_scarab",poi="owc_v_rex_owc",title="rex_owc",desc="Survive a custom One Window Challenge on Rex Infernus."},
{row=1000014961,source=1000000007,menu=1000000009,label="rex_owc_squad",asset="sat_zm_rb",ui_from_menu=false,map="zm_sat_scarab",poi="owc_v_rex_owc",title="rex_owc",desc="Survive a custom One Window Challenge on Rex Infernus."},
}
local A=rawget(G,"ONE_WINDOW_MENU")
if type(A)=="table" and type(A.publish)=="function" then pcall(A.publish,"frontEnd.playlists.category") end
end
