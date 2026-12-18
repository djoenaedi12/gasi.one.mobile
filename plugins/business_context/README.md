# business_context

`BusinessContextService` memakai tenant API yang diberikan host untuk memuat
user, permission, license, timezone, dan registrasi push. Fitur membaca context
aktif dari kontrak `BusinessContextProvider`.

Telusuri [BusinessContextService](lib/src/application/business_context_service.dart)
dan [BusinessContextLoader](lib/src/application/business_context_loader.dart).
Gunakan [gasione_plugin_business_context.dart](lib/gasione_plugin_business_context.dart)
sebagai entry point. [Alur auth dan business context](../../docs/startup-flow.md#auth-dan-business-context)
