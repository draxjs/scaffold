# AGENTS.md

## Project Overview
Monorepo with three main packages:
- **front/** - Vue 3 + Vuetify frontend application
- **back/** - Fastify (Node.js) backend API with MongoDB
- **arch/** - Architecture package using @drax/arch

## Keep It Simple
Avoid overengineering: add only the fields and logic strictly necessary for the current requirement, unless explicitly requested otherwise

## GIT COMMIT
At the end of a task generate a git commit with the changes. Dont push the changes to the remote repository.

## Local Skills

Project-specific Codex skills are available in `.agent/skills`. When a task matches one of those skills, inspect the corresponding `SKILL.md` before implementing changes.

### Highlighted Skills
Use `.agent/skills/drax-arch-generator` when need to generate a new entity model crud.
Use `.agent/skills/drax-crud-backend` for backend CRUD operations.
Use `.agent/skills/drax-crud-frontend` for frontend CRUD operations and customize crud forms.
Use `.agent/skills/drax-test-endpoints` for testing backend endpoints (CRUD operations).
Use `.agent/skills/drax-identity-vue` for frontend identity, authentication, and authorization management.


## Local Workflows

Project-specific workflows are available in `.agent/workflows`. When a task matches one of those workflows, inspect the corresponding `workflow-name.md` before implementing changes.

## Directory Structure

- Keep feature-specific code in its module.
- Move shared feature code outside modules only when multiple modules use it.
- Follow existing directory and naming conventions before introducing new ones.

### Backend modules — `back/src/modules/{module}/`

- `controllers/` — Handle HTTP requests, check permissions and delegate business logic to Services.
- `services/` — Implement business rules and coordinate operations across entities.
- `repository/` — Encapsulate database queries and persistence operations.
- `models/` — Define database models and indexes.
- `schemas/` — Define Zod schemas for input and output validation.
- `interfaces/` — Define TypeScript contracts for entities and repositories.
- `factory/` — Instantiate Services and inject their dependencies.
- `routes/` — Register HTTP endpoints and bind them to Controllers.
- `permissions/` — Define module and entity permissions.
- `provider/` — Encapsulate external platform integrations and use the `Provider` suffix.
- `graphql/` — Define GraphQL types and resolvers.

### Backend infrastructure — `back/src/`

- `setup/` — Initialize Drax and load default settings, roles and users.
- `databases/` — Configure database connections.
- `servers/` — Configure Fastify servers and plugins.
- `factories/` — Create server instances.
- `merge/` — Combine GraphQL types and resolvers across modules.
- `public/` — Store static files served by the backend.

### Backend tests — `back/test/`

- `modules/{module}/` — Group Service and endpoint tests by module and entity.
- `setup/` — Configure the test environment, in-memory database and fixtures.

### Frontend modules — `front/src/modules/{module}/`

- `pages/` — Define views rendered by routes.
- `components/` — Build Vue components specific to the module.
- `cruds/` — Define Drax CRUD configurations and custom views.
- `comboboxes/` — Build reusable entity selectors.
- `providers/` — Encapsulate calls to backend APIs.
- `interfaces/` — Define TypeScript contracts for module data.
- `routes/` — Map module routes to pages.
- `i18n/` — Define module translations.

### Shared frontend — `front/src/`

- `components/` — Build Vue components shared across modules.
- `composables/` — Encapsulate reusable Vue composition logic.
- `stores/` — Manage shared state with Pinia.
- `layouts/` — Define page layouts.
- `plugins/` — Configure and register Vue plugins and Vuetify themes.
- `router/` — Combine routes and configure navigation guards.
- `menu/` — Define navigation menus.
- `i18n/` — Combine Drax and module translations.
- `setup/` — Initialize application settings and Drax features.
- `types/` — Define shared TypeScript types.
- `assets/` — Store images and other bundled assets.
- `styles/` — Define global styles and Sass settings.

### Architecture generator — `arch/src/`

- `schemas/` — Define entity schemas for code generation.
- `index.ts` — Register schemas and run the Drax generator.

## Entity Architecture Rules

- Every entity must include Model, Schema, Interface, Controller, Service, Repository, and ServiceFactory.
- The Controller checks permissions and delegates most business logic to the Service.
- Controllers inherit all CRUD methods from Drax's `AbstractFastifyController`.
- `AbstractFastifyController` handles tenant and user filters, asserts, and setters.
- Services inherit all CRUD methods and Zod input and output validation from Drax's `AbstractService`.
- Use the pre- and post-operation hooks in both base classes to customize CRUD behavior.
- Database operations must be performed exclusively from the entity Repository.
- Communication between entities must go through their Services.
- When an entity needs to access another entity, import that entity ServiceFactory to obtain its Service instance.

## Backend Zod Schemas

- Single Source of Truth: Zod schemas define entity structures and runtime validation.
- EntityBaseSchema: Used for create/update inputs, with relationships represented by IDs.
- EntitySchema: Used for outputs, with relationships represented as populated objects.
- CRUD Services: Use both schemas to validate inputs and outputs.
- Fastify / Swagger / OpenAPI: CrudSchemaBuilder generates route schemas and API documentation from Zod.
- AI Tools: BuilderTool generates AI tool definitions from the same schemas.
- Schema First: Always update Zod schemas when modifying entities. Avoid duplicate definitions or manual JSON schemas.
- Type Conversion: Builders automatically adapt dates and other types to JSON Schema.
- Partial Updates (PATCH): Never inject default() values into fields that were not provided.

## Frontend Rules

- Prioritize using Vuetify components for the UI
- Prioritize using v-row and v-col for responsive layouts
- Prioritize using classes provided by Vuetify over custom classes
- Generate composable components to encapsulate reusable component logic
- Generate vue subcomponents when a vue component is very large and has sections that can be modularized
- Use i18n for labels and text

## Error Handling

- Always log the original error message, stack trace, and cause when available to backend `stderr` or `stdout`, even when returning a generic message to the user.
- Redact secrets and sensitive data from logs.
- Use built-in error classes from `@drax/common-back` (e.g., `NotFoundError`)
- Validate input using Zod schemas
