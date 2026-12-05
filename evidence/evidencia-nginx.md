# Evidencia real — ejercicio de Nginx (PASO 10-14 de TUTORIAL.md)

Capturada el 2026-12-05 15:51 UTC en el entorno descrito en este repositorio.

## Primera ejecución tras reset (apt install + template + start)
```

playbook: playbooks/10-nginx-bienvenida.yml
```

## curl desde el host
```
web01 -> HTTP 200
app01 -> HTTP 200
    <h1>¡Hola desde web01!</h1>
    <h1>¡Hola desde app01!</h1>
```

## Segunda ejecución inmediata (debe dar changed=0 en todo)
```
ok: [app01] => {
    "msg": "app01 respondió con estado HTTP 200 (OK (1648 bytes))."
}

PLAY RECAP *********************************************************************
app01                      : ok=6    changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
web01                      : ok=6    changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   

```
