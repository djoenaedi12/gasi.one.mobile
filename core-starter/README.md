# core-starter

Implementasi HTTP, token, storage, runtime perangkat, lokasi, notifikasi, CRUD,
dan adapter data request/workflow.

Telusuri network melalui [ApiClient](lib/src/network/api_client.dart) dan
penyimpanan token melalui [SessionStore](lib/src/storage/session_store.dart).
[SecurePreferences](lib/src/storage/secure_preferences.dart) menyimpan seluruh
preferensi aplikasi dalam Secure Storage, dengan cache bertipe untuk pembacaan.
Saat startup pertama setelah upgrade, data SharedPreferences disalin dan
diverifikasi sebelum sumber lama dibersihkan. Host, auth, business context, dan
legacy menggunakan instance yang sama.

`ApiWorkflowRequestRepository` menyediakan query, CRUD, custom field, override
node, dan aksi workflow standar. Fitur menyediakan endpoint, entity/route type,
mapping data, dan filter khusus. `WorkflowRequestModel` membaca field workflow
dan membentuk payload bersama, termasuk lampiran dan custom field.
Gunakan [gasione_core_starter.dart](lib/gasione_core_starter.dart) sebagai entry
point. Barrel ini juga mengekspor kontrak `core-api`.
[Batas package](../docs/startup-flow.md#batas-package)
