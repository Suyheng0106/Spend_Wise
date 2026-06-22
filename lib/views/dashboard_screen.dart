import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/expense_controller.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({Key? key}) : super(key: key);

  // Initialize and inject our controller so it's available everywhere
  final ExpenseController controller = Get.put(ExpenseController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SpendWise Dashboard'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ─── HERO CARD: WALLET BALANCE SUMMARY ───
          // Obx watches the controller and redraws this Card whenever data changes
          Obx(
            () => Card(
              margin: const EdgeInsets.all(16.0),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text(
                      'Total Balance',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${controller.totalBalance.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: controller.totalBalance >= 0
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Income indicator
                        Column(
                          children: [
                            const Text(
                              'Income',
                              style: TextStyle(color: Colors.grey),
                            ),
                            Text(
                              '\$${controller.totalIncome.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        // Expense indicator
                        Column(
                          children: [
                            const Text(
                              'Expenses',
                              style: TextStyle(color: Colors.grey),
                            ),
                            Text(
                              '\$${controller.totalExpense.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Recent Transactions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // ─── DYNAMIC LEDGER LIST ───
          Expanded(
            child: Obx(() {
              // Check if our observable list from the controller has any records
              if (controller.transactions.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 80,
                          color: Colors.blue.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Transactions Yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the "+" button below to log your first income or expense!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Build a reactive list item for every transaction
              return ListView.builder(
                shrinkWrap: true,
                // physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.transactions.length,
                itemBuilder: (context, index) {
                  // Reverse the index so the newest transaction always shows at the top of the feed
                  final tx = controller
                      .transactions[controller.transactions.length - 1 - index];

                  void showConfirmDeleteDialog({required Function onConfirm}) {
                    Get.defaultDialog(
                      title: 'Delete Transaction?',
                      middleText:
                          'Are you sure you want to delete "${tx.title}"? This action cannot be undone.',
                      textCancel: 'Cancel',
                      textConfirm: 'Delete',
                      confirmTextColor: Colors.white,
                      buttonColor: Colors.red,
                      onConfirm: () {
                        onConfirm();
                        Get.back(); // Closes the dialog box

                        Get.rawSnackbar(
                          message: '"${tx.title}" deleted',
                          duration: const Duration(seconds: 2),
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.black87,
                        );
                      },
                    );
                  }

                  return Dismissible(
                    key: Key(tx.id),
                    // Gives Flutter a unique key to track which item is sliding away
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20.0),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),

                    // confirmDismiss intercepts the swipe and waits for a true/false answer
                    confirmDismiss: (direction) async {
                      bool shouldDelete = false;

                      await Get.defaultDialog(
                        contentPadding: EdgeInsets.all(20),
                        title: 'Delete Transaction?',
                        middleText:
                            'Are you sure you want to delete "${tx.title}"?',
                        textCancel: 'Cancel',
                        textConfirm: 'Delete',
                        confirmTextColor: Colors.white,
                        buttonColor: Colors.red,
                        onConfirm: () {
                          shouldDelete = true;
                          Get.back(); // Closes dialog
                        },
                      );

                      if (shouldDelete) {
                        controller.deleteTransaction(tx.id);
                      }
                      return shouldDelete; // If false, the card slides right back into place!
                    },

                    onDismissed: (direction) {
                      controller.deleteTransaction(tx.id);
                      Get.rawSnackbar(
                        message: '"${tx.title}" deleted successfully',
                        duration: const Duration(seconds: 2),
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.black87,
                      );
                    },

                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tx.isIncome
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        child: Icon(
                          tx.isIncome
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: tx.isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        tx.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${tx.category} • ${tx.date.day}/${tx.date.month}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${tx.isIncome ? "+" : "-"}\$${tx.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: tx.isIncome ? Colors.green : Colors.red,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.grey),
                            onPressed: () {
                              showConfirmDeleteDialog(
                                onConfirm: () =>
                                    controller.deleteTransaction(tx.id),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => AddTransactionScreen());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
