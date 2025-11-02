// To parse this JSON data, do
//
//     final balanceInfoResponse = balanceInfoResponseFromMap(jsonString);

import 'dart:convert';

BalanceInfoResponse balanceInfoResponseFromMap(String str) =>
    BalanceInfoResponse.fromMap(json.decode(str));

String balanceInfoResponseToMap(BalanceInfoResponse data) =>
    json.encode(data.toMap());

class BalanceInfoResponse {
  final int code;
  final BalanceInfo data;
  final String msg;

  BalanceInfoResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory BalanceInfoResponse.fromMap(Map<String, dynamic> json) =>
      BalanceInfoResponse(
        code: json["code"],
        data: BalanceInfo.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class BalanceInfo {
  double balance;
  int gold;
  int goldCheckin;
  final int goldLive;
  final int incomeOrg;
  final int incomeAgenter;
  final int incomeDynamic;
  final int incomeAdvertise;
  final int incomeShare;
  final int expenseDynamic;
  final int expenseAdvertise;
  final int expenseShop;
  final int expenseLive;
  final String alipay;
  final int totalIncome;
  final int totalExpense;
  final int totalGold;

  BalanceInfo({
    required this.balance,
    required this.gold,
    required this.goldCheckin,
    required this.goldLive,
    required this.incomeOrg,
    required this.incomeAgenter,
    required this.incomeDynamic,
    required this.incomeAdvertise,
    required this.incomeShare,
    required this.expenseDynamic,
    required this.expenseAdvertise,
    required this.expenseShop,
    required this.expenseLive,
    required this.alipay,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalGold,
  });

  factory BalanceInfo.fromMap(Map<String, dynamic> json) => BalanceInfo(
        balance: json["balance"] / 100.0,
        gold: json["gold"] ?? 0,
        goldCheckin: json["goldCheckin"] ?? 0,
        goldLive: json["goldLive"] ?? 0,
        incomeOrg: json["incomeOrg"] ?? 0,
        incomeAgenter: json["incomeAgenter"] ?? 0,
        incomeDynamic: json["incomeDynamic"] ?? 0,
        incomeAdvertise: json["incomeAdvertise"] ?? 0,
        incomeShare: json["incomeShare"] ?? 0,
        expenseDynamic: json["expenseDynamic"] ?? 0,
        expenseAdvertise: json["expenseAdvertise"] ?? 0,
        expenseShop: json["expenseShop"] ?? 0,
        expenseLive: json["expenseLive"] ?? 0,
        alipay: json["alipay"] ?? "",
        totalIncome: json["totalIncome"] ?? 0,
        totalExpense: json["totalExpense"] ?? 0,
        totalGold: json["totalGold"] ?? 0,
      );

  Map<String, dynamic> toMap() => {
        "balance": balance,
        "gold": gold,
        "goldCheckin": goldCheckin,
        "goldLive": goldLive,
        "incomeOrg": incomeOrg,
        "incomeAgenter": incomeAgenter,
        "incomeDynamic": incomeDynamic,
        "incomeAdvertise": incomeAdvertise,
        "incomeShare": incomeShare,
        "expenseDynamic": expenseDynamic,
        "expenseAdvertise": expenseAdvertise,
        "expenseShop": expenseShop,
        "expenseLive": expenseLive,
        "alipay": alipay,
        "totalIncome": totalIncome,
        "totalExpense": totalExpense,
        "totalGold": totalGold,
      };
}
