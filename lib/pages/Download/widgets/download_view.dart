import 'dart:isolate';
import 'dart:ui';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/ToolDownload.dart';
import 'package:hsm/tool/PathfoldTool.dart';
import 'package:flutter_downloader/flutter_downloader.dart';

import 'lazy_load_scroll.dart';

class TaskInfo {
  TaskInfo({required this.id, required this.name, required this.link});

  final String id;
  final String name;
  final String link;

  String? taskId;
  int? progress = 0;
  DownloadTaskStatus? status = DownloadTaskStatus.undefined;
}

class DownloadView extends StatefulWidget {
  final String category;

  const DownloadView({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => DownloadState();
}

class DownloadState extends State<DownloadView> {
  final ReceivePort _port = ReceivePort();

  List<TaskInfo> taskList = [];
  String search = "";
  int current = 1;
  int pageSize = 20;
  bool isLastPage = false;

  bool selectAll = false;
  Set<String> selectList = {};

  @override
  void initState() {
    super.initState();
    PathFoldUtil().init();

    _bindBackgroundIsolate();
    FlutterDownloader.registerCallback(downloadCallback, step: 1);
    getDownloadData(true);
  }

  @override
  void dispose() {
    _unbindBackgroundIsolate();
    super.dispose();
  }

  ///获取下载列表
  getDownloadData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      taskList.clear();
    }
    var response = await NetWork.getHttp(Api.downloadList, {
      "current": current,
      "pageSize": pageSize,
      "category": widget.category,
      "name": search
    });
    if (response["code"] == 1) {
      ToolDownloadListResponseEntity res =
          ToolDownloadListResponseEntity.fromMap(response);
      if (res.data!.isNotEmpty) {
        var currentList = res.data!
            .map((e) => TaskInfo(id: e.id, link: e.link, name: e.name))
            .toList();
        if (upDate) {
          taskList = currentList;
        } else {
          taskList.addAll(currentList);
        }
        _prepare(currentList);
        current++;
        if (res.data!.length < pageSize) {
          isLastPage = true;
        }
      } else {
        isLastPage = true;
        setState(() {
          taskList.clear();
        });
      }
    }
  }

  void _bindBackgroundIsolate() {
    final isSuccess = IsolateNameServer.registerPortWithName(
      _port.sendPort,
      'downloader_send_port',
    );
    if (!isSuccess) {
      _unbindBackgroundIsolate();
      _bindBackgroundIsolate();
      return;
    }
    _port.listen((dynamic data) {
      final taskId = (data as List<dynamic>)[0] as String;
      final status = DownloadTaskStatus(data[1] as int);
      final progress = data[2] as int;

      print(
        'Callback on UI isolate: '
        'task ($taskId) is in status ($status) and process ($progress)',
      );

      if (taskList.isNotEmpty) {
        final task = taskList.firstWhere((task) => task.taskId == taskId);
        setState(() {
          task
            ..status = status
            ..progress = progress;
        });
      }
    });
  }

  void _unbindBackgroundIsolate() {
    IsolateNameServer.removePortNameMapping('downloader_send_port');
  }

  @pragma('vm:entry-point')
  static void downloadCallback(
    String id,
    int status,
    int progress,
  ) {
    print(
      'Callback on background isolate: '
      'task ($id) is in status ($status) and process ($progress)',
    );

    IsolateNameServer.lookupPortByName('downloader_send_port')
        ?.send([id, status, progress]);
  }

  Future<void> _prepare(List<TaskInfo> _tasks) async {
    final tasks = await FlutterDownloader.loadTasks();

    if (tasks == null) {
      print('No tasks were retrieved from the database.');
      return;
    }

    for (final task in tasks) {
      for (final info in _tasks) {
        if (task.url == "$imageURL${info.link}") {
          info
            ..taskId = task.taskId
            ..status = task.status
            ..progress = task.progress;
        }
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LazyLoadScrollView(
      onEndOfPage: getDownloadData,
      isLoading: isLastPage,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView.builder(
                itemBuilder: _buildItem, itemCount: taskList.length),
          )
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          child: Checkbox(
            value: selectAll,
            onChanged: (value) {
              setState(() {
                selectAll = value!;
                if (selectAll) {
                  taskList.forEach((e) {
                    selectList.add(e.id);
                  });
                } else {
                  selectList.clear();
                }
              });
            },
          ),
        ),
        Text(
          "全选",
          style: TextStyle(color: aFF333333, fontSize: 12.sp),
        ),
        Expanded(
          child: Container(
            alignment: Alignment.center,
            height: 34.w,
            color: Colors.white,
            margin: EdgeInsets.only(
              left: 8.w,
              right: 8.w,
            ),
            child: TextField(
                textInputAction: TextInputAction.search,
                keyboardType: TextInputType.text,
                style: TextStyle(
                  fontSize: 12.sp,
                ),
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (value) {
                  search = value;
                  getDownloadData(true);
                },
                decoration: InputDecoration(
                    isCollapsed: true,
                    border: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.only(
                      left: 8.w,
                    ),
                    hintText: "文件名称关键词",
                    hintStyle: TextStyle(color: aFF666666, fontSize: 12.sp),
                    prefixIconConstraints: const BoxConstraints(maxHeight: 11),
                    suffixIcon: Container(
                      margin: EdgeInsets.only(right: 8.w),
                      child: Image.asset("search.png".imgAssts,
                          width: 14.w, height: 14.w),
                    ),
                    suffixIconConstraints:
                        BoxConstraints(maxWidth: 22.w, maxHeight: 14.w)),
                onSubmitted: (text) {}),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    TaskInfo item = taskList[index];

    return Container(
      padding: EdgeInsets.only(right: 10.w),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: aFFF1F1F1, width: .5)),
      ),
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  child: Checkbox(
                    value: selectList.contains(item.id),
                    onChanged: (value) {
                      if (value!) {
                        setState(() {
                          selectList.add(item.id);
                        });
                      } else {
                        setState(() {
                          selectList.remove(item.id);
                        });
                      }
                    },
                  ),
                ),
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: aFF333333,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _buildTrailing(item),
                ),
              ],
            ),
          ),
          if (item.status == DownloadTaskStatus.running ||
              item.status == DownloadTaskStatus.paused)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LinearProgressIndicator(
                value: item.progress! / 100,
              ),
            )
        ],
      ),
    );
  }

  void onActionTap(TaskInfo task) {
    debugPrint("状态:${task.status}");
    if (task.status == DownloadTaskStatus.undefined) {
      _requestDownload(task);
    } else if (task.status == DownloadTaskStatus.running) {
      _pauseDownload(task);
    } else if (task.status == DownloadTaskStatus.paused) {
      _resumeDownload(task);
    } else if (task.status == DownloadTaskStatus.complete ||
        task.status == DownloadTaskStatus.canceled) {
      onCancel(task);
    } else if (task.status == DownloadTaskStatus.failed) {
      _retryDownload(task);
    }
  }

  Future<void> onCancel(TaskInfo task) async {
    await FlutterDownloader.remove(
      taskId: task.taskId!,
      shouldDeleteContent: true,
    );
    setState(() {
      taskList.removeWhere((e) => e.id == task.id);
    });
  }

  Future<void> _requestDownload(TaskInfo task) async {
    task.taskId = await FlutterDownloader.enqueue(
      url: "$imageURL${task.link}",
      headers: {'auth': ''},
      savedDir: PathFoldUtil().getAppFold(),
      saveInPublicStorage: true,
    );
  }

  Future<void> _pauseDownload(TaskInfo task) async {
    await FlutterDownloader.pause(taskId: task.taskId!);
  }

  Future<void> _resumeDownload(TaskInfo task) async {
    final newTaskId = await FlutterDownloader.resume(taskId: task.taskId!);
    task.taskId = newTaskId;
  }

  Future<void> _retryDownload(TaskInfo task) async {
    final newTaskId = await FlutterDownloader.retry(taskId: task.taskId!);
    task.taskId = newTaskId;
  }

  _openDownloadedFile(TaskInfo? task) {
    final taskId = task?.taskId;
    if (taskId == null) {
      return;
    }

    FlutterDownloader.open(taskId: taskId);
  }

  Widget? _buildTrailing(TaskInfo task) {
    if (task.status == DownloadTaskStatus.undefined) {
      return IconButton(
        onPressed: () => onActionTap(task),
        constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
        icon: const Icon(Icons.file_download),
        tooltip: '下载',
      );
    } else if (task.status == DownloadTaskStatus.running) {
      return Row(
        children: [
          Text(
            '${task.progress}%',
            style: TextStyle(color: Colors.green, fontSize: 10.sp),
          ),
          IconButton(
            onPressed: () => onActionTap(task),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            icon: const Icon(Icons.pause, color: Colors.green),
            tooltip: '暂停',
          ),
        ],
      );
    } else if (task.status == DownloadTaskStatus.paused) {
      return Row(
        children: [
          Text('${task.progress}%',
              style: TextStyle(color: Colors.green, fontSize: 12.sp)),
          IconButton(
            onPressed: () => onActionTap(task),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            icon: const Icon(Icons.play_arrow, color: Colors.green),
            tooltip: '重试',
          ),
          IconButton(
            onPressed: () => onCancel(task),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            icon: const Icon(Icons.cancel, color: Colors.red),
            tooltip: '取消',
          ),
        ],
      );
    } else if (task.status == DownloadTaskStatus.complete) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          InkWell(
            onTap: _openDownloadedFile(task),
            child: Text('打开',
                style: TextStyle(color: Colors.green, fontSize: 12.sp)),
          ),
          IconButton(
            onPressed: () => onActionTap(task),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            icon: const Icon(Icons.delete),
            tooltip: '删除',
          )
        ],
      );
    } else if (task.status == DownloadTaskStatus.canceled) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('已取消', style: TextStyle(color: Colors.red, fontSize: 12.sp)),
          IconButton(
            onPressed: () => onActionTap(task),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            icon: const Icon(Icons.cancel),
            tooltip: '取消',
          )
        ],
      );
    } else if (task.status == DownloadTaskStatus.failed) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('失败', style: TextStyle(color: Colors.red, fontSize: 12.sp)),
          IconButton(
            onPressed: () => onActionTap(task),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            icon: const Icon(Icons.refresh, color: Colors.green),
            tooltip: '刷新',
          ),
        ],
      );
    } else if (task.status == DownloadTaskStatus.enqueued) {
      return Text('等待',
          style: TextStyle(color: Colors.orange, fontSize: 12.sp));
    } else {
      return null;
    }
  }
}
