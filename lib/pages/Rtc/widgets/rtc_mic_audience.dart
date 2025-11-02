import 'package:hsm/common/BaseState.dart';

import 'rtc_base.dart';

class RtcMicAudienceView extends StatefulWidget {
  final ValueChanged<MetaType> onChanged;

  const RtcMicAudienceView({
    Key? key,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcMicAudienceState();
}

class RtcMicAudienceState extends State<RtcMicAudienceView> {
  RtcMicType current = RtcMicType(
      icon: Icons.mic_none, status: 0, metaType: MetaType.audienceMicOffline);

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleMic() async {
    if (current.status == 0) {
      await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("提示"),
            content: const Text("确定发起连麦吗?"),
            actions: <Widget>[
              TextButton(
                child: const Text("取消"),
                onPressed: () => Navigator.of(context).pop(), // 关闭对话框
              ),
              TextButton(
                child: const Text("确定"),
                onPressed: () {
                  widget.onChanged(MetaType.audienceMicRequest);
                  setState(() {
                    current = RtcMicType(
                        icon: Icons.settings_voice,
                        status: 1,
                        metaType: MetaType.audienceMicRequest);
                  });
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          );
        },
      );
    } else if (current.status == 1) {
      await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("提示"),
            content: const Text("确定取消连麦吗?"),
            actions: <Widget>[
              TextButton(
                child: const Text("取消"),
                onPressed: () => Navigator.of(context).pop(), // 关闭对话框
              ),
              TextButton(
                child: const Text("确定"),
                onPressed: () {
                  widget.onChanged(MetaType.audienceMicCancel);
                  setState(() {
                    current = RtcMicType(
                        icon: Icons.mic_none,
                        status: 0,
                        metaType: MetaType.audienceMicOffline);
                  });
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          );
        },
      );
    } else if (current.status == 2) {
      await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("提示"),
            content: const Text("确定关闭连麦吗?"),
            actions: <Widget>[
              TextButton(
                child: const Text("取消"),
                onPressed: () => Navigator.of(context).pop(), // 关闭对话框
              ),
              TextButton(
                child: const Text("确定"),
                onPressed: () {
                  widget.onChanged(MetaType.connectMicClose);
                  setState(() {
                    current = RtcMicType(
                        icon: Icons.mic_none,
                        status: 0,
                        metaType: MetaType.audienceMicOffline);
                  });
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          );
        },
      );
    }
  }

  updateMicStatus(MetaType metaType) {
    if (metaType == MetaType.audienceMicOffline) {
      setState(() {
        current = RtcMicType(
            icon: Icons.mic_none,
            status: 0,
            metaType: MetaType.audienceMicOffline);
      });
    } else if (metaType == MetaType.audienceMicJoin) {
      setState(() {
        current = RtcMicType(
            icon: Icons.mic_off, status: 2, metaType: MetaType.audienceMicJoin);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _handleMic,
      child: Container(
        width: 35,
        height: 35,
        margin: const EdgeInsets.only(left: 4.0, right: 4.0),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.all(
            Radius.circular(20.0),
          ),
        ),
        child: Icon(
          current.icon,
          color: Colors.white,
          size: 22.0,
        ),
      ),
    );
  }
}
