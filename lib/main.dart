import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Expense Tracker",
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[100],
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.black,
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: ExpenseHomePage(
        toggleTheme: () {
          setState(() {
            _isDarkMode = !_isDarkMode;
          });
        },
        isDarkMode: _isDarkMode,
      ),
    );
  }
}

class Expense {
  final String category;
  final double amount;
  final String description;
  final DateTime date;

  Expense(this.category, this.amount, this.description, this.date);
}

class ExpenseHomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const ExpenseHomePage({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
  });

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  final List<Expense> _expenses = [];
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = "Food";
  DateTime _selectedDate = DateTime.now();

  void _addExpense() {
    final enteredAmount = double.tryParse(_amountController.text);
    if (enteredAmount == null || enteredAmount <= 0) return;

    setState(() {
      _expenses.insert(
        0,
        Expense(_selectedCategory, enteredAmount, _descController.text, _selectedDate),
      );
    });

    _amountController.clear();
    _descController.clear();
    _selectedDate = DateTime.now();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Expense added")),
    );
  }

  void _deleteExpense(int index) {
    final removed = _expenses[index];
    setState(() {
      _expenses.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Deleted ${removed.category} expense "),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: "UNDO",
          onPressed: () {
            setState(() {
              _expenses.insert(index, removed);
            });
          },
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  double get totalExpenses {
    return _expenses.fold(0, (sum, e) => sum + e.amount);
  }

  Map<String, double> get categoryTotals {
    final Map<String, double> data = {};
    for (var e in _expenses) {
      data[e.category] = (data[e.category] ?? 0) + e.amount;
    }
    return data;
  }

  String _groupDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    if (difference == 0) return "Today";
    if (difference == 1) return "Yesterday";
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Tracker"),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Total Expenses: Rs. ${totalExpenses.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          if (_expenses.isNotEmpty)
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: categoryTotals.entries.map((entry) {
                    return PieChartSectionData(
                      value: entry.value,
                      title: "${entry.key}\nRs.${entry.value.toStringAsFixed(0)}",
                      color: _getCategoryColor(entry.key),
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

          const SizedBox(height: 10),

          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: "Amount",
                    hintText: "Enter amount (don't cry)",
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: "Description",
                    hintText: "Enter description (McDonald's? Uber?)",
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: ["Food", "Transport", "Bills", "Other"]
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCategory = val!;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: "Category",
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                      ),
                    ),
                    TextButton(
                      onPressed: _pickDate,
                      child: const Text("Pick Date 📅"),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _addExpense,
                  icon: const Icon(Icons.add),
                  label: const Text("Add Expense"),
                ),
              ],
            ),
          ),

          const Divider(),

          Expanded(
            child: _expenses.isEmpty
                ? const Center(child: Text("No expenses yet (Wallet Happy 🎉)"))
                : ListView.builder(
                    itemCount: _expenses.length,
                    itemBuilder: (ctx, index) {
                      final e = _expenses[index];
                      return Dismissible(
                        key: ValueKey(e),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _deleteExpense(index),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getCategoryColor(e.category),
                              child: Text(e.category[0]),
                            ),
                            title: Text("Rs. ${e.amount.toStringAsFixed(2)}"),
                            subtitle: Text("${e.category} • ${e.description}\n${_groupDate(e.date)}"),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    if (widget.isDarkMode) {
      switch (category) {
        case "Food":
          return Colors.greenAccent;
        case "Transport":
          return Colors.lightBlueAccent;
        case "Bills":
          return Colors.deepOrangeAccent;
        default:
          return Colors.purpleAccent;
      }
    } else {
      switch (category) {
        case "Food":
          return Colors.green;
        case "Transport":
          return Colors.blue;
        case "Bills":
          return Colors.orange;
        default:
          return Colors.purple;
      }
    }
  }
}