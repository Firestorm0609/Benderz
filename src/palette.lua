-- Curated palette for NARUTO VS YUGI MUTO, Chapter 1.
-- Colors are 0xRRGGBBAA integers so they can be written to RGBA cels directly.
local M = {}

local function rgb(hex, a)
  return tonumber(hex, 16) * 256 + (a or 255)
end
M.rgb = rgb
M.alpha = function(c, a)
  return (c & 0xFFFFFF00) | (a & 255)
end

local P = {}
local list = {}
local function add(name, hex)
  local v = rgb(hex)
  P[name] = v
  list[#list + 1] = { name = name, color = v }
end

-- Neutrals and smoke
add("ink", "07060D"); add("void", "04050B")
add("night0", "0B0D1A"); add("night1", "121529"); add("night2", "1A1D36")
add("slate0", "232745"); add("slate1", "2D3154"); add("slate2", "3B4068")
add("slate3", "505685"); add("slate4", "6E75A6"); add("mist", "9BA2C8")
add("smoke0", "363853"); add("smoke1", "5B5E7C"); add("smoke2", "8588A6"); add("smoke3", "B6B8CE"); add("smoke4", "DEDFEA")
add("white", "F8F4E8"); add("cream", "FFE9BF")

-- Stone arena
add("stone0", "0D0F1B"); add("stone1", "151829"); add("stone2", "1E2237"); add("stone3", "292E46")
add("stone4", "363C59"); add("stone5", "474E6F"); add("stone6", "5C6489"); add("stone7", "7C84A8")
add("floor0", "111421"); add("floor1", "191D30"); add("floor2", "22273D"); add("floor3", "2D334D")
add("floor4", "3D4564"); add("floor5", "525B80"); add("crack", "080912")

-- Gold chakra / Naruto
add("gold0", "FFF8CC"); add("gold1", "FFEB85"); add("gold2", "FFD24A"); add("gold3", "FFA41F")
add("gold4", "F07816"); add("gold5", "B94A12"); add("gold6", "76270F")
add("nar_orange", "FF8C1A"); add("nar_orange_hi", "FFAA3D"); add("nar_orange_sh", "BB4B12")
add("nar_navy", "17233F"); add("nar_navy_hi", "2B3B63")
add("nar_skin", "FFD2A0"); add("nar_skin_sh", "D98B62"); add("nar_skin_hi", "FFE8C8")
add("nar_hair", "FFE14A"); add("nar_hair_sh", "C99B20"); add("nar_eye", "49B6FF")

-- Yugi
add("yugi_hair", "241435"); add("yugi_hair2", "482461"); add("yugi_pink", "E0499A")
add("yugi_bang", "FFE3A6"); add("yugi_bang_sh", "C69A54")
add("yugi_blue", "2B4DB8"); add("yugi_blue_sh", "172B6B"); add("yugi_blue_hi", "4F76E4")
add("yugi_skin", "FFD2A0"); add("yugi_skin_sh", "D98B62"); add("yugi_eye", "A66BFF"); add("yugi_gold", "FFD25A")

-- Dark Magician
add("dm_purple", "7B35D6"); add("dm_purple_sh", "3D1A78"); add("dm_purple_dk", "28104F"); add("dm_purple_hi", "B36AFF")
add("dm_trim", "FF67D4"); add("dm_hat", "5A22AD"); add("dm_hat_sh", "2B105C"); add("dm_hat_hi", "8A4DE0")
add("dm_skin", "E8B88C"); add("dm_skin_sh", "AA7656")
add("dm_green", "3AD67D"); add("dm_green_hi", "B8FF9B"); add("dm_green_sh", "167A55"); add("dm_gold", "FFD25A")

-- Purple magic
add("mag0", "FCEBFF"); add("mag1", "E8B3FF"); add("mag2", "C774FF"); add("mag3", "9945EC")
add("mag4", "6A23B8"); add("mag5", "3F127C"); add("mag6", "220843"); add("mag7", "12041F")
add("shield", "B9ECFF"); add("shield_sh", "5BA6E8")

-- Title: sunset ninja village
add("sky0", "24143F"); add("sky1", "4E245E"); add("sky2", "8E3A62"); add("sky3", "D25E52")
add("sky4", "F58B47"); add("sky5", "FFC266"); add("sky6", "FFE3A0")
add("roof0", "321724"); add("roof1", "56232C"); add("roof2", "8A3730"); add("roof3", "B9553A")
add("leaf", "E8792B"); add("leaf_hi", "FFA842"); add("leaf_sh", "8B3516")
add("lantern", "FFE38C")

-- Title: purple card shop
add("room0", "0E0820"); add("room1", "181033"); add("room2", "25174C"); add("room3", "342063")
add("felt0", "421D75"); add("felt1", "632EA0"); add("felt2", "8046BA")
add("card_back", "371A73"); add("card_back_hi", "5630A6"); add("card_edge", "E7B85A")
add("wood0", "28182F"); add("wood1", "442944"); add("wood2", "5E3B59")
add("neon", "A75BFF"); add("cyan", "59D8FF")

-- Impact and UI
add("impact_gold", "FFF1B0"); add("impact_purple", "F1D9FF"); add("red", "F24B4B")
add("hit_ink", "1A0B2E"); add("ui_shadow", "06050B")

M.P = P
M.list = list
return M
