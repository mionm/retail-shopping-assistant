# Retail Shopping Assistant Provider

Provider này chạy trợ lý mua sắm dạng container gồm UI, chain server, catalog retriever, memory retriever, guardrails, Milvus, MinIO và etcd.

## Chạy Nhanh

```bash
cp .env.example .env
# Điền NVIDIA_API_KEY hoặc NGC_API_KEY trong .env
scripts/setup.sh
scripts/start.sh
```

UI sẽ được in ra sau khi start, ví dụ `http://localhost:6010`.

```bash
scripts/stop.sh
```

## Port AI Hub

Mặc định provider dùng host port trong range `6000-6050` để không xung đột với AI Hub:

| Thành phần | Port mặc định |
| --- | --- |
| UI / nginx | `6010` |
| Chain server | `6011` |
| Catalog retriever | `6012` |
| Memory retriever | `6013` |
| Guardrails | `6014` |
| etcd | `6015` |
| MinIO API | `6016` |
| MinIO console | `6017` |
| Milvus | `6018` |
| Milvus health | `6019` |
| Local NIM services | `6020-6024` |

`scripts/start.sh` tự chọn port trống trong `PORT_MIN-PORT_MAX` nếu port cấu hình đang bận hoặc nằm ngoài range. Port cuối cùng được lưu tại `.runtime/ports.env`.

## Kiểm Tra Thật

Sau khi start, kiểm tra các endpoint:

```bash
source .runtime/ports.env
curl "http://localhost:${PORT_UI}/"
curl "http://localhost:${PORT_CHAIN}/health"
curl "http://localhost:${PORT_CATALOG}/health"
curl "http://localhost:${PORT_MEMORY}/health"
```

Luồng chat thật đi qua nginx:

```bash
curl -N "http://localhost:${PORT_UI}/api/query/stream" \
  -H "Content-Type: application/json" \
  -d '{"query":"Suggest one running shoe for daily training","user_id":"demo-user"}'
```

Không commit `.env`, log runtime, volume hoặc output test có chứa key.
