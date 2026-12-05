# Ansible Lab

Curso práctico de introducción a Ansible, desde cero, pensado para una
primera sesión de aproximadamente 60 minutos. El laboratorio crea tres
nodos Linux **simulados en contenedores Docker locales**; no son servidores
físicos ni máquinas virtuales y no se conectan a infraestructura real.

## Qué aprenderás

Conectar Ansible por SSH, organizar nodos en un inventario, ejecutar una
tarea puntual y escribir un playbook que instala Nginx y publica una página
personalizada. Al repetir el playbook verás cómo Ansible converge al estado
deseado sin volver a cambiar lo que ya está correcto.

## Requisitos

Docker Engine o Docker Desktop con Docker Compose v2, Ansible Core, Python
3 y el cliente OpenSSH. El curso está documentado para Ubuntu, Debian,
Fedora, Windows mediante WSL2 y macOS. **La ejecución registrada en este
repositorio se hizo solo en Ubuntu 26.04.1 LTS**; las demás plataformas
están documentadas, no certificadas como probadas.

## Cómo empezar

1. Instala los requisitos con [docs/instalacion.md](docs/instalacion.md).
2. Sigue [TUTORIAL.md](TUTORIAL.md) de principio a fin, desde la raíz del
   repositorio.
3. Si impartes la clase, usa [instructor/CLASE_60_MINUTOS.md](instructor/CLASE_60_MINUTOS.md).

La primera vez, el tutorial genera una clave SSH exclusiva del proyecto y
después construye y arranca los contenedores. Los puertos SSH y HTTP se
publican solo en `127.0.0.1`. El resultado práctico es una página diferente
en `http://127.0.0.1:8091` y `http://127.0.0.1:8092`.

## Estructura

- `TUTORIAL.md`: recorrido principal del estudiante.
- `docs/`: fundamentos, instalación y seguridad.
- `instructor/`: guion, preparación y contingencias de la clase.
- `docker/`, `inventory/`, `playbooks/`, `scripts/`: implementación y
  ejemplos del laboratorio.
- `evidence/`: salidas de ejecuciones reales registradas en Ubuntu.

Este es un laboratorio educativo local, no una configuración para
producción. La licencia MIT requiere completar el titular antes de publicar;
no se ha inventado uno.
