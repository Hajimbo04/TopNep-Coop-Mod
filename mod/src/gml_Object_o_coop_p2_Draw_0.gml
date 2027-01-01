var _keep = coop_skin_begin(2);
event_inherited();
coop_skin_end(_keep);
if (state == 80)
{
    draw_sprite_ext(s_player_paralysis, stun_frame, x, y, image_xscale, image_yscale, 0, 16777215, 1);
    stun_frame += 0.4 * dt;
    if (stun_frame > 7)
    {
        stun_frame = 0;
    }
}
