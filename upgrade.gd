class_name Upgrade
extends Node

# --- ¡Los datos de nuestra mejora! ---
@export var id: String = ""              # Su nombre secreto en el código
@export var display_name: String = ""    # El nombre que verá el jugador
@export var description: String = ""     # Qué hace esta mejora
@export var base_cost: float = 10.0      # Cuántas galletas cuesta la primera vez
@export var cost_multiplier: float = 1.15# Magia: hace que sea más caro cada vez que lo compras
@export var effect_value: float = 1.0    # Cuántas galletas por segundo te da
@export var icon: Texture2D = null       # Su dibujito (opcional)

var times_purchased: int = 0             # Cuántas veces lo has comprado
var is_unlocked: bool = false            # Si ya se puede ver en la tienda


# --- Señales (Es como gritar: "¡Eh, alguien me ha comprado!") ---
signal purchased(upgrade: Upgrade)


# --- Matemáticas para saber cuánto cuesta AHORA ---
func get_current_cost() -> float:
	# Multiplica el precio por las veces que lo has comprado
	return base_cost * pow(cost_multiplier, times_purchased)


# --- El jugador intenta comprarlo ---
func try_purchase(current_cookies: float) -> bool:
	var cost := get_current_cost()
	# ¿Tienes más o igual galletas que el precio?
	if current_cookies >= cost:
		times_purchased += 1       # ¡Te lo llevas! Sumamos 1 a tus compras
		purchased.emit(self)       # Gritamos que ha sido comprado
		return true                # ¡Compra exitosa!
	return false                   # No tienes dinero suficiente :(


# --- Crea el texto que sale dentro del botón de la tienda ---
func get_button_label() -> String:
	# Une el nombre, la descripción y el precio con un icono de galleta
	return "%s\n%s\nCoste: %.0f 🍪" % [display_name, description, get_current_cost()]


# --- LA FÁBRICA DE MEJORAS ---
# Esta función es un atajo para crear mejoras súper rápido en un sola línea.
static func create(
		p_id: String,
		p_name: String,
		p_desc: String,
		p_cost: float,
		p_effect: float,
		p_multiplier: float = 1.15
) -> Upgrade:
	var u := Upgrade.new()
	u.id             = p_id
	u.display_name   = p_name
	u.description    = p_desc
	u.base_cost      = p_cost
	u.effect_value   = p_effect
	u.cost_multiplier = p_multiplier
	return u
