extends Control

# --- Nodos ---
@onready var upgrade_vbox: VBoxContainer = $UpgradeVBox
@onready var cookie_label: Label         = $CenterContainer/VBoxContainer/CookieLabel

# --- Estado del juego ---
var cookies: float = 0.0
var cookies_per_second: float = 0.0

# --- Upgrades y sus botones (índices paralelos) ---
var upgrades: Array[Upgrade] = []
var upgrade_buttons: Array[Button] = []


func _ready() -> void:
	_init_upgrades()
	_populate_upgrade_buttons()


func _process(delta: float) -> void:
	if cookies_per_second > 0.0:
		cookies += cookies_per_second * delta
		_update_cookie_label()


# ---------------------------------------------------------------------------
# Inicialización de upgrades
# ---------------------------------------------------------------------------
func _init_upgrades() -> void:
	upgrades = [
		Upgrade.create("cursor",  "Cursor",   "+1 cookie/clic",       15.0,   1.0),
		Upgrade.create("grandma", "Abuela",   "+1 cookie/seg",       100.0,   1.0),
		Upgrade.create("farm",    "Granja",   "+8 cookies/seg",      500.0,   8.0),
		Upgrade.create("mine",    "Mina",     "+47 cookies/seg",    2000.0,  47.0),
		Upgrade.create("factory", "Fábrica",  "+260 cookies/seg",   7000.0, 260.0),
	]


# ---------------------------------------------------------------------------
# Rellena la VBox con un botón por cada upgrade
# ---------------------------------------------------------------------------
func _populate_upgrade_buttons() -> void:
	for child in upgrade_vbox.get_children():
		child.queue_free()
	upgrade_buttons.clear()

	for upgrade in upgrades:
		var btn := Button.new()
		btn.text = upgrade.get_button_label()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = true   # Sin cookies al inicio → desactivado
		btn.pressed.connect(_on_upgrade_button_pressed.bind(upgrade, btn))
		upgrade_vbox.add_child(btn)
		upgrade_buttons.append(btn)


# ---------------------------------------------------------------------------
# Callback: clic en un botón de upgrade
# ---------------------------------------------------------------------------
func _on_upgrade_button_pressed(upgrade: Upgrade, btn: Button) -> void:
	if upgrade.try_purchase(cookies):
		cookies -= upgrade.get_current_cost() / upgrade.cost_multiplier
		cookies_per_second += upgrade.effect_value
		btn.text = upgrade.get_button_label()
		_update_cookie_label()


# ---------------------------------------------------------------------------
# Callback: clic en la cookie principal
# ---------------------------------------------------------------------------
func _on_coockie_pressed() -> void:
	var cursor_bonus: float = 0.0
	for u in upgrades:
		if u.id == "cursor":
			cursor_bonus += u.effect_value * u.times_purchased
	cookies += 1.0 + cursor_bonus
	_update_cookie_label()


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
func _update_cookie_label() -> void:
	if cookie_label:
		cookie_label.text = "🍪 %.0f cookies\n(%.1f/seg)" % [cookies, cookies_per_second]
	_refresh_button_states()


func _refresh_button_states() -> void:
	for i in upgrades.size():
		upgrade_buttons[i].disabled = cookies < upgrades[i].get_current_cost()
