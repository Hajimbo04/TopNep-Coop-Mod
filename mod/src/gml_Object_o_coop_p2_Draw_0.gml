event_inherited();
if (state == 80)
{
    draw_sprite_ext(s_player_paralysis, stun_frame, x, y, image_xscale, image_yscale, 0, 16777215, 1);
    stun_frame += 0.4 * dt;
    if (stun_frame > 7)
    {
        stun_frame = 0;
    }
}
if (variable_global_exists("fo_topnepfont_white"))
{
    draw_set_font(global.fo_topnepfont_white);
    draw_set_halign(1);
    draw_set_valign(1);
    draw_set_color(16777215);
    draw_text(x, y - (sprite_height / 2) - 4, "2p");
}
