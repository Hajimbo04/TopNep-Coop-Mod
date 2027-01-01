// Co-op mod: add player 2 during a level when co-op is on and a second controller is connected.
if (room != rm_game)
{
    global.coop_run = 0;
    global.p1_down = 0;
}
else if (!instance_exists(o_coop_p2))
{
    if (coop_enabled() && instance_exists(o_player) && global.player_controlable && coop_p2_pad() >= 0)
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
