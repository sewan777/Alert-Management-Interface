import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alert Manager',
      home: AlertPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}


class AlertPage extends StatefulWidget {
  @override
  _AlertPageState createState() => _AlertPageState();
}

class _AlertPageState extends State<AlertPage> {
  final _formKey = GlobalKey<FormState>();
  final tCtrl = TextEditingController();
  final mCtrl = TextEditingController();

  final eCtrl = TextEditingController();
  String sev = "low";

  final List<Map<String, String>> alerts = [];
  final Map<String, int> sevRank = {"high": 3, "medium": 2, "low": 1};

  bool sending = false;

  Future<void> sendAlert() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => sending = true);

    var url = Uri.parse("http://10.0.2.2:3000/api/alerts");
    var body = jsonEncode({
      "title": tCtrl.text,
      "message": mCtrl.text,
      "severity": sev,
      "email": eCtrl.text,
    });

    try {
      var res = await http.post(url, headers: {"Content-Type": "application/json"}, body: body);
      var data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        setState(() {
          alerts.add({
            "title": tCtrl.text,
            "message": mCtrl.text,
            "severity": sev,
          });

          alerts.sort((a, b) => sevRank[b["sev"]]!.compareTo(sevRank[a["sev"]] ?? 1));
        });

        tCtrl.clear();
        mCtrl.clear();
        eCtrl.clear();
        sev = "low";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.statusCode == 200 ? data["message"] : "Check inputs please "),
          backgroundColor: res.statusCode == 200 ? Colors.green : Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Cannot connect to server"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      print("Err: $e");
    }

    setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Alert manager")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: tCtrl,
                    decoration: InputDecoration(labelText: "Title"),
                    validator: (v) => v == null || v.isEmpty ? "Enter title" : null,
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    controller: mCtrl,
                    decoration: InputDecoration(labelText: "Message"),
                    validator: (v) => v == null || v.isEmpty ? "Enter message" : null,
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    controller: eCtrl,
                    decoration: InputDecoration(labelText: "Email"),
                  ),
                  SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: sev,
                    decoration: InputDecoration(labelText: "Severity"),
                    items: ["low", "medium", "high", "this is invalid severity"]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => sev = v!),
                  ),
                  SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: sending ? null : sendAlert,
                      child: sending
                          ? SizedBox(
                        height: 18,
                        width: 18,
                      )
                          : Text("Send AlERT"),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            alerts.isEmpty
                ? Center(child: Text("No alerts yet"))
                : ListView.builder(
              shrinkWrap: true,
              itemCount: alerts.length,
              itemBuilder: (ctx, i) {
                var a = alerts[i];
                return Card(
                  child: ListTile(
                    title: Text(a["title"]!),
                    subtitle: Text(a["message"]!),
                    trailing: Text(
                      a["severity"]!,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: a["severity"] == "high"
                            ? Colors.red
                            : a["severity"] == "medium"
                            ? Colors.orange
                            : Colors.green,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
