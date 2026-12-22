# Acme platform

Root of the Acme platform monorepo. The services live in their own private repositories and are cloned into this folder:

- `orders/`: orders service (Node)
- `billing/`: billing service (Node)

Run `./scripts/clone-subprojects` to clone them all. In cloud environments `.air/cloud/startup.sh` does it with a
read-only GitHub token.

`scripts/` has the shared tooling. Test it with `node --test scripts/*.test.js`.
