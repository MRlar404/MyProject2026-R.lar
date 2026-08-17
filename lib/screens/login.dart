import 'package:flutter/material.dart';

class login extends StatefulWidget {
  const login({super.key});
  @override
  Login createState() => Login();
}

class Login extends State<login> {

  final _formKey = GlobalKey<FormState>();
  TextEditingController EmailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  void login() {
    
      String _Email = EmailController.text;
      String _password = passwordController.text;

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              TextFormField(
                controller: EmailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "";
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),

              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "";
                  }
                  return null;
                },
              ),

              SizedBox(height: 30),

              ElevatedButton(
                onPressed: login,
                child: Text("Login"), 
              ) 
            ],
          ),
        ),
      ),
    );
  }
}