# Instalación y requisitos

El curso requiere Docker Compose v2, Ansible Core, Python 3 y OpenSSH.
Compatibilidad documentada: Ubuntu, Debian, Fedora, Windows mediante WSL 2 y macOS. Solo Ubuntu 26.04.1 LTS (Ansible Core 2.20.1, Docker 29.9.3 y Compose 5.7.0) tiene prueba registrada; las demás plataformas están documentadas, no probadas.

## Ubuntu y Debian

Instala Docker Engine y Compose según la [guía oficial](https://docs.docker.com/engine/install/). En Bash:

```bash
sudo apt update
sudo apt install -y python3 ansible git openssh-client
python3 --version; ansible --version; git --version; docker --version
docker compose version; ssh -V
```

## Fedora

Instala Docker según la [guía de Fedora](https://docs.docker.com/engine/install/fedora/) y ejecuta:

```bash
sudo dnf install -y python3 ansible-core git openssh-clients
sudo systemctl enable --now docker
python3 --version; ansible --version; docker compose version; ssh -V
```

## Windows 10/11 mediante WSL 2

Ansible no se ejecuta como nodo de control nativo en PowerShell o CMD: usa Ubuntu dentro de WSL 2. Los requisitos actuales de Docker incluyen Windows 10 22H2 (19045) o Windows 11 23H2 (22631) en ediciones compatibles, virtualización, CPU 64-bit con SLAT, 8 GB de RAM y WSL 2.1.5+. Comprueba siempre los requisitos vigentes.

En PowerShell como administrador:

```powershell
wsl --version
wsl --install -d Ubuntu
```

Reinicia si se solicita. Si WSL ya existe, ejecuta `wsl --update`, `wsl --set-default-version 2` y `wsl --list --verbose`; Ubuntu debe mostrar `VERSION 2`. Si muestra 1: `wsl --set-version Ubuntu 2`.

Instala Docker Desktop, selecciona WSL 2, activa **Settings → General → Use the WSL 2 based engine** y **Resources → WSL Integration → Ubuntu**. Docker Desktop es gratuito para uso personal, educativo y open source no comercial; empresas de más de 250 empleados o 10 millones USD requieren suscripción según los términos vigentes.

Abre Ubuntu. En Bash/WSL, no PowerShell:

```bash
sudo apt update
sudo apt install -y python3 ansible git openssh-client
python3 --version; ansible --version; git --version; ssh -V
docker version; docker compose version
mkdir -p ~/src && cd ~/src
git clone <URL_DEL_REPOSITORIO> ansible-lab
cd ansible-lab
code .
bash scripts/02-generar-claves.sh
```

`code .` requiere VS Code y la extensión WSL. Continúa con [`TUTORIAL.md`](../TUTORIAL.md). Clona en `~/src`, no en `/mnt/c`, para evitar permisos, rendimiento y CRLF; `.gitattributes` exige LF. Si Docker no responde, inicia Docker Desktop y revisa la integración, no instales otro daemon. Para puertos usa `ss -tlnp` en Bash o `Get-NetTCPConnection` en PowerShell y cambia `ANSIBLE_LAB_*_PORT`. Usa `127.0.0.1` y puertos publicados, no IPs NAT internas. Si SSH falla, revisa `docker compose ps`, puerto, clave y `known_hosts`; nunca desactives firewall o `StrictHostKeyChecking`.

## macOS

Instala Docker Desktop y [Homebrew](https://brew.sh/), después:

```bash
brew install ansible
python3 --version; ansible --version; docker compose version; ssh -V
```

## Fuentes

- [Ansible: instalación](https://docs.ansible.com/projects/ansible/latest/installation_guide/intro_installation.html)
- [Ansible: Windows](https://docs.ansible.com/projects/ansible/latest/os_guide/intro_windows.html)
- [Microsoft: instalar WSL](https://learn.microsoft.com/es-es/windows/wsl/install)
- [Microsoft: redes WSL](https://learn.microsoft.com/es-es/windows/wsl/networking)
- [Microsoft: troubleshooting](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting)
- [Docker Desktop: Windows](https://docs.docker.com/desktop/setup/install/windows-install/)
- [Docker Desktop: WSL](https://docs.docker.com/desktop/features/wsl/)
- [Docker: puertos](https://docs.docker.com/engine/network/port-publishing/)
- [Foro Ansible](https://forum.ansible.com/) · [incidencias WSL](https://github.com/microsoft/WSL/issues)
