import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:hsm/common/BaseState.dart' hide Response;

export 'APIUrl.dart';

class CrossIsolatesMessage<T> {
  final SendPort sender;
  final Map<String, dynamic> params;
  final String method;
  final String url;
  final String token;
  CrossIsolatesMessage(this.url, this.method,
      {required this.sender, required this.params, required this.token});
}

class NetWork {
  static const String GET = 'get';
  static const String POST = 'post';
  static const String PUT = 'put';
  static const String DELETE = 'delete';
  static const String DATA = 'data';
  static const String CODE = 'errorCode';
  static bool needRefresh = true;
  static List refreshList = [];

  // thread

  // 新的 isolate 端口
  // 该端口将在未来使用
  // 用来给 isolate 发送消息
  late SendPort newIsolateSendPort;

  //
  // 新 Isolate 实例
  late Isolate newIsolate;

  late Dio dio;

  static NetWork? _instance;
  bool antiDuplication = false;

  String _requstMD5 = "";
  DateTime _requstTime = DateTime.now();

  DateTime get requstTime => _requstTime;

  set requstTime(DateTime value) {
    _requstTime = value;
  }

  NetWork() {
    var options = BaseOptions(
        baseUrl: Api.baseURL,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'platform': Platform.isAndroid ? 'android' : 'ios',
          'user-agent': Platform.isAndroid ? 'android' : 'ios'
        },
        // contentType: 'application/json',
        responseType: ResponseType.json);
    dio = Dio(options);
    (dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate =
        (client) {
      client.badCertificateCallback = (cert, host, port) {
        return true; // 返回true强制通过
      };
      return null;
    };

    //分线程
    // callerCreateIsolate();
    if (kDebugMode) {
      setNetProxy("192.168.2.101:8888");
    }
  }

  setNetProxy(String netProxy) async {
    // final host = await NetworkInfo().getWifiGatewayIP();
    // if (host == "192.168.2.1") {
    // print(host);
    (dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate =
        (client) {
      // config the http client
      client.findProxy = (uri) {
        //proxy all request to localhost:8888
        return "PROXY $netProxy";
      };
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        return true;
      };
      // you can also create a new HttpClient to dio
      return client;
    };
    // }
  }

  static NetWork getInstance() {
    _instance ??= NetWork();
    return _instance!;
  }

  //
// 启动一个新的 isolate
// 然后开始第一次握手
//
//
  void callerCreateIsolate() async {
    //
    // 本地临时 ReceivePort
    // 用于检索新的 isolate 的 SendPort
    //
    ReceivePort newIsolateReceivePort = ReceivePort();
    //
    // 初始化新的 isolate
    //
    newIsolate = await Isolate.spawn(
      callbackFunction,
      newIsolateReceivePort.sendPort,
    );

    //
    // 检索要用于进一步通信的端口
    //
    //
    newIsolateSendPort = await newIsolateReceivePort.first;
  }

  //
// 向新 isolate 发送消息并接收回复的方法
//
//
// 在该例中，我将使用字符串进行通信操作
// （发送和接收的数据）
//
  Future<dynamic> sendReceive(String url, String method,
      Map<String, dynamic> params, String token) async {
    //
    // 创建一个临时端口来接收回复
    //
    ReceivePort port = ReceivePort();

    //
    // 发送消息到 Isolate，并且
    // 通知该 isolate 哪个端口是用来提供
    // 回复的
    //
    newIsolateSendPort.send(CrossIsolatesMessage(url, method,
        sender: port.sendPort, params: params, token: token));

    //
    // 等待回复并返回
    //
    var responseData = await port.first;
    if (kDebugMode) {
      print(responseData.toString());
    }
    return responseData;
  }

  static void callbackFunction(SendPort callerSendPort) {
    //
    // 初始化一个 SendPort 来接收来自调用者的消息
    //
    //
    // ReceivePort newIsolateReceivePort = ReceivePort();

    //
    // 向调用者提供该 isolate 的 SendPort 引用
    //
    ReceivePort newIsolateReceivePort = ReceivePort();
    callerSendPort.send(newIsolateReceivePort.sendPort);
    if (kDebugMode) {
      print("执行hash $newIsolateReceivePort.hashCode");
    }

    //
    // 监听输入报文、处理并提供回复的
    // Isolate 主程序
    //
    newIsolateReceivePort.listen((dynamic message) async {
      CrossIsolatesMessage incomingMessage = message as CrossIsolatesMessage;

      //
      // 发送处理的结果
      //
      Map res = await NetWork().get(
        incomingMessage.url,
        incomingMessage.params,
      );

      // incomingMessage.sender.send(res);
      Isolate.exit(incomingMessage.sender, res);
      // newIsolateReceivePort.close();
    });
  }

  //  get请求
  get(String url, [params]) async {
    return await _requstHttp(url, GET, params);
  }

  static getHttp(String url, [params]) async {
    return getInstance().get(url, params);
  }

  //  post请求
  post(String url, [params, bool isShowLoding = true]) async {
    return await _requstHttp(url, POST, params, null, isShowLoding);
  }

  static postHttp(String url, [params, bool isShowLoding = true]) async {
    return getInstance().post(url, params, isShowLoding);
  }

  //  put请求
  put(String url, [params, bool isShowLoding = true]) async {
    return await _requstHttp(url, PUT, params, null, isShowLoding);
  }

  static putHttp(String url, [params, bool isShowLoding = true]) async {
    return getInstance().put(url, params, isShowLoding);
  }

  //  带token的get请求
  Future<dynamic> getWithToken(String url, [params]) async {
    _addStartHttpInterceptor(dio); //添加请求之前的拦截器

    return await _requstHttp(url, GET, params);
  }

  //  带token的get请求
  static Future<dynamic> getWithTokenHttp(String url, [params]) async {
    return await getInstance().getWithToken(url, params);
  }

  //带token的post请求
  Future<dynamic> postWithToken(String url,
      [params,
      bool? noLoading,
      bool isShowLoding = true,
      String token = ""]) async {
    _addStartHttpInterceptor(dio, intoken: token); //添加请求之前的拦截器
    return await _requstHttp(url, POST, params, noLoading, isShowLoding);
  }

  //带token的post请求
  static Future<dynamic> postWithTokenHttp(String url,
      [params,
      bool? noLoading,
      bool isShowLoding = true,
      String token = ""]) async {
    return await getInstance()
        .postWithToken(url, params, noLoading, isShowLoding, token);
  }

//  put请求
  putWithToken(String url,
      [params, bool isShowLoding = true, String token = ""]) async {
    _addStartHttpInterceptor(dio, intoken: token); //添加请求之前的拦截器

    return await _requstHttp(url, PUT, params, null, isShowLoding);
  }

  static putWithTokenHttp(String url,
      [params, bool isShowLoding = true]) async {
    return getInstance().putWithToken(url, params, isShowLoding);
  }

  //  带token的delete请求
  Future<dynamic> deleteWithToken(String url, [params]) async {
    _addStartHttpInterceptor(dio); //添加请求之前的拦截器

    return await _requstHttp(url, DELETE, params);
  }

  static Future<dynamic> deleteWithTokenHttp(String url, [params]) async {
    return await getInstance().deleteWithToken(url, params);
  }

  _addStartHttpInterceptor(
    Dio dio, {
    String intoken = "",
  }) {
    if (intoken.isEmpty) {
      intoken = globalUserData?.token ?? "";
    }
    if (intoken.isNotEmpty) {
      // 添加token
      dio.interceptors.add(
          InterceptorsWrapper(onRequest: (options, requestInterceptorHandler) {
        // print('${options.baseUrl}, ${options.path}');
        options.headers['token'] = intoken;
        // options.headers['content-type'] = isUpload ? 'multipart/form-data' : 'application/json';
        return requestInterceptorHandler.next(options);
      }));
    }
  }

  //请求方法
  _requstHttp(String url,
      [String? method,
      Map<String, dynamic>? params,
      bool? noLoading,
      bool isShowLoding = true]) async {
    String requstMD5 = "";
    DateTime requstTime = DateTime.now();

    if (params == null || params.isEmpty) {
      requstMD5 = url.md5;
    } else {
      requstMD5 = (url + json.encode(params)).md5;
    }
    if (_requstMD5 == requstMD5 &&
        requstTime.difference(_requstTime).inMilliseconds < 300) {
      return {"code": 999, "msg": "请勿重复提交"};
    }
    _requstMD5 = requstMD5;
    _requstTime = requstTime;
    antiDuplication = true;
    try {
      late Response response;
      if (method!.toLowerCase() == GET) {
        if (params != null && params.isNotEmpty) {
          response = await dio.get(url, queryParameters: params);
        } else {
          response = await dio.get(url);
        }
      } else if (method.toLowerCase() == POST) {
        if (params != null) {
          response = await dio.post(url, data: params);
        } else {
          response = await dio.post(url);
        }
      } else if (method.toLowerCase() == PUT) {
        if (params != null) {
          response = await dio.put(url, data: params);
        } else {
          response = await dio.put(url);
        }
      } else if (method.toLowerCase() == DELETE) {
        if (params != null) {
          response = await dio.delete(url, data: params);
        } else {
          response = await dio.delete(url);
        }
      }
      if (kDebugMode) {
        print('responseRequest, $url, $response');
      }
      // print("============请求===========");
      if (kDebugMode) {
        print("请求时间: ${DateTime.now()}");
      }
      // // print("请求地址: ${Utils.baseUrl}$url");
      // print("请求方式: $method");
      // print("请求参数: $params");
      // print("==========================");
      if (kDebugMode) {
        print("返回参数: ${response.toString()}");
      }
      // print("==========================");
      antiDuplication = false;
      if (response.data is Map) {
        if (response.data["code"] != 1) {
          showToast(response.data["msg"] ?? response.data.toString());
        }
        return response.data;
      } else {
        return response.data;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        showToast("请重新登录");
      } else {
        print(e.toString());
        // showToast(e.toString());
      }
      if (kDebugMode) {
        // "Token Is Empty";
        print(e.toString());
      }
      antiDuplication = false;

      return {"code": 102, "message": "登录失效"};
    }
  }
}
