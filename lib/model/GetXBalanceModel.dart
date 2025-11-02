import 'package:get/get.dart';
import 'BalanceInfoResponse.dart';

class GetXBalanceController extends GetxController {
  var balanceInfo = BalanceInfo(
    balance: 0,
    gold: 0,
    goldCheckin: 0,
    goldLive: 0,
    incomeOrg: 0,
    incomeAgenter: 0,
    incomeDynamic: 0,
    incomeAdvertise: 0,
    incomeShare: 0,
    expenseDynamic: 0,
    expenseAdvertise: 0,
    expenseShop: 0,
    expenseLive: 0,
    alipay: '',
    totalIncome: 0,
    totalExpense: 0,
    totalGold: 0,
  ).obs;
}
