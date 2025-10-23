import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationPage extends StatefulWidget {
  final String werks;
  const NotificationPage({Key? key, required this.werks}) : super(key: key);

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<Map<String, dynamic>> notifications = [];
  bool _loading = false;
  String? _error;

  Future<void> fetchNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
      notifications = [];
    });
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/notifications'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'Werks': widget.werks}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          notifications = List<Map<String, dynamic>>.from(data);
        } else if (data is Map) {
          notifications = [Map<String, dynamic>.from(data)];
        }
      } else {
        _error = 'Failed to load notifications';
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
    fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(color: Colors.white)),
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
                              : notifications.isEmpty
                                  ? const Center(child: Text('No notifications found', style: TextStyle(color: Colors.white)))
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
                                              DataColumn(label: Text('Notification Number', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Issue', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Notification Type', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Maintenance Planning Plant', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Equipment Number', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Priority', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Maintenance Plant', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Start of Malfunction (Date)', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Time of Notification', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Date of Notification', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Inactive', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Equipment Data Exists', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Record Creation Date', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Priority Type', style: TextStyle(color: Colors.white))),
                                              DataColumn(label: Text('Priority Text', style: TextStyle(color: Colors.white))),
                                            ],
                                            rows: notifications.map((n) => DataRow(
                                              color: MaterialStateProperty.all(const Color(0xFF232946)),
                                              cells: [
                                                DataCell(Text(n['Qmnum'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Qmtxt'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Qmart'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Iwerk'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Equnr'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Priok'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Swerk'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Ausvn'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Mzeit'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Qmdat'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Inact']?.toString() ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['SequI']?.toString() ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Erdat'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Artpr'] ?? '', style: const TextStyle(color: Colors.white))),
                                                DataCell(Text(n['Priokx'] ?? '', style: const TextStyle(color: Colors.white))),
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
