import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class CropJourneyDashboard extends StatefulWidget {
  final String cropName;

  const CropJourneyDashboard({required this.cropName});

  @override
  State<CropJourneyDashboard> createState() => _CropJourneyDashboardState();
}

class _CropJourneyDashboardState extends State<CropJourneyDashboard> {
  late Map<String, List<Map<String, dynamic>>> cropData;
  int currentDayIndex = 0;
  DateTime today = DateTime.now();

  @override
  void initState() {
    super.initState();
    cropData = {
      'Apple': [
        {
          'date': today.add(Duration(days: 0)),
          'task': 'Prepare the soil with compost and fertilizers.',
          'expense': 50,
          'progress': 10,
          'suggestion': 'Use organic compost to improve soil quality.',
        },
        {
          'date': today.add(Duration(days: 22)),
          'task': 'Plant apple saplings in sunny locations.',
          'expense': 80,
          'progress': 25,
          'suggestion': 'Ensure spacing of 6-8 feet between saplings.',
        },
        {
          'date': today.add(Duration(days: 44)),
          'task': 'Water saplings adequately and monitor growth.',
          'expense': 30,
          'progress': 40,
          'suggestion':
              'Install a drip irrigation system for consistent watering.',
        },
        {
          'date': today.add(Duration(days: 66)),
          'task': 'Prune apple trees to shape and remove dead branches.',
          'expense': 40,
          'progress': 60,
          'suggestion': 'Prune during dormancy to encourage growth.',
        },
        {
          'date': today.add(Duration(days: 88)),
          'task': 'Apply pesticides and monitor for pests or diseases.',
          'expense': 60,
          'progress': 80,
          'suggestion': 'Use eco-friendly pesticides to avoid contamination.',
        },
        {
          'date': today.add(Duration(days: 110)),
          'task': 'Harvest apples when they reach full color and size.',
          'expense': 100,
          'progress': 100,
          'suggestion': 'Use gentle handling techniques to avoid bruising.',
        },
      ],
      'Rose': [
        {
          'date': today.add(Duration(days: 0)),
          'task': 'Prepare soil beds with compost and fertilizers.',
          'expense': 40,
          'progress': 10,
          'suggestion': 'Use well-drained soil with organic matter.',
        },
        {
          'date': today.add(Duration(days: 8)),
          'task': 'Plant rose saplings with appropriate spacing.',
          'expense': 60,
          'progress': 30,
          'suggestion': 'Ensure at least 18-24 inches spacing between plants.',
        },
        {
          'date': today.add(Duration(days: 16)),
          'task': 'Water the plants regularly and monitor soil moisture.',
          'expense': 20,
          'progress': 50,
          'suggestion': 'Avoid overwatering to prevent root rot.',
        },
        {
          'date': today.add(Duration(days: 24)),
          'task': 'Prune rose plants to remove dead or weak branches.',
          'expense': 30,
          'progress': 70,
          'suggestion': 'Use clean pruning tools to avoid infections.',
        },
        {
          'date': today.add(Duration(days: 32)),
          'task': 'Apply organic pesticides to control pests and diseases.',
          'expense': 50,
          'progress': 90,
          'suggestion': 'Monitor for aphids and fungal infections.',
        },
        {
          'date': today.add(Duration(days: 40)),
          'task': 'Harvest fully bloomed roses for the market.',
          'expense': 80,
          'progress': 100,
          'suggestion':
              'Cut flowers in the early morning for maximum freshness.',
        },
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final cropTasks = cropData[widget.cropName];
    if (cropTasks == null || cropTasks.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            '${widget.cropName} Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Color(0xFF1E90FF), // Use Dodger Blue
        ),
        body: Center(
          child: Text('No data available for ${widget.cropName}.'),
        ),
      );
    }

    final todayTask = cropTasks[currentDayIndex];
    final totalExpense = cropTasks.fold<int>(
      0,
      (sum, task) => sum + ((task['expense'] ?? 0) as num).toInt(),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.cropName} Dashboard'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task for ${DateFormat('dd MMM yyyy').format(todayTask['date'])}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              todayTask['task'],
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              'Estimated Expense: ₹${todayTask['expense']}',
              style: TextStyle(fontSize: 16, color: Colors.blue),
            ),
            SizedBox(height: 8),
            Text(
              'Suggestion: ${todayTask['suggestion']}',
              style: TextStyle(fontSize: 16, color: Colors.green),
            ),
            SizedBox(height: 16),
            Text(
              'Progress: ${todayTask['progress']}%',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            LinearProgressIndicator(value: todayTask['progress'] / 100),
            SizedBox(height: 16),
            Text(
              'Expense Breakdown',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: cropTasks.length +
                    1, // Add one more item for the total expense
                itemBuilder: (context, index) {
                  if (index < cropTasks.length) {
                    final task = cropTasks[index];
                    return ListTile(
                      title: Text(task['task']),
                      subtitle: Text('₹${task['expense']}'),
                    );
                  } else {
                    // Last item for the total expense
                    return ListTile(
                      title: Text(
                        'Total Estimated Expense',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '₹$totalExpense',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                },
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: currentDayIndex > 0
                      ? () => setState(() => currentDayIndex--)
                      : null,
                  child: Text('Previous'),
                ),
                ElevatedButton(
                  onPressed: currentDayIndex < cropTasks.length - 1
                      ? () => setState(() => currentDayIndex++)
                      : null,
                  child: Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}