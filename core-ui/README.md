# core-ui

Design system, lokalisasi bersama, picker bertipe, serta workspace dan Cubit
request. Fitur memasok data lewat repository dan mengelola lifecycle Cubit yang
dibuatnya.

Gunakan [gasione_core_ui.dart](lib/gasione_core_ui.dart) sebagai entry point.
Lihat [panduan design system](../docs/design-system.md) untuk memilih token,
komponen, dan feedback.

Komponen bersama tersedia di `design_system/`, `attachments/`, `custom_fields/`,
`pickers/`, dan `pagination/`. Folder `requests/` mengelola workspace, form,
summary, aksi, serta alur approval. Semua fitur mengakses API publik melalui
`gasione_core_ui.dart`.

Untuk fitur pengajuan, gunakan `RequestWorkspacePage`, `RequestFormPage`, dan
`RequestDetailFields`. `RequestFormCubit` mengatur lifecycle form, sedangkan
`RequestDetailCubit` dan `RequestPendingCountsCubit` menangani detail, aksi,
dan badge pending. Fitur memasok repository, field, filter tambahan, validasi
bisnis, dan pembentuk draft melalui kontrak `core-api`.

`RequestWorkspacePage` memiliki satu list Cubit per tab, sehingga teks
pencarian tetap tersimpan saat pengguna berpindah antara Submission dan
Approval. Saat pertama dibuka, tiap daftar Pending sekaligus memasok total
untuk badge tabnya. Jika pengguna mencari atau memakai filter tambahan, badge
tetap mewakili seluruh request Pending. Pesan bersama untuk alur ini dibaca
oleh `RequestLocalizations` dari ARB core-ui.

`AttachmentsField` menerima `requirements` (daftar
`RequestAttachmentRequirement`) dan `uploadParameters` secara opsional. Gunakan
`requestAttachmentRequirements(config)` dari core-starter untuk konfigurasi
`attachmentRequirements` API. Jenis dokumen dipilih sebelum sumber file dan
lampiran mandatory divalidasi bersama form. `AttachmentsView` menampilkan
jenis dokumen dan dapat menerima daftar persyaratan yang sama.
