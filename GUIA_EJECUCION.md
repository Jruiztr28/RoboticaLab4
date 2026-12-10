# Guía de ejecución - Laboratorio 04 (ROS 2 Lyrical + Turtlesim)

Esta guía está pensada para correr el laboratorio en el computador con **Ubuntu 26.04 LTS y ROS 2 Lyrical Luth**, tomar todas las evidencias y subirlas al repositorio. Sigan los pasos en orden: en cada uno dice qué escribir, qué deben ver y qué hacer si no lo ven.

> **Convención:** las líneas que empiezan sin `$` se copian y pegan tal cual en la terminal. Para pegar en la terminal de Ubuntu se usa **Ctrl+Shift+V** (no Ctrl+V). Para abrir una terminal nueva: **Ctrl+Alt+T**.

---

## Parte 0. Lo que hace Juan antes (desde Windows)

1. Entrar a https://github.com/new y crear el repositorio **`RoboticaLab4`** (público, sin README, sin .gitignore, sin licencia).
2. En la página del repositorio vacío, dar clic en **"uploading an existing file"**, arrastrar **todo el contenido** de la carpeta `RoboticaLab4` (el README, `GUIA_EJECUCION.md` y las carpetas `my_turtle_controller`, `scripts`, `evidencias`) y dar clic en **Commit changes**.
   - Verificar que en GitHub se vea la carpeta `my_turtle_controller/my_turtle_controller/move_turtle.py`. Si GitHub no subió alguna carpeta vacía no pasa nada; el script de evidencias la crea.
3. Ir a **Settings → Collaborators → Add people** y agregar a **`carlosguzmans`**. Carlos debe aceptar la invitación que le llega al correo (o en https://github.com/notifications).

---

## Parte 1. Preparar el computador (una sola vez)

### 1.1 Verificar ROS 2

Abrir una terminal (**Ctrl+Alt+T**) y ejecutar:

```bash
source /opt/ros/lyrical/setup.bash
printenv ROS_DISTRO
```

**Deben ver:** `lyrical`. Si sale vacío o `ros2: command not found`, ROS 2 no está instalado; seguir la guía del curso [Instalación ROS 2 Lyrical](https://github.com/labsir-un/Robotica_2026-II_Instalacion_ROS2_Lyrical_Ubuntu_26.04).

### 1.2 Instalar lo necesario

```bash
sudo apt update
sudo apt install -y ros-lyrical-turtlesim ros-lyrical-rqt ros-lyrical-rqt-graph \
    ros-lyrical-rqt-common-plugins python3-colcon-common-extensions git
```

Pide la contraseña de Linux (al escribirla no se ven los caracteres, es normal). Si dice `0 actualizados, 0 nuevos se instalarán`, ya estaba todo instalado.

### 1.3 Hacer que cada terminal cargue ROS automáticamente

```bash
grep -q "source /opt/ros/lyrical/setup.bash" ~/.bashrc || echo "source /opt/ros/lyrical/setup.bash" >> ~/.bashrc
grep -q "ros2_ws/install/setup.bash" ~/.bashrc || echo '[ -f ~/ros2_ws/install/setup.bash ] && source ~/ros2_ws/install/setup.bash' >> ~/.bashrc
source ~/.bashrc
```

Esto evita tener que escribir los `source` en cada terminal nueva. (Los comandos `grep -q ... ||` solo agregan la línea si no existía.)

---

## Parte 2. Descargar el código en el workspace

### 2.1 Apartar el paquete de clase (si existe)

En clase se creó `~/ros2_ws/src/my_turtle_controller`. Nuestro repositorio trae un paquete con el **mismo nombre**, y `colcon` no permite dos paquetes iguales. Se mueve el de clase fuera del workspace (no se borra):

```bash
mkdir -p ~/ros2_ws/src
[ -d ~/ros2_ws/src/my_turtle_controller ] && mv ~/ros2_ws/src/my_turtle_controller ~/my_turtle_controller_clase
rm -rf ~/ros2_ws/build/my_turtle_controller ~/ros2_ws/install/my_turtle_controller
```

No muestra nada si todo salió bien.

### 2.2 Clonar el repositorio dentro de `src`

```bash
cd ~/ros2_ws/src
git clone https://github.com/Jruiztr28/RoboticaLab4.git
ls RoboticaLab4
```

**Deben ver:** `evidencias  GUIA_EJECUCION.md  my_turtle_controller  README.md  scripts`.

> Si el repositorio es privado, `git clone` pide usuario y contraseña: en "Password" no sirve la contraseña normal de GitHub, se necesita un token (ver Parte 6.1).

---

## Parte 3. Compilar

```bash
cd ~/ros2_ws
colcon build --symlink-install --packages-select my_turtle_controller
source install/setup.bash
```

**Deben ver** algo como:

```text
Starting >>> my_turtle_controller
Finished <<< my_turtle_controller [1.5s]

Summary: 1 package finished [1.9s]
```

Comprobar que ROS 2 encuentra los dos ejecutables:

```bash
ros2 pkg executables my_turtle_controller
```

**Deben ver:**

```text
my_turtle_controller move_turtle
my_turtle_controller turtle_follower
```

> Si `colcon build` falla con un error de `setuptools` o de `develop`, compilen sin enlaces simbólicos: `rm -rf build/my_turtle_controller install/my_turtle_controller && colcon build --packages-select my_turtle_controller`. En ese caso hay que volver a compilar cada vez que cambien el código.

---

## Parte 4. Ejecutar el laboratorio

Se usan **dos terminales** (más una tercera para las evidencias). Organícenlas para ver al mismo tiempo la ventana de turtlesim y la terminal 2.

### 4.1 Terminal 1: simulador + seguidor

```bash
ros2 launch my_turtle_controller lab4.launch.py
```

**Deben ver:**
- Se abre la ventana azul **TurtleSim** con una tortuga en el centro.
- Casi de inmediato aparece una **segunda tortuga abajo a la izquierda** (`turtle2`).
- En la terminal, mensajes como:

```text
[turtle_follower-2] [INFO] ... Seguidor iniciado: turtle2 seguira a turtle1.
[turtle_follower-2] [INFO] ... Tortuga "turtle2" creada con /spawn en (1.5, 1.5).
```

- `turtle2` camina hacia `turtle1` y se detiene a 1 unidad de distancia.

Dejen esta terminal abierta (no escriban nada en ella).

### 4.2 Terminal 2: control por teclado

Abrir otra terminal (**Ctrl+Alt+T**):

```bash
ros2 run my_turtle_controller move_turtle
```

**Deben ver** la tabla de ayuda:

```text
================ Lab 04 - move_turtle ================
  Flechas      : mover (↑ adelante, ↓ atras, ← izq, → der)
  s / t        : cuadrado / triangulo equilatero
  r            : reiniciar posicion       p : lapiz on/off
  a            : trayectoria automatica   q : detener
  w            : ir al inicio del renglon para escribir letras
  J D C G      : letras (tambien j d c g)
  Shift+R T S  : letras R, T, S (Bloq Mayus APAGADO)
  h            : ayuda                Ctrl+C : salir
...
```

> **MUY IMPORTANTE:** las teclas se escriben **en esta terminal 2**, no en la ventana de turtlesim. Antes de presionar teclas, den **un clic dentro de la terminal 2** para que tenga el foco. Las teclas no se ven escritas en pantalla (es normal). Verifiquen que el **Bloq Mayús esté apagado**.

### 4.3 Recorrido de pruebas y capturas

Hagan las pruebas en este orden. Al final de cada una tomen la captura indicada con la tecla **Impr Pant (Print Screen)**: se abre la herramienta de captura de Ubuntu; elijan **Ventana** o **Selección**, capturen la ventana de turtlesim (si cabe, también la terminal 2) y guarden. Las capturas quedan en `~/Imágenes/Capturas de pantalla/` (o `~/Pictures/Screenshots/`). Después las renombran como dice la tabla (Parte 5).

| # | Teclas (en la terminal 2) | Qué debe pasar | Captura |
|:-:|---|---|---|
| 1 | Mantener ↑ un momento, luego ←, luego ↑, luego → y ↓ | La tortuga avanza, gira y retrocede dejando una línea blanca. Al soltar la tecla se detiene en ~0.5 s. `turtle2` la sigue sin dibujar. | `01_movimiento_manual.png` |
| 2 | `r` y luego `s` | La tortuga vuelve al centro, se borra todo y dibuja un **cuadrado** de lado 3 girando a la izquierda (≈14 s). En la terminal: `Figura terminada (v=1.50 u/s, t_lado=2.00 s, ...)`. | `02_cuadrado.png` |
| 3 | `r` y luego `t` | Dibuja un **triángulo equilátero** (≈12 s). | `03_triangulo.png` |
| 4 | `r` y luego `a`; esperar unos 20 s; luego `q` | La tortuga recorre la ventana en líneas rectas y, al acercarse a un borde, se detiene, gira hacia adentro y sigue. **Nunca toca la pared.** Con `q` se detiene: `Tortuga detenida.` | `04_trayectoria_automatica.png` (antes de `q`) |
| 5 | `r`, luego `p`, mover con ↑ y ←, luego `p` otra vez y mover con ↑ | Con el lápiz apagado (`Lapiz DESACTIVADO.`) se mueve sin dejar rastro; al encenderlo vuelve a dibujar. | `05_reinicio_lapiz.png` |
| 6 | `r`, luego `w`, luego `J` `D` **Shift+R** **Shift+T** `C` `G` **Shift+S** (se pueden escribir seguidas, se encolan) | La tortuga va sin dibujar a la esquina superior izquierda y escribe **JDRTCGS** en una línea (≈1 min). En la terminal: `Dibujando la letra J ...`, `Letra J terminada.`, etc. | `06_letras.png` |
| 7 | Mover con flechas o con `a` | `turtle2` (la segunda tortuga) persigue a `turtle1` y se detiene cerca de ella. Capturen con las dos tortugas visibles y en movimiento. | `07_lider_seguidor.png` |

> Si presionan `s`, `t` o `r` en minúscula **mientras** se dibujan letras, se cancela la palabra y se ejecuta la acción. Para letras R, T y S siempre con **Shift**.

**Si algo se ve mal:** `q` detiene todo y `r` reinicia. Para cerrar un nodo: **Ctrl+C** en su terminal. `move_turtle` deja la tortuga quieta y devuelve la terminal a la normalidad.

### 4.4 Terminal 3: evidencias de consola (con todo corriendo)

Con las terminales 1 y 2 aún abiertas, abrir una tercera terminal:

```bash
cd ~/ros2_ws/src/RoboticaLab4
bash scripts/capturar_evidencias.sh
```

**Deben ver:**

```text
Capturando salidas de consola...
  -> evidencias/consola/01_node_list.txt
  -> evidencias/consola/02_topic_list.txt
  ...
README.md actualizado: 9 bloques de consola insertados.
```

El script ejecutó `ros2 node list`, `ros2 topic list`, `ros2 topic echo /turtle1/pose`, `ros2 topic info /turtle1/cmd_vel`, `ros2 service list` y `ros2 node info`, guardó cada salida en `evidencias/consola/` y **la pegó automáticamente en el README**. Revisen que `01_node_list.txt` contenga `/turtle_controller`, `/turtle_follower` y `/turtlesim`:

```bash
cat evidencias/consola/01_node_list.txt
```

Para la captura de terminal que también pide la guía, ejecuten a mano en esta misma terminal:

```bash
ros2 node list
ros2 topic list
ros2 topic info /turtle1/cmd_vel
ros2 service list
```

y tomen una captura de la terminal → `09_comandos_terminal.png`. (Si quieren mostrar `ros2 topic echo /turtle1/pose`, ejecútenlo mientras mueven la tortuga y deténganlo con **Ctrl+C**.)

### 4.5 rqt_graph

En la terminal 3:

```bash
rqt_graph
```

**Deben ver** una ventana con óvalos (nodos) y rectángulos (tópicos). Para que se vea completo:

1. En el menú desplegable de arriba a la izquierda elegir **"Nodes/Topics (all)"**.
2. Desmarcar las casillas de **Hide** (sobre todo "Dead sinks" y "Leaf topics") si algo no aparece.
3. Dar clic en el botón de **refrescar** (flechas circulares, arriba a la izquierda).

Debe verse: `/turtle_controller → /turtle1/cmd_vel → /turtlesim`, `/turtle_follower → /turtle2/cmd_vel → /turtlesim` y `/turtlesim → /turtle1/pose → /turtle_controller` y `/turtle_follower`. Capturar la ventana → `08_rqt_graph.png`.

Si `rqt_graph` no se encuentra, usar `ros2 run rqt_graph rqt_graph`.

---

## Parte 5. Poner las capturas en el repositorio

Los nombres tienen que ser **exactamente** estos (el README ya los tiene enlazados):

```text
evidencias/01_movimiento_manual.png
evidencias/02_cuadrado.png
evidencias/03_triangulo.png
evidencias/04_trayectoria_automatica.png
evidencias/05_reinicio_lapiz.png
evidencias/06_letras.png
evidencias/07_lider_seguidor.png
evidencias/08_rqt_graph.png
evidencias/09_comandos_terminal.png
```

La forma más fácil es abrir la carpeta de capturas con el explorador de archivos, renombrar cada imagen (clic derecho → Renombrar, o F2) y moverla a `Carpeta personal → ros2_ws → src → RoboticaLab4 → evidencias`. Desde la terminal sería, por ejemplo:

```bash
mv ~/Imágenes/Capturas\ de\ pantalla/"Captura desde 2026-12-11 10-15-30.png" ~/ros2_ws/src/RoboticaLab4/evidencias/02_cuadrado.png
```

Verificar:

```bash
ls ~/ros2_ws/src/RoboticaLab4/evidencias
```

---

## Parte 6. Subir todo a GitHub

### 6.1 Iniciar sesión en GitHub desde la terminal (una sola vez)

Opción recomendada, con la herramienta oficial `gh`:

```bash
sudo apt install -y gh
gh auth login
```

Responder: **GitHub.com** → **HTTPS** → **Yes** (autenticar git) → **Login with a web browser**. Copiar el código de 8 caracteres que muestra, presionar Enter, pegarlo en el navegador y autorizar.

Configurar el nombre del autor de los commits:

```bash
git config --global user.name "Carlos Guzmán Sandoval"
git config --global user.email "CORREO_DE_GITHUB_DE_CARLOS"
```

### 6.2 Commit y push

```bash
cd ~/ros2_ws/src/RoboticaLab4
git status
git add README.md evidencias
git commit -m "Evidencias de ejecucion en ROS 2 Lyrical"
git push
```

**Deben ver** al final algo como `main -> main`. Abran el repositorio en GitHub y verifiquen que el README muestre las imágenes, las salidas de consola y el diagrama de flujo.

> **Plan B si `git push` no funciona:** comprimir la carpeta `evidencias` y el `README.md` y enviárselos a Juan, que los sube desde la web con **Add file → Upload files**.

---

## Parte 7. Video (máximo 10 minutos)

Grabar la pantalla en Ubuntu: **Ctrl+Shift+Alt+R** inicia y detiene la grabación (o **Impr Pant** → botón de video). El archivo queda en `~/Vídeos/Screencasts/`. Conviene grabar la demostración por partes y unirlas después.

| Tiempo | Sección | Contenido |
|---|---|---|
| 0:00 - 0:20 | Introducción oficial LabSIR | Video de introducción del laboratorio (enlace en la guía del lab) |
| 0:20 - 0:50 | Presentación del equipo | Diapositiva con nombres y aportes de cada integrante |
| 0:50 - 3:30 | Análisis y código | Estructura del paquete; `KeyboardReader` (cbreak + select); timer de 50 Hz y cola de pasos (por qué no bloquea); cuadrado y triángulo con v, w y tiempos; letras con lazo cerrado; nodo seguidor y su ley de control |
| 3:30 - 7:00 | Demostración | Compilar, `ros2 launch`, `ros2 run`, flechas, `s`, `t`, `r`, `p`, `a` y `q`, `w` + JDRTCGS, líder-seguidor |
| 7:00 - 8:45 | Arquitectura ROS 2 | `ros2 node list`, `topic list`, `topic echo`, `topic info`, `service list` y `rqt_graph`, explicando qué se ve |
| 8:45 - 10:00 | Conclusiones | Conclusiones, reflexiones y aprendizajes del equipo |

---

## Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `Package 'my_turtle_controller' not found` | Falta `source ~/ros2_ws/install/setup.bash` en esa terminal (o compilar, Parte 3). |
| `Duplicate package names not supported` al compilar | Sigue existiendo el paquete de clase en `src`. Repetir la Parte 2.1. |
| Las teclas no hacen nada | El foco está en la ventana de turtlesim u otra terminal. Dar clic en la terminal 2. |
| `R`, `T` o `S` hacen reinicio, triángulo o cuadrado | Se escribieron en minúscula. Usar **Shift**. Si es al revés, el **Bloq Mayús** está encendido. |
| Aviso `La entrada estandar no es una terminal` | Se lanzó `move_turtle` desde un launch. Debe ejecutarse con `ros2 run` en su propia terminal. |
| No aparece `turtle2` | Revisar la terminal 1: debe decir `Tortuga "turtle2" creada`. Si el launch no está corriendo, ejecutar aparte `ros2 run my_turtle_controller turtle_follower`. |
| `ros2 node list` no muestra los nodos | Reiniciar el daemon: `ros2 daemon stop && ros2 daemon start` y repetir. |
| Nodos duplicados o comportamientos raros | Quedó una ejecución vieja abierta. Cerrar todas las terminales con Ctrl+C y empezar de nuevo. |
| `No module named 'turtlesim_msgs'` | No se está usando Lyrical (`printenv ROS_DISTRO`). El código intenta usar `turtlesim` como respaldo. |
| La terminal quedó sin mostrar lo que se escribe | `move_turtle` se cerró de forma anormal. Escribir `reset` y Enter (aunque no se vea). |
| Quiero ejecutar sin launch | Tres terminales: `ros2 run turtlesim turtlesim_node`, `ros2 run my_turtle_controller turtle_follower`, `ros2 run my_turtle_controller move_turtle`. |
