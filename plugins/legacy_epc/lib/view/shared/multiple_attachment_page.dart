
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/model/custom_value.dart';
import 'package:epeoplecare/provider/alert_provider.dart';
import 'package:epeoplecare/provider/storage_provider.dart';
import 'package:epeoplecare/repository/media_repository.dart';
import 'package:epeoplecare/repository/repository.dart';
import 'package:epeoplecare/view/shared/image_detail.dart';
import 'package:epeoplecare/view/shared/pdf_viewer.dart';
import 'package:epeoplecare/view/shared/picker_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';


class MultipleAttachmentPage extends StatefulWidget {
  
  final List<Media> medias;
  final bool editable;
  final bool isExpand;
  final String? attachment;
  final bool filePicker;
  final bool galleryPicker;
  final CameraDevice preferredCameraDevice;
  final double padding;
  final Function? onPickerFile;
  final Map<String, String>? uploadParameters;
  final String? requirementsConfig;
  const MultipleAttachmentPage({Key? key, this.medias = const [], this.editable = false, this.isExpand = true, this.attachment, this.filePicker = true, this.galleryPicker = true, this.preferredCameraDevice = CameraDevice.rear, this.padding = 10.0, this.onPickerFile, this.uploadParameters, this.requirementsConfig}) : super(key: key);

  @override
  State<StatefulWidget>  createState() => _MultipleAttachmentPageState();
}

class _MultipleAttachmentPageState extends State<MultipleAttachmentPage> {
  
  bool _isExpand = true;
  final MediaRepository _mediaRepository = Repository().getMediaRepository();

  @override
  void initState() {
    super.initState();
    _isExpand = widget.isExpand;
    if(widget.attachment != null && widget.attachment != "") {
      widget.medias.add(
        Media(
          null, 
          null, 
          null, 
          null, 
          null, 
          null, 
          null, 
          null, 
          null,
          null,
          widget.attachment ?? "",
          "",
          "",
          0,
          "",
          true,
          ""
        )
      );
    }
  }

  
  @override
  Widget build(BuildContext context) {
    List<String> attachmentRequirements = _getAttachmentRequirements();
    return Column(
      children: [
        const SizedBox(
          height: 15.0,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.padding),
          child: Column(
            children: [
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  setState(() {
                    _isExpand = !_isExpand;
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: _addAttachment,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Visibility(
                            visible: widget.editable,
                            child: Icon(
                              Icons.add_circle,
                              color: Config.DEFAULT_COLOR,
                            ),
                          ),
                          SizedBox(
                            width: widget.editable ? 5.0 : 0.0,
                          ),
                          Text(
                            "${"Attachments".tr()} (${widget.medias.length})",
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      !_isExpand ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      size: 25.0, 
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 15.0,
              ),
              Divider(height: 1, color: Colors.grey.shade300),
            ],
          ),
        ),
        Visibility(
          visible: _isExpand,
          child: Container(
            color: Colors.grey[100],
            child: Column(
              children: [
                Visibility(
                  visible: attachmentRequirements.isNotEmpty,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "${"Attachment Requirements".tr()}: ${attachmentRequirements.join("; ")}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  constraints: const BoxConstraints(
                    minHeight: 100,
                  ),
                  child: widget.medias.isNotEmpty 
                    ? ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.medias.length,
                        separatorBuilder: (BuildContext bc, int index){
                          return Divider(color: Colors.grey[400]);
                        },
                        itemBuilder: (BuildContext bc, int index){
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Visibility(
                                visible: widget.editable,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      widget.medias.removeAt(index);
                                    });
                                  },
                                  child: const Icon(
                                    Icons.remove_circle,
                                    size: 25.0, 
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: () {
                                  if(widget.medias[index].contentType.contains("image")) {
                                    String? latitude = "", longitude = "", address = "";
                                    if(widget.medias[index].property != null) {
                                      try {
                                        Map<String, dynamic> property = json.decode(widget.medias[index].property ?? "{}");
                                        if(property.containsKey("latitude")) {
                                          latitude = property["latitude"];
                                        }
                                        if(property.containsKey("longitude")) {
                                          longitude = property["longitude"];
                                        }
                                        if(property.containsKey("address")) {
                                          address = property["address"];
                                        }
                                      } catch (e) {
                                      }
                                    }
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ImageDetail(
                                          url: "${Repository().getBaseUrl()}/api/v1/media/download/${widget.medias[index].id}",
                                          latitude: latitude,
                                          longitude: longitude,
                                          address: address,
                                        ),
                                      ),
                                    );
                                  } else if (widget.medias[index].contentType.contains("pdf")) {
                                    EasyLoading.show(status: "Please Wait".tr());
                                    _mediaRepository.download(widget.medias[index].name).then((value) async {
                                      if(value != null) {
                                        String dir = await StorageProvider().getExternalStorage();
                                        File file = File('$dir/${widget.medias[index].name}');
                                        await file.writeAsBytes(value);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => PdfViewer(path: file.path)
                                          ),
                                        );
                                      }
                                    }).whenComplete(() {
                                      EasyLoading.dismiss();
                                    });
                                  } else {
                                    EasyLoading.show(status: "Please Wait".tr());
                                    _mediaRepository.download(widget.medias[index].name).then((value) async {
                                      if(value != null) {
                                        if(Platform.isIOS) {
                                          String dir = await StorageProvider().getExternalStorage();
                                          File file = File('$dir/${widget.medias[index].name}');
                                          await file.writeAsBytes(value);
                                          final box = context.findRenderObject() as RenderBox?;
                                          await SharePlus.instance.share(
                                            ShareParams(
                                              files: [XFile(file.path)],
                                              sharePositionOrigin: box == null
                                                  ? null
                                                  : box.localToGlobal(Offset.zero) & box.size,
                                            ),
                                          );
                                        } else {
                                          Directory dir = Directory("/storage/emulated/0/Download");
                                          if(!await dir.exists()) dir = (await getExternalStorageDirectory())!;
                                          File file = File('${dir.path}/${widget.medias[index].name}');
                                          await file.writeAsBytes(value);
                                          AlertProvider.showAlertDialog(message: "${"File stored to folder".tr()} ${dir.path.replaceAll("/storage/emulated/0/", "")}");
                                        }
                                      }
                                    }).whenComplete(() {
                                      EasyLoading.dismiss();
                                    });
                                  }
                                },
                                child: Icon(
                                  Icons.download,
                                  size: 25.0, 
                                  color: Config.DEFAULT_COLOR,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Row(
                                  children: [
                                    Visibility(
                                      visible: _getDocumentType(widget.medias[index]) != null,
                                      child: Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          margin: const EdgeInsets.only(right: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[300],
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            _getDocumentType(widget.medias[index]) ?? "",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 11, color: Colors.black54),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        widget.medias[index].name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                )
                              ),
                            ],
                          );
                        }
                      )
                    : Center(
                      child: Text(
                        "No Data Found".tr(),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String? _getDocumentType(Media media) {
    if(media.property == null || media.property!.isEmpty) return null;

    try {
      Map<String, dynamic> property = json.decode(media.property!);
      String? documentType = property["documentType"] ?? property["attachmentDocument"];
      return documentType == null || documentType.isEmpty ? null : documentType;
    } catch (e) {
      return null;
    }
  }

  Future<void> _addAttachment() async {
    if(!widget.editable) return;
    if(widget.onPickerFile != null) {
      widget.onPickerFile!();
      return;
    }

    String? documentType;
    List<Map<String, dynamic>> requirements = _getAttachmentRequirementData();
    if(requirements.isNotEmpty) {
      documentType = await showModalBottomSheet<String>(
        context: Config.navigatorKey.currentContext!,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        builder: (BuildContext bc) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text("Document Type".tr()),
                ),
                Divider(height: 1, color: Colors.grey.shade300),
                ...requirements.map((requirement) {
                  String document = requirement["document"].toString();
                  int uploaded = widget.medias.where((media) =>
                    _getDocumentType(media)?.toLowerCase() == document.toLowerCase()).length;
                  return ListTile(
                    leading: Icon(
                      uploaded > 0 ? Icons.check_circle : Icons.description_outlined,
                      color: uploaded > 0 ? Colors.green : Config.DEFAULT_COLOR,
                    ),
                    title: Text(requirement["mandatory"] == true ? "$document *" : document),
                    trailing: uploaded > 0 ? Text(uploaded.toString()) : null,
                    onTap: () {
                      Navigator.pop(bc, document);
                    },
                  );
                }),
              ],
            ),
          );
        },
      );
      if(documentType == null) return;
    }

    File? file = await showModalBottomSheet<File>(
      context: Config.navigatorKey.currentContext!,
      builder: (BuildContext bc) {
        return PickerFile(
          filePicker: widget.filePicker,
          galleryPicker: widget.galleryPicker,
          preferredCameraDevice: widget.preferredCameraDevice,
        );
      },
    );
    if(file == null) return;

    Map<String, String>? parameters = widget.uploadParameters;
    if(documentType != null) {
      parameters = {
        "property": json.encode({"documentType": documentType}),
      };
    }

    EasyLoading.show(status: "Please Wait".tr());
    _mediaRepository.upload(file, "file", parameters).then((value) {
      setState(() {
        widget.medias.add(value.data);
      });
    }).whenComplete(() {
      EasyLoading.dismiss();
    });
  }

  List<Map<String, dynamic>> _getAttachmentRequirementData() {
    if(widget.requirementsConfig == null || widget.requirementsConfig!.isEmpty) return [];

    try {
      Map<String, dynamic> config = json.decode(widget.requirementsConfig!);
      dynamic requirements = config["attachmentRequirements"];
      if(requirements is! List) return [];

      return requirements.whereType<Map>()
          .map((requirement) => Map<String, dynamic>.from(requirement))
          .where((requirement) => (requirement["document"]?.toString() ?? "").trim().isNotEmpty)
          .toList();
    } catch (e) {
      return [];
    }
  }

  List<String> _getAttachmentRequirements() {
    return _getAttachmentRequirementData().map((requirement) {
        String document = requirement["document"]?.toString() ?? "";
        return requirement["mandatory"] == true ? "$document *" : document;
      }).toList();
  }
}
