# Fundamentos de Ansible y del laboratorio

Este documento acompaña al [tutorial principal](../TUTORIAL.md). Resume los
conceptos que aparecen durante la práctica; no es necesario leerlo completo
antes de empezar.

## De la administración manual a Ansible

Administrar varios servidores a mano obliga a repetir pasos y facilita que
cada máquina termine configurada de forma distinta. Ansible automatiza esa
tarea describiendo el estado deseado en archivos legibles. Michael DeHaan
inició el proyecto Ansible en 2012; Red Hat anunció la adquisición de
Ansible, Inc. en 2015.

Ansible es *agentless*: no requiere instalar un agente residente en cada
nodo Linux. En este curso, el nodo de control ejecuta Ansible y se conecta
por SSH a nodos administrados. Los tres nodos son contenedores Ubuntu
locales que simulan servidores; no son servidores remotos reales.

## Cómo se conectan las piezas

```mermaid
flowchart LR
    C["Nodo de control<br/>Ansible + cliente SSH"] -->|"SSH a 127.0.0.1:2201"| W["Contenedor web01<br/>sshd + Python"]
    C -->|"SSH a 127.0.0.1:2202"| A["Contenedor app01<br/>sshd + Python"]
    C -->|"SSH a 127.0.0.1:2203"| D["Contenedor db01<br/>sshd + Python"]
    B["Navegador o curl"] -->|"HTTP a 127.0.0.1:8091"| W
    B -->|"HTTP a 127.0.0.1:8092"| A
```

Docker Compose crea los contenedores y publica sus puertos únicamente en
`127.0.0.1` del anfitrión. Ansible usa el inventario para asociar cada
nombre (`web01`, `app01`, `db01`) con esa dirección y un puerto distinto.
La red bridge privada entre contenedores no es una red de servidores reales.
El comando `docker exec` también puede ejecutar un proceso dentro de un
contenedor, pero usa Docker local y no es la conexión SSH que practica
Ansible en el recorrido principal.

## Qué comprueba SSH antes de autenticar

```mermaid
sequenceDiagram
    participant C as Cliente SSH
    participant P as Puerto local 127.0.0.1:2201
    participant S as sshd en web01
    participant K as known_hosts del proyecto
    C->>P: Inicia conexión cifrada
    P->>S: Docker reenvía al puerto 22 del contenedor
    S-->>C: Presenta su clave pública de host
    C->>K: Compara la huella ya verificada
    C->>S: Demuestra que posee la clave privada del cliente
    S-->>C: Abre la sesión autenticada
```

La clave de host identifica al servidor; la clave de acceso identifica al
cliente. El script del tutorial compara la huella presentada en el puerto
con la clave guardada dentro del contenedor antes de actualizar `known_hosts`.

## Vocabulario esencial

| Término | Significado |
|---|---|
| Nodo de control | Máquina desde la que se ejecuta Ansible. En este curso es el anfitrión o Ubuntu dentro de WSL2. |
| Nodo administrado | Máquina a la que Ansible aplica tareas. Aquí, un contenedor local. |
| Terminal | Programa que muestra la entrada de texto y los resultados de los comandos. |
| Shell / Bash | El shell interpreta los comandos escritos en la terminal. Bash es el shell usado por los ejemplos y scripts del curso. |
| CLI | Interfaz de línea de comandos: controlar un programa escribiendo instrucciones de texto. |
| Docker | Herramientas que construyen imágenes y crean y ejecutan contenedores. |
| Docker Compose | Herramienta que lee `compose.yaml` y administra juntos los contenedores descritos allí. |
| SSH | Protocolo cifrado para conectar el cliente del nodo de control con el servidor `sshd` del nodo administrado. |
| Clave SSH | Par criptográfico: la clave privada permanece en `.ssh/` y la pública se instala en el servidor. No compartas la privada. |
| Huella de host | Identificador de la clave pública del servidor SSH. Se valida para detectar cambios inesperados de identidad. |
| Python | Ansible Core y la mayoría de sus módulos necesitan Python tanto en el nodo de control como en el nodo Linux administrado. |
| IP / puerto | Una IP identifica una interfaz de red; un puerto indica a qué servicio de esa dirección se conecta el cliente. `127.0.0.1` significa esta misma máquina. |
| HTTP | Protocolo que usan el navegador y `curl` para solicitar una página; el estado `200` indica que la solicitud tuvo éxito. |
| Módulo | Unidad de trabajo de Ansible, por ejemplo `ansible.builtin.ping`, `apt`, `copy` o `template`. |
| Plugin de conexión | Define cómo Ansible llega al nodo. El recorrido principal usa SSH. |
| Inventario | Archivo YAML con los nodos, grupos y variables de conexión; aquí, `inventory/hosts.yml`. |
| YAML | Formato de texto estructurado por indentación. Ansible lo usa en inventarios y playbooks; usa espacios, no tabuladores. |
| Ad Hoc | Ejecución puntual de un módulo desde `ansible`, sin guardar una tarea en un playbook. |
| Playbook | Archivo YAML que describe tareas reutilizables para uno o más grupos de hosts. |
| Play / task | Un *play* asocia hosts y tareas; cada *task* ejecuta un módulo con sus parámetros. |
| Facts | Datos que Ansible recopila del nodo, como nombre y distribución, disponibles como variables. |
| Jinja2 | Motor de plantillas que sustituye expresiones como `{{ ansible_hostname }}` por sus valores. |
| `become` | Opción que eleva privilegios, normalmente mediante `sudo`. Úsala solo en tareas que lo requieren. |
| Contenedor | Proceso aislado que comparte el kernel del anfitrión Docker; no equivale a una máquina virtual con kernel propio. |
| Imagen | Plantilla desde la que Docker crea contenedores. El Dockerfile del curso instala SSH y Python en la imagen. |
| Idempotencia | Propiedad de una operación cuyo resultado final no cambia al repetirla con el mismo estado deseado. |

En el inventario, `ansible_host` es la dirección de conexión, `ansible_port`
el puerto SSH, `ansible_user` el usuario y
`ansible_ssh_private_key_file` la ruta de la clave privada. Los tres nodos
usan `127.0.0.1`, pero puertos distintos; por eso Ansible puede distinguirlos.

## Módulos de comandos e idempotencia

`ansible.builtin.command` ejecuta un programa sin interpretar operadores
del shell como `|` o `&&`. Por defecto, suele informar `changed` porque no
puede inferir si un comando arbitrario modificó el sistema. Eso no prueba
que el comando haya cambiado algo ni que el playbook sea no idempotente.

En un playbook se puede controlar el reporte con `changed_when: false` para
una consulta, o con `creates` / `removes` cuando la presencia o ausencia de
un archivo sirve para decidir si ejecutar el comando. `changed_when`
controla el estado reportado; por sí solo no hace idempotente una operación.
Prefiere módulos declarativos como `apt`, `file`, `copy` o `template` cuando
existan.

`ansible.builtin.shell` sí interpreta operadores y variables del shell;
úsalo solo cuando sean necesarios. `ansible.builtin.raw` envía un comando
sin necesitar Python remoto y puede servir para *bootstrapping* (preparar
un nodo mínimo), pero no es el método normal del curso.

Para instalar paquetes, el módulo `apt` puede necesitar actualizar los
índices del gestor de paquetes. La imagen del laboratorio limpia esa caché
durante la construcción para reducir su tamaño; el playbook de Nginx la
actualiza antes de instalar, lo que evita un fallo real de resolución de
la dependencia `python3-apt` observado durante el desarrollo.

Idempotencia significa converger al resultado deseado: si el paquete ya
está instalado, el archivo ya tiene el contenido esperado y Nginx está
activo, una nueva ejecución no debe repetir esos cambios. No significa que
una tarea nunca pueda mostrar `changed`: si alguien altera el estado, el
playbook debe corregirlo.

## Servicios y contenedores

En una máquina Linux completa, un gestor de servicios como systemd inicia
y supervisa procesos; `systemctl` es su interfaz de línea de comandos. El
módulo `ansible.builtin.service` es la interfaz de Ansible para gestionar
servicios y puede usar distintos gestores según el sistema.

Los contenedores de este curso no ejecutan systemd: su proceso principal es
`sshd`. Por eso el tutorial inicia Nginx con una comprobación explícita de
proceso y no con `systemctl`. Este ejemplo enseña una limitación del
contenedor, no recomienda reemplazar `service` en servidores convencionales.

## Fuentes

- [Ansible — guía de inicio](https://docs.ansible.com/ansible/latest/getting_started/index.html)
- [Ansible — inventarios](https://docs.ansible.com/ansible/latest/inventory_guide/intro_inventory.html)
- [Ansible — módulo command](https://docs.ansible.com/ansible/latest/collections/ansible/builtin/command_module.html)
- [Ansible — módulo raw](https://docs.ansible.com/ansible/latest/collections/ansible/builtin/raw_module.html)
- [Ansible — modo check](https://docs.ansible.com/ansible/latest/playbook_guide/playbooks_checkmode.html)
- [Red Hat — adquisición de Ansible](https://www.redhat.com/en/blog/faq-red-hat-acquires-ansible)
- [OpenSource.com — origen de Ansible](https://opensource.com/article/21/2/ansible-origin-story)
- [Docker — conceptos de contenedores](https://docs.docker.com/get-started/docker-overview/)
