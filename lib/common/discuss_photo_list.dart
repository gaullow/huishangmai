import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class DiscussPhotoList extends StatefulWidget {
  final List<String> imgs;
  final index;
  final bool isNetImage;
  final String id;

  DiscussPhotoList(
    this.imgs,
    this.index, {
    this.isNetImage = true,
    this.id = "",
  });
  @override
  _DiscussPhotoListState createState() => _DiscussPhotoListState();
}

class _DiscussPhotoListState extends State<DiscussPhotoList> {
  late int index;
  ValueNotifier<double> _progress = ValueNotifier<double>(0);
  // 初始化tab控制器
  late PageController pageController;
  String imageUrl = "";
  bool visible = true;
  @override
  void initState() {
    super.initState();
    index = widget.index;
    pageController = PageController(initialPage: (widget.index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF111218),
      body: GestureDetector(
        onTapUp: (TapUpDetails details) {
          Navigator.of(context).pop();
        },
        onDoubleTap: () {},
        child: Stack(
          children: [
            Positioned(
              child: Container(
                color: Colors.black,
              ),
            ),
            PhotoViewGallery.builder(
              scrollPhysics: const BouncingScrollPhysics(),
              builder: (BuildContext context, int index) {
                ImageProvider provider;
                if (widget.isNetImage) {
                  provider =
                      CachedNetworkImageProvider(widget.imgs[index].imgURL);
                } else {
                  File imageFile = File(widget.imgs[index]);
                  provider = FileImage(imageFile);
                }

                return PhotoViewGalleryPageOptions(
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2,
                  imageProvider: provider,
                  heroAttributes: PhotoViewHeroAttributes(
                      tag: widget.imgs[index] + widget.id),
                );
              },
              itemCount: widget.imgs.length,
              loadingBuilder: loadingBuilder,
              backgroundDecoration: null,
              pageController: pageController,
              onPageChanged: (index) {
                setState(() {
                  // currentIndex = index;
                });
              },
            ),
            _progress.value > 0 && _progress.value < 1
                ? Center(
                    child: ValueListenableBuilder(
                      valueListenable: _progress,
                      builder:
                          (BuildContext context, double value, Widget? child) {
                        return CircularProgressIndicator(
                          value: value,
                          backgroundColor: Color(0x7FFFFFFF),
                        );
                      },
                    ),
                  )
                : Container()
          ],
        ),
      ),
    );
  }

  _saveImage() async {
    setState(() {
      _progress.value = 0.0001;
    });

    await _permission((hasPermission) async {
      if (hasPermission) {
        var result;
        var response = await Dio()
            .get(imageUrl, options: Options(responseType: ResponseType.bytes),
                onReceiveProgress: (count, total) {
          _progress.value = count / total;
        });

        result = await ImageGallerySaver.saveImage(
            Uint8List.fromList(response.data));

        if (result['isSuccess'] == true) {
          showToast("存储成功");
        } else {
          showToast("存储失败");
        }
        _progress.value = 0;
        setState(() {});
      } else {
        showToast("没有权限");
      }
    });
  }

  _permission(callback(bool hasPermission)) async {
    if (Platform.isAndroid) {
      if (await Permission.storage.request().isGranted) {
        callback(true);
      } else {
        callback(false);
      }
    } else {
      if (await Permission.photos.request().isGranted) {
        callback(true);
      } else {
        callback(false);
      }
    }
  }

  Widget loadingBuilder(
      BuildContext context, ImageChunkEvent? imageChunkEvent) {
    {
      if (imageChunkEvent?.cumulativeBytesLoaded == null) {
        return Container();
      }
      return Center(
        child: CircularProgressIndicator(
          value: imageChunkEvent!.cumulativeBytesLoaded.toDouble() /
              imageChunkEvent.expectedTotalBytes!.toDouble(),
          valueColor: AlwaysStoppedAnimation(Color(0xFF111218)),
          backgroundColor: Color(0x7FFFFFFF),
        ),
      );
    }
  }
}

class ShowLargeImage extends StatefulWidget {
  final String imageUrl;
  const ShowLargeImage(
    this.imageUrl, {
    Key? key,
  }) : super(key: key);
  @override
  ShowLargeImageState createState() {
    ShowLargeImageState _state = ShowLargeImageState(imageUrl);

    return _state;
  }
}

class ShowLargeImageState extends State<ShowLargeImage>
    with SingleTickerProviderStateMixin {
  ShowLargeImageState(this.imageUrl);
// ShowLargeImage(this.body);
  late final String imageUrl;
  bool visible = true;
  DefaultCacheManager cacheManager = DefaultCacheManager();
  TransformationController _transformationController =
      TransformationController();
  late Animation _animationReset;
  late AnimationController _controllerReset;
  bool isLocal = false;

  void _onAnimateReset() {
    _transformationController.value = _animationReset.value;
    if (!_controllerReset.isAnimating) {
      _animationReset.removeListener(_onAnimateReset);

      _controllerReset.reset();
    }
  }

  void _animateResetInitialize() {
    _controllerReset.reset();
    _animationReset = Matrix4Tween(
      begin: _transformationController.value,
      end: Matrix4.identity(),
    ).animate(_controllerReset);
    _animationReset.addListener(_onAnimateReset);
    _controllerReset.forward();
  }

  void _animateResetStop() {
    _controllerReset.stop();
    _animationReset.removeListener(_onAnimateReset);

    _controllerReset.reset();
  }

  void _onInteractionStart(ScaleStartDetails details) {
    if (_controllerReset.status == AnimationStatus.forward) {
      _animateResetStop();
    }
  }

  @override
  void initData() {
    _controllerReset = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  var _x = 0.0;

  Widget build(BuildContext context) {
    Widget image;
    CachedNetworkImageProvider provider =
        CachedNetworkImageProvider(imageUrl.imgURL);
    if (!isLocal) {
      image = CachedNetworkImage(
          cacheManager: cacheManager,
          // placeholder: (context, url) => Center(
          //       child: CircularProgressIndicator(),
          //     ),
          imageBuilder: (context, imageProvider) {
            return Image(
              image: imageProvider,
              fit: BoxFit.fitWidth,
              width: MediaQuery.of(context).size.width,
            );
          },
          progressIndicatorBuilder: (buildContext, url, downloadProgress) {
            if (downloadProgress.progress == 1) {
              visible = false;
            }

            return Center(
              child: CircularProgressIndicator(
                value: downloadProgress.progress,
                backgroundColor: Color(0x7FFFFFFF),
              ),
            );
          },
          imageUrl: imageUrl.imgURL,
          fit: BoxFit.scaleDown);
    } else {
      image = Image.file(
        File(imageUrl),
        width: MediaQuery.of(context).size.width,
        fit: BoxFit.fitWidth,
      );
    }

    return Center(
      child: Container(
        alignment: Alignment.center,
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: PhotoView(
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 2,
          imageProvider: provider,
          heroAttributes: PhotoViewHeroAttributes(tag: imageUrl),
        ),
      ),
    );
  }

  Matrix4 _matrixScale(Matrix4 matrix, double scale) {
    if (scale == 1.0) {
      return matrix.clone();
    }
    assert(scale != 0.0);

    // Don't allow a scale that results in an overall scale beyond min/max
    // scale.
    final double currentScale =
        _transformationController.value.getMaxScaleOnAxis();
    final double totalScale = currentScale * scale;
    final double clampedTotalScale = totalScale.clamp(
      0.5,
      2.0,
    );
    final double clampedScale = clampedTotalScale / currentScale;
    final Matrix4 nextMatrix = matrix.clone()..scale(clampedScale);

    // Ensure that the scale cannot make the child so big that it can't fit
    // inside the boundaries (in either direction).

    return nextMatrix;
  }

  _saveImage() async {
    await _permission((hasPermission) async {
      if (hasPermission) {
        var result;
        if (!isLocal) {
          var response = await Dio().get(imageUrl,
              options: Options(responseType: ResponseType.bytes));
          result = await ImageGallerySaver.saveImage(
              Uint8List.fromList(response.data));
        } else {
          result = await ImageGallerySaver.saveFile(imageUrl);
        }

        if (result['isSuccess'] == true) {
          showToast("存储成功");
        } else {
          showToast("存储失败");
        }
      } else {
        showToast("没有权限");
      }
    });
  }

  _permission(callback(bool hasPermission)) async {
    if (Platform.isAndroid) {
      if (await Permission.storage.request().isGranted) {
        callback(true);
      } else {
        callback(false);
      }
    } else {
      if (await Permission.photos.request().isGranted) {
        callback(true);
      } else {
        callback(false);
      }
    }
  }

  Future<ui.Image> _loadImageByProvider(
    ImageProvider provider, {
    ImageConfiguration config = ImageConfiguration.empty,
  }) async {
    Completer<ui.Image> completer = Completer<ui.Image>();
    late ImageStreamListener listener;
    ImageStream stream = provider.resolve(config);
    listener = ImageStreamListener((ImageInfo frame, bool sync) {
      final ui.Image image = frame.image;
      completer.complete(image);
      stream.removeListener(listener);
    });
    stream.addListener(listener); //添加监听
    return completer.future; //返回
  }
}
