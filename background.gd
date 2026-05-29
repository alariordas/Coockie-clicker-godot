extends Control

# --- Nuestros Nodos (Cosas en la pantalla) ---
@onready var upgrade_vbox: VBoxContainer = $UpgradeVBox
@onready var cookie_label: Label         = $CenterContainer/VBoxContainer/CookieLabel

# --- Datos de nuestra partida ---
var cookies: float = 0.0
var cookies_per_second: float = 0.0

# --- Listas (mochilas) para guardar nuestras mejoras y botones ---
var upgrades: Array[Upgrade] = []
var upgrade_buttons: Array[Button] = []


func _ready() -> void:
	_init_upgrades()
	_populate_upgrade_buttons()


func _process(delta: float) -> void:
	# Esto funciona todo el rato, como un motor. ¡Da galletas automáticas!
	if cookies_per_second > 0.0:
		cookies += cookies_per_second * delta
		_update_cookie_label()


# ---------------------------------------------------------------------------
# MISIÓN 1: ¡Crea las mejoras de la tienda!
# ---------------------------------------------------------------------------
func _init_upgrades() -> void:
	# Aquí creamos el catálogo de la tienda. 
	# La receta es: Upgrade.create("id", "Nombre", "Descripción", coste, galletas_por_segundo)
	
	upgrades = [
		Upgrade.create("cursor",  "Cursor",   "+1 cookie/clic",       15.0,   1.0),
		Upgrade.create("grandma", "Abuela",   "+1 cookie/seg",       100.0,   1.0),
		Upgrade.create("farm",    "Granja",   "+8 cookies/seg",      500.0,   8.0),
		
		# 👉 ¡TU TURNO! 👈
		# Faltan 2 mejoras más para que el juego sea divertido.
		# 1. Crea una "mina" (mine) que cueste 2000 y dé 47 galletas por segundo.
		# 2. Crea una "fábrica" (factory) que cueste 7000 y dé 260 galletas por segundo.
		# ¡Escribe tu código debajo de esta línea (no olvides la coma al final de cada uno)!
		
		
		
	]


# ---------------------------------------------------------------------------
# MISIÓN 2: ¡Haz que los botones aparezcan en pantalla!
# ---------------------------------------------------------------------------
func _populate_upgrade_buttons() -> void:
	# Primero, limpiamos la pantalla por si había botones viejos
	for child in upgrade_vbox.get_children():
		child.queue_free()
	upgrade_buttons.clear()

	# Ahora, creamos un botón por cada mejora que inventaste arriba
	for upgrade in upgrades:
		var btn := Button.new() # ¡Creamos un botón nuevo!
		btn.text = upgrade.get_button_label() # Le ponemos el texto
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = true   # Al principio no tienes galletas, así que está apagado
		
		# Conectamos el botón para que haga algo al pulsarlo (¡magia de Godot!)
		btn.pressed.connect(_on_upgrade_button_pressed.bind(upgrade, btn))
		
		# 👉 ¡TU TURNO! 👈
		# Hemos creado el botón, ¡pero es invisible porque no lo hemos puesto en la pantalla!
		# 1. Añade el botón (btn) como hijo de la caja vertical (upgrade_vbox) usando: add_child()
		# 2. Guarda el botón en nuestra lista (upgrade_buttons) usando: append()
		# Escribe tus 2 líneas de código aquí abajo:
		
		
		


# ---------------------------------------------------------------------------
# Lo que pasa cuando compras una mejora
# ---------------------------------------------------------------------------
func _on_upgrade_button_pressed(upgrade: Upgrade, btn: Button) -> void:
	# Si tienes suficientes galletas...
	if upgrade.try_purchase(cookies):
		# Te restamos el precio
		cookies -= upgrade.get_current_cost() / upgrade.cost_multiplier
		# Te sumamos el poder de la mejora
		cookies_per_second += upgrade.effect_value
		# Actualizamos el texto del botón porque ahora es más caro
		btn.text = upgrade.get_button_label()
		_update_cookie_label()


# ---------------------------------------------------------------------------
# Lo que pasa cuando haces clic en la GALLETA GIGANTE
# ---------------------------------------------------------------------------
func _on_coockie_pressed() -> void:
	var cursor_bonus: float = 0.0
	for u in upgrades:
		if u.id == "cursor":
			# Los cursores también dan galletas al hacer clic
			cursor_bonus += u.effect_value * u.times_purchased
			
	# Sumamos 1 galleta + el poder de tus cursores
	cookies += 1.0 + cursor_bonus
	_update_cookie_label()


# ---------------------------------------------------------------------------
# Ayudantes para cambiar textos y colores
# ---------------------------------------------------------------------------
func _update_cookie_label() -> void:
	if cookie_label:
		# Cambiamos el texto de arriba para mostrar cuántas galletas tienes
		cookie_label.text = "🍪 %.0f cookies\n(%.1f/seg)" % [cookies, cookies_per_second]
	_refresh_button_states()


func _refresh_button_states() -> void:
	# Revisa todos los botones. Si no tienes dinero, apaga el botón. ¡Si tienes, enciéndelo!
	for i in upgrades.size():
		upgrade_buttons[i].disabled = cookies < upgrades[i].get_current_cost()
