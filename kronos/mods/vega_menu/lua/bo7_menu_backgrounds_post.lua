local books = rawget(_G, "BO7MenuFlipbooks") or {}
books["christmas"] = { prefix = "gcp_bg_christmas_", count = 1, fps = 12, still = true, label = "Christmas" }
books["gcp_bg_pug_0001"] = { prefix = "gcp_bg_gcp_bg_pug_0001_", count = 1, fps = 12, still = true, label = "pug" }
books["lyra"] = { prefix = "gcp_bg_lyra_", count = 1, fps = 12, still = true, label = "Lyra" }
books["micha"] = { prefix = "gcp_bg_micha_", count = 1, fps = 12, still = true, label = "Micha" }
books["mushroom"] = { prefix = "gcp_bg_mushroom_", count = 1, fps = 12, still = true, label = "mushroom" }
books["wesley"] = { prefix = "gcp_bg_wesley_", count = 1, fps = 12, still = true, label = "Wesley" }
rawset(_G, "BO7MenuFlipbooks", books)
local mapbooks = rawget(_G, "BO7MenuMapBackgrounds") or {}
rawset(_G, "BO7MenuMapBackgrounds", mapbooks)
local maps = rawget(_G, "BO7MenuMapImages") or {}
rawset(_G, "BO7MenuMapImages", maps)
