library flutter_quill_extensions;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:hsm/tool/StringTool.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:path/path.dart';

import 'embeds/builders.dart';
import 'embeds/embed_types.dart';
import 'embeds/toolbar/camera_button.dart';
import 'embeds/toolbar/formula_button.dart';
import 'embeds/toolbar/image_button.dart';
import 'embeds/toolbar/video_button.dart';

export 'embeds/embed_types.dart';
export 'embeds/toolbar/camera_button.dart';
export 'embeds/toolbar/formula_button.dart';
export 'embeds/toolbar/image_button.dart';
export 'embeds/toolbar/image_video_utils.dart';
export 'embeds/toolbar/video_button.dart';
export 'embeds/utils.dart';

enum SelectionType {
  none,
  word,
  // line,
}

class FlutterQuillEmbeds {
  static List<EmbedBuilder> builders(
          {void Function(GlobalKey videoContainerKey)? onVideoInit}) =>
      [
        ImageEmbedBuilder(),
        VideoEmbedBuilder(onVideoInit: onVideoInit),
        FormulaEmbedBuilder(),
      ];

  static List<EmbedButtonBuilder> buttons({
    bool showImageButton = true,
    bool showVideoButton = true,
    bool showCameraButton = true,
    bool showFormulaButton = false,
    OnImagePickCallback? onImagePickCallback,
    OnVideoPickCallback? onVideoPickCallback,
    MediaPickSettingSelector? mediaPickSettingSelector,
    MediaPickSettingSelector? cameraPickSettingSelector,
    FilePickImpl? filePickImpl,
    WebImagePickImpl? webImagePickImpl,
    WebVideoPickImpl? webVideoPickImpl,
  }) {
    return [
      if (showImageButton)
        (controller, toolbarIconSize, iconTheme, dialogTheme) => ImageButton(
              icon: Icons.image,
              iconSize: toolbarIconSize,
              controller: controller,
              onImagePickCallback: onImagePickCallback,
              filePickImpl: filePickImpl,
              webImagePickImpl: webImagePickImpl,
              mediaPickSettingSelector: mediaPickSettingSelector,
              iconTheme: iconTheme,
              dialogTheme: dialogTheme,
            ),
      if (showVideoButton)
        (controller, toolbarIconSize, iconTheme, dialogTheme) => VideoButton(
              icon: Icons.movie_creation,
              iconSize: toolbarIconSize,
              controller: controller,
              onVideoPickCallback: onVideoPickCallback,
              filePickImpl: filePickImpl,
              webVideoPickImpl: webImagePickImpl,
              mediaPickSettingSelector: mediaPickSettingSelector,
              iconTheme: iconTheme,
              dialogTheme: dialogTheme,
            ),
      if ((onImagePickCallback != null || onVideoPickCallback != null) &&
          showCameraButton)
        (controller, toolbarIconSize, iconTheme, dialogTheme) => CameraButton(
              icon: Icons.photo_camera,
              iconSize: toolbarIconSize,
              controller: controller,
              onImagePickCallback: onImagePickCallback,
              onVideoPickCallback: onVideoPickCallback,
              filePickImpl: filePickImpl,
              webImagePickImpl: webImagePickImpl,
              webVideoPickImpl: webVideoPickImpl,
              cameraPickSettingSelector: cameraPickSettingSelector,
              iconTheme: iconTheme,
            ),
      if (showFormulaButton)
        (controller, toolbarIconSize, iconTheme, dialogTheme) => FormulaButton(
              icon: Icons.functions,
              iconSize: toolbarIconSize,
              controller: controller,
              iconTheme: iconTheme,
              dialogTheme: dialogTheme,
            )
    ];
  }
}

Future<String> onImagePickCallback(File file) async {
  PutResponse? response = await ImageUpload.instance.uploadFile(file);
  if (response != null) {
    return response.key!.imgURL;
  }
  // Copies the picked file from temporary cache to applications directory
  final appDocDir = await getApplicationDocumentsDirectory();
  final copiedFile =
      await file.copy('${appDocDir.path}/${basename(file.path)}');
  return copiedFile.path.toString();
}

Future<String> onImagePaste(Uint8List imageBytes, void Function() fn) async {
  // Saves the image to applications directory
  final appDocDir = await getApplicationDocumentsDirectory();
  final file = await File(
          '${appDocDir.path}/${basename('${DateTime.now().millisecondsSinceEpoch}.png')}')
      .writeAsBytes(imageBytes, flush: true);
  fn();
  return file.path.toString();
}

getQuillToolbar(
  QuillController controller,
  VoidCallback? afterButtonPressed,
) {
  return QuillToolbar.basic(
    controller: controller,
    showFontFamily: false,
    // showFontSize: false,
    showBoldButton: false,
    showItalicButton: false,
    showUnderLineButton: false,
    showStrikeThrough: false,
    showInlineCode: false,
    showColorButton: false,
    showBackgroundColorButton: false,
    showClearFormat: false,
    showLeftAlignment: false,
    showCenterAlignment: false,
    showRightAlignment: false,
    showJustifyAlignment: false,
    showHeaderStyle: false,
    showListNumbers: false,
    showListBullets: false,
    showListCheck: false,
    showCodeBlock: false,
    showQuote: false,
    showIndent: false,
    showLink: false,
    // showUndo: true,
    // showRedo: true,
    multiRowsDisplay: false,
    showSearchButton: false,
    embedButtons: FlutterQuillEmbeds.buttons(
      showVideoButton: false,
      showCameraButton: false,
      onImagePickCallback: onImagePickCallback,
    ),
    // showAlignmentButtons: true,
    afterButtonPressed: afterButtonPressed,
    locale: const Locale('zh', 'cn'),
  );
}
