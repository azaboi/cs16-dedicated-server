/*
*   VIP Menu v15.0 - CS 1.6 by azaboi
*   
*   1. NABORLAR VA RECOIL/SPRAY SOZLAMALARI:
*      - VIP NABOR (Server Egasi / azaboi):
*        Faqat admin uchun ochiladi. 100% NO-RECOIL (Tepmaslik) va ZERO SPREAD (Lazer otish)!
*      - PREMIUM VA GOLD NABOR (Do'stlar uchun):
*        Standart CS dan ko'ra 30% RECOIL VA SPRAY KAMAYTIRILGAN (30% yaxshiroq va aniqroq otadi)!
*      - Barcha VIP naborlar uchun: +10% qo'shimcha damage.
*
*   2. SMART AUTO-FULL AMMO (Qurol bo'lsa magazin va zapasni to'liq qilish):
*      - Agar o'yinchining qo'lida allaqachon qurol (AK, M4, AWP va h.k.) bo'lsa:
*        VIP menyu avtomatik chiqib xalaqit bermaydi!
*        O'rniga qurol magazini (masalan 12 ta qolgan bo'lsa 30 tagacha) va barcha zapas o'qlari FULL qilinadi!
*      - Agar quroli bo'lmasa (o'lib tirilganda, yangi qo'shilganda yoki komanda almashganda):
*        VIP menyu avtomatik chiqadi!
*      - Istalgan vaqtda /vip yozib menyuni qo'lda ochish ham mumkin.
*
*   3. /help (YORDAM VA BUYRUQLAR):
*      - Serverdagi barcha imkoniyatlar va tugmalar tushuntirilgan qulay menyu.
*/

#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <fun>
#include <engine>
#include <fakemeta>
#include <hamsandwich>

#define PLUGIN  "VIP Menu azaboi"
#define VERSION "15.0"
#define AUTHOR  "azaboi"

#define TIER_VIP      1
#define TIER_GOLD     2
#define TIER_PREMIUM  3

// CS 1.6 Qurol offsetlari (No-recoil & Spray)
const m_iShotsFired = 64
const EXTRAOFFSET_WEAPONS = 4

new Float:g_OldPunch[33][3]
new bool:g_AwpSaved[33]
new g_AwpSavedFlags[33]
new Float:g_AwpSavedVel[33][3]
new Float:g_AwpSavedPevFov[33]
new g_AwpSavedIFov[33]

new g_PlayerTier[33]
new bool:g_HasVipWeapon[33]
new g_PlayerDmgBonus[33]
new g_RespawnCooldown[33]
new bool:g_BotsFrozen = true        // Botlar qotib turishi
new bool:g_EspEnabled[33] = { true, ... } // Azaboi uchun Wallhack (ESP) yoqilgan/o'chirilgan

new g_PremiumMenu, g_GoldMenu, g_VipMenu

// === QUROL SKINLARI ===
new const V_MODEL_VIP_AK[]     = "models/vip_skins/vip/v_ak47.mdl"
new const V_MODEL_VIP_M4[]     = "models/vip_skins/vip/v_m4a1.mdl"
new const V_MODEL_VIP_AWP[]    = "models/vip_skins/vip/v_awp.mdl"
new const V_MODEL_VIP_DEAGLE[] = "models/vip_skins/vip/v_deagle.mdl"

// GOLD CT / TR To'liq Skinlar To'plami (Pandora's Box CT & Amphibious TR)
new const g_GoldWeaponIds[] = {
    CSW_AK47, CSW_AUG, CSW_AWP, CSW_C4, CSW_DEAGLE, CSW_ELITE,
    CSW_FAMAS, CSW_FIVESEVEN, CSW_G3SG1, CSW_GALIL, CSW_GLOCK18,
    CSW_M249, CSW_M3, CSW_M4A1, CSW_MAC10, CSW_MP5NAVY,
    CSW_P228, CSW_P90, CSW_SCOUT, CSW_SG550, CSW_SG552,
    CSW_TMP, CSW_UMP45, CSW_USP, CSW_XM1014
}
new const g_GoldWeaponCtModels[][] = {
    "models/vip_skins/gold/ct/v_ak47.mdl",
    "models/vip_skins/gold/ct/v_aug.mdl",
    "models/vip_skins/gold/ct/v_awp.mdl",
    "models/vip_skins/gold/ct/v_c4.mdl",
    "models/vip_skins/gold/ct/v_deagle.mdl",
    "models/vip_skins/gold/ct/v_elite.mdl",
    "models/vip_skins/gold/ct/v_famas.mdl",
    "models/vip_skins/gold/ct/v_fiveseven.mdl",
    "models/vip_skins/gold/ct/v_g3sg1.mdl",
    "models/vip_skins/gold/ct/v_galil.mdl",
    "models/vip_skins/gold/ct/v_glock18.mdl",
    "models/vip_skins/gold/ct/v_m249.mdl",
    "models/vip_skins/gold/ct/v_m3.mdl",
    "models/vip_skins/gold/ct/v_m4a1.mdl",
    "models/vip_skins/gold/ct/v_mac10.mdl",
    "models/vip_skins/gold/ct/v_mp5.mdl",
    "models/vip_skins/gold/ct/v_p228.mdl",
    "models/vip_skins/gold/ct/v_p90.mdl",
    "models/vip_skins/gold/ct/v_scout.mdl",
    "models/vip_skins/gold/ct/v_sg550.mdl",
    "models/vip_skins/gold/ct/v_sg552.mdl",
    "models/vip_skins/gold/ct/v_tmp.mdl",
    "models/vip_skins/gold/ct/v_ump45.mdl",
    "models/vip_skins/gold/ct/v_usp.mdl",
    "models/vip_skins/gold/ct/v_xm1014.mdl"
}
new const g_GoldWeaponTrModels[][] = {
    "models/vip_skins/gold/tr/v_ak47.mdl",
    "models/vip_skins/gold/tr/v_aug.mdl",
    "models/vip_skins/gold/tr/v_awp.mdl",
    "models/vip_skins/gold/tr/v_c4.mdl",
    "models/vip_skins/gold/tr/v_deagle.mdl",
    "models/vip_skins/gold/tr/v_elite.mdl",
    "models/vip_skins/gold/tr/v_famas.mdl",
    "models/vip_skins/gold/tr/v_fiveseven.mdl",
    "models/vip_skins/gold/tr/v_g3sg1.mdl",
    "models/vip_skins/gold/tr/v_galil.mdl",
    "models/vip_skins/gold/tr/v_glock18.mdl",
    "models/vip_skins/gold/tr/v_m249.mdl",
    "models/vip_skins/gold/tr/v_m3.mdl",
    "models/vip_skins/gold/tr/v_m4a1.mdl",
    "models/vip_skins/gold/tr/v_mac10.mdl",
    "models/vip_skins/gold/tr/v_mp5.mdl",
    "models/vip_skins/gold/tr/v_p228.mdl",
    "models/vip_skins/gold/tr/v_p90.mdl",
    "models/vip_skins/gold/tr/v_scout.mdl",
    "models/vip_skins/gold/tr/v_sg550.mdl",
    "models/vip_skins/gold/tr/v_sg552.mdl",
    "models/vip_skins/gold/tr/v_tmp.mdl",
    "models/vip_skins/gold/tr/v_ump45.mdl",
    "models/vip_skins/gold/tr/v_usp.mdl",
    "models/vip_skins/gold/tr/v_xm1014.mdl"
}
new const V_GOLD_CT_HE[]    = "models/vip_skins/gold/ct/v_hegrenade.mdl"
new const V_GOLD_TR_HE[]    = "models/vip_skins/gold/tr/v_hegrenade.mdl"
new const V_GOLD_CT_FLASH[] = "models/vip_skins/gold/ct/v_flashbang.mdl"
new const V_GOLD_TR_FLASH[] = "models/vip_skins/gold/tr/v_flashbang.mdl"
new const V_GOLD_CT_SMOKE[] = "models/vip_skins/gold/ct/v_smokegrenade.mdl"
new const V_GOLD_TR_SMOKE[] = "models/vip_skins/gold/tr/v_smokegrenade.mdl"

new const V_MODEL_PREM_AK[]     = "models/vip_skins/premium/v_ak47.mdl"
new const V_MODEL_PREM_M4[]     = "models/vip_skins/premium/v_m4a1.mdl"
new const V_MODEL_PREM_AWP[]    = "models/vip_skins/premium/v_awp.mdl"
new const V_MODEL_PREM_DEAGLE[] = "models/vip_skins/premium/v_deagle.mdl"

// === 6 TA PICHOQ SKINLARI ===
new const V_KNIFE_VIP_CT[]  = "models/vip_skins/knives/vip_ct.mdl"      // Hand Wraps
new const V_KNIFE_VIP_TR[]  = "models/vip_skins/knives/vip_tr.mdl"      // Toxicator Knife
new const V_KNIFE_GOLD_CT[] = "models/vip_skins/knives/gold_doppler.mdl"     // Butterfly Doppler
new const V_KNIFE_GOLD_TR[] = "models/vip_skins/knives/gold_doppler.mdl"     // Butterfly Doppler
new const V_KNIFE_PREM_CT[] = "models/vip_skins/knives/prem_ct.mdl"     // Butterfly Knife
new const V_KNIFE_PREM_TR[] = "models/vip_skins/knives/prem_tr.mdl"     // Bowie Knife Fade

#define GRENADE_MOLOTOV 101
#define GRENADE_HEART   102

// === MAXSUS GRANATA MODELLARI VA SOUNDLARI ===
new const V_HEGRENADE[]     = "models/vip_skins/v_hegrenade.mdl"        // Superconductor Sport Gloves HE

// Molotov Cocktail (Smoke slot)
new const V_MODEL_MOLOTOV[] = "models/vip_skins/v_molotov.mdl"
new const P_MODEL_MOLOTOV[] = "models/vip_skins/p_molotov.mdl"
new const W_MODEL_MOLOTOV[] = "models/vip_skins/w_molotov.mdl"
new const SND_MOLOTOV_EXP[]   = "weapons/grenaderad/molotov_explode.wav"
new const SND_MOLOTOV_FIRE[]  = "weapons/grenaderad/molotov_fire_ground.wav"
new const SND_MOLOTOV_HIT[]   = "weapons/grenaderad/molotov_hit.wav"

// Heart Granata (Flashbang slot - Davolovchi Medkit)
new const V_MODEL_HEART[]   = "models/vip_skins/v_heart.mdl"
new const P_MODEL_HEART[]   = "models/vip_skins/p_heart.mdl"
new const W_MODEL_HEART[]   = "models/vip_skins/w_heart.mdl"
new const SND_HEART_DRINK[] = "weapons/heart_drink.wav"
new const SND_HEART_BEAT[]  = "weapons/heart/heart_beat.wav"
new const SND_HEART_DEPLOY[]= "weapons/heart/heart_deploy.wav"
new const SND_HEART_PIN[]   = "weapons/heart/heart_pullpin.wav"

new g_SprFireBall, g_SprFireGround, g_SprHeart, g_SprShockwave, g_SprLaser
new g_SprBloodSpray, g_SprBloodDrop
new g_LastWeapon[33]
new g_FlashCount[33]
new g_SmokeCount[33]
new g_HeartCount[33]
new g_MolotovCount[33]
new g_Slot5Active[33]    // 0 = Normal Slot 4, 1 = Heart (Slot 5), 2 = Molotov (Slot 5)
new g_Slot5Index[33]     // 1 = Heart, 2 = Molotov, 3 = C4
new g_TigerUses[33]      // 1 raundda 2 marta ishlatish
new Float:g_PissCooldown[33]
new Float:g_BaseSpeed[33]
new Float:g_LastSetSpeed[33]
new Array:g_MapList
new g_MapCount = 0

// === MUSIQALAR (ROUND END) ===
new const SND_CT_WIN[]    = "round_end/ct_win.wav"
new const SND_TR_WIN[]    = "round_end/tr_win.wav"

// === KILL SOUNDS (CSO / QUAKE ANNOUNCER) ===
new const SND_FIRSTBLOOD[]   = "azaboi_kills/firstblood.wav"
new const SND_DOUBLEKILL[]   = "azaboi_kills/double_kill.wav"
new const SND_TRIPLEKILL[]   = "azaboi_kills/triple_kill.wav"
new const SND_MULTIKILL[]    = "azaboi_kills/multi_kill.wav"
new const SND_MEGAKILL[]     = "azaboi_kills/mega_kill.wav"
new const SND_MONSTERKILL[]  = "azaboi_kills/monster_kill.wav"
new const SND_RAMPAGE[]      = "azaboi_kills/rampage.wav"
new const SND_GODLIKE[]      = "azaboi_kills/godlike.wav"
new const SND_HEADSHOT[]     = "azaboi_kills/headshot.wav"
new const SND_HUMILIATION[]  = "azaboi_kills/humiliation.wav"

new g_KillStreak[33]
new bool:g_FirstBlood = true

// === HAM RECOIL / SPREAD UCHUN QUROL NOMLARI ===
new const g_WeaponNames[][] = {
    "weapon_ak47", "weapon_m4a1", "weapon_awp", "weapon_deagle",
    "weapon_usp", "weapon_glock18", "weapon_mp5navy", "weapon_m249",
    "weapon_aug", "weapon_sg552", "weapon_famas", "weapon_galil",
    "weapon_scout", "weapon_sg550", "weapon_g3sg1", "weapon_p90",
    "weapon_mac10", "weapon_tmp", "weapon_ump45", "weapon_elite",
    "weapon_fiveseven", "weapon_p228", "weapon_m3", "weapon_xm1014"
}

public plugin_precache()
{
    // Qurollar
    precache_model(V_MODEL_VIP_AK); precache_model(V_MODEL_VIP_M4)
    precache_model(V_MODEL_VIP_AWP); precache_model(V_MODEL_VIP_DEAGLE)
    for (new i = 0; i < sizeof(g_GoldWeaponIds); i++)
    {
        precache_model(g_GoldWeaponCtModels[i])
        precache_model(g_GoldWeaponTrModels[i])
    }
    precache_model(V_GOLD_CT_HE); precache_model(V_GOLD_TR_HE)
    precache_model(V_GOLD_CT_FLASH); precache_model(V_GOLD_TR_FLASH)
    precache_model(V_GOLD_CT_SMOKE); precache_model(V_GOLD_TR_SMOKE)
    precache_model(V_MODEL_PREM_AK); precache_model(V_MODEL_PREM_M4)
    precache_model(V_MODEL_PREM_AWP); precache_model(V_MODEL_PREM_DEAGLE)

    // Pichoqlar
    precache_model(V_KNIFE_VIP_CT); precache_model(V_KNIFE_VIP_TR)
    precache_model(V_KNIFE_GOLD_CT); precache_model(V_KNIFE_GOLD_TR)
    precache_model(V_KNIFE_PREM_CT); precache_model(V_KNIFE_PREM_TR)

    // Granatalar (HE, Molotov, Heart)
    precache_model(V_HEGRENADE)

    precache_model(V_MODEL_MOLOTOV)
    precache_model(P_MODEL_MOLOTOV)
    precache_model(W_MODEL_MOLOTOV)
    precache_sound(SND_MOLOTOV_EXP)
    precache_sound(SND_MOLOTOV_FIRE)
    precache_sound(SND_MOLOTOV_HIT)

    precache_model(V_MODEL_HEART)
    precache_model(P_MODEL_HEART)
    precache_model(W_MODEL_HEART)
    precache_sound(SND_HEART_DRINK)
    precache_sound(SND_HEART_BEAT)
    precache_sound(SND_HEART_DEPLOY)
    precache_sound(SND_HEART_PIN)

    g_SprFireBall   = precache_model("sprites/grenaderad/molotov_fire_ball.spr")
    g_SprFireGround = precache_model("sprites/grenaderad/molotov_fire_ground.spr")
    g_SprHeart      = precache_model("sprites/heart/heart.spr")
    g_SprShockwave  = precache_model("sprites/shockwave.spr")
    g_SprLaser      = precache_model("sprites/laserbeam.spr")
    g_SprBloodSpray = precache_model("sprites/bloodspray.spr")
    g_SprBloodDrop  = precache_model("sprites/blood.spr")

    // Piss modellari va tovushi
    precache_model("models/piss/piss.mdl")
    precache_model("models/piss/piss_puddle1.mdl")
    precache_model("models/piss/piss_puddle2.mdl")
    precache_model("models/piss/piss_puddle3.mdl")
    precache_model("models/piss/piss_puddle4.mdl")
    precache_model("models/piss/piss_puddle5.mdl")
    precache_sound("piss/pissing.wav")

    // Tiger Fury zarbasi (missile) effekti va tovushi
    precache_model("models/ef_m95tiger.mdl")
    precache_sound("m95tiger_tiger.wav")
    precache_sound("weapons/explode3.wav")

    // Personajlar
    precache_model("models/player/putin/putin.mdl")
    precache_model("models/player/cj/cj.mdl")
    precache_model("models/player/rebel/rebel.mdl")
    precache_model("models/player/succubus/succubus.mdl")
    precache_model("models/player/succubus/succubusT.mdl")
    precache_model("models/player/taiga/taiga.mdl")
    precache_model("models/player/taiga/taigaT.mdl")

    // Tovushlar
    precache_sound(SND_CT_WIN)
    precache_sound(SND_TR_WIN)
    precache_sound(SND_FIRSTBLOOD)
    precache_sound(SND_DOUBLEKILL)
    precache_sound(SND_TRIPLEKILL)
    precache_sound(SND_MULTIKILL)
    precache_sound(SND_MEGAKILL)
    precache_sound(SND_MONSTERKILL)
    precache_sound(SND_RAMPAGE)
    precache_sound(SND_GODLIKE)
    precache_sound(SND_HEADSHOT)
    precache_sound(SND_HUMILIATION)
}

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR)

    register_clcmd("say /vip", "cmd_vipmenu")
    register_clcmd("say /vipmenu", "cmd_vipmenu")
    register_clcmd("say /menu", "cmd_adminmenu")
    register_clcmd("say_team /menu", "cmd_adminmenu")
    register_clcmd("say /wh", "cmd_toggle_wallhack")
    register_clcmd("say_team /wh", "cmd_toggle_wallhack")
    register_clcmd("say /esp", "cmd_toggle_wallhack")
    register_clcmd("say_team /esp", "cmd_toggle_wallhack")
    register_clcmd("say /wallhack", "cmd_toggle_wallhack")
    register_clcmd("say_team /wallhack", "cmd_toggle_wallhack")

    // Barcha xaritalar menyusi
    register_clcmd("say /maps", "cmd_mapsmenu")
    register_clcmd("say_team /maps", "cmd_mapsmenu")
    register_clcmd("say /map", "cmd_mapsmenu")
    register_clcmd("say_team /map", "cmd_mapsmenu")
    register_clcmd("maps", "cmd_mapsmenu")

    load_maps_list()

    // POD-Bot buyruqlarini YaPB ga yo'naltirish (Barcha kartalarda ishlashi uchun)
    register_srvcmd("pb", "cmd_pb_alias")
    register_concmd("pb", "cmd_pb_alias")

    // Yordam menyusi buyruqlari
    register_clcmd("say /help", "cmd_helpmenu")
    register_clcmd("say_team /help", "cmd_helpmenu")
    register_clcmd("say /yordam", "cmd_helpmenu")
    register_clcmd("say_team /yordam", "cmd_helpmenu")

    register_event("DeathMsg", "event_death", "a")
    register_logevent("event_round_start", 2, "1=Round_Start")

    // Raund g'oliblik musiqasi
    register_event("SendAudio", "event_audio_ct_win", "a", "2=%!MRAD_ctwin")
    register_event("SendAudio", "event_audio_tr_win", "a", "2=%!MRAD_terwin")
    register_message(get_user_msgid("SendAudio"), "msg_SendAudio")
    register_think("fake_corpse", "fw_CorpseThink")

    RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage")
    RegisterHam(Ham_TraceAttack, "player", "fw_TraceAttack_Post", 1)
    RegisterHam(Ham_Spawn, "player", "fw_PlayerSpawn_Post", 1)

    // Qurol otish (VIP uchun No-Recoil & Zero Spread; Gold/Prem uchun -30% Recoil & Spray)
    for (new i = 0; i < sizeof(g_WeaponNames); i++)
    {
        RegisterHam(Ham_Weapon_PrimaryAttack, g_WeaponNames[i], "fw_PrimaryAttack_Pre", 0)
        RegisterHam(Ham_Weapon_PrimaryAttack, g_WeaponNames[i], "fw_PrimaryAttack_Post", 1)
    }

    register_clcmd("slot1", "cmd_slot_normal")
    register_clcmd("slot2", "cmd_slot_normal")
    register_clcmd("slot3", "cmd_slot_normal")
    register_clcmd("slot4", "cmd_slot_normal")
    register_clcmd("slot5", "cmd_slot5_press")
    register_clcmd("slot5_menu", "cmd_slot5_press")
    register_clcmd("weapon_c4", "cmd_slot5_press")
    register_clcmd("say /5", "cmd_slot5_press")
    register_clcmd("say_team /5", "cmd_slot5_press")
    register_clcmd("say /slot5", "cmd_slot5_press")
    register_clcmd("say_team /slot5", "cmd_slot5_press")

    // VIP Qurol reload va katta magazin (AK: 40/240, M4: 35/240)
    RegisterHam(Ham_Weapon_Reload, "weapon_ak47", "fw_Weapon_Reload_Pre", 0)
    RegisterHam(Ham_Weapon_Reload, "weapon_ak47", "fw_Weapon_Reload_Post", 1)
    RegisterHam(Ham_Weapon_Reload, "weapon_m4a1", "fw_Weapon_Reload_Pre", 0)
    RegisterHam(Ham_Weapon_Reload, "weapon_m4a1", "fw_Weapon_Reload_Post", 1)

    RegisterHam(Ham_Item_PostFrame, "weapon_ak47", "fw_Item_PostFrame_Pre", 0)
    RegisterHam(Ham_Item_PostFrame, "weapon_m4a1", "fw_Item_PostFrame_Pre", 0)

    // Piss buyruqlari
    register_clcmd("say /piss", "cmd_piss")
    register_clcmd("say_team /piss", "cmd_piss")
    register_clcmd("piss", "cmd_piss")

    // Tiger AWP buyruqlari
    register_clcmd("say /tiger", "cmd_tiger")
    register_clcmd("say_team /tiger", "cmd_tiger")
    register_clcmd("tiger", "cmd_tiger")

    register_event("CurWeapon", "event_CurWeapon", "be", "1=1")
    register_forward(FM_PlayerPreThink, "fw_PlayerPreThink")
    register_forward(FM_SetModel, "fw_SetModel_Grenades")
    RegisterHam(Ham_Think, "grenade", "fw_GrenadeThink")
    RegisterHam(Ham_Touch, "grenade", "fw_GrenadeTouch")
    register_think("molotov_fire", "fw_MolotovFireThink")
    register_think("piss_stream", "fw_PissStreamThink")
    register_think("piss_puddle", "fw_PissPuddleThink")
    register_think("tiger_missile", "fw_TigerMissileThink")

    register_event("Money", "event_money", "be")
    server_cmd("mp_freezetime 0")
    server_cmd("mp_autoteambalance 0")
    server_cmd("mp_limitteams 0")
    server_cmd("sv_maxspeed 500")
    server_cmd("gl_monolights 311; gamma 9999; brightness 9999")

    // Azaboi VIP uchun dushmanlarni textura ortidan ko'rish (ESP Wallhack - 10Hz aniq rejim)
    set_task(0.1, "task_esp_wallhack", 0, _, _, "b")

    create_sub_menus()
}

// ===== RECOIL VA SPRAY BOSHQARUVI =====
public fw_PrimaryAttack_Pre(weapon)
{
    if (!pev_valid(weapon)) return HAM_IGNORED

    new id = pev(weapon, pev_owner)
    if (!is_user_alive(id)) return HAM_IGNORED

    // Otishdan oldingi punchangle burchagini saqlab qolamiz
    pev(id, pev_punchangle, g_OldPunch[id])

    // Barcha AWP lar (VIP ham, oddiy ham) 100% bir nuqtaga lazerdek otishi uchun (Zero Spread)
    if (cs_get_weapon_id(weapon) == CSW_AWP)
    {
        g_AwpSavedFlags[id] = pev(id, pev_flags)
        pev(id, pev_velocity, g_AwpSavedVel[id])
        pev(id, pev_fov, g_AwpSavedPevFov[id])
        g_AwpSavedIFov[id] = get_pdata_int(id, 363, 5)
        g_AwpSaved[id] = true

        new Float:zero[3] = { 0.0, 0.0, 0.0 }
        set_pev(id, pev_flags, g_AwpSavedFlags[id] | FL_ONGROUND | FL_DUCKING)
        set_pev(id, pev_velocity, zero)
        set_pev(id, pev_punchangle, zero)
        set_pev(id, pev_fov, 40.0)
        set_pdata_int(id, 363, 40, 5)
        set_pdata_int(weapon, m_iShotsFired, 0, EXTRAOFFSET_WEAPONS)
        return HAM_IGNORED
    }

    // 1. VIP NABOR (azaboi): 100% Zero Spread (Nuqtaga lazerdek uchadi)
    if (g_PlayerTier[id] == TIER_VIP)
    {
        set_pdata_int(weapon, m_iShotsFired, 0, EXTRAOFFSET_WEAPONS)
    }
    // 2. PREMIUM VA GOLD NABOR: Spray 30% yaxshiroq va zichroq (shots fired 30% kamaytirilgan)
    else if (g_PlayerTier[id] == TIER_GOLD || g_PlayerTier[id] == TIER_PREMIUM)
    {
        new shots = get_pdata_int(weapon, m_iShotsFired, EXTRAOFFSET_WEAPONS)
        if (shots > 1)
        {
            set_pdata_int(weapon, m_iShotsFired, floatround(float(shots) * 0.70), EXTRAOFFSET_WEAPONS)
        }
    }

    return HAM_IGNORED
}

public fw_PrimaryAttack_Post(weapon)
{
    if (!pev_valid(weapon)) return HAM_IGNORED

    new id = pev(weapon, pev_owner)
    if (!is_user_alive(id)) return HAM_IGNORED

    if (g_AwpSaved[id])
    {
        g_AwpSaved[id] = false
        set_pev(id, pev_flags, g_AwpSavedFlags[id])
        set_pev(id, pev_velocity, g_AwpSavedVel[id])
        set_pev(id, pev_fov, g_AwpSavedPevFov[id])
        set_pdata_int(id, 363, g_AwpSavedIFov[id], 5)
    }

    // 1. VIP NABOR (azaboi): 100% No Recoil (Umuman tepmaydi)
    if (g_PlayerTier[id] == TIER_VIP)
    {
        new Float:zero_punch[3] = { 0.0, 0.0, 0.0 }
        set_pev(id, pev_punchangle, zero_punch)
    }
    // 2. PREMIUM VA GOLD NABOR: 30% kamaytirilgan tepish (eskidan 30% yaxshiroq ushlanadi)
    else if (g_PlayerTier[id] == TIER_GOLD || g_PlayerTier[id] == TIER_PREMIUM)
    {
        new Float:new_punch[3], Float:final_punch[3]
        pev(id, pev_punchangle, new_punch)

        final_punch[0] = g_OldPunch[id][0] + (new_punch[0] - g_OldPunch[id][0]) * 0.70
        final_punch[1] = g_OldPunch[id][1] + (new_punch[1] - g_OldPunch[id][1]) * 0.70
        final_punch[2] = g_OldPunch[id][2] + (new_punch[2] - g_OldPunch[id][2]) * 0.70

        set_pev(id, pev_punchangle, final_punch)
    }

    return HAM_IGNORED
}

public create_sub_menus()
{
    g_PremiumMenu = menu_create("\r[\g+10%% Dmg \d| \y-30%% Recoil\r] \wPREMIUM", "premium_menu_handler")
    menu_additem(g_PremiumMenu, "\g>> \wAK47 \r[Kimono] \y[40/240 o'q]", "1")
    menu_additem(g_PremiumMenu, "\g>> \wM4A1 \r[Kimono] \y[35/240 o'q]", "2")
    menu_additem(g_PremiumMenu, "\g>> \wAWP  \r[Kimono] \y[10/30 o'q]", "3")
    menu_setprop(g_PremiumMenu, MPROP_EXITNAME, "\wOrqaga")

    g_GoldMenu = menu_create("\y[\g+10%% Dmg \d| \y-30%% Recoil\y] \wGOLD", "gold_menu_handler")
    menu_additem(g_GoldMenu, "\g>> \wAK47 \y[Attack] \y[40/240 o'q]", "1")
    menu_additem(g_GoldMenu, "\g>> \wM4A1 \y[Attack] \y[35/240 o'q]", "2")
    menu_additem(g_GoldMenu, "\g>> \wAWP  \y[Attack] \y[10/30 o'q]", "3")
    menu_setprop(g_GoldMenu, MPROP_EXITNAME, "\wOrqaga")

    g_VipMenu = menu_create("\g[\rAZABOI VIP\g] \w100%% No-Recoil + Zero Spread", "vip_menu_handler")
    menu_additem(g_VipMenu, "\g>> \wAK47 \g[Toxicator] \r[40/240 o'q | Lazer]", "1")
    menu_additem(g_VipMenu, "\g>> \wM4A1 \g[Toxicator] \r[35/240 o'q | Lazer]", "2")
    menu_additem(g_VipMenu, "\g>> \wAWP  \g[Toxicator] \r[10/30 o'q | Lazer]", "3")
    menu_setprop(g_VipMenu, MPROP_EXITNAME, "\wOrqaga")
}

show_main_menu(id)
{
    if (is_user_alive(id) && g_HasVipWeapon[id] && user_has_primary(id))
    {
        // Qo'lda VIP qurol bor payt menyu chiqmasin, faqat magazin va zapas to'ldirilsin!
        refill_all_ammo(id)
        return
    }

    if (!is_user_bot(id))
    {
        client_cmd(id, "bind 5 slot5_menu")
        apply_bright_cvars(id)
    }

    new title[128], item1[128]
    formatex(title, charsmax(title), "\r[\gVIPMENU\r] \wAZABOI SERVER")
    new menu = menu_create(title, "main_menu_handler")

    if (!is_user_alive(id))
    {
        if (g_RespawnCooldown[id] == 0)
            formatex(item1, charsmax(item1), "\w[\r1. Tirilish\w] \g(Mavjud! Bosib tiriling)")
        else
            formatex(item1, charsmax(item1), "\d[1. Tirilish] \r(Kuting: %d raund)", g_RespawnCooldown[id])
    }
    else
    {
        formatex(item1, charsmax(item1), "\d[1. Tirilish] \d(Faqat o'lganda)")
    }

    menu_additem(menu, item1, "1")
    menu_additem(menu, "\r>> \wPremium \rNabor \d[\g+10%% Dmg \d| \y-30%% Recoil\d]", "2")
    menu_additem(menu, "\y>> \wGOLD \yNabor \d[\g+10%% Dmg \d| \y-30%% Recoil\d]", "3")

    // Faqat Server Egasi (azaboi) uchun VIP Nabor chiqadi!
    if (get_user_flags(id) & ADMIN_KICK)
    {
        menu_additem(menu, "\g>> \wVIP \gNabor \r[AZABOI] \d[\y100%% No-Recoil\d]", "4")

        new whOption[128]
        if (g_EspEnabled[id])
            formatex(whOption, charsmax(whOption), "\y>> \wWallhack (ESP): \g[YOQILGAN] \d(O'chirish)")
        else
            formatex(whOption, charsmax(whOption), "\y>> \wWallhack (ESP): \r[O'CHIRILGAN] \d(Yoqish)")
        menu_additem(menu, whOption, "6")
    }

    // Yordam menyusi
    menu_additem(menu, "\y>> \wYordam va Buyruqlar \r[/help]", "5")

    menu_setprop(menu, MPROP_EXITNAME, "\wChiqish")

    menu_display(id, menu, 0)
}

// ===== BOTLAR QOTISHI VA HARAKAT =====
public fw_PlayerPreThink(id)
{
    if (!is_user_alive(id)) return FMRES_IGNORED

    // Botlar tekshiruvi: Joyida qotib turadi, o'q otmaydi
    if (is_user_bot(id) && g_BotsFrozen)
    {
        set_pev(id, pev_flags, pev(id, pev_flags) | FL_FROZEN)
        set_pev(id, pev_button, 0)
        set_pev(id, pev_oldbuttons, 0)
        new Float:zero[3] = {0.0, 0.0, 0.0}
        set_pev(id, pev_velocity, zero)
        return FMRES_HANDLED
    }

    // Personaj yurish tezligi: oddiy holatda +20%, sakrab E (IN_USE) bosilganda +30% (statik holatga nisbatan)
    new Float:cur_speed
    pev(id, pev_maxspeed, cur_speed)
    if (cur_speed > 1.0)
    {
        if (floatabs(cur_speed - g_LastSetSpeed[id]) > 0.5)
        {
            g_BaseSpeed[id] = cur_speed
        }

        if (g_BaseSpeed[id] > 1.0)
        {
            new flags = pev(id, pev_flags)
            new buttons = pev(id, pev_button)
            new bool:air_use = (!(flags & FL_ONGROUND) && (buttons & IN_USE))
            new Float:target_speed = g_BaseSpeed[id] * (air_use ? 1.30 : 1.20)

            if (floatabs(cur_speed - target_speed) > 0.5)
            {
                set_pev(id, pev_maxspeed, target_speed)
            }
            g_LastSetSpeed[id] = target_speed

            if (air_use && (buttons & (IN_FORWARD | IN_BACK)))
            {
                new Float:v_angle[3], Float:fwd[3], Float:right[3], Float:up[3]
                pev(id, pev_v_angle, v_angle)
                v_angle[0] = 0.0
                engfunc(EngFunc_AngleVectors, v_angle, fwd, right, up)

                new Float:dir[3]
                if (buttons & IN_FORWARD)   { dir[0] += fwd[0];   dir[1] += fwd[1]; }
                if (buttons & IN_BACK)      { dir[0] -= fwd[0];   dir[1] -= fwd[1]; }

                new Float:len = floatsqroot(dir[0] * dir[0] + dir[1] * dir[1])
                if (len > 0.001)
                {
                    new Float:vel[3]
                    pev(id, pev_velocity, vel)
                    vel[0] = (dir[0] / len) * target_speed
                    vel[1] = (dir[1] / len) * target_speed
                    set_pev(id, pev_velocity, vel)
                }
            }
        }
    }

    return FMRES_IGNORED
}

// ===== HAR QAYSI QUROL UCHUN SKINNI ALMASHTIRISH =====
public event_CurWeapon(id)
{
    if (!is_user_alive(id)) return

    // Qo'lda VIP qurol turganda VIP menyu yopilsin
    if (g_HasVipWeapon[id] && user_has_primary(id))
    {
        menu_cancel(id)
    }

    new wpn = read_data(2)

    // HE Granata (GOLD uchun CT/TR alohida, boshqalar uchun Superconductor)
    if (wpn == CSW_HEGRENADE)
    {
        if (g_PlayerTier[id] == TIER_GOLD)
        {
            if (cs_get_user_team(id) == CS_TEAM_CT) set_pev(id, pev_viewmodel2, V_GOLD_CT_HE)
            else set_pev(id, pev_viewmodel2, V_GOLD_TR_HE)
        }
        else
        {
            set_pev(id, pev_viewmodel2, V_HEGRENADE)
        }
        g_LastWeapon[id] = wpn
        return
    }

    // Molotov Kokteyli (5-slot) YOKI Standart Smoke (4-slot)
    if (wpn == CSW_SMOKEGRENADE)
    {
        new bpSmoke = cs_get_user_bpammo(id, CSW_SMOKEGRENADE)
        if (bpSmoke > g_SmokeCount[id] + g_MolotovCount[id])
            g_SmokeCount[id] = bpSmoke - g_MolotovCount[id]

        if (g_Slot5Active[id] == 2) // 5-slot: Molotov
        {
            set_pev(id, pev_viewmodel2, V_MODEL_MOLOTOV)
            set_pev(id, pev_weaponmodel2, P_MODEL_MOLOTOV)
            if (g_LastWeapon[id] != wpn)
            {
                set_hudmessage(255, 140, 0, -1.0, 0.72, 0, 0.1, 1.5, 0.05, 0.1, 2)
                show_hudmessage(id, "[5-SLOT: MOLOTOV KOKTEYLI]^nYerda 6 soniyalik olov maydoni hosil qiladi! (Mavjud: %d)", g_MolotovCount[id])
            }
        }
        else // 4-slot: Standart Tutun Granata
        {
            if (g_SmokeCount[id] <= 0)
            {
                if (user_has_weapon(id, CSW_HEGRENADE))
                    engclient_cmd(id, "weapon_hegrenade")
                else if (user_has_weapon(id, CSW_FLASHBANG) && g_FlashCount[id] > 0)
                    engclient_cmd(id, "weapon_flashbang")
                return
            }

            if (g_PlayerTier[id] == TIER_GOLD)
            {
                if (cs_get_user_team(id) == CS_TEAM_CT) set_pev(id, pev_viewmodel2, V_GOLD_CT_SMOKE)
                else set_pev(id, pev_viewmodel2, V_GOLD_TR_SMOKE)
            }
            else
            {
                set_pev(id, pev_viewmodel2, "models/v_smokegrenade.mdl")
            }
            set_pev(id, pev_weaponmodel2, "models/p_smokegrenade.mdl")
        }
        g_LastWeapon[id] = wpn
        return
    }

    // Heart Granata (5-slot) YOKI Standart Flashbang (4-slot)
    if (wpn == CSW_FLASHBANG)
    {
        new bpFlash = cs_get_user_bpammo(id, CSW_FLASHBANG)
        if (bpFlash > g_FlashCount[id] + g_HeartCount[id])
            g_FlashCount[id] = bpFlash - g_HeartCount[id]

        if (g_Slot5Active[id] == 1) // 5-slot: Heart
        {
            set_pev(id, pev_viewmodel2, V_MODEL_HEART)
            set_pev(id, pev_weaponmodel2, P_MODEL_HEART)
            if (g_LastWeapon[id] != wpn)
            {
                emit_sound(id, CHAN_ITEM, SND_HEART_DEPLOY, 0.7, ATTN_NORM, 0, PITCH_NORM)
                set_hudmessage(50, 255, 120, -1.0, 0.72, 0, 0.1, 1.5, 0.05, 0.1, 2)
                show_hudmessage(id, "[5-SLOT: HEART GRENADE - DAVOLOVCHI]^nOtilsa jamoadoshlar va sizga +50 HP beradi! (Mavjud: %d)", g_HeartCount[id])
            }
        }
        else // 4-slot: Standart Flashbang
        {
            if (g_FlashCount[id] <= 0)
            {
                if (user_has_weapon(id, CSW_HEGRENADE))
                    engclient_cmd(id, "weapon_hegrenade")
                else if (user_has_weapon(id, CSW_SMOKEGRENADE) && g_SmokeCount[id] > 0)
                    engclient_cmd(id, "weapon_smokegrenade")
                return
            }

            if (g_PlayerTier[id] == TIER_GOLD)
            {
                if (cs_get_user_team(id) == CS_TEAM_CT) set_pev(id, pev_viewmodel2, V_GOLD_CT_FLASH)
                else set_pev(id, pev_viewmodel2, V_GOLD_TR_FLASH)
            }
            else
            {
                set_pev(id, pev_viewmodel2, "models/v_flashbang.mdl")
            }
            set_pev(id, pev_weaponmodel2, "models/p_flashbang.mdl")
        }
        g_LastWeapon[id] = wpn
        return
    }

    g_LastWeapon[id] = wpn

    new tier = g_PlayerTier[id]
    if (tier <= 0) return

    new CsTeams:team = cs_get_user_team(id)

    // Pichoqlar (CT va TR alohida!)
    if (wpn == CSW_KNIFE)
    {
        switch(tier)
        {
            case TIER_VIP:
            {
                if (team == CS_TEAM_CT) set_pev(id, pev_viewmodel2, V_KNIFE_VIP_CT)
                else set_pev(id, pev_viewmodel2, V_KNIFE_VIP_TR)
            }
            case TIER_GOLD:
            {
                if (team == CS_TEAM_CT) set_pev(id, pev_viewmodel2, V_KNIFE_GOLD_CT)
                else set_pev(id, pev_viewmodel2, V_KNIFE_GOLD_TR)
            }
            case TIER_PREMIUM:
            {
                if (team == CS_TEAM_CT) set_pev(id, pev_viewmodel2, V_KNIFE_PREM_CT)
                else set_pev(id, pev_viewmodel2, V_KNIFE_PREM_TR)
            }
        }
        return
    }

    // O'qotar Qurollar
    switch(tier)
    {
        case TIER_VIP:
        {
            if (wpn == CSW_AK47) set_pev(id, pev_viewmodel2, V_MODEL_VIP_AK)
            else if (wpn == CSW_M4A1) set_pev(id, pev_viewmodel2, V_MODEL_VIP_M4)
            else if (wpn == CSW_AWP) set_pev(id, pev_viewmodel2, V_MODEL_VIP_AWP)
            else if (wpn == CSW_DEAGLE) set_pev(id, pev_viewmodel2, V_MODEL_VIP_DEAGLE)
        }
        case TIER_GOLD:
        {
            for (new i = 0; i < sizeof(g_GoldWeaponIds); i++)
            {
                if (wpn == g_GoldWeaponIds[i])
                {
                    if (team == CS_TEAM_CT) set_pev(id, pev_viewmodel2, g_GoldWeaponCtModels[i])
                    else set_pev(id, pev_viewmodel2, g_GoldWeaponTrModels[i])
                    break
                }
            }
        }
        case TIER_PREMIUM:
        {
            if (wpn == CSW_AK47) set_pev(id, pev_viewmodel2, V_MODEL_PREM_AK)
            else if (wpn == CSW_M4A1) set_pev(id, pev_viewmodel2, V_MODEL_PREM_M4)
            else if (wpn == CSW_AWP) set_pev(id, pev_viewmodel2, V_MODEL_PREM_AWP)
            else if (wpn == CSW_DEAGLE) set_pev(id, pev_viewmodel2, V_MODEL_PREM_DEAGLE)
        }
    }
}

// ===== ASOSIY QUROL BORLIGINI TEKSHIRISH (AK, M4, AWP VA H.K.) =====
bool:user_has_primary(id)
{
    if (!is_user_alive(id)) return false

    new weapons[32], num
    get_user_weapons(id, weapons, num)
    for (new i = 0; i < num; i++)
    {
        switch(weapons[i])
        {
            case CSW_AK47, CSW_M4A1, CSW_AWP, CSW_SCOUT, CSW_XM1014,
                 CSW_MAC10, CSW_AUG, CSW_UMP45, CSW_SG550, CSW_GALIL,
                 CSW_FAMAS, CSW_MP5NAVY, CSW_M249, CSW_M3, CSW_TMP,
                 CSW_G3SG1, CSW_SG552, CSW_P90:
            {
                return true
            }
        }
    }
    return false
}

// ===== O'YINCHI ENTITY SIDAN QUROL ENTITY SINI TOPISH =====
stock fm_find_weapon_ent(id, const classname[])
{
    new ent = -1
    while ((ent = engfunc(EngFunc_FindEntityByString, ent, "classname", classname)) > 0)
    {
        if (pev(ent, pev_owner) == id)
            return ent
    }
    return 0
}

// ===== QUROLNING MAGAZININI (CLIP) VA ZAPASINI (BPAMMO) 100% TO'LIQ QILISH =====
stock refill_weapon(id, const classname[], wpn_id, max_clip, max_bp)
{
    if (user_has_weapon(id, wpn_id))
    {
        // 1. Zapas o'qlarni full qilish
        cs_set_user_bpammo(id, wpn_id, max_bp)

        // 2. Magazindagi o'qlarni (masalan 12 ta qolgan bo'lsa) ham to'liq full qilish!
        new ent = fm_find_weapon_ent(id, classname)
        if (pev_valid(ent))
        {
            cs_set_weapon_ammo(ent, max_clip)
        }
    }
}

// ===== BARCHA QUROLLARNI MAGAZIN VA ZAPASINI TO'LIQ (FULL) QILISH =====
refill_all_ammo(id)
{
    if (!is_user_alive(id)) return

    // Barcha o'qotar qurollar (Clip to'liq magazin + BpAmmo to'liq zapas)
    if (g_PlayerTier[id] > 0)
    {
        refill_weapon(id, "weapon_ak47", CSW_AK47, 40, 240)
        refill_weapon(id, "weapon_m4a1", CSW_M4A1, 35, 240)
        refill_weapon(id, "weapon_awp", CSW_AWP, 10, 30)
    }
    else
    {
        refill_weapon(id, "weapon_ak47", CSW_AK47, 30, 90)
        refill_weapon(id, "weapon_m4a1", CSW_M4A1, 30, 90)
        refill_weapon(id, "weapon_awp", CSW_AWP, 10, 30)
    }
    refill_weapon(id, "weapon_deagle", CSW_DEAGLE, 7, 35)
    refill_weapon(id, "weapon_usp", CSW_USP, 12, 100)
    refill_weapon(id, "weapon_glock18", CSW_GLOCK18, 20, 120)
    refill_weapon(id, "weapon_mp5navy", CSW_MP5NAVY, 30, 120)
    refill_weapon(id, "weapon_famas", CSW_FAMAS, 25, 90)
    refill_weapon(id, "weapon_galil", CSW_GALIL, 35, 90)
    refill_weapon(id, "weapon_aug", CSW_AUG, 30, 90)
    refill_weapon(id, "weapon_sg552", CSW_SG552, 30, 90)
    refill_weapon(id, "weapon_scout", CSW_SCOUT, 10, 90)
    refill_weapon(id, "weapon_m249", CSW_M249, 100, 200)
    refill_weapon(id, "weapon_xm1014", CSW_XM1014, 7, 32)
    refill_weapon(id, "weapon_m3", CSW_M3, 8, 32)
    refill_weapon(id, "weapon_p90", CSW_P90, 50, 100)
    refill_weapon(id, "weapon_ump45", CSW_UMP45, 25, 100)
    refill_weapon(id, "weapon_mac10", CSW_MAC10, 30, 100)
    refill_weapon(id, "weapon_tmp", CSW_TMP, 30, 100)
    refill_weapon(id, "weapon_elite", CSW_ELITE, 30, 120)
    refill_weapon(id, "weapon_fiveseven", CSW_FIVESEVEN, 20, 100)
    refill_weapon(id, "weapon_p228", CSW_P228, 13, 52)
    refill_weapon(id, "weapon_g3sg1", CSW_G3SG1, 20, 90)
    refill_weapon(id, "weapon_sg550", CSW_SG550, 30, 90)

    // Granatalar va bronya ham to'ldiriladi
    if (!user_has_weapon(id, CSW_HEGRENADE)) give_item(id, "weapon_hegrenade")
    if (!user_has_weapon(id, CSW_FLASHBANG)) give_item(id, "weapon_flashbang")
    if (!user_has_weapon(id, CSW_SMOKEGRENADE)) give_item(id, "weapon_smokegrenade")
    cs_set_user_armor(id, 100, CS_ARMOR_VESTHELM)

    g_FlashCount[id] = 2    // 4-slot Standart Flashbang
    g_SmokeCount[id] = 1    // 4-slot Standart Smoke
    g_HeartCount[id] = 1    // 5-slot Heart Grenade (+50 HP Shifo)
    g_MolotovCount[id] = 1  // 5-slot Molotov Cocktail (Olov)

    cs_set_user_bpammo(id, CSW_FLASHBANG, 3)
    cs_set_user_bpammo(id, CSW_SMOKEGRENADE, 2)

    // Xabar
    set_hudmessage(0, 200, 255, -1.0, 0.75, 0, 0.1, 2.5, 0.05, 0.2, 2)
    show_hudmessage(id, ">> QUROL MAVJUD <<^nMagazin va barcha o'qlar FULL qilindi!")
    client_print(id, print_chat, "[VIP] Qo'lingizdagi qurol magazini va barcha zaxira o'qlaringiz to'ldirildi (FULL)!")
}

// ===== SPAWN =====
public fw_PlayerSpawn_Post(id)
{
    if (!is_user_alive(id)) return

    g_TigerUses[id] = 0

    if (!is_user_bot(id))
    {
        client_cmd(id, "bind 5 slot5_menu")
        apply_bright_cvars(id)
    }

    cs_set_user_money(id, 16000, 1)
    set_task(1.0, "task_check_spawn_weapons", id)
}

public task_check_spawn_weapons(id)
{
    if (!is_user_alive(id)) return

    // Agar qo'lida VIP qurol bo'lsa -> Menyu chiqmaydi, faqat magazin va o'qlari to'liq (FULL) qilib beriladi!
    if (g_HasVipWeapon[id] && user_has_primary(id))
    {
        refill_all_ammo(id)
    }
    else
    {
        // VIP quroli yo'q paytda (qurol beradigan kartalarda ham) -> VIP Menyu chiqadi!
        show_main_menu(id)
    }
}

public cmd_vipmenu(id)
{
    show_main_menu(id)
    return PLUGIN_HANDLED
}

public cmd_pb_alias(id)
{
    new arg1[32], arg2[32], arg3[32]
    read_argv(1, arg1, charsmax(arg1))
    read_argv(2, arg2, charsmax(arg2))
    read_argv(3, arg3, charsmax(arg3))

    if (equal(arg1, "add"))
    {
        if (equal(arg3, "2"))
            server_cmd("yb add 4 0 2")
        else if (equal(arg3, "1"))
            server_cmd("yb add 4 0 1")
        else
            server_cmd("yb add")
        return PLUGIN_HANDLED
    }
    else if (equal(arg1, "removebots") || equal(arg1, "killbots"))
    {
        server_cmd("yb kickall")
        return PLUGIN_HANDLED
    }
    return PLUGIN_CONTINUE
}

public cmd_toggle_wallhack(id)
{
    if (!(get_user_flags(id) & ADMIN_KICK))
        return PLUGIN_CONTINUE

    g_EspEnabled[id] = !g_EspEnabled[id]

    if (g_EspEnabled[id])
    {
        client_print(id, print_chat, "[WALLHACK] Wallhack (ESP) YOQILDI! (Dushmanlar devor ortidan ko'rinadi)")
        set_hudmessage(50, 255, 100, -1.0, 0.65, 0, 0.1, 2.0, 0.05, 0.1, 2)
        show_hudmessage(id, ">>> WALLHACK (ESP) YOQILDI <<<")
    }
    else
    {
        client_print(id, print_chat, "[WALLHACK] Wallhack (ESP) O'CHIRILDI!")
        set_hudmessage(255, 50, 50, -1.0, 0.65, 0, 0.1, 2.0, 0.05, 0.1, 2)
        show_hudmessage(id, ">>> WALLHACK (ESP) O'CHIRILDI <<<")
    }

    return PLUGIN_HANDLED
}

public load_maps_list()
{
    if (g_MapList)
    {
        ArrayClear(g_MapList)
    }
    else
    {
        g_MapList = ArrayCreate(64, 32)
    }
    g_MapCount = 0

    new configsDir[128], filePath[192]
    get_configsdir(configsDir, charsmax(configsDir))
    formatex(filePath, charsmax(filePath), "%s/maps.ini", configsDir)

    if (file_exists(filePath))
    {
        new f = fopen(filePath, "rt")
        if (f)
        {
            new line[128], mapName[64]
            while (!feof(f))
            {
                fgets(f, line, charsmax(line))
                trim(line)

                if (!line[0] || line[0] == ';' || (line[0] == '/' && line[1] == '/'))
                    continue

                parse(line, mapName, charsmax(mapName))
                trim(mapName)

                if (mapName[0] && is_map_valid(mapName))
                {
                    ArrayPushString(g_MapList, mapName)
                    g_MapCount++
                }
            }
            fclose(f)
        }
    }

    if (g_MapCount == 0)
    {
        new const defaultMaps[][] = {
            "de_dust2", "de_dust2_2x2", "de_dust2_2x2_xmas", "awp_india", "awp_lego_2",
            "aim_headshot", "aim_map", "aim_pistols", "$2000$", "fy_snow", "fy_pool_day",
            "de_inferno", "de_nuke", "de_train", "cs_assault", "cs_militia", "cs_italy"
        }
        for (new i = 0; i < sizeof(defaultMaps); i++)
        {
            if (is_map_valid(defaultMaps[i]))
            {
                ArrayPushString(g_MapList, defaultMaps[i])
                g_MapCount++
            }
        }
    }
}

public cmd_mapsmenu(id)
{
    if (!(get_user_flags(id) & ADMIN_KICK))
    {
        client_print(id, print_chat, "[ADMIN] Sizda admin huquqi yo'q!")
        return PLUGIN_HANDLED
    }

    if (g_MapCount == 0)
    {
        load_maps_list()
    }

    new title[128]
    formatex(title, charsmax(title), "\r[XARITALAR] \gBarcha Kartalar \d(\y%d ta map\d)", g_MapCount)
    new menu = menu_create(title, "maps_menu_handler")

    new mapName[64]
    for (new i = 0; i < g_MapCount; i++)
    {
        ArrayGetString(g_MapList, i, mapName, charsmax(mapName))
        menu_additem(menu, mapName, mapName)
    }

    menu_setprop(menu, MPROP_BACKNAME, "\yOrqaga")
    menu_setprop(menu, MPROP_NEXTNAME, "\yKeyingisi")
    menu_setprop(menu, MPROP_EXITNAME, "\wChiqish")
    menu_setprop(menu, MPROP_PERPAGE, 7)

    menu_display(id, menu, 0)
    return PLUGIN_HANDLED
}

public maps_menu_handler(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu)
        return PLUGIN_HANDLED
    }

    new mapName[64], dummy[6], access, callback
    menu_item_getinfo(menu, item, access, mapName, charsmax(mapName), dummy, charsmax(dummy), callback)
    menu_destroy(menu)

    if (mapName[0])
    {
        new name[32]
        get_user_name(id, name, charsmax(name))
        client_print(0, print_chat, "[ADMIN] %s xaritani '%s' ga o'zgartirdi!", name, mapName)
        set_hudmessage(255, 140, 0, -1.0, 0.25, 1, 0.1, 3.0, 0.1, 0.2)
        show_hudmessage(0, ">>> XARITA O'ZGARMOQDA: %s <<<", mapName)

        new cmd[128]
        formatex(cmd, charsmax(cmd), "changelevel %s", mapName)
        server_cmd(cmd)
    }
    return PLUGIN_HANDLED
}

public cmd_adminmenu(id)
{
    if (!(get_user_flags(id) & ADMIN_KICK))
    {
        client_print(id, print_chat, "[ADMIN] Sizda admin huquqi yo'q!")
        return PLUGIN_HANDLED
    }

    if (g_MapCount == 0)
    {
        load_maps_list()
    }

    new menu = menu_create("\r[ADMIN] \gAzaboi Boshqaruv", "admin_menu_handler")

    menu_additem(menu, "\r>> \wRaundni Qayta Boshlash \r[RESTART 1s]", "1")
    menu_additem(menu, "\g>> \wBot qo'shish \r[CT]", "2")
    menu_additem(menu, "\g>> \wBot qo'shish \r[TR]", "3")
    menu_additem(menu, "\g>> \wBarcha Botlarni \ro'chirish", "4")

    new botItem[128]
    if (g_BotsFrozen)
        formatex(botItem, charsmax(botItem), "\y>> \wBotlar Harakati: \r[QOTIRILGAN]")
    else
        formatex(botItem, charsmax(botItem), "\y>> \wBotlar Harakati: \g[ERKIN]")
    menu_additem(menu, botItem, "5")

    new whItem[128]
    if (g_EspEnabled[id])
        formatex(whItem, charsmax(whItem), "\y>> \wWallhack (ESP): \g[YOQILGAN] \d(O'chirish)")
    else
        formatex(whItem, charsmax(whItem), "\y>> \wWallhack (ESP): \r[O'CHIRILGAN] \d(Yoqish)")
    menu_additem(menu, whItem, "6")

    menu_additem(menu, "\r>> \wO'yinchini Kick Qilish \y[RO'YXAT]", "7")

    new mapItem[128]
    formatex(mapItem, charsmax(mapItem), "\r>> \yBARCHA XARITALAR RO'YXATI \g[%d ta map] \r[OCHISH]", g_MapCount)
    menu_additem(menu, mapItem, "8")

    menu_additem(menu, "\y>> \wMap: \rde_dust2_2x2 \y[2x2]", "9")
    menu_additem(menu, "\y>> \wMap: \rde_dust2_2x2_xmas \y[Qor 2x2]", "10")
    menu_additem(menu, "\y>> \wMap: \rawp_lego_2 \y[LEGO AWP]", "11")
    menu_additem(menu, "\y>> \wMap: \r$2000$ \y[Klassik]", "12")
    menu_additem(menu, "\y>> \wMap: \rawp_india \y[1v1 AWP]", "13")
    menu_additem(menu, "\y>> \wMap: \raim_pistols \y[Pistolet]", "14")
    menu_additem(menu, "\y>> \wMap: \raim_headshot \y[1v1 Aim]", "15")
    menu_additem(menu, "\y>> \wMap: \raim_map \y[1v1 Aim]", "16")
    menu_additem(menu, "\y>> \wMap: \rfy_snow \y[Snow]", "17")
    menu_additem(menu, "\y>> \wMap: \rfy_pool_day \y[Pool]", "18")
    menu_additem(menu, "\g>> \wMap: \rde_dust2", "19")

    menu_setprop(menu, MPROP_BACKNAME, "\yOrqaga")
    menu_setprop(menu, MPROP_NEXTNAME, "\yKeyingisi")
    menu_setprop(menu, MPROP_EXITNAME, "\wChiqish")
    menu_setprop(menu, MPROP_PERPAGE, 7)

    menu_display(id, menu, 0)
    return PLUGIN_HANDLED
}

// ===== /help (YORDAM VA BUYRUQLAR MENYUSI) =====
public cmd_helpmenu(id)
{
    new bool:isAdmin = bool:(get_user_flags(id) & ADMIN_KICK)
    new menu = menu_create("\r[\gAZABOI SERVER\r] \wYORDAM VA BUYRUQLAR", "help_menu_handler")
    menu_additem(menu, "\y/vip \d- \wVIP Menyu \d(Qurollar, Skinlar, Tirilish)", "1")
    if (isAdmin)
        menu_additem(menu, "\y/menu \d- \wAdmin Menyu \d(Botlar, Maplar, Boshqaruv)", "2")
    menu_additem(menu, "\y[E] tugmasi \d- \wParashyut \d(Sekin va xavfsiz tushish)", "3")
    menu_additem(menu, "\y[Probel] \d- \wMulti-Jump \d(Havoda 2 marta sakrash)", "4")
    if (isAdmin)
        menu_additem(menu, "\y[VIP Nabor] \d- \wFaqat azaboi: \r100%% No-Recoil + ESP Wallhack", "5")
    menu_additem(menu, "\y[Barcha VIP] \d- \wAK: 40/240 o'q | MK: 35/240 o'q", "6")
    menu_additem(menu, "\y[Tirilish] \d- \wHar 2 raundda 1 marta bepul tirilish", "7")
    menu_additem(menu, "\y[Avto-O'q] \d- \wQurol bo'lsa magazin va zapas to'ladi", "8")
    menu_additem(menu, "\y[4-Slot] \d- \wStandart: HE, Flashbang, Smoke", "9")
    menu_additem(menu, "\y[5-Slot] \d- \wMaxsus: Heart (+50 HP), Molotov (Olov), C4", "10")
    menu_additem(menu, "\y/tiger \d- \wTiger Fury \r[Devorni teshar o'q | Raundda 2 ta]", "11")
    menu_additem(menu, "\y/piss \d- \wHojat chiqarish \y[Piss animatsiyasi]", "12")
    if (isAdmin)
        menu_additem(menu, "\y/wh \d- \wWallhack (ESP) \y[Yoqish / O'chirish]", "13")
    menu_additem(menu, "\y/maps \d- \wXaritalar \d(Barcha 143 ta map)", "14")
    menu_setprop(menu, MPROP_EXITNAME, "\wYopish")
    menu_display(id, menu, 0)
    return PLUGIN_HANDLED
}

public help_menu_handler(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu)
        return PLUGIN_HANDLED
    }

    new data[6], iName[64], access, callback
    menu_item_getinfo(menu, item, access, data, charsmax(data), iName, charsmax(iName), callback)
    new key = str_to_num(data)
    menu_destroy(menu)

    switch(key)
    {
        case 1:
        {
            client_print(id, print_chat, "[YORDAM] /vip - chatga yozsangiz VIP Menyu ochiladi, qurollar va personajlarni tanlaysiz.")
            cmd_vipmenu(id)
        }
        case 2:
        {
            client_print(id, print_chat, "[YORDAM] /menu - admin menyusini ochadi (Botlar qo'shish/o'chirish, xaritani o'zgartirish).")
            cmd_adminmenu(id)
        }
        case 3:
        {
            client_print(id, print_chat, "[YORDAM] [E] tugmasi - havoda bosib tursangiz parashyut ochiladi (~2 soniyada tushasiz va joningiz ketmaydi).")
        }
        case 4:
        {
            client_print(id, print_chat, "[YORDAM] Probel (Space) - havoda yana bir marta bossangiz Double Jump (baland sakrash) qiladi.")
        }
        case 5:
        {
            if (get_user_flags(id) & ADMIN_KICK)
                client_print(id, print_chat, "[YORDAM] VIP Nabor - Faqat server egasi (azaboi) uchun. 100% No-Recoil va lazerdek Zero Spread beradi.")
        }
        case 6:
        {
            client_print(id, print_chat, "[YORDAM] Premium va Gold naborlar - Kimono va Attack skinlari, +10% damage hamda 30% yaxshilangan recoil va spray.")
        }
        case 7:
        {
            client_print(id, print_chat, "[YORDAM] Tirilish - raund davomida o'lib qolsangiz /vip menyusiga kirib 1-tugmani bosing (har 2 raundda 1 marta).")
        }
        case 8:
        {
            client_print(id, print_chat, "[YORDAM] Avto-O'q - qo'lingizda qurol bo'lsa yangi raundda magazin va barcha zapas o'qlaringiz full to'ladi!")
        }
        case 9:
        {
            client_print(id, print_chat, "[4-SLOT] [4] tugmasi - oddiy standart granatalar: Superconductor HE, Flashbang va Smoke.")
        }
        case 10:
        {
            client_print(id, print_chat, "[5-SLOT] [5] tugmasi - maxsus moslamalar: Heart (+50 HP shifo), Molotov (olov maydoni) va C4 bomba. [5] ni bosib almashtirasiz yoki /5 yozib menyudan tanlaysiz!")
        }
        case 11:
        {
            cmd_tiger(id)
        }
        case 12:
        {
            cmd_piss(id)
        }
        case 13:
        {
            cmd_toggle_wallhack(id)
        }
        case 14:
        {
            cmd_mapsmenu(id)
        }
    }
    return PLUGIN_HANDLED
}

// ===== O'LGANDA KILL SOUND VA CHAT + AVTO TIRILISH MENYUSI =====
public event_death()
{
    new killer = read_data(1)
    new victim = read_data(2)
    new headshot = read_data(3)
    new weapon[32]
    read_data(4, weapon, charsmax(weapon))

    if (is_user_connected(killer) && is_user_connected(victim))
    {
        handle_kill(killer, victim, headshot, weapon)
    }

    if (is_user_connected(victim))
    {
        g_HasVipWeapon[victim] = false
        set_task(1.2, "task_death_menu", victim)
    }
}

public task_death_menu(id)
{
    if (is_user_connected(id) && !is_user_alive(id))
        show_main_menu(id)
}

// ===== ASOSIY MENYU HANDLER =====
public main_menu_handler(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu)
        return PLUGIN_HANDLED
    }

    new data[6], iName[64], access, callback
    menu_item_getinfo(menu, item, access, data, charsmax(data), iName, charsmax(iName), callback)
    new key = str_to_num(data)
    menu_destroy(menu)

    switch(key)
    {
        case 1: // Tirilish
        {
            if (is_user_alive(id))
            {
                client_print(id, print_chat, "[VIP] Siz allaqachon tiriksiz!")
                return PLUGIN_HANDLED
            }
            if (g_RespawnCooldown[id] > 0)
            {
                client_print(id, print_chat, "[VIP] Tirilish har 2 raundda 1 marta beriladi! (%d raund kuting)", g_RespawnCooldown[id])
                return PLUGIN_HANDLED
            }
            ExecuteHamB(Ham_CS_RoundRespawn, id)
            g_RespawnCooldown[id] = 2
            client_print(id, print_chat, "[VIP] Siz qayta tirildingiz! Keyingi tirilish: 2 raunddan keyin.")
        }
        case 2:
        {
            if (!is_user_alive(id)) { client_print(id, print_chat, "[VIP] Avval tiriling!"); return PLUGIN_HANDLED; }
            menu_display(id, g_PremiumMenu, 0)
        }
        case 3:
        {
            if (!is_user_alive(id)) { client_print(id, print_chat, "[VIP] Avval tiriling!"); return PLUGIN_HANDLED; }
            menu_display(id, g_GoldMenu, 0)
        }
        case 4:
        {
            if (!is_user_alive(id)) { client_print(id, print_chat, "[VIP] Avval tiriling!"); return PLUGIN_HANDLED; }
            if (!(get_user_flags(id) & ADMIN_KICK))
            {
                client_print(id, print_chat, "[VIP] Bu nabor faqat server egasi (azaboi) uchun!")
                return PLUGIN_HANDLED
            }
            menu_display(id, g_VipMenu, 0)
        }
        case 5:
        {
            cmd_helpmenu(id)
        }
        case 6:
        {
            cmd_toggle_wallhack(id)
            show_main_menu(id)
        }
    }
    return PLUGIN_HANDLED
}

// ===== QUROL VA YANGI PERSONAJ BERISH =====
give_weapon_set(id, tier, weapon_choice)
{
    if (!is_user_alive(id)) return

    new bool:hasC4 = bool:user_has_weapon(id, CSW_C4)

    strip_user_weapons(id)
    give_item(id, "weapon_knife")
    give_item(id, "weapon_deagle")
    cs_set_user_bpammo(id, CSW_DEAGLE, 35)

    if (hasC4)
    {
        give_item(id, "weapon_c4")
        cs_set_user_plant(id, 1, 1)
    }

    switch(weapon_choice)
    {
        case 1:
        {
            give_item(id, "weapon_ak47")
            cs_set_user_bpammo(id, CSW_AK47, 240)
            new ak = fm_find_weapon_ent(id, "weapon_ak47")
            if (pev_valid(ak)) cs_set_weapon_ammo(ak, 40)
        }
        case 2:
        {
            give_item(id, "weapon_m4a1")
            cs_set_user_bpammo(id, CSW_M4A1, 240)
            new m4 = fm_find_weapon_ent(id, "weapon_m4a1")
            if (pev_valid(m4)) cs_set_weapon_ammo(m4, 35)
        }
        case 3:
        {
            give_item(id, "weapon_awp")
            cs_set_user_bpammo(id, CSW_AWP, 30)
        }
    }

    // 4-SLOT: ODDIY STANDART GRANATALAR (HE, Flash, Smoke)
    give_item(id, "weapon_hegrenade")    // Superconductor HE Granata
    give_item(id, "weapon_flashbang")     // Oddiy Stun Flashbang
    give_item(id, "weapon_smokegrenade")  // Oddiy Tutun Smoke Granata
    cs_set_user_armor(id, 100, CS_ARMOR_VESTHELM)

    // Granatalar hisob-kitobi (4-slot standart, 5-slot maxsus):
    g_FlashCount[id] = 2    // 4-slot Standart Flashbang
    g_SmokeCount[id] = 1    // 4-slot Standart Smoke
    g_HeartCount[id] = 1    // 5-slot Heart Grenade (+50 HP Shifo) - EXACTLY 1 TA
    g_MolotovCount[id] = 1  // 5-slot Molotov Cocktail (Olov) - EXACTLY 1 TA
    g_Slot5Active[id] = 0

    cs_set_user_bpammo(id, CSW_FLASHBANG, 3)    // 2 standart + 1 heart = 3
    cs_set_user_bpammo(id, CSW_SMOKEGRENADE, 2) // 1 standart + 1 molotov = 2

    g_PlayerTier[id] = tier
    g_HasVipWeapon[id] = true

    // Barcha VIP lar uchun qo'shimcha damage +10%
    g_PlayerDmgBonus[id] = 10

    // YANGI PERSONAJ MODELLARI
    new CsTeams:team = cs_get_user_team(id)
    switch(tier)
    {
        case TIER_PREMIUM:
        {
            if (team == CS_TEAM_CT) cs_set_user_model(id, "putin")
            else cs_set_user_model(id, "cj")
        }
        case TIER_GOLD:
        {
            if (team == CS_TEAM_CT) cs_set_user_model(id, "rebel")
            else cs_set_user_model(id, "succubus")
        }
        case TIER_VIP:
        {
            if (team == CS_TEAM_CT) cs_set_user_model(id, "rebel")
            else cs_set_user_model(id, "taiga")
        }
    }

    event_CurWeapon(id)

    if (tier == TIER_VIP)
    {
        set_hudmessage(0, 255, 50, -1.0, 0.30, 1, 0.0, 3.5, 0.1, 0.2)
        show_hudmessage(id, ">> VIP NABOR (AZABOI) FAOL <<^n[100%% NO-RECOIL + ZERO SPREAD]^n[E] = Parashyut | [Probel] = Multi-Jump")
        client_print(id, print_chat, "[VIP] VIP Nabor tanlandi: 100% No-Recoil va Zero Spread yoqildi!")
    }
    else
    {
        new tn[16]
        switch(tier) { case 1: copy(tn,15,"VIP"); case 2: copy(tn,15,"GOLD"); case 3: copy(tn,15,"PREMIUM"); }

        set_hudmessage(0, 255, 50, -1.0, 0.30, 1, 0.0, 3.5, 0.1, 0.2)
        show_hudmessage(id, ">> %s FAOL <<^n[30%% Yaxshilangan Recoil & Spray]^n[E] = Parashyut | [Probel] = Multi-Jump", tn)
        client_print(id, print_chat, "[VIP] %s to'plami tanlandi (+10%% Dmg, -30%% Recoil va Spray)!", tn)
    }
}

public premium_menu_handler(id, menu, item) { if(item != MENU_EXIT) give_weapon_set(id, TIER_PREMIUM, item+1); return PLUGIN_HANDLED; }
public gold_menu_handler(id, menu, item) { if(item != MENU_EXIT) give_weapon_set(id, TIER_GOLD, item+1); return PLUGIN_HANDLED; }
public vip_menu_handler(id, menu, item) { if(item != MENU_EXIT) give_weapon_set(id, TIER_VIP, item+1); return PLUGIN_HANDLED; }

// ===== MAYIT (CORPSE) THINK VA REMOVE =====
public fw_CorpseThink(ent)
{
    if (pev_valid(ent))
        engfunc(EngFunc_RemoveEntity, ent)
}

// ===== RADIO OVOZINI TO'XTATISH (YANGI G'ALABA MUSIQASI TOZA YANGRAYDI) =====
public msg_SendAudio(msg_id, msg_dest, entity)
{
    new audio_code[18]
    get_msg_arg_string(2, audio_code, charsmax(audio_code))
    if (equal(audio_code, "%!MRAD_ctwin") || equal(audio_code, "%!MRAD_terwin"))
    {
        return PLUGIN_HANDLED
    }
    return PLUGIN_CONTINUE
}

// ===== MAYIT QOLDIRISH (RAGDOLL / CORPSE) =====
stock spawn_player_corpse(id)
{
    new ent = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"))
    if (pev_valid(ent))
    {
        new Float:origin[3], Float:angles[3]
        pev(id, pev_origin, origin)
        pev(id, pev_angles, angles)

        new model[32]
        cs_get_user_model(id, model, charsmax(model))
        new model_path[64]
        formatex(model_path, charsmax(model_path), "models/player/%s/%s.mdl", model, model)

        set_pev(ent, pev_classname, "fake_corpse")
        engfunc(EngFunc_SetModel, ent, model_path)
        set_pev(ent, pev_origin, origin)
        set_pev(ent, pev_angles, angles)
        set_pev(ent, pev_movetype, MOVETYPE_TOSS)
        set_pev(ent, pev_solid, SOLID_NOT)
        set_pev(ent, pev_sequence, 101) // O'lim animatsiyasi
        set_pev(ent, pev_frame, 0.0)
        set_pev(ent, pev_framerate, 1.0)
        set_pev(ent, pev_nextthink, get_gametime() + 25.0)
    }
}

// ===== KILL OVOZLARI VA KILL CHAT TIZIMI =====
stock handle_kill(killer, victim, headshot, const weapon[])
{
    if (!is_user_connected(killer) || !is_user_connected(victim))
        return

    new k_name[32], v_name[32]
    get_user_name(killer, k_name, charsmax(k_name))
    get_user_name(victim, v_name, charsmax(v_name))

    g_KillStreak[victim] = 0

    if (killer == victim)
    {
        client_print(0, print_chat, "[O'LIM] %s o'zini o'zi halok qildi!", v_name)
        return
    }

    g_KillStreak[killer]++

    // 1. FIRST BLOOD (Raundning birinchi kili)
    if (g_FirstBlood)
    {
        g_FirstBlood = false
        client_cmd(0, "spk %s", SND_FIRSTBLOOD)
        set_hudmessage(255, 0, 0, -1.0, 0.20, 1, 0.1, 3.5, 0.1, 0.2)
        show_hudmessage(0, ">>> FIRST BLOOD! <<<^n%s birinchi qonni to'kdi!", k_name)
        client_print(0, print_chat, "[FIRST BLOOD] %s birinchi bo'lib %s ni o'ldirdi!", k_name, v_name)
        return
    }

    // 2. HEADSHOT (Boshidan otganda)
    if (headshot)
    {
        client_cmd(killer, "spk %s", SND_HEADSHOT)
        client_print(0, print_chat, "[HEADSHOT] %s o'yinchisi %s ni BOSHIDAN otib o'ldirdi!", k_name, v_name)
        set_hudmessage(255, 80, 0, -1.0, 0.32, 1, 0.05, 2.0, 0.05, 0.1)
        show_hudmessage(killer, ">> HEADSHOT! <<")
    }
    // 3. KNIFE (Pichoqda so'yilganda)
    else if (equal(weapon, "knife"))
    {
        client_cmd(0, "spk %s", SND_HUMILIATION)
        client_print(0, print_chat, "[PICHOQ] %s o'yinchisi %s ni PICHOQ bilan so'yib tashladi (Humiliation)!", k_name, v_name)
        set_hudmessage(255, 0, 100, -1.0, 0.32, 1, 0.05, 2.5, 0.05, 0.1)
        show_hudmessage(0, "HUMILIATION!^n%s pichoqda so'yildi!", v_name)
    }
    else
    {
        client_print(0, print_chat, "[KILL] %s o'yinchisi %s ni o'ldirdi!", k_name, v_name)
    }

    // 4. KETMA-KET KILL TOVUSHLARI (Double, Triple, Multi, Mega, Rampage, Monster, Godlike)
    switch (g_KillStreak[killer])
    {
        case 2:
        {
            client_cmd(killer, "spk %s", SND_DOUBLEKILL)
            set_hudmessage(0, 255, 100, -1.0, 0.28, 1, 0.05, 2.2, 0.05, 0.1)
            show_hudmessage(killer, "DOUBLE KILL! (2x)")
        }
        case 3:
        {
            client_cmd(killer, "spk %s", SND_TRIPLEKILL)
            set_hudmessage(0, 200, 255, -1.0, 0.28, 1, 0.05, 2.2, 0.05, 0.1)
            show_hudmessage(killer, "TRIPLE KILL! (3x)")
        }
        case 4:
        {
            client_cmd(0, "spk %s", SND_MULTIKILL)
            set_hudmessage(255, 200, 0, -1.0, 0.28, 1, 0.05, 2.5, 0.05, 0.1)
            show_hudmessage(0, "MULTI KILL! (4x)^n%s ketma-ket 4 ta o'ldirdi!", k_name)
        }
        case 5:
        {
            client_cmd(0, "spk %s", SND_MEGAKILL)
            set_hudmessage(255, 50, 0, -1.0, 0.25, 1, 0.05, 3.0, 0.05, 0.1)
            show_hudmessage(0, "MEGA KILL! (5x)^n%s to'xtatib bo'lmayapti!", k_name)
        }
        case 6:
        {
            client_cmd(0, "spk %s", SND_RAMPAGE)
            set_hudmessage(255, 0, 50, -1.0, 0.25, 1, 0.05, 3.0, 0.05, 0.1)
            show_hudmessage(0, "RAMPAGE! (6x)^n%s qirg'in qilmoqda!", k_name)
        }
        case 7:
        {
            client_cmd(0, "spk %s", SND_MONSTERKILL)
            set_hudmessage(200, 0, 255, -1.0, 0.25, 1, 0.05, 3.5, 0.05, 0.1)
            show_hudmessage(0, "MONSTER KILL! (7x)^n%s vahshiyona otmoqda!", k_name)
        }
        default:
        {
            if (g_KillStreak[killer] >= 8)
            {
                client_cmd(0, "spk %s", SND_GODLIKE)
                set_hudmessage(255, 215, 0, -1.0, 0.25, 1, 0.05, 4.0, 0.05, 0.1)
                show_hudmessage(0, "GODLIKE! ( %d ta kill )^n%s XUDO DARAJASIDA!", g_KillStreak[killer], k_name)
            }
        }
    }
}

// ===== O'Q TEKKANDA QO'SHIMCHA CHIROYLI QON EFFEKTI (+20%) =====
public fw_TraceAttack_Post(victim, attacker, Float:damage, Float:dir[3], ptr, damagebits)
{
    if (!is_user_alive(victim) || !is_user_connected(attacker) || victim == attacker || damage <= 0.0)
        return HAM_IGNORED

    if (is_user_bot(attacker) && g_BotsFrozen)
        return HAM_IGNORED

    new Float:hitpos[3]
    get_tr2(ptr, TR_vecEndPos, hitpos)

    // Chiroyli qon sachrashi (bloodspray + blood)
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_BLOODSPRITE)
    engfunc(EngFunc_WriteCoord, hitpos[0])
    engfunc(EngFunc_WriteCoord, hitpos[1])
    engfunc(EngFunc_WriteCoord, hitpos[2])
    write_short(g_SprBloodSpray)
    write_short(g_SprBloodDrop)
    write_byte(248)
    write_byte(4)
    message_end()

    // Qo'shimcha mayda qon tomchilari
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_BLOOD)
    engfunc(EngFunc_WriteCoord, hitpos[0])
    engfunc(EngFunc_WriteCoord, hitpos[1])
    engfunc(EngFunc_WriteCoord, hitpos[2])
    engfunc(EngFunc_WriteCoord, dir[0] * 40.0)
    engfunc(EngFunc_WriteCoord, dir[1] * 40.0)
    engfunc(EngFunc_WriteCoord, dir[2] * 40.0)
    write_byte(247)
    write_byte(random_num(4, 6))
    message_end()

    return HAM_IGNORED
}

// ===== DAMAGE BONUS + KO'K RAQAM + AVTO TIRILISH (KILL FEED VA MAYIT QOLDIRISH) =====
public fw_TakeDamage(victim, inflictor, attacker, Float:damage, damagebits)
{
    if (is_user_connected(attacker) && is_user_bot(attacker) && g_BotsFrozen)
        return HAM_SUPERCEDE

    if (!is_user_alive(victim))
        return HAM_IGNORED

    new Float:finaldmg = damage
    if (is_user_connected(attacker) && attacker != victim && g_PlayerDmgBonus[attacker] > 0)
    {
        finaldmg = damage * (1.0 + float(g_PlayerDmgBonus[attacker]) / 100.0)
        SetHamParamFloat(4, finaldmg)
    }

    // AGAR TIRILISH IMKONI BO'LSA VA O'YINCHI HALOK BO'LAYOTGAN BO'LSA:
    if (!is_user_bot(victim) && g_RespawnCooldown[victim] == 0)
    {
        if (finaldmg >= float(get_user_health(victim)))
        {
            SetHamParamFloat(4, 0.0)
            g_RespawnCooldown[victim] = 2

            // Qurol nomi va Headshot aniqlash
            new w_name[32]
            new u_wep = is_user_connected(attacker) ? get_user_weapon(attacker) : 0
            if (u_wep > 0)
            {
                get_weaponname(u_wep, w_name, charsmax(w_name))
                replace(w_name, charsmax(w_name), "weapon_", "")
            }
            else copy(w_name, charsmax(w_name), "worldspawn")

            new bool:is_hs = (get_pdata_int(victim, 75) == 1)

            // Kill Feed (yuqori o'ng burchakdagi DeathMsg) chiqarish
            new msg_death = get_user_msgid("DeathMsg")
            message_begin(MSG_ALL, msg_death)
            write_byte(attacker)
            write_byte(victim)
            write_byte(is_hs ? 1 : 0)
            write_string(w_name)
            message_end()

            // Ochko / Fraglarni yangilash (Tab da hisob to'g'ri bo'lishi)
            if (is_user_connected(attacker) && attacker != victim)
            {
                set_user_frags(attacker, get_user_frags(attacker) + 1)
                new msg_score = get_user_msgid("ScoreInfo")
                message_begin(MSG_ALL, msg_score)
                write_byte(attacker)
                write_short(get_user_frags(attacker))
                write_short(cs_get_user_deaths(attacker))
                write_short(0)
                write_short(get_user_team(attacker))
                message_end()
            }
            cs_set_user_deaths(victim, cs_get_user_deaths(victim) + 1)
            new msg_score2 = get_user_msgid("ScoreInfo")
            message_begin(MSG_ALL, msg_score2)
            write_byte(victim)
            write_short(get_user_frags(victim))
            write_short(cs_get_user_deaths(victim))
            write_short(0)
            write_short(get_user_team(victim))
            message_end()

            // O'lgan joyida mayit qoldirish (havoga yo'qolib ketmasligi uchun!)
            spawn_player_corpse(victim)

            // Kill ovozlari va chat xabari
            handle_kill(attacker, victim, is_hs ? 1 : 0, w_name)

            // Bazada qayta tiriltirish (Raund to'xtamaydi!)
            ExecuteHamB(Ham_CS_RoundRespawn, victim)

            // Qizil chaqnash (ScreenFade)
            message_begin(MSG_ONE, get_user_msgid("ScreenFade"), {0,0,0}, victim)
            write_short(1<<12); write_short(1<<12); write_short(0x0000)
            write_byte(255); write_byte(50); write_byte(50); write_byte(120)
            message_end()

            set_hudmessage(0, 255, 100, -1.0, 0.35, 1, 0.1, 4.0, 0.1, 0.2)
            show_hudmessage(victim, "HALOK BO'LDINGIZ!^nTirilish imkoni borligi uchun darhol bazada qayta tirildingiz!")
            client_print(victim, print_chat, "[VIP] Siz halok bo'ldingiz, ammo tirilish imkoniyati borligi uchun darhol bazada qayta tirildingiz! (Raund davom etmoqda)")

            return HAM_SUPERCEDE
        }
    }

    if (is_user_connected(attacker) && attacker != victim)
    {
        set_hudmessage(0, 150, 255, -1.0, 0.46, 0, 0.1, 1.2, 0.02, 0.3, 3)
        show_hudmessage(attacker, "-%d HP", floatround(finaldmg))
    }

    return HAM_HANDLED
}

// ===== RAUND BOSHLANISHI VA G'ALABA MUSIQALARI =====
public event_audio_ct_win()
{
    client_cmd(0, "spk %s", SND_CT_WIN)
    set_hudmessage(0, 100, 255, -1.0, 0.25, 1, 0.1, 4.0, 0.1, 0.2)
    show_hudmessage(0, ">>> CT JAMOA G'ALABA QOZONDI! <<<")
}

public event_audio_tr_win()
{
    client_cmd(0, "spk %s", SND_TR_WIN)
    set_hudmessage(255, 50, 0, -1.0, 0.25, 1, 0.1, 4.0, 0.1, 0.2)
    show_hudmessage(0, ">>> TERRORISTLAR G'ALABA QOZONDI! <<<")
}

public event_round_start()
{
    server_cmd("gl_monolights 311; gamma 9999; brightness 9999")
    g_FirstBlood = true
    for (new i = 1; i <= 32; i++)
    {
        if (is_user_connected(i) && !is_user_bot(i))
            apply_bright_cvars(i)
        g_KillStreak[i] = 0
        g_Slot5Active[i] = 0
        g_Slot5Index[i] = 0
        g_TigerUses[i] = 0 // Yangi raundda 2 ta Tiger zarbasi qayta beriladi
        if (g_RespawnCooldown[i] > 0)
            g_RespawnCooldown[i]--
    }

    // Mayitlarni tozalash
    new ent = -1
    while ((ent = engfunc(EngFunc_FindEntityByString, ent, "classname", "fake_corpse")))
    {
        engfunc(EngFunc_RemoveEntity, ent)
    }

    // Molotov olovlarini tozalash
    new fire = -1
    while ((fire = engfunc(EngFunc_FindEntityByString, fire, "classname", "molotov_fire")))
    {
        engfunc(EngFunc_RemoveEntity, fire)
    }

    // Piss ko'lmaklarini tozalash
    new puddle = -1
    while ((puddle = engfunc(EngFunc_FindEntityByString, puddle, "classname", "piss_puddle")))
    {
        engfunc(EngFunc_RemoveEntity, puddle)
    }
}

// ===== ADMIN MENYU HANDLER =====
public admin_menu_handler(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu)
        return PLUGIN_HANDLED
    }

    switch(item)
    {
        case 0:
        {
            menu_destroy(menu)
            server_cmd("sv_restart 1")
            new name[32]
            get_user_name(id, name, charsmax(name))
            client_print(0, print_chat, "[ADMIN] %s raundni qayta boshladi (Restart 1 soniya)!", name)
            set_hudmessage(255, 0, 0, -1.0, 0.25, 1, 0.1, 2.5, 0.1, 0.2)
            show_hudmessage(0, ">>> RAUND QAYTA BOSHLANMOQDA! <<<")
            return PLUGIN_HANDLED
        }
        case 1:
        {
            menu_destroy(menu)
            server_cmd("yb add 4 0 2; pb add 100 1 2")
            client_print(id, print_chat, "[ADMIN] CT ga bot qo'shildi!")
            cmd_adminmenu(id)
            return PLUGIN_HANDLED
        }
        case 2:
        {
            menu_destroy(menu)
            server_cmd("yb add 4 0 1; pb add 100 1 1")
            client_print(id, print_chat, "[ADMIN] TR ga bot qo'shildi!")
            cmd_adminmenu(id)
            return PLUGIN_HANDLED
        }
        case 3:
        {
            menu_destroy(menu)
            server_cmd("yb kickall; pb removebots")
            client_print(id, print_chat, "[ADMIN] Barcha botlar o'chirildi!")
            cmd_adminmenu(id)
            return PLUGIN_HANDLED
        }
        case 4:
        {
            menu_destroy(menu)
            g_BotsFrozen = !g_BotsFrozen
            server_cmd(g_BotsFrozen ? "yb_freeze_bots 1" : "yb_freeze_bots 0")
            if (g_BotsFrozen) client_print(id, print_chat, "[ADMIN] Botlar QOTIRILDI (yurmaydi, otmaydi)!")
            else client_print(id, print_chat, "[ADMIN] Botlar erkin harakatga qo'yildi!")
            cmd_adminmenu(id)
            return PLUGIN_HANDLED
        }
        case 5:
        {
            menu_destroy(menu)
            cmd_toggle_wallhack(id)
            cmd_adminmenu(id)
            return PLUGIN_HANDLED
        }
        case 6:
        {
            menu_destroy(menu)
            cmd_kickmenu(id)
            return PLUGIN_HANDLED
        }
        case 7:
        {
            menu_destroy(menu)
            cmd_mapsmenu(id)
            return PLUGIN_HANDLED
        }
        case 8: { menu_destroy(menu); server_cmd("changelevel de_dust2_2x2"); }
        case 9: { menu_destroy(menu); server_cmd("changelevel de_dust2_2x2_xmas"); }
        case 10: { menu_destroy(menu); server_cmd("changelevel awp_lego_2"); }
        case 11: { menu_destroy(menu); server_cmd("changelevel $2000$"); }
        case 12: { menu_destroy(menu); server_cmd("changelevel awp_india"); }
        case 13: { menu_destroy(menu); server_cmd("changelevel aim_pistols"); }
        case 14: { menu_destroy(menu); server_cmd("changelevel aim_headshot"); }
        case 15: { menu_destroy(menu); server_cmd("changelevel aim_map"); }
        case 16: { menu_destroy(menu); server_cmd("changelevel fy_snow"); }
        case 17: { menu_destroy(menu); server_cmd("changelevel fy_pool_day"); }
        case 18: { menu_destroy(menu); server_cmd("changelevel de_dust2"); }
    }
    return PLUGIN_HANDLED
}

public cmd_kickmenu(id)
{
    if (!is_user_connected(id) || !(get_user_flags(id) & ADMIN_KICK))
        return PLUGIN_HANDLED

    new menu = menu_create("\r[KICK] \wO'yinchini Tanlang", "kick_menu_handler")
    new pName[32], itemText[96], szUid[12], count = 0

    for (new i = 1; i <= 32; i++)
    {
        if (!is_user_connected(i) || i == id)
            continue

        get_user_name(i, pName, charsmax(pName))
        new CsTeams:team = cs_get_user_team(i)
        new teamTag[16]
        if (team == CS_TEAM_CT) copy(teamTag, charsmax(teamTag), "\y[CT]")
        else if (team == CS_TEAM_T) copy(teamTag, charsmax(teamTag), "\r[TR]")
        else copy(teamTag, charsmax(teamTag), "\d[SPEC]")

        if (is_user_bot(i))
            formatex(itemText, charsmax(itemText), "%s \w%s \d[BOT]", teamTag, pName)
        else
            formatex(itemText, charsmax(itemText), "%s \w%s", teamTag, pName)

        num_to_str(get_user_userid(i), szUid, charsmax(szUid))
        menu_additem(menu, itemText, szUid)
        count++
    }

    if (count == 0)
    {
        menu_destroy(menu)
        client_print(id, print_chat, "[ADMIN] Kick qilish uchun boshqa o'yinchi yo'q!")
        cmd_adminmenu(id)
        return PLUGIN_HANDLED
    }

    menu_setprop(menu, MPROP_BACKNAME, "\yOrqaga")
    menu_setprop(menu, MPROP_NEXTNAME, "\yKeyingisi")
    menu_setprop(menu, MPROP_EXITNAME, "\wOrqaga (/menu)")
    menu_setprop(menu, MPROP_PERPAGE, 7)
    menu_display(id, menu, 0)
    return PLUGIN_HANDLED
}

public kick_menu_handler(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu)
        cmd_adminmenu(id)
        return PLUGIN_HANDLED
    }

    new szUid[12], dummy[6], access, callback
    menu_item_getinfo(menu, item, access, szUid, charsmax(szUid), dummy, charsmax(dummy), callback)
    menu_destroy(menu)

    new uid = str_to_num(szUid)
    new target = find_player("k", uid)
    if (target && is_user_connected(target))
    {
        new tName[32]
        get_user_name(target, tName, charsmax(tName))
        server_cmd("kick #%d ^"Admin tomonidan kick qilindi^"", uid)
        client_print(0, print_chat, "[ADMIN] %s serverdan kick qilindi!", tName)
    }

    set_task(0.1, "cmd_kickmenu", id)
    return PLUGIN_HANDLED
}

public event_money(id) { cs_set_user_money(id, 16000, 1); }
public client_disconnect(id)
{
    g_PlayerTier[id] = 0; g_HasVipWeapon[id] = false; g_PlayerDmgBonus[id] = 0; g_RespawnCooldown[id] = 0; g_KillStreak[id] = 0;
    g_FlashCount[id] = 0; g_SmokeCount[id] = 0; g_HeartCount[id] = 0; g_MolotovCount[id] = 0;
    g_Slot5Active[id] = 0; g_Slot5Index[id] = 0;
    g_TigerUses[id] = 0; g_PissCooldown[id] = 0.0;
    g_BaseSpeed[id] = 0.0; g_LastSetSpeed[id] = 0.0;
    g_AwpSaved[id] = false;
    g_EspEnabled[id] = true;
}
public client_connect(id)
{
    g_PlayerTier[id] = 0; g_HasVipWeapon[id] = false; g_PlayerDmgBonus[id] = 0; g_RespawnCooldown[id] = 0; g_KillStreak[id] = 0;
    g_FlashCount[id] = 0; g_SmokeCount[id] = 0; g_HeartCount[id] = 0; g_MolotovCount[id] = 0;
    g_Slot5Active[id] = 0; g_Slot5Index[id] = 0;
    g_TigerUses[id] = 0; g_PissCooldown[id] = 0.0;
    g_BaseSpeed[id] = 0.0; g_LastSetSpeed[id] = 0.0;
    g_AwpSaved[id] = false;
    g_EspEnabled[id] = true;
}
stock apply_bright_cvars(id)
{
    client_cmd(id, "gl_monolights 311; gamma 9999; brightness 9999")
}

public client_putinserver(id)
{
    if (!is_user_bot(id))
    {
        client_cmd(id, "bind 5 slot5_menu")
        apply_bright_cvars(id)
        set_task(1.5, "task_apply_monolights", id)
    }
}

public task_apply_monolights(id)
{
    if (is_user_connected(id) && !is_user_bot(id))
    {
        apply_bright_cvars(id)
    }
}

// ===== VIP QUROLLARI RELOAD VA KATTA MAGAZIN TIZIMI (AK: 40/240, M4: 35/240) =====
public fw_Weapon_Reload_Pre(weapon)
{
    if (!pev_valid(weapon)) return HAM_IGNORED

    new id = pev(weapon, pev_owner)
    if (!is_user_alive(id) || g_PlayerTier[id] <= 0)
        return HAM_IGNORED

    new wpn_id = cs_get_weapon_id(weapon)
    new max_clip = 0
    if (wpn_id == CSW_AK47) max_clip = 40
    else if (wpn_id == CSW_M4A1) max_clip = 35
    else return HAM_IGNORED

    new clip = get_pdata_int(weapon, 51, 4)
    new bpammo = cs_get_user_bpammo(id, wpn_id)

    // Magazin allaqachon to'liq bo'lsa yoki zapas o'q qolmagan bo'lsa reload bo'lmaydi
    if (clip >= max_clip || bpammo <= 0)
        return HAM_SUPERCEDE

    // Agar magazin >= 30 bo'lsa, standart CS dvijogi reload boshlamaydi.
    // Shuning uchun dvijok animatsiyani boshlashi uchun vaqtincha clip ni 29 qilib turamiz:
    if (clip >= 30)
    {
        set_pev(weapon, pev_iuser3, clip)
        set_pdata_int(weapon, 51, 29, 4)
    }
    else
    {
        set_pev(weapon, pev_iuser3, 0)
    }

    return HAM_IGNORED
}

public fw_Weapon_Reload_Post(weapon)
{
    if (!pev_valid(weapon)) return HAM_IGNORED

    new saved = pev(weapon, pev_iuser3)
    if (saved > 0)
    {
        set_pdata_int(weapon, 51, saved, 4)
        set_pev(weapon, pev_iuser3, 0)
    }

    return HAM_IGNORED
}

public fw_Item_PostFrame_Pre(weapon)
{
    if (!pev_valid(weapon)) return HAM_IGNORED

    new id = pev(weapon, pev_owner)
    if (!is_user_alive(id) || g_PlayerTier[id] <= 0)
        return HAM_IGNORED

    new wpn_id = cs_get_weapon_id(weapon)
    new max_clip = 0
    if (wpn_id == CSW_AK47) max_clip = 40
    else if (wpn_id == CSW_M4A1) max_clip = 35
    else return HAM_IGNORED

    new inReload = get_pdata_int(weapon, 54, 4)
    if (inReload)
    {
        new Float:flNextAttack = get_pdata_float(id, 83, 5)
        if (flNextAttack <= 0.0)
        {
            // Reload animatsiyasi tugadi -> magazinni 40 (AK) yoki 35 (M4) gacha to'ldiramiz!
            new clip = get_pdata_int(weapon, 51, 4)
            new bpammo = cs_get_user_bpammo(id, wpn_id)

            new needed = max_clip - clip
            if (needed > bpammo) needed = bpammo
            if (needed < 0) needed = 0

            set_pdata_int(weapon, 51, clip + needed, 4)
            cs_set_user_bpammo(id, wpn_id, bpammo - needed)
            set_pdata_int(weapon, 54, 0, 4) // Reload yakunlandi deb belgilaymiz
        }
    }

    return HAM_IGNORED
}

// ===== SLOT 4 VA SLOT 5 BOSHQARUVI =====
public cmd_slot_normal(id)
{
    g_Slot5Active[id] = 0
    return PLUGIN_CONTINUE
}

public cmd_slot5_press(id)
{
    if (!is_user_alive(id)) return PLUGIN_HANDLED

    // /5 yoki slot 5 bosilganda har doim Heart (+50 HP), Molotov va C4 menyusi chiqadi
    cmd_slot5_menu(id)
    return PLUGIN_HANDLED
}

public cmd_slot5_menu(id)
{
    if (!is_user_alive(id)) return PLUGIN_HANDLED

    new menu = menu_create("\r[\gSLOT 5\r] \wMAXSUS MOSLAMALAR", "slot5_menu_handler")

    new itemHeart[128], itemMolotov[128], itemC4[128]

    if (g_HeartCount[id] > 0)
        formatex(itemHeart, charsmax(itemHeart), "\yHeart Grenade \g[+50 HP Shifo] \d(%d ta)", g_HeartCount[id])
    else
        formatex(itemHeart, charsmax(itemHeart), "\dHeart Grenade (Tugagan)")
    menu_additem(menu, itemHeart, "1")

    if (g_MolotovCount[id] > 0)
        formatex(itemMolotov, charsmax(itemMolotov), "\yMolotov Cocktail \r[Olov Maydoni] \d(%d ta)", g_MolotovCount[id])
    else
        formatex(itemMolotov, charsmax(itemMolotov), "\dMolotov Cocktail (Tugagan)")
    menu_additem(menu, itemMolotov, "2")

    if (user_has_weapon(id, CSW_C4))
        formatex(itemC4, charsmax(itemC4), "\yC4 Bomba \r[Plitka] \g(Sizda bor)")
    else
        formatex(itemC4, charsmax(itemC4), "\dC4 Bomba (Sizda yo'q)")
    menu_additem(menu, itemC4, "3")

    menu_setprop(menu, MPROP_EXITNAME, "\wChiqish")
    menu_display(id, menu, 0)
    return PLUGIN_HANDLED
}

public slot5_menu_handler(id, menu, item)
{
    if (item == MENU_EXIT || !is_user_alive(id))
    {
        menu_destroy(menu)
        return PLUGIN_HANDLED
    }

    new data[6], iName[64], access, callback
    menu_item_getinfo(menu, item, access, data, charsmax(data), iName, charsmax(iName), callback)
    new key = str_to_num(data)
    menu_destroy(menu)

    switch(key)
    {
        case 1:
        {
            if (g_HeartCount[id] > 0)
            {
                g_Slot5Active[id] = 1
                g_Slot5Index[id] = 1
                if (!user_has_weapon(id, CSW_FLASHBANG))
                {
                    give_item(id, "weapon_flashbang")
                }
                cs_set_user_bpammo(id, CSW_FLASHBANG, g_FlashCount[id] + g_HeartCount[id])
                client_cmd(id, "weapon_flashbang")
                engclient_cmd(id, "weapon_flashbang")
                set_pev(id, pev_viewmodel2, V_MODEL_HEART)
                set_pev(id, pev_weaponmodel2, P_MODEL_HEART)
                emit_sound(id, CHAN_ITEM, SND_HEART_DEPLOY, 0.7, ATTN_NORM, 0, PITCH_NORM)
                client_print(id, print_chat, "[SLOT 5] Heart Grenade qo'lga olindi (+50 HP davolaydi)!")
            }
            else client_print(id, print_chat, "[SLOT 5] Sizda Heart Grenade qolmagan!")
        }
        case 2:
        {
            if (g_MolotovCount[id] > 0)
            {
                g_Slot5Active[id] = 2
                g_Slot5Index[id] = 2
                if (!user_has_weapon(id, CSW_SMOKEGRENADE))
                {
                    give_item(id, "weapon_smokegrenade")
                }
                cs_set_user_bpammo(id, CSW_SMOKEGRENADE, g_SmokeCount[id] + g_MolotovCount[id])
                client_cmd(id, "weapon_smokegrenade")
                engclient_cmd(id, "weapon_smokegrenade")
                set_pev(id, pev_viewmodel2, V_MODEL_MOLOTOV)
                set_pev(id, pev_weaponmodel2, P_MODEL_MOLOTOV)
                client_print(id, print_chat, "[SLOT 5] Molotov Cocktail qo'lga olindi (Olov maydoni)!")
            }
            else client_print(id, print_chat, "[SLOT 5] Sizda Molotov Cocktail qolmagan!")
        }
        case 3:
        {
            if (user_has_weapon(id, CSW_C4))
            {
                g_Slot5Active[id] = 0
                g_Slot5Index[id] = 3
                engclient_cmd(id, "weapon_c4")
                client_print(id, print_chat, "[SLOT 5] C4 Bomba qo'lga olindi!")
            }
            else client_print(id, print_chat, "[SLOT 5] Sizda C4 bomba yo'q!")
        }
    }
    return PLUGIN_HANDLED
}

// ===== GRANATALAR (HEART & MOLOTOV) TIZIMI =====
public fw_SetModel_Grenades(ent, const model[])
{
    if (!pev_valid(ent)) return FMRES_IGNORED

    new id = pev(ent, pev_owner)
    if (!is_user_connected(id)) return FMRES_IGNORED

    if (equal(model, "models/w_smokegrenade.mdl"))
    {
        if (g_Slot5Active[id] == 2) // 5-slot Molotov Kokteyli
        {
            engfunc(EngFunc_SetModel, ent, W_MODEL_MOLOTOV)
            set_pev(ent, pev_iuser1, GRENADE_MOLOTOV)
            set_pev(ent, pev_iuser2, id)
            set_pev(ent, pev_dmgtime, get_gametime() + 2.0)

            if (g_MolotovCount[id] > 0) g_MolotovCount[id]--
            g_Slot5Active[id] = 0

            return FMRES_SUPERCEDE
        }
        else // 4-slot Standart Tutun (Smoke)
        {
            if (g_SmokeCount[id] > 0) g_SmokeCount[id]--
            return FMRES_IGNORED
        }
    }
    else if (equal(model, "models/w_flashbang.mdl"))
    {
        if (g_Slot5Active[id] == 1) // 5-slot Heart Grenade
        {
            engfunc(EngFunc_SetModel, ent, W_MODEL_HEART)
            set_pev(ent, pev_iuser1, GRENADE_HEART)
            set_pev(ent, pev_iuser2, id)
            set_pev(ent, pev_dmgtime, get_gametime() + 1.8)

            if (g_HeartCount[id] > 0) g_HeartCount[id]--
            g_Slot5Active[id] = 0

            return FMRES_SUPERCEDE
        }
        else // 4-slot Standart Flashbang
        {
            if (g_FlashCount[id] > 0) g_FlashCount[id]--
            return FMRES_IGNORED
        }
    }

    return FMRES_IGNORED
}

public fw_GrenadeTouch(ent, touched)
{
    if (!pev_valid(ent)) return HAM_IGNORED

    new type = pev(ent, pev_iuser1)
    if (type == GRENADE_MOLOTOV)
    {
        emit_sound(ent, CHAN_ITEM, SND_MOLOTOV_HIT, 0.8, ATTN_NORM, 0, PITCH_NORM)
    }

    return HAM_IGNORED
}

public fw_GrenadeThink(ent)
{
    if (!pev_valid(ent)) return HAM_IGNORED

    new type = pev(ent, pev_iuser1)
    if (type != GRENADE_MOLOTOV && type != GRENADE_HEART)
        return HAM_IGNORED

    new Float:dmgtime
    pev(ent, pev_dmgtime, dmgtime)
    if (dmgtime > get_gametime())
        return HAM_IGNORED

    new Float:origin[3]
    pev(ent, pev_origin, origin)
    new owner = pev(ent, pev_iuser2)

    if (type == GRENADE_MOLOTOV)
    {
        detonate_molotov(origin, owner)
        engfunc(EngFunc_RemoveEntity, ent)
        return HAM_SUPERCEDE
    }
    else if (type == GRENADE_HEART)
    {
        detonate_heart(origin, owner)
        engfunc(EngFunc_RemoveEntity, ent)
        return HAM_SUPERCEDE
    }

    return HAM_IGNORED
}

stock detonate_molotov(Float:origin[3], owner)
{
    // 1. Portlash ovozi
    emit_sound(0, CHAN_AUTO, SND_MOLOTOV_EXP, 1.0, ATTN_NORM, 0, PITCH_NORM)

    new iOrigin[3]
    FVecIVec(origin, iOrigin)

    // 2. Katta Olov shari (Fireball sprite)
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_EXPLOSION)
    write_coord(iOrigin[0])
    write_coord(iOrigin[1])
    write_coord(iOrigin[2] + 20)
    write_short(g_SprFireBall)
    write_byte(25) // scale
    write_byte(30) // framerate
    write_byte(TE_EXPLFLAG_NODLIGHTS | TE_EXPLFLAG_NOSOUND)
    message_end()

    // 3. Yerda yonuvchi Olov maydoni (molotov_fire)
    new fireEnt = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"))
    if (pev_valid(fireEnt))
    {
        set_pev(fireEnt, pev_classname, "molotov_fire")
        set_pev(fireEnt, pev_origin, origin)
        set_pev(fireEnt, pev_owner, owner)
        set_pev(fireEnt, pev_solid, SOLID_NOT)
        set_pev(fireEnt, pev_movetype, MOVETYPE_NONE)
        set_pev(fireEnt, pev_fuser1, get_gametime() + 6.0) // 6 soniya olov yonadi
        set_pev(fireEnt, pev_nextthink, get_gametime() + 0.1)

        emit_sound(fireEnt, CHAN_VOICE, SND_MOLOTOV_FIRE, 1.0, ATTN_NORM, 0, PITCH_NORM)
    }
}

public fw_MolotovFireThink(ent)
{
    if (!pev_valid(ent)) return

    new Float:gametime = get_gametime()
    new Float:expireTime
    pev(ent, pev_fuser1, expireTime)

    if (gametime >= expireTime)
    {
        emit_sound(ent, CHAN_VOICE, SND_MOLOTOV_FIRE, 0.0, ATTN_NORM, SND_STOP, PITCH_NORM)
        engfunc(EngFunc_RemoveEntity, ent)
        return
    }

    new Float:origin[3]
    pev(ent, pev_origin, origin)
    new iOrigin[3]
    FVecIVec(origin, iOrigin)

    new owner = pev(ent, pev_owner)
    new CsTeams:ownerTeam = is_user_connected(owner) ? cs_get_user_team(owner) : CS_TEAM_UNASSIGNED

    // Yerda olov alangasi
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_SPRITE)
    write_coord(iOrigin[0] + random_num(-35, 35))
    write_coord(iOrigin[1] + random_num(-35, 35))
    write_coord(iOrigin[2] + 12)
    write_short(g_SprFireGround)
    write_byte(12) // scale
    write_byte(210) // brightness
    message_end()

    // 175 radiusdagi o'yinchilarni tekshirish
    new players[32], pnum
    get_players(players, pnum, "a")

    for (new i = 0; i < pnum; i++)
    {
        new victim = players[i]
        new Float:vOrigin[3]
        pev(victim, pev_origin, vOrigin)

        if (get_distance_f(origin, vOrigin) <= 175.0)
        {
            if (is_user_connected(owner) && victim != owner && cs_get_user_team(victim) == ownerTeam)
                continue

            // Olovli ScreenFade (qizg'ish chaqnash)
            message_begin(MSG_ONE, get_user_msgid("ScreenFade"), {0,0,0}, victim)
            write_short(1<<10); write_short(1<<10); write_short(0x0000)
            write_byte(255); write_byte(100); write_byte(0); write_byte(90)
            message_end()

            // O'yinchiga zarar (har 0.25 soniyada 8 HP zarar)
            ExecuteHamB(Ham_TakeDamage, victim, ent, is_user_connected(owner) ? owner : ent, 8.0, DMG_BURN)
        }
    }

    set_pev(ent, pev_nextthink, gametime + 0.25)
}

stock detonate_heart(Float:origin[3], owner)
{
    new iOrigin[3]
    FVecIVec(origin, iOrigin)

    // 1. Shifo va Yurak urishi tovushlari
    emit_sound(0, CHAN_AUTO, SND_HEART_DRINK, 1.0, ATTN_NORM, 0, PITCH_NORM)
    emit_sound(0, CHAN_VOICE, SND_HEART_BEAT, 1.0, ATTN_NORM, 0, PITCH_NORM)

    // 2. Yashil Shifo Halqasi (TE_BEAMCYLINDER)
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_BEAMCYLINDER)
    write_coord(iOrigin[0])
    write_coord(iOrigin[1])
    write_coord(iOrigin[2] + 10)
    write_coord(iOrigin[0])
    write_coord(iOrigin[1])
    write_coord(iOrigin[2] + 320)
    write_short(g_SprShockwave)
    write_byte(0)    // startframe
    write_byte(0)    // framerate
    write_byte(6)    // life in 0.1s
    write_byte(24)   // width
    write_byte(0)    // noise
    write_byte(50)   // R
    write_byte(255)  // G (Yorqin yashil)
    write_byte(100)  // B
    write_byte(220)  // brightness
    write_byte(0)    // speed
    message_end()

    // 3. Yurak Sprite
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_SPRITE)
    write_coord(iOrigin[0])
    write_coord(iOrigin[1])
    write_coord(iOrigin[2] + 45)
    write_short(g_SprHeart)
    write_byte(18) // scale
    write_byte(240) // brightness
    message_end()

    // 4. Yashil yorug'lik
    message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
    write_byte(TE_DLIGHT)
    write_coord(iOrigin[0])
    write_coord(iOrigin[1])
    write_coord(iOrigin[2])
    write_byte(16)   // radius
    write_byte(50); write_byte(255); write_byte(100)
    write_byte(15)   // life
    write_byte(35)   // decay
    message_end()

    // 5. O'zi va jamoadoshlarini davolash (+50 HP)
    new CsTeams:ownerTeam = is_user_connected(owner) ? cs_get_user_team(owner) : CS_TEAM_UNASSIGNED
    new players[32], pnum
    get_players(players, pnum, "a")

    for (new i = 0; i < pnum; i++)
    {
        new target = players[i]
        new Float:tOrigin[3]
        pev(target, pev_origin, tOrigin)

        if (get_distance_f(origin, tOrigin) <= 260.0)
        {
            if (is_user_connected(owner) && cs_get_user_team(target) != ownerTeam)
                continue

            new Float:hp
            pev(target, pev_health, hp)

            new maxHp = (g_PlayerTier[target] > 0) ? 150 : 100
            new newHp = floatround(hp) + 50
            if (newHp > maxHp) newHp = maxHp

            set_pev(target, pev_health, float(newHp))

            // Yashil ScreenFade
            message_begin(MSG_ONE, get_user_msgid("ScreenFade"), {0,0,0}, target)
            write_short(1<<11); write_short(1<<11); write_short(0x0000)
            write_byte(50); write_byte(255); write_byte(100); write_byte(80)
            message_end()

            client_print(target, print_chat, "[HEART GRENADE] +50 HP salomatlik tiklandi! (Joriy HP: %d)", newHp)
            client_cmd(target, "spk %s", SND_HEART_BEAT)
        }
    }
}

// ===== PISS TIZIMI (/piss) =====
public cmd_piss(id)
{
    if (!is_user_alive(id))
    {
        client_print(id, print_chat, "[PISS] Faqat tirik paytingizda hojat chiqarishingiz mumkin!")
        return PLUGIN_HANDLED
    }

    new Float:gametime = get_gametime()
    if (gametime < g_PissCooldown[id])
    {
        client_print(id, print_chat, "[PISS] Kuting: %d soniya qoldi!", floatround(g_PissCooldown[id] - gametime))
        return PLUGIN_HANDLED
    }

    g_PissCooldown[id] = gametime + 15.0

    // Ovoz
    emit_sound(id, CHAN_ITEM, "piss/pissing.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)

    // Oqim modeli (models/piss/piss.mdl)
    new stream = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"))
    if (pev_valid(stream))
    {
        set_pev(stream, pev_classname, "piss_stream")
        set_pev(stream, pev_owner, id)
        engfunc(EngFunc_SetModel, stream, "models/piss/piss.mdl")
        set_pev(stream, pev_solid, SOLID_NOT)
        set_pev(stream, pev_movetype, MOVETYPE_NONE)
        set_pev(stream, pev_sequence, 0)
        set_pev(stream, pev_framerate, 1.0)
        set_pev(stream, pev_fuser1, gametime + 5.0)
        set_pev(stream, pev_nextthink, gametime + 0.05)
    }

    // Ko'lmak hosil qilish
    set_task(1.2, "task_create_puddle", id)

    new name[32]
    get_user_name(id, name, charsmax(name))
    client_print(0, print_chat, "[PISS] %s hojatini chiqarmoqda (pissing)!", name)
    set_hudmessage(255, 230, 0, -1.0, 0.70, 0, 0.1, 2.5, 0.05, 0.1, 2)
    show_hudmessage(id, ">>> HOJAT CHIQARILMOQDA (/piss) <<<")

    return PLUGIN_HANDLED
}

public fw_PissStreamThink(ent)
{
    if (!pev_valid(ent)) return

    new id = pev(ent, pev_owner)
    if (!is_user_alive(id))
    {
        emit_sound(id, CHAN_ITEM, "piss/pissing.wav", 0.0, ATTN_NORM, SND_STOP, PITCH_NORM)
        engfunc(EngFunc_RemoveEntity, ent)
        return
    }

    new Float:gametime = get_gametime()
    new Float:expireTime
    pev(ent, pev_fuser1, expireTime)

    if (gametime >= expireTime)
    {
        emit_sound(id, CHAN_ITEM, "piss/pissing.wav", 0.0, ATTN_NORM, SND_STOP, PITCH_NORM)
        engfunc(EngFunc_RemoveEntity, ent)
        return
    }

    new Float:origin[3], Float:angles[3], Float:fwd[3]
    pev(id, pev_origin, origin)
    pev(id, pev_v_angle, angles)
    angle_vector(angles, ANGLEVECTOR_FORWARD, fwd)

    origin[0] += fwd[0] * 18.0
    origin[1] += fwd[1] * 18.0
    origin[2] -= 8.0

    set_pev(ent, pev_origin, origin)
    set_pev(ent, pev_angles, angles)

    set_pev(ent, pev_nextthink, gametime + 0.05)
}

public task_create_puddle(id)
{
    if (!is_user_alive(id)) return

    new Float:start[3], Float:view_ofs[3], Float:fwd[3]
    pev(id, pev_origin, start)
    pev(id, pev_view_ofs, view_ofs)
    start[0] += view_ofs[0]
    start[1] += view_ofs[1]
    start[2] += view_ofs[2]

    new Float:angles[3]
    pev(id, pev_v_angle, angles)
    angle_vector(angles, ANGLEVECTOR_FORWARD, fwd)

    start[0] += fwd[0] * 55.0
    start[1] += fwd[1] * 55.0

    new Float:end[3]
    end[0] = start[0]
    end[1] = start[1]
    end[2] = start[2] - 120.0

    new tr = create_tr2()
    engfunc(EngFunc_TraceLine, start, end, IGNORE_MONSTERS, id, tr)

    new Float:endpos[3]
    get_tr2(tr, TR_vecEndPos, endpos)
    free_tr2(tr)

    new puddle = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"))
    if (pev_valid(puddle))
    {
        set_pev(puddle, pev_classname, "piss_puddle")
        engfunc(EngFunc_SetModel, puddle, "models/piss/piss_puddle1.mdl")
        endpos[2] += 1.0
        set_pev(puddle, pev_origin, endpos)
        set_pev(puddle, pev_solid, SOLID_NOT)
        set_pev(puddle, pev_movetype, MOVETYPE_NONE)
        set_pev(puddle, pev_iuser1, 1)
        set_pev(puddle, pev_fuser1, get_gametime() + 20.0)
        set_pev(puddle, pev_nextthink, get_gametime() + 0.8)
    }
}

public fw_PissPuddleThink(ent)
{
    if (!pev_valid(ent)) return

    new Float:expireTime
    pev(ent, pev_fuser1, expireTime)
    if (get_gametime() >= expireTime)
    {
        engfunc(EngFunc_RemoveEntity, ent)
        return
    }

    new stage = pev(ent, pev_iuser1)
    if (stage < 5)
    {
        stage++
        set_pev(ent, pev_iuser1, stage)
        new model[64]
        formatex(model, charsmax(model), "models/piss/piss_puddle%d.mdl", stage)
        engfunc(EngFunc_SetModel, ent, model)
        set_pev(ent, pev_nextthink, get_gametime() + 0.8)
    }
    else
    {
        set_pev(ent, pev_nextthink, expireTime)
    }
}

// ===== AZABOI VIP: DUSHMANLARNI TEXTURA VA DEVOR ORQASIDAN KO'RISH (ESP WALLHACK) =====
stock draw_esp_line(host, Float:start[3], Float:end[3], r, g, b, life = 2, width = 12)
{
    message_begin(MSG_ONE_UNRELIABLE, SVC_TEMPENTITY, _, host)
    write_byte(TE_BEAMPOINTS)
    engfunc(EngFunc_WriteCoord, start[0])
    engfunc(EngFunc_WriteCoord, start[1])
    engfunc(EngFunc_WriteCoord, start[2])
    engfunc(EngFunc_WriteCoord, end[0])
    engfunc(EngFunc_WriteCoord, end[1])
    engfunc(EngFunc_WriteCoord, end[2])
    write_short(g_SprLaser)
    write_byte(0)    // startframe
    write_byte(0)    // framerate
    write_byte(life) // life: 0.2s (0.1s task bilan miltillamaydi)
    write_byte(width)// width: 1.2 units
    write_byte(0)    // noise
    write_byte(r)
    write_byte(g)
    write_byte(b)
    write_byte(255)  // brightness
    write_byte(0)    // speed
    message_end()
}

stock draw_esp_box_3d(host, enemy, r, g, b)
{
    new Float:origin[3]
    pev(enemy, pev_origin, origin)

    new bool:ducking = bool:(pev(enemy, pev_flags) & FL_DUCKING)
    new Float:headZ = ducking ? (origin[2] + 20.0) : (origin[2] + 36.0)
    new Float:feetZ = ducking ? (origin[2] - 18.0) : (origin[2] - 34.0)
    new Float:w = 16.0

    new Float:p[8][3]
    p[0][0] = origin[0] - w; p[0][1] = origin[1] - w; p[0][2] = feetZ
    p[1][0] = origin[0] + w; p[1][1] = origin[1] - w; p[1][2] = feetZ
    p[2][0] = origin[0] + w; p[2][1] = origin[1] + w; p[2][2] = feetZ
    p[3][0] = origin[0] - w; p[3][1] = origin[1] + w; p[3][2] = feetZ

    p[4][0] = origin[0] - w; p[4][1] = origin[1] - w; p[4][2] = headZ
    p[5][0] = origin[0] + w; p[5][1] = origin[1] - w; p[5][2] = headZ
    p[6][0] = origin[0] + w; p[6][1] = origin[1] + w; p[6][2] = headZ
    p[7][0] = origin[0] - w; p[7][1] = origin[1] + w; p[7][2] = headZ

    // Pastki 4 chiziq
    draw_esp_line(host, p[0], p[1], r, g, b)
    draw_esp_line(host, p[1], p[2], r, g, b)
    draw_esp_line(host, p[2], p[3], r, g, b)
    draw_esp_line(host, p[3], p[0], r, g, b)

    // Yuqori 4 chiziq
    draw_esp_line(host, p[4], p[5], r, g, b)
    draw_esp_line(host, p[5], p[6], r, g, b)
    draw_esp_line(host, p[6], p[7], r, g, b)
    draw_esp_line(host, p[7], p[4], r, g, b)

    // Tik 4 burchak ustunlari
    draw_esp_line(host, p[0], p[4], r, g, b)
    draw_esp_line(host, p[1], p[5], r, g, b)
    draw_esp_line(host, p[2], p[6], r, g, b)
    draw_esp_line(host, p[3], p[7], r, g, b)
}

stock draw_esp_box(host, enemy, r, g, b)
{
    new Float:host_origin[3], Float:view_ofs[3]
    pev(host, pev_origin, host_origin)
    pev(host, pev_view_ofs, view_ofs)

    new Float:host_eyes[3]
    host_eyes[0] = host_origin[0] + view_ofs[0]
    host_eyes[1] = host_origin[1] + view_ofs[1]
    host_eyes[2] = host_origin[2] + view_ofs[2]

    new Float:enemy_origin[3]
    pev(enemy, pev_origin, enemy_origin)

    new bool:ducking = bool:(pev(enemy, pev_flags) & FL_DUCKING)
    new Float:headZ = ducking ? (enemy_origin[2] + 20.0) : (enemy_origin[2] + 36.0)
    new Float:feetZ = ducking ? (enemy_origin[2] - 18.0) : (enemy_origin[2] - 34.0)
    new Float:centerZ = (headZ + feetZ) * 0.5

    new Float:enemy_center[3]
    enemy_center[0] = enemy_origin[0]
    enemy_center[1] = enemy_origin[1]
    enemy_center[2] = centerZ

    new tr = create_tr2()
    engfunc(EngFunc_TraceLine, host_eyes, enemy_center, IGNORE_MONSTERS, host, tr)
    new Float:fraction
    get_tr2(tr, TR_flFraction, fraction)
    new Float:hit_pos[3]
    get_tr2(tr, TR_vecEndPos, hit_pos)
    free_tr2(tr)

    // Agar o'rtada hech qanday devor/eshik bo'lmasa -> to'g'ridan-to'g'ri dushman ustida aniq 2D box
    new Float:v_dir[3]
    v_dir[0] = enemy_center[0] - host_eyes[0]
    v_dir[1] = enemy_center[1] - host_eyes[1]
    v_dir[2] = enemy_center[2] - host_eyes[2]

    new Float:total_dist = floatsqroot(v_dir[0]*v_dir[0] + v_dir[1]*v_dir[1] + v_dir[2]*v_dir[2])
    if (total_dist < 10.0)
        return

    v_dir[0] /= total_dist
    v_dir[1] /= total_dist
    v_dir[2] /= total_dist

    new Float:draw_dist, Float:scale
    if (fraction >= 0.99)
    {
        draw_dist = total_dist
        scale = 1.0
    }
    else
    {
        new Float:wall_dist = vector_distance(host_eyes, hit_pos)
        if (wall_dist < 10.0)
            return

        // Devorga tegib kesilib qolmasligi uchun kameraga yaqinroq (lekin ayni burchak ostida) chizamiz
        draw_dist = (wall_dist > 80.0) ? 64.0 : (wall_dist * 0.5)
        scale = draw_dist / total_dist
    }

    new Float:proj_center[3]
    proj_center[0] = host_eyes[0] + v_dir[0] * draw_dist
    proj_center[1] = host_eyes[1] + v_dir[1] * draw_dist
    proj_center[2] = host_eyes[2] + v_dir[2] * draw_dist

    // Ko'rish burchagiga mos aniq o'lcham
    new Float:half_h = ((headZ - feetZ) * 0.5) * scale
    new Float:half_w = 16.0 * scale

    if (half_h < 0.1) half_h = 0.1
    if (half_w < 0.1) half_w = 0.1

    // Ko'rish chizig'iga perpendikulyar o'ng vektor (v_right = v_dir x [0,0,1])
    new Float:v_right[3]
    v_right[0] = v_dir[1]
    v_right[1] = -v_dir[0]
    v_right[2] = 0.0

    new Float:rlen = floatsqroot(v_right[0]*v_right[0] + v_right[1]*v_right[1])
    if (rlen > 0.001)
    {
        v_right[0] /= rlen
        v_right[1] /= rlen
    }
    else
    {
        v_right[0] = 1.0
        v_right[1] = 0.0
    }

    // Haqiqiy 3D perpendikulyar yuqori vektor (v_up = v_right x v_dir)
    new Float:v_up[3]
    v_up[0] = v_right[1] * v_dir[2] - v_right[2] * v_dir[1]
    v_up[1] = v_right[2] * v_dir[0] - v_right[0] * v_dir[2]
    v_up[2] = v_right[0] * v_dir[1] - v_right[1] * v_dir[0]

    // 4 burchak (yuqori-chap, yuqori-o'ng, past-o'ng, past-chap)
    new Float:pTL[3], Float:pTR[3], Float:pBR[3], Float:pBL[3]

    pTL[0] = proj_center[0] - v_right[0] * half_w + v_up[0] * half_h
    pTL[1] = proj_center[1] - v_right[1] * half_w + v_up[1] * half_h
    pTL[2] = proj_center[2] - v_right[2] * half_w + v_up[2] * half_h

    pTR[0] = proj_center[0] + v_right[0] * half_w + v_up[0] * half_h
    pTR[1] = proj_center[1] + v_right[1] * half_w + v_up[1] * half_h
    pTR[2] = proj_center[2] + v_right[2] * half_w + v_up[2] * half_h

    pBR[0] = proj_center[0] + v_right[0] * half_w - v_up[0] * half_h
    pBR[1] = proj_center[1] + v_right[1] * half_w - v_up[1] * half_h
    pBR[2] = proj_center[2] + v_right[2] * half_w - v_up[2] * half_h

    pBL[0] = proj_center[0] - v_right[0] * half_w - v_up[0] * half_h
    pBL[1] = proj_center[1] - v_right[1] * half_w - v_up[1] * half_h
    pBL[2] = proj_center[2] - v_right[2] * half_w - v_up[2] * half_h

    // Qalinlikni ham masofaga moslab beramiz, shunda devor ortida ham devorsiz ham bir xil ingichka va aniq ko'rinadi
    new beam_width = floatround(14.0 * scale)
    if (beam_width < 2) beam_width = 2
    if (beam_width > 14) beam_width = 14

    // 4 ta toza chiziq (life=2 -> 0.2s, 0.1s task bilan miltillamaydi)
    draw_esp_line(host, pTL, pTR, r, g, b, 2, beam_width)
    draw_esp_line(host, pTR, pBR, r, g, b, 2, beam_width)
    draw_esp_line(host, pBR, pBL, r, g, b, 2, beam_width)
    draw_esp_line(host, pBL, pTL, r, g, b, 2, beam_width)
}

public task_esp_wallhack()
{
    for (new host = 1; host <= 32; host++)
    {
        if (!is_user_alive(host) || g_PlayerTier[host] != TIER_VIP || !g_EspEnabled[host])
            continue

        new CsTeams:host_team = cs_get_user_team(host)

        for (new enemy = 1; enemy <= 32; enemy++)
        {
            if (enemy == host || !is_user_alive(enemy))
                continue

            new CsTeams:enemy_team = cs_get_user_team(enemy)
            if (enemy_team == host_team || enemy_team == CS_TEAM_UNASSIGNED || enemy_team == CS_TEAM_SPECTATOR)
                continue

            if (enemy_team == CS_TEAM_T)
            {
                draw_esp_box(host, enemy, 255, 30, 30) // Qizil rang
            }
            else
            {
                draw_esp_box(host, enemy, 30, 140, 255) // Moviy rang
            }
        }
    }
}

// ===== TIGER FURY MAXSUS ZARBASI (/tiger - RAUNDDA 2 MARTA) =====
public cmd_tiger(id)
{
    if (!is_user_alive(id))
    {
        client_print(id, print_chat, "[TIGER] Faqat tirik paytingizda Tiger o'qini otishingiz mumkin!")
        return PLUGIN_HANDLED
    }

    if (g_TigerUses[id] >= 2)
    {
        client_print(id, print_chat, "[TIGER] Siz bu raundda barcha (2 ta) Tiger zarbalarini ishlatib bo'ldingiz! Keyingi raundda yana beriladi.")
        return PLUGIN_HANDLED
    }

    g_TigerUses[id]++

    // Sher na'rasi
    emit_sound(id, CHAN_VOICE, "m95tiger_tiger.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)

    // Textura, devor va eshiklarni teshib o'tuvchi Tiger o'qi
    fire_tiger_missile(id)

    if (g_TigerUses[id] == 1)
    {
        set_hudmessage(255, 140, 0, -1.0, 0.35, 1, 0.1, 2.0, 0.1, 0.2)
        show_hudmessage(id, ">>> TIGER FURY [1/2] OTILDI! <<<^n[Devor va eshiklarni teshib o'tadi | Raundda yana 1 ta zarba qoldi]")
        client_print(id, print_chat, "[TIGER] 1-zarba otildi! Bu raund uchun yana 1 ta imkoniyatingiz bor.")
    }
    else // 2-zarba otildi -> bu raund uchun limit tugadi
    {
        set_hudmessage(255, 50, 0, -1.0, 0.35, 1, 0.1, 2.5, 0.1, 0.2)
        show_hudmessage(id, ">>> TIGER FURY [2/2] OTILDI! <<<^n[Bu raund uchun zarbalar tugadi (Keyingi raundda yangilanadi)]")
        client_print(id, print_chat, "[TIGER] 2-zarba otildi! Bu raund uchun barcha Tiger zarbalari tugadi.")
    }

    return PLUGIN_HANDLED
}

stock fire_tiger_missile(id)
{
    new Float:origin[3], Float:view_ofs[3], Float:angles[3], Float:fwd[3], Float:velocity[3]
    pev(id, pev_origin, origin)
    pev(id, pev_view_ofs, view_ofs)
    origin[0] += view_ofs[0]
    origin[1] += view_ofs[1]
    origin[2] += view_ofs[2]

    pev(id, pev_v_angle, angles)
    angle_vector(angles, ANGLEVECTOR_FORWARD, fwd)

    // Qurol kamerasidan oldinga chiqarish
    origin[0] += fwd[0] * 35.0
    origin[1] += fwd[1] * 35.0
    origin[2] += fwd[2] * 35.0

    new ent = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"))
    if (!pev_valid(ent)) return

    set_pev(ent, pev_classname, "tiger_missile")
    engfunc(EngFunc_SetModel, ent, "models/ef_m95tiger.mdl")
    set_pev(ent, pev_origin, origin)
    set_pev(ent, pev_angles, angles)

    // Devorlar, eshiklar va barcha texturadan hech to'xtovsiz uchib o'tishi uchun:
    set_pev(ent, pev_solid, SOLID_NOT)
    set_pev(ent, pev_movetype, MOVETYPE_NOCLIP)
    set_pev(ent, pev_owner, id)

    set_pev(ent, pev_rendermode, kRenderTransAdd)
    set_pev(ent, pev_renderamt, 255.0)

    // 1600 tezlikda to'g'ri nishonga qarab uchadi
    velocity[0] = fwd[0] * 1600.0
    velocity[1] = fwd[1] * 1600.0
    velocity[2] = fwd[2] * 1600.0
    set_pev(ent, pev_velocity, velocity)

    // Maksimal 2.5 soniya uchadi (4000 unit masofa - butun mapni teshib o'tadi)
    set_pev(ent, pev_fuser1, get_gametime() + 2.5)
    set_pev(ent, pev_nextthink, get_gametime() + 0.04)
}

public fw_TigerMissileThink(ent)
{
    if (!pev_valid(ent)) return

    new Float:lifetime
    pev(ent, pev_fuser1, lifetime)
    if (get_gametime() >= lifetime)
    {
        engfunc(EngFunc_RemoveEntity, ent)
        return
    }

    new owner = pev(ent, pev_owner)
    new Float:origin[3]
    pev(ent, pev_origin, origin)

    // Har bir qadamda atrofni skanerlaydi (eshik yoki devor ortidagi dushmanni ham topadi!)
    new victim = -1
    new hit = 0

    while ((victim = engfunc(EngFunc_FindEntityInSphere, victim, origin, 90.0)) > 0)
    {
        if (is_user_alive(victim) && victim != owner)
        {
            if (cs_get_user_team(victim) != cs_get_user_team(owner))
            {
                ExecuteHamB(Ham_TakeDamage, victim, ent, owner, 200.0, DMG_BLAST)
                hit = 1
            }
        }
    }

    // Agar dushmanga tekkan bo'lsa (eshik/devor orqasida bo'lsa ham): portlash va shockwave!
    if (hit)
    {
        message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
        write_byte(TE_BEAMCYLINDER)
        write_coord(floatround(origin[0]))
        write_coord(floatround(origin[1]))
        write_coord(floatround(origin[2]))
        write_coord(floatround(origin[0]))
        write_coord(floatround(origin[1]))
        write_coord(floatround(origin[2] + 200.0))
        write_short(g_SprShockwave)
        write_byte(0)
        write_byte(0)
        write_byte(4)
        write_byte(25)
        write_byte(0)
        write_byte(255)
        write_byte(140)
        write_byte(0)
        write_byte(220)
        write_byte(0)
        message_end()

        message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
        write_byte(TE_EXPLOSION)
        write_coord(floatround(origin[0]))
        write_coord(floatround(origin[1]))
        write_coord(floatround(origin[2]))
        write_short(g_SprFireBall)
        write_byte(15)
        write_byte(20)
        write_byte(0)
        message_end()

        emit_sound(ent, CHAN_AUTO, "weapons/explode3.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)

        engfunc(EngFunc_RemoveEntity, ent)
        return
    }

    set_pev(ent, pev_nextthink, get_gametime() + 0.04)
}

public plugin_end()
{
    if (g_MapList)
    {
        ArrayDestroy(g_MapList)
    }
}
