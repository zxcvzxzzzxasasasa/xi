-- Animal Atlas
-- A clean, client-side viewer for ReplicatedStorage.Datas.Animals.
-- Search, sort, inspect and export animal data. RightShift toggles the window.
-- Clipboard export is supported when the runtime exposes setclipboard/toclipboard.
-- Seen animals are recorded between executions using executor readfile/writefile.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
assert(player, "Animal Atlas must run on the client.")
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "AnimalAtlas"
local HISTORY_FILE = "AnimalAtlas_SeenAnimals.txt"
local SEARCH_DELAY = 0.12
local RENDER_BATCH_SIZE = 35

local palette = {
    background = Color3.fromRGB(13, 17, 25),
    surface = Color3.fromRGB(21, 27, 38),
    raised = Color3.fromRGB(29, 37, 51),
    input = Color3.fromRGB(16, 22, 32),
    border = Color3.fromRGB(48, 61, 80),
    accent = Color3.fromRGB(96, 220, 205),
    blue = Color3.fromRGB(67, 133, 214),
    text = Color3.fromRGB(238, 244, 251),
    secondary = Color3.fromRGB(164, 179, 196),
    muted = Color3.fromRGB(112, 130, 151),
    danger = Color3.fromRGB(234, 107, 120),
}

local rarityRanks = {
    Common = 1,
    Uncommon = 2,
    Rare = 3,
    Epic = 4,
    Legendary = 5,
    Mythic = 6,
    Secret = 7,
    OG = 8,
}

local rarityColors = {
    common = Color3.fromRGB(153, 170, 190),
    uncommon = Color3.fromRGB(108, 208, 143),
    rare = Color3.fromRGB(102, 171, 247),
    epic = Color3.fromRGB(194, 139, 255),
    legendary = Color3.fromRGB(255, 190, 94),
    mythic = Color3.fromRGB(243, 111, 178),
    secret = Color3.fromRGB(96, 220, 205),
    og = Color3.fromRGB(255, 224, 144),
}

local sortOptions = { "Name", "Income", "Cost", "Rarity", "Obtain", "Original" }

local function normalize(value)
    local text = tostring(value == nil and "" or value):lower()
    text = text:gsub("^%s+", "")
    text = text:gsub("%s+$", "")
    return text
end

-- Original exclusion catalogue, kept separate from viewer logic for easy editing.
-- Exact names are matched case-insensitively; additional egg/granny/exam
-- rules below preserve the original script's behavior.
local knownAnimalNames = [=[
1x1x1x1
25
4th Bros
67
Abyssaloco
Admin Lucky Block
Agarrini la Palini
Alessio
Anpali Babel
Antonio
Appelini
Aquanaut
Aquarino
Arcadopus
Arcadragon
Astrolero Cervalero
Avocadini Antilopini
Avocadini Guffo
Avocadorilla
Bacuru and Egguru
Ballerina Cappuccina
Ballerina Peppermintina
Ballerino Lololo
Bambini Crostini
Bambu Bambu Sahur
Bananita Dolphinita
Bananito
Bananito Bandito
Bandito Axolito
Bandito Bobritto
Baskito
Baskito Egg
Bearito Cabinito
Beavo Potto
Bee Loco
Bee Lucky Block
Belula Beluga
Berenjello Angello
Berryno
Bisonte Giuppitere
Blackhole Goat
Blueberrinni Octopusini
Boatito Auratito
Boba Panda
Bombardini Tortinii
Bombardiro Crocodilo
Bombardiro Vaccariro
Bombombini Gusini
Boneca Ambalabu
Boppin Bunny
Brainrot God Lucky Block
Brasilini Berimbini
Brr Brr Patapim
Brr es Teh Patipum
Brri Brri Bicus Dicus Bombicus
Brunito Marsito
Brutto Gialutto
Bucketoro
Bufalino Boomberino
Buho de Fuego
Buho de Noelo
Buho de Volto
Buho del Cielo
Bulbito Bandito Traktorito
Bumbatron
Bunito Bunito Spinito
Bunny and Eggy
Bunny Bunny Bunny Sahur
Bunny Bunny Bunny Sahur Egg
Bunny Tralala
Bunny Tralala Egg
Bunnyman
Buntteo
Buntteo Egg
Burbaloni Loliloli
Burguro And Fryuro
Burrito Bandito
Burrito Bat
Cacasito Satalito
Cachorrito Melonito
Cacto Hipopotamo
Camera Ramena
Candini Fluffini
Cangurato Gelato
Capi Taco
Capitano Americano
Capitano Gullini
Capitano Moby
Cappuccino Assassino
Cappuccino Clownino
Caramello Filtrello
Carloo
Carrotini Brainini
Cash or Card
Cavallo Virtuoso
Cavallo Virtuso
Caylusaurus
Celestial Pegasus
Celularcini Viciosini
Centrucci Nuclucci
Cerberus
Chachechi
Chef Crabracadabra
Chicleteira Bicicleteira
Chicleteira Champeona
Chicleteira Cupideira
Chicleteira Noelteira
Chicleteira Surfeiteira
Chicleteirina Bicicleteirina
Chicli Chicla
Chihuanini Taconini
Chill Puppy
Chillin Chili
Chimnino
Chimpanzini Bananini
Chipso and Queso
Chocco Bunny
Chrismasmamat
Churrito Bunnito
Churrito Bunnito Egg
Cigno Fulgoro
Clickerino Crabo
Cloverat Clapat
Clovkur Kurkur
Coco and Mango
Cocoa Assassino
Cocofanto Elefanto
Cocosini Mama
Cocoteddy
Cola Cat
Conetto Morsetto
Cooki and Milki
Corn Corn Corn Sahur
Crabbo Limonetta
Craburger
Cuadramat and Pakrahmatmamat
Cupcake Koala
Cupid Cupid Sahur
Cupid Hotspot
Deputy Leopard
Digi Narwhal
Divino Platypio
DJ Panda
Doi Doi Do
Dolphini Jetskini
Donkeyturbo Express
Dragon Aquanini
Dragon Cannelloni
Dragon Gingerini
Dug dug dug
Duggy Bros
Dul Dul Dul
Dumborino Miracello
Easter Easter Easter Sahur
Easter Easter Easter Sahur Egg
Egg Lucky Block
Eggdin Egg Egg Dun
Eggdin Egg Egg Dun Egg
Eid Eid Eid Sahur
Electro Quacko
Elefanto Frigo
Esok Goala
Esok Sekolah
Espresso Signora
Eviledon
Examen Bros
Extinct Ballerina
Extinct Matteo
Extinct Tralalero
Festive 67
Festive Lucky Block
Fishboard
Fishino Clownino
Fizzy Soda
Flancito
Flipa Sandala
Flippo Marino
Fluriflura
Fortunu and Cashuru
Foxini Lanternini
Fragola La La La
Fragrama and Chocrama
Frankentteo
Frigo Camelo
Frio Ninja
Frogato Pirato
Frogo Elfo
Frullato Framingo
Futbolini Skatini
Ganganzelli Trulala
Gangster Footera
Garama and Madundung
Gato Celesto
Gattatino Nyanino
Gattino Hydrantino
Gattito Tacoto
Gelatina Volatina
Gelato Lumacho
Giftini Spyderini
Ginger Cisterna
Ginger Gerat
Ginger Globo
Girafa Celestre
Girafini Raftini
Glaciator
Globa Steppa
Glorbo Fruttodrillo
GOAT
Gobblino Uniciclino
Gold and Diamond
Gold Egg
Gold Elf
Gold Gold Gold
Gorillo Subwoofero
Gorillo Watermelondrillo
Grabatron
Graipuss Medussi
Granchiello Spiritell
Granny
Griffin
Gub
Guerriro Digitale
Guest 666
Gym Bros
Harpuccino
Headless Horseman
Heart Lucky Block
Hippo Golazo
Hippo Jacuzzo
Ho Ho Ho Sahur
Holy Arepa
Honey Honey Bear
Honey Honey Narwhal
Hopilikalika Hopilikalako
Hopilikalika Hopilikalako Egg
Horegini Boom
Hydra Bunny
Hydra Bunny Egg
Hydra Dragon Cannelloni
Hydra Serpent
Jacko Jack Jack
Jacko Spaventosa
Jackorilla
Jelly Moby
Jingle Jingle Sahur
Job Job Job Sahur
John Doe
John Pork
Jolly Jolly Sahur
Kalika Bros
Karker Sahur
Karkerheart Luvkur
Karkerkar Kurkur
Ketchuru and Musturu
Ketupat Bros
Ketupat Kepat
Koala Parabala
Kraken
Krupuk Pagi Pagi
La Anniversary Grande
La Breakfast Combinasion
La Casa Boo
La Craft Machine
La Cucaracha
La Easter Grande
La Extinct Grande
La Food Combinasion
La Fuse Machine
La Ginger Sekolah
La Grande Combinasion
La Jolly Grande
La Karkerkar Combinasion
La Lucky Grande
La Romantic Grande
La Sahur Combinasion
La Secret Combinasion
La Spooky Grande
La Summer Grande
La Supreme Combinasion
La Taco Combinasion
La Vacca Jacko Linterino
La Vacca Lepre Lepreino
La Vacca Prese Presente
La Vacca Saturno Saturnita
Las Capuchinas
Las Sis
Las Tralaleritas
Las Vaquitas Saturnitas
Lavadorito Spinito
Lazy Ducky
Lemonita Splashita
Leprechaun Lucky Block
Lerulerulerule
Lionel Cactuseli
Lirilì Larilà
List List List Sahur
Los 25
Los 67
Los Admins
Los Amigos
Los Bombinitos
Los Bros
Los Bunitos
Los Bunitos Egg
Los Burritos
Los Candies
Los Chicleteiras
Los Chihuaninis
Los Chillis
Los Combinasionas
Los Cornis
Los Crocodillitos
Los Cucarachas
Los Cupids
Los Dragons
Los Fruits
Los Gattitos
Los Hackers
Los Hotspotsitos
Los Jobcitos
Los Jolly Combinasionas
Los Karkeritos
Los Lucky Blocks
Los Mariachis
Los Matteos
Los Mi Gatitos
Los Mobilis
Los Noobinis
Los Nooo My Hotspotsitos
Los Orcalitos
Los Planitos
Los Primos
Los Puggies
Los Quesadillas
Los Secret Combinasionas
Los Sekolahs
Los Sigmas
Los Spaghettis
Los Spooky Combinasionas
Los Spyderinis
Los Sweethearts
Los Taco Blocks
Los Tacoritas
Los Tangcitos
Los Tictacs
Los Tipi Tacos
Los Tortus
Los Tralaleritos
Los Trios
Los Tungtungtungcitos
Love Love Bear
Love Love Love Sahur
Lovin Rose
Luck Luck Luck Sahur
Lumaca Malefica
Luv Luv Luv
Magi Ribbitini
Malame Amarele
Mangolini Parrocini
Mariachi Corazoni
Mastodontico Telepiedone
Matteo
Meowl
Mi Gatito
Mieteteira Bicicleteira
Moby Bros
Money Money Bros
Money Money Man
Money Money Puggy
Money Money Reindeer
Motorino Bumbino
Mummio Rappitto
Mummy Ambalabu
Mythic Lucky Block
Nacho Spyder
Nachorilla
Naughty Naughty
Noo La Polizia
Noo my Candy
Noo my Eggs
Noo my Eggs Egg
Noo my Examen
Noo my Gold
Noo my Heart
Noo my Present
Noo my Resume
Noobini Pizzanini
Noobini Santanini
Noodle Noodle Poodle
Nooo My Hotspot
Nuclearo Dinossauro
Octo Lucky Block
Octoball
Odin Din Din Dun
Ombrello Topolino
Orangutini Ananassini
Orbi Mochi
Orcaledon
Orcalero Orcala
Orcalita Orcala
Orchidox
Pakrahmatmamat
Pakrahmatmatina
Pancake and Syrup
Panda Popanda
Pandaccini Bananini
Pandanini Frostini
Paradiso Axolottino
Patteo
Pelican Pachetto
Pengolino Nuvoletto
Penguin Tree
Penguino Cocosino
Perochello Lemonchello
Perrito Burrito
Peschito Machito
Pi Pi Watermelon
Piccione Macchina
Piccionetta Macchina
Piccionetta Machina
Pinealotto Fruttarino
Pineaplino
Pipi Avocado
Pipi Corni
Pipi Kiwi
Pipi Potato
Pirulitoita Bicicleteira
Pizza and Ranch
Please my Present
Pogo Pogo Penguin
Polaroidini
Pop Pop Petalini
Pop Pop Sahur
Popcuru and Fizzuru
Pot Hotspot
Pot Pumpkin
Premium Bee Lucky Block
Premium Egg Lucky Block
Premium Festive Lucky Block
Premium Heart Lucky Block
Premium Leprechaun Lucky Block
Premium Octo Lucky Block
Pretzo Robo
Puffaball
Puffino Builderino
Pumpkini Spyderini
Quackalena
Quackini Snackini
Quackini Snackini Egg
Quackula
Queen Bee
Quesadilla Crocodila
Quesadillo Vampiro
Quivioli Ameleonni
Quivoli Ameleoni
Raccooni Jandelini
Rang Ring Bus
Ref Ref Ref Sahur
Reindeer Tralala
Reinito Sleighito
Rhino Helicopterino
Rhino Toasterino
Rico Dinero
Robo Grafito
Rocco Disco
Rocketini Frostini
Rosatops Triceratino
Rosetti Tualetti
Rosey and Teddy
Rubiko and Kubiko
Rubrikiko
S'more Serat
Salamino Penguino
Sammyni Cakini
Sammyni Fattini
Sammyni Spyderini
Sammyni Truckini
Sand Sand Sand
Santa Hotspot
Santteo
Scorpino Coasterino
Sealo Regalo
Secret Lucky Block
Serafinna Medusella
Seraphino Gruyero
Sigma Boy
Sigma Girl
Signore Carapace
Sir Mangus
Skibidi Toilet
Skull Skull Skull
Snailenzo
Snailo Clovero
Spaghetti Tualetti
Spinny Hammy
Spioniro Golubiro
Spongini Quackini
Spooky and Pumpky
Spooky Lucky Block
Spyder Elephant
Squalanana
Steakini Fattini
Stoppo Luminino
Strawberrelli Flamingelli
Strawberrita
Strawberry Elephant
Sundrilla Sundae
Sushi Inu
Svinina Bombardino
Swag Soda
Swaggy Bros
Syrup Samurai
Ta Ta Ta Ta Sahur
Taco Lucky Block
Tacorillo Crocodillo
Tacorita Bicicleta
Tacoturbo Tacorito
Talpa Di Fero
Tang Tang Keletang
Tartaragno
Tartaruga Cisterna
Te Te Te Sahur
Telemorte
Tenini Ballini
Tentacolo Tecnico
Ti Ti Ti Sahur
Tic Tic Ribbit
Tictac Sahur
Tigrilini Watermelini
Tigroligre Frutonni
Tim Cheese
Tipi Topi Taco
Tirilikalika Tirilikalako
To to to Sahur
Tob Tobi Tobi
Toiletto Focaccino
Tootini Shrimpini
Toro Españolo
Torrtuginni Dragonfrutini
Tortuginni Sandcastlini
Tracoducotulu Delapeladustuz
Tractoro Dinosauro
Tralaledon
Tralalero Tralala
Tralalita Tralala
Tree Tree Tree Sahur
Trenostruzzo Turbo 3000
Trenostruzzo Turbo 4000
Trenotubo Axolotrico 9000
Tric Trac Baraboom
Trickolino
Triplito Tralaleritos
Trippi Troppi
Trippi Troppi Troppa Trippa
Trulimero Trulicina
Tuff Toucan
Tukanno Bananno
Unclito Samito
Urubini Flamenguini
Vampira Cappucina
Var Var Var
Ventoliero Pavonero
Venuspino
Vulturino Skeletono
W or L
Wombo Rollo
Yess my Examen
Yess my Resume
Yeti Claus
Yetimatic
Zebrino Pianino
Zibra Zubra Zibralini
Zombie Tralala
]=]

-- Legacy baseline: these remain hidden on the first run, while the saved
-- history automatically picks up *all* animals seen after this point.
-- The catalogue above no longer needs manual updates.
local knownAnimals = {}
for name in knownAnimalNames:gmatch("[^\r\n]+") do
    knownAnimals[normalize(name)] = true
end

-- The executor, not Roblox itself, provides readfile/writefile/isfile.
-- Save a readable tab-separated key + display-name record per line.
local savedRecords = {}
local previouslySeenKeys = {}
local previouslySeenNames = {}
local canPersist = type(readfile) == "function" and type(writefile) == "function"
local historyStatus = "FILE API MISSING"

local function trackRecord(key, displayName)
    local normalizedKey = normalize(key)
    if normalizedKey == "" then
        return
    end
    local normalizedName = normalize(displayName)
    savedRecords[normalizedKey] = {
        key = tostring(key),
        name = normalizedName ~= "" and tostring(displayName) or tostring(key),
    }
end

local function loadHistory()
    if not canPersist then
        warn("[Animal Atlas] Your executor needs readfile and writefile for automatic history.")
        return
    end

    local fileExists
    if type(isfile) == "function" then
        local ok, exists = pcall(isfile, HISTORY_FILE)
        if not ok then
            canPersist = false
            historyStatus = "FILE CHECK FAILED"
            warn("[Animal Atlas] isfile failed:", exists)
            return
        end
        fileExists = exists
    end

    if fileExists == false then
        historyStatus = "HISTORY READY"
        return
    end

    local ok, contents = pcall(readfile, HISTORY_FILE)
    if not ok then
        -- An absent file is expected on the first execution. Do not silently
        -- overwrite an existing history file if it is unreadable.
        local message = tostring(contents):lower()
        local notFound = message:find("not found", 1, true)
            or message:find("no such file", 1, true)
            or message:find("does not exist", 1, true)
        if fileExists ~= true and notFound then
            historyStatus = "HISTORY READY"
            return
        end
        canPersist = false
        historyStatus = "HISTORY READ FAILED"
        warn("[Animal Atlas] Could not read existing history:", contents)
        return
    end

    if type(contents) ~= "string" then
        canPersist = false
        historyStatus = "HISTORY READ FAILED"
        warn("[Animal Atlas] History contents are not text; will not overwrite.")
        return
    end

    for line in contents:gmatch("[^\r\n]+") do
        if line:sub(1, 1) ~= "#" then
            local key, displayName = line:match("^(.-)\t(.*)$")
            if not key then
                -- Also accept plain one-name-per-line files.
                key, displayName = line, line
            end
            if normalize(key) ~= "" then
                trackRecord(key, displayName)
                previouslySeenKeys[normalize(key)] = true
                previouslySeenNames[normalize(displayName)] = true
            end
        end
    end

    historyStatus = "HISTORY LOADED"
end

local function saveHistory(currentEntries)
    if not canPersist then
        return
    end

    -- Merge with disk history: never discard animals from older executions.
    for _, entry in ipairs(currentEntries) do
        trackRecord(entry.key, entry.name)
    end

    local lines = {
        "# Animal Atlas - previously seen animals",
        "# Format: original key <TAB> display name",
        "# Entries are saved when the module loads and hidden on the NEXT execution.",
    }
    local keys = {}
    for key in pairs(savedRecords) do
        keys[#keys + 1] = key
    end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local entry = savedRecords[key]
        local cleanKey = entry.key:gsub("[%c]", " ")
        local cleanName = entry.name:gsub("[%c]", " ")
        lines[#lines + 1] = cleanKey .. "\t" .. cleanName
    end

    local ok, reason = pcall(writefile, HISTORY_FILE, table.concat(lines, "\n") .. "\n")
    if ok then
        historyStatus = "AUTO-SAVED"
    else
        historyStatus = "SAVE FAILED"
        warn("[Animal Atlas] Could not save " .. HISTORY_FILE .. ":", reason)
    end
end

-- Snapshot the history ONCE when this script starts. New animals are saved
-- immediately, but stay visible until the next execution (even on RELOAD).
loadHistory()

local specialExclusions = {
    ["noo my examen"] = true,
    ["yess my examen"] = true,
}

local function isKnownAnimal(key, displayName)
    local keyName = normalize(key)
    local prettyName = normalize(displayName)

    if knownAnimals[keyName] or knownAnimals[prettyName]
        or previouslySeenKeys[keyName] or previouslySeenKeys[prettyName]
        or previouslySeenNames[keyName] or previouslySeenNames[prettyName] then
        return true
    end
    if specialExclusions[keyName] or specialExclusions[prettyName] then
        return true
    end

    for _, word in ipairs({ "egg", "granny" }) do
        if keyName:find(word, 1, true) or prettyName:find(word, 1, true) then
            return true
        end
    end
    return false
end

local function firstValue(...)
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        if value ~= nil and value ~= false and value ~= "" then
            return value
        end
    end
    return nil
end

local function asNumber(value)
    if typeof(value) == "number" then
        return value
    end
    if typeof(value) == "string" then
        local cleaned = value:gsub(",", "")
        return tonumber(cleaned) or 0
    end
    return 0
end

local function compactNumber(value)
    if typeof(value) ~= "number" then
        return tostring(value or 0)
    end
    if value ~= value then
        return "NaN"
    end
    if value == math.huge or value == -math.huge then
        return value < 0 and "-∞" or "∞"
    end

    local abs = math.abs(value)
    local units = {
        { 1e15, "Q" },
        { 1e12, "T" },
        { 1e9, "B" },
        { 1e6, "M" },
        { 1e3, "K" },
    }
    for _, unit in ipairs(units) do
        if abs >= unit[1] then
            local number = string.format("%.2f", value / unit[1])
            return (number:gsub("%.?0+$", "")) .. unit[2]
        end
    end
    return tostring(value)
end

local function obtainSource(data)
    local source = data.ObtainedFrom
    if typeof(source) == "table" then
        source = firstValue(source.Source, source.source, source.Name, source.name)
    end
    return tostring(firstValue(source, data.Obtain, data.Source, "Unknown"))
end

local function releaseVersion(data)
    local release = firstValue(data.Release, data.ReleaseVersion, data.Update, data.ObtainedIn)
    return release == nil and nil or tostring(release)
end

-- Converts arbitrary nested tables to consistent, readable Lua-like text.
-- Cycles are protected against, and keys are sorted for stable exports.
local function serialize(value, depth, ancestors)
    depth = depth or 0
    ancestors = ancestors or {}
    local kind = typeof(value)

    if kind == "string" then
        return string.format("%q", value)
    elseif kind == "number" or kind == "boolean" then
        return tostring(value)
    elseif kind == "nil" then
        return "nil"
    elseif kind ~= "table" then
        return string.format("%q", tostring(value))
    end

    if ancestors[value] then
        return '"<circular reference>"'
    end
    if depth >= 10 then
        return '"<maximum nesting depth>"'
    end

    ancestors[value] = true
    local keys = {}
    for key in pairs(value) do
        keys[#keys + 1] = key
    end
    table.sort(keys, function(a, b)
        local aText, bText = tostring(a), tostring(b)
        if aText == bText then
            return typeof(a) < typeof(b)
        end
        return aText < bText
    end)

    local indent = string.rep("    ", depth)
    local childIndent = indent .. "    "
    local output = { "{" }
    for _, key in ipairs(keys) do
        output[#output + 1] = childIndent .. "[" .. serialize(key, depth + 1, ancestors)
            .. "] = " .. serialize(value[key], depth + 1, ancestors) .. ","
    end
    output[#output + 1] = indent .. "}"
    ancestors[value] = nil
    return table.concat(output, "\n")
end

local function makeEntry(key, data)
    local name = tostring(firstValue(data.DisplayName, key) or key)
    local rarity = tostring(firstValue(data.Rarity, "Unknown"))
    local obtain = obtainSource(data)
    local release = releaseVersion(data)
    local income = asNumber(firstValue(data.Generation, data.Income, data.IncomePerSecond, data.MoneyPerSecond))
    local cost = asNumber(firstValue(data.Price, data.Cost))
    local originalKey = tostring(key)

    return {
        key = originalKey,
        name = name,
        lowerName = name:lower(),
        rarity = rarity,
        obtain = obtain,
        release = release,
        income = income,
        cost = cost,
        known = isKnownAnimal(originalKey, name),
        searchText = table.concat({ originalKey, name, rarity, obtain, release or "" }, " "):lower(),
        data = data,
    }
end

local function summaryText(entry)
    local lines = {
        string.format("%s | Income: %s/s | Cost: %s", entry.name,
            compactNumber(entry.income), compactNumber(entry.cost)),
        string.format("Rarity: %s | Obtain: %s", entry.rarity, entry.obtain),
    }
    if entry.release then
        lines[2] = lines[2] .. " | Release: " .. entry.release
    end
    return table.concat(lines, "\n")
end

local function rawText(entry)
    -- Cache the potentially expensive export after the first request.
    if not entry.rawCache then
        entry.rawCache = "-- " .. entry.name .. " (" .. entry.key .. ")\n" .. serialize(entry.data)
    end
    return entry.rawCache
end

local function compareEntries(a, b, mode)
    if mode == "Income" and a.income ~= b.income then
        return a.income > b.income
    elseif mode == "Cost" and a.cost ~= b.cost then
        return a.cost > b.cost
    elseif mode == "Rarity" then
        local aRank = rarityRanks[a.rarity] or 999
        local bRank = rarityRanks[b.rarity] or 999
        if aRank ~= bRank then
            return aRank < bRank
        end
    elseif mode == "Obtain" and a.obtain:lower() ~= b.obtain:lower() then
        return a.obtain:lower() < b.obtain:lower()
    elseif mode == "Original" and a.key:lower() ~= b.key:lower() then
        return a.key:lower() < b.key:lower()
    end

    if a.lowerName == b.lowerName then
        return a.key < b.key
    end
    return a.lowerName < b.lowerName
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function addBorder(parent, color)
    return create("UIStroke", {
        Color = color or palette.border,
        Thickness = 1,
        Transparency = 0.15,
    }, parent)
end

local function makeLabel(parent, text, position, size, options)
    options = options or {}
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Position = position,
        Size = size,
        Text = text,
        Font = options.font or Enum.Font.Gotham,
        TextSize = options.textSize or 12,
        TextColor3 = options.color or palette.text,
        TextXAlignment = options.align or Enum.TextXAlignment.Left,
        TextYAlignment = options.vertical or Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextWrapped = options.wrap or false,
    }, parent)
end

local function makeButton(parent, text, position, size, color, textSize)
    local button = create("TextButton", {
        Position = position,
        Size = size,
        BackgroundColor3 = color or palette.raised,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = textSize or 11,
        TextColor3 = palette.text,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
    addCorner(button, 8)
    return button
end

-- Re-running the script replaces the previous UI instead of stacking copies.
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then
    oldGui:Destroy()
end

local gui = create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 20,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local window = create("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.9, 0.84),
    BackgroundColor3 = palette.background,
    BorderSizePixel = 0,
}, gui)
addCorner(window, 14)
addBorder(window)
create("UISizeConstraint", {
    MinSize = Vector2.new(320, 340),
    MaxSize = Vector2.new(920, 680),
}, window)

local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 70),
    BackgroundColor3 = palette.surface,
    BorderSizePixel = 0,
}, window)
addCorner(header, 14)

create("Frame", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 3),
    BackgroundColor3 = palette.accent,
    BorderSizePixel = 0,
}, header)

makeLabel(header, "ANIMAL ATLAS", UDim2.fromOffset(17, 11), UDim2.new(1, -87, 0, 28), {
    font = Enum.Font.GothamBold,
    textSize = 19,
})
makeLabel(header, "Discover  /  Inspect  /  Export", UDim2.fromOffset(18, 38),
    UDim2.new(1, -90, 0, 20), { color = palette.secondary, textSize = 11 })

local minimizeButton = makeButton(header, "−", UDim2.new(1, -52, 0, 17),
    UDim2.fromOffset(35, 35), palette.raised, 22)

local reopenButton = makeButton(gui, "✦  ANIMAL ATLAS", UDim2.fromOffset(16, 95),
    UDim2.fromOffset(155, 40), palette.surface, 12)
addBorder(reopenButton, palette.accent)
reopenButton.Visible = false

local firstToolbar = create("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(13, 81),
    Size = UDim2.new(1, -26, 0, 38),
}, window)

local searchBox = create("TextBox", {
    Position = UDim2.fromScale(0, 0),
    Size = UDim2.new(0.52, -4, 1, 0),
    BackgroundColor3 = palette.input,
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    Text = "",
    PlaceholderText = "Search animals, rarity, source...",
    PlaceholderColor3 = palette.muted,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = palette.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, firstToolbar)
addCorner(searchBox, 8)
addBorder(searchBox)
create("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 9) }, searchBox)

local sortButton = makeButton(firstToolbar, "SORT: NAME", UDim2.new(0.52, 2, 0, 0),
    UDim2.new(0.30, -4, 1, 0), palette.raised)
local refreshButton = makeButton(firstToolbar, "RELOAD", UDim2.new(0.82, 2, 0, 0),
    UDim2.new(0.18, -2, 1, 0), palette.raised)

local secondToolbar = create("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(13, 127),
    Size = UDim2.new(1, -26, 0, 38),
}, window)

local knownButton = makeButton(secondToolbar, "KNOWN: HIDDEN", UDim2.new(0, 0, 0, 0),
    UDim2.new(0.34, -4, 1, 0), palette.raised)
local exportSummaryButton = makeButton(secondToolbar, "COPY SUMMARY", UDim2.new(0.34, 2, 0, 0),
    UDim2.new(0.33, -4, 1, 0), palette.blue)
local exportRawButton = makeButton(secondToolbar, "COPY RAW", UDim2.new(0.67, 2, 0, 0),
    UDim2.new(0.33, -2, 1, 0), palette.raised)

local countLabel = makeLabel(window, "Loading animal data...", UDim2.fromOffset(15, 173),
    UDim2.new(1, -30, 0, 20), { color = palette.secondary, textSize = 11 })

local list = create("ScrollingFrame", {
    Name = "Entries",
    Position = UDim2.fromOffset(13, 200),
    Size = UDim2.new(1, -26, 1, -240),
    BackgroundColor3 = palette.input,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = palette.accent,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, window)
addCorner(list, 10)
create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, list)
create("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
}, list)

makeLabel(window, "RIGHTSHIFT: SHOW / HIDE    •    Search includes names, rarity and source",
    UDim2.new(0, 16, 1, -33), UDim2.new(1, -32, 0, 20), {
        color = palette.muted,
        textSize = 10,
    })

-- Clipboard fallback: a selectable text window is shown when no clipboard API exists.
local overlay = create("Frame", {
    Name = "ExportFallback",
    Visible = false,
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    ZIndex = 30,
}, gui)
local dialog = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.82, 0.78),
    BackgroundColor3 = palette.surface,
    BorderSizePixel = 0,
    ZIndex = 31,
}, overlay)
addCorner(dialog, 12)
addBorder(dialog)
create("UISizeConstraint", {
    MinSize = Vector2.new(290, 240),
    MaxSize = Vector2.new(820, 560),
}, dialog)
local dialogTitle = makeLabel(dialog, "EXPORT", UDim2.fromOffset(15, 10),
    UDim2.new(1, -105, 0, 24), { font = Enum.Font.GothamBold, textSize = 15 })
dialogTitle.ZIndex = 32
local dialogClose = makeButton(dialog, "CLOSE", UDim2.new(1, -87, 0, 10),
    UDim2.fromOffset(73, 28), palette.raised)
dialogClose.ZIndex = 32
local dialogTip = makeLabel(dialog, "Clipboard unavailable: select the text and copy it manually.",
    UDim2.fromOffset(15, 40), UDim2.new(1, -30, 0, 24), {
        color = palette.secondary,
        textSize = 11,
    })
dialogTip.ZIndex = 32
local exportBox = create("TextBox", {
    Position = UDim2.fromOffset(15, 72),
    Size = UDim2.new(1, -30, 1, -87),
    BackgroundColor3 = palette.input,
    BorderSizePixel = 0,
    MultiLine = true,
    TextEditable = true,
    ClearTextOnFocus = false,
    TextWrapped = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = palette.text,
    Text = "",
    ZIndex = 32,
}, dialog)
addCorner(exportBox, 7)
create("UIPadding", {
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
    PaddingTop = UDim.new(0, 8),
}, exportBox)

dialogClose.MouseButton1Click:Connect(function()
    overlay.Visible = false
end)

local function sendToClipboard(text, title)
    local clipboard = setclipboard or toclipboard or Clipboard
    if typeof(clipboard) == "function" then
        local ok = pcall(clipboard, text)
        if ok then
            return true
        end
    end
    dialogTitle.Text = title or "EXPORT"
    exportBox.Text = text
    overlay.Visible = true
    return false
end

local function flashButton(button, originalText, succeeded)
    button.Text = succeeded and "COPIED!" or "VIEW TEXT"
    task.delay(1, function()
        if button.Parent then
            button.Text = originalText
        end
    end)
end

local entries = {}
local sortIndex = 1
local showKnown = false
local renderVersion = 0
local loadVersion = 0
local loadError = nil
local emptyState = nil

local function currentSelection()
    local query = normalize(searchBox.Text)
    local visible = {}
    local excludedCount = 0
    for _, entry in ipairs(entries) do
        if entry.known then
            excludedCount = excludedCount + 1
        end
        if (showKnown or not entry.known)
            and (query == "" or entry.searchText:find(query, 1, true)) then
            visible[#visible + 1] = entry
        end
    end
    local mode = sortOptions[sortIndex]
    table.sort(visible, function(a, b)
        return compareEntries(a, b, mode)
    end)
    return visible, excludedCount
end

local function makeCard(entry, index)
    local card = create("Frame", {
        LayoutOrder = index,
        Size = UDim2.new(1, -4, 0, 115),
        BackgroundColor3 = palette.surface,
        BorderSizePixel = 0,
    }, list)
    addCorner(card, 9)
    addBorder(card)

    makeLabel(card, entry.name, UDim2.fromOffset(13, 9),
        UDim2.new(1, -145, 0, 24), { font = Enum.Font.GothamBold, textSize = 14 })

    local rarityColor = rarityColors[entry.rarity:lower()] or palette.muted
    local rarityBadge = create("Frame", {
        Position = UDim2.new(1, -126, 0, 11),
        Size = UDim2.fromOffset(114, 22),
        BackgroundColor3 = palette.raised,
        BorderSizePixel = 0,
    }, card)
    addCorner(rarityBadge, 7)
    makeLabel(rarityBadge, entry.rarity:upper(), UDim2.fromOffset(7, 0),
        UDim2.new(1, -14, 1, 0), {
            font = Enum.Font.GothamBold,
            textSize = 10,
            color = rarityColor,
            align = Enum.TextXAlignment.Center,
        })

    makeLabel(card, string.format("INCOME  %s/s       COST  %s",
        compactNumber(entry.income), compactNumber(entry.cost)),
        UDim2.fromOffset(14, 38), UDim2.new(1, -28, 0, 19), {
            color = palette.accent,
            textSize = 12,
            font = Enum.Font.GothamBold,
        })

    local sourceText = "OBTAIN  " .. entry.obtain
    if entry.release then
        sourceText = sourceText .. "     •     RELEASE  " .. entry.release
    end
    makeLabel(card, sourceText, UDim2.fromOffset(14, 60),
        UDim2.new(1, -28, 0, 18), { color = palette.secondary, textSize = 11 })

    makeLabel(card, "KEY  " .. entry.key, UDim2.fromOffset(14, 87),
        UDim2.new(1, -186, 0, 17), { color = palette.muted, textSize = 10 })

    local cardSummary = makeButton(card, "SUMMARY", UDim2.new(1, -171, 0, 82),
        UDim2.fromOffset(76, 26), palette.blue, 10)
    local cardRaw = makeButton(card, "RAW", UDim2.new(1, -89, 0, 82),
        UDim2.fromOffset(76, 26), palette.raised, 10)

    cardSummary.MouseButton1Click:Connect(function()
        local ok = sendToClipboard(summaryText(entry), entry.name .. " — Summary")
        flashButton(cardSummary, "SUMMARY", ok)
    end)
    cardRaw.MouseButton1Click:Connect(function()
        local ok = sendToClipboard(rawText(entry), entry.name .. " — Raw")
        flashButton(cardRaw, "RAW", ok)
    end)
end

local function render()
    renderVersion = renderVersion + 1
    local version = renderVersion

    if emptyState then
        emptyState:Destroy()
        emptyState = nil
    end
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local visible, excludedCount = currentSelection()
    countLabel.Text = loadError or string.format("%d MATCHES   •   %d TOTAL   •   %d KNOWN   •   %s",
        #visible, #entries, excludedCount, historyStatus)
    list.CanvasPosition = Vector2.new(0, 0)

    if #visible == 0 then
        emptyState = makeLabel(list, loadError or
            "No matching animals. Try another search or show known entries.",
            UDim2.fromOffset(15, 12), UDim2.new(1, -30, 0, 45), {
                color = loadError and palette.danger or palette.secondary,
                textSize = 12,
                wrap = true,
            })
        return
    end

    task.spawn(function()
        for index, entry in ipairs(visible) do
            if version ~= renderVersion or not gui.Parent then
                return
            end
            makeCard(entry, index)
            if index % RENDER_BATCH_SIZE == 0 then
                task.wait()
            end
        end
    end)
end

local function refreshList()
    render()
end

local function loadData()
    loadVersion = loadVersion + 1
    local version = loadVersion
    refreshButton.Text = "LOADING"
    countLabel.Text = "Loading ReplicatedStorage.Datas.Animals..."

    local datas = ReplicatedStorage:FindFirstChild("Datas") or ReplicatedStorage:WaitForChild("Datas", 8)
    local module = datas and (datas:FindFirstChild("Animals") or datas:WaitForChild("Animals", 8))
    if version ~= loadVersion or not gui.Parent then
        return
    end

    if not module or not module:IsA("ModuleScript") then
        entries = {}
        loadError = "Animals ModuleScript not found in ReplicatedStorage.Datas."
        refreshButton.Text = "RELOAD"
        refreshList()
        return
    end

    local ok, animalData = pcall(require, module)
    if version ~= loadVersion or not gui.Parent then
        return
    end
    if not ok or typeof(animalData) ~= "table" then
        warn("[Animal Atlas] Could not load animal module:", animalData)
        entries = {}
        loadError = "Failed to load Animals module. See console, then try RELOAD."
        refreshButton.Text = "RELOAD"
        refreshList()
        return
    end

    local updated = {}
    for key, data in pairs(animalData) do
        if typeof(data) == "table" then
            updated[#updated + 1] = makeEntry(key, data)
        end
    end
    -- Persist after classification: entries discovered this run still show now,
    -- while the next execution hides them using the saved history.
    saveHistory(updated)
    entries = updated
    loadError = nil
    refreshButton.Text = "RELOAD"
    refreshList()
end

local function exportSelected(isRaw)
    local visible = currentSelection()
    if #visible == 0 then
        countLabel.Text = "Nothing to export. Change the search or the known filter."
        return false
    end
    local chunks = {}
    for _, entry in ipairs(visible) do
        chunks[#chunks + 1] = isRaw and rawText(entry) or summaryText(entry)
    end
    return sendToClipboard(table.concat(chunks, "\n\n"),
        isRaw and "Raw animal data" or "Animal summaries")
end

sortButton.MouseButton1Click:Connect(function()
    sortIndex = sortIndex % #sortOptions + 1
    sortButton.Text = "SORT: " .. sortOptions[sortIndex]:upper()
    refreshList()
end)

knownButton.MouseButton1Click:Connect(function()
    showKnown = not showKnown
    knownButton.Text = showKnown and "KNOWN: SHOWN" or "KNOWN: HIDDEN"
    refreshList()
end)

exportSummaryButton.MouseButton1Click:Connect(function()
    local ok = exportSelected(false)
    if ok ~= false then
        flashButton(exportSummaryButton, "COPY SUMMARY", true)
    end
end)

exportRawButton.MouseButton1Click:Connect(function()
    local ok = exportSelected(true)
    if ok ~= false then
        flashButton(exportRawButton, "COPY RAW", true)
    end
end)

refreshButton.MouseButton1Click:Connect(function()
    task.spawn(loadData)
end)

local searchVersion = 0
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    searchVersion = searchVersion + 1
    local version = searchVersion
    task.delay(SEARCH_DELAY, function()
        if version == searchVersion and gui.Parent then
            refreshList()
        end
    end)
end)

local function setOpen(open)
    window.Visible = open
    reopenButton.Visible = not open
    if not open then
        overlay.Visible = false
    end
end

minimizeButton.MouseButton1Click:Connect(function()
    setOpen(false)
end)
reopenButton.MouseButton1Click:Connect(function()
    setOpen(true)
end)

-- Drag by the header (mouse or touch). Disconnect global listeners on re-run.
local globalConnections = {}
local dragging = false
local dragStart
local startPosition
local dragInput

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

globalConnections[#globalConnections + 1] = UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local offset = input.Position - dragStart
        window.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + offset.X,
            startPosition.Y.Scale, startPosition.Y.Offset + offset.Y)
    end
end)

globalConnections[#globalConnections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not window.Visible)
    end
end)

gui.Destroying:Connect(function()
    renderVersion = renderVersion + 1
    for _, connection in ipairs(globalConnections) do
        connection:Disconnect()
    end
end)

task.spawn(loadData)
