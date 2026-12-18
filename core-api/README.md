# core-api

Kontrak dan tipe bersama untuk auth, business context, `Result`/`Failure`, CRUD,
pagination, request, picker, notifikasi, dan runtime.

Gunakan [gasione_core_api.dart](lib/gasione_core_api.dart) sebagai entry point.
Tipe picker ada di sini, sedangkan builder dan widget picker dimiliki
`core-ui`. Implementasi HTTP dan storage dimiliki `core-starter` dan package
fitur. [Batas package](../docs/startup-flow.md#batas-package)
