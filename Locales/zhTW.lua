-- zhTW
local ADDON, ns = ...
if GetLocale() ~= "zhTW" then return end
local L = ns.L

L.READY               = "就緒"
L.NO_KICK             = "無斷法"
L.MISSED              = "未命中"
L.UNKNOWN             = "未知"
L.CAST                = "施法"
L.LOCKED              = "框架已鎖定。"
L.UNLOCKED            = "框架已解鎖 – 拖曳標題列移動。"
L.TEST_ON             = "測試模式已開啟。再次輸入 /kcomp test 結束。"
L.TEST_OFF            = "測試模式已關閉。"
L.STATS_HEAD          = "本次地城的斷法："
L.STATS_NONE          = "尚未記錄任何斷法。"
L.STATS_RESET         = "統計已重置。"
L.ROT_SET             = "斷法順序已設定：%s"
L.ROT_CLEAR           = "斷法順序已清除 – 下一位將自動選擇。"
L.SCALE_SET           = "縮放：%.2f"
L.POS_RESET           = "位置已重置。"
L.KEY_DONE            = "鑰石完成 – 斷法："
L.OPT_LOCK            = "鎖定框架"
L.OPT_FEED            = "顯示斷法紀錄"
L.OPT_NOKICK          = "隱藏沒有斷法技能的玩家"
L.OPT_SOLO            = "單人時也顯示"
L.OPT_NEXT            = "標示下一位斷法者"
L.OPT_SCALE           = "縮放"
L.OPT_TEST            = "測試模式"
L.OPT_RESETPOS        = "重置位置"
L.KICK_NOW            = "斷法！"
L.ALARM_ON            = "斷法提醒已開啟。"
L.ALARM_OFF           = "斷法提醒已關閉。"
L.OPT_CASTS           = "顯示敵方施法"
L.OPT_ALARM           = "顯示斷法提醒"
L.OPT_ALARM_IMP       = "僅限重要法術"
L.OPT_ALARM_SOUND     = "播放音效"
L.OPT_H_ALARM         = "斷法提醒"
L.OPT_H_DISPLAY       = "顯示"
L.OPT_SUB             = "隊伍斷法監控。將滑鼠移到選項上查看詳細說明。"
L.TIP_TEST            = "顯示模擬隊友、敵方施法和斷法提醒。解鎖框架後可拖曳提醒。"
L.TIP_LOCK            = "解鎖後可拖曳標題列移動監控框架。提醒可在測試模式中移動。"
L.TIP_FEED            = "在計時條下方顯示誰斷了什麼。~ 表示斷法者為推測。"
L.TIP_NEXT            = "在下一位應斷法的玩家周圍顯示金色邊框。固定順序：/kcomp rotation 名字1 名字2"
L.TIP_CASTS           = "在監控框架下方顯示敵方施法。紅色發光 = 重要法術（暴雪標記）。灰色帶鎖 = 無法打斷。需要開啟敵方名條。"
L.TIP_ALARM           = "當你的專注目標（否則為目標）施放可打斷的法術且你的斷法已就緒時，畫面中央顯示大字「斷法！」。使用固定順序時僅在輪到你時顯示。"
L.TIP_ALARM_IMP       = "僅對暴雪標記為重要的法術提醒（即在名條上發光的法術）。"
L.OPT_LIST            = "斷法清單"
L.TIP_LIST            = "本賽季地城的斷法清單。用箭頭切換地城。也可輸入：/kcomp list"
L.OPT_LIST_AUTO       = "在地城中顯示斷法清單"
L.TIP_LIST_AUTO       = "進入本賽季地城時自動開啟斷法清單。"
L.OPT_LIST_COMBAT     = "戰鬥中隱藏斷法清單"
L.OPT_H_COLORS        = "施法顏色"
L.OPT_COLORS_RESET    = "預設"
L.COLOR_important     = "重要"
L.COLOR_ready         = "斷法就緒"
L.COLOR_notready      = "斷法冷卻中"
L.COLOR_locked        = "無法打斷"
L.COLOR_target        = "以你為目標"
L.TIP_COLOR_important = "暴雪標記為重要的法術（不打斷會致命）。"
L.TIP_COLOR_ready     = "可以打斷，且你的斷法已就緒。"
L.TIP_COLOR_notready  = "可以打斷，但你的斷法正在冷卻。"
L.TIP_COLOR_locked    = "無法打斷。請改用昏迷或控場。"
L.TIP_COLOR_target    = "邊框：該法術以你為目標。"
L.LIST_TITLE          = "斷法清單"
L.LIST_NODATA         = "本賽季尚無資料。資料會隨 KickCompass 更新一起提供。"
L.LIST_EMPTY          = "此地城尚無項目。"
L.LIST_FOOTER         = "資料：%s"
L.LIST_BLIZZ          = "星號：暴雪將此法術標記為重要，在施法清單中會自動發紅光。"
L.LIST_NOBLIZZ        = "未被暴雪標記：在鑰石中不會自動發光，請留意圖示。"
L.PRIO_1              = "必須打斷"
L.PRIO_2              = "應該打斷"
L.PRIO_3              = "用昏迷 / 控場阻止"
L.HELP = {
    "|cff33ccffKickCompass|r 指令：",
    "/kcomp – 開啟設定",
    "/kcomp lock | unlock – 鎖定 / 移動框架",
    "/kcomp test – 開啟/關閉測試模式",
    "/kcomp stats – 本次地城的斷法",
    "/kcomp reset – 重置統計",
    "/kcomp scale 0.8 – 設定縮放",
    "/kcomp rotation 名字1 名字2 ... – 固定斷法順序（清除：/kcomp rotation clear）",
    "/kcomp resetpos – 重置位置",
    "/kcomp alarm – 斷法提醒開/關",
    "/kcomp list – 地城斷法清單",
}
L.DEMO_DUNGEON        = "範例地城"
L.DEMO_MOB_1          = "夜之守望者"
L.DEMO_MOB_2          = "虛空召喚者"
L.DEMO_MOB_3          = "荊棘編織者"
L.DEMO_NOTE_1         = "範例項目（測試模式）"
L.DEMO_NOTE_3         = "無法打斷：請昏迷"
