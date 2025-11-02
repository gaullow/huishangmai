import 'dart:convert';
import 'dart:io';
// ignore: depend_on_referenced_packages
import 'package:convert/convert.dart';
// ignore: depend_on_referenced_packages
import 'package:crypto/crypto.dart';
import 'package:md5_file_checksum/md5_file_checksum.dart';

// md5 加密
String generateMD5(String data) {
  var content = const Utf8Encoder().convert(data);
  var digest = md5.convert(content);
  return digest.toString();
}

///文件MD5
Future<String> fileMD5(File file) async {
  var res = await Md5FileChecksum.getFileChecksum(filePath: file.path);
  return hex.encode(base64Decode(res)); // 283M文件用时1825毫秒
}
