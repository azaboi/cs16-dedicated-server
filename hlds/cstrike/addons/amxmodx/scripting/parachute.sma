/*
*   AMX Parachute for CS 1.6
*   Updated for azaboi Dedicated Server
*
*   - Barcha o'yinchilar uchun 100% BEPUL va DOIMIY faol
*   - Havoda [E] (IN_USE) bosib tursa parashyut ochiladi
*   - Tushish tezligi: ~3 soniya (parachute_fallspeed "120.0")
*/

#include <amxmodx>
#include <amxmisc>
#include <engine>
#include <cstrike>

#define PLUGINNAME  "AMXX Parachute Free"
#define VERSION     "1.0"
#define AUTHOR      "azaboi"

new bool:has_parachute[33]
new para_ent[33]
new g_pCvarSpeed

public plugin_init()
{
    register_plugin(PLUGINNAME, VERSION, AUTHOR)

    register_cvar("sv_parachute", "1")
    g_pCvarSpeed = register_cvar("parachute_fallspeed", "120.0") // ~3 soniyada silliq va xavfsiz tushish

    register_event("ResetHUD", "event_resethud", "be")
    register_event("DeathMsg", "event_death", "a")
    register_logevent("event_round_start", 2, "1=Round_Start")
}

public plugin_modules()
{
    require_module("engine")
    require_module("cstrike")
}

public plugin_precache()
{
    precache_model("models/parachute.mdl")
}

public client_connect(id)
{
    has_parachute[id] = true
    para_ent[id] = 0
}

public client_putinserver(id)
{
    has_parachute[id] = true
    para_ent[id] = 0
}

public client_disconnect(id)
{
    if (para_ent[id] > 0)
    {
        if (is_valid_ent(para_ent[id]))
            remove_entity(para_ent[id])
    }
    has_parachute[id] = false
    para_ent[id] = 0
}

public event_round_start()
{
    // Barcha o'yinchilarga (1 dan 32 gacha) parashyut beriladi!
    for (new i = 1; i <= 32; i++)
    {
        has_parachute[i] = true
    }
}

public event_resethud(id)
{
    if (para_ent[id] > 0)
    {
        if (is_valid_ent(para_ent[id]))
            remove_entity(para_ent[id])
        para_ent[id] = 0
    }
    has_parachute[id] = true
}

public event_death()
{
    new id = read_data(2)
    if (id >= 1 && id <= 32)
    {
        if (para_ent[id] > 0)
        {
            if (is_valid_ent(para_ent[id]))
                remove_entity(para_ent[id])
            para_ent[id] = 0
        }
    }
}

public client_PreThink(id)
{
    if (!is_user_alive(id)) return PLUGIN_CONTINUE

    // Havoda E (+use) bosilganini tekshirish
    if (get_user_button(id) & IN_USE)
    {
        // Agar o'yinchi yerda bo'lmasa (havoda bo'lsa)
        if (!(get_entity_flags(id) & FL_ONGROUND))
        {
            new Float:velocity[3]
            entity_get_vector(id, EV_VEC_velocity, velocity)

            // Pastga qarab tushayotgan bo'lsa (Z velocity < 0)
            if (velocity[2] < 0.0)
            {
                // Parashyut modelini yaratish
                if (para_ent[id] == 0 || !is_valid_ent(para_ent[id]))
                {
                    para_ent[id] = create_entity("info_target")
                    if (para_ent[id] > 0)
                    {
                        entity_set_model(para_ent[id], "models/parachute.mdl")
                        entity_set_int(para_ent[id], EV_INT_movetype, MOVETYPE_FOLLOW)
                        entity_set_edict(para_ent[id], EV_ENT_aiment, id)
                    }
                }

                if (para_ent[id] > 0 && is_valid_ent(para_ent[id]))
                {
                    // Tushish tezligi: 120.0 unit/sekund (~3 soniyada yerga silliq tushadi)
                    new Float:fallspeed = get_pcvar_float(g_pCvarSpeed)
                    if (fallspeed <= 0.0) fallspeed = 120.0

                    velocity[2] = -fallspeed
                    entity_set_vector(id, EV_VEC_velocity, velocity)

                    // Parashyut ochilish animatsiyasi
                    if (entity_get_float(para_ent[id], EV_FL_frame) < 0.0 || entity_get_float(para_ent[id], EV_FL_frame) > 254.0)
                    {
                        if (entity_get_int(para_ent[id], EV_INT_sequence) != 1)
                        {
                            entity_set_int(para_ent[id], EV_INT_sequence, 1)
                        }
                        entity_set_float(para_ent[id], EV_FL_frame, 0.0)
                    }
                    else
                    {
                        entity_set_float(para_ent[id], EV_FL_frame, entity_get_float(para_ent[id], EV_FL_frame) + 1.0)
                    }
                }
            }
            else
            {
                // Yuqoriga sakrayotgan bo'lsa parashyut yopiladi
                if (para_ent[id] > 0)
                {
                    if (is_valid_ent(para_ent[id]))
                        remove_entity(para_ent[id])
                    para_ent[id] = 0
                }
            }
        }
        else
        {
            // Yerga tushganda parashyut olib tashlanadi
            if (para_ent[id] > 0)
            {
                if (is_valid_ent(para_ent[id]))
                    remove_entity(para_ent[id])
                para_ent[id] = 0
            }
        }
    }
    else if (get_user_oldbutton(id) & IN_USE)
    {
        // E tugmasi qo'yib yuborilganda parashyut olib tashlanadi
        if (para_ent[id] > 0)
        {
            if (is_valid_ent(para_ent[id]))
                remove_entity(para_ent[id])
            para_ent[id] = 0
        }
    }

    return PLUGIN_CONTINUE
}
