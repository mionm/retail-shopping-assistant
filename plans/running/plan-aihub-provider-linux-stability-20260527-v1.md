# Plan: aihub-provider-linux-stability

- Created: 2026-05-27 00:00
- Updated: 2026-05-27 23:40
- Status: completed
- Related log: logs/testing/provider-linux-stability-20260527-v1.md
- Related doc: docs/operations/linux-runtime-notes-20260527-v1.md

## Goal
Ổn định Shop Retail Provider khi AI Hub clone lại repo, giữ host port trong `6000-6050` và chạy hosted API mode không phụ thuộc local GPU.

## Scope
- In: Docker Compose project name, port allocator, health checks, memory cart, catalog query, guardrails, SSE query stream, fresh clone install.
- Out: không commit key thật, không push evidence Hub tổng, không bật local NIM.

## Skills
- testing-skill
- plan-skill
- logging-skill
- documentation-skill
- push-code-skill

## Phases
| Phase | Goal | Status | Evidence |
| --- | --- | --- | --- |
| 1 | Fix port range và compose override | done | commit `d2b97fe` |
| 2 | Fix compose project name ổn định | done | commit `362ac23` |
| 3 | Test API/UI chức năng thật | done | health, cart, catalog, rails, SSE |
| 4 | Fresh clone và push source | done | `origin/main` tại `362ac23` |

## Verification
- `./setup.sh --up`
- Health endpoints cho catalog, memory, chain.
- Cart memory, catalog query, rails input check, nginx SSE query stream.
- Fresh clone từ GitHub sau push.

## Close Criteria
- Clone lại từ GitHub chạy ổn trong `6000-6050`.
- Chức năng chính có output thật và ảnh chứng minh.
- Không lưu secret vào repo.
