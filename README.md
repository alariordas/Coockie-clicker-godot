# 🍪 ¡Misión: Cookie Clicker! 🚀

¡Hola, Programador/a! 👋 

Hemos estado construyendo un juego súper chulo donde tienes que hacer clic en una galleta gigante para hacerte rico. Pero tenemos un problema: **¡El programador anterior se fue a comer galletas y dejó el código a medias!**

Tu misión de hoy es arreglar el código para que el juego funcione y podamos empezar a jugar.

---

## 🛠️ Tu Misión (Lo que tienes que hacer)

Abre el archivo llamado `background.gd`. Si miras el código, verás unos carteles enormes que dicen **👉 ¡TU TURNO! 👈**. 

Ahí es donde necesitas usar tus poderes de programador. Tienes **2 misiones principales**:

### 🎯 Misión 1: ¡La tienda está medio vacía!
Si miras dentro de la función `_init_upgrades()`, verás que la tienda solo vende el *Cursor*, la *Abuela* y la *Granja*. ¡Pero necesitamos cosas más potentes para ganar galletas!

**Tu trabajo:** Añade dos líneas más de código usando la "receta" que te hemos dejado.
1. Crea una **Mina** (mine), que se llame "Mina", diga "+47 cookies/seg", cueste `2000.0` y dé `47.0`.
2. Crea una **Fábrica** (factory), que se llame "Fábrica", diga "+260 cookies/seg", cueste `7000.0` y dé `260.0`.

*(Pista: Fíjate cómo están escritas las 3 primeras y hazlo exactamente igual. ¡No te olvides de la coma al final!)*

### 🎯 Misión 2: ¡Los botones son invisibles!
Dentro de la función `_populate_upgrade_buttons()`, el código crea los botones mágicamente... ¡pero se le olvidó ponerlos en la pantalla!

**Tu trabajo:** Escribe las dos líneas que faltan para que el juego sepa dónde poner el botón y cómo guardarlo.
1. Añade el botón a la caja que los ordena en pantalla escribiendo: `upgrade_vbox.add_child(btn)`
2. Guarda ese botón en la lista del juego escribiendo: `upgrade_buttons.append(btn)`

---

## 🧠 Diccionario de Programador
Si ves palabras raras en el código, ¡no te asustes! Aquí tienes lo que significan:

* **Variable (`var`):** Es como una caja con un nombre donde guardamos cosas. Por ejemplo, `var cookies = 0` es una caja llamada "cookies" que dentro tiene un cero.
* **Array (`[]`):** Es como una mochila donde en lugar de guardar una sola cosa, puedes guardar una lista entera de cosas (como muchos botones a la vez).
* **VBoxContainer:** Es una caja especial de Godot que sirve para que, si metes varios botones dentro, se ordenen solos uno debajo del otro, sin amontonarse.
* **`delta`:** Es el tiempo mágico. Nos ayuda a calcular que las galletas sumen poquito a poco en cada fotograma del juego.
* **`append`:** Significa "Añadir al final de la lista".
* **`add_child`:** Significa "Añade un hijo". En Godot, los menús son como árboles genealógicos: la pantalla es el padre, y los botones son los hijos que van dentro.

---

## 🏆 ¿Terminaste?
Si escribiste las líneas que faltaban, ¡dale al botón de **Play (▶️)** arriba a la derecha! 
Haz muchos clics en la galleta y comprueba si tu tienda funciona y los botones se iluminan cuando tienes suficientes galletas.

**¡A hornear se ha dicho!** 🍪👨‍💻👩‍💻
