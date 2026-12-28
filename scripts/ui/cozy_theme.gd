extends RefCounted

static func create_theme() -> Theme:
    var result := Theme.new()
    var font := SystemFont.new()
    font.font_names = PackedStringArray([
        "Mabook",
        "Book Antiqua",
        "Palatino Linotype",
        "Georgia",
        "Noto Serif",
        "DejaVu Serif"
    ])
    font.font_weight = 500
    result.default_font = font
    result.default_font_size = 16
    return result
