// Co-op mod helpers. A run is marked as co-op as soon as player 2 appears, until you leave the level.
function coop_is_run()
{
    if (!variable_global_exists("coop_run"))
    {
        global.coop_run = 0;
    }
    return global.coop_run;
}

function coop_set_achievement(_name)
{
    if (!coop_is_run())
    {
        steam_set_achievement(_name);
    }
}

function coop_set_stat_int(_name, _value)
{
    if (!coop_is_run())
    {
        steam_set_stat_int(_name, _value);
    }
}

function coop_upload_score(_board, _score, _force)
{
    if (coop_is_run())
    {
        return 1;
    }
    return steam_upload_score_ext(_board, _score, _force);
}

function coop_topscore()
{
    if (coop_is_run())
    {
        return global.game_topscore;
    }
    return global.game_score;
}

// Co-op is chosen on the title screen and starts off.
function coop_enabled()
{
    if (!variable_global_exists("coop_on"))
    {
        global.coop_on = 0;
    }
    return global.coop_on;
}

// Title screen, Normal / Hard page: the co-op rows under the two difficulties.
// Runs in game_title every step, before it reads the buttons.
function coop_menu_text(_key, _text)
{
    ds_map_set(global.text_system, _key, [_text, _text]);
}

function coop_menu_rows(_difficulties)
{
    var _first = array_length(_difficulties);
    if (uncontrolable_time <= 0 && global.is_select_pressed && game_over_select_pos >= _first)
    {
        if (game_over_select_pos == _first)
        {
            global.coop_on = !coop_enabled();
            audio_play_sound(47, 90, 0);
        }
        else if (game_over_select_pos == _first + 1)
        {
            global.coop_death_shared = !coop_shared_death();
            audio_play_sound(47, 90, 0);
        }
        else
        {
            coop_char_cycle(game_over_select_pos - _first - 1, 1);
        }
        global.is_select_pressed = 0;
    }
    if (uncontrolable_time <= 0 && coop_enabled())
    {
        // left / right changes the highlighted character
        if (game_over_select_pos >= _first + 2)
        {
            var _who = game_over_select_pos - _first - 1;
            if (global.is_dpad_left_pressed)
            {
                coop_char_cycle(_who, -1);
            }
            if (global.is_dpad_right_pressed)
            {
                coop_char_cycle(_who, 1);
            }
        }
        // player 2 can also pick with their own d-pad or stick
        if (variable_global_exists("coop_p2_left") && global.coop_p2_left)
        {
            coop_char_cycle(2, -1);
        }
        if (variable_global_exists("coop_p2_right") && global.coop_p2_right)
        {
            coop_char_cycle(2, 1);
        }
    }
    var _rows = [];
    array_copy(_rows, 0, _difficulties, 0, _first);
    coop_menu_text("coop_row", coop_enabled() ? "co-op: on" : "co-op: off");
    array_push(_rows, "coop_row");
    if (coop_enabled())
    {
        // Hard always shares life, so show that while the cursor is on it
        var _shared = coop_shared_death() || game_over_select_pos == 1;
        coop_menu_text("coop_death_row", _shared ? "death: shared" : "death: revive");
        array_push(_rows, "coop_death_row");
        var _list = coop_char_list();
        for (var i = 1; i <= 2; i++)
        {
            var _info = _list[coop_char_choice(i)];
            coop_menu_text("coop_char_row" + string(i), string(i) + "p: " + _info[0]);
            array_push(_rows, "coop_char_row" + string(i));
        }
        coop_draw_previews();
    }
    return _rows;
}

// Which description the box under the menu shows.
function coop_menu_desc_key()
{
    var _first = select_num_game;
    if (game_over_select_pos == 1 && coop_enabled())
    {
        coop_menu_text("coop_desc", "No continues. Players\nshare one life bar.");
        return "coop_desc";
    }
    if (game_over_select_pos < _first)
    {
        return difficulty_descr[game_over_select_pos];
    }
    if (game_over_select_pos == _first)
    {
        var _text = "A 2nd player joins\nwith a 2nd controller.";
        if (coop_enabled() && coop_p2_pad() < 0)
        {
            _text = "Connect a 2nd\ncontroller.";
        }
        coop_menu_text("coop_desc", _text);
    }
    else if (game_over_select_pos > _first + 1)
    {
        coop_menu_text("coop_desc", "Left / right to choose.\n2nd pad picks 2p.");
    }
    else
    {
        coop_menu_text("coop_desc", coop_shared_death() ? "Normal: one life bar.\nHard always shares it." : "Normal: back after 5s.\nHard always shares life.");
    }
    return "coop_desc";
}

// The controller player 2 uses: the first connected pad that player 1 is not using.
function coop_p2_pad()
{
    for (var i = 0; i < 12; i++)
    {
        if (i != global.gp && global.gp >= 0 && gamepad_is_connected(i))
        {
            return i;
        }
    }
    return -1;
}

// Shared life bar: player 2's face goes beside player 1's. Returns where the bar starts.
function coop_draw_shared_face(_nep_icon, _x, _y)
{
    if (!coop_shared_hp())
    {
        return _x;
    }
    coop_draw_face(2, _nep_icon, _x + 26, _y, c_white);
    return _x + 26;
}

// Player 2's hearts, one row above player 1's.
function coop_draw_p2_hud(_vx, _vy2)
{
    if (!instance_exists(o_coop_p2))
    {
        return;
    }
    coop_draw_revive_timers();
    if (coop_shared_hp())
    {
        return;
    }
    var _p = instance_find(o_coop_p2, 0);
    var _tint = c_white;
    var _ax = _vx + 14;
    var _ay = _vy2 - 37;
    var _icon = s_gui_nep_icon;
    if (_p.hp <= 4)
    {
        _icon = s_gui_nep_icon_moribund;
    }
    if (_p.hp <= 0)
    {
        _icon = s_gui_nep_icon_down;
    }
    coop_draw_face(2, _icon, _ax, _ay, _tint);
    draw_sprite(s_gui_hp_text, 0, _ax + 16, _ay - 5);
    _ax += 18;
    _ay += 3;
    var _pos = 1;
    repeat (ceil(global.hp_max / 2))
    {
        var _sub = 2;
        if ((_pos + 1) <= _p.hp)
        {
            _sub = 0;
        }
        else if (_pos <= _p.hp)
        {
            _sub = 1;
        }
        draw_sprite_ext(s_gui_heart, _sub, _ax, _ay, 1, 1, 0, _tint, 1);
        _ax += 10;
        _pos += 2;
    }
}

// ---- Phase 5: down, revive, shared health ----
// Player states used here: 10 normal, 80 stunned, 90 down (co-op), 95 continue, 98/99 game over.
function coop_shared_death()
{
    if (!variable_global_exists("coop_death_shared"))
    {
        global.coop_death_shared = 0;
    }
    return global.coop_death_shared;
}

function coop_p1_is_down()
{
    return variable_global_exists("p1_down") && global.p1_down;
}

// Hard mode and "death: shared": one health bar (player 1's) for both players.
function coop_shared_hp()
{
    return instance_exists(o_coop_p2) && (global.difficulty == 1 || coop_shared_death());
}

// global.hp means "is the team still alive" to bosses, items and the HUD.
function coop_team_hp(_hp)
{
    if (coop_p1_is_down())
    {
        return 1;
    }
    return _hp;
}

function coop_revive_time()
{
    return 5 * room_speed;
}

// True when player 1 should lie down and wait instead of ending the game.
function coop_p1_can_go_down()
{
    if (!instance_exists(o_coop_p2) || global.difficulty != 0 || coop_shared_death())
    {
        return 0;
    }
    var _p2 = instance_find(o_coop_p2, 0);
    return _p2.state != 99;
}

function coop_p1_down()
{
    global.p1_down = 1;
    global.p1_down_time = coop_revive_time();
    with (o_player)
    {
        hp = 0;
        hp_prev = 0;
        state = 90;
        sprite_index = s_neptune_A_knockout;
    }
}

// The original death of player 1, which ends in the game over screen.
function coop_game_over()
{
    global.p1_down = 0;
    with (o_player)
    {
        if (state != 98 && state != 99)
        {
            hp = 0;
            hp_prev = 0;
            state = 98;
            global.time_mod = 0.5;
        }
    }
}

function coop_revive_p1(_hp)
{
    global.p1_down = 0;
    with (o_player)
    {
        hp = _hp;
        hp_prev = _hp;
        state = 10;
        global.hp = _hp;
        if (instance_exists(o_coop_p2))
        {
            var _mate = instance_find(o_coop_p2, 0);
            xx = clamp(_mate.xx - 120, -movable_zone_width, movable_zone_width);
            yy = _mate.yy;
        }
        damaged_blink_time = 120;
        invincible_time = 120;
    }
    audio_play_sound(31, 70, 0);
}

function coop_revive_p2(_hp)
{
    with (o_coop_p2)
    {
        hp = _hp;
        hp_prev = _hp;
        state = 10;
        xx = clamp(o_player.xx + 120, -movable_zone_width, movable_zone_width);
        yy = o_player.yy;
        damaged_blink_time = 120;
        invincible_time = 120;
    }
    audio_play_sound(31, 70, 0);
}

// Runs every step during a level while player 2 exists.
function coop_update()
{
    var _p1 = instance_find(o_player, 0);
    var _p2 = instance_find(o_coop_p2, 0);
    var _dt = global.time_delta;
    var _half = ceil(global.hp_max / 2);

    if (_p1.state == 98 || _p1.state == 99)
    {
        global.p1_down = 0;
        _p2.state = 99;
        _p2.hp = 0;
        _p2.revive_time = 0;
        return;
    }
    if (_p1.state == 95)
    {
        // Continue: both come back
        if (_p2.state == 99)
        {
            coop_revive_p2(global.hp);
        }
        return;
    }
    if (coop_p1_is_down())
    {
        _p1.state = 90;
        _p1.sprite_index = s_neptune_A_knockout;
        _p1.yy = max(0, _p1.yy - (6 * _dt));
        global.p1_down_time -= _dt;
        if (global.p1_down_time <= 0 || _p1.gameclear)
        {
            coop_revive_p1(_half);
        }
    }
    else if (_p2.state == 99)
    {
        _p2.revive_time -= _dt;
        if (_p2.revive_time <= 0 || _p1.gameclear)
        {
            coop_revive_p2((global.difficulty == 1) ? _p1.hp : _half);
        }
    }
}

// Health given back between levels.
function coop_level_heal(_amount)
{
    if (!instance_exists(o_coop_p2))
    {
        return;
    }
    var _half = ceil(global.hp_max / 2);
    var _p2 = instance_find(o_coop_p2, 0);
    if (coop_p1_is_down())
    {
        coop_revive_p1(max(_half, o_player.hp));
    }
    else if (global.difficulty == 0)
    {
        if (_p2.state == 99)
        {
            coop_revive_p2(_half);
        }
        else
        {
            _p2.hp = min(global.hp_max, _p2.hp + _amount);
            _p2.hp_prev = _p2.hp;
        }
    }
}

// Seconds left, drawn above whoever is down.
function coop_draw_revive_timers()
{
    if (!instance_exists(o_coop_p2) || !variable_global_exists("fo_topnepfont_white"))
    {
        return;
    }
    draw_set_font(global.fo_topnepfont_white);
    draw_set_halign(1);
    draw_set_valign(1);
    draw_set_color(16777215);
    var _p2 = instance_find(o_coop_p2, 0);
    if (coop_p1_is_down())
    {
        draw_text(o_player.x, o_player.y - (o_player.sprite_height / 2) - 6, string(ceil(global.p1_down_time / room_speed)));
    }
    if (_p2.state == 99 && _p2.revive_time > 0 && o_player.state <= 80)
    {
        draw_text(_p2.x, _p2.y - (_p2.sprite_height / 2) - 18, string(ceil(_p2.revive_time / room_speed)));
    }
}

// ---- Phase 6: camera, aim, grab, wingmates ----
function coop_alive(_p)
{
    return _p.state != 90 && _p.state != 98 && _p.state != 99;
}

// Value the camera follows: midpoint of the players still standing. _which: 0 x, 1 xx, 2 yy
function coop_mid(_which)
{
    var _a = instance_find(o_player, 0);
    var _va = (_which == 0) ? _a.x : ((_which == 1) ? _a.xx : _a.yy);
    if (!instance_exists(o_coop_p2))
    {
        return _va;
    }
    var _b = instance_find(o_coop_p2, 0);
    var _vb = (_which == 0) ? _b.x : ((_which == 1) ? _b.xx : _b.yy);
    if (!coop_alive(_b))
    {
        return _va;
    }
    if (!coop_alive(_a))
    {
        return _vb;
    }
    return (_va + _vb) / 2;
}

function coop_mid_x()
{
    return coop_mid(0);
}

function coop_mid_xx()
{
    return coop_mid(1);
}

function coop_mid_yy()
{
    return coop_mid(2);
}

// The player an enemy aims at: the nearest one still standing. Called by the enemy itself.
function coop_target()
{
    var _a = instance_find(o_player, 0);
    if (!instance_exists(o_coop_p2))
    {
        return _a;
    }
    var _b = instance_find(o_coop_p2, 0);
    if (!coop_alive(_b))
    {
        return _a;
    }
    if (!coop_alive(_a) || point_distance(xx, yy, _b.xx, _b.yy) < point_distance(xx, yy, _a.xx, _a.yy))
    {
        return _b;
    }
    return _a;
}

function coop_aim_x()
{
    var _t = coop_target();
    return _t.xx;
}

function coop_aim_y()
{
    var _t = coop_target();
    return _t.yy;
}

// The boss tongue keeps its victim stunned, but never revives a downed one.
function coop_hold(_victim)
{
    if (_victim.state <= 80)
    {
        _victim.state = 80;
    }
}

// Wingmates take turns: player 1, then player 2.
function coop_next_owner()
{
    if (!instance_exists(o_coop_p2))
    {
        return instance_find(o_player, 0);
    }
    if (!variable_global_exists("coop_turn"))
    {
        global.coop_turn = 0;
    }
    var _turn = global.coop_turn;
    global.coop_turn = 1 - _turn;
    if (_turn == 1)
    {
        return instance_find(o_coop_p2, 0);
    }
    return instance_find(o_player, 0);
}

function coop_dismiss_p2_followers()
{
    with (o_coop_p2)
    {
        if (instance_exists(follower_left))
        {
            follower_left.state = 98;
        }
        follower_left = -4;
        if (instance_exists(follower_right))
        {
            follower_right.state = 98;
        }
        follower_right = -4;
    }
}

// ---- Phase 8: character select ----
// [menu name, flying sprite, shooting sprite, projectile, face icon, slash colour]
function coop_char_list()
{
    return [
        ["neptune", s_neptune_A_center, s_neptune_A_center, -1, -1, c_white],
        ["purple heart", s_purpleheart, s_purpleheart, s_purpleheart_projectile, s_purpleheart_icon, 16738451],
        ["purple sister", s_purplesister, s_purplesister_shot, s_purplesister_projectile, s_purplesister_icon, 16752892],
        ["black heart", s_blackheart, s_blackheart, s_blackheart_projectile, s_blackheart_icon, 14777718],
        ["black sister", s_blacksister, s_blacksister_shot, s_blacksister_projectile, s_blacksister_icon, 9257023],
        ["white heart", s_whiteheart, s_whiteheart_shot, s_whiteheart_projectile, s_whiteheart_icon, 16774577],
        ["green heart", s_greenheart, s_greenheart_shot, s_greenheart_projectile, s_greenheart_icon, 10669362],
        ["iris heart", s_irisheart, s_irisheart, s_irisheart_projectile, s_irisheart_icon, 16733018],
        ["yellow heart", s_yellowheart, s_yellowheart_shot, s_yellowheart_projectile, s_yellowheart_icon, 7662847],
        ["ram", s_ram, s_ram_shot, s_ram_projectile, s_whitesister_icon, 16774577],
        ["rom", s_rom, s_rom_shot, s_rom_projectile, s_whitesister_icon, 16373247]
    ];
}

function coop_char_choice(_player)
{
    if (!variable_global_exists("coop_chars"))
    {
        global.coop_chars = [0, 0];
    }
    return global.coop_chars[_player - 1];
}

// The character in use: always Neptune while co-op is off.
function coop_char(_player)
{
    return coop_enabled() ? coop_char_choice(_player) : 0;
}

function coop_char_cycle(_player, _step)
{
    var _count = array_length(coop_char_list());
    var _next = (coop_char_choice(_player) + _step + _count) % _count;
    global.coop_chars[_player - 1] = _next;
    audio_play_sound(47, 90, 0);
}

// Swaps the look for drawing only, so hitboxes and timing stay Neptune's.
function coop_skin_begin(_player)
{
    // image_index too: the goddess sprites have fewer frames than the slash,
    // and a slash only ends when its last frame is reached
    var _keep = [sprite_index, image_alpha, image_index, x, y, -1, 1];
    var _c = coop_char(_player);
    if (_c > 0)
    {
        var _list = coop_char_list();
        var _info = _list[_c];
        sprite_index = (state == 20 || shoot_cooldown > 0) ? _info[2] : _info[1];
        if (state == 90 || state == 99)
        {
            image_alpha = 0.5;
        }
        // goddesses have no slash animation: lunge, and an arc drawn afterwards
        if (!variable_instance_exists(id, "coop_swinging"))
        {
            coop_swinging = 0;
            coop_swing = -1;
        }
        if (state == 20)
        {
            if (!coop_swinging)
            {
                coop_swing *= -1;
            }
            var _done = clamp(_keep[2] / 6, 0, 1);
            var _reach = sin(_done * pi);
            x += coop_swing * 5 * _reach;
            y -= 9 * _reach;
            _keep[5] = _done;
            _keep[6] = _c;
        }
        coop_swinging = (state == 20);
    }
    return _keep;
}

function coop_skin_end(_keep)
{
    sprite_index = _keep[0];
    image_alpha = _keep[1];
    image_index = _keep[2];
    if (_keep[5] >= 0)
    {
        var _list = coop_char_list();
        var _info = _list[_keep[6]];
        var _frame = min(4, floor(_keep[5] * 5));
        // the arc sits 19 px right of the sprite's origin, so shift it back over the character
        draw_sprite_ext(s_slash_effect, _frame, x - (19 * coop_swing), y - 14, coop_swing, 1, 0, _info[5], 1);
    }
    x = _keep[3];
    y = _keep[4];
}

function coop_skin_shot(_shot, _player)
{
    var _c = coop_char(_player);
    if (_c > 0)
    {
        var _list = coop_char_list();
        var _info = _list[_c];
        _shot.sprite_index = _info[3];
    }
}

// HUD face: the goddess icon, centred where Neptune's would be.
function coop_draw_face(_player, _nep_icon, _x, _y, _tint)
{
    var _c = coop_char(_player);
    if (_c == 0)
    {
        draw_sprite_ext(_nep_icon, 0, _x, _y, 1, 1, 0, _tint, 1);
        return;
    }
    var _list = coop_char_list();
    var _info = _list[_c];
    var _icon = _info[4];
    var _cx = _x - sprite_get_xoffset(_nep_icon) + 12;
    var _cy = _y - sprite_get_yoffset(_nep_icon) + 11;
    if (_nep_icon == s_gui_nep_icon_down)
    {
        _tint = make_colour_rgb(110, 110, 110);
    }
    if (_icon == s_whitesister_icon)
    {
        // Ram and Rom share one icon with both faces: Rom is the left 18 px, Ram the rest
        var _rom = (_info[0] == "rom");
        var _width = _rom ? 18 : 19;
        draw_sprite_part_ext(_icon, 0, _rom ? 0 : 18, 0, _width, sprite_get_height(_icon), _cx - floor(_width / 2), _cy - floor(sprite_get_height(_icon) / 2), 1, 1, _tint, 1);
        return;
    }
    draw_sprite_ext(_icon, 0, _cx - (sprite_get_width(_icon) / 2) + sprite_get_xoffset(_icon), _cy - (sprite_get_height(_icon) / 2) + sprite_get_yoffset(_icon), 1, 1, 0, _tint, 1);
}

// The two chosen characters, either side of the title menu.
function coop_draw_previews()
{
    var _list = coop_char_list();
    draw_set_font(global.fo_topnepfont_white);
    draw_set_halign(1);
    draw_set_valign(1);
    draw_set_color(16777215);
    for (var i = 0; i < 2; i++)
    {
        var _info = _list[coop_char_choice(i + 1)];
        var _x = 60 + (i * 200);
        draw_sprite_ext(_info[1], (current_time / 150) % sprite_get_number(_info[1]), _x, 80, 1, 1, 0, c_white, 1);
        draw_text(_x, 122, (i == 0) ? "1p" : "2p");
    }
}

// ---- Player 2 in menus ----
// Runs after the game has read player 1's input. Only "just pressed" flags are added,
// and apart from Start only while a menu is open, so player 2 never steers player 1.
function coop_menu_pad()
{
    global.coop_p2_left = 0;
    global.coop_p2_right = 0;
    var _pad = coop_p2_pad();
    if (_pad < 0)
    {
        global.coop_stick = [0, 0, 0, 0];
        return;
    }
    var _h = gamepad_axis_value(_pad, gp_axislh);
    var _v = gamepad_axis_value(_pad, gp_axislv);
    var _now = [_h < -0.5, _h > 0.5, _v < -0.5, _v > 0.5];
    if (!variable_global_exists("coop_stick"))
    {
        global.coop_stick = _now;
    }
    var _old = global.coop_stick;
    global.coop_stick = _now;
    var _left = gamepad_button_check_pressed(_pad, gp_padl) || (_now[0] && !_old[0]);
    var _right = gamepad_button_check_pressed(_pad, gp_padr) || (_now[1] && !_old[1]);
    var _up = gamepad_button_check_pressed(_pad, gp_padu) || (_now[2] && !_old[2]);
    var _down = gamepad_button_check_pressed(_pad, gp_padd) || (_now[3] && !_old[3]);
    global.coop_p2_left = _left;
    global.coop_p2_right = _right;

    var _title = (room == rm_title);
    if (!_title && !(room == rm_game && coop_enabled()))
    {
        return;
    }
    if (gamepad_button_check_pressed(_pad, gp_start))
    {
        global.is_start_pressed = 1;
    }
    var _menu = _title;
    if (!_title)
    {
        _menu = (instance_exists(o_pause_manager) && o_pause_manager.active)
            || (instance_exists(o_player) && o_player.state == 99)
            || (instance_exists(o_gameclear_screen) && o_gameclear_screen.active);
    }
    if (!_menu)
    {
        return;
    }
    // on the co-op page, left / right belongs to player 2's own character
    var _own_pick = _title && coop_enabled() && instance_exists(game_title) && game_title.choices_state == 1;
    if (!_own_pick)
    {
        global.is_dpad_left_pressed = global.is_dpad_left_pressed || _left;
        global.is_dpad_right_pressed = global.is_dpad_right_pressed || _right;
    }
    global.is_dpad_up_pressed = global.is_dpad_up_pressed || _up;
    global.is_dpad_down_pressed = global.is_dpad_down_pressed || _down;
    global.is_select_pressed = global.is_select_pressed || gamepad_button_check_pressed(_pad, gp_face1);
    global.is_cancel_pressed = global.is_cancel_pressed || gamepad_button_check_pressed(_pad, gp_face2);
}
