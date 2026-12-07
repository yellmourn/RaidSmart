-- RaidSmart localization: Português (Brasil).

local _, ns = ...
if GetLocale() ~= "ptBR" then return end

local L = ns.L

L.LABEL_WEAPON = "ARMA"
L.LABEL_FLASK = "FRASCO"
L.LABEL_ELIXIR = "ELIXIR"
L.LABEL_FOOD = "COMIDA"
L.LABEL_REPAIR = "REPARAR"
L.LABEL_BUFFS = "BÔNUS"
L.NAME_WEAPON = "Aprimoramento de arma"
L.NAME_FLASK = "Frasco"
L.NAME_ELIXIR = "Elixir"
L.NAME_FOOD = "Bem Alimentado"
L.NAME_REPAIR = "Durabilidade"
L.NAME_BUFFS = "Bônus de raide"
L.MISSING = "Faltando"
L.ACTIVE = "Ativo"
L.NO_WEAPON = "Nenhuma arma equipada"
L.NO_GROUP_BUFFS = "Seu grupo não pode lhe dar nenhum bônus."
L.TOOLTIP_OPEN_OPTIONS = "Clique para abrir ou fechar as opções."
L.TOOLTIP_DRAG = "Arraste para mover (destrave nas opções)."
L.MSG_LOCKED = "ícones travados."
L.MSG_UNLOCKED = "ícones destravados, arraste-os para reposicionar."
L.MSG_RESET = "posição redefinida."
L.MSG_BUFF_LIST = "seus bônus atuais (nome - ID do feitiço):"
L.MSG_HELP = "comandos: /raidsmart ou /rs (opções), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "Opções do RaidSmart"
L.FOOTER = "Versão %s"
L.TAB_GENERAL = "Geral"
L.TAB_TRACKING = "Monitoramento"
L.TAB_RAIDBUFFS = "Bônus de raide"
L.OPT_LOCK = "Travar posição dos ícones"
L.OPT_LABELS = "Mostrar nomes acima dos ícones"
L.OPT_MINIMAP = "Mostrar botão do minimapa"
L.OPT_SHOW_WHEN = "Mostrar ícones:"
L.OPT_SHOW_ALWAYS = "O tempo todo"
L.OPT_SHOW_INSTANCE = "Em masmorras e raides"
L.OPT_SHOW_RAID = "Só em raides"
L.OPT_SHOW_DUNGEON = "Só em masmorras"
L.OPT_ICON_SIZE = "Tamanho dos ícones"
L.OPT_SPACING = "Espaçamento dos ícones"
L.OPT_MOVE_MODE = "Movimento dos ícones:"
L.OPT_MOVE_GROUP = "Mover em grupo"
L.OPT_MOVE_INDEPENDENT = "Mover cada ícone separado"
L.OPT_ALIGN = "Alinhamento do grupo:"
L.OPT_ALIGN_LEFT = "Esquerda"
L.OPT_ALIGN_CENTER = "Centro"
L.OPT_ALIGN_RIGHT = "Direita"
L.OPT_RESET_POS = "Redefinir posição"
L.OPT_CURRENT = "Atual: %d"
L.OPT_TIP = "Enquanto esta janela estiver aberta, todos os ícones monitorados aparecem para você posicioná-los. Destrave os ícones para arrastá-los. Em grupo, a fileira fecha os espaços quando ícones somem; separados, cada ícone fica onde você o colocar."
L.OPT_TRACK_WEAPON = "Monitorar aprimoramento de arma"
L.OPT_TRACK_FLASK = "Monitorar frasco"
L.OPT_TRACK_ELIXIR = "Monitorar elixir"
L.OPT_TRACK_FOOD = "Monitorar Bem Alimentado"
L.OPT_TRACK_REPAIR = "Monitorar durabilidade"
L.OPT_LOW_TIME = "Mostrar quando o tempo restante for menor que"
L.OPT_LOW_TIME_VALUE = "%d min"
L.OPT_LOW_TIME_OFF = "Só quando faltar"
L.OPT_DURABILITY = "Mostrar durabilidade igual ou abaixo de"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Usar durabilidade média (em vez do item mais baixo)"
L.OPT_CHECK_OFFHAND = "Verificar também a arma da mão secundária"
L.OPT_FLASK_COVERS_ELIXIR = "Um frasco também conta como elixir"
L.OPT_TRACK_RAIDBUFFS = "Monitorar bônus de raide faltando"
L.OPT_RAIDBUFFS_ALWAYS = "Sempre mostrar o ícone de bônus (mesmo sem nada faltando)"
L.OPT_RAIDBUFFS_LIST = "Bônus a verificar:"
L.OPT_RAIDBUFFS_HINT = "Um bônus só é esperado se alguém da classe que o concede estiver no seu grupo. Sozinho, só aparecem os bônus que você conhece. Bênçãos de paladino: espera-se uma bênção por paladino no grupo, até as bênçãos marcadas acima. Passe o mouse sobre o ícone de bônus para ver o que você tem e o que falta."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "Marca do Indomado",
    [21849] = "Dádiva do Indomado",
    [19506] = "Aura de Tiro Certeiro",
    [1459] = "Inteligência Arcana",
    [23028] = "Inteligência Arcana",
    [19740] = "Bênção do Poder",
    [25782] = "Bênção Maior de Poder",
    [19742] = "Bênção de Sabedoria",
    [25894] = "Bênção Maior de Sabedoria",
    [20217] = "Bênção dos Reis",
    [25898] = "Bênção Maior dos Reis",
    [1243] = "Palavra de Poder: Fortitude",
    [21562] = "Prece da Fortitude",
    [6673] = "Brado de Batalha",
    [19705] = "Bem Alimentado",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "Frasco" }
L.MATCH_ELIXIR = { "Elixir" }
