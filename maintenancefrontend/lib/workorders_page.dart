import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WorkOrdersPage extends StatefulWidget {
  final String werks;
  const WorkOrdersPage({Key? key, required this.werks}) : super(key: key);

  @override
  State<WorkOrdersPage> createState() => _WorkOrdersPageState();
}

class _WorkOrdersPageState extends State<WorkOrdersPage> {
  List<Map<String, dynamic>> workorders = [];
  bool _loading = false;
  String? _error;

  Future<void> fetchWorkOrders() async {
    setState(() {
      _loading = true;
      _error = null;
      workorders = [];
    });
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/workorders'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'Werks': widget.werks}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          workorders = List<Map<String, dynamic>>.from(data);
        } else if (data is Map) {
          workorders = [Map<String, dynamic>.from(data)];
        }
      } else {
        _error = 'Failed to load work orders';
      }
    } catch (e) {
      _error = 'Error: $e';
    }
    setState(() {
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchWorkOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Orders', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF3B82F6),
              Color(0xFF60A5FA),
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              color: const Color(0xFF232946),
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Plant Code: ${widget.werks}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: _loading
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : _error != null
                              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.white)))
                              : workorders.isEmpty
                                  ? const Center(child: Text('No work orders found', style: TextStyle(color: Colors.white)))
                                  : Scrollbar(
                                      thumbVisibility: true,
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: SingleChildScrollView(
                                          child: DataTable(
                                            headingRowColor: MaterialStateProperty.all(const Color(0xFF1E3A8A)),
                                            headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                            dataRowColor: MaterialStateProperty.all(const Color(0xFF232946)),
                                            dataTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
                                            columns: const [
                                              DataColumn(label: Text('Order Number', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Sales Document Type', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Object number (forecast)', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Record Creation Date', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('General Name', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Routing Number of Operations in the Order', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Object status', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Individual Status of an Object', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Language Key', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Order category', style: TextStyle(color: Colors.white))),
                                            ],
                                            rows: workorders.map((w) => DataRow(
                                              color: MaterialStateProperty.all(const Color(0xFF232946)),
                                              cells: [
                                                DataCell(Text(w['Aufnr'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Auart'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Objnr'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Erdat'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Ktext'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Aufpl'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Stat'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Txt30'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Spras'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(w['Autyp'] ?? '', style: const TextStyle(color: Colors.white))),
                                              ],
                                            )).toList(),
                                          ),
                                        ),
                                      ),
                                    ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
