import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_core_ui/src/pickers/picker_header.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

final class _PickedDocument extends PlatformFile {
  @override
  final name = 'support.pdf';
  @override
  final uri = Uri.file('/files/support.pdf');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FilePicker extends FilePickerPlatform {
  var picks = 0;
  final saves = <({String fileName, Uint8List bytes, String mimeType})>[];

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    picks++;
    return _PickedDocument();
  }

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    void Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saves.add((fileName: fileName, bytes: bytes, mimeType: mimeType));
    return Uri.file('/files/$fileName');
  }
}

final _previewImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAIAAAADCAIAAAA2iEnWAAAAEElEQVR4nGNw6VgFRAwoFABZuwjFvmlF0gAAAABJRU5ErkJggg==',
);

final class _Share extends SharePlatform {
  final calls = <ShareParams>[];

  @override
  Future<ShareResult> share(ShareParams params) async {
    calls.add(params);
    return const ShareResult('fixture-share', ShareResultStatus.success);
  }
}

final class _Attachments extends Fake implements AttachmentRepository {
  final uploads = <({String path, String name, String contentType})>[];
  final documentTypes = <String?>[];
  final uploadParameters = <Map<String, String>>[];
  final downloads = <String>[];

  @override
  Future<Result<List<int>>> download(String name) async {
    downloads.add(name);
    return Success(_previewImage);
  }

  @override
  Future<Result<RequestAttachment>> upload({
    required String path,
    required String name,
    required String contentType,
    String? documentType,
    Map<String, String> parameters = const {},
  }) async {
    uploads.add((path: path, name: name, contentType: contentType));
    documentTypes.add(documentType);
    uploadParameters.add(parameters);
    return Success(
      RequestAttachment(
        id: uploads.length,
        name: name,
        contentType: contentType,
        size: 100,
        property: {'documentType': ?documentType},
      ),
    );
  }
}

final class _References implements RequestReferenceRepository {
  final calls = <(RequestReferenceKind, Map<String, Object?>)>[];
  @override
  Future<Result<PageResult<RequestReference>>> list(
    RequestReferenceKind kind, {
    String search = '',
    int page = 0,
    int size = 20,
    Map<String, Object?> filters = const {},
  }) async {
    calls.add((kind, filters));
    return Success(
      PageResult(
        content: [RequestReference(id: 7, label: 'Office')],
        page: 0,
        size: 20,
        totalElements: 1,
        totalPages: 1,
      ),
    );
  }
}

void main() {
  testWidgets('attachment dialog selects and adds one file per source', (
    tester,
  ) async {
    final repository = _Attachments();
    final registry = PickerRegistry([
      attachmentPicker(),
      ...referencePickers(_References()),
    ]);
    final filePicker = _FilePicker();
    final previousPicker = FilePickerPlatform.instance;
    FilePickerPlatform.instance = filePicker;
    addTearDown(() => FilePickerPlatform.instance = previousPicker);

    const imageChannel = MethodChannel('plugins.flutter.io/image_picker');
    final messenger = tester.binding.defaultBinaryMessenger;
    final imageSources = <ImageSource>[];
    var cancelGallery = true;
    messenger.setMockMethodCallHandler(imageChannel, (call) async {
      expect(call.method, 'pickImage');
      final source = ImageSource.values[call.arguments['source'] as int];
      imageSources.add(source);
      return switch (source) {
        ImageSource.camera => '/photos/camera.jpg',
        ImageSource.gallery => cancelGallery ? null : '/photos/gallery.png',
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(imageChannel, null));

    var attachments = <RequestAttachment>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AttachmentsField(
              repository: repository,
              pickers: registry,
              attachments: attachments,
              onChanged: (value) => setState(() => attachments = value),
            ),
          ),
        ),
      ),
    );
    final dialog = find.byType(Dialog);
    Future<void> choose(String source) async {
      await tester.tap(find.text('Add attachment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(dialog, findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text('Choose attachment source'), findsOneWidget);
      for (final label in ['Camera', 'Photo library', 'Files']) {
        expect(
          find.descendant(of: dialog, matching: find.text(label)),
          findsOneWidget,
        );
      }
      await tester.tap(find.text(source));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
    }

    await choose('Camera');
    expect(attachments.map((file) => file.name), ['camera.jpg']);
    await tester.tap(find.text('camera.jpg'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppDialog, 'Attachment'), findsOneWidget);
    expect(repository.downloads, ['camera.jpg']);
    expect(find.byType(Image), findsOneWidget);
    final header = tester.widget<PickerHeader>(find.byType(PickerHeader));
    expect(header.title, 'Attachment');
    expect(header.topPadding, AppSpacing.sm);
    expect(find.byTooltip('Share attachment'), findsOneWidget);
    expect(find.byIcon(Icons.file_upload_outlined), findsOneWidget);
    expect(find.byIcon(Icons.file_download_outlined), findsOneWidget);
    for (final icon in [
      Icons.zoom_in_rounded,
      Icons.rotate_right_rounded,
      Icons.file_upload_outlined,
      Icons.file_download_outlined,
    ]) {
      final button = tester.widget<IconButton>(
        find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton)),
      );
      expect(button.color, AppColors.light.mutedForeground);
    }
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(), 2);
    await tester.tap(find.byTooltip('Rotate image'));
    await tester.pumpAndSettle();
    expect(tester.widget<RotatedBox>(find.byType(RotatedBox)).quarterTurns, 1);
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(), 1);
    await tester.tap(find.byTooltip('Download attachment'));
    await tester.pumpAndSettle();
    expect(filePicker.saves.single.fileName, 'camera.jpg');
    expect(filePicker.saves.single.bytes, _previewImage);
    expect(repository.downloads, ['camera.jpg']);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);

    await choose('Photo library');
    expect(repository.uploads, hasLength(1));
    expect(attachments, hasLength(1));

    cancelGallery = false;
    await choose('Photo library');
    await choose('Files');

    expect(imageSources, [
      ImageSource.camera,
      ImageSource.gallery,
      ImageSource.gallery,
    ]);
    expect(filePicker.picks, 1);
    expect(repository.uploads, [
      (
        path: '/photos/camera.jpg',
        name: 'camera.jpg',
        contentType: 'image/jpeg',
      ),
      (
        path: '/photos/gallery.png',
        name: 'gallery.png',
        contentType: 'image/png',
      ),
      (
        path: '/files/support.pdf',
        name: 'support.pdf',
        contentType: 'application/pdf',
      ),
    ]);
    expect(attachments.map((file) => file.name), [
      'camera.jpg',
      'gallery.png',
      'support.pdf',
    ]);
    final remove = find.descendant(
      of: find.widgetWithText(ListTile, 'gallery.png'),
      matching: find.byType(IconButton),
    );
    final removeButton = tester.widget<IconButton>(remove);
    expect((removeButton.icon as Icon).icon, Icons.remove_circle_outline);
    expect(removeButton.color, AppColors.light.destructiveText);
    final removeIcon = find.descendant(
      of: remove,
      matching: find.byIcon(Icons.remove_circle_outline),
    );
    expect(
      tester.getTopRight(removeIcon).dx,
      closeTo(
        tester.getTopRight(find.widgetWithText(AppButton, 'Add attachment')).dx,
        1,
      ),
    );
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(attachments.map((file) => file.name), ['camera.jpg', 'support.pdf']);

    await tester.tap(find.text('support.pdf'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Share'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Download'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(repository.downloads, ['camera.jpg']);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'configured document types are selected and validated by the form',
    (tester) async {
      final repository = _Attachments();
      final registry = PickerRegistry([
        attachmentPicker(),
        ...referencePickers(_References()),
      ]);
      final previousPicker = FilePickerPlatform.instance;
      FilePickerPlatform.instance = _FilePicker();
      addTearDown(() => FilePickerPlatform.instance = previousPicker);
      final form = GlobalKey<FormState>();
      const requirements = [
        RequestAttachmentRequirement(document: 'Receipt', mandatory: true),
        RequestAttachmentRequirement(document: 'Other evidence'),
      ];
      var attachments = <RequestAttachment>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Form(
                key: form,
                child: StatefulBuilder(
                  builder: (context, setState) => AttachmentsField(
                    repository: repository,
                    pickers: registry,
                    attachments: attachments,
                    requirements: requirements,
                    uploadParameters: const {'category': 'benefit'},
                    onChanged: (value) => setState(() => attachments = value),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('Attachment requirements: Receipt *; Other evidence'),
        findsOneWidget,
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required attachments: Receipt'), findsOneWidget);

      Future<void> openDocumentPicker() async {
        await tester.tap(find.text('Add attachment'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Document type'), findsOneWidget);
        expect(find.text('Choose attachment source'), findsNothing);
      }

      await openDocumentPicker();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(repository.uploads, isEmpty);

      await openDocumentPicker();
      await tester.tap(find.text('Receipt *'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Choose attachment source'), findsOneWidget);
      await tester.tap(find.text('Files'));
      await tester.pumpAndSettle();
      expect(repository.documentTypes, ['Receipt']);
      expect(repository.uploadParameters, [
        {'category': 'benefit'},
      ]);
      expect(attachments.single.documentType, 'Receipt');
      expect(find.widgetWithText(AppBadge, 'Receipt'), findsOneWidget);
      expect(form.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Required attachments: Receipt'), findsNothing);

      await openDocumentPicker();
      final receiptRow = find.widgetWithText(ListTile, 'Receipt *');
      expect(
        find.descendant(
          of: receiptRow,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: receiptRow, matching: find.text('1')),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Remove attachment'));
      await tester.pumpAndSettle();
      expect(attachments, isEmpty);
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required attachments: Receipt'), findsOneWidget);
    },
  );

  testWidgets('read-only image attachments open a preview and support retry', (
    tester,
  ) async {
    final image = RequestAttachment(
      id: 1,
      name: 'photo.png',
      contentType: 'application/octet-stream',
      size: 100,
      metadata: RequestAttachmentMetadata(
        latitude: '-6.29',
        longitude: '106.78',
        address: 'Jl. Sudirman, Jakarta',
        createdAt: DateTime(2026, 6, 18, 16, 18),
      ),
    );
    const document = RequestAttachment(
      id: 2,
      name: 'document.pdf',
      contentType: 'application/pdf',
      size: 100,
      property: {'attachmentDocument': 'Invoice'},
    );
    final downloaded = <RequestAttachment>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AttachmentsView(
            title: 'Attachments',
            attachments: [image, document],
            requirements: const [
              RequestAttachmentRequirement(
                document: 'Invoice',
                mandatory: true,
              ),
            ],
            download: (attachment) async {
              downloaded.add(attachment);
              return downloaded.length == 1
                  ? const FailureResult(NetworkFailure())
                  : Success(_previewImage);
            },
          ),
        ),
      ),
    );
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.byType(Divider), findsNothing);
    expect(find.byIcon(Icons.attach_file), findsNothing);
    expect(find.byIcon(Icons.file_download_outlined), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.text('photo.png'), findsOneWidget);
    expect(
      DefaultTextStyle.of(tester.element(find.text('photo.png'))).style.color,
      AppColors.light.primary,
    );
    expect(find.text('document.pdf'), findsOneWidget);
    expect(find.text('Attachment requirements: Invoice *'), findsOneWidget);
    expect(find.widgetWithText(AppBadge, 'Invoice'), findsOneWidget);
    await tester.tap(find.text('document.pdf'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Share'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Download'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(downloaded, isEmpty);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await tester.tap(find.text('photo.png'));
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorView), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(downloaded, [image, image]);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('-6.29, 106.78'), findsOneWidget);
    expect(find.text('Jl. Sudirman, Jakarta'), findsOneWidget);
    expect(find.text('18 Jun 2026, 16:18'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('document dialog downloads and shares the original file', (
    tester,
  ) async {
    final share = _Share();
    final previousShare = SharePlatform.instance;
    SharePlatform.instance = share;
    addTearDown(() => SharePlatform.instance = previousShare);
    final filePicker = _FilePicker();
    final previousPicker = FilePickerPlatform.instance;
    FilePickerPlatform.instance = filePicker;
    addTearDown(() => FilePickerPlatform.instance = previousPicker);
    const attachment = RequestAttachment(
      id: 1,
      name: 'uploads/receipt.pdf',
      contentType: 'application/pdf',
      size: 4,
    );
    const bytes = [37, 80, 68, 70];
    var loads = 0;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AttachmentButton(
            attachments: const [attachment],
            download: (_) async {
              loads++;
              return loads == 1
                  ? const FailureResult(NetworkFailure())
                  : const Success(bytes);
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.text('receipt.pdf'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(loads, 0);

    await tester.tap(find.widgetWithText(AppButton, 'Download'));
    await tester.pumpAndSettle();
    expect(find.text('Could not download the attachment'), findsOneWidget);
    expect(filePicker.saves, isEmpty);
    await tester.tap(find.widgetWithText(AppButton, 'Download'));
    await tester.pumpAndSettle();
    expect(filePicker.saves.single.fileName, 'receipt.pdf');
    expect(filePicker.saves.single.bytes, bytes);
    expect(filePicker.saves.single.mimeType, 'application/pdf');

    await tester.tap(find.widgetWithText(AppButton, 'Share'));
    await tester.pumpAndSettle();
    final params = share.calls.single;
    expect(params.fileNameOverrides, ['receipt.pdf']);
    expect(params.files!.single.mimeType, 'application/pdf');
    expect(await params.files!.single.readAsBytes(), bytes);
    expect(params.sharePositionOrigin, isNotNull);
    expect(loads, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('attachment preview matches the reference picker header', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final references = _References();
    final registry = PickerRegistry([
      attachmentPicker(),
      ...referencePickers(references),
    ]);
    RequestReference? selection;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: [...AppLocalizations.localizationsDelegates],
        home: PickerScope(
          launcher: registry,
          child: Scaffold(
            body: Column(
              children: [
                Builder(
                  builder: (context) => TextButton(
                    onPressed: () async {
                      selection = await PickerScope.of(context).open(
                        context,
                        RequestPickerKeys.workingLocation,
                        request: const PickerRequest(
                          title: 'Choose location',
                          arguments: {'active': true},
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
                AttachmentsView(
                  title: 'Attachments',
                  attachments: const [
                    RequestAttachment(
                      id: 1,
                      name: 'photo.png',
                      contentType: 'image/png',
                      size: 100,
                    ),
                  ],
                  download: (_) async => Success(_previewImage),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final dialog = find.byType(Dialog);
    final headerFinder = find.byType(PickerHeader);
    ({Size size, Offset titleOffset, Offset closeOffset, TextStyle? style})
    headerLayout(String title) {
      final titleFinder = find.descendant(
        of: headerFinder,
        matching: find.text(title),
      );
      final closeFinder = find.descendant(
        of: headerFinder,
        matching: find.byIcon(Icons.close),
      );
      final divider = tester.widget<Divider>(
        find.descendant(
          of: find.byType(AppDialogDivider),
          matching: find.byType(Divider),
        ),
      );
      expect(divider.height, 1);
      expect(divider.color, AppColors.light.border);
      expect(
        tester.getTopLeft(find.byType(AppDialogDivider)).dy,
        tester.getBottomLeft(headerFinder).dy,
      );
      final origin = tester.getTopLeft(headerFinder);
      return (
        size: tester.getSize(headerFinder),
        titleOffset: tester.getTopLeft(titleFinder) - origin,
        closeOffset: tester.getTopLeft(closeFinder) - origin,
        style: tester.widget<Text>(titleFinder).style,
      );
    }

    expect(dialog, findsOneWidget);
    final header = tester.widget<PickerHeader>(headerFinder);
    expect(header.title, 'Choose location');
    expect(header.topPadding, AppSpacing.sm);
    expect(
      find.descendant(of: dialog, matching: find.text('Choose location')),
      findsOneWidget,
    );
    expect(references.calls.single.$1, RequestReferenceKind.workingLocation);
    expect(references.calls.single.$2, {'active': true});
    final pickerHeader = headerLayout('Choose location');
    await tester.tap(find.text('Office'));
    await tester.pumpAndSettle();
    expect(selection?.id, 7);
    expect(dialog, findsNothing);
    expect(find.text('Open'), findsOneWidget);
    await tester.tap(find.text('photo.png'));
    await tester.pumpAndSettle();
    expect(headerLayout('Attachment'), pickerHeader);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });
}
