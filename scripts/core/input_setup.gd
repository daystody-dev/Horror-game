extends RefCounted

const DEFAULT_KEYS: Dictionary = {
    "move_forward": KEY_W,
    "move_back": KEY_S,
    "move_left": KEY_A,
    "move_right": KEY_D,
    "run": KEY_SHIFT,
    "jump": KEY_SPACE,
    "crouch": KEY_V,
    "crawl_toggle": KEY_C,
    "flashlight": KEY_F,
    "upgrade_menu": KEY_TAB,
    "pause": KEY_ESCAPE,
    "reload_flashlight": KEY_R,
    "dialogue_next": KEY_E,
}

static func install_defaults() -> void:
    for action_name in DEFAULT_KEYS.keys():
        if not InputMap.has_action(action_name):
            InputMap.add_action(action_name)
        if InputMap.action_get_events(action_name).is_empty():
            var key_event := InputEventKey.new()
            key_event.physical_keycode = SettingsStore.get_key_binding(
                action_name, int(DEFAULT_KEYS[action_name])
            )
            InputMap.action_add_event(action_name, key_event)

    _ensure_mouse_action("interact", MOUSE_BUTTON_RIGHT)
    _ensure_mouse_action("stun", MOUSE_BUTTON_LEFT)

static func _ensure_mouse_action(action_name: String, button: MouseButton) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    if InputMap.action_get_events(action_name).is_empty():
        var mouse_event := InputEventMouseButton.new()
        mouse_event.button_index = button
        InputMap.action_add_event(action_name, mouse_event)

static func rebind_action(action_name: String, physical_keycode: int) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    InputMap.action_erase_events(action_name)
    var key_event := InputEventKey.new()
    key_event.physical_keycode = physical_keycode
    InputMap.action_add_event(action_name, key_event)
    SettingsStore.set_key_binding(action_name, physical_keycode)
