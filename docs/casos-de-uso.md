# Casos de uso después del tutorial

Esta guía usa el mismo `compose.yaml`, `inventory/hosts.yml` y playbooks del
laboratorio. Cada ejemplo es ilustrativo y **no probado**, salvo que se indique
lo contrario. Ejecuta todo desde Bash, en la raíz del repositorio. No uses
servidores que no tengas autorizados.

## Receta común

Cada caso sigue: **Pregunta — Concepto — Archivo — Ejemplo — Comando — Lugar —
Resultado — Interpretación — Errores — Seguridad**. Los ejemplos de abajo son
pequeños retos: intenta resolver el cambio, ejecuta validaciones y compara con
la sugerencia.

## Contenedores, puertos e inventario

### ¿Cómo agrego otro contenedor o cinco/diez servidores?

**Concepto:** Compose define nodos; el inventario les da identidad. **Archivo:**
`compose.yaml` e `inventory/hosts.yml`. **Ejemplo:** duplica `app01`, cambia el
nombre, `container_name` y puerto SSH (`2204`, `2205`...), y agrega cada host a
un grupo. **Comando:** `docker compose config` y `ansible-inventory -i inventory/hosts.yml --graph`. **Lugar:** Bash. **Resultado:** YAML válido y árbol de hosts; significa que Ansible los conoce, no que estén accesibles. **Errores:** puerto repetido, host omitido o clave inexistente. **Seguridad:** publica solo en `127.0.0.1`; no copies claves privadas. **Reto:** agrega `worker01` y documenta el puerto (no probado).

### ¿Cómo modifico Compose y asigno nuevos puertos?

**Concepto:** el lado izquierdo es el puerto del anfitrión y `22`/`80` el del contenedor. **Archivo:** `compose.yaml`, inventario. **Ejemplo:** `127.0.0.1:2210:22` y `127.0.0.1:8100:80`; cambia también `ansible_port`/URL. **Comando:** `ANSIBLE_LAB_WEB01_SSH_PORT=2210 docker compose config`. **Lugar:** Bash. **Resultado:** configuración renderizada; `docker compose up -d` solo cuando decidas probar. **Errores:** confundir puerto interno o NAT. **Seguridad:** evita `0.0.0.0`. **Reto:** asigna puertos libres sin tocar otros proyectos (no probado).

### ¿Cómo agrego nodos y grupos al inventario?

**Concepto:** un host puede pertenecer a varios grupos. **Archivo:** `inventory/hosts.yml`. **Ejemplo:** `staging: { hosts: { app01: {} } }`. **Comando:** `ansible-inventory -i inventory/hosts.yml --graph`. **Lugar:** Bash. **Resultado:** aparece `staging`; interpreta la pertenencia. **Errores:** indentación, puerto heredado incorrecto. **Seguridad:** variables de conexión comunes en el nivel mínimo necesario. **Reto:** crea `frontend` y `backend` sin duplicar variables (no probado).

### ¿Cómo instalo Nginx en uno y Traefik en otro?

**Concepto:** grupos seleccionan destinos. **Archivo:** nuevo playbook bajo `playbooks/` (ilustrativo; no probado). **Ejemplo:** plays `hosts: webservers` con `apt: name=nginx state=present` y `hosts: appservers` con el paquete/rol apropiado. **Comando:** `ansible-playbook playbooks/mi-red.yml --syntax-check`. **Lugar:** Bash. **Resultado:** sintaxis válida. **Errores:** nombre de paquete o repositorio incorrecto. **Seguridad:** fija versiones/repositorios confiables y revisa puertos.

### ¿Cómo instalo PostgreSQL o Node.js en servidores específicos?

**Concepto:** limita por grupo y usa módulos de paquetes. **Archivo:** playbook y `inventory/hosts.yml`. **Ejemplo:** `hosts: dbservers` + `ansible.builtin.package: name=postgresql state=present`; `hosts: appservers` + Node.js. **Comando:** `ansible-playbook ... --limit db01 --check`. **Lugar:** Bash. **Resultado:** plan de cambios; `--check` no garantiza todos los efectos. **Errores:** paquete cambia entre distribuciones. **Seguridad:** no expongas bases de datos ni guardes contraseñas en YAML.

## Ejecución y tareas

### ¿Cómo ejecuto tareas en un único servidor y uso `--limit`?

**Concepto:** `--limit` reduce el conjunto objetivo sin editar el playbook. **Archivo:** playbook existente. **Ejemplo:** `hosts: lab`, tarea `debug`. **Comando:** `ansible-playbook playbooks/07-primer-playbook.yml --limit web01`. **Lugar:** Bash. **Resultado:** solo `web01`; interpreta el resumen por host. **Errores:** nombre no coincide. **Seguridad:** confirma el límite antes de usar `become`. **Reto:** prueba `--limit 'webservers:!web02'` (no probado).

### ¿Cómo utilizo diferentes plays?

**Concepto:** cada play tiene hosts, variables y tareas propios. **Archivo:** playbook YAML. **Ejemplo:** primer play configura `webservers`, segundo verifica `dbservers`. **Comando:** `ansible-playbook playbooks/mi-red.yml --list-tasks`. **Lugar:** Bash. **Resultado:** lista separada; significa que el orden importa. **Errores:** YAML mal indentado. **Seguridad:** mínimo `become` y no mezcles secretos en `debug`.

### ¿Cómo instalo/desinstalo paquetes?

**Concepto:** `package` abstrae gestor; `apt` y `dnf` permiten opciones específicas. **Archivo:** playbook. **Ejemplo:** `package: name=curl state=present` o `apt: name=curl state=absent`. **Comando:** `ansible-playbook ... --check --diff`. **Lugar:** Bash. **Resultado:** cambio previsto; `absent` elimina el paquete, no necesariamente datos. **Errores:** caché o nombre distinto. **Seguridad:** revisa dependencias antes de `absent`. **Reto:** compara `apt`, `dnf` y `package` en Ubuntu/Fedora (no probado).

### ¿Cómo creo usuarios, archivos y directorios?

**Concepto:** `user`, `file`, `copy` y `template` son declarativos. **Archivo:** playbook. **Ejemplo:** `file: path=/opt/miapp state=directory mode='0750'`; `user: name=operador state=present`. **Comando:** `ansible-playbook ... --check`. **Lugar:** Bash. **Resultado:** plan; repetición converge. **Errores:** propietario inexistente. **Seguridad:** no pongas secretos en `copy`; usa Vault fuera del alcance del laboratorio.

### ¿Cómo administro permisos y servicios?

**Concepto:** permisos explícitos y `service`/`systemd`. **Archivo:** playbook. **Ejemplo:** `file: mode='0640' owner=root group=adm`; `service: name=nginx state=started enabled=true`. **Comando:** `ansible-playbook ... --diff`. **Lugar:** Bash. **Resultado:** archivo/servicio converge. **Errores:** estos contenedores no ejecutan systemd; allí usa el patrón de Nginx del tutorial. **Seguridad:** evita `0777` y limita `become`.

## Diagnóstico y compatibilidad

### ¿Qué sucede si un servidor está apagado, no tiene Python o SSH no funciona?

**Concepto:** Ansible necesita SSH y, para la mayoría de módulos, Python remoto. **Archivo:** inventario/playbook. **Ejemplo:** `ansible.builtin.raw: apt-get update` solo para bootstrap autorizado; después instala Python y vuelve a módulos normales. **Comando:** `ansible all -m ansible.builtin.ping`; `ansible-playbook ... --limit host`. **Lugar:** Bash. **Resultado:** `UNREACHABLE` indica red/SSH; error de intérprete indica Python. **Errores:** contenedor detenido, clave/puerto/huella incorrectos. **Seguridad:** conserva validación de huellas; no uses contraseña ni desactives host key checking.

### ¿Cómo cambio el puerto SSH y valido huellas nuevas?

**Concepto:** puerto publicado e identidad de host son cosas distintas. **Archivo:** Compose, inventario y `known_hosts` del proyecto. **Ejemplo:** cambia `ansible_port: 2210`; elimina/renueva solo la entrada del laboratorio tras verificarla. **Comando:** `ssh-keygen -F '[127.0.0.1]:2210' -f .ssh/known_hosts`; luego `ssh -p 2210 ...`. **Lugar:** Bash. **Resultado:** huella inspeccionada; compara con `docker exec ... ssh-keygen -lf`. **Errores:** huella stale. **Seguridad:** investiga cambios inesperados antes de actualizar.

### ¿Cómo adapto un playbook a Ubuntu o Fedora?

**Concepto:** `ansible_facts.distribution` permite seleccionar variables. **Archivo:** playbook. **Ejemplo:** `when: ansible_facts.distribution == 'Ubuntu'` para `apt`, y Fedora para `dnf`; `package` sirve para lo común. **Comando:** `ansible all -m setup -a 'filter=ansible_distribution'`. **Lugar:** Bash. **Resultado:** fact de distribución. **Errores:** facts desactivados o nombre diferente. **Seguridad:** prueba en un nodo descartable y no asumas el mismo repositorio.

### ¿Cómo uso `--check` y cuáles son sus limitaciones?

**Concepto:** simula cambios cuando el módulo lo admite. **Archivo:** playbook. **Ejemplo:** `ansible-playbook playbooks/08-idempotencia.yml --check --diff`. **Lugar:** Bash. **Resultado:** `changed` previsto; no prueba conectividad completa, scripts arbitrarios ni efectos externos, y algunos módulos no soportan check mode. **Errores:** confiar en una simulación como garantía. **Seguridad:** revisa el diff y prueba luego con `--limit`.

### ¿Cómo podría administrar una VPS autorizada?

**Concepto:** el laboratorio es local; una VPS es un entorno real. **Archivo:** inventario separado, no este inventario didáctico. **Ejemplo:** `ansible_host` DNS/IP, `ansible_user` sin root y clave propia. **Comando:** `ansible -i inventario-vps.yml vps -m ping --ask-vault-pass` si corresponde. **Lugar:** Bash. **Resultado:** pong desde la VPS. **Errores:** proveedor bloquea SSH o firewall. **Seguridad:** autorización escrita, mínimo privilegio, Vault/gestor de secretos, backups y `--limit`; nunca reutilices la clave del laboratorio.

## Reto final

Añade un grupo `cache`, un nodo ilustrativo y un playbook que cree un
directorio con permisos 0750. Ejecuta `--syntax-check`, `--check`,
`docker compose config` y `git diff --check`. Marca el resultado como
**probado** solo si lo ejecutaste realmente; estos ejemplos permanecen
**no probados** hasta entonces.
