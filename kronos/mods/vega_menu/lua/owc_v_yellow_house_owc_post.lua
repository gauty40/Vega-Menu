do
local G=_G
local R=rawget(G,"OWC_VARIANTS")
if type(R)~="table" then R={};rawset(G,"OWC_VARIANTS",R) end
R["yellow_house_owc"]={
{row=1000048696,source=1000000000,menu=1000000008,label="yellow_house_owc_solo",asset="sat_zm_rb",ui_from_menu=false,map="zm_sat_mantis",poi="owc_my_variant",title="yellow house OWC",desc="Survive a custom One Window Challenge on Paradox Junction.",image="owc_card_yellow_house_owc"},
{row=1000048697,source=1000000001,menu=1000000009,label="yellow_house_owc_squad",asset="sat_zm_rb",ui_from_menu=false,map="zm_sat_mantis",poi="owc_my_variant",title="yellow house OWC",desc="Survive a custom One Window Challenge on Paradox Junction.",image="owc_card_yellow_house_owc"},
}
local A=rawget(G,"ONE_WINDOW_MENU")
if type(A)=="table" and type(A.publish)=="function" then pcall(A.publish,"frontEnd.playlists.category") end
end
