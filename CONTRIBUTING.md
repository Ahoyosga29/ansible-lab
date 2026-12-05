# Contribuir

Las contribuciones deben mantener el objetivo del proyecto: un curso
introductorio de Ansible de aproximadamente 60 minutos, usable por personas
sin experiencia previa.

- Conserva el tutorial como recorrido principal; evita crear documentos
  paralelos para conceptos ya explicados allí.
- Distingue resultados capturados de ejemplos ilustrativos. No presentes
  una plataforma como probada si no existe evidencia.
- No añadas claves, contraseñas, tokens ni configuraciones de
  infraestructura real.
- Mantén los puertos de Compose ligados a `127.0.0.1` y la verificación SSH
  activa.
- Antes de proponer cambios a playbooks, ejecuta
  `bash tests/validar-playbooks.sh` desde la raíz del repositorio. Este
  script comprueba sintaxis; no ejecuta tareas contra los nodos.

## Flujo desde cero

1. Crea un **Fork** en GitHub y clónalo: `git clone <tu-fork> && cd ansible-lab`.
2. Crea una rama: `git switch -c docs/caso-nginx`.
3. Haz cambios pequeños, sin claves, tokens, contraseñas ni datos reales.
4. Valida, documenta plataforma y resultado, crea un commit claro y abre un
   **Pull Request** hacia el repositorio original.

Usa **GitHub Issues** para errores reproducibles: incluye versiones, pasos,
resultado esperado y observado, sustituyendo datos sensibles por `<redactado>`.
Los casos de uso deben indicar qué se probó y cómo deshacerlo. Para pruebas
en otro sistema operativo aporta versión exacta y evidencia limpia, sin rutas,
IPs, claves, tokens o credenciales. Antes del PR ejecuta:

```bash
bash tests/validar-playbooks.sh
bash -n scripts/*.sh tests/*.sh
git diff --check
docker compose config
```

Revisa las rutas desde la raíz, que no haya archivos vacíos y que `.ssh/` no
aparezca en `git diff --cached`.
