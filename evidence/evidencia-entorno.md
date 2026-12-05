# Evidencia real de ejecución — ansible-lab

Capturada el 2026-12-05 15:23 UTC en Ubuntu 26.04.1 LTS, Ansible Core
2.20.1, Docker 29.9.3 y Docker Compose 5.7.0.
Sin datos personales ni secretos (huellas SSH y rutas son del laboratorio, no de infraestructura real).

## ansible-inventory --graph
```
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

## ansible lab -m ansible.builtin.ping
```
db01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
web01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
app01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

## docker compose ps
```
NAME                IMAGE               COMMAND                  SERVICE   CREATED          STATUS          PORTS
ansible-lab-app01   ansible-lab-app01   "/usr/local/bin/entr…"   app01     16 minutes ago   Up 16 minutes   127.0.0.1:2202->22/tcp
ansible-lab-db01    ansible-lab-db01    "/usr/local/bin/entr…"   db01      16 minutes ago   Up 16 minutes   127.0.0.1:2203->22/tcp
ansible-lab-web01   ansible-lab-web01   "/usr/local/bin/entr…"   web01     16 minutes ago   Up 16 minutes   127.0.0.1:2201->22/tcp
```

## tests/validar-playbooks.sh
```
=== playbooks/00-ping.yml ===

playbook: playbooks/00-ping.yml
[PASS] playbooks/00-ping.yml

=== playbooks/07-primer-playbook.yml ===

playbook: playbooks/07-primer-playbook.yml
[PASS] playbooks/07-primer-playbook.yml

=== playbooks/08-idempotencia.yml ===

playbook: playbooks/08-idempotencia.yml
[PASS] playbooks/08-idempotencia.yml

```
