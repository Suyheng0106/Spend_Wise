import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../controllers/expense_controller.dart';
import '../../models/transaction_model.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({Key? key}) : super(key: key);

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final ExpenseController controller = Get.find<ExpenseController>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _isIncome = false;
  String _selectedCategory = 'Food';

  final List<String> _categories = ['Food', 'Transport', 'Salary', 'Entertainment', 'Bills', 'Misc'];

  void _submitData() {
    final String title = _titleController.text.trim();
    final double? amount = double.tryParse(_amountController.text);

    if (title.isEmpty || amount == null || amount <= 0) {
      Get.snackbar(
        'Invalid Input',
        'Please enter a valid title and amount.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    final newTx = TransactionModel(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      category: _selectedCategory,
      date: DateTime.now(),
      isIncome: _isIncome,
    );

    controller.addTransaction(newTx);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title Input
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              // Amount Input
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount (\$)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Income vs Expense Segmented Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('Expense'),
                    selected: !_isIncome,
                    selectedColor: Colors.redAccent.withOpacity(0.2),
                    onSelected: (val) => setState(() => _isIncome = false),
                  ),
                  const SizedBox(width: 16),
                  ChoiceChip(
                    label: const Text('Income'),
                    selected: _isIncome,
                    selectedColor: Colors.green.withOpacity(0.2),
                    onSelected: (val) => setState(() => _isIncome = true),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Category Dropdown Selection
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                isExpanded: true, // Prevents unbounded width crash
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((String cat) {
                  return DropdownMenuItem<String>(
                    value: cat,
                    child: Text(cat),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedCategory = val);
                  }
                },
              ),
              const SizedBox(height: 30),

              // Save Action Button
              ElevatedButton(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Transaction', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}