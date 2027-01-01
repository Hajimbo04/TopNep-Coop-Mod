if (fixed_zz)
{
    zz = global.zz_scale_point;
}
pad = coop_p2_pad();

// ending: fly off beside player 1
if (o_player.gameclear && zz >= 0 && state != 99)
{
    fixed_zz = 0;
    fz = -4;
    xx += (100 - xx) * 0.05 * dt;
    yy -= yy * 0.05 * dt;
}

if (global.player_controlable && pad >= 0 && state == 10)
{
    var _xspeed = 15;
    var _yspeed = ((_xspeed * global.level_zone_height) / global.level_zone_width) * 1.4;
    if (gamepad_button_check(pad, gp_padr))
    {
        fx = _xspeed;
    }
    if (gamepad_button_check(pad, gp_padl))
    {
        fx = -_xspeed;
    }
    if (gamepad_button_check(pad, gp_padu))
    {
        fy = _yspeed;
    }
    if (gamepad_button_check(pad, gp_padd))
    {
        fy = -_yspeed;
    }
    var _h = gamepad_axis_value(pad, gp_axislh);
    var _v = gamepad_axis_value(pad, gp_axislv);
    if (abs(_h) > 0.2)
    {
        fx = _xspeed * _h;
    }
    if (abs(_v) > 0.2)
    {
        fy = _yspeed * _v * -1;
    }
}

// shoot (A or RB, hold) and slash (B or LB), same buttons as player 1
var _can_act = global.player_controlable && pad >= 0 && global.temporary_uncontrolable_time <= 0 && !o_player.gameclear;
if (state == 10)
{
    if (shoot_cooldown > 0)
    {
        shoot_cooldown -= dt;
    }
    else if (_can_act && (gamepad_button_check(pad, gp_face1) || gamepad_button_check(pad, gp_shoulderr)))
    {
        var _shot = instance_create_layer(0, 0, "Instances", o_projectile_player);
        _shot.xx = xx;
        _shot.yy = yy + 20;
        _shot.zz = zz;
        _shot.image_blend = image_blend;
        shoot_cooldown = 12;
        global.is_shoot = 1;
        // wingmates fire along with their player
        var _mates = [follower_right, follower_left];
        var _sprites = [follower_right_projectile, follower_left_projectile];
        for (var i = 0; i < 2; i++)
        {
            var _mate = _mates[i];
            if (instance_exists(_mate))
            {
                var _slow = _mate.object_index == o_follower_ram || _mate.object_index == o_follower_rom;
                if (!_slow || (shot_count % 2) == 0)
                {
                    var _extra = instance_create_layer(0, 0, "Instances", o_projectile_player);
                    _extra.sprite_index = _sprites[i];
                    _extra.xx = _mate.xx;
                    _extra.yy = _mate.yy + 20;
                    _extra.zz = _mate.zz;
                    _mate.state = 20;
                    _mate.state_time = 0;
                }
            }
        }
        shot_count = (shot_count + 1) % 100;
        audio_play_sound(54, 70, 0);
    }
    if (_can_act && (gamepad_button_check_pressed(pad, gp_face2) || gamepad_button_check_pressed(pad, gp_shoulderl)))
    {
        state = 20;
        var _sword = instance_create_layer(0, 0, "Instances", o_sword_hitbox);
        _sword.coop_owner = id;
        _sword.xx = xx;
        _sword.yy = yy + 40;
        sprite_index = s_player_attack;
        image_index = 0;
        var _snd = audio_play_sound(40, 40, 0);
        audio_sound_pitch(_snd, random_range(0.9, 1.1));
    }
}
else if (state == 20 && image_index >= image_number - 1)
{
    state = 10;
    image_speed_rate = 1;
}

if (state == 80)
{
    state_time += dt;
    sprite_index = s_neptune_A_center;
    damaged_blink_time = 2;
    if (state_time > 45)
    {
        state = 10;
    }
}

if (state == 99)
{
    sprite_index = s_neptune_A_knockout;
    yy = max(0, yy - (6 * dt));
}

if (state == 10)
{
    sprite_index = s_neptune_A_center;
    if (xx > movable_zone_width * 0.33)
    {
        sprite_index = s_neptune_A_right;
    }
    if (xx < -movable_zone_width * 0.33)
    {
        sprite_index = s_neptune_A_left;
    }
}
