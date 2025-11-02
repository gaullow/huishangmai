import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/SelectMubanResponse.dart';

class SelectMubanPage extends StatefulWidget {
  final List<SelectMuban> selectMubanList;
  const SelectMubanPage({Key? key, required this.selectMubanList})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  SelectMubanPageState createState() {
    SelectMubanPageState state = SelectMubanPageState(selectMubanList);
    state.isShowLoading = false;
    return state;
  }
}

class SelectMubanPageState extends BaseState<SelectMubanPage> {
  final List<SelectMuban> selectMubanList;

  SelectMubanPageState(this.selectMubanList);

  int didSelectMuban = -1;
  String? selectMubanImage;
  @override
  void initData() {}
  @override
  Widget initView(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          leading: Builder(
            builder: (BuildContext context) {
              return IconButton(
                icon:
                    Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
                onPressed: () {
                  popWidget();
                },
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          actions: [
            Button(
              isPublicBtn: true,
              onPressed: () {
                popWidget(obj: selectMubanImage);
              },
              child: Container(
                margin: EdgeInsets.only(right: 12.w),
                child: Text(
                  "确定",
                  style: TextStyle(
                      color: aFFBB937A,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600),
                ),
              ),
            )
          ],
          elevation: 0.0,
          title: Text(
            "选择模板",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 4.w,
            crossAxisSpacing: 4.w,
            childAspectRatio: 700 / 400,
          ),
          itemBuilder: itemBuilder,
          itemCount: selectMubanList.length,
        ));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    SelectMuban selectMuban = selectMubanList[index];
    return Button(
      isPublicBtn: true,
      onPressed: () {
        setState(() {
          didSelectMuban = index;
          selectMubanImage = selectMuban.image;
        });
      },
      child: Stack(children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          right: 0,
          child: CachedNetworkImage(
            imageUrl: selectMuban.image.imgURL,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: SizedBox(
            width: 28.w,
            height: 28.w,
            child: Radio(
              ///此单选框绑定的值 必选参数
              value: index,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

              fillColor: MaterialStateProperty.all(aFFFFCB34),
              // overlayColor: MaterialStateProperty.all(Colors.amber),

              ///当前组中这选定的值  必选参数
              groupValue: didSelectMuban,

              ///点击状态改变时的回调 必选参数
              onChanged: (v) {
                setState(() {
                  didSelectMuban = index;
                  selectMubanImage = selectMuban.image;
                });
              },
            ),
          ),
        )
      ]),
    );
  }
}
