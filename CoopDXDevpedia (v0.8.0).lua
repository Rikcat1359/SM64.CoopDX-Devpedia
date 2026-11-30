-- name: \\#AE3\\Co\\#F91\\op\\#6AF\\DX \\#B8F\\Dev\\#FC1\\pedia \\#F7B\\(v0.8.0)
-- description: \\#A3E635\\CoopDX Devpedia \\#\\ - Explore and debug SM64CoopDX!\n\n\\#F59E0B\\spect variables\\#\\, \\#60A5FA\\monitor actions\\#\\ and \n\\#0f7\\More\\#\\!\n\n\\#C084FC\\Tools, tutorials\\#\\ and \\#F472B6\\development utilities\\#\\!\n\n\\#FACC15\\Learn, explore and develop!
-- Estado, menus, configuracoes persistentes e funcoes auxiliares.
local Utils = {
    state = {
        menuOpen = false,
        tab = 1,
        selection = 1,
        submenu = nil,
        testVisible = false,
        testMode = "actions",
        language = "en",
        position = 1,
        showVariableNames = false,
        actionMonitorEnabled = false,
        tutorialDetail = false,
        tutorialScroll = 1,
    },
}

local storagePrefix = "coopdx_devpedia_"

-- Pagina inicial: somente as cinco areas principais, sem paginas TEST duplicadas.
local homeOptions = {
    { id = "chat", target_page = 2, label_key = "home_chat", description_key = "home_chat_desc" },
    { id = "hud", target_page = 3, label_key = "home_hud", description_key = "home_hud_desc" },
    { id = "tools", target_page = 4, label_key = "home_tools", description_key = "home_tools_desc" },
    { id = "tutorials", target_page = 5, label_key = "home_tutorials", description_key = "home_tutorials_desc" },
    { id = "settings", target_page = 6, label_key = "home_settings", description_key = "home_settings_desc" },
}

-- CHAT: as variaveis ficam acima do monitor de actions.
local chatOptions = {
    { id = "variables", label_key = "chat_variables", description_key = "chat_variables_desc" },
    { id = "action_monitor", label_key = "chat_action_monitor", description_key = "chat_action_monitor_desc" },
}

local chatVariableOptions = {
    { id = "movement", label_key = "variable_movement", description_key = "variable_movement_desc" },
    { id = "direction", label_key = "variable_direction", description_key = "variable_direction_desc" },
    { id = "position", label_key = "variable_position", description_key = "variable_position_desc" },
    { id = "state", label_key = "variable_state", description_key = "variable_state_desc" },
}

-- HUD: cada painel e controlado aqui, sem repetir os mesmos botoes em Ferramentas.
local hudOptions = {
    { id = "movement", mode = "speeds", label_key = "hud_movement", description_key = "hud_movement_desc" },
    { id = "direction", mode = "directions", label_key = "hud_direction", description_key = "hud_direction_desc" },
    { id = "position", mode = "position", label_key = "hud_position", description_key = "hud_position_desc" },
    { id = "state", mode = "actions", label_key = "hud_state", description_key = "hud_state_desc" },
}

-- Ferramentas agrupadas: cada utilitario aparece em um unico lugar.
local toolOptions = {
    { id = "inspection", label_key = "tools_inspection", description_key = "tools_inspection_desc" },
    { id = "constants", label_key = "tools_constants", description_key = "tools_constants_desc" },
    { id = "utilities", label_key = "tools_utilities", description_key = "tools_utilities_desc" },
}

local toolGroupItems = {
    inspection = {
        { id = "snapshot", label_key = "tool_snapshot", description_key = "tool_snapshot_desc" },
    },
    constants = {
        { id = "action_list", label_key = "tool_action_list", description_key = "tool_action_list_desc" },
    },
    utilities = {
        { id = "diagnostics", label_key = "tool_diagnostics", description_key = "tool_diagnostics_desc" },
    },
}

-- Tutoriais agrupados por assunto, sem repetir um mesmo guia em varias paginas.
local tutorialGroups = {
    { id = "fundamentals", label_key = "tutorial_group_fundamentals", description_key = "tutorial_group_fundamentals_desc" },
    { id = "actions", label_key = "tutorial_group_actions", description_key = "tutorial_group_actions_desc" },
    { id = "animations", label_key = "tutorial_group_animations", description_key = "tutorial_group_animations_desc" },
    { id = "development", label_key = "tutorial_group_development", description_key = "tutorial_group_development_desc" },
}

local tutorialGroupItems = {
    fundamentals = {
        { id = "event_hook", label_key = "tutorial_hook", description_key = "tutorial_hook_desc" },
        { id = "hook_patterns", label_key = "tutorial_hook_patterns", description_key = "tutorial_hook_patterns_desc" },
        { id = "chat_command", label_key = "tutorial_chat_command", description_key = "tutorial_chat_command_desc" },
        { id = "shared_files", label_key = "tutorial_shared_files", description_key = "tutorial_shared_files_desc" },
        { id = "sync_data", label_key = "tutorial_sync_data", description_key = "tutorial_sync_data_desc" },
    },
    actions = {
        { id = "action_hook", label_key = "tutorial_action_hook", description_key = "tutorial_action_hook_desc" },
        { id = "custom_action", label_key = "tutorial_custom_action", description_key = "tutorial_custom_action_desc" },
    },
    animations = {
        { id = "animation", label_key = "tutorial_animation", description_key = "tutorial_animation_desc" },
        { id = "register_animation", label_key = "tutorial_register_animation", description_key = "tutorial_register_animation_desc" },
    },
    development = {
        { id = "simple_hud", label_key = "tutorial_simple_hud", description_key = "tutorial_simple_hud_desc" },
        { id = "object_behavior", label_key = "tutorial_object_behavior", description_key = "tutorial_object_behavior_desc" },
        { id = "debug_organization", label_key = "tutorial_debug_organization", description_key = "tutorial_debug_organization_desc" },
    },
}

function Utils.home_options() return homeOptions end
function Utils.chat_options() return chatOptions end
function Utils.chat_variable_options() return chatVariableOptions end
function Utils.hud_options() return hudOptions end
function Utils.tool_options() return toolOptions end
function Utils.tool_group_items(group) return toolGroupItems[group] or {} end
function Utils.tutorial_groups() return tutorialGroups end
function Utils.tutorial_group_items(group) return tutorialGroupItems[group] or {} end

function Utils.set_action_monitor_enabled(enabled)
    Utils.state.actionMonitorEnabled = enabled == true
    return Utils.state.actionMonitorEnabled
end

local cachedActions = nil
local actionNamesByValue = nil

local function storage_save(key, value)
    if type(mod_storage_save) == "function" then
        pcall(mod_storage_save, storagePrefix .. key, tostring(value))
    end
end

local function storage_load(key, fallback)
    if type(mod_storage_load) ~= "function" then
        return fallback
    end
    local ok, value = pcall(mod_storage_load, storagePrefix .. key)
    if not ok or value == nil or value == "" then
        return fallback
    end
    return value
end

function Utils.load_settings()
    local language = storage_load("language", "en")
    if language ~= "pt" and language ~= "en" then
        language = "en"
    end

    local position = tonumber(storage_load("position", "1")) or 1
    local showVariableNames = storage_load("show_variable_names", "false") == "true"
    position = math.floor(math.max(1, math.min(4, position)))

    Utils.state.language = language
    Utils.state.position = position
    Utils.state.showVariableNames = showVariableNames
end

function Utils.set_language(language)
    if language ~= "pt" and language ~= "en" then
        return false
    end
    Utils.state.language = language
    storage_save("language", language)
    return true
end

function Utils.set_show_variable_names(enabled)
    enabled = enabled == true
    Utils.state.showVariableNames = enabled
    storage_save("show_variable_names", enabled and "true" or "false")
    return enabled
end

function Utils.set_position(position)
    position = math.floor(tonumber(position) or 1)
    position = math.max(1, math.min(4, position))
    Utils.state.position = position
    storage_save("position", position)
    return position
end

function Utils.action_constants(refresh)
    if cachedActions and not refresh then
        return cachedActions
    end

    local found = {}
    local namesByValue = {}
    for name, value in pairs(_G) do
        if type(name) == "string"
            and name:match("^ACT_[A-Z0-9_]+$")
            and not name:match("^ACT_FLAG_")
            and not name:match("^ACT_GROUP_")
            and type(value) == "number"
            and value % 1 == 0 then
            found[#found + 1] = { name = name, value = value }
            if namesByValue[value] == nil or name < namesByValue[value] then
                namesByValue[value] = name
            end
        end
    end

    table.sort(found, function(a, b)
        if a.value == b.value then
            return a.name < b.name
        end
        return a.value < b.value
    end)

    -- Nao memoriza uma lista vazia: as constantes podem ainda nao estar expostas.
    if #found > 0 then
        cachedActions = found
        actionNamesByValue = namesByValue
    end
    return found
end

function Utils.current_action(mario)
    if not mario then
        return nil
    end
    return tonumber(mario.action)
end

function Utils.action_name(value)
    if value == nil then
        return "(unavailable)"
    end
    if not actionNamesByValue then
        Utils.action_constants()
    end
    return (actionNamesByValue and actionNamesByValue[value]) or "(unknown ACT_*)"
end

function Utils.hex(value)
    if value == nil then
        return "(unavailable)"
    end
    return string.format("0x%X", value)
end

local descriptions = {
    ACT_IDLE = { pt = "Mario esta parado.", en = "Mario is standing still." },
    ACT_WALKING = { pt = "Mario esta caminhando.", en = "Mario is walking." },
    ACT_HOLD_WALKING = { pt = "Mario esta caminhando enquanto segura um objeto.", en = "Mario is walking while holding an object." },
    ACT_TURNING_AROUND = { pt = "Mario esta fazendo uma curva.", en = "Mario is turning around." },
    ACT_FINISH_TURNING_AROUND = { pt = "Mario terminou a curva.", en = "Mario finished turning around." },
    ACT_RUNNING = { pt = "Mario esta correndo.", en = "Mario is running." },
    ACT_BRAKING = { pt = "Mario esta freando.", en = "Mario is braking." },
    ACT_DECELERATING = { pt = "Mario esta reduzindo a velocidade.", en = "Mario is slowing down." },
    ACT_CROUCHING = { pt = "Mario esta agachado.", en = "Mario is crouching." },
    ACT_START_CROUCHING = { pt = "Mario esta começando a se agachar.", en = "Mario is starting to crouch." },
    ACT_STOP_CROUCHING = { pt = "Mario esta se levantando.", en = "Mario is stopping crouching." },
    ACT_JUMP = { pt = "Mario esta pulando.", en = "Mario is jumping." },
    ACT_DOUBLE_JUMP = { pt = "Mario esta executando um pulo duplo.", en = "Mario is performing a double jump." },
    ACT_TRIPLE_JUMP = { pt = "Mario esta executando um pulo triplo.", en = "Mario is performing a triple jump." },
    ACT_BACKFLIP = { pt = "Mario esta dando um mortal para tras.", en = "Mario is performing a backflip." },
    ACT_LONG_JUMP = { pt = "Mario esta executando um salto em distancia.", en = "Mario is performing a long jump." },
    ACT_SIDE_FLIP = { pt = "Mario esta executando um salto lateral.", en = "Mario is performing a side flip." },
    ACT_WALL_KICK_AIR = { pt = "Mario esta impulsionando-se contra uma parede.", en = "Mario is performing a wall kick." },
    ACT_FREEFALL = { pt = "Mario esta em queda livre.", en = "Mario is in freefall." },
    ACT_FREEFALL_LAND = { pt = "Mario esta aterrissando apos uma queda livre.", en = "Mario is landing from freefall." },
    ACT_FALLING = { pt = "Mario esta caindo.", en = "Mario is falling." },
    ACT_BUTT_SLIDE = { pt = "Mario esta deslizando sentado.", en = "Mario is butt sliding." },
    ACT_STOMACH_SLIDE = { pt = "Mario esta deslizando de barriga.", en = "Mario is stomach sliding." },
    ACT_WATER_IDLE = { pt = "Mario esta parado na agua.", en = "Mario is idle in water." },
    ACT_SWIMMING = { pt = "Mario esta nadando.", en = "Mario is swimming." },
    ACT_BREASTSTROKE = { pt = "Mario esta nadando com braçadas.", en = "Mario is swimming with a breaststroke." },
    ACT_PUNCHING = { pt = "Mario esta socando.", en = "Mario is punching." },
    ACT_MOVE_PUNCHING = { pt = "Mario esta se movendo enquanto soca.", en = "Mario is moving while punching." },
    ACT_PICKING_UP = { pt = "Mario esta pegando um objeto.", en = "Mario is picking up an object." },
    ACT_DIVE = { pt = "Mario esta mergulhando para frente.", en = "Mario is diving forward." },
    ACT_THROWING = { pt = "Mario esta arremessando um objeto.", en = "Mario is throwing an object." },
    ACT_STAR_DANCE = { pt = "Mario esta comemorando a estrela.", en = "Mario is celebrating a Power Star." },
    ACT_STAR_DANCE_EXIT = { pt = "Mario esta saindo da animacao da estrela.", en = "Mario is exiting the Star Dance." },
    ACT_DEATH = { pt = "Mario esta na animacao de morte.", en = "Mario is in a death action." },
    ACT_STANDING_DEATH = { pt = "Mario esta morrendo em pe.", en = "Mario is dying while standing." },
    ACT_QUICKSAND_DEATH = { pt = "Mario esta afundando na areia movediça.", en = "Mario is sinking in quicksand." },
    ACT_ELECTROCUTION = { pt = "Mario esta sendo eletrocutado.", en = "Mario is being electrocuted." },
    ACT_SLEEPING = { pt = "Mario esta dormindo.", en = "Mario is sleeping." },
}

function Utils.action_description(name, language)
    local entry = descriptions[name]
    language = language or Utils.state.language or "en"
    if entry then
        return entry[language] or entry.en
    end
    if language == "pt" then
        return "Estado de acao de Mario; o comportamento especifico depende da action e da versao do jogo."
    end
    return "Mario action state; specific behavior depends on the action and game version."
end

-- Conteudo dos tutoriais: exemplos curtos, com filtro para o Mario local.
local tutorials = {
    pt = {
        event_hook = {
            title = "HOOKS DE EVENTO",
            lines = {
                { text = "Hooks conectam funcoes a acontecimentos do jogo; nem todos tratam do Mario." },
                { text = "hook_event registra callbacks para eventos; registre uma vez, fora de outros callbacks." },
                { text = "A API tambem oferece hook_chat_command, hook_behavior, hook_on_sync_table_change e controles hook_mod_menu_*." },
                { text = "HOOK_UPDATE: logica geral do mod, uma vez por frame, sem receber MarioState." },
                { text = "HOOK_MARIO_UPDATE: recebe um MarioState por jogador, no fim da atualizacao." },
                { text = "HOOK_BEFORE_MARIO_UPDATE: recebe MarioState antes da atualizacao do jogador." },
                { text = "HOOK_ON_SET_MARIO_ACTION: dispara somente quando a action muda." },
                { text = "HOOK_ON_HUD_RENDER: desenha elementos sobre o HUD; use apenas para renderizar." },
                { text = "HOOK_ON_LEVEL_INIT: informa quando uma fase/area e inicializada." },
                { text = "HOOK_ON_PLAYER_CONNECTED e DISCONNECTED: eventos de entrada e saida de jogadores." },
                { text = "HOOK_ON_INTERACT: observa interacoes; HOOK_ALLOW_INTERACT pode permitir ou bloquear." },
                { text = "Para exemplos completos de callbacks diferentes, abra VARIACOES DE HOOKS." },
                { text = "DICA", kind = "section" },
                { text = "Callbacks por jogador recebem MarioState; confira m.playerIndex quando precisar do jogador local." },
                { text = "Evite print/chat em hooks executados por frame: isso gera muitas mensagens." },
            },
        },
        action_hook = {
            title = "OBSERVAR E CRIAR ACTIONS",
            lines = {
                { text = "HOOK_ON_SET_MARIO_ACTION observa a troca de action." },
                { text = "hook_mario_action registra o comportamento de uma action." },
                { text = "O callback every_frame e chamado a cada frame da action." },
                { text = "Exemplo de registro de uma action customizada:" },
                { text = "CODIGO", kind = "section" },
                { text = "local function act_example(m)", kind = "code" },
                { text = "    m.actionTimer = m.actionTimer + 1", kind = "code" },
                { text = "    if m.actionTimer > 20 then", kind = "code" },
                { text = "        return set_mario_action(m, ACT_FREEFALL, 0)", kind = "code" },
                { text = "    end", kind = "code" },
                { text = "    return 0", kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_mario_action(ACT_MY_ACTION, { every_frame = act_example })", kind = "code" },
                { text = "ACT_MY_ACTION precisa ser declarada e registrada com flags corretas." },
            },
        },
        animation = {
            title = "ALTERAR ANIMACOES",
            lines = {
                { text = "O objeto grafico do Mario guarda o estado da animacao atual." },
                { text = "smlua_anim_util_set_animation troca para uma animacao carregada." },
                { text = "Exemplo: trocar a animacao de corrida pela de caminhada." },
                { text = "CODIGO", kind = "section" },
                { text = "local function mario_update(m)", kind = "code" },
                { text = "    if m.playerIndex ~= 0 then return end", kind = "code" },
                { text = "    local gfx = m.marioObj.header.gfx", kind = "code" },
                { text = "    if gfx.animInfo.animID == MARIO_ANIM_RUNNING then", kind = "code" },
                { text = '        smlua_anim_util_set_animation(m.marioObj, "mario_anim_walking")', kind = "code" },
                { text = "    end", kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_MARIO_UPDATE, mario_update)", kind = "code" },
                { text = "Para animacoes realmente novas, carregue os dados/arquivos da animacao no mod." },
                { text = "O nome passado a funcao deve corresponder a uma animacao registrada." },
            },
        },
        custom_action = {
            title = "ACTION PERSONALIZADA",
            lines = {
                { text = "Uma action combina um identificador livre, flags e callbacks." },
                { text = "0x0BF e apenas um exemplo: verifique conflitos na sua build/modpack." },
                { text = "O callback every_frame controla a action; gravity personaliza a gravidade." },
                { text = "CODIGO - MODELO A ADAPTAR", kind = "section" },
                { text = "ACT_MY_ACTION = (0x0BF | ACT_FLAG_AIR | ACT_FLAG_MOVING)", kind = "code" },
                { text = "local function act_my_action(m)", kind = "code" },
                { text = "    set_mario_animation(m, MARIO_ANIM_FORWARD_SPINNING)", kind = "code" },
                { text = "    mario_set_forward_vel(m, 18)", kind = "code" },
                { text = "    if perform_air_step(m, 0) == AIR_STEP_LANDED then", kind = "code" },
                { text = "        return set_mario_action(m, ACT_FREEFALL_LAND, 0)", kind = "code" },
                { text = "    end", kind = "code" },
                { text = "    return 0", kind = "code" },
                { text = "end", kind = "code" },
                { text = "local function act_my_action_gravity(m)", kind = "code" },
                { text = "    m.vel.y = math.max(m.vel.y - 2.0, -15.0)", kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_mario_action(ACT_MY_ACTION, { every_frame = act_my_action, gravity = act_my_action_gravity })", kind = "code" },
                { text = "Inicie com set_mario_action(m, ACT_MY_ACTION, 0) em um hook apropriado." },
                { text = "Adapte velocidades, animacao, colisao, gravidade e saidas para chao/agua." },
            },
        },
        register_animation = {
            title = "REGISTRAR UMA ANIMACAO NOVA",
            lines = {
                { text = "Trocar animacao usa um nome ja registrado; criar outra exige dados de keyframes." },
                { text = "O SM64CoopDX registra dados por tabelas de valores e indices exportadas." },
                { text = "MODELO - NAO EXECUTE SEM PREENCHER AS TABELAS", kind = "section" },
                { text = "local animationValues = {", kind = "code" },
                { text = "    -- inserir os valores exportados da animacao", kind = "code" },
                { text = "}", kind = "code" },
                { text = "local animationIndex = {", kind = "code" },
                { text = "    -- inserir os indices exportados da animacao", kind = "code" },
                { text = "}", kind = "code" },
                { text = "smlua_anim_util_register_animation(", kind = "code" },
                { text = '    "dev_custom_anim", 0, 189, 0, 0, 0x5A,', kind = "code" },
                { text = "    animationValues, animationIndex", kind = "code" },
                { text = ")", kind = "code" },
                { text = "Os arrays vazios/acima sao placeholders: substitua pelos dados reais exportados." },
                { text = 'Depois do registro, use smlua_anim_util_set_animation(m.marioObj, "dev_custom_anim").' },
                { text = "Flags, divisor, frames e indices precisam corresponder ao arquivo da animacao." },
            },
        },
        chat_command = {
            title = "CRIAR COMANDO DE CHAT",
            lines = {
                { text = "hook_chat_command cria um comando iniciado por barra: /devpedia." },
                { text = "A funcao recebe o texto digitado e deve retornar true se aceitou." },
                { text = "CODIGO", kind = "section" },
                { text = "local function on_devpedia_command(message)", kind = "code" },
                { text = '    djui_chat_message_create("Mensagem: " .. message)', kind = "code" },
                { text = "    return true", kind = "code" },
                { text = "end", kind = "code" },
                { text = 'hook_chat_command("devpedia", "Mostra uma mensagem", on_devpedia_command)', kind = "code" },
                { text = "No chat, digite /devpedia ola para testar." },
                { text = "Retorne false quando o argumento nao for reconhecido." },
            },
        },
        hook_patterns = {
            title = "VARIACOES DE HOOKS",
            lines = {
                { text = "Os callbacks abaixo cobrem sistemas diferentes do jogo, nao apenas movimento do Mario." },
                { text = "ATUALIZACAO GLOBAL - HOOK_UPDATE", kind = "section" },
                { text = "local function on_mod_update()", kind = "code" },
                { text = '    -- atualize timers e estados gerais do mod aqui', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_UPDATE, on_mod_update)", kind = "code" },
                { text = "CARREGAMENTO DE FASE - HOOK_ON_LEVEL_INIT", kind = "section" },
                { text = "local function on_level_init(levelType, levelNum, areaIdx, nodeId, arg)", kind = "code" },
                { text = '    print("Fase/area:", levelNum, areaIdx)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_LEVEL_INIT, on_level_init)", kind = "code" },
                { text = "ENTRADA DE JOGADOR - HOOK_ON_PLAYER_CONNECTED", kind = "section" },
                { text = "local function on_player_connected(m)", kind = "code" },
                { text = '    djui_chat_message_create("Jogador conectado: " .. tostring(m.playerIndex))', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_PLAYER_CONNECTED, on_player_connected)", kind = "code" },
                { text = "INTERACAO - HOOK_ON_INTERACT", kind = "section" },
                { text = "local function on_interact(m, obj, interactType, interactValue)", kind = "code" },
                { text = "    if m.playerIndex ~= 0 then return end", kind = "code" },
                { text = '    print("Interacao local:", interactType, interactValue)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_INTERACT, on_interact)", kind = "code" },
                { text = "A assinatura do callback muda conforme o evento. Consulte a referencia antes de usar os parametros." },
            },
        },
        shared_files = {
            title = "COMPARTILHAR DADOS ENTRE ARQUIVOS",
            lines = {
                { text = "Coloque os scripts Lua na raiz da pasta do mesmo mod; mantenha main.lua como ponto de entrada." },
                { text = "O carregamento automatico percorre os arquivos Lua da raiz; nao conte com subpastas sendo carregadas sozinhas." },
                { text = "Os scripts do mesmo mod compartilham um ambiente de globais proprio; use uma tabela com nome exclusivo." },
                { text = "ARQUIVO dados.lua", kind = "section" },
                { text = "DevpediaExample = DevpediaExample or {}", kind = "code" },
                { text = "DevpediaExample.coins = DevpediaExample.coins or 0", kind = "code" },
                { text = "function DevpediaExample.addCoin()", kind = "code" },
                { text = "    DevpediaExample.coins = DevpediaExample.coins + 1", kind = "code" },
                { text = "end", kind = "code" },
                { text = "ARQUIVO hud.lua", kind = "section" },
                { text = "DevpediaExample = DevpediaExample or {}", kind = "code" },
                { text = "local function on_hud_render()", kind = "code" },
                { text = '    djui_hud_print_text("Coins: " .. tostring(DevpediaExample.coins), 16, 16, 1)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_HUD_RENDER, on_hud_render)", kind = "code" },
                { text = "Nao use local na tabela que precisa ser acessada por outro arquivo; local fica restrito ao escopo." },
                { text = "Use DevpediaExample = DevpediaExample or {} para nao apagar a tabela se outro script ja a criou." },
                { text = "Mantenha os arquivos dentro da mesma pasta de mod; nao confunda dados locais com dados sincronizados pela rede." },
            },
        },
        sync_data = {
            title = "VARIAVEIS SINCRONIZADAS",
            lines = {
                { text = "gGlobalSyncTable compartilha campos globais entre os clientes conectados." },
                { text = "gPlayerSyncTable[index] guarda campos sincronizados por jogador." },
                { text = "Nao guarde pontuacao individual em gGlobalSyncTable; use gPlayerSyncTable." },
                { text = "INICIALIZAR OS CAMPOS", kind = "section" },
                { text = "gGlobalSyncTable.roundNumber = gGlobalSyncTable.roundNumber or 1", kind = "code" },
                { text = "gPlayerSyncTable[0].myScore = gPlayerSyncTable[0].myScore or 0", kind = "code" },
                { text = "OBSERVAR MUDANCAS", kind = "section" },
                { text = "local function on_round_changed(tag, oldValue, newValue)", kind = "code" },
                { text = '    print("Rodada:", oldValue, "->", newValue)', kind = "code" },
                { text = "end", kind = "code" },
                { text = 'hook_on_sync_table_change(gGlobalSyncTable, "roundNumber", "tutorial", on_round_changed)', kind = "code" },
                { text = "gGlobalSyncTable.roundNumber = gGlobalSyncTable.roundNumber + 1", kind = "code" },
                { text = "O indice 0 de gPlayerSyncTable representa o jogador local em cada cliente." },
                { text = "Use a tabela global para estado da partida e a tabela por jogador para dados individuais." },
            },
        },
        simple_hud = {
            title = "CRIAR UM HUD SIMPLES",
            lines = {
                { text = "O HUD e desenhado em HOOK_ON_HUD_RENDER; esse callback nao recebe MarioState." },
                { text = "Leia gMarioStates[0] para consultar o Mario local durante a renderizacao." },
                { text = "O exemplo mostra a velocidade para demonstrar texto dinamico." },
                { text = "CODIGO", kind = "section" },
                { text = "local function on_hud_render()", kind = "code" },
                { text = "    local mario = gMarioStates[0]", kind = "code" },
                { text = "    if mario == nil then return end", kind = "code" },
                { text = "    djui_hud_set_resolution(RESOLUTION_N64)", kind = "code" },
                { text = "    djui_hud_set_font(FONT_NORMAL)", kind = "code" },
                { text = "    djui_hud_reset_color()", kind = "code" },
                { text = '    djui_hud_print_text("Vel: " .. tostring(math.floor(mario.forwardVel)), 16, 16, 1)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_HUD_RENDER, on_hud_render)", kind = "code" },
                { text = "Use djui_hud_set_color(r, g, b, a) antes do texto para mudar a cor e djui_hud_reset_color() depois." },
                { text = "RESOLUTION_N64 usa coordenadas do espaco N64; RESOLUTION_DJUI usa a resolucao nativa da interface." },
            },
        },
        object_behavior = {
            title = "CRIAR COMPORTAMENTO DE OBJETO",
            lines = {
                { text = "hook_behavior registra um comportamento para objetos; nao e um hook exclusivo do Mario." },
                { text = "A funcao init roda quando o objeto nasce; loop roda a cada frame daquele objeto." },
                { text = "MODELO DE COMPORTAMENTO NOVO", kind = "section" },
                { text = "local function bhv_example_init(obj)", kind = "code" },
                { text = "    obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE", kind = "code" },
                { text = "    network_init_object(obj, true, nil)", kind = "code" },
                { text = "end", kind = "code" },
                { text = "local function bhv_example_loop(obj)", kind = "code" },
                { text = "    obj.oPosY = obj.oPosY + 1", kind = "code" },
                { text = "end", kind = "code" },
                { text = 'local id_bhvExample = hook_behavior(nil, OBJ_LIST_DEFAULT, true, bhv_example_init, bhv_example_loop, "bhvExample")', kind = "code" },
                { text = "O ID retornado identifica o comportamento registrado; este exemplo nao cria o objeto na fase." },
                { text = "Adicione a chamada de spawn adequada e defina modelo, colisao e sincronizacao conforme o objeto." },
            },
        },
        debug_organization = {
            title = "DEBUG E ORGANIZACAO DO MOD",
            lines = {
                { text = "Execute o jogo com --console para consultar erros Lua e mensagens de print()." },
                { text = "Use logs pontuais: HOOK_UPDATE roda uma vez por frame e pode lotar o console." },
                { text = "Mantenha main.lua como ponto de entrada e separe HUD, dados e sistemas em arquivos claros." },
                { text = "Registre hooks uma vez durante a inicializacao, nunca dentro de outro hook por frame." },
                { text = "CODIGO - MENSAGEM QUANDO OS MODS TERMINAREM DE CARREGAR", kind = "section" },
                { text = 'local function on_mods_loaded()', kind = "code" },
                { text = '    print("Devpedia: mod carregado")', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_MODS_LOADED, on_mods_loaded)", kind = "code" },
                { text = "Para observar uma fase, use HOOK_ON_LEVEL_INIT; para observar Mario, escolha um hook de Mario." },
            },
        },
    },
    en = {
        event_hook = {
            title = "EVENT HOOKS",
            lines = {
                { text = "Hooks connect functions to game events; not all of them are about Mario." },
                { text = "hook_event registers callbacks for events; register once, outside other callbacks." },
                { text = "The API also provides hook_chat_command, hook_behavior, hook_on_sync_table_change, and hook_mod_menu_* controls." },
                { text = "HOOK_UPDATE: general mod logic, once per frame, with no MarioState argument." },
                { text = "HOOK_MARIO_UPDATE: receives one MarioState per player, after that player's update." },
                { text = "HOOK_BEFORE_MARIO_UPDATE: receives MarioState before the player's update." },
                { text = "HOOK_ON_SET_MARIO_ACTION: runs only when the current action changes." },
                { text = "HOOK_ON_HUD_RENDER: draws HUD elements; use it for rendering only." },
                { text = "HOOK_ON_LEVEL_INIT: reports when a level/area is initialized." },
                { text = "HOOK_ON_PLAYER_CONNECTED and DISCONNECTED: player join/leave events." },
                { text = "HOOK_ON_INTERACT observes interactions; HOOK_ALLOW_INTERACT can allow or block them." },
                { text = "For complete callbacks using different events, open HOOK VARIATIONS." },
                { text = "TIP", kind = "section" },
                { text = "Per-player callbacks receive MarioState; check m.playerIndex when you need the local player." },
                { text = "Avoid print/chat inside per-frame hooks: they can generate too many messages." },
            },
        },
        action_hook = {
            title = "OBSERVE AND CREATE ACTIONS",
            lines = {
                { text = "HOOK_ON_SET_MARIO_ACTION observes action changes." },
                { text = "hook_mario_action registers the behavior for an action." },
                { text = "The every_frame callback runs once per frame of that action." },
                { text = "Example registration for a custom action:" },
                { text = "CODE", kind = "section" },
                { text = "local function act_example(m)", kind = "code" },
                { text = "    m.actionTimer = m.actionTimer + 1", kind = "code" },
                { text = "    if m.actionTimer > 20 then", kind = "code" },
                { text = "        return set_mario_action(m, ACT_FREEFALL, 0)", kind = "code" },
                { text = "    end", kind = "code" },
                { text = "    return 0", kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_mario_action(ACT_MY_ACTION, { every_frame = act_example })", kind = "code" },
                { text = "Declare ACT_MY_ACTION and register it with the correct flags." },
            },
        },
        animation = {
            title = "CHANGE ANIMATIONS",
            lines = {
                { text = "Mario's graphic object stores the current animation state." },
                { text = "smlua_anim_util_set_animation switches to a loaded animation." },
                { text = "Example: replace the running animation with walking." },
                { text = "CODE", kind = "section" },
                { text = "local function mario_update(m)", kind = "code" },
                { text = "    if m.playerIndex ~= 0 then return end", kind = "code" },
                { text = "    local gfx = m.marioObj.header.gfx", kind = "code" },
                { text = "    if gfx.animInfo.animID == MARIO_ANIM_RUNNING then", kind = "code" },
                { text = '        smlua_anim_util_set_animation(m.marioObj, "mario_anim_walking")', kind = "code" },
                { text = "    end", kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_MARIO_UPDATE, mario_update)", kind = "code" },
                { text = "For brand-new animations, load the animation data/assets in your mod." },
                { text = "The function name must match an animation that has been registered." },
            },
        },
        custom_action = {
            title = "CUSTOM ACTION",
            lines = {
                { text = "An action combines an unused ID, flags, and callbacks." },
                { text = "0x0BF is only an example: check your build and modpack for conflicts." },
                { text = "The every_frame callback controls the action; gravity customizes gravity." },
                { text = "CODE - STARTER TEMPLATE", kind = "section" },
                { text = "ACT_MY_ACTION = (0x0BF | ACT_FLAG_AIR | ACT_FLAG_MOVING)", kind = "code" },
                { text = "local function act_my_action(m)", kind = "code" },
                { text = "    set_mario_animation(m, MARIO_ANIM_FORWARD_SPINNING)", kind = "code" },
                { text = "    mario_set_forward_vel(m, 18)", kind = "code" },
                { text = "    if perform_air_step(m, 0) == AIR_STEP_LANDED then", kind = "code" },
                { text = "        return set_mario_action(m, ACT_FREEFALL_LAND, 0)", kind = "code" },
                { text = "    end", kind = "code" },
                { text = "    return 0", kind = "code" },
                { text = "end", kind = "code" },
                { text = "local function act_my_action_gravity(m)", kind = "code" },
                { text = "    m.vel.y = math.max(m.vel.y - 2.0, -15.0)", kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_mario_action(ACT_MY_ACTION, { every_frame = act_my_action, gravity = act_my_action_gravity })", kind = "code" },
                { text = "Start it with set_mario_action(m, ACT_MY_ACTION, 0) from a suitable hook." },
                { text = "Tune speed, animation, collision, gravity, and exits for ground/water." },
            },
        },
        register_animation = {
            title = "REGISTER A NEW ANIMATION",
            lines = {
                { text = "Switching animations uses a registered name; creating one needs keyframe data." },
                { text = "SM64CoopDX registers animation data through exported value and index tables." },
                { text = "TEMPLATE - DO NOT RUN UNTIL THE TABLES ARE FILLED", kind = "section" },
                { text = "local animationValues = {", kind = "code" },
                { text = "    -- insert exported animation values", kind = "code" },
                { text = "}", kind = "code" },
                { text = "local animationIndex = {", kind = "code" },
                { text = "    -- insert exported animation indices", kind = "code" },
                { text = "}", kind = "code" },
                { text = "smlua_anim_util_register_animation(", kind = "code" },
                { text = '    "dev_custom_anim", 0, 189, 0, 0, 0x5A,', kind = "code" },
                { text = "    animationValues, animationIndex", kind = "code" },
                { text = ")", kind = "code" },
                { text = "The empty/placeholder arrays must be replaced with real exported data." },
                { text = 'After registration, call smlua_anim_util_set_animation(m.marioObj, "dev_custom_anim").' },
                { text = "Flags, divisor, frames, and indices must match the animation asset." },
            },
        },
        chat_command = {
            title = "CREATE A CHAT COMMAND",
            lines = {
                { text = "hook_chat_command creates a slash command: /devpedia." },
                { text = "The callback receives the typed message and returns true if handled." },
                { text = "CODE", kind = "section" },
                { text = "local function on_devpedia_command(message)", kind = "code" },
                { text = '    djui_chat_message_create("Message: " .. message)', kind = "code" },
                { text = "    return true", kind = "code" },
                { text = "end", kind = "code" },
                { text = 'hook_chat_command("devpedia", "Post a message", on_devpedia_command)', kind = "code" },
                { text = "In chat, type /devpedia hello to test it." },
                { text = "Return false when the arguments are not recognized." },
            },
        },
        hook_patterns = {
            title = "HOOK VARIATIONS",
            lines = {
                { text = "These callbacks cover different game systems, not only Mario movement." },
                { text = "GLOBAL UPDATE - HOOK_UPDATE", kind = "section" },
                { text = "local function on_mod_update()", kind = "code" },
                { text = '    -- update general mod timers and state here', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_UPDATE, on_mod_update)", kind = "code" },
                { text = "LEVEL LOAD - HOOK_ON_LEVEL_INIT", kind = "section" },
                { text = "local function on_level_init(levelType, levelNum, areaIdx, nodeId, arg)", kind = "code" },
                { text = '    print("Level/area:", levelNum, areaIdx)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_LEVEL_INIT, on_level_init)", kind = "code" },
                { text = "PLAYER JOIN - HOOK_ON_PLAYER_CONNECTED", kind = "section" },
                { text = "local function on_player_connected(m)", kind = "code" },
                { text = '    djui_chat_message_create("Player connected: " .. tostring(m.playerIndex))', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_PLAYER_CONNECTED, on_player_connected)", kind = "code" },
                { text = "INTERACTION - HOOK_ON_INTERACT", kind = "section" },
                { text = "local function on_interact(m, obj, interactType, interactValue)", kind = "code" },
                { text = "    if m.playerIndex ~= 0 then return end", kind = "code" },
                { text = '    print("Local interaction:", interactType, interactValue)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_INTERACT, on_interact)", kind = "code" },
                { text = "The callback signature changes with the event. Check the reference before using its parameters." },
            },
        },
        shared_files = {
            title = "SHARING DATA BETWEEN FILES",
            lines = {
                { text = "Place Lua scripts in the root of the same mod folder; keep main.lua as the entry point." },
                { text = "Automatic loading scans Lua files in the root; do not assume subfolders are loaded on their own." },
                { text = "Scripts in one mod share that mod's own global environment; use a uniquely named table." },
                { text = "FILE data.lua", kind = "section" },
                { text = "DevpediaExample = DevpediaExample or {}", kind = "code" },
                { text = "DevpediaExample.coins = DevpediaExample.coins or 0", kind = "code" },
                { text = "function DevpediaExample.addCoin()", kind = "code" },
                { text = "    DevpediaExample.coins = DevpediaExample.coins + 1", kind = "code" },
                { text = "end", kind = "code" },
                { text = "FILE hud.lua", kind = "section" },
                { text = "DevpediaExample = DevpediaExample or {}", kind = "code" },
                { text = "local function on_hud_render()", kind = "code" },
                { text = '    djui_hud_print_text("Coins: " .. tostring(DevpediaExample.coins), 16, 16, 1)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_HUD_RENDER, on_hud_render)", kind = "code" },
                { text = "Do not use local for a table that another file must access; local is limited to its scope." },
                { text = "Use DevpediaExample = DevpediaExample or {} so another script does not erase an existing table." },
                { text = "Keep the files inside the same mod folder; local script data is different from network-synchronized data." },
            },
        },
        sync_data = {
            title = "SYNCHRONIZED VARIABLES",
            lines = {
                { text = "gGlobalSyncTable shares global fields among connected clients." },
                { text = "gPlayerSyncTable[index] stores synchronized fields for each player." },
                { text = "Do not store individual scores in gGlobalSyncTable; use gPlayerSyncTable." },
                { text = "INITIALIZE THE FIELDS", kind = "section" },
                { text = "gGlobalSyncTable.roundNumber = gGlobalSyncTable.roundNumber or 1", kind = "code" },
                { text = "gPlayerSyncTable[0].myScore = gPlayerSyncTable[0].myScore or 0", kind = "code" },
                { text = "WATCH FOR CHANGES", kind = "section" },
                { text = "local function on_round_changed(tag, oldValue, newValue)", kind = "code" },
                { text = '    print("Round:", oldValue, "->", newValue)', kind = "code" },
                { text = "end", kind = "code" },
                { text = 'hook_on_sync_table_change(gGlobalSyncTable, "roundNumber", "tutorial", on_round_changed)', kind = "code" },
                { text = "gGlobalSyncTable.roundNumber = gGlobalSyncTable.roundNumber + 1", kind = "code" },
                { text = "Index 0 in gPlayerSyncTable represents the local player on each client." },
                { text = "Use the global table for match state and the per-player table for individual data." },
            },
        },
        simple_hud = {
            title = "CREATE A SIMPLE HUD",
            lines = {
                { text = "The HUD is drawn in HOOK_ON_HUD_RENDER; this callback does not receive MarioState." },
                { text = "Read gMarioStates[0] to access the local Mario while rendering." },
                { text = "This example displays speed to demonstrate dynamic text." },
                { text = "CODE", kind = "section" },
                { text = "local function on_hud_render()", kind = "code" },
                { text = "    local mario = gMarioStates[0]", kind = "code" },
                { text = "    if mario == nil then return end", kind = "code" },
                { text = "    djui_hud_set_resolution(RESOLUTION_N64)", kind = "code" },
                { text = "    djui_hud_set_font(FONT_NORMAL)", kind = "code" },
                { text = "    djui_hud_reset_color()", kind = "code" },
                { text = '    djui_hud_print_text("Speed: " .. tostring(math.floor(mario.forwardVel)), 16, 16, 1)', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_HUD_RENDER, on_hud_render)", kind = "code" },
                { text = "Call djui_hud_set_color(r, g, b, a) before drawing to change color, then reset with djui_hud_reset_color()." },
                { text = "RESOLUTION_N64 uses N64-space coordinates; RESOLUTION_DJUI uses the interface's native resolution." },
            },
        },
        object_behavior = {
            title = "CREATE AN OBJECT BEHAVIOR",
            lines = {
                { text = "hook_behavior registers an object behavior; it is not a Mario-only hook." },
                { text = "The init function runs when the object is created; loop runs every frame for that object." },
                { text = "NEW BEHAVIOR TEMPLATE", kind = "section" },
                { text = "local function bhv_example_init(obj)", kind = "code" },
                { text = "    obj.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE", kind = "code" },
                { text = "    network_init_object(obj, true, nil)", kind = "code" },
                { text = "end", kind = "code" },
                { text = "local function bhv_example_loop(obj)", kind = "code" },
                { text = "    obj.oPosY = obj.oPosY + 1", kind = "code" },
                { text = "end", kind = "code" },
                { text = 'local id_bhvExample = hook_behavior(nil, OBJ_LIST_DEFAULT, true, bhv_example_init, bhv_example_loop, "bhvExample")', kind = "code" },
                { text = "The returned ID identifies the registered behavior; this example does not spawn the object in a level." },
                { text = "Add the appropriate spawn call and define the model, collision, and synchronization for your object." },
            },
        },
        debug_organization = {
            title = "DEBUG AND MOD ORGANIZATION",
            lines = {
                { text = "Run the game with --console to inspect Lua errors and print() messages." },
                { text = "Use occasional logs: HOOK_UPDATE runs once per frame and can flood the console." },
                { text = "Keep main.lua as the entry point and separate HUD, data, and systems into clear files." },
                { text = "Register hooks once during initialization, never inside another per-frame hook." },
                { text = "CODE - MESSAGE AFTER ALL MODS HAVE LOADED", kind = "section" },
                { text = "local function on_mods_loaded()", kind = "code" },
                { text = '    print("Devpedia: mod loaded")', kind = "code" },
                { text = "end", kind = "code" },
                { text = "hook_event(HOOK_ON_MODS_LOADED, on_mods_loaded)", kind = "code" },
                { text = "To observe a level, use HOOK_ON_LEVEL_INIT; to observe Mario, choose a Mario hook." },
            },
        },
    },
}

function Utils.tutorial_content(id, language)
    language = language or Utils.state.language or "en"
    local group = tutorials[language] or tutorials.en
    return group[id] or tutorials.en[id]
end

function Utils.snapshot_entries(mario)
    if not mario then return {} end
    local action = Utils.current_action(mario)
    local position = Utils.position_entries(mario)
    local speeds = Utils.speed_entries(mario)
    local directions = Utils.direction_entries(mario)
    local health = Utils.read_number(mario, "health")
    local coins = Utils.read_number(mario, "numCoins")
    local stars = Utils.read_number(mario, "numStars")
    local lives = Utils.read_number(mario, "numLives")
    return {
        action = action,
        actionName = Utils.action_name(action),
        actionHex = Utils.hex(action),
        health = health,
        coins = coins,
        stars = stars,
        lives = lives,
        position = position,
        speed = speeds,
        direction = directions,
    }
end

Utils.load_settings()
_G.CoopDXDevpediaUtils = Utils


-- Leitura segura dos campos expostos pelo MarioState/Vec3f/Vec3s.
local function safe_field(object, key)
    if object == nil then return nil end
    local ok, value = pcall(function() return object[key] end)
    if ok and type(value) == "number" then return value end
    return nil
end

function Utils.local_mario()
    if gMarioStates == nil then return nil end
    local ok, mario = pcall(function() return gMarioStates[0] end)
    if ok then return mario end
    return nil
end

function Utils.read_number(object, key)
    return safe_field(object, key)
end

function Utils.position_entries(mario)
    local pos
    if mario then
        local ok, value = pcall(function() return mario.pos end)
        if ok then pos = value end
    end
    return {
        { key = "pos.x", label_key = "position_x", value = safe_field(pos, "x") },
        { key = "pos.y", label_key = "position_y", value = safe_field(pos, "y") },
        { key = "pos.z", label_key = "position_z", value = safe_field(pos, "z") },
    }
end

local function vector_magnitude(x, y, z)
    if x == nil or y == nil or z == nil then return nil end
    return math.sqrt(x * x + y * y + z * z)
end

function Utils.format_number(value)
    if type(value) ~= "number" then return "(unavailable)" end
    if math.abs(value) < 0.005 then value = 0 end
    return string.format("%.2f", value)
end

-- Os ângulos do SM64 usam uma volta completa de 0x10000 unidades.
-- Yaw é normalizado em 0..360; pitch/roll e velocidades angulares ficam assinados.
function Utils.angle_degrees(value, positiveYaw)
    if type(value) ~= "number" then return nil end
    local degrees = value * (360 / 65536)
    if positiveYaw then
        degrees = degrees % 360
    else
        while degrees > 180 do degrees = degrees - 360 end
        while degrees < -180 do degrees = degrees + 360 end
    end
    if math.abs(degrees) < 0.005 then degrees = 0 end
    return degrees
end

function Utils.speed_entries(mario)
    local vel = nil
    if mario then
        local ok, value = pcall(function() return mario.vel end)
        if ok then vel = value end
    end
    local vx = safe_field(vel, "x")
    local vy = safe_field(vel, "y")
    local vz = safe_field(vel, "z")
    local horizontal = (vx ~= nil and vz ~= nil) and math.sqrt(vx * vx + vz * vz) or nil

    return {
        { key = "forwardVel", label_key = "speed_forward", description_key = "speed_forward_desc", value = safe_field(mario, "forwardVel") },
        { key = "vel.x", label_key = "speed_velocity_x", description_key = "speed_velocity_x_desc", value = vx },
        { key = "vel.y", label_key = "speed_velocity_y", description_key = "speed_velocity_y_desc", value = vy },
        { key = "vel.z", label_key = "speed_velocity_z", description_key = "speed_velocity_z_desc", value = vz },
        { key = "horizontal", label_key = "speed_horizontal", description_key = "speed_horizontal_desc", value = horizontal },
        { key = "total", label_key = "speed_total", description_key = "speed_total_desc", value = vector_magnitude(vx, vy, vz) },
        { key = "slideVelX", label_key = "speed_slide_x", description_key = "speed_slide_x_desc", value = safe_field(mario, "slideVelX") },
        { key = "slideVelZ", label_key = "speed_slide_z", description_key = "speed_slide_z_desc", value = safe_field(mario, "slideVelZ") },
        { key = "intendedMag", label_key = "speed_intended", description_key = "speed_intended_desc", value = safe_field(mario, "intendedMag") },
    }
end

local function angle_entry(mario, vectorKey, component, labelKey, descriptionKey, yaw)
    local vector
    if mario then
        local ok, value = pcall(function() return mario[vectorKey] end)
        if ok then vector = value end
    end
    local value = safe_field(vector, component)
    return {
        key = vectorKey .. "." .. component,
        label_key = labelKey,
        description_key = descriptionKey,
        value = value,
        degrees = Utils.angle_degrees(value, yaw),
        angle = true,
    }
end

local function scalar_angle_entry(mario, field, labelKey, descriptionKey, yaw)
    local value = safe_field(mario, field)
    return {
        key = field,
        label_key = labelKey,
        description_key = descriptionKey,
        value = value,
        degrees = Utils.angle_degrees(value, yaw),
        angle = true,
    }
end

function Utils.direction_entries(mario)
    return {
        angle_entry(mario, "faceAngle", "x", "direction_pitch", "direction_pitch_desc", false),
        angle_entry(mario, "faceAngle", "y", "direction_facing_yaw", "direction_facing_yaw_desc", true),
        angle_entry(mario, "faceAngle", "z", "direction_roll", "direction_roll_desc", false),
        scalar_angle_entry(mario, "intendedYaw", "direction_intended_yaw", "direction_intended_yaw_desc", true),
        scalar_angle_entry(mario, "slideYaw", "direction_slide_yaw", "direction_slide_yaw_desc", true),
        scalar_angle_entry(mario, "twirlYaw", "direction_twirl_yaw", "direction_twirl_yaw_desc", true),
        angle_entry(mario, "angleVel", "x", "direction_angle_vel_x", "direction_angle_vel_x_desc", false),
        angle_entry(mario, "angleVel", "y", "direction_angle_vel_y", "direction_angle_vel_y_desc", false),
        angle_entry(mario, "angleVel", "z", "direction_angle_vel_z", "direction_angle_vel_z_desc", false),
    }
end

function Utils.format_angle_entry(entry, language, unavailableText)
    if not entry or type(entry.value) ~= "number" then
        return unavailableText or "(unavailable)"
    end
    local raw = tostring(math.floor(entry.value))
    if type(entry.degrees) == "number" then
        return raw .. " / " .. string.format("%.2f°", entry.degrees)
    end
    return raw
end
-- CoopDX Devpedia - lenguages.lua
-- Textos da interface e ferramentas em portugues e ingles.
local Language = {}
local current = "en"

local strings = {
    pt = {
        title = "COOPDX DEVPEDIA",
        tabs = { "INICIO", "CHAT", "HUD", "FERRAMENTAS", "TUTORIAIS", "CONFIG." },
        home_title = "MENU PRINCIPAL",
        home_description = "ESCOLHA UMA AREA PARA CONTINUAR",
        chat_title = "CHAT",
        hud_title = "HUD",
        tutorials_title = "TUTORIAIS",
        tools_title = "FERRAMENTAS",
        config_title = "CONFIGURACOES",
        categories_title = "CATEGORIAS DISPONIVEIS",
        chat_description = "CONSULTE E ENVIE INFORMACOES PARA O CHAT.",
        hud_description = "ESCOLHA UM PAINEL PARA EXIBIR NA TELA.",
        tutorials_description = "GUIAS AGRUPADOS POR ASSUNTO.",
        tools_description = "UTILITARIOS ORGANIZADOS POR CATEGORIA.",

        home_chat = "CHAT",
        home_chat_desc = "Consultar variaveis e monitorar actions no chat.",
        home_hud = "HUD",
        home_hud_desc = "Exibir dados de movimento, direcao, posicao e estado.",
        home_tutorials = "TUTORIAIS",
        home_tutorials_desc = "Aprenda hooks, HUDs, arquivos Lua, rede, objetos, actions e animacoes.",
        home_tools = "FERRAMENTAS",
        home_tools_desc = "Inspecao, constantes e utilidades.",
        home_settings = "CONFIGURACOES",
        home_settings_desc = "Idioma, posicao do HUD e nomes das variaveis.",

        chat_variables = "VARIAVEIS",
        chat_variables_desc = "Escolha quais dados do Mario deseja enviar ao chat.",
        chat_action_monitor = "MONITOR DE ACOES",
        chat_action_monitor_desc = "Envia uma mensagem quando a action local mudar.",
        variable_movement = "MOVIMENTO",
        variable_movement_desc = "Velocidades e componentes de movimento.",
        variable_direction = "DIRECAO",
        variable_direction_desc = "Angulos e orientacao do Mario.",
        variable_position = "POSICAO",
        variable_position_desc = "Coordenadas X, Y e Z do Mario.",
        variable_state = "ESTADO",
        variable_state_desc = "Action atual, vida, moedas, estrelas e vidas restantes.",

        hud_movement = "MOVIMENTO",
        hud_movement_desc = "Mostrar as velocidades do Mario.",
        hud_direction = "DIRECAO",
        hud_direction_desc = "Mostrar angulos e orientacao.",
        hud_position = "POSICAO",
        hud_position_desc = "Mostrar coordenadas X, Y e Z.",
        hud_state = "ESTADO",
        hud_state_desc = "Mostrar a action atual em detalhes.",

        tools_inspection = "INSPECAO",
        tools_inspection_desc = "Consultar um snapshot do estado atual do Mario.",
        tools_constants = "CONSTANTES",
        tools_constants_desc = "Consultar nomes e valores das constantes ACT_*.",
        tools_utilities = "UTILIDADES",
        tools_utilities_desc = "Verificar os recursos principais da API Lua.",
        tool_snapshot = "SNAPSHOT DO MARIO",
        tool_snapshot_desc = "Envia um resumo tecnico do estado atual.",
        tool_action_list = "LISTAR CONSTANTES ACT_*",
        tool_action_list_desc = "Envia nomes e valores das constantes de action.",
        tool_diagnostics = "DIAGNOSTICO DA API",
        tool_diagnostics_desc = "Verifica hooks, dados locais e funcoes do HUD.",
        diagnostics_title = "DIAGNOSTICO DA API SM64COOPDX",
        diagnostics_available = "DISPONIVEL",
        diagnostics_missing = "NAO DISPONIVEL",

        tutorial_group_fundamentals = "FUNDAMENTOS",
        tutorial_group_fundamentals_desc = "Hooks variados, comandos, arquivos Lua e dados sincronizados.",
        tutorial_group_actions = "MARIO ACTIONS",
        tutorial_group_actions_desc = "Observar e criar actions personalizadas.",
        tutorial_group_animations = "ANIMACOES",
        tutorial_group_animations_desc = "Alterar e registrar animacoes.",
        tutorial_group_development = "DESENVOLVIMENTO",
        tutorial_group_development_desc = "HUD, comportamentos de objetos, debug e organizacao do mod.",

        test_active = "ATIVO",

        tutorial_hook = "HOOKS DE EVENTO",
        tutorial_hook_desc = "Entender eventos gerais, de Mario, HUD, fases e multiplayer.",
        tutorial_hook_patterns = "VARIACOES DE HOOKS",
        tutorial_hook_patterns_desc = "Exemplos de atualizacao, fases, conexoes e interacoes.",
        tutorial_shared_files = "DADOS ENTRE ARQUIVOS",
        tutorial_shared_files_desc = "Compartilhar tabelas e funcoes no ambiente do mesmo mod.",
        tutorial_sync_data = "VARIAVEIS SINCRONIZADAS",
        tutorial_sync_data_desc = "Compartilhar estado global ou dados individuais pela rede.",
        tutorial_simple_hud = "HUD SIMPLES",
        tutorial_simple_hud_desc = "Desenhar texto dinamico usando a API DJUI HUD.",
        tutorial_object_behavior = "COMPORTAMENTO DE OBJETO",
        tutorial_object_behavior_desc = "Registrar init e loop para objetos do jogo.",
        tutorial_debug_organization = "DEBUG E ORGANIZACAO",
        tutorial_debug_organization_desc = "Usar console, logs e estruturar os arquivos do mod.",
        tutorial_action_hook = "HOOKS E ACTIONS",
        tutorial_action_hook_desc = "Observar trocas e registrar comportamento de actions.",
        tutorial_animation = "ANIMACOES",
        tutorial_animation_desc = "Trocar uma animacao que ja esteja carregada.",
        tutorial_custom_action = "ACTION PERSONALIZADA",
        tutorial_custom_action_desc = "Criar uma action com flags e callback por frame.",
        tutorial_register_animation = "REGISTRAR ANIMACAO NOVA",
        tutorial_register_animation_desc = "Registrar keyframes exportados como uma animacao nova.",
        tutorial_chat_command = "COMANDO DE CHAT",
        tutorial_chat_command_desc = "Criar comandos proprios iniciados por /.",
        tutorial_scroll = "CIMA/BAIXO: ROLAR O TUTORIAL",
        tutorial_position = "LINHA %d DE %d",
        code_label = "CODIGO",

        status_on = "ATIVO",
        status_off = "INATIVO",
        tutorial_tip = "DICA",
        test_position = "COORDENADAS E STATUS DO MARIO",
        snapshot_title = "SNAPSHOT DO MARIO",
        snapshot_health = "VIDA (HEX / DEC)",
        snapshot_coins = "MOEDAS",
        snapshot_stars = "ESTRELAS",
        snapshot_lives = "VIDAS",
        monitor_enabled = "Monitor de actions ativado.",
        monitor_disabled = "Monitor de actions desativado.",
        snapshot_unavailable = "Nao foi possivel ler o Mario local.",

        language = "IDIOMA",
        position = "POSICAO DO HUD",
        variable_names = "NOMES DAS VARIAVEIS",
        variable_names_on = "REAIS",
        variable_names_off = "SIMPLIFICADOS",
        lang_pt = "PORTUGUES",
        lang_en = "ENGLISH",
        positions = { "SUPERIOR ESQUERDO", "SUPERIOR DIREITO", "INFERIOR ESQUERDO", "INFERIOR DIREITO" },
        settings_hint = "CIMA/BAIXO: SELECIONAR  |  A: ALTERAR",

        select = "A - ABRIR / SELECIONAR",
        close = "START - FECHAR",
        back = "B - VOLTAR",
        navigate = "CIMA/BAIXO - NAVEGAR",
        page_nav = "ESQUERDA/DIREITA - MUDAR AREA",

        action_test = "ACTION ATUAL DO MARIO",
        action_name = "NOME DA ACTION",
        action_hex = "HEXADECIMAL",
        action_integer = "INTEIRO",
        action_decimal = "VALOR NUMERICO",
        chat_heading_actions = "ACOES DO SM64COOPDX",
        chat_heading_speeds = "VELOCIDADES ATUAIS DO MARIO",
        chat_heading_directions = "DIRECOES ATUAIS DO MARIO",
        chat_heading_position = "POSICAO ATUAL DO MARIO",
        no_actions = "Nao foi possivel encontrar constantes ACT_* nesta versao.",
        unavailable = "indisponivel",
        test_enabled = "CoopDX Devpedia: HUD de %s ativado.",
        test_disabled = "CoopDX Devpedia: HUD de %s desativado.",

        test_speeds = "VELOCIDADES ATUAIS DO MARIO",
        speed_forward = "VELOCIDADE PARA FRENTE",
        speed_velocity_x = "VELOCIDADE VETORIAL X",
        speed_velocity_y = "VELOCIDADE VETORIAL Y",
        speed_velocity_z = "VELOCIDADE VETORIAL Z",
        speed_horizontal = "VELOCIDADE HORIZONTAL",
        speed_total = "VELOCIDADE TOTAL 3D",
        speed_slide_x = "VELOCIDADE DE DESLIZE X",
        speed_slide_z = "VELOCIDADE DE DESLIZE Z",
        speed_intended = "INTENSIDADE DE MOVIMENTO",
        speed_forward_desc = "Velocidade para frente usada na maioria das actions.",
        speed_velocity_x_desc = "Componente de movimento no eixo X.",
        speed_velocity_y_desc = "Componente vertical de movimento no eixo Y.",
        speed_velocity_z_desc = "Componente de movimento no eixo Z.",
        speed_horizontal_desc = "Magnitude combinada dos eixos X e Z.",
        speed_total_desc = "Magnitude combinada dos eixos X, Y e Z.",
        speed_slide_x_desc = "Componente X da velocidade de deslize.",
        speed_slide_z_desc = "Componente Z da velocidade de deslize.",
        speed_intended_desc = "Intensidade de movimento solicitada pelo controle.",

        test_directions = "DIRECOES ATUAIS DO MARIO",
        direction_pitch = "INCLINACAO (PITCH)",
        direction_facing_yaw = "DIRECAO DO OLHAR (YAW)",
        direction_roll = "ROTACAO LATERAL (ROLL)",
        direction_intended_yaw = "DIRECAO DE ENTRADA (YAW)",
        direction_slide_yaw = "DIRECAO DO DESLIZE (YAW)",
        direction_twirl_yaw = "DIRECAO DO GIRO (YAW)",
        direction_angle_vel_x = "VELOCIDADE ANGULAR X",
        direction_angle_vel_y = "VELOCIDADE ANGULAR Y",
        direction_angle_vel_z = "VELOCIDADE ANGULAR Z",
        direction_pitch_desc = "Inclinacao vertical do personagem.",
        direction_facing_yaw_desc = "Angulo horizontal para o qual Mario olha.",
        direction_roll_desc = "Rotacao lateral do personagem.",
        direction_intended_yaw_desc = "Angulo horizontal indicado pelo controle.",
        direction_slide_yaw_desc = "Angulo horizontal da direcao de deslize.",
        direction_twirl_yaw_desc = "Angulo horizontal usado durante o giro.",
        direction_angle_vel_x_desc = "Variacao angular no eixo X por frame.",
        direction_angle_vel_y_desc = "Variacao angular no eixo Y por frame.",
        direction_angle_vel_z_desc = "Variacao angular no eixo Z por frame.",

        position_x = "POSICAO X",
        position_y = "POSICAO Y",
        position_z = "POSICAO Z",
    },
    en = {
        title = "COOPDX DEVPEDIA",
        tabs = { "HOME", "CHAT", "HUD", "TOOLS", "TUTORIALS", "SETTINGS" },
        home_title = "MAIN MENU",
        home_description = "CHOOSE AN AREA TO CONTINUE",
        chat_title = "CHAT",
        hud_title = "HUD",
        tutorials_title = "TUTORIALS",
        tools_title = "TOOLS",
        config_title = "SETTINGS",
        categories_title = "AVAILABLE CATEGORIES",
        chat_description = "INSPECT AND SEND INFORMATION TO CHAT.",
        hud_description = "CHOOSE A PANEL TO DISPLAY ON SCREEN.",
        tutorials_description = "GUIDES GROUPED BY SUBJECT.",
        tools_description = "UTILITIES ORGANIZED BY CATEGORY.",

        home_chat = "CHAT",
        home_chat_desc = "Inspect variables and monitor actions in chat.",
        home_hud = "HUD",
        home_hud_desc = "Display movement, direction, position, and state data.",
        home_tutorials = "TUTORIALS",
        home_tutorials_desc = "Learn hooks, HUDs, Lua files, networking, objects, actions, and animations.",
        home_tools = "TOOLS",
        home_tools_desc = "Inspection, constants, and utilities.",
        home_settings = "SETTINGS",
        home_settings_desc = "Language, HUD position, and variable names.",

        chat_variables = "VARIABLES",
        chat_variables_desc = "Choose which Mario data to send to chat.",
        chat_action_monitor = "ACTION MONITOR",
        chat_action_monitor_desc = "Post a message when the local action changes.",
        variable_movement = "MOVEMENT",
        variable_movement_desc = "Speeds and movement components.",
        variable_direction = "DIRECTION",
        variable_direction_desc = "Mario's angles and orientation.",
        variable_position = "POSITION",
        variable_position_desc = "Mario's X, Y, and Z coordinates.",
        variable_state = "STATE",
        variable_state_desc = "Current action, health, coins, stars, and lives.",

        hud_movement = "MOVEMENT",
        hud_movement_desc = "Display Mario's speed values.",
        hud_direction = "DIRECTION",
        hud_direction_desc = "Display angles and orientation.",
        hud_position = "POSITION",
        hud_position_desc = "Display X, Y, and Z coordinates.",
        hud_state = "STATE",
        hud_state_desc = "Display the current action in detail.",

        tools_inspection = "INSPECTION",
        tools_inspection_desc = "Inspect a snapshot of Mario's current state.",
        tools_constants = "CONSTANTS",
        tools_constants_desc = "Inspect ACT_* constant names and values.",
        tools_utilities = "UTILITIES",
        tools_utilities_desc = "Check the main Lua API resources.",
        tool_snapshot = "MARIO SNAPSHOT",
        tool_snapshot_desc = "Send a technical summary of the current state.",
        tool_action_list = "LIST ACT_* CONSTANTS",
        tool_action_list_desc = "Send names and values of action constants.",
        tool_diagnostics = "API DIAGNOSTICS",
        tool_diagnostics_desc = "Check hooks, local data, and HUD functions.",
        diagnostics_title = "SM64COOPDX API DIAGNOSTICS",
        diagnostics_available = "AVAILABLE",
        diagnostics_missing = "NOT AVAILABLE",

        tutorial_group_fundamentals = "FUNDAMENTALS",
        tutorial_group_fundamentals_desc = "Different hooks, commands, Lua files, and synchronized data.",
        tutorial_group_actions = "MARIO ACTIONS",
        tutorial_group_actions_desc = "Observe and create custom actions.",
        tutorial_group_animations = "ANIMATIONS",
        tutorial_group_animations_desc = "Change and register animations.",
        tutorial_group_development = "DEVELOPMENT",
        tutorial_group_development_desc = "HUDs, object behaviors, debugging, and mod organization.",

        test_active = "ACTIVE",

        tutorial_hook = "EVENT HOOKS",
        tutorial_hook_desc = "Understand general, Mario, HUD, level, and multiplayer events.",
        tutorial_hook_patterns = "HOOK VARIATIONS",
        tutorial_hook_patterns_desc = "Examples for updates, levels, connections, and interactions.",
        tutorial_shared_files = "DATA BETWEEN FILES",
        tutorial_shared_files_desc = "Share tables and functions in one mod environment.",
        tutorial_sync_data = "SYNCHRONIZED VARIABLES",
        tutorial_sync_data_desc = "Share global state or individual player data over the network.",
        tutorial_simple_hud = "SIMPLE HUD",
        tutorial_simple_hud_desc = "Draw dynamic text with the DJUI HUD API.",
        tutorial_object_behavior = "OBJECT BEHAVIOR",
        tutorial_object_behavior_desc = "Register init and loop callbacks for game objects.",
        tutorial_debug_organization = "DEBUG AND ORGANIZATION",
        tutorial_debug_organization_desc = "Use the console, logs, and organize mod files.",
        tutorial_action_hook = "HOOKS AND ACTIONS",
        tutorial_action_hook_desc = "Watch changes and register action behavior.",
        tutorial_animation = "ANIMATIONS",
        tutorial_animation_desc = "Switch to an animation that is already loaded.",
        tutorial_custom_action = "CUSTOM ACTION",
        tutorial_custom_action_desc = "Create an action with flags and a per-frame callback.",
        tutorial_register_animation = "REGISTER ANIMATION",
        tutorial_register_animation_desc = "Register exported keyframes as a new animation.",
        tutorial_chat_command = "CHAT COMMAND",
        tutorial_chat_command_desc = "Create your own slash commands.",
        tutorial_scroll = "UP/DOWN: SCROLL TUTORIAL",
        tutorial_position = "LINE %d OF %d",
        code_label = "CODE",

        status_on = "ON",
        status_off = "OFF",
        tutorial_tip = "TIP",
        test_position = "MARIO POSITION AND STATUS",
        snapshot_title = "MARIO SNAPSHOT",
        snapshot_health = "HEALTH (HEX / DEC)",
        snapshot_coins = "COINS",
        snapshot_stars = "STARS",
        snapshot_lives = "LIVES",
        monitor_enabled = "Action monitor enabled.",
        monitor_disabled = "Action monitor disabled.",
        snapshot_unavailable = "Could not read local Mario.",

        language = "LANGUAGE",
        position = "HUD POSITION",
        variable_names = "VARIABLE NAMES",
        variable_names_on = "REAL",
        variable_names_off = "SIMPLIFIED",
        lang_pt = "PORTUGUESE",
        lang_en = "ENGLISH",
        positions = { "TOP LEFT", "TOP RIGHT", "BOTTOM LEFT", "BOTTOM RIGHT" },
        settings_hint = "UP/DOWN: SELECT  |  A: CHANGE",

        select = "A - OPEN / SELECT",
        close = "START - CLOSE",
        back = "B - BACK",
        navigate = "UP/DOWN - NAVIGATE",
        page_nav = "LEFT/RIGHT - CHANGE AREA",

        action_test = "MARIO CURRENT ACTION",
        action_name = "ACTION NAME",
        action_hex = "HEXADECIMAL",
        action_integer = "INTEGER",
        action_decimal = "NUMERIC VALUE",
        chat_heading_actions = "SM64COOPDX ACTIONS",
        chat_heading_speeds = "MARIO CURRENT SPEEDS",
        chat_heading_directions = "MARIO CURRENT DIRECTIONS",
        chat_heading_position = "MARIO CURRENT POSITION",
        no_actions = "No ACT_* constants were found in this version.",
        unavailable = "unavailable",
        test_enabled = "CoopDX Devpedia: %s HUD enabled.",
        test_disabled = "CoopDX Devpedia: %s HUD disabled.",

        test_speeds = "MARIO CURRENT SPEEDS",
        speed_forward = "FORWARD SPEED",
        speed_velocity_x = "VELOCITY X",
        speed_velocity_y = "VELOCITY Y",
        speed_velocity_z = "VELOCITY Z",
        speed_horizontal = "HORIZONTAL SPEED",
        speed_total = "TOTAL 3D SPEED",
        speed_slide_x = "SLIDE SPEED X",
        speed_slide_z = "SLIDE SPEED Z",
        speed_intended = "INTENDED MOVEMENT MAGNITUDE",
        speed_forward_desc = "Forward speed used in most actions.",
        speed_velocity_x_desc = "Movement component along the X axis.",
        speed_velocity_y_desc = "Vertical movement component along the Y axis.",
        speed_velocity_z_desc = "Movement component along the Z axis.",
        speed_horizontal_desc = "Combined magnitude of the X and Z axes.",
        speed_total_desc = "Combined magnitude of the X, Y, and Z axes.",
        speed_slide_x_desc = "X component of sliding velocity.",
        speed_slide_z_desc = "Z component of sliding velocity.",
        speed_intended_desc = "Movement magnitude requested by the controller.",

        test_directions = "MARIO CURRENT DIRECTIONS",
        direction_pitch = "PITCH",
        direction_facing_yaw = "FACING YAW",
        direction_roll = "ROLL",
        direction_intended_yaw = "INPUT YAW",
        direction_slide_yaw = "SLIDE YAW",
        direction_twirl_yaw = "TWIRL YAW",
        direction_angle_vel_x = "ANGULAR VELOCITY X",
        direction_angle_vel_y = "ANGULAR VELOCITY Y",
        direction_angle_vel_z = "ANGULAR VELOCITY Z",
        direction_pitch_desc = "Mario's vertical tilt.",
        direction_facing_yaw_desc = "Horizontal angle Mario is facing.",
        direction_roll_desc = "Mario's sideways rotation.",
        direction_intended_yaw_desc = "Horizontal angle requested by the controller.",
        direction_slide_yaw_desc = "Horizontal angle of the sliding direction.",
        direction_twirl_yaw_desc = "Horizontal angle used while twirling.",
        direction_angle_vel_x_desc = "Angular change on the X axis per frame.",
        direction_angle_vel_y_desc = "Angular change on the Y axis per frame.",
        direction_angle_vel_z_desc = "Angular change on the Z axis per frame.",

        position_x = "POSITION X",
        position_y = "POSITION Y",
        position_z = "POSITION Z",
    },
}

function Language.set(code)
    if code == "pt" or code == "en" then
        current = code
        return true
    end
    return false
end

function Language.get(key, ...)
    local value = (strings[current] and strings[current][key]) or strings.en[key] or key
    if select("#", ...) > 0 then
        return string.format(value, ...)
    end
    return value
end

function Language.table()
    return strings[current] or strings.en
end

function Language.get_current()
    return current
end

_G.CoopDXDevpediaLanguage = Language
-- CoopDX Devpedia - hud.lua
-- Interface responsiva, com menu principal e paginas de ferramentas/tutoriais.
local Hud = {}

local COLORS = {
    GREEN = { 0, 255, 117, 255 },
    GREEN_LIGHT = { 126, 255, 170, 255 },
    GREEN_MID = { 41, 169, 91, 255 },
    GREEN_DIM = { 54, 103, 67, 230 },
    ORANGE = { 255, 153, 56, 255 },
    ORANGE_LIGHT = { 255, 190, 112, 255 },
    TURQUOISE = { 64, 217, 208, 255 },
    LILAC = { 197, 138, 255, 255 },
    YELLOW = { 255, 217, 90, 255 },
    PINK = { 242, 120, 145, 255 },
    -- Fundos neutros para separar as cores de acento do texto.
    BG = { 10, 14, 12, 238 },
    PANEL = { 22, 27, 24, 255 },
    PANEL_ALT = { 34, 41, 36, 255 },
    SECONDARY = { 190, 198, 192, 255 },
    WHITE = { 248, 250, 248, 255 },
}

local activeScaleMode = "pause"
local animAlpha, animScale, animOffsetY, panelAlpha = 1, 1, 0, 1
local animCenterX, animCenterY = 0, 0
local panelWidth, panelHeight = 420, 300
local menuAnimationFrame = 24
local wasMenuOpen = false
local closingFrame = nil
local testAnimationFrame = 24
local wasTestVisible = false
local testClosingFrame = nil

-- Tamanho definitivo 10/10. O layout se adapta ao espaço disponivel antes
-- de desenhar textos e linhas, sem ampliar os elementos para fora da tela.
local function pause_scale()
    return (60 / 45) * 1.45
end
local function quiz_scale() return 1.9 end
local function ui_scale()
    return activeScaleMode == "pause" and pause_scale() or quiz_scale()
end

local function ease_out(t)
    t = math.max(0, math.min(1, t))
    return 1 - (1 - t) * (1 - t) * (1 - t)
end

local function color(value)
    djui_hud_set_color(value[1], value[2], value[3], math.floor(value[4] * animAlpha))
end

local function panel_color(value)
    djui_hud_set_color(value[1], value[2], value[3], math.floor(value[4] * panelAlpha))
end

local function text(value, x, y, scale)
    local unit = ui_scale()
    x = animCenterX + (x - animCenterX) * animScale * unit
    y = animCenterY + (y - animCenterY) * animScale * unit + animOffsetY
    djui_hud_print_text(tostring(value), x, y, (scale or 0.5) * animScale * unit)
end

local function rect(x, y, width, height)
    local unit = ui_scale()
    x = animCenterX + (x - animCenterX) * animScale * unit
    y = animCenterY + (y - animCenterY) * animScale * unit + animOffsetY
    djui_hud_render_rect(x, y, width * animScale * unit, height * animScale * unit)
end

local function fixed_rect(x, y, width, height)
    djui_hud_render_rect(x, y, width, height)
end

local function measured_width(value)
    local s = tostring(value or "")
    if type(djui_hud_measure_text) == "function" then
        local ok, result = pcall(djui_hud_measure_text, s)
        if ok and tonumber(result) then return tonumber(result) end
    end
    return #s * 8
end

local function compact_layout(screenHeight)
    return screenHeight < 620
end

local function ultra_compact_layout(screenHeight)
    return screenHeight < 420
end

local function wrap_text(value, maxWidth, scale)
    local lines, line = {}, ""
    for word in tostring(value or ""):gmatch("%S+") do
        local candidate = line == "" and word or (line .. " " .. word)
        if line == "" or measured_width(candidate) * scale <= maxWidth then
            line = candidate
        else
            lines[#lines + 1] = line
            line = word
        end
    end
    if line ~= "" then lines[#lines + 1] = line end
    if #lines == 0 then lines[1] = "" end
    return lines
end

local function current_language_name(lang, state)
    return state.language == "pt" and lang.lang_pt or lang.lang_en
end

local function current_position_name(lang, state)
    return lang.positions[state.position] or lang.positions[1]
end

local function page_title(page, lang, state)
    if page == 1 then return lang.home_title end
    if page == 2 then
        if state.submenu == "variables" then
            return lang.chat_title .. "  >  " .. lang.chat_variables
        end
        return lang.chat_title
    end
    if page == 3 then return lang.hud_title end
    if page == 4 then
        local group = state.submenu == "inspection" and lang.tools_inspection
            or state.submenu == "constants" and lang.tools_constants
            or state.submenu == "utilities" and lang.tools_utilities
        return group and (lang.tools_title .. "  >  " .. group) or lang.tools_title
    end
    if page == 5 then
        local group = state.submenu == "fundamentals" and lang.tutorial_group_fundamentals
            or state.submenu == "actions" and lang.tutorial_group_actions
            or state.submenu == "animations" and lang.tutorial_group_animations
            or state.submenu == "development" and lang.tutorial_group_development
        return group and (lang.tutorials_title .. "  >  " .. group) or lang.tutorials_title
    end
    return lang.config_title
end

local function page_description(page, lang, state)
    if page == 1 then return lang.home_description end
    if page == 2 then
        if state.submenu == "variables" then return lang.chat_variables_desc end
        return lang.chat_description
    end
    if page == 3 then return lang.hud_description end
    if page == 4 then
        if state.submenu == "inspection" then return lang.tools_inspection_desc end
        if state.submenu == "constants" then return lang.tools_constants_desc end
        if state.submenu == "utilities" then return lang.tools_utilities_desc end
        return lang.tools_description
    end
    if page == 5 then
        if state.submenu == "fundamentals" then return lang.tutorial_group_fundamentals_desc end
        if state.submenu == "actions" then return lang.tutorial_group_actions_desc end
        if state.submenu == "animations" then return lang.tutorial_group_animations_desc end
        if state.submenu == "development" then return lang.tutorial_group_development_desc end
        return lang.tutorials_description
    end
    return lang.categories_title
end

local function get_rows_for_page(api, page)
    local state = api.utils.state
    if page == 1 then return api.utils.home_options() end
    if page == 2 then
        if state.submenu == "variables" then return api.utils.chat_variable_options() end
        return api.utils.chat_options()
    end
    if page == 3 then return api.utils.hud_options() end
    if page == 4 then
        if state.submenu then return api.utils.tool_group_items(state.submenu) end
        return api.utils.tool_options()
    end
    if page == 5 then
        if state.submenu then return api.utils.tutorial_group_items(state.submenu) end
        return api.utils.tutorial_groups()
    end
    return {}
end

local function get_settings_rows(lang, state)
    return {
        lang.language .. ": " .. current_language_name(lang, state),
        lang.position .. ": " .. current_position_name(lang, state),
        lang.variable_names .. ": " .. (state.showVariableNames and lang.variable_names_on or lang.variable_names_off),
    }
end

-- Reduz o tamanho de um texto quando ele excede a largura logica disponivel.
-- A medicao usa a mesma API do QuizLab, antes de enviar o texto ao HUD.
local function fit_text_scale(value, baseScale, maxWidth)
    local measured = measured_width(value)
    if measured <= 0 or baseScale <= 0 then return baseScale end
    local required = measured * baseScale
    if required <= maxWidth then return baseScale end
    return math.max(baseScale * 0.48, baseScale * maxWidth / required)
end

-- Calcula uma grade vertical que cabe no painel real. Em resolucoes menores,
-- o espacamento diminui antes que qualquer linha atravesse a borda do painel.
local function list_layout_metrics(screenHeight, availableHeight, rowCount)
    rowCount = math.max(1, rowCount or 1)
    local ultra = ultra_compact_layout(screenHeight)
    local compact = compact_layout(screenHeight)
    local startY = ultra and math.min(80, math.max(62, availableHeight * 0.42))
        or (compact and math.min(105, math.max(90, availableHeight * 0.42))
        or math.min(118, math.max(108, availableHeight * 0.38)))
    local footer = ultra and math.max(12, math.min(18, availableHeight * 0.11))
        or (compact and 25 or 30)
    local gap = ultra and 1 or (compact and 2 or 7)
    local baseRowHeight = ultra and 18 or (compact and 25 or 39)
    local room = math.max(8, availableHeight - startY - footer - 5)
    local rowHeight = math.min(baseRowHeight, (room - (rowCount - 1) * gap) / rowCount)
    if rowHeight < 8 then
        gap = 0
        rowHeight = math.max(7, room / rowCount)
    end
    local requiredHeight = startY + rowCount * rowHeight + math.max(0, rowCount - 1) * gap + footer
    return startY, rowHeight, gap, footer, math.min(availableHeight, requiredHeight)
end

local function desired_menu_size(api, screenWidth, screenHeight)
    local unit = pause_scale()
    local maxWidth = math.max(180, math.min(700, screenWidth * 0.92 / unit))
    local maxHeight = math.max(120, math.min(560, screenHeight * 0.94 / unit))
    local width = math.max(360, measured_width(api.lang.get("title")) * 0.82 + 90)
    local state = api.utils.state
    local page = state.tab
    local rows = get_rows_for_page(api, page)
    local compact = compact_layout(screenHeight)
    local ultra = ultra_compact_layout(screenHeight)

    if page == 6 then
        local settings = get_settings_rows(api.lang.table(), state)
        for _, label in ipairs(settings) do
            width = math.max(width, measured_width(label) * 0.52 + 96)
        end
        local settingsHeight = ultra and 154 or (compact and 226 or 290)
        return math.min(maxWidth, math.max(360, width)), math.min(maxHeight, settingsHeight)
    end

    if page == 5 and state.tutorialDetail then
        local option = api.utils.tutorial_group_items(state.submenu)[state.selection]
        local content = option and api.utils.tutorial_content(option.id, state.language)
        local rowCount = content and #content.lines or 7
        local detailHeight = ultra and (118 + math.min(rowCount, 6) * 10)
            or (compact and (142 + math.min(rowCount, 7) * 15 + 35)
            or (150 + math.min(rowCount, 10) * 19 + 48))
        width = math.max(width, 520)
        return math.min(maxWidth, width), math.min(maxHeight, math.max(150, detailHeight))
    end

    local descriptionScale = ultra and 0.22 or (compact and 0.30 or 0.36)
    local labelScale = ultra and 0.39 or (compact and 0.48 or 0.58)
    local maxDescriptionWidth = 0
    for _, option in ipairs(rows) do
        local label = api.lang.get(option.label_key)
        local description = option.description_key and api.lang.get(option.description_key) or ""
        width = math.max(width, measured_width(label) * labelScale + 76)
        maxDescriptionWidth = math.max(maxDescriptionWidth,
            measured_width(description) * descriptionScale + 76)
    end
    width = math.max(width, maxDescriptionWidth)
    local _, _, _, _, contentHeight = list_layout_metrics(screenHeight, maxHeight, #rows)
    return math.min(maxWidth, width), math.min(maxHeight, contentHeight)
end

local function update_panel_size(api, screenWidth, screenHeight, snap)
    local targetWidth, targetHeight = desired_menu_size(api, screenWidth, screenHeight)
    if snap then
        panelWidth, panelHeight = targetWidth, targetHeight
        return
    end
    panelWidth = panelWidth + (targetWidth - panelWidth) * 0.18
    panelHeight = panelHeight + (targetHeight - panelHeight) * 0.18
    if math.abs(targetWidth - panelWidth) < 0.15 then panelWidth = targetWidth end
    if math.abs(targetHeight - panelHeight) < 0.15 then panelHeight = targetHeight end
end

local function page_accent(page)
    if page == 2 then return COLORS.TURQUOISE end
    if page == 3 then return COLORS.GREEN_LIGHT end
    if page == 4 then return COLORS.YELLOW end
    if page == 5 then return COLORS.LILAC end
    if page == 6 then return COLORS.ORANGE end
    return COLORS.GREEN_LIGHT
end

local function option_accent(optionId, page)
    if optionId == "movement" then return COLORS.TURQUOISE end
    if optionId == "direction" then return COLORS.YELLOW end
    if optionId == "position" then return COLORS.TURQUOISE end
    if optionId == "state" then return COLORS.LILAC end
    if optionId == "variables" or optionId == "chat" then return COLORS.TURQUOISE end
    if optionId == "action_monitor" then return COLORS.PINK end
    if optionId == "hud" then return COLORS.GREEN_LIGHT end
    if optionId == "inspection" or optionId == "snapshot" then return COLORS.TURQUOISE end
    if optionId == "constants" or optionId == "action_list" then return COLORS.YELLOW end
    if optionId == "utilities" or optionId == "diagnostics" then return COLORS.PINK end
    if optionId == "fundamentals" or optionId == "tutorials" then return COLORS.LILAC end
    if optionId == "actions" or optionId == "custom_action" then return COLORS.ORANGE end
    if optionId == "animations" or optionId == "animation" then return COLORS.PINK end
    if optionId == "development" then return COLORS.YELLOW end
    if optionId == "settings" then return COLORS.ORANGE end
    return page_accent(page)
end

local function draw_color_strip(x, y, width, height)
    -- O verde continua dominante; as outras cores aparecem como acentos.
    local segments = {
        { COLORS.GREEN, 0.55 },
        { COLORS.ORANGE, 0.09 },
        { COLORS.TURQUOISE, 0.09 },
        { COLORS.LILAC, 0.09 },
        { COLORS.YELLOW, 0.09 },
        { COLORS.PINK, 0.09 },
    }
    local cursor = x
    for _, segment in ipairs(segments) do
        local segmentWidth = width * segment[2]
        color(segment[1])
        rect(cursor, y, segmentWidth, height)
        cursor = cursor + segmentWidth
    end
end

local function draw_header(x, y, width, page, lang, state)
    -- O texto fica neutro; a cor identifica a area por um pequeno marcador.
    color(COLORS.WHITE)
    local titleScale = fit_text_scale(lang.title, 0.78, width - 48)
    text(lang.title, x + 22, y + 18, titleScale)
    local subtitle = page_title(page, lang, state)
    color(page_accent(page))
    rect(x + 19, y + 47, 3, 18)
    color(COLORS.WHITE)
    local subtitleScale = fit_text_scale(subtitle, 0.48, width - 58)
    text(subtitle, x + 29, y + 48, subtitleScale)
    draw_color_strip(x, y, width, 4)
    color(COLORS.PANEL_ALT)
    rect(x + 18, y + 76, width - 36, 2)
end

local function draw_footer(x, y, width, height, lang, detail, customBottomOffset)
    color(COLORS.SECONDARY)
    local footer = (lang.page_nav or "L/R - AREA") .. "   |   "
        .. (detail and (lang.tutorial_scroll .. "   |   " .. lang.back .. "   |   " .. lang.close)
        or (lang.select .. "   |   " .. lang.back .. "   |   " .. lang.close))
    local screenHeight = djui_hud_get_screen_height()
    local scale = ultra_compact_layout(screenHeight) and 0.23
        or (compact_layout(screenHeight) and 0.30 or 0.36)
    local bottomOffset = customBottomOffset or (ultra_compact_layout(screenHeight) and 18 or 25)
    scale = fit_text_scale(footer, scale, math.max(40, width - 24))
    text(footer, x + 12, y + height - bottomOffset, scale)
end

local function draw_list_page(x, y, width, height, api)
    local lang = api.lang.table()
    local state = api.utils.state
    local page = state.tab
    local rows = get_rows_for_page(api, page)
    local screenHeight = djui_hud_get_screen_height()
    local compact = compact_layout(screenHeight)
    local ultra = ultra_compact_layout(screenHeight)
    local startOffset, rowHeight, rowGap = list_layout_metrics(screenHeight, height, #rows)
    local startY = y + startOffset
    local baseLabelScale = ultra and 0.39 or (compact and 0.45 or 0.58)
    local descScale = ultra and 0.22 or (compact and 0.27 or 0.35)

    if not ultra then
        color(COLORS.SECONDARY)
        local description = page_description(page, lang, state)
        local descriptionScale = fit_text_scale(description, compact and 0.32 or 0.40, width - 48)
        text(description, x + 24, y + 86, descriptionScale)
    end

    for i, option in ipairs(rows) do
        local rowY = startY + (i - 1) * (rowHeight + rowGap)
        local label = lang[option.label_key] or option.id or "ITEM"
        local description = (not ultra and rowHeight >= 28 and option.description_key)
            and lang[option.description_key] or ""
        local active = false
        local rightText = ""

        if page == 3 and option.mode then
            active = state.testVisible and state.testMode == option.mode
            if active then rightText = lang.test_active end
        elseif page == 2 and option.id == "action_monitor" then
            rightText = state.actionMonitorEnabled and lang.status_on or lang.status_off
            active = state.actionMonitorEnabled
        end

        local rightWidth = rightText ~= "" and measured_width(rightText) * descScale or 0
        local labelMaxWidth = math.max(35, width - 66 - rightWidth)
        local labelScale = fit_text_scale((state.selection == i and "> " or "  ") .. label,
            baseLabelScale, labelMaxWidth)

        if state.selection == i then
            color(COLORS.GREEN_DIM)
            rect(x + 16, rowY - 2, width - 32, math.max(7, rowHeight - 1))
        end
        color(option_accent(option.id, page))
        rect(x + 17, rowY - 1, 3, math.max(5, rowHeight - 2))
        color(COLORS.WHITE)
        local labelY = rowY + math.max(0, (rowHeight - 14) * 0.18)
        text((state.selection == i and "> " or "  ") .. label,
            x + 27, labelY, labelScale)

        if rightText ~= "" then
            local fittedRightScale = fit_text_scale(rightText, descScale, math.max(28, width * 0.28))
            local fittedRightWidth = measured_width(rightText) * fittedRightScale
            color(active and COLORS.GREEN_LIGHT or COLORS.SECONDARY)
            rect(x + width - fittedRightWidth - 36, rowY + 5, 4, 4)
            color(COLORS.WHITE)
            text(rightText, x + width - fittedRightWidth - 28, rowY + 2, fittedRightScale)
        end

        if description ~= "" then
            color(COLORS.SECONDARY)
            local fittedDescriptionScale = fit_text_scale(description, descScale, math.max(35, width - 68))
            text(description, x + 44, rowY + math.max(17, rowHeight * 0.62), fittedDescriptionScale)
        end
    end
    draw_footer(x, y, width, height, lang, false)
end

local function draw_settings_page(x, y, width, height, api)
    local lang = api.lang.table()
    local state = api.utils.state
    local rows = get_settings_rows(lang, state)
    local screenHeight = djui_hud_get_screen_height()
    local compact = compact_layout(screenHeight)
    local ultra = ultra_compact_layout(screenHeight)
    local rowStart = ultra and math.min(82, math.max(68, height * 0.46))
        or (compact and math.min(106, math.max(88, height * 0.43))
        or math.min(118, math.max(108, height * 0.40)))
    local footerOffset = ultra and 17 or (compact and 23 or 27)
    local rowHeight = ultra and 16 or (compact and 21 or 29)
    local availableStep = math.max(12, (height - rowStart - footerOffset - rowHeight) / math.max(1, #rows - 1))
    local rowStep = math.min(ultra and 20 or (compact and 27 or 36), availableStep)
    local fontScale = ultra and 0.29 or (compact and 0.39 or 0.49)

    local settingAccents = { COLORS.ORANGE, COLORS.TURQUOISE, COLORS.LILAC }
    for i, label in ipairs(rows) do
        local rowY = y + rowStart + (i - 1) * rowStep
        if state.selection == i then
            color(COLORS.GREEN_DIM)
            rect(x + 16, rowY - 2, width - 32, math.max(8, rowHeight))
        end
        color(settingAccents[i] or COLORS.GREEN_LIGHT)
        rect(x + 17, rowY - 1, 3, math.max(6, rowHeight - 2))
        color(COLORS.WHITE)
        local fittedScale = fit_text_scale((state.selection == i and "> " or "  ") .. label,
            fontScale, width - 54)
        text((state.selection == i and "> " or "  ") .. label,
            x + 27, rowY, fittedScale)
    end
    draw_footer(x, y, width, height, lang, false, footerOffset)
end

local function draw_tutorial_detail(x, y, width, height, api)
    local lang = api.lang.table()
    local state = api.utils.state
    local option = api.utils.tutorial_group_items(state.submenu)[state.selection]
    local content = option and api.utils.tutorial_content(option.id, state.language)
    if not content then return end

    local screenHeight = djui_hud_get_screen_height()
    local compact = compact_layout(screenHeight)
    local ultra = ultra_compact_layout(screenHeight)
    local lineHeight = ultra and 12 or (compact and 16 or 19)
    local textScale = ultra and 0.28 or (compact and 0.35 or 0.41)
    local codeScale = ultra and 0.25 or (compact and 0.32 or 0.37)
    local maxWidth = math.max(48, width - (ultra and 34 or 52))
    local startIndex = math.max(1, state.tutorialScroll or 1)
    local currentY = y + (ultra and 103 or 126)
    local bottomY = y + height - (ultra and 35 or (compact and 51 or 59))

    color(COLORS.WHITE)
    local detailTitleScale = fit_text_scale(content.title,
        ultra and 0.37 or (compact and 0.43 or 0.52), width - 48)
    text(content.title, x + 23, y + (ultra and 80 or 88), detailTitleScale)
    color(COLORS.LILAC)
    rect(x + 20, y + (ultra and 97 or 111), width - 40, 1)

    for i = startIndex, #content.lines do
        local item = content.lines[i]
        local scale = item.kind == "code" and codeScale or textScale
        local lines = wrap_text(item.text, maxWidth, scale)
        local itemHeight = #lines * lineHeight
        if currentY + itemHeight > bottomY then break end

        -- Seções e código usam apenas um marcador estreito; o texto permanece branco.
        local offset = 0
        if item.kind == "section" then
            color(COLORS.YELLOW)
            rect(x + 22, currentY + 1, 3, math.max(5, lineHeight - 4))
            offset = 9
        elseif item.kind == "code" then
            color(COLORS.LILAC)
            rect(x + 22, currentY + 1, 2, math.max(5, lineHeight - 4))
            offset = 9
        end

        color(COLORS.WHITE)
        for _, line in ipairs(lines) do
            local lineScale = fit_text_scale(line, scale, math.max(30, maxWidth - offset))
            text(line, x + 25 + offset, currentY, lineScale)
            currentY = currentY + lineHeight
        end
        if item.kind == "section" then currentY = currentY + 2 end
    end

    color(COLORS.SECONDARY)
    local position = string.format(lang.tutorial_position, startIndex, #content.lines)
    local positionScale = fit_text_scale(position, ultra and 0.24 or 0.34, width - 48)
    text(position, x + width - measured_width(position) * positionScale - 22,
        y + height - (ultra and 29 or 43), positionScale)
    draw_footer(x, y, width, height, lang, true)
end

local function draw_menu(api, forceRender)
    local state = api.utils.state
    if not forceRender and not state.menuOpen then return end

    activeScaleMode = "pause"
    local screenWidth = djui_hud_get_screen_width()
    local screenHeight = djui_hud_get_screen_height()
    local unit = ui_scale()
    local currentWidth = math.max(1, math.min(panelWidth, screenWidth * 0.92 / unit))
    local currentHeight = math.max(1, math.min(panelHeight, screenHeight * 0.94 / unit))
    local xPixel = (screenWidth - currentWidth * unit) / 2
    local yPixel = (screenHeight - currentHeight * unit) / 2
    local x = animCenterX + (xPixel - animCenterX) / unit
    local y = animCenterY + (yPixel - animCenterY) / unit

    djui_hud_set_color(COLORS.BG[1], COLORS.BG[2], COLORS.BG[3], 225)
    fixed_rect(0, 0, screenWidth, screenHeight)
    panel_color(COLORS.PANEL)
    rect(x, y, currentWidth, currentHeight)
    draw_header(x, y, currentWidth, state.tab, api.lang.table(), state)

    if state.tab == 6 then
        draw_settings_page(x, y, currentWidth, currentHeight, api)
    elseif state.tab == 5 and state.tutorialDetail then
        draw_tutorial_detail(x, y, currentWidth, currentHeight, api)
    else
        draw_list_page(x, y, currentWidth, currentHeight, api)
    end
end

local function test_overlay_rows(api, lang)
    local state = api.utils.state
    local mario = api.utils.local_mario()
    local mode = state.testMode or "actions"
    local rows = {}

    if mode == "speeds" then
        for _, entry in ipairs(api.utils.speed_entries(mario)) do
            local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
            local value = entry.value == nil and lang.unavailable or api.utils.format_number(entry.value)
            rows[#rows + 1] = { text = label .. ": " .. value, accent = COLORS.TURQUOISE }
        end
        return lang.test_speeds, rows, COLORS.TURQUOISE
    elseif mode == "directions" then
        for _, entry in ipairs(api.utils.direction_entries(mario)) do
            local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
            rows[#rows + 1] = {
                text = label .. ": " .. api.utils.format_angle_entry(entry, state.language, lang.unavailable),
                accent = COLORS.YELLOW,
            }
        end
        return lang.test_directions, rows, COLORS.YELLOW
    elseif mode == "position" then
        for _, entry in ipairs(api.utils.position_entries(mario)) do
            local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
            local value = entry.value == nil and lang.unavailable or api.utils.format_number(entry.value)
            rows[#rows + 1] = { text = label .. ": " .. value, accent = COLORS.TURQUOISE }
        end
        return lang.chat_heading_position, rows, COLORS.TURQUOISE
    end

    local value = api.utils.current_action(mario)
    local valueText = value == nil and lang.unavailable or tostring(value)
    return lang.action_test, {
        { text = lang.action_name .. ": " .. api.utils.action_name(value), accent = COLORS.LILAC },
        { text = lang.action_hex .. ": " .. api.utils.hex(value), accent = COLORS.PINK },
        { text = lang.action_integer .. ": " .. valueText, accent = COLORS.TURQUOISE },
        { text = lang.action_decimal .. ": " .. valueText, accent = COLORS.ORANGE },
    }, COLORS.LILAC
end

local function draw_test_overlay(api, screenWidth, screenHeight)
    local state = api.utils.state
    local lang = api.lang.table()
    local title, rows, titleColor = test_overlay_rows(api, lang)
    activeScaleMode = "quiz"
    local unit = ui_scale()
    local margin = 16
    local maxLogicalWidth = math.max(180, (screenWidth - margin * 2) / unit)
    local desiredWidth = math.max(240, measured_width(title) * 0.58 + 26)
    for _, row in ipairs(rows) do
        desiredWidth = math.max(desiredWidth, measured_width(row.text) * 0.48 + 26)
    end
    local logicalWidth = math.min(desiredWidth, maxLogicalWidth, 470)
    local innerWidth = math.max(100, logicalWidth - 24)
    local wrappedRows, totalLines = {}, 0
    for _, row in ipairs(rows) do
        local lines = wrap_text(row.text, math.max(60, innerWidth - 14), 0.48)
        wrappedRows[#wrappedRows + 1] = { lines = lines, accent = row.accent }
        totalLines = totalLines + #lines
    end

    local lineHeight, rowGap = 15, 4
    local logicalHeight = 10 + 19 + totalLines * lineHeight + #rows * rowGap + 8
    local maxLogicalHeight = math.max(100, (screenHeight - margin * 2) / unit)
    logicalHeight = math.min(logicalHeight, maxLogicalHeight)
    local widthPixels = logicalWidth * unit
    local heightPixels = logicalHeight * unit
    local xPixel = (state.position == 1 or state.position == 3) and margin or (screenWidth - margin - widthPixels)
    local yPixel = (state.position == 1 or state.position == 2) and margin or (screenHeight - margin - heightPixels)
    local x = animCenterX + (xPixel - animCenterX) / unit
    local y = animCenterY + (yPixel - animCenterY) / unit

    panel_color(COLORS.PANEL)
    rect(x, y, logicalWidth, logicalHeight)
    draw_color_strip(x, y, logicalWidth, 4)
    color(COLORS.WHITE)
    local fittedTitleScale = fit_text_scale(title, 0.58, logicalWidth - 32)
    text(title, x + 15, y + 8, fittedTitleScale)

    local rowY = y + 29
    for _, row in ipairs(wrappedRows) do
        local markerHeight = math.max(5, #row.lines * lineHeight - 2)
        color(row.accent or titleColor or COLORS.GREEN_LIGHT)
        rect(x + 8, rowY + 1, 3, markerHeight)
        color(COLORS.WHITE)
        for _, line in ipairs(row.lines) do
            local lineScale = fit_text_scale(line, 0.48, math.max(50, innerWidth - 12))
            text(line, x + 19, rowY, lineScale)
            rowY = rowY + lineHeight
        end
        rowY = rowY + rowGap
    end
end

local function render_test(api, screenWidth, screenHeight)
    local visible = api.utils.state.testVisible
    if visible and not wasTestVisible then
        testAnimationFrame = 0
        testClosingFrame = nil
    elseif not visible and wasTestVisible then
        testClosingFrame = 0
    end
    wasTestVisible = visible
    if not visible and testClosingFrame == nil then return end

    activeScaleMode = "quiz"
    if visible then
        testAnimationFrame = math.min(24, testAnimationFrame + 1)
        local t = ease_out(testAnimationFrame / 24)
        animAlpha = t
        panelAlpha = 1
        animScale = 0.86 + 0.14 * t
        animOffsetY = (1 - t) * 20
    else
        testClosingFrame = math.min(24, testClosingFrame + 1)
        local t = ease_out(testClosingFrame / 24)
        animAlpha, panelAlpha = 1 - t, 1 - t
        animScale = 1 - 0.14 * t
        animOffsetY = 15 * t
    end
    draw_test_overlay(api, screenWidth, screenHeight)
    if testClosingFrame and testClosingFrame >= 24 then testClosingFrame = nil end
    animAlpha, animScale, animOffsetY, panelAlpha = 1, 1, 0, 1
end

local function render_menu(api)
    local state = api.utils.state
    local isOpen = state.menuOpen
    local screenWidth = djui_hud_get_screen_width()
    local screenHeight = djui_hud_get_screen_height()

    if isOpen and not wasMenuOpen then
        menuAnimationFrame = 0
        closingFrame = nil
        update_panel_size(api, screenWidth, screenHeight, true)
    elseif wasMenuOpen and not isOpen then
        closingFrame = 0
    end
    wasMenuOpen = isOpen

    if isOpen then
        activeScaleMode = "pause"
        update_panel_size(api, screenWidth, screenHeight, false)
        menuAnimationFrame = math.min(24, menuAnimationFrame + 1)
        local t = ease_out(menuAnimationFrame / 24)
        animAlpha = t
        panelAlpha = 1
        animScale = 0.86 + 0.14 * t
        animOffsetY = (1 - t) * 22
        draw_menu(api, false)
    elseif closingFrame ~= nil then
        activeScaleMode = "pause"
        closingFrame = math.min(24, closingFrame + 1)
        local t = ease_out(closingFrame / 24)
        animAlpha, panelAlpha = 1 - t, 1 - t
        animScale = 1 - 0.14 * t
        animOffsetY = 16 * t
        draw_menu(api, true)
        if closingFrame >= 24 then closingFrame = nil end
    end
    animAlpha, animScale, animOffsetY, panelAlpha = 1, 1, 0, 1
end

function Hud.render(api)
    if not api or not api.utils or not api.lang then return end
    djui_hud_set_resolution(RESOLUTION_DJUI)
    djui_hud_set_font(FONT_NORMAL)
    animCenterX = djui_hud_get_screen_width() / 2
    animCenterY = djui_hud_get_screen_height() / 2
    local screenWidth = djui_hud_get_screen_width()
    local screenHeight = djui_hud_get_screen_height()

    if api.utils.state.menuOpen then
        render_test(api, screenWidth, screenHeight)
        render_menu(api)
    else
        render_menu(api)
        render_test(api, screenWidth, screenHeight)
    end
end

_G.CoopDXDevpediaHud = Hud
-- CoopDX Devpedia - main.lua
-- Navegacao, submenus, comandos do pause e integracao com os hooks do jogo.

local Utils, Language, Hud
local initialized = false
local state
local previousButtons = 0
local stickCooldownX = 0
local stickCooldownY = 0
local stickDirectionX = 0
local stickDirectionY = 0
local pauseStartBlocked = false

-- Mantem a navegacao por analogico testada na versao anterior.
local STICK_DEADZONE = 64
local STICK_INITIAL_REPEAT_DELAY = 18
local STICK_REPEAT_INTERVAL = 12
local lastMonitoredAction = nil

local PAGE_HOME = 1
local PAGE_CHAT = 2
local PAGE_HUD = 3
local PAGE_TOOLS = 4
local PAGE_TUTORIALS = 5
local PAGE_SETTINGS = 6
local PAGE_COUNT = 6

local function play_ui_sound(sound)
    if type(play_sound) == "function" and sound ~= nil then
        play_sound(sound, gGlobalSoundSource)
    end
end

local function chat_message(message)
    if type(djui_chat_message_create) == "function" then
        djui_chat_message_create(tostring(message))
    end
end

local function reset_navigation()
    state.submenu = nil
    state.tutorialDetail = false
    state.tutorialScroll = 1
    state.selection = 1
end

local function close_menu(closed_with_start)
    if not state or not state.menuOpen then return end
    state.menuOpen = false
    reset_navigation()
    previousButtons = 0
    stickCooldownX = 0
    stickCooldownY = 0
    stickDirectionX = 0
    stickDirectionY = 0
    if closed_with_start then pauseStartBlocked = true end
    play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
end

local function open_menu(mario)
    if state.menuOpen then return end
    state.menuOpen = true
    state.tab = PAGE_HOME
    reset_navigation()
    previousButtons = mario.controller.buttonDown
    stickCooldownX = 0
    stickCooldownY = 0
    stickDirectionX = 0
    stickDirectionY = 0
    play_ui_sound(SOUND_MENU_PAUSE)
end

local function current_tutorial_items()
    return Utils.tutorial_group_items(state.submenu)
end

local function selection_limit()
    if state.tab == PAGE_HOME then return #Utils.home_options() end

    if state.tab == PAGE_CHAT then
        if state.submenu == "variables" then
            return #Utils.chat_variable_options()
        end
        return #Utils.chat_options()
    end

    if state.tab == PAGE_HUD then return #Utils.hud_options() end

    if state.tab == PAGE_TOOLS then
        if state.submenu then
            return #Utils.tool_group_items(state.submenu)
        end
        return #Utils.tool_options()
    end

    if state.tab == PAGE_TUTORIALS then
        if state.tutorialDetail then return 1 end
        if state.submenu then return #current_tutorial_items() end
        return #Utils.tutorial_groups()
    end

    if state.tab == PAGE_SETTINGS then return 3 end
    return 1
end

local function change_selection(direction)
    if state.tab == PAGE_TUTORIALS and state.tutorialDetail then
        local option = current_tutorial_items()[state.selection]
        local content = option and Utils.tutorial_content(option.id, state.language)
        local total = content and #content.lines or 1
        local maxScroll = math.max(1, total - 8 + 1)
        local nextScroll = math.max(1, math.min(maxScroll, state.tutorialScroll + direction))
        if nextScroll ~= state.tutorialScroll then
            state.tutorialScroll = nextScroll
            play_ui_sound(SOUND_MENU_CHANGE_SELECT)
        end
        return
    end

    local limit = math.max(1, selection_limit())
    local nextSelection = math.max(1, math.min(limit, state.selection + direction))
    if nextSelection ~= state.selection then
        state.selection = nextSelection
        play_ui_sound(SOUND_MENU_CHANGE_SELECT)
    end
end

local function send_action_list(lang)
    local actions = Utils.action_constants(true)
    chat_message("\\#00FF75\\" .. lang.chat_heading_actions .. " (" .. tostring(#actions) .. ")")
    if #actions == 0 then
        chat_message(lang.no_actions)
        return
    end
    for _, action in ipairs(actions) do
        local description = Utils.action_description(action.name, state.language)
        chat_message("\\#00FF75\\" .. action.name .. "\\#FFFFFF\\ - " .. description)
    end
end

local function format_speed_entry(entry, lang)
    local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
    local description = lang[entry.description_key] or ""
    local value = entry.value == nil and lang.unavailable or Utils.format_number(entry.value)
    return "\\#00FF75\\" .. label .. "\\#FFFFFF\\: " .. value
        .. (description ~= "" and (" - " .. description) or "")
end

local function format_direction_entry(entry, lang)
    local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
    local description = lang[entry.description_key] or ""
    local value = Utils.format_angle_entry(entry, state.language, lang.unavailable)
    return "\\#00FF75\\" .. label .. "\\#FFFFFF\\: " .. value
        .. (description ~= "" and (" - " .. description) or "")
end

local function send_state_info()
    local lang = Language.table()
    local mario = Utils.local_mario()
    if not mario then
        chat_message(lang.snapshot_unavailable)
        return
    end

    local data = Utils.snapshot_entries(mario)
    chat_message("\\#00FF75\\" .. lang.variable_state)
    chat_message("\\#00FF75\\" .. lang.action_name .. "\\#FFFFFF\\: "
        .. tostring(data.actionName) .. " (" .. tostring(data.action) .. " / " .. tostring(data.actionHex) .. ")")

    local function status_line(label, value, hexadecimal)
        local shown = value == nil and lang.unavailable or tostring(value)
        if value ~= nil and hexadecimal then shown = Utils.hex(value) .. " / " .. tostring(value) end
        chat_message("\\#00FF75\\" .. label .. "\\#FFFFFF\\: " .. shown)
    end

    status_line(lang.snapshot_health, data.health, true)
    status_line(lang.snapshot_coins, data.coins, false)
    status_line(lang.snapshot_stars, data.stars, false)
    status_line(lang.snapshot_lives, data.lives, false)
end

local function send_category_list(categoryId)
    local lang = Language.table()
    local mario = Utils.local_mario()

    if categoryId == "movement" then
        local entries = Utils.speed_entries(mario)
        chat_message("\\#00FF75\\" .. lang.chat_heading_speeds)
        for _, entry in ipairs(entries) do chat_message(format_speed_entry(entry, lang)) end
    elseif categoryId == "direction" then
        local entries = Utils.direction_entries(mario)
        chat_message("\\#00FF75\\" .. lang.chat_heading_directions)
        for _, entry in ipairs(entries) do chat_message(format_direction_entry(entry, lang)) end
    elseif categoryId == "position" then
        chat_message("\\#00FF75\\" .. lang.chat_heading_position)
        for _, entry in ipairs(Utils.position_entries(mario)) do
            local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
            local value = entry.value == nil and lang.unavailable or Utils.format_number(entry.value)
            chat_message("\\#00FF75\\" .. label .. "\\#FFFFFF\\: " .. value)
        end
    elseif categoryId == "state" then
        send_state_info()
    end
end

local function send_snapshot()
    local lang = Language.table()
    local mario = Utils.local_mario()
    if not mario then
        chat_message(lang.snapshot_unavailable)
        return
    end

    local data = Utils.snapshot_entries(mario)
    chat_message("\\#00FF75\\" .. lang.snapshot_title)
    chat_message("\\#00FF75\\" .. lang.action_name .. "\\#FFFFFF\\: " .. tostring(data.actionName)
        .. " (" .. tostring(data.action) .. " / " .. tostring(data.actionHex) .. ")")
    local function status_line(label, value, hexadecimal)
        local shown = value == nil and lang.unavailable or tostring(value)
        if value ~= nil and hexadecimal then shown = Utils.hex(value) .. " / " .. tostring(value) end
        chat_message("\\#00FF75\\" .. label .. "\\#FFFFFF\\: " .. shown)
    end
    status_line(lang.snapshot_health, data.health, true)
    status_line(lang.snapshot_coins, data.coins, false)
    status_line(lang.snapshot_stars, data.stars, false)
    status_line(lang.snapshot_lives, data.lives, false)
    for _, entry in ipairs(data.position) do
        local label = state.showVariableNames and entry.key or (lang[entry.label_key] or entry.key)
        local value = entry.value == nil and lang.unavailable or Utils.format_number(entry.value)
        chat_message("\\#00FF75\\" .. label .. "\\#FFFFFF\\: " .. value)
    end
    for _, entry in ipairs(data.speed) do chat_message(format_speed_entry(entry, lang)) end
    for _, entry in ipairs(data.direction) do chat_message(format_direction_entry(entry, lang)) end
end

local function send_api_diagnostics()
    local lang = Language.table()
    local checks = {
        { "hook_event", type(hook_event) == "function" },
        { "hook_mario_action", type(hook_mario_action) == "function" },
        { "hook_chat_command", type(hook_chat_command) == "function" },
        { "HOOK_BEFORE_MARIO_UPDATE", type(HOOK_BEFORE_MARIO_UPDATE) == "number" },
        { "HOOK_ON_SET_MARIO_ACTION", type(HOOK_ON_SET_MARIO_ACTION) == "number" },
        { "HOOK_ON_HUD_RENDER", type(HOOK_ON_HUD_RENDER) == "number" },
        { "gMarioStates", gMarioStates ~= nil },
        { "djui_hud_set_resolution", type(djui_hud_set_resolution) == "function" },
        { "djui_hud_measure_text", type(djui_hud_measure_text) == "function" },
        { "djui_hud_render_rect", type(djui_hud_render_rect) == "function" },
    }
    chat_message(lang.diagnostics_title)
    for _, entry in ipairs(checks) do
        chat_message(entry[1] .. ": " .. (entry[2] and lang.diagnostics_available or lang.diagnostics_missing))
    end
end

local function toggle_test_mode(mode)
    local wasActive = state.testVisible and state.testMode == mode
    if wasActive then
        state.testVisible = false
    else
        state.testVisible = true
        state.testMode = mode
    end
    local lang = Language.table()
    local labelKey = mode == "actions" and "hud_state"
        or mode == "speeds" and "hud_movement"
        or mode == "directions" and "hud_direction"
        or "hud_position"
    local optionName = lang[labelKey] or mode
    chat_message(string.format(wasActive and lang.test_disabled or lang.test_enabled, optionName))
end

local function toggle_action_monitor()
    local enabled = Utils.set_action_monitor_enabled(not state.actionMonitorEnabled)
    local lang = Language.table()
    chat_message(enabled and lang.monitor_enabled or lang.monitor_disabled)
    local mario = Utils.local_mario()
    lastMonitoredAction = enabled and Utils.current_action(mario) or nil
    play_ui_sound(SOUND_MENU_CHANGE_SELECT)
end

local function confirm_selection()
    if state.tab == PAGE_HOME then
        local option = Utils.home_options()[state.selection]
        if not option then return end
        state.tab = option.target_page
        reset_navigation()
        play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
        return
    end

    if state.tab == PAGE_CHAT then
        if not state.submenu then
            local option = Utils.chat_options()[state.selection]
            if not option then return end
            if option.id == "variables" then
                state.submenu = "variables"
                state.selection = 1
                play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
            elseif option.id == "action_monitor" then
                toggle_action_monitor()
            end
            return
        end

        local option = Utils.chat_variable_options()[state.selection]
        if not option then return end
        local id = option.id
        close_menu(false)
        send_category_list(id)
        return
    end

    if state.tab == PAGE_HUD then
        local option = Utils.hud_options()[state.selection]
        if not option then return end
        close_menu(false)
        toggle_test_mode(option.mode)
        return
    end

    if state.tab == PAGE_TOOLS then
        if not state.submenu then
            local group = Utils.tool_options()[state.selection]
            if not group then return end
            state.submenu = group.id
            state.selection = 1
            play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
            return
        end

        local option = Utils.tool_group_items(state.submenu)[state.selection]
        if not option then return end
        close_menu(false)
        if option.id == "snapshot" then
            send_snapshot()
        elseif option.id == "action_list" then
            send_action_list(Language.table())
        elseif option.id == "diagnostics" then
            send_api_diagnostics()
        end
        return
    end

    if state.tab == PAGE_TUTORIALS then
        if state.tutorialDetail then return end
        if not state.submenu then
            local group = Utils.tutorial_groups()[state.selection]
            if not group then return end
            state.submenu = group.id
            state.selection = 1
            play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
            return
        end
        local option = current_tutorial_items()[state.selection]
        if not option then return end
        state.tutorialDetail = true
        state.tutorialScroll = 1
        play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
        return
    end

    -- Configuracoes: A altera somente a opcao selecionada.
    if state.tab == PAGE_SETTINGS then
        if state.selection == 1 then
            local nextLanguage = state.language == "en" and "pt" or "en"
            state.language = nextLanguage
            Language.set(nextLanguage)
            Utils.set_language(nextLanguage)
        elseif state.selection == 2 then
            Utils.set_position((state.position % 4) + 1)
        elseif state.selection == 3 then
            Utils.set_show_variable_names(not state.showVariableNames)
        end
        play_ui_sound(SOUND_MENU_CHANGE_SELECT)
    end
end

local function back_or_close()
    if state.tab == PAGE_TUTORIALS and state.tutorialDetail then
        state.tutorialDetail = false
        state.tutorialScroll = 1
        play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
    elseif state.submenu ~= nil then
        state.submenu = nil
        state.tutorialDetail = false
        state.tutorialScroll = 1
        state.selection = 1
        play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
    elseif state.tab ~= PAGE_HOME then
        state.tab = PAGE_HOME
        reset_navigation()
        play_ui_sound(SOUND_MENU_CLICK_FILE_SELECT)
    else
        close_menu(false)
    end
end

local function monitor_action_change(mario)
    if not state or not state.actionMonitorEnabled or not mario or mario.playerIndex ~= 0 then
        return
    end
    local action = Utils.current_action(mario)
    if action == nil or action == lastMonitoredAction then return end
    lastMonitoredAction = action
    chat_message("\\#00FF75\\[ACTION] \\#FFFFFF\\" .. Utils.action_name(action)
        .. " (" .. tostring(action) .. " / " .. Utils.hex(action) .. ")")
end

local function axis_direction(value, negativeDirection, positiveDirection)
    if value > STICK_DEADZONE then return negativeDirection end
    if value < -STICK_DEADZONE then return positiveDirection end
    return 0
end

-- Uma inclinacao nova move uma vez imediatamente; a repeticao tem atraso.
local function update_stick_repeat(value, lastDirection, cooldown,
        negativeDirection, positiveDirection, onMove)
    local direction = axis_direction(value, negativeDirection, positiveDirection)
    if direction == 0 then
        return 0, 0
    end

    if direction ~= lastDirection then
        onMove(direction)
        return direction, STICK_INITIAL_REPEAT_DELAY
    end

    if cooldown > 0 then cooldown = cooldown - 1 end
    if cooldown == 0 then
        onMove(direction)
        cooldown = STICK_REPEAT_INTERVAL
    end
    return direction, cooldown
end

local function change_page(direction)
    state.tab = ((state.tab - 1 + direction) % PAGE_COUNT) + 1
    reset_navigation()
    play_ui_sound(SOUND_MENU_CHANGE_SELECT)
end

local function change_horizontal(direction)
    change_page(direction)
end

local function handle_menu_input(mario)
    if mario.playerIndex ~= 0 then return end

    local controller = mario.controller
    local down = controller.buttonDown or 0

    -- Use a borda de buttonDown para evitar processar um toque duas vezes.
    local pressed = down & (down ~ previousButtons)

    if not state.menuOpen then
        if (down & START_BUTTON) == 0 then pauseStartBlocked = false end
        if not pauseStartBlocked and (pressed & START_BUTTON) ~= 0 then
            controller.buttonPressed = (controller.buttonPressed or 0) & ~START_BUTTON
            open_menu(mario)
            pressed = pressed & ~START_BUTTON
        else
            previousButtons = down
            return
        end
    end

    local rawStickX = controller.rawStickX or 0
    local rawStickY = controller.rawStickY or 0
    if mario.freeze < 3 then mario.freeze = 3 end
    previousButtons = down

    -- O menu captura os controles enquanto estiver aberto.
    controller.buttonDown = 0
    controller.buttonPressed = 0
    controller.buttonReleased = 0
    controller.stickX = 0
    controller.stickY = 0

    if type(djui_hud_is_pause_menu_created) == "function" and djui_hud_is_pause_menu_created() then
        previousButtons = B_BUTTON
        stickDirectionX = 0
        stickDirectionY = 0
        stickCooldownX = 0
        stickCooldownY = 0
        return
    end

    if (pressed & START_BUTTON) ~= 0 then
        close_menu(true)
        return
    end
    if (pressed & B_BUTTON) ~= 0 then
        back_or_close()
        return
    end

    -- D-pad: uma acao por toque, sem repeticao enquanto o botao fica segurado.
    local dpadHorizontal = 0
    if type(L_JPAD) == "number" and (pressed & L_JPAD) ~= 0 then
        dpadHorizontal = -1
    elseif type(R_JPAD) == "number" and (pressed & R_JPAD) ~= 0 then
        dpadHorizontal = 1
    end

    local dpadVertical = 0
    if (pressed & U_JPAD) ~= 0 then
        dpadVertical = -1
    elseif (pressed & D_JPAD) ~= 0 then
        dpadVertical = 1
    end

    if dpadHorizontal ~= 0 then
        change_horizontal(dpadHorizontal)
        stickDirectionX = axis_direction(rawStickX, 1, -1)
        stickCooldownX = STICK_INITIAL_REPEAT_DELAY
    else
        stickDirectionX, stickCooldownX = update_stick_repeat(
            rawStickX, stickDirectionX, stickCooldownX, 1, -1, change_horizontal)
    end

    if dpadVertical ~= 0 then
        change_selection(dpadVertical)
        stickDirectionY = axis_direction(rawStickY, -1, 1)
        stickCooldownY = STICK_INITIAL_REPEAT_DELAY
    else
        stickDirectionY, stickCooldownY = update_stick_repeat(
            rawStickY, stickDirectionY, stickCooldownY, -1, 1, change_selection)
    end

    if (pressed & A_BUTTON) ~= 0 then
        confirm_selection()
    end
end

local function initialize()
    if initialized then return true end
    Utils = _G.CoopDXDevpediaUtils
    Language = _G.CoopDXDevpediaLanguage
    Hud = _G.CoopDXDevpediaHud
    if not Utils or not Language or not Hud then return false end

    state = Utils.state
    state.submenu = nil
    Language.set(state.language)
    initialized = true

    if type(HOOK_BEFORE_MARIO_UPDATE) == "number" then
        hook_event(HOOK_BEFORE_MARIO_UPDATE, handle_menu_input)
    end
    if type(HOOK_ON_SET_MARIO_ACTION) == "number" then
        hook_event(HOOK_ON_SET_MARIO_ACTION, monitor_action_change)
    end
    return true
end

local function on_hud_render()
    if not initialized then initialize() end
    if initialized then Hud.render({ utils = Utils, lang = Language }) end
end

-- Inicializa apos o carregamento dos mods e tambem no primeiro HUD.
if type(HOOK_ON_MODS_LOADED) == "number" then
    hook_event(HOOK_ON_MODS_LOADED, initialize)
end
if type(HOOK_ON_HUD_RENDER) == "number" then
    hook_event(HOOK_ON_HUD_RENDER, on_hud_render)
end
