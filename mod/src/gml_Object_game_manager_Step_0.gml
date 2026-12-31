// Co-op mod: add player 2 during a level when a second controller is connected.
if (room != rm_game)
{
    global.coop_run = 0;
    global.p1_down = 0;
    if (room == rm_title)
    {
        // title screen: F2 or Back/View on a controller switches the death rule
        var _toggle = keyboard_check_pressed(vk_f2);
        for (var i = 0; i < 12; i++)
        {
            if (gamepad_is_connected(i) && gamepad_button_check_pressed(i, gp_select))
            {
                _toggle = 1;
            }
        }
        if (_toggle)
        {
            global.coop_death_shared = !coop_shared_death();
            audio_play_sound(47, 90, 0);
        }
    }
}
else if (!instance_exists(o_coop_p2))
{
    if (instance_exists(o_player) && global.player_controlable && coop_p2_pad() >= 0)
    {
        global.coop_run = 1;
        global.p1_down = 0;
        instance_create_layer(0, 0, "Instances", o_coop_p2);
    }
}
else if (instance_exists(o_player))
{
    coop_update();
}
