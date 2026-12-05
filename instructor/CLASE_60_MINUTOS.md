# Guía del instructor — clase de Ansible en 60 minutos

El estudiante sigue [TUTORIAL.md](../TUTORIAL.md). Este documento reúne
preparación, secuencia de clase y respuestas rápidas ante fallos; no hace
falta consultar otros guiones.

## Antes de la clase (15–20 minutos)

Desde la raíz del repositorio, en el anfitrión:

```bash
bash scripts/01-verificar-requisitos.sh
bash scripts/02-generar-claves.sh
docker compose up -d --build
bash scripts/03-validar-ssh.sh
ansible lab -m ansible.builtin.ping
```

Los tres nodos deben responder `pong`. La clave pública debe existir antes
de construir la imagen: el `Dockerfile` la copia a `authorized_keys`.
Mantén la clave privada en `.ssh/`; no la compartas ni la añadas a Git.

Opcionalmente, confirma que el contenedor manual `ansible-lab-node01` no
está ya creado antes de decidir si lo usarás en el PASO 03. Si existe, no
repitas `docker run` con el mismo nombre.

## Guion de 60 minutos

| Tiempo | Tutorial | Enfoque y evidencia |
|---|---|---|
| 0–4 min | Introducción | Automatizar un estado deseado, no repetir comandos a mano. |
| 4–8 min | PASOS 01–02 | Requisitos y primer `ping` en localhost. |
| 8–13 min | PASO 03 | Contenedor manual, imagen mínima y diferencia entre `run`, `start` y `exec`. |
| 13–21 min | PASOS 04–06 | Clave SSH, Compose, inventario y verificación de huellas. |
| 21–27 min | PASOS 07–08 | `ping` remoto y comando Ad Hoc; interpretar `CHANGED`. |
| 27–33 min | PASO 09 | Leer el primer playbook y relacionar YAML, play, tarea y módulo. |
| 33–47 min | PASOS 10–13 | Instalar Nginx, desplegar la plantilla, iniciarlo en el contenedor y comprobar HTTP. |
| 47–55 min | PASO 14 | Repetir el playbook y explicar idempotencia como convergencia al estado deseado. |
| 55–60 min | PASO 15 | Seguridad, diferencia entre detener y eliminar, cierre. |

Para ganar tiempo, resume la historia y omite la inspección manual del
contenedor. No omitas la práctica de Nginx ni la segunda ejecución: son el
resultado visible y la demostración central de la clase.

## Contingencias rápidas

- **Falla el ping en todos los nodos:** revisa `docker compose ps`; si no
  están activos, ejecuta `docker compose up -d`. Después vuelve a ejecutar
  `bash scripts/03-validar-ssh.sh` y prueba el ping.
- **Falla un solo nodo:** revisa `docker logs ansible-lab-<nodo>` y vuelve a
  validar las huellas después de reiniciarlo.
- **`docker run` informa que el nombre ya existe:** inspecciona el estado
  con `docker ps -a --filter name=ansible-lab-node01`. Reutiliza el
  contenedor; no lo borres sin confirmar que sus datos se pueden descartar.
- **`curl` no conecta:** confirma que `docker compose ps` muestra los
  puertos HTTP en `127.0.0.1`, y vuelve a ejecutar el playbook de Nginx.
- **La segunda ejecución muestra cambios:** inspecciona qué tarea cambió.
  `changed` puede ser correcto si el estado se había alterado; repite el
  playbook sin modificar nada para observar la convergencia.
- **Falta tiempo:** conserva el primer ping, el ejercicio HTTP y la segunda
  ejecución del playbook. Responde preguntas no verificadas después de
  clase; no improvises resultados.

No ejecutes `docker system prune`: podría afectar recursos de otros
proyectos. Para detener o eliminar este laboratorio, usa los comandos
acotados del PASO 15 del tutorial.
