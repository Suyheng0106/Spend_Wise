

import 'package:get/get.dart';
import 'package:spend_wise/models/transaction_model.dart';
import 'package:get_storage/get_storage.dart';

class ExpenseController extends GetxController{
  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;

  // Define our storage storage locker key and reference box
  final _storageKey = 'saved_transactions';
  final _box = GetStorage();

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    _loadTransactionsFromStorage();
  }

  // Read saved raw lists out of local memory cache disk space
  void _loadTransactionsFromStorage() {
    final List<dynamic>? storedData = _box.read(_storageKey);

    if (storedData != null) {
      // Maps saved JSON array dictionaries right back into rich strongly-typed Dart objects
      final loadedList = storedData
          .map((item) => TransactionModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      transactions.assignAll(loadedList);
    }
  }

  // Convert list items to raw JSON strings and save them onto the disk
  void _saveTransactionsToStorage() {
    final rawJsonList = transactions.map((tx) => tx.toJson()).toList();
    _box.write(_storageKey, rawJsonList);
  }

  // GETTER: Calculate Total Income
  double get totalIncome{
    double income = 0.0;
    for (var tx in transactions) {
      if(tx.isIncome){
        income += tx.amount;
      }
    }
    return income;
  }

  // GETTER: Calculate Total Expenses
  double get totalExpense {
    double expense = 0.0;
    for (var tx in transactions) {
      if (!tx.isIncome) {
        expense += tx.amount;
      }
    }
    return expense;
  }

  // GETTER: Calculate Net Balance (Income - Expense)
  double get totalBalance => totalIncome - totalExpense;

  // METHOD: Add a new transaction to our list
  void addTransaction(TransactionModel transaction){
    transactions.add(transaction);
    _saveTransactionsToStorage(); // auto save
  }

  // METHOD: Delete a transaction from our list using its ID
  void deleteTransaction(String id) {
    transactions.removeWhere((tx) => tx.id == id);
    _saveTransactionsToStorage();
  }
}