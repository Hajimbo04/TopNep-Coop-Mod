// keep player 2 inside the same area as player 1
if ((xx + fx) < -movable_zone_width)
{
    fx = 0;
    xx = -movable_zone_width;
}
if ((xx + fx) > movable_zone_width)
{
    fx = 0;
    xx = movable_zone_width;
}
if ((yy + fy) < 0)
{
    fy = 0;
    yy = 0;
}
if ((yy + fy) > movable_zone_height)
{
    fy = 0;
    yy = movable_zone_height;
}
// react to damage taken this step
if (state <= 80 && hp < hp_prev)
{
    damaged_flash_time = 3;
    damaged_flash_color = 255;
    damaged_blink_time = 30;
    image_speed_rate = 1;
    global.shakey = 10;
    audio_play_sound(8, 70, 0);
    audio_play_sound(12, 70, 0);
    if (coop_shared_hp())
    {
        // Hard or death: shared. Take it from the shared bar without making player 1 flinch
        var _lost = hp_prev - hp;
        o_player.hp -= _lost;
        if (o_player.hp <= 0)
        {
            coop_game_over();
        }
        else
        {
            o_player.hp_prev -= _lost;
        }
    }
    else if (hp <= 0)
    {
        hp = 0;
        state = 99;
        sprite_index = s_neptune_A_knockout;
        revive_time = coop_revive_time();
        if (coop_shared_death() || coop_p1_is_down())
        {
            coop_game_over();
        }
    }
}
if (state == 80 && !stunned)
{
    // just stunned by an obstacle or grabbed by the boss
    stunned = 1;
    state_time = 0;
    damaged_flash_time = 3;
    damaged_flash_color = 16777215;
}
if (state != 80)
{
    stunned = 0;
}
if (coop_shared_hp() && state != 99)
{
    hp = o_player.hp;
}
hp_prev = hp;
event_inherited();
