# Tutorial guiado — Ansible desde cero (≈60 minutos)

Este documento es el **recorrido principal** del curso: 15 pasos, uno a la
vez, pensados para quien nunca usó Ansible, Docker, SSH ni la terminal de
Linux de forma seria. Cada paso sigue el mismo formato:

1. **Qué vamos a hacer**
2. **Por qué lo hacemos**
3. **Dónde ejecutamos el comando**
4. **Comando**
5. **Significado de sus parámetros**
6. **Resultado esperado**
7. **Interpretación del resultado**
8. **Error frecuente y solución** (si corresponde)

No avances al siguiente paso hasta que el resultado coincida con lo
esperado. Si algo no coincide, revisa el error frecuente y su solución; si
continúa, consulta la [guía del instructor](instructor/CLASE_60_MINUTOS.md).
Este tutorial reúne el recorrido necesario para la clase.

Los resultados esperados muestran el formato que deberías ver; los datos
variables (por ejemplo, PID, orden de hosts y versiones) pueden cambiar.
Solo las salidas identificadas como evidencia registrada corresponden a
ejecuciones conservadas en [`evidence/`](evidence/).

## Checklist antes de empezar

- [ ] Tengo Docker, Docker Compose, Ansible y un cliente SSH instalados
      (consulta [docs/instalacion.md](docs/instalacion.md) si no).
- [ ] Estoy parado en la carpeta del proyecto (`cd ansible-lab`).
- [ ] Tengo dos terminales abiertas (una para comandos, otra libre para
      mirar logs si algo falla).

---

## PASO 01 — Verificar Python, Ansible, Docker y SSH

**Qué vamos a hacer:** confirmar que las 4 herramientas base están
instaladas y funcionando, antes de tocar nada del laboratorio.

**Por qué:** si algo falla más adelante, queremos saber desde el principio
si la causa es "falta una herramienta" y no otra cosa.

**Dónde:** terminal del anfitrión (Linux, o Ubuntu dentro de WSL2 si usas
Windows), parado en la carpeta raíz del proyecto.

**Comando:**
```bash
bash scripts/01-verificar-requisitos.sh
```

**Parámetros:** ninguno — el script solo lee tu sistema, no lo modifica.

**Resultado esperado:** una versión de OpenSSH y un resumen `PASS` si
están instaladas todas las herramientas.
```
OpenSSH_10.2p1 Ubuntu-2ubuntu3.8, OpenSSL 3.5.5 27 Jan 2026

Resultado general: PASS — el entorno cumple los requisitos mínimos.
```

**Interpretación:** el script comprueba, uno por uno, que existan `python3`,
`ansible`, `docker`, `docker compose` y `ssh`, y termina con un resumen
único (`PASS`/`FALLO`).

**Error frecuente:** `orden no encontrada` para `docker` o `ansible` →
alguna herramienta no está instalada o no está en tu `PATH` (la lista de
carpetas donde el shell busca programas). Revisa
[docs/instalacion.md](docs/instalacion.md).

Los requisitos por sistema operativo están en
[docs/instalacion.md](docs/instalacion.md).

---

## PASO 02 — Ejecutar el primer ping de Ansible contra localhost

**Qué vamos a hacer:** usar Ansible por primera vez, sin ningún servidor
remoto todavía — contra tu propia máquina, usando la conexión local.

**Por qué:** confirma que Ansible en sí funciona, antes de meter la
complejidad de conectarse a otra máquina por SSH.

**Dónde:** terminal del anfitrión, cualquier carpeta.

**Comando:**
```bash
ansible localhost -c local -m ansible.builtin.ping
```

**Parámetros:**
- `localhost`: el "host" contra el que actuamos — aquí, tu propia máquina.
- `-c local`: le indica a Ansible que ejecute la tarea localmente, sin
  intentar abrir una conexión SSH hacia tu propia máquina.
- `-m ansible.builtin.ping`: qué **módulo** (la unidad mínima de trabajo de
  Ansible) ejecutar. `ping` no comprueba la red: solo confirma que Ansible
  puede ejecutar código Python ahí.

**Resultado esperado:**
```
localhost | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

**Interpretación:**
- `"changed": false`: el módulo `ping` nunca modifica nada.
- `"ping": "pong"`: la respuesta que confirma que todo funcionó.

**Pregunta para pensar:** ¿por qué un módulo que solo revisa conectividad
se llama igual que el comando de red `ping` del sistema operativo, pero es
un programa completamente distinto?

Conceptos relacionados: [docs/fundamentos.md](docs/fundamentos.md).

---

## PASO 03 — Crear e inspeccionar un servidor Docker (a mano)

**Qué vamos a hacer:** crear UN contenedor Linux manualmente con
`docker run`, y mirar por dentro. Este contenedor didáctico es distinto de
los tres nodos simulados que Compose creará después.

**Por qué:** entender "a mano" qué es un contenedor hace que la forma
automática, después, tenga sentido en vez de ser magia.

**Dónde:** terminal del anfitrión.

**Comando:**
```bash
docker ps -a --filter name=ansible-lab-node01
```

Si el contenedor **no aparece**, créalo:
```bash
docker run -dit --name ansible-lab-node01 ubuntu:24.04 bash
```

Si ya aparece, **no repitas `docker run`**: Docker rechazará el nombre
duplicado. Si su estado es `Exited`, arráncalo; si está `Up`, úsalo tal
cual:
```bash
docker start ansible-lab-node01   # Solo si el estado era Exited
```

Luego inspecciona el contenedor:
```bash
docker exec ansible-lab-node01 cat /etc/os-release
docker exec ansible-lab-node01 bash -c "which python3 || echo 'python3 NO instalado'"
docker exec ansible-lab-node01 bash -c "which sshd || echo 'sshd NO instalado'"
```

**Parámetros:**
- `-d`: *detached*, corre en segundo plano.
- `-i` `-t`: mantiene una terminal interactiva lista para usar.
- `--name`: le damos un nombre fijo, en vez de uno aleatorio.
- `docker exec`: ejecuta un comando DENTRO de un contenedor que ya existe
  (distinto de `docker run`, que crea uno nuevo).
- `docker ps -a`: lista contenedores activos y detenidos; el filtro permite
  comprobar si el nombre ya está ocupado antes de crearlo.

**Resultado esperado en un contenedor recién creado:** Ubuntu 24.04 y:
```
python3 NO instalado
sshd NO instalado
```
El número exacto de versión menor de Ubuntu puede cambiar.

**Interpretación:** en un contenedor recién creado, Ubuntu está "al
desnudo": ni siquiera tiene lo mínimo que Ansible necesita (Python). Esto
es intencional; lo contrastaremos con los nodos simulados. Si reutilizas
uno de una clase anterior, puede que Python ya esté instalado y el
resultado sea distinto. Para volver al estado inicial, y solo si aceptas
perder los datos de ese contenedor, ejecuta:
```bash
docker rm -f ansible-lab-node01
docker run -dit --name ansible-lab-node01 ubuntu:24.04 bash
```

**Error frecuente:** `docker: command not found` o `permission denied` →
ver PASO 01 y [docs/instalacion.md](docs/instalacion.md).

Conceptos relacionados: contenedores e imágenes en
[docs/fundamentos.md](docs/fundamentos.md).

---

## PASO 04 — Generar claves SSH exclusivas del laboratorio

**Qué vamos a hacer:** crear un par de claves SSH que este laboratorio
usará para autenticar Ansible ante los nodos.

**Por qué:** Ansible se conectará por SSH sin contraseña. La clave pública
se copia dentro de la imagen Docker, así que debe existir antes de que
Compose construya los contenedores en el PASO 05.

**Dónde:** terminal del anfitrión, desde cualquier carpeta del proyecto.

**Comando:**
```bash
bash scripts/02-generar-claves.sh
```

**Parámetros:** ninguno. El script crea `.ssh/ansible_lab_ed25519` (clave
privada) y `.ssh/ansible_lab_ed25519.pub` (clave pública). Si el par ya
existe, lo conserva.

**Resultado esperado:** mensaje de generación y una huella de la clave
pública. Si el par ya existe, el script informa que lo conserva.

**Interpretación:** la clave privada identifica al cliente y no debe
compartirse; la pública se incluirá en `authorized_keys` dentro de cada
nodo. `.ssh/` está excluida de Git. Esta clave sin frase de contraseña es
solo para un entorno local descartable, nunca para producción.

**Error frecuente:** si el script indica que el par está incompleto, no
borres ni sobrescribas archivos sin revisarlos. La construcción del PASO 05
necesita ambos archivos.

---

## PASO 05 — Levantar el entorno reproducible con Docker Compose

**Qué vamos a hacer:** crear los tres nodos Linux simulados (`web01`,
`app01`, `db01`) de una sola vez, de forma declarativa.

**Por qué:** escribir tres veces el comando `docker run` a mano es tedioso
y propenso a errores. Docker Compose lee `compose.yaml`, que describe el
**estado deseado**, y crea los contenedores de forma consistente. Son
contenedores locales, no servidores físicos o máquinas virtuales.

**Dónde:** terminal del anfitrión, en la raíz del proyecto.

**Comando:**
```bash
docker compose up -d --build
docker compose ps
```

**Parámetros:**
- `up`: crear y arrancar los servicios definidos en `compose.yaml`.
- `-d`: en segundo plano.
- `--build`: construir las imágenes antes de arrancar (necesario la
  primera vez).

**Resultado esperado:**
```
NAME                PORTS
ansible-lab-web01   127.0.0.1:2201->22/tcp, 127.0.0.1:8091->80/tcp
ansible-lab-app01   127.0.0.1:2202->22/tcp, 127.0.0.1:8092->80/tcp
ansible-lab-db01    127.0.0.1:2203->22/tcp
```

**Interpretación:** los tres contenedores están `Up`, y cada puerto está
publicado **solo en `127.0.0.1`** — nadie fuera de tu máquina puede
alcanzarlos (ver [docs/seguridad.md](docs/seguridad.md)). `web01` y `app01` también
publican el puerto 80 (HTTP), que usaremos desde el PASO 10.

**Error frecuente:** si ves `0.0.0.0` en vez de `127.0.0.1` en algún
puerto, algo modificó `compose.yaml` incorrectamente — esto realmente
ocurrió una vez al construir este laboratorio (ver
`docs/fundamentos.md`).

---

**Comprobación de Python y SSH (terminal del anfitrión):**
```bash
docker exec ansible-lab-web01 bash -c "which python3 && python3 --version"
docker exec ansible-lab-web01 bash -c "ps aux | grep sshd | grep -v grep"
```

**Resultado esperado:** una ruta como `/usr/bin/python3`, una versión de
Python y un proceso `/usr/sbin/sshd -D -e`. La versión y el PID pueden
cambiar.

**Interpretación:** Python permite ejecutar la mayoría de módulos de
Ansible; `sshd` acepta la conexión SSH. El contenedor mínimo del PASO 03
no tiene esos componentes.

**Error frecuente:** `No such container` → el `compose up` no terminó
correctamente. Comprueba `docker compose ps` antes de continuar.

---

## PASO 06 — Comprender y validar el inventario y SSH

**Qué vamos a hacer:** leer dónde están los tres nodos y cómo conectarse,
y validar las identidades de sus servidores SSH.

**Por qué:** sin un **inventario**, Ansible no sabe que `web01`/`app01`/
`db01` existen. Y antes de conectarte por primera vez, SSH necesita
verificar que el servidor es quien dice ser (ver
[docs/seguridad.md](docs/seguridad.md)).

**Dónde:** terminal del anfitrión, raíz del proyecto.

**Comando:**
```bash
cat inventory/hosts.yml
bash scripts/03-validar-ssh.sh
ansible-inventory --graph
```

**Parámetros:** `--graph` muestra el inventario como árbol de grupos.

**Resultado esperado del script de SSH:** tres líneas `[PASS]`, una por
nodo. La evidencia registrada del árbol de inventario está en
[`evidence/evidencia-entorno.md`](evidence/evidencia-entorno.md):
```
[PASS] app01: la huella coincide con la clave real del contenedor
[PASS] db01: la huella coincide con la clave real del contenedor
[PASS] web01: la huella coincide con la clave real del contenedor

@all:
  |--@ungrouped:
  |--@lab:
  |  |--@webservers:
  |  |  |--web01
  |  |--@appservers:
  |  |  |--app01
  |  |--@dbservers:
  |  |  |--db01
```

**Interpretación:** `inventory/hosts.yml` es un archivo YAML que agrupa
los nodos en `webservers`/`appservers`/`dbservers` dentro del grupo `lab`.
El script compara la clave SSH recibida con la clave real dentro de cada
contenedor. Solo guarda las claves si las huellas coinciden; SSH mantiene
activa la verificación en las conexiones.

**Error frecuente:** si `03-validar-ssh.sh` falla después de reiniciar un
contenedor, su clave de host cambió intencionalmente. Vuelve a validar y
no conectes hasta que el script termine con éxito.

Conceptos relacionados: [docs/fundamentos.md](docs/fundamentos.md) y
[docs/seguridad.md](docs/seguridad.md).

---

## PASO 07 — Probar conectividad con Ansible Ping

**Qué vamos a hacer:** repetir el PASO 02, pero ahora contra los tres
nodos simulados, usando el inventario.

**Por qué:** confirma que TODO lo anterior (Docker, SSH, inventario) está
realmente conectado de punta a punta.

**Dónde:** terminal del anfitrión, raíz del proyecto.

**Comando:**
```bash
ansible lab -m ansible.builtin.ping
```

**Parámetros:** `lab` es el grupo del inventario que incluye los tres
nodos (en vez de `localhost` del PASO 02).

**Evidencia registrada:** la conexión a los tres nodos respondió con
`pong` en [`evidence/evidencia-entorno.md`](evidence/evidencia-entorno.md).
El formato esperado es:
```
web01 | SUCCESS => { "changed": false, "ping": "pong" }
app01 | SUCCESS => { "changed": false, "ping": "pong" }
db01  | SUCCESS => { "changed": false, "ping": "pong" }
```

**Interpretación:** Ansible se conectó por SSH a los tres, ejecutó Python
en cada uno, y confirmó. Esta vez no hay `[WARNING]` de inventario, porque
sí le dimos uno (`ansible.cfg` lo apunta automáticamente a
`inventory/hosts.yml`).

**Pregunta para pensar:** ¿qué pasaría si uno de los tres nodos
estuviera apagado? (Pista: pruébalo con `docker stop ansible-lab-db01` y
repite el comando — luego no olvides `docker start ansible-lab-db01` y
`bash scripts/03-validar-ssh.sh`, porque su clave de host se regenera.)

No continúes hasta que el ping responda en los tres nodos.

---

## PASO 08 — Ejecutar comandos Ad Hoc

**Qué vamos a hacer:** ejecutar órdenes puntuales de una sola línea contra
los tres nodos, sin escribir un playbook todavía.

**Por qué:** antes de escribir un archivo completo (playbook), es útil
saber que también puedes pedirle a Ansible una sola tarea concreta — esto
se llama modo **Ad Hoc**.

**Dónde:** terminal del anfitrión.

**Comando:**
```bash
ansible lab -m ansible.builtin.command -a "hostname"
ansible lab -m ansible.builtin.setup -a "filter=ansible_distribution*"
```

**Parámetros:**
- `-m ansible.builtin.command`: módulo que ejecuta un comando literal.
- `-a "hostname"`: los argumentos de ese módulo — aquí, qué comando correr.
- `ansible.builtin.setup`: el módulo que recolecta **facts** (datos del
  sistema) de cada servidor.

**Resultado esperado:**
```
web01 | CHANGED | rc=0 >>
web01
app01 | CHANGED | rc=0 >>
app01
```

**Interpretación:** `CHANGED` no significa que algo se rompió. Por
defecto, `command` suele reportar `changed` porque Ansible no puede
inferir si un comando arbitrario modificó el sistema. En un playbook se
puede controlar el reporte con `changed_when`; `creates` y `removes`
permiten condicionar la ejecución según exista un archivo. Para cambios
de estado, prefiere módulos que entiendan el recurso, como `apt` en el
PASO 10.

`command` no interpreta tuberías ni operadores del shell. Existe
`ansible.builtin.shell` si de verdad necesitas esos operadores. Consulta
[docs/fundamentos.md](docs/fundamentos.md).

---

## PASO 09 — Comprender YAML y crear el primer playbook

**Qué vamos a hacer:** escribir y ejecutar un **playbook**: un archivo
YAML que describe, paso a paso, lo que queremos lograr en los servidores.

**Por qué:** los comandos Ad Hoc del PASO 08 no se pueden guardar ni
reutilizar fácilmente. Un playbook sí — es la forma "seria" de trabajar
con Ansible.

**Dónde:** terminal del anfitrión, raíz del proyecto.

**Comando:**
```bash
cat playbooks/07-primer-playbook.yml
ansible-playbook playbooks/07-primer-playbook.yml
```

**Parámetros:** ninguno adicional — `ansible-playbook` simplemente recibe
la ruta al archivo.

**Resultado esperado:**
```
TASK [Copiar un archivo de bienvenida con contenido generado por Jinja2] ***
changed: [web01]
changed: [app01]
changed: [db01]
PLAY RECAP ***
web01 : ok=5 changed=2 ...
```
Si es la primera ejecución en contenedores sin esos archivos, se esperan
cambios; si ya habías ejecutado este playbook, es normal que las tareas sin
cambios aparezcan como `ok`.

**Interpretación:** dentro de un playbook, un **play** conecta un grupo de
hosts (`hosts: lab`) con una lista de **tasks** (tareas). Cada tarea usa
un módulo (aquí, `ansible.builtin.copy`) con sus parámetros, igual que en
Ad Hoc, pero ahora todo queda en un archivo versionable.

Consulta [docs/fundamentos.md](docs/fundamentos.md) para YAML, playbooks y
el vocabulario básico.

---

## PASO 10 — Instalar Nginx mediante Ansible

**Qué vamos a hacer:** usar un playbook para instalar el servidor web
Nginx dentro de los nodos simulados.

**Por qué:** hasta ahora solo creamos archivos de texto. Instalar el
paquete de Nginx con `apt` muestra cómo Ansible entiende el **estado** de
un sistema, no solo ejecuta comandos a ciegas.

**Dónde:** terminal del anfitrión.

**Comando:**
```bash
cat playbooks/10-nginx-bienvenida.yml   # léelo antes de ejecutarlo
ansible-playbook playbooks/10-nginx-bienvenida.yml
```

**Parámetros clave dentro del playbook** (abre el archivo para verlos):
- `hosts: webservers:appservers` — solo corre en `web01` y `app01`, no en
  `db01` (una base de datos no necesita un servidor web).
- `become: true` — ejecuta como root (ver
  [docs/fundamentos.md](docs/fundamentos.md)), necesario para
  instalar paquetes.
- Módulo `ansible.builtin.apt`, `name: nginx`, `state: present` — "quiero
  que el paquete `nginx` esté instalado", sin importar si ya lo estaba.

**Resultado esperado en una primera instalación limpia:** la tarea puede
mostrar `changed`. Si Nginx ya está instalado, mostrará `ok`.
```
TASK [Instalar el paquete nginx] ***
changed: [web01]
changed: [app01]
```

**Interpretación:** a diferencia de `command`, `apt` sí inspecciona si el
paquete ya estaba instalado — por eso, si lo
ejecutas una segunda vez (PASO 14), dirá `ok` en vez de `changed`.

El playbook actualiza la caché de paquetes antes de instalar. Esto evita
fallos cuando la imagen parte con la caché vacía.

---

## PASO 11 — Crear y desplegar la página HTML (con el nombre del servidor)

**Qué vamos a hacer:** desplegar una página de bienvenida distinta en cada
servidor, mostrando su propio nombre — usando una **plantilla** Jinja2 en
vez de un archivo fijo.

**Por qué:** copiar el mismo archivo literal a los dos servidores daría la
MISMA página en ambos. Una plantilla permite que Ansible sustituya
variables por el valor real de CADA servidor.

**Dónde:** terminal del anfitrión. (Esta tarea ya se ejecutó como parte
del mismo playbook del PASO 10 — aquí nos detenemos a mirarla.)

**Comando:**
```bash
cat playbooks/templates/index.html.j2
```

**Parámetros:** `{{ ansible_hostname }}` dentro de la plantilla es un
**fact**: un dato que Ansible recolectó automáticamente de cada servidor
al conectarse (ver PASO 08, módulo `setup`).

**Evidencia registrada:** la página personalizada se verificó con `curl`;
consulta [`evidence/evidencia-nginx.md`](evidence/evidencia-nginx.md).
El resultado esperado al abrir la página es:
```
¡Hola desde web01!
```
y, en `app01`, la misma plantilla produce `¡Hola desde app01!` — mismo
archivo, resultado distinto por servidor.

**Interpretación:** esto es exactamente lo mismo que pasó con el archivo
de bienvenida del PASO 09, pero ahora aplicado a una página web real.

**Ejercicio práctico:** abre `playbooks/templates/index.html.j2`, cambia el
texto `¡Hola desde` por otra frase, guarda, y vuelve a ejecutar
`ansible-playbook playbooks/10-nginx-bienvenida.yml`. Verifica con `curl`
(PASO 13) que el cambio se aplicó en los dos servidores.

Consulta [docs/fundamentos.md](docs/fundamentos.md) para facts y plantillas.

---

## PASO 12 — Iniciar Nginx sin systemd

**Qué vamos a hacer:** entender cómo arrancamos el servicio Nginx dentro
de un contenedor, que no tiene systemd.

**Por qué:** en un servidor Linux convencional con un gestor de servicios
como systemd, usarías el módulo `ansible.builtin.service`; `systemctl` es
la herramienta de línea de comandos de systemd. Nuestros contenedores NO
ejecutan systemd: su proceso principal es `sshd`, así que `systemctl` no
puede controlar servicios aquí y el módulo `service` puede no encontrar un
gestor compatible.

**Dónde:** terminal del anfitrión (la tarea ya corrió en el PASO 10; aquí
explicamos cómo).

**Comando (dentro del playbook, ya ejecutado):**
```yaml
- name: Comprobar si nginx ya está corriendo
  ansible.builtin.command: pgrep -x nginx
  register: nginx_proceso
  changed_when: false
  failed_when: false

- name: Iniciar nginx (solo si todavía no está corriendo)
  ansible.builtin.command: nginx
  when: nginx_proceso.rc != 0
```

**Parámetros:**
- `register`: guarda el resultado de la tarea en una variable
  (`nginx_proceso`) para usarla después.
- `when`: condición — esta tarea solo corre si la anterior NO encontró el
  proceso (`rc != 0`, es decir, "no estaba corriendo").
- El propio binario `nginx` se separa a segundo plano por sí mismo: no
  necesitamos `&` ni trucos adicionales.

**Resultado esperado:** si Nginx no estaba activo, la tarea de inicio
muestra `changed`; si ya estaba activo, se omite (`skipping`).

**Interpretación:** este patrón manual (`pgrep` + `when`) mantiene Nginx
activo dentro del contenedor de este ejercicio. No sustituye el módulo
`service` en un servidor real que sí tiene un gestor de servicios.

Consulta [docs/fundamentos.md](docs/fundamentos.md) para la diferencia
entre servicio, systemd y contenedor.

---

## PASO 13 — Verificar el acceso HTTP (curl y navegador)

**Qué vamos a hacer:** confirmar, desde FUERA de los contenedores, que
ambos servidores web responden.

**Por qué:** hasta ahora solo vimos que Ansible dice que todo salió bien
"desde dentro". Verificar desde el anfitrión (como lo haría un usuario
real) es la prueba final.

**Dónde:** terminal del anfitrión, y opcionalmente tu navegador.

**Comando:**
```bash
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:8091/
curl -s http://127.0.0.1:8091/ | grep "Hola desde"
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:8092/
```

**Parámetros:**
- `-s`: modo silencioso (no muestra la barra de progreso).
- `-o /dev/null`: descarta el cuerpo de la respuesta (solo nos interesa el
  código).
- `-w "HTTP %{http_code}\n"`: imprime el código de estado HTTP.

**Evidencia registrada:** las comprobaciones HTTP y el HTML recibido están
en [`evidence/evidencia-nginx.md`](evidence/evidencia-nginx.md). El formato
esperado es:
```
HTTP 200
    <h1>¡Hola desde web01!</h1>
HTTP 200
```

**Interpretación:** `200` es el código HTTP que significa "OK, aquí está
el contenido". También puedes abrir `http://127.0.0.1:8091` y
`http://127.0.0.1:8092` directamente en tu navegador — verás la misma
tarjeta de bienvenida, con el nombre de cada servidor.

**Error frecuente:** `Connection refused` → revisa que
`docker compose ps` muestre los contenedores `Up` y los puertos
`127.0.0.1:8091->80` / `127.0.0.1:8092->80`.

Consulta [docs/fundamentos.md](docs/fundamentos.md) para puertos y
contenedores.

---

## PASO 14 — Ejecutar de nuevo el playbook: demostrar idempotencia

**Qué vamos a hacer:** correr EXACTAMENTE el mismo playbook del PASO 10
una segunda vez, sin cambiar la plantilla ni el entorno, y comparar el
resultado.

**Por qué:** esta es una propiedad clave del curso. Un playbook escrito
para gestionar el estado deseado puede ejecutarse repetidamente; cuando
nada se ha desviado, la siguiente ejecución no necesita volver a cambiarlo.
Eso es **idempotencia**.

**Dónde:** terminal del anfitrión.

**Comando:**
```bash
ansible-playbook playbooks/10-nginx-bienvenida.yml
```

**Evidencia registrada:** el recap de una segunda ejecución sin cambios
está en [`evidence/evidencia-nginx.md`](evidence/evidencia-nginx.md).
El formato esperado es:
```
PLAY RECAP ***
web01 : ok=6  changed=0  skipped=1 ...
app01 : ok=6  changed=0  skipped=1 ...
```

**Interpretación:** en esa evidencia `changed=0` en todas las tareas. Nginx ya estaba
instalado (`apt` lo detectó), la página ya tenía el contenido correcto
(`template` lo detectó byte por byte), y el proceso ya estaba corriendo
(`skipped`, por nuestra condición del PASO 12). Nada se repitió
innecesariamente.

**Hallazgo real durante la construcción de este laboratorio:** la primera
versión de la plantilla incluía una marca de tiempo
(`{{ ansible_date_time.iso8601 }}`). Eso hacía que el archivo fuera
DIFERENTE en cada ejecución (la hora cambia), y por lo tanto `changed`
SIEMPRE, rompiendo la idempotencia — no por un error de Ansible, sino
porque el contenido realmente era distinto cada vez. Se corrigió quitando
la marca de tiempo de la plantilla. Esta es la razón por la que, en
sistemas reales, hay que ser cuidadoso con qué contenido dinámico se
incluye en archivos gestionados de forma declarativa.

**Otro hallazgo real, todavía más ilustrativo:** si DETIENES el
laboratorio (`docker compose stop`) y lo vuelves a levantar
(`docker compose up -d`), Nginx no vuelve a arrancar solo — al detener el
contenedor se mata TODO su árbol de procesos, y nuestro entrypoint solo
se encarga de `sshd`, no de `nginx`. Al volver a ejecutar
`playbooks/10-nginx-bienvenida.yml` en ese estado, el resultado real fue:
`apt` → `ok` (seguía instalado), `template` → `ok` (el archivo no había
cambiado), pero `Iniciar nginx` → `changed` (porque esta vez SÍ hacía
falta). Esto es idempotencia funcionando exactamente como debe: no
"nunca cambia nada", sino "arregla solo lo que de verdad está distinto
del estado deseado".

**Pregunta para pensar:** si editas el HTML (ejercicio del PASO 11) y
ejecutas el playbook, ¿qué tarea mostrará `changed` esta vez, y por qué
solo esa?

El criterio no es "nunca cambia nada": si alguien modifica el estado, el
playbook debe corregirlo. Consulta [docs/fundamentos.md](docs/fundamentos.md).

---

## PASO 15 — Revisar seguridad y limpiar los recursos del laboratorio

**Qué vamos a hacer:** repasar las prácticas de seguridad aplicadas en
todo el curso, y aprender a detener/limpiar el laboratorio correctamente.

**Por qué:** terminar un curso de automatización sin saber cómo
"apagarlo" ordenadamente deja recursos corriendo sin necesidad (o, peor,
hábitos inseguros sin cuestionar).

**Dónde:** terminal del anfitrión.

**Comando — repaso de seguridad:**
```bash
grep ssh .gitignore
cat docker/sshd_lab.conf
```

**Comando — detener el laboratorio (reversible):**
```bash
bash scripts/05-detener.sh
```

**Comando — limpiar completamente (destructivo, pide confirmación):**
```bash
bash scripts/06-limpiar.sh
```

**Resultado esperado:** `05-detener.sh` detiene los contenedores pero NO
los borra. `06-limpiar.sh` pide escribir `si` antes de eliminar los
contenedores y la red del proyecto; las imágenes se conservan salvo que
se use explícitamente `--con-imagenes`. El contenedor manual del PASO 03
no forma parte de Compose y no lo eliminan estos scripts.

**Interpretación:** nunca uses `docker system prune` en una máquina
compartida con otros proyectos — borraría recursos que no son tuyos. Los
scripts de este laboratorio están diseñados para afectar SOLO sus propios
contenedores y su propia red.

**Criterio de cierre del curso:** si llegaste hasta aquí con el PASO 07
respondiendo, el PASO 13 devolviendo HTTP 200 y el PASO 14 convergiendo a
`changed=0`, completaste el objetivo: entender qué es Ansible y usarlo de
principio a fin contra nodos simulados.

Consulta [docs/seguridad.md](docs/seguridad.md) y [SECURITY.md](SECURITY.md).

---

## ¿Y después de este curso?

Este curso se detiene aquí a propósito: su meta es una primera experiencia
práctica de Ansible, no cubrir su ecosistema completo. Los temas avanzados
no son necesarios para considerar terminado el recorrido.
