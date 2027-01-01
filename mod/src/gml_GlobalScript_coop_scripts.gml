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
        }
        else
        {
            global.coop_death_shared = !coop_shared_death();
        }
        global.is_select_pressed = 0;
        audio_play_sound(47, 90, 0);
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
    var _tint = make_colour_rgb(150, 255, 170);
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
    draw_sprite_ext(_icon, 0, _ax, _ay, 1, 1, 0, _tint, 1);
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
