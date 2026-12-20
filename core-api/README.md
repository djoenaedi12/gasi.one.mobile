# core-api

Kontrak dan tipe bersama untuk auth, business context, `Result`/`Failure`, CRUD,
pagination, request, picker, notifikasi, dan runtime.

`WorkflowRequest`, `WorkflowRequestDraft`, dan `WorkflowRequestRepository`
menjadi kontrak alur pengajuan lintas plugin. Model fitur menambahkan data dan
aturan bisnisnya melalui kontrak tersebut.

Gunakan [gasione_core_api.dart](lib/gasione_core_api.dart) sebagai entry point.
Tipe picker ada di sini, sedangkan builder dan widget picker dimiliki
`core-ui`. Implementasi HTTP dan storage dimiliki `core-starter` dan package
fitur. [Batas package](../docs/startup-flow.md#batas-package)
