-- koKR
local ADDON, ns = ...
if GetLocale() ~= "koKR" then return end
local L = ns.L

L.READY               = "준비"
L.NO_KICK             = "차단 없음"
L.MISSED              = "빗나감"
L.UNKNOWN             = "알 수 없음"
L.CAST                = "주문"
L.LOCKED              = "창이 고정되었습니다."
L.UNLOCKED            = "창 고정 해제 – 제목 표시줄을 끌어서 이동하세요."
L.TEST_ON             = "테스트 모드 켜짐. /kcomp test로 종료합니다."
L.TEST_OFF            = "테스트 모드 꺼짐."
L.STATS_HEAD          = "이번 던전의 차단:"
L.STATS_NONE          = "아직 기록된 차단이 없습니다."
L.STATS_RESET         = "통계가 초기화되었습니다."
L.ROT_SET             = "차단 순서 설정: %s"
L.ROT_CLEAR           = "차단 순서 삭제 – 다음 차단자는 자동으로 선택됩니다."
L.SCALE_SET           = "크기: %.2f"
L.POS_RESET           = "위치가 초기화되었습니다."
L.KEY_DONE            = "쐐기 완료 – 차단:"
L.OPT_LOCK            = "창 고정"
L.OPT_FEED            = "차단 기록 표시"
L.OPT_NOKICK          = "차단 기술 없는 플레이어 숨기기"
L.OPT_SOLO            = "혼자일 때도 표시"
L.OPT_NEXT            = "다음 차단자 강조"
L.OPT_SCALE           = "크기"
L.OPT_TEST            = "테스트 모드"
L.OPT_RESETPOS        = "위치 초기화"
L.KICK_NOW            = "차단!"
L.ALARM_ON            = "차단 알림 켜짐."
L.ALARM_OFF           = "차단 알림 꺼짐."
L.OPT_CASTS           = "적 시전 표시"
L.OPT_ALARM           = "차단 알림 표시"
L.OPT_ALARM_IMP       = "중요 주문만"
L.OPT_ALARM_SOUND     = "소리 재생"
L.OPT_H_ALARM         = "차단 알림"
L.OPT_H_DISPLAY       = "표시"
L.OPT_SUB             = "파티의 차단 추적기입니다. 옵션에 마우스를 올리면 자세한 설명이 나옵니다."
L.TIP_TEST            = "테스트용 파티원, 적 시전, 차단 알림을 보여줍니다. 알림을 옮기려면 창 고정을 해제하세요."
L.TIP_LOCK            = "고정 해제 시 제목 표시줄을 끌어 추적기를 옮깁니다. 알림은 테스트 모드에서 옮길 수 있습니다."
L.TIP_FEED            = "누가 무엇을 차단했는지 막대 아래에 표시합니다. ~는 차단자를 추정했다는 뜻입니다."
L.TIP_NEXT            = "다음에 차단할 플레이어에 금색 테두리를 표시합니다. 고정 순서: /kcomp rotation 이름1 이름2"
L.TIP_CASTS           = "추적기 아래에 적 시전을 표시합니다. 붉은 빛 = 중요 주문(블리자드 표시). 자물쇠가 있는 회색 = 차단 불가. 적 이름표가 켜져 있어야 합니다."
L.TIP_ALARM           = "주시 대상(없으면 대상)이 차단 가능한 주문을 시전하고 내 차단이 준비되면 화면 중앙에 큰 차단! 표시가 나옵니다. 고정 순서일 때는 내 차례에만 나옵니다."
L.TIP_ALARM_IMP       = "블리자드가 중요로 표시한 주문(이름표에서 빛나는 주문)에만 알립니다."
L.OPT_LIST            = "차단 목록"
L.TIP_LIST            = "현재 시즌 던전의 차단 목록입니다. 화살표로 던전을 바꿉니다. 명령어: /kcomp list"
L.OPT_LIST_AUTO       = "던전에서 차단 목록 표시"
L.TIP_LIST_AUTO       = "현재 시즌 던전에 들어가면 차단 목록을 자동으로 엽니다."
L.OPT_LIST_COMBAT     = "전투 중 차단 목록 숨기기"
L.OPT_H_COLORS        = "시전 색상"
L.OPT_COLORS_RESET    = "기본값"
L.COLOR_important     = "중요"
L.COLOR_ready         = "차단 준비"
L.COLOR_notready      = "차단 재사용 대기"
L.COLOR_locked        = "차단 불가"
L.COLOR_target        = "나를 대상으로 함"
L.TIP_COLOR_important = "블리자드가 중요로 표시한 주문(차단하지 않으면 치명적)."
L.TIP_COLOR_ready     = "차단 가능하며 내 차단이 준비되었습니다."
L.TIP_COLOR_notready  = "차단 가능하지만 내 차단이 재사용 대기 중입니다."
L.TIP_COLOR_locked    = "차단할 수 없습니다. 기절이나 군중 제어를 사용하세요."
L.TIP_COLOR_target    = "테두리: 주문이 나를 노립니다."
L.LIST_TITLE          = "차단 목록"
L.LIST_NODATA         = "이번 시즌 데이터가 아직 없습니다. KickCompass 업데이트와 함께 제공됩니다."
L.LIST_EMPTY          = "이 던전에는 아직 항목이 없습니다."
L.LIST_FOOTER         = "데이터: %s"
L.LIST_BLIZZ          = "별: 블리자드가 이 주문을 중요로 표시하므로 시전 목록에서 자동으로 붉게 빛납니다."
L.LIST_NOBLIZZ        = "블리자드 표시 없음: 쐐기에서 자동으로 빛나지 않습니다. 아이콘을 주의하세요."
L.PRIO_1              = "반드시 차단"
L.PRIO_2              = "가능하면 차단"
L.PRIO_3              = "기절 / 군중 제어로 저지"
L.HELP = {
    "|cff33ccffKickCompass|r 명령어:",
    "/kcomp – 설정 열기",
    "/kcomp lock | unlock – 창 고정 / 이동",
    "/kcomp test – 테스트 모드 켜기/끄기",
    "/kcomp stats – 이번 던전의 차단",
    "/kcomp reset – 통계 초기화",
    "/kcomp scale 0.8 – 크기 설정",
    "/kcomp rotation 이름1 이름2 ... – 고정 차단 순서 (삭제: /kcomp rotation clear)",
    "/kcomp resetpos – 위치 초기화",
    "/kcomp alarm – 차단 알림 켜기/끄기",
    "/kcomp list – 던전 차단 목록",
}
L.DEMO_DUNGEON        = "예시 던전"
L.DEMO_MOB_1          = "밤의 파수꾼"
L.DEMO_MOB_2          = "공허 소환사"
L.DEMO_MOB_3          = "가시 직조자"
L.DEMO_NOTE_1         = "예시 항목 (테스트 모드)"
L.DEMO_NOTE_3         = "차단 불가: 기절시키세요"
