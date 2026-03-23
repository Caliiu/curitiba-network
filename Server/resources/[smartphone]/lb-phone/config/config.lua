Config = {}
Config.Debug = false -- Defina como true para ativar o modo de depuração

Config.Logs = {}
Config.Logs.Enabled = true
-- Use o código "LBLOGS" para 20% de desconto no plano Logs Pro do https://fivemanage.com/
Config.Logs.Service = "discord" -- fivemanage, discord ou ox_lib. se discord, defina seu webhook em server/apiKeys.lua
Config.Logs.Avatar = false -- tentar obter o avatar do jogador para registro no discord?
Config.Logs.Dataset = "default" -- conjunto de dados do fivemanage
Config.Logs.Actions = {
    Calls = true,
    Messages = true,
    InstaPic = true,
    Birdy = true,
    YellowPages = true,
    Marketplace = true,
    Mail = true,
    Wallet = true,
    DarkChat = true,
    Services = true,
    Crypto = true,
    Trendy = true,
    Uploads = true
}

Config.DatabaseChecker = {}
Config.DatabaseChecker.Enabled = false -- se true, o telefone verificará o banco de dados em busca de problemas e os corrigirá se possível
Config.DatabaseChecker.AutoFix = true

--[[ OPÇÕES DE FRAMEWORK ]] --
Config.Framework = "standalone"
--[[
    Frameworks suportados:
        * auto: detectar framework automaticamente
        * esx: es_extended - https://github.com/esx-framework/esx-legacy
        * qb: qb-core - https://github.com/qbcore-framework/qb-core
        * qbox: qbx_core - https://github.com/Qbox-project/qbx_core
        * ox: ox_core - https://github.com/overextended/ox_core
        * vrp2: vrp 2.0 (APENAS O vRP 2.0 OFICIAL, NÃO VERSÕES CUSTOMIZADAS)
        * standalone: sem framework. note que apps específicos de framework não funcionarão a menos que você implemente as funções
]]
Config.CustomFramework = true -- se definido como true e você usar standalone, poderá usar apps específicos de framework
Config.QBMailEvent = true -- se você quiser que este script escute eventos de email do qb, ative isso.
Config.QBOldJobMethod = false -- usar o método antigo para verificar trabalho no qb-core? isso é mais lento e só é necessário se você usar uma versão desatualizada do qb-core.

Config.Item = {}
-- Se você quiser configurar múltiplos itens e cores de moldura, veja https://docs.lbscripts.com/phone/configuration/#multiple-items--colored-phones
Config.Item.Require = true -- exigir um item de telefone para usar o telefone
Config.Item.Name = "cellphone" -- nome do item de telefone
--Config.Item.Names = {
--     {
--         name = "cellphone",
--         model = `lb_phone_prop`,
--         textureVariation = 0,
--         rotation = vector3(0.0, 0.0, 180.0),
--         offset = vector3(0.0, -0.005, 0.0)
--     }
-- }
--     {
--         name = "phone_green",
--         model = `prop_phone_cs_frank`,
--         frameColor = "#3cff00",
--         textureVariation = 0,
--         rotation = vector3(0.0, 0.0, 0.0),
--         offset = vector3(0.0, -0.005, 0.0)
--     },
--     {
--         name = "phone_orange",
--         model = `prop_phone_cs_frank`,
--         frameColor = "#ffa142",
--         textureVariation = 2,
--         rotation = vector3(0.0, 0.0, 0.0),
--         offset = vector3(0.0, -0.005, 0.0)
--     }
-- }

Config.Item.Unique = false -- cada telefone deve ser único? https://docs.lbscripts.com/phone/configuration/#unique-phones
Config.Item.Inventory = "auto" --[[
    O inventário que você usa, IGNORE SE VOCÊ TEM Config.Item.Unique DESABILITADO.

    Scripts de inventário suportados: (se você não tiver um dos inventários abaixo, terá que deixar Config.Item.Unique desabilitado)
        * auto: detectar inventário automaticamente
        * ox_inventory - https://github.com/overextended/ox_inventory
        * qb-inventory - https://github.com/qbcore-framework/qb-inventory
        * lj-inventory - https://github.com/loljoshie/lj-inventory
        * core_inventory - https://www.c8re.store/package/5121548
        * mf-inventory - https://modit.store/products/mf-inventory?variant=39985142268087
        * qs-inventory - https://buy.quasar-store.com/package/4770732
        * codem-inventory - https://codem.tebex.io/package/5900973
]]

Config.ServerSideSpawn = false -- as entidades devem ser geradas no servidor? (veículos)
Config.PropSpawn = "state" --[[
    - client: em rede, gerado no cliente
    - server: em rede, gerado no servidor
    - state: gerado em cada cliente, sem rede
]]

Config.PhoneModel = `lb_phone_prop` -- o prop do telefone, se você quiser usar um modelo de telefone customizado, pode mudar aqui
Config.PhoneRotation = vector3(0.0, 0.0, 180.0) -- a rotação do telefone quando anexado a um jogador
Config.PhoneOffset = vector3(0.0, -0.005, 0.0) -- o deslocamento do telefone quando anexado a um jogador

Config.DisableOpenNUI = true -- desabilitar a abertura do telefone se outro script tiver foco na NUI?

Config.DynamicIsland = true -- se ativado, o telefone terá uma Dynamic Island inspirada no iPhone 14 Pro.
Config.SetupScreen = true -- se ativado, o telefone terá uma tela de configuração quando o jogador usar o telefone pela primeira vez.
Config.AppDownloadTime = 2000 -- tempo (em ms) que leva para baixar um app da loja de aplicativos

Config.AutoDisableSparkAccounts = true -- desabilitar automaticamente contas spark inativas? Isso pode ser definido como a quantidade de dias que a conta precisa estar inativa para desabilitá-la, ou true para desabilitar após 7 dias.
Config.AutoDeleteNotifications = true -- notificações com mais de X horas serão deletadas. defina como false para desabilitar. se definido como true, deletará notificações com 1 semana.
Config.MaxNotifications = 50 -- a quantidade máxima de notificações que um jogador pode ter. se tiver mais que isso, as notificações mais antigas serão deletadas. defina como false para desabilitar
Config.NotificationsUpdateZIndex = true -- atualizar o z-index ao receber notificações? isso faz as notificações aparecerem acima do seu hud
Config.DisabledNotifications = { -- um array de apps que não devem enviar notificações, note que você deve usar o identificador do app, encontrado em config.json
    -- "DarkChat",
}

-- Estes canais serão automaticamente entrados quando um usuário criar sua conta DarkChat pela primeira vez
Config.AutoJoinDarkChat = {
     "PCC 1533",
}

--[[
    Aqui você pode adicionar apps à whitelist/blacklist para certos trabalhos. Existem dois formatos:

    um array de trabalhos que são permitidos/bloqueados
    ex.: { "police", "ambulance" }

    um par chave-valor de trabalhos que são permitidos/bloqueados, onde a chave é o nome do trabalho e o valor é o nível mínimo necessário para acessar o app
    ex.: { ["police"] = 1, ["ambulance"] = 1 }

    A chave é o identificador do app. Os identificadores padrão dos apps podem ser encontrados em config/config.json. Para apps customizados, pergunte ao criador do app.
--]]

Config.WhitelistApps = {
    ["Weather"] = { "Policia", "ambulance" }
}

Config.BlacklistApps = {
    -- ["Maps"] = { "police" }
}

Config.ChangePassword = {
    ["Trendy"] = true,
    ["InstaPic"] = true,
    ["Birdy"] = true,
    ["DarkChat"] = true,
    ["Mail"] = true,
}

Config.DeleteAccount = {
    ["Trendy"] = false,
    ["InstaPic"] = false,
    ["Birdy"] = false,
    ["DarkChat"] = false,
    ["Mail"] = false,
    ["Spark"] = false,
}

Config.Companies = {}
Config.Companies.Enabled = true -- permitir que jogadores liguem para empresas?
Config.Companies.MessageOffline = true -- se true, jogadores podem enviar mensagens para empresas mesmo se ninguém da empresa estiver online
Config.Companies.DefaultCallsDisabled = true -- receber chamadas de empresas deve ser desabilitado por padrão?
Config.Companies.AllowAnonymous = true -- permitir que jogadores liguem para empresas com "ocultar ID do chamador" ativado?
Config.Companies.SeeEmployees = "everyone" -- quem deve poder ver funcionários? eles verão nome, status online e número de telefone. opções são: "everyone", "employees" ou "none"
Config.Companies.DeleteConversations = true -- permitir que funcionários deletem conversas?
Config.Companies.AllowNoService = true -- permitir que jogadores liguem e enviem mensagens para empresas mesmo sem serviço de telefone (recepção)?
Config.Companies.Services = {
    {
        job = "Pmesp",
        name = "Policia Militar",
        icon = "https://cdn-icons-png.flaticon.com/512/7211/7211100.png",
        canCall = true, -- se true, jogadores podem ligar para a empresa
        canMessage = true, -- se true, jogadores podem enviar mensagens para a empresa
        bossRanks = { "Coronel" }, -- cargos que podem gerenciar a empresa
        location = {
            name = "Policia Militar do Estado de São Paulo.",
            coords = {
                x = 428.9,
                y = -984.5,
            }
        },
        quickReplies = {
            ["APPS.SERVICES.QUICK_REPLIES.REQUEST_LOCATION.TITLE"] = "APPS.SERVICES.QUICK_REPLIES.REQUEST_LOCATION.MESSAGE",
            ["APPS.SERVICES.QUICK_REPLIES.OFFICER_EN_ROUTE.TITLE"] = "APPS.SERVICES.QUICK_REPLIES.OFFICER_EN_ROUTE.MESSAGE",
            -- ["Officer en route"] = "An officer is on the way.",
        },
        -- customIcon = "IoShield", -- if you want to use a custom icon for the company, set it here: https://react-icons.github.io/react-icons/icons?name=io5
        -- onCustomIconClick = function()
        --    print("Clicked")
        -- end
    },
    {
        job = "Bombeiro",
        name = "Bombeiro",
        icon = "https://cdn-icons-png.flaticon.com/128/1032/1032989.png",
        canCall = true, -- se true, jogadores podem ligar para a empresa
        canMessage = true, -- se true, jogadores podem enviar mensagens para a empresa
        bossRanks = { "Coronel" }, -- cargos que podem gerenciar a empresa
        location = {
            name = "Bombeiro Militar do Estado de São Paulo",
            coords = {
                x = 304.2,
                y = -587.0
            }
        }
    },
    {
        job = "Mecanico",
        name = "Mecanico",
        icon = "https://cdn-icons-png.flaticon.com/128/10281/10281554.png",
        canCall = true, -- se true, jogadores podem ligar para a empresa
        canMessage = true, -- se true, jogadores podem enviar mensagens para a empresa
        bossRanks = {"Chefe", "Sub-Chefe"}, -- cargos que podem gerenciar a empresa
        location = {
            name = "Mecanica Litoral",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "Admin",
        name = "Prefeitura",
        icon = "https://cdn-icons-png.flaticon.com/128/433/433449.png",
        canCall = true, -- se true, jogadores podem ligar para a empresa
        canMessage = true, -- se true, jogadores podem enviar mensagens para a empresa
        bossRanks = {"boss", "driver"}, -- cargos que podem gerenciar a empresa
        location = {
            name = "Governo Litoral",
            coords = {
                x =984.2,
                y = -219.0
            }
        }
    },
}

Config.Companies.Contacts = { -- não necessário se você usar o app de serviços, isso adicionará o contato ao app de contatos
    -- ["police"] = {
    --     name = "Police",
    --     photo = "https://cdn-icons-png.flaticon.com/512/7211/7211100.png"
    -- },
}

Config.Companies.Management = {
    Enabled = false, -- se true, funcionários e o chefe podem gerenciar a empresa

    Duty = true, -- se true, funcionários podem entrar/sair de serviço
    -- Ações do chefe
    Deposit = true, -- se true, o chefe pode depositar dinheiro na empresa
    Withdraw = true, -- se true, o chefe pode sacar dinheiro da empresa
    Hire = true, -- se true, o chefe pode contratar funcionários
    Fire = true, -- se true, o chefe pode demitir funcionários
    Promote = true, -- se true, o chefe pode promover funcionários
}

Config.CustomApps = {} -- https://docs.lbscripts.com/phone/custom-apps/

Config.Valet = {}
Config.Valet.Enabled = false -- permitir que jogadores peguem seus veículos pelo telefone
Config.Valet.VehicleTypes = { "car", "vehicle" }
Config.Valet.Price = 100 -- preço para pegar seu veículo
Config.Valet.Model = `S_M_Y_XMech_01`
Config.Valet.Drive = true -- um ped deve trazer o carro, ou ele deve apenas aparecer na frente do jogador?
Config.Valet.DisableDamages = false -- desabilitar danos ao veículo (saúde do motor e carroceria) no esx
Config.Valet.FixTakeOut = false -- reparar o veículo após retirá-lo?

Config.HouseScript = "auto" --[[
    O script de casas que você usa no seu servidor
    Suportados:
        * loaf_housing - https://store.loaf-scripts.com/package/4310850
        * qb-houses
        * qs-housing
        * vms_housing
]]

--[[ OPÇÕES DE VOZ ]] --
Config.Voice = {}
Config.Voice.CallEffects = false -- ativar efeitos de chamada enquanto no modo viva-voz? (NOTA: Isso pode criar problemas de som se você tiver muitos submixes registrados no seu servidor)
Config.Voice.SpatialAudio = true -- ativar áudio 3D para o viva-voz?
Config.Voice.SpatialAudioSubmixes = 1 -- a quantidade de submixes que são criados para áudio espacial
Config.Voice.System = "pma"
--[[
    Sistemas de voz suportados:
        * pma: pma-voice - ALTAMENTE RECOMENDADO
        * mumble: mumble-voip - Não recomendado, atualize para pma-voice
        * salty: saltychat - Não recomendado, mude para pma-voice
        * toko: tokovoip - Não recomendado, mude para pma-voice
]]

Config.Voice.HearNearby = true --[[
    Funciona apenas com pma-voice

    Se true, jogadores serão ouvidos no live do instapic se estiverem próximos
    Se false, apenas a pessoa que está ao vivo será ouvida

    Se true, permitir que jogadores próximos ouçam chamadas telefônicas se o viva-voz estiver ativado
    Se false, apenas as pessoas na chamada poderão ouvir umas às outras
]]

Config.Voice.RecordNearby = true -- Gravações de vídeo devem incluir jogadores próximos?
Config.Voice.WaitUntilNotTalking = false -- Esperar até que o jogador não esteja falando antes de gravar áudio? Isso potencialmente corrige bugs com PTT ficando travado.

--[[ OPÇÕES DO TELEFONE ]] --
Config.Sound = {}
Config.Sound.System = "native" -- native: usar áudio nativo do GTA, nui: reproduzir áudio via nui NOTA: sincronização só funciona ao usar áudio nativo do GTA
Config.Sound.Sync = true -- sincronizar áudio só funciona ao usar áudio nativo
Config.Sound.Volume = {} -- as opções de volume só se aplicam ao áudio nativo
Config.Sound.Volume.Multiplier = 1.0
Config.Sound.Volume.Static = false -- aqui você pode definir um volume estático para sons nativos, em vez de permitir que os usuários mudem o volume
Config.Sound.Volume.Min = 0.0
Config.Sound.Volume.Max = 1.0
Config.Sound.MaxDistance = 30.0 -- a distância máxima que um som pode ser ouvido (só se aplica ao áudio nativo)

Config.Sound.Ringtones = {
    ["default"] = {
        name = "23",
        soundSet = "ringtone"
    },
    ["ringtone 1"] = {
        name = "1",
        soundSet = "ringtone"
    },
    ["ringtone 2"] = {
        name = "7",
        soundSet = "ringtone"
    },
    ["ringtone 3"] = {
        name = "10",
        soundSet = "ringtone"
    },
    ["ringtone 4"] = {
        name = "13",
        soundSet = "ringtone"
    },
    ["ringtone 5"] = {
        name = "15",
        soundSet = "ringtone"
    },
    ["ringtone 6"] = {
        name = "17",
        soundSet = "ringtone"
    },
    ["ringtone 7"] = {
        name = "19",
        soundSet = "ringtone"
    },
    ["ringtone 8"] = {
        name = "21",
        soundSet = "ringtone"
    },
    ["ringtone 9"] = {
        name = "24",
        soundSet = "ringtone"
    },
}

Config.Sound.Notifications = {
    ["default"] = {
        name = "1",
        soundSet = "notification"
    },
    ["notification 1"] = {
        name = "2",
        soundSet = "notification"
    },
    ["notification 2"] = {
        name = "3",
        soundSet = "notification"
    },
    ["notification 3"] = {
        name = "4",
        soundSet = "notification"
    },
    ["notification 4"] = {
        name = "5",
        soundSet = "notification"
    },
    ["notification 5"] = {
        name = "6",
        soundSet = "notification"
    },
    ["notification 6"] = {
        name = "7",
        soundSet = "notification"
    },
    ["notification 7"] = {
        name = "8",
        soundSet = "notification"
    },
}

Config.Sound.AppNotifications = {
    -- ["Messages"] = "default"
}

Config.CellTowers = {}
Config.CellTowers.Enabled = false -- usar as torres de celular definidas no arquivo cellTowers.lua para calcular o serviço? se isso for definido como false, GetZoneScumminess será usado em vez disso
Config.CellTowers.Debug = false -- mostrar as torres de celular no mapa?
Config.CellTowers.MinService = 0 -- você sempre terá pelo menos essa quantidade de barras
Config.CellTowers.Range = {
    [4] = 250.0, -- Você tem que estar dentro de 250 metros de uma torre de celular para ter 4 barras
    [3] = 500.0,
    [2] = 750.0,
    [1] = 1500.0,
}

-- Config.CustomMaps = {
--     {
--         label = "RDR2",
--         url = "https://s.rsg.sc/sc/images/games/RDR2/map/{layer}/{z}/{x}/{y}.jpg",
--         center = { 5000, 5000 },
--         topLeft = { -7168, 4096 },
--         bottomRight = { 5120, -5632 },
--         resolution = { 48841, 38666 },
--         zoom = {
--             default = 2,
--             max = 8,
--             min = 2
--         },
--         styles = {
--             {
--                 name = "game",
--                 background = "#384950"
--             },
--         }
--     },
-- }

Config.Locations = { -- Localizações que aparecerão no app de mapas.
    {
        position = vector2(428.9, -984.5),
        name = "LSPD",
        description = "Los Santos Police Department",
        icon = "https://cdn-icons-png.flaticon.com/512/7211/7211100.png",
    },
    {
        position = vector2(304.2, -587.0),
        name = "Pillbox",
        description = "Pillbox Medical Hospital",
        icon = "https://cdn-icons-png.flaticon.com/128/1032/1032989.png",
    },
}

Config.Locales = { -- Se o seu idioma desejado não estiver aqui, você pode contribuir em https://github.com/lbphone/lb-phone-locales
    {
        locale = "en",
        name = "English"
    },
    {
        locale = "de",
        name = "Deutsch"
    },
    {
        locale = "fr",
        name = "Français"
    },
    {
        locale = "es",
        name = "Español"
    },
    {
        locale = "nl",
        name = "Nederlands"
    },
    {
        locale = "dk",
        name = "Dansk"
    },
    {
        locale = "no",
        name = "Norsk"
    },
    {
        locale = "th",
        name = "ไทย"
    },
    {
        locale = "ar",
        name = "عربي"
    },
    {
        locale = "ru",
        name = "Русский"
    },
    {
        locale = "cs",
        name = "Czech"
    },
    {
        locale = "sv",
        name = "Svenska"
    },
    {
        locale = "pl",
        name = "Polski"
    },
    {
        locale = "hu",
        name = "Magyar"
    },
    {
        locale = "tr",
        name = "Türkçe"
    },
    {
        locale = "pt-br",
        name = "Português (Brasil)"
    },
    {
        locale = "pt-pt",
        name = "Português"
    },
    {
        locale = "it",
        name = "Italiano"
    },
    {
        locale = "ua",
        name = "Українська"
    },
    {
        locale = "ba",
        name = "Bosanski"
    },
    {
        locale = "zh-cn",
        name = "简体中文 (Chinese Simplified)"
    },
    {
        locale = "ro",
        name = "Romana"
    },
    {
        locale = "ja",
        name = "日本語",
    },
    {
        locale = "ko",
        name = "한국어",
    },
}

Config.DefaultLocale = "en"
Config.DateLocale = "en-US" -- https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Intl/DateTimeFormat/DateTimeFormat
Config.DateFormat = "auto" -- auto: usar o formato de data do locale, ou definir um formato customizado (ex. "DDDD, MMMM DD")

Config.FrameColor = "#39334d" -- Esta é a cor da moldura do telefone. Padrão (#39334d) é roxo.
Config.AllowFrameColorChange = true -- Permitir que jogadores mudem a cor da moldura do telefone?

Config.PhoneNumber = {}
Config.PhoneNumber.Format = "({3}) {3}-{4}" -- Não mexa a menos que saiba o que está fazendo. IMPORTANTE: A soma dos números precisa ser igual ao comprimento do número de telefone + comprimento do prefixo
Config.PhoneNumber.Length = 7 -- Este é o comprimento do número de telefone SEM o prefixo.
Config.PhoneNumber.Prefixes = { -- Estes são os primeiros números do número de telefone, geralmente o código de área. Todos precisam ter o mesmo comprimento
    "011",
    "013"
}

Config.Battery = {} -- COM ESTAS CONFIGURAÇÕES, UMA CARGA COMPLETA DURARÁ CERCA DE 2 HORAS.
Config.Battery.Enabled = false -- Ativar bateria no telefone, você precisará usar as exports para carregá-la.
Config.Battery.ChargeInterval = { 5, 10 } -- Quanta bateria
Config.Battery.DischargeInterval = { 50, 60 } -- Quantos segundos para cada porcentagem ser removida da bateria
Config.Battery.DischargeWhenInactiveInterval = { 80, 120 } -- Quantos segundos para cada porcentagem ser removida da bateria quando o telefone está inativo
Config.Battery.DischargeWhenInactive = true -- O telefone deve remover bateria quando o telefone está fechado?

Config.CurrencyFormat = "$%s" -- ($100) Escolha a formatação da moeda. %s será substituído pelo valor.
Config.MaxTransferAmount = 5000000 -- A quantidade máxima de dinheiro que pode ser transferida de uma vez via carteira / mensagens.
Config.TransferOffline = true -- Permitir que jogadores transfiram dinheiro para jogadores offline via app de carteira?

Config.TransferLimits = {}
Config.TransferLimits.Daily = false -- A quantidade máxima de dinheiro que pode ser transferida em um dia. Defina como false para ilimitado.
Config.TransferLimits.Weekly = false -- A quantidade máxima de dinheiro que pode ser transferida em uma semana. Defina como false para ilimitado.

Config.EnableMessagePay = true -- Permitir que jogadores paguem outros jogadores via mensagens?
Config.EnableVoiceMessages = true -- Permitir que jogadores enviem mensagens de voz?
Config.EnableGIFs = true
Config.GIFsFilter = "low" -- https://developers.google.com/tenor/guides/content-filtering#ContentFilter-options

Config.CityName = "São Paulo" -- O nome que está sendo usado no app de clima etc.
Config.RealTime = true -- se true, o tempo usará o tempo da vida real dependendo de onde o usuário mora, se false, o tempo será o tempo do jogo.
Config.CustomTime = false -- NOTA: desabilite Config.RealTime se usar isso. você pode definir isso como uma função que retorna tempo customizado, como uma tabela: { hour = 0-24, minute = 0-60 }

Config.EmailDomain = "lbscripts.com"
Config.AutoCreateEmail = false -- o telefone deve criar automaticamente um email para o jogador quando ele configurar o telefone?
Config.DeleteMail = true -- permitir que jogadores deletem emails no app de email?
Config.ConvertMailToMarkdown = true -- converter emails de html para markdown?

Config.DeleteMessages = true -- permitir que jogadores deletem mensagens no app de mensagens?
Config.GroupMessageMemberLimit = false -- quantidade máxima de membros em uma mensagem de grupo

Config.SyncFlash = true -- lanternas devem ser sincronizadas entre todos os jogadores? Pode ter impacto na performance
Config.EndLiveClose = false -- o live do InstaPic deve terminar quando você fechar o telefone?

Config.AllowExternal = { -- permitir que pessoas façam upload de imagens externas? (nota: isso significa que eles podem fazer upload de nsfw / gore etc)
    Gallery = true, -- permitir importar links externos para a galeria?
    Birdy = true, -- defina como true para ativar imagens externas nesse app específico, defina como false para desabilitar.
    InstaPic = true,
    Spark = true,
    Trendy = true,
    Pages = true,
    MarketPlace = true,
    Mail = true,
    Messages = true,
    Other = true, -- outros apps que não têm uma configuração específica (ex: definir uma foto de perfil para um contato, fundos para o telefone etc)
}

-- Domínios bloqueados para imagens externas. Você não poderá fazer upload desses domínios.
Config.ExternalBlacklistedDomains = {
   -- "imgur.com",
}

-- Domínios permitidos para imagens externas. Se isso não estiver vazio/nil/false, você só poderá fazer upload de imagens desses domínios.
Config.ExternalWhitelistedDomains = {
    "imgur.com",
    "discord.com",
    "discordapp.com",
}

-- Defina como false/vazio para desabilitar
Config.UploadWhitelistedDomains = { -- domínios que têm permissão para fazer upload de imagens para o telefone (prevenir uso de devtools para fazer upload de imagens)
    "fivemanage.com",
    "fmfile.com",
    "cfx.re" -- lb-upload
}

Config.NameFilter = ".+"
-- Config.NameFilter = "^[%w%s']+$" -- Apenas caracteres alfanuméricos, espaços e '

Config.WordBlacklist = {}
Config.WordBlacklist.Enabled = false
Config.WordBlacklist.Apps = { -- apps que devem usar a lista negra de palavras (se Config.WordBlacklist.Enabled for true)
    Birdy = true,
    InstaPic = true,
    Trendy = true,
    Spark = true,
    Messages = true,
    Pages = true,
    MarketPlace = true,
    DarkChat = true,
    Mail = true,
    Other = true,
}
Config.WordBlacklist.Words = {
    -- array de palavras bloqueadas, ex. "palavrão", "outropalavrao"
}

Config.AutoFollow = {}
Config.AutoFollow.Enabled = false

Config.AutoFollow.Birdy = {}
Config.AutoFollow.Birdy.Enabled = true
Config.AutoFollow.Birdy.Accounts = {} -- array de nomes de usuário para seguir automaticamente ao criar uma conta. ex. "usuario", "outrousuario"

Config.AutoFollow.InstaPic = {}
Config.AutoFollow.InstaPic.Enabled = true
Config.AutoFollow.InstaPic.Accounts = {} -- array de nomes de usuário para seguir automaticamente ao criar uma conta. ex. "usuario", "outrousuario"

Config.AutoFollow.Trendy = {}
Config.AutoFollow.Trendy.Enabled = true
Config.AutoFollow.Trendy.Accounts = {} -- array de nomes de usuário para seguir automaticamente ao criar uma conta. ex. "usuario", "outrousuario"

Config.AutoBackup = true -- o telefone deve criar automaticamente um backup quando você pegar um novo telefone?

Config.Post = {} -- Quais apps devem enviar posts para o discord? Você pode definir seus webhooks em server/webhooks.lua
Config.Post.Birdy = true -- Anunciar novos posts no Birdy?
Config.Post.InstaPic = true -- Anunciar novos posts no InstaPic?
Config.Post.Accounts = {
    Birdy = {
        Username = "Birdy",
        Avatar = "https://loaf-scripts.com/fivem/lb-phone/icons/Birdy.png"
    },
    InstaPic = {
        Username = "InstaPic",
        Avatar = "https://loaf-scripts.com/fivem/lb-phone/icons/InstaPic.png"
    }
}

Config.BirdyTrending = {}
Config.BirdyTrending.Enabled = true -- mostrar hashtags em alta?
Config.BirdyTrending.Reset = 7 * 24 -- Com que frequência as hashtags em alta devem ser resetadas no birdy? (em horas)

Config.BirdyNotifications = false -- todos devem receber uma notificação quando alguém postar? (se definido como false, apenas seguidores receberão uma notificação)
Config.InstaPicLiveNotifications = true -- todos devem receber uma notificação quando alguém entrar ao vivo no InstaPic? (se definido como false, apenas seguidores receberão uma notificação) isso também pode ser definido como "all" para notificar jogadores offline também

Config.PromoteBirdy = {}
Config.PromoteBirdy.Enabled = true -- você deve poder promover posts?
Config.PromoteBirdy.Cost = 25000 -- quanto custa promover um post?
Config.PromoteBirdy.Views = 5200 -- quantas visualizações um post promovido recebe?

Config.UsernameFilter = {
    Regex = "[a-zA-Z0-9]+", -- Este regex é usado para limpar nomes de usuário em menções e criação de conta
    LuaPattern = "^[%w]+$", -- Este padrão é usado para garantir que o nome de usuário não contenha caracteres especiais ao criar uma conta
}

Config.TrendyTTS = {
    {"English (US) - Female", "en_us_001"},
    {"English (US) - Male 1", "en_us_006"},
    {"English (US) - Male 2", "en_us_007"},
    {"English (US) - Male 3", "en_us_009"},
    {"English (US) - Male 4", "en_us_010"},

    {"English (UK) - Male 1", "en_uk_001"},
    {"English (UK) - Male 2", "en_uk_003"},

    {"English (AU) - Female", "en_au_001"},
    {"English (AU) - Male", "en_au_002"},

    {"French - Male 1", "fr_001"},
    {"French - Male 2", "fr_002"},

    {"German - Female", "de_001"},
    {"German - Male", "de_002"},

    {"Spanish - Male", "es_002"},

    {"Spanish (MX) - Male", "es_mx_002"},

    {"Portuguese (BR) - Female 2", "br_003"},
    {"Portuguese (BR) - Female 3", "br_004"},
    {"Portuguese (BR) - Male", "br_005"},

    {"Indonesian - Female", "id_001"},

    {"Japanese - Female 1", "jp_001"},
    {"Japanese - Female 2", "jp_003"},
    {"Japanese - Female 3", "jp_005"},
    {"Japanese - Male", "jp_006"},

    {"Korean - Male 1", "kr_002"},
    {"Korean - Male 2", "kr_004"},
    {"Korean - Female", "kr_003"},

    {"Ghostface (Scream)", "en_us_ghostface"},
    {"Chewbacca (Star Wars)", "en_us_chewbacca"},
    {"C3PO (Star Wars)", "en_us_c3po"},
    {"Stitch (Lilo & Stitch)", "en_us_stitch"},
    {"Stormtrooper (Star Wars)", "en_us_stormtrooper"},
    {"Rocket (Guardians of the Galaxy)", "en_us_rocket"},

    {"Singing - Alto", "en_female_f08_salut_damour"},
    {"Singing - Tenor", "en_male_m03_lobby"},
    {"Singing - Sunshine Soon", "en_male_m03_sunshine_soon"},
    {"Singing - Warmy Breeze", "en_female_f08_warmy_breeze"},
    {"Singing - Glorious", "en_female_ht_f08_glorious"},
    {"Singing - It Goes Up", "en_male_sing_funny_it_goes_up"},
    {"Singing - Chipmunk", "en_male_m2_xhxs_m03_silly"},
    {"Singing - Dramatic", "en_female_ht_f08_wonderful_world"}
}

-- Você pode customizar a função em lb-phone/server/custom/functions/webrtc.lua
-- Você pode definir sua chave de api em lb-phone/server/apiKeys.lua
Config.DynamicWebRTC = {}
Config.DynamicWebRTC.Enabled = false -- ativar WebRTC dinâmico? (isso permitirá que você gere novas credenciais WebRTC para cada usuário)
Config.DynamicWebRTC.Service = "cloudflare" -- suportado por padrão: cloudflare
Config.DynamicWebRTC.RemoveStun = false -- remover os servidores stun?

-- Servidores ICE para WebRTC (ig live, vídeo ao vivo). Se você não sabe o que está fazendo, deixe como está.
-- veja https://developer.mozilla.org/en-US/docs/Web/API/RTCPeerConnection/RTCPeerConnection
-- Config.RTCConfig = {
--     iceServers = {
--         { urls = "stun:stun.l.google.com:19302" },
--     }
-- }

Config.Crypto = {}
Config.Crypto.Enabled = true
Config.Crypto.Refund = false --[[
    O método usado para reembolsar usuários com criptomoedas antigas (da vida real).
    Pode ser definido como:
    - "invested" para reembolsar o valor que eles investiram
    - "lastValue" para reembolsar o último valor conhecido de suas criptomoedas,
    - "convert" para converter para "LB Coin" (lbc)
]]
Config.Crypto.UpdateInterval = 5 -- com que frequência (em minutos) os preços das criptomoedas devem ser atualizados?
Config.Crypto.Coins = {
    ["lbc"] = {
        name = "LB Coin",
        icon = "./assets/img/icons/crypto/coins/lbc.webp",
        initialValue = 50.0,
        changes = {
            {
                weight = 500,
                change = { 0.0, 2.0 } -- aumento de 0.0 - 2.0%
            },
            {
                weight = 490,
                change = { -2.0, -0.0 } -- diminuição de 0.0 - 2.0%
            },
            {
                weight = 5,
                change = { 5.0, 15.0 }
            },
            {
                weight = 5,
                change = { -15.0, -5.0 }
            }
        },
        permissions = {
            buy = true,
            sell = true,
            transfer = true
        }
    }
}

Config.Crypto.QBit = true -- suportar QBit? (requer qb-crypto & qb-core)
Config.Crypto.Limits = {}
Config.Crypto.Limits.Buy = 1000000 -- quanto ($) você pode comprar de uma vez
Config.Crypto.Limits.Sell = 1000000 -- quanto ($) você pode vender de uma vez

--[[ Opções do App de Navegador ]] --
Config.Browser = {}

Config.Browser.CX = "32dca7fc9f06341d2" -- O ID CX usado para pesquisar com o Google. Você pode obter seu próprio ID em https://cse.google.com/cse/all

Config.Browser.DefaultBookmarks = {
    {
        title = "LB",
        url = "https://lbscripts.com/",
        icon = "https://lbscripts.com/assets/favicon.ico"
    }
}

Config.Browser.WhitelistedDomains = {
    -- "lbscripts.com",
}

Config.Browser.BlacklistedDomains = {
    -- "example.com",
}

Config.KeyBinds = {
    -- Encontre keybinds aqui: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
    Open = { -- alternar o telefone
        Command = "cellphone",
        Bind = "K",
        Description = "Abrir seu telefone"
    },
    Focus = { -- keybind para alternar o cursor do mouse.
        Command = "togglePhoneFocus",
        Bind = "LMENU",
        Description = "Alternar cursor no seu telefone"
    },
    StopSounds = { -- caso o som bugue, você pode usar este comando para parar todos os sons.
        Command = "stopSounds",
        Bind = false,
        Description = "Parar todos os sons do telefone"
    },

    FlipCamera = {
        Command = "flipCam",
        Bind = "UP",
        Description = "Virar câmera do telefone"
    },
    TakePhoto = {
        Command = "takePhoto",
        Bind = "RETURN",
        Description = "Tirar uma foto / vídeo"
    },
    ToggleFlash = {
        Command = "toggleCameraFlash",
        Bind = "E",
        Description = "Alternar flash"
    },
    LeftMode = {
        Command = "leftMode",
        Bind = "LEFT",
        Description = "Mudar modo"
    },
    RightMode = {
        Command = "rightMode",
        Bind = "RIGHT",
        Description = "Mudar modo"
    },
    RollLeft = {
        Command = "cameraRollLeft",
        Bind = "Z",
        Description = "Girar câmera para a esquerda"
    },
    RollRight = {
        Command = "cameraRollRight",
        Bind = "C",
        Description = "Girar câmera para a direita"
    },
    FreezeCamera = {
        Command = "cameraFreeze",
        Bind = "X",
        Description = "Congelar câmera"
    },

    AnswerCall = {
        Command = "answerCall",
        Bind = "RETURN",
        Description = "Atender chamada recebida"
    },
    DeclineCall = {
        Command = "declineCall",
        Bind = "BACK",
        Description = "Recusar chamada recebida"
    },
    UnlockPhone = {
        Bind = "SPACE",
        Description = "Abrir seu telefone",
    },
}

Config.KeepInput = true -- manter input quando nui está focado (significa que você pode andar etc)
Config.DisableFocusTalking = false -- desabilitar a tecla de foco (padrão ALT) quando falando no jogo? Potencialmente corrige problemas com PTT ficando travado (microfone aberto)

--[[ OPÇÕES DE FOTO / VÍDEO ]] --
Config.Camera = {}
Config.Camera.ShowTip = true -- mostrar uma dica no canto superior esquerdo das teclas de atalho para a câmera?
Config.Camera.Enabled = true -- usar uma câmera customizada que permite andar enquanto tira fotos?
Config.Camera.Roll = true -- permitir girar a câmera para a esquerda e direita?
Config.Camera.AllowRunning = true
Config.Camera.MaxFOV = 70.0 -- maior = mais afastado
Config.Camera.DefaultFOV = 60.0
Config.Camera.MinFOV = 10.0 -- menor = mais aproximado
Config.Camera.MaxLookUp = 80.0
Config.Camera.MaxLookDown = -80.0

Config.Camera.Vehicle = {}
Config.Camera.Vehicle.Zoom = true -- permitir zoom em veículos?
Config.Camera.Vehicle.MaxFOV = 80.0
Config.Camera.Vehicle.DefaultFOV = 60.0
Config.Camera.Vehicle.MinFOV = 10.0
Config.Camera.Vehicle.MaxLookUp = 50.0
Config.Camera.Vehicle.MaxLookDown = -30.0
Config.Camera.Vehicle.MaxLeftRight = 120.0
Config.Camera.Vehicle.MinLeftRight = -120.0

Config.Camera.Selfie = {}
Config.Camera.Selfie.Offset = vector3(0.05, 0.55, 0.6)
Config.Camera.Selfie.Rotation = vector3(10.0, 0.0, -180.0)
Config.Camera.Selfie.MaxFov = 90.0
Config.Camera.Selfie.DefaultFov = 60.0
Config.Camera.Selfie.MinFov = 50.0

Config.Camera.Freeze = {}
Config.Camera.Freeze.Enabled = false -- permitir que jogadores congelem a câmera ao tirar fotos? (isso fará com que eles possam tirar fotos em terceira pessoa)
Config.Camera.Freeze.MaxDistance = 10.0 -- distância máxima que a câmera pode estar do jogador quando congelada
Config.Camera.Freeze.MaxTime = 60 -- tempo máximo que a câmera pode ficar congelada (em segundos)

-- Defina suas chaves de api em lb-phone/server/apiKeys.lua
Config.UploadMethod = {}
-- Você pode editar os métodos de upload em lb-phone/shared/upload.lua
-- Recomendamos Fivemanage, https://fivemanage.com
-- Use o código LBPHONE10 para 10% de desconto no Fivemanage
-- Um tutorial em vídeo de como configurar o Fivemanage pode ser encontrado aqui: https://www.youtube.com/watch?v=y3bCaHS6Moc
-- Se você quiser hospedar uploads você mesmo, pode usar LBUpload: https://github.com/lbphone/lb-upload
Config.UploadMethod.Video = "Fivemanage" -- "Fivemanage" ou "LBUpload" ou "Custom"
Config.UploadMethod.Image = "Fivemanage" -- "Fivemanage" ou "LBUpload" ou "Custom"
Config.UploadMethod.Audio = "Fivemanage" -- "Fivemanage" ou "LBUpload" ou "Custom"

Config.Video = {}
Config.Video.Bitrate = 400 -- bitrate do vídeo (kbps), aumente para melhorar a qualidade, ao custo do tamanho do arquivo
Config.Video.FrameRate = 24 -- framerate do vídeo (fps), 24 fps é uma boa mistura entre qualidade e tamanho de arquivo usado na maioria dos filmes
Config.Video.MaxSize = 25 -- tamanho máximo do vídeo (MB)
Config.Video.MaxDuration = 60 -- duração máxima do vídeo (segundos)

Config.Image = {}
Config.Image.Mime = "image/webp" -- tipo mime da imagem, "image/webp" ou "image/png" ou "image/jpg"
Config.Image.Quality = 0.95
