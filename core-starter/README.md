# core-starter

Implementasi HTTP, token, storage, runtime perangkat, lokasi, notifikasi, CRUD,
dan adapter data request/workflow.

Telusuri network melalui [ApiClient](lib/src/network/api_client.dart) dan
penyimpanan token melalui [SessionStore](lib/src/storage/session_store.dart).
Gunakan [gasione_core_starter.dart](lib/gasione_core_starter.dart) sebagai entry
point. Barrel ini juga mengekspor kontrak `core-api`.
[Batas package](../docs/startup-flow.md#batas-package)
