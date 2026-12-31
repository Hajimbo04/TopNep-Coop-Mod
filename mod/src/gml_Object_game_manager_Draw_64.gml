// Co-op mod: build version marker (top left)
if (variable_global_exists("fo_topnepfont_white"))
{
    var _s = display_get_gui_height() / 180;
    draw_set_font(global.fo_topnepfont_white);
    draw_set_halign(2);
    draw_set_valign(0);
    draw_set_color(16777215);
    draw_set_alpha(1);
    draw_text_transformed(display_get_gui_width() - (3 * _s), 3 * _s, "coop mod {{VERSION}}", _s, _s, 0);
    if (room == rm_title)
    {
        var _rule = coop_shared_death() ? "death: shared" : "death: revive";
        draw_text_transformed(display_get_gui_width() - (3 * _s), 13 * _s, _rule, _s, _s, 0);
    }
    draw_set_halign(0);
}
