# Log: provider Linux stability 2026-05-27

- Started: 2026-05-27
- Finished: 2026-05-27
- Status: completed
- Plan: plans/running/plan-aihub-provider-linux-stability-20260527-v1.md
- Doc: docs/operations/linux-runtime-notes-20260527-v1.md

## Mục Tiêu
Kiểm tra Shop Retail Provider chạy thật sau khi fix port, compose override và project name.

## Command Chính
- `./setup.sh --up`
- `docker compose ps`
- Gọi health endpoints, cart memory, catalog query, guardrails, SSE stream.
- Fresh clone repo và chạy lại.

## Kết Quả
- Source đã push: `362ac23` trên `origin/main`.
- Host ports nằm trong `6000-6050`.
- Health endpoints pass.
- Cart, catalog, guardrails và query stream có output thật.

## Lỗi Linux Hay Gặp
- Fixed container name làm clone/install sau xung đột với container cũ.
- Compose override sai có thể mất service hoặc port mapping.
- Orphan network/container chiếm port sau khi stop không sạch.
- Local GPU/NIM không phù hợp AMD/Windows; hosted API mode là đường ổn định.

## Rủi Ro Còn Lại
- Cần NVIDIA key thật cho câu trả lời LLM end-to-end; health và retrieval không thay thế kiểm thử model.
