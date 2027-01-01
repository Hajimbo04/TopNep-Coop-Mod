// Player 2
event_inherited();
pad = coop_p2_pad();
hide_yy = 0;
movable_zone_width = global.level_zone_width;
movable_zone_height = global.level_zone_height;
xx = clamp(o_player.xx + 120, -movable_zone_width, movable_zone_width);
yy = o_player.yy;
zz = global.zz_scale_point;
image_blend = make_colour_rgb(150, 255, 170);
create_entity_shadow(s_player_shadow);
state = 10;            // 10 = normal, 20 = slashing, 80 = stunned, 99 = down
hp_max = global.hp_max;
hp = hp_max;
hp_prev = hp;
stun_frame = 0;
revive_time = 0;
stunned = 0;
fixed_zz = 1;
follower_right = -4;
follower_left = -4;
follower_right_projectile = 0;
follower_left_projectile = 0;
shot_count = 0;
global.coop_turn = 0;
if (global.difficulty == 1 || coop_shared_death())
{
    hp = o_player.hp;
    hp_prev = hp;
}
shoot_cooldown = 0;
