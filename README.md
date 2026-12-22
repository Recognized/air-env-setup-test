# Acme platform

This file provides guidance to developers and AI agents on how to work with the Acme platform as a single repository.

## Repository structure

This is a 'monorepo' containing the Acme core services. To work with it, check out the following repositories:

* check out https://github.com/Recognized/acme-orders to the ./orders folder under the root
* check out https://github.com/Recognized/acme-billing to the ./billing folder under the root
* check out https://github.com/Recognized/acme-users to the ./users folder under the root

Use `./scripts/clone-subprojects` to clone all the sub-projects at once.

- **orders/**: orders service (Node)
- **billing/**: billing service (Node)
- **users/**: user management service (Node)
- **docker/**: Docker Compose configuration for local development
- **scripts/**: shared tooling

## Build and test

Each service: `npm ci && npm test` in its folder. Shared tooling: `node --test scripts/*.test.js`.

## Local development

```bash
cd docker
docker compose up  # starts the databases
```
