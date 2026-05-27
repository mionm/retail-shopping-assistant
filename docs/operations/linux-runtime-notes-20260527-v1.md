# Linux Runtime Notes: Shop Retail Provider

- Date: 2026-05-27
- Status: completed
- Related plan: ../../plans/running/plan-aihub-provider-linux-stability-20260527-v1.md
- Related log: ../../logs/testing/provider-linux-stability-20260527-v1.md

## Port Rule
AI Hub installs must use host ports in `6000-6050`. The provider records the selected ports in runtime env files and avoids fixed Docker container names so repeated installs do not collide.

## Common Linux Issues
- Run stop/clean before reinstalling when compose reports occupied ports.
- Keep `COMPOSE_PROJECT_NAME` stable per install directory so AI Hub can stop the right stack.
- Use hosted API mode for AMD/Windows/Linux without NVIDIA runtime.
- Do not commit `.runtime`, generated compose files or real keys.

## Verified Output
Evidence was captured locally under `test/provider-fix-evidence-2026-05-27/shop-retail-provider/` in the Hub workspace. It includes frontend, service health, memory cart, catalog query, rails check and SSE query stream screenshots for local and fresh clone runs.
