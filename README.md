# Drax Scaffold

Scaffold base para iniciar proyectos con Drax Framework.

El repositorio esta organizado como monorepo con tres paquetes principales:

- `front/`: aplicacion frontend con Vue 3 y Vuetify.
- `back/`: API backend con Fastify, MongoDB, Zod y Vitest.
- `arch/`: paquete de arquitectura y generacion basado en `@drax/arch`.

## AI skills

El submódulo `.agents/` comparte las skills y los workflows de [draxjs/ai-skills](https://github.com/draxjs/ai-skills). El scaffold fija una revisión concreta. Codex busca las skills del proyecto en `.agents/skills/`. Las reglas de selección están en `AGENTS.md`.

### Inicializar

Para descargar el scaffold con sus skills, usá `git clone --recurse-submodules <repo-url>`.

En un clon existente, ejecutá el siguiente comando para cargar la revisión fijada por el proyecto. Esto también aplica al pasar de `.agent/` a `.agents/`. Si quedó una carpeta anterior, revisá sus cambios locales antes de retirarla.

```bash
./skills-init.sh
```

Si el proyecto todavía no tiene configurado el submódulo, el script respalda cualquier carpeta local `.agents/` en `.agents.local-backup-<timestamp>` y agrega el submódulo.

### Actualizar

Para traer la última revisión de `main` y dejar el cambio preparado en Git, ejecutá el script de la raíz del scaffold.

```bash
./skills-update.sh
```

Para crear también el commit del submódulo, usá `--commit`. El mensaje es opcional.

```bash
./skills-update.sh --commit --message "Update Drax AI skills"
```

### Comandos manuales

```bash
git submodule status .agents
git submodule update --init --remote .agents
git add .agents
git commit -m "Update shared AI skills" -- .agents
```

## Actualizar dependencias Drax

El scaffold incluye un script para actualizar dependencias `@drax/*` en:

- `arch/package.json`
- `back/package.json`
- `front/package.json`

El script consulta npm para cada dependencia que empieza con `@drax/` y actualiza el `package.json` a la ultima version disponible solo si la version mayor no cambia. Por ejemplo, puede actualizar de `^3.60.0` a `^3.61.2`, pero no de `^3.60.0` a `4.0.0`.

Despues de modificar los `package.json`, ejecuta `npm install` en cada paquete actualizado para regenerar el `package-lock.json`.

Ejecutar:

```bash
./update-drax-dependencies.mjs
```

Para revisar que cambios haria sin modificar archivos ni ejecutar `npm install`:

```bash
./update-drax-dependencies.mjs --dry-run
```

Para actualizar solo los `package.json` sin correr `npm install`:

```bash
./update-drax-dependencies.mjs --no-install
```
