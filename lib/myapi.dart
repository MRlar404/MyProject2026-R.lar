import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MyapiState extends StatefulWidget {
  const MyapiState({super.key});

  @override
  State<MyapiState> createState() => _MyapiStateState();
}

class _MyapiStateState extends State<MyapiState> {
  Map<String, dynamic> data = {};

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  /// FETCH API
  Future<void> fetchData() async {
    try {
      final url = Uri.parse(
        'http://localhost:3000/user',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          data = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              'Server Error : ${response.statusCode}';

          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  /// BUILD USER LIST
  Widget buildUserList(
    String title,
    List items,
  ) {
    return Card(
      margin: const EdgeInsets.all(10),

      child: ExpansionTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        children: items.map((item) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue,

              child: Text(
                item['name'] != null
                    ? item['name'][0]
                        .toUpperCase()
                    : '?',
              ),
            ),

            title: Text(
              item['name'] ?? 'No Name',
            ),

            subtitle: Text(
              item['email'] ?? 'No Email',
            ),

            trailing: Text(
              item['user_id']
                  .toString(),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My API"),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : errorMessage.isNotEmpty
              ? Center(
                  child:
                      Text(errorMessage),
                )

              : SingleChildScrollView(
                  child: Column(
                    children: [
                      /// USER
                      if (data['user'] !=
                          null)
                        buildUserList(
                          'Users',
                          data['user'],
                        ),
                    ],
                  ),
                ),
    );
  }
}