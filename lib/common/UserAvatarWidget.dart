import 'package:hsm/common/BaseState.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';

const Size defSize = Size(45, 45);

class UserAvatarWidget extends StatefulWidget {
  final String avatar;
  final String? userId;
  final Size size;
  final bool isJumping;
  final String tostText;
  const UserAvatarWidget(
      {Key? key,
      required this.avatar,
      this.size = defSize,
      this.userId,
      this.isJumping = true,
      this.tostText = "您暂时没有查看权限"})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  UserAvatarWidgetState createState() {
    UserAvatarWidgetState state = UserAvatarWidgetState();
    state.isShowLoading = false;
    return state;
  }
}

class UserAvatarWidgetState extends BaseState<UserAvatarWidget> {
  getCardInfo() async {
    if (widget.isJumping) {
      pushWidget(VisitingCardPage(
        userId: widget.userId,
      ));
    } else {
      showToast(widget.tostText);
    }
  }

  @override
  void initData() {}
  Widget initView(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.userId == null
          ? null
          : () {
              getCardInfo();
            },
      child: Container(
        decoration: BoxDecoration(),
        child: CachedNetworkImage(
          imageUrl: widget.avatar.imgURL,
          fit: BoxFit.cover,
          width: widget.size.width,
          height: widget.size.height,
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
      ),
    );
  }
}
