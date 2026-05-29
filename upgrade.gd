class_name Upgrade
extends Node

# --- Propiedades del upgrade ---
@export var id: String = ""
@export var display_name: String = "Upgrade"
@export var description: String = ""
@export var base_cost: float = 10.0
@export var cost_multiplier: float = 1.15   # Coste crece cada vez que se compra
@export var effect_value: float = 1.0       # Valor del efecto (p. ej. +cookies/seg)
@export var icon: Texture2D = null

var times_purchased: int = 0
var is_unlocked: bool = false


# --- Señales ---
signal purchased(upgrade: Upgrade)


# --- Coste actual tras N compras ---
func get_current_cost() -> float:
	return base_cost * pow(cost_multiplier, times_purchased)


# --- Intenta comprar el upgrade; devuelve true si tiene éxito ---
func try_purchase(current_cookies: float) -> bool:
	var cost := get_current_cost()
	if current_cookies >= cost:
		times_purchased += 1
		purchased.emit(self)
		return true
	return false


# --- Texto para el botón ---
func get_button_label() -> String:
	return "%s\n%s\nCoste: %.0f 🍪" % [display_name, description, get_current_cost()]


# --- Constructor de conveniencia (uso: Upgrade.create(...)) ---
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
