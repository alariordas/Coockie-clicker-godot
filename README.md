# 🍪 Cookie Clicker — Documentación del Proyecto

> **Proyecto de programación orientada a objetos implementado en Godot 4.6**
> Desarrollado como ejercicio práctico de los fundamentos de Ingeniería Informática.

---

## 📖 ¿De qué va el juego?

Cookie Clicker es un juego del género *idle* (también llamado *incremental game*). La mecánica es sencilla de entender pero esconde una arquitectura de software nada trivial:

- El jugador hace clic sobre una **cookie gigante** en pantalla.
- Cada clic genera cookies (la moneda del juego).
- Con esas cookies se pueden comprar **mejoras** (*upgrades*) que producen cookies de forma automática, sin necesidad de seguir clicando.
- El objetivo es acumular la mayor cantidad de cookies posible.

Lo que parece un juego simple es en realidad un sistema completo de **gestión de datos en tiempo real**, con lógica de negocio, interfaz dinámica y arquitectura orientada a objetos. Exactamente el tipo de proyecto que se estudia en primero y segundo de Ingeniería Informática.

---

## 🏗️ Arquitectura del proyecto

El proyecto está dividido en **dos piezas de software** que se comunican entre sí: una clase de datos y un controlador de interfaz. Esta separación es uno de los principios fundamentales del diseño de software profesional, conocido como **separación de responsabilidades**.

```
📁 Proyecto
├── upgrade.gd        ← Clase de datos: define QUÉ es una mejora
└── background.gd     ← Controlador: gestiona QUÉ ocurre en pantalla
```

---

## 🧱 Programación Orientada a Objetos (POO)

Este es el paradigma de programación más usado en la industria del software. En lugar de escribir el código como una lista de instrucciones, se **modela el mundo real como objetos**, igual que haría un ingeniero.

### ¿Qué es un objeto?

Un objeto es una entidad de software que tiene:

- **Propiedades** (datos que describe): nombre, precio, efecto…
- **Comportamiento** (cosas que sabe hacer): calcular su coste, aplicar su efecto, generar su etiqueta…

En este proyecto, el objeto central es la clase `Upgrade`.

---

## 🔷 La clase `Upgrade` — El corazón del sistema

```gdscript
class_name Upgrade
extends Node
```

Esta declaración le dice a Godot: *"existe un nuevo tipo de objeto en el mundo llamado Upgrade"*. A partir de ese momento, se puede crear tantos upgrades como se quiera, cada uno con sus propios datos.

### Propiedades del objeto

| Propiedad | Tipo | Para qué sirve |
|---|---|---|
| `id` | String | Identificador único (p. ej. `"cursor"`) |
| `display_name` | String | Nombre que ve el jugador |
| `description` | String | Texto explicativo del efecto |
| `base_cost` | float | Precio inicial en cookies |
| `cost_multiplier` | float | Factor por el que sube el precio cada compra |
| `effect_value` | float | Cuántas cookies produce por segundo |
| `times_purchased` | int | Cuántas veces se ha comprado |

### El precio escala de forma exponencial

Una de las mecánicas más importantes del juego es que **cuanto más veces compras una mejora, más cara se vuelve**. Esto se implementa con una fórmula matemática:

```
precio_actual = precio_base × multiplicador ^ veces_comprado
```

Por ejemplo, si el *Cursor* cuesta 15 cookies y tiene un multiplicador de 1.15:

| Compra nº | Precio |
|---|---|
| 1ª | 15 cookies |
| 2ª | 17.25 cookies |
| 3ª | 19.83 cookies |
| 10ª | 60.68 cookies |

Este tipo de progresión **exponencial** es el mismo modelo matemático que usan los bancos para calcular intereses compuestos o los epidemiólogos para modelar el crecimiento de una enfermedad. Aquí se aplica al diseño de videojuegos.

### El constructor estático

```gdscript
static func create(p_id, p_name, p_desc, p_cost, p_effect, p_multiplier) -> Upgrade
```

Un **constructor** es un método especial que fabrica objetos. En lugar de escribir 6 líneas de código cada vez que se quiere crear un upgrade, se llama a este método en una sola línea:

```gdscript
Upgrade.create("cursor", "Cursor", "+1 cookie/clic", 15.0, 1.0)
```

Esto es **encapsulación**: la complejidad de crear el objeto queda oculta dentro de la clase. Quien usa la clase no necesita saber cómo funciona por dentro.

### Las señales — comunicación entre objetos

```gdscript
signal purchased(upgrade: Upgrade)
```

Las **señales** son el sistema de comunicación entre objetos en Godot. Cuando un upgrade se compra, emite una señal que puede escuchar cualquier otro objeto del juego. Esto permite que los objetos se comuniquen sin conocerse directamente, otro principio fundamental: el **bajo acoplamiento**.

---

## 🖥️ El controlador `background.gd` — La lógica de la interfaz

```gdscript
extends Control
```

Este script gestiona todo lo que ocurre en pantalla. Es el **controlador** del sistema, en el sentido del patrón de diseño MVC (*Model-View-Controller*), uno de los patrones más enseñados en las asignaturas de Ingeniería del Software.

### El estado del juego

```gdscript
var cookies: float = 0.0
var cookies_per_second: float = 0.0
var upgrades: Array[Upgrade] = []
var upgrade_buttons: Array[Button] = []
```

Estas cuatro variables contienen **todo el estado del juego** en un momento dado. Esta es la idea de **estado centralizado**: en lugar de tener los datos dispersos por todo el código, se guardan en un único lugar controlado. Es el mismo principio que usa Redux en aplicaciones web o los sistemas de gestión de estado en aplicaciones móviles.

Los arrays `upgrades` y `upgrade_buttons` son **paralelos**: el botón en la posición 0 corresponde al upgrade en la posición 0, el botón en la posición 1 al upgrade en la posición 1, y así sucesivamente. Esto es una **estructura de datos** básica pero efectiva.

### El bucle del juego — `_process(delta)`

```gdscript
func _process(delta: float) -> void:
	if cookies_per_second > 0.0:
		cookies += cookies_per_second * delta
		_update_cookie_label()
```

Esta función se ejecuta **60 veces por segundo** (o más, dependiendo del hardware). El parámetro `delta` es el tiempo transcurrido desde la última ejecución, expresado en segundos.

La fórmula `cookies += cookies_per_second * delta` es un concepto de cálculo: una **integral discreta**. En lugar de calcular cuántas cookies se producen exactamente cada segundo, se calcula cuántas corresponden al pequeño fragmento de tiempo `delta`. El resultado es una producción **continua y fluida**, independiente de la velocidad del ordenador.

### Generación dinámica de botones

```gdscript
func _populate_upgrade_buttons() -> void:
	for upgrade in upgrades:
		var btn := Button.new()
		btn.text = upgrade.get_button_label()
		btn.pressed.connect(_on_upgrade_button_pressed.bind(upgrade, btn))
		upgrade_vbox.add_child(btn)
		upgrade_buttons.append(btn)
```

Los botones **no están dibujados manualmente en el editor**. Se generan mediante código en tiempo de ejecución, recorriendo el array de upgrades. Esto es **generación procedural de interfaz**: si se añade un nuevo upgrade al array, el botón aparece automáticamente en pantalla sin tocar nada más.

La línea `btn.pressed.connect(...)` conecta el evento de clic del botón con una función del controlador. Esto es **programación orientada a eventos**, el modelo que usan todas las interfaces gráficas modernas, desde aplicaciones web hasta apps de móvil.

### El sistema de habilitación de botones

```gdscript
func _refresh_button_states() -> void:
	for i in upgrades.size():
		upgrade_buttons[i].disabled = cookies < upgrades[i].get_current_cost()
```

Esta función recorre todos los botones y los activa o desactiva según si el jugador puede permitirse la compra. Se ejecuta **cada vez que cambia el número de cookies**: al hacer clic en la cookie y en cada frame de producción pasiva.

El resultado es una interfaz que **reacciona en tiempo real** al estado del juego, sin que el jugador tenga que hacer nada. Esto es el núcleo del diseño de interfaces reactivas.

---

## 🔄 Flujo completo de una partida

A continuación se describe el flujo de ejecución completo del programa:

```
1. El juego arranca
		↓
2. _ready() se ejecuta una vez
		↓
3. Se crean 5 objetos Upgrade en memoria (con sus datos)
		↓
4. Se generan 5 botones en pantalla, todos desactivados
		↓
5. _process() empieza a ejecutarse 60 veces/segundo
		↓
6. El jugador hace clic en la cookie → _on_coockie_pressed()
		↓
7. cookies aumenta → _update_cookie_label() → _refresh_button_states()
		↓
8. Si cookies ≥ coste del primer upgrade → ese botón se activa
		↓
9. El jugador hace clic en el upgrade → _on_upgrade_button_pressed()
		↓
10. Upgrade.try_purchase() verifica el saldo, descuenta cookies,
	incrementa times_purchased, emite señal "purchased"
		↓
11. cookies_per_second aumenta → la producción pasiva arranca
		↓
12. Desde ahora, _process() genera cookies automáticamente cada frame
		↓
13. El coste del upgrade sube (fórmula exponencial)
		↓
	Volver al paso 6 → el juego continúa indefinidamente
```

---

## 📚 Conceptos de Ingeniería Informática aplicados

Este proyecto no es solo un juego. Es una demostración práctica de los fundamentos que se estudian en los primeros cursos de la carrera:

| Concepto | Dónde aparece en el proyecto |
|---|---|
| **Programación Orientada a Objetos** | La clase `Upgrade` con propiedades, métodos y señales |
| **Encapsulación** | El constructor `Upgrade.create()` oculta la complejidad de construcción |
| **Abstracción** | `get_button_label()` devuelve texto formateado sin exponer cómo lo construye |
| **Arrays y estructuras de datos** | Arrays paralelos de upgrades y botones |
| **Funciones matemáticas** | Progresión exponencial del coste, integral discreta para producción |
| **Programación orientada a eventos** | Los botones conectados a callbacks mediante señales |
| **Separación de responsabilidades** | `upgrade.gd` gestiona datos, `background.gd` gestiona la interfaz |
| **Patrón MVC** | Modelo (Upgrade), Vista (VBoxContainer), Controlador (background.gd) |
| **Bucle de juego** | `_process(delta)` como base de todos los sistemas en tiempo real |
| **Estado del sistema** | Variables centralizadas que describen el juego en cada instante |

---

## 🛠️ Tecnología utilizada

**Godot 4.6** es un motor de videojuegos de código abierto, gratuito y de nivel profesional. Es usado por estudios independientes de todo el mundo y está escrito en C++. El lenguaje de scripting nativo, **GDScript**, es de tipado estático y orientado a objetos, diseñado específicamente para desarrollo de videojuegos.

A diferencia de los motores de pago como Unity o Unreal Engine, Godot no cobra royalties y tiene una comunidad muy activa. Grandes estudios indie han lanzado títulos exitosos con él.

---

*Desarrollado con fines educativos. La arquitectura del proyecto sigue los principios de diseño de software enseñados en el Grado en Ingeniería Informática.*
