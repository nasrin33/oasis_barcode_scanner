// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:oasis_barcode/Utils/utils.dart';
import 'package:oasis_barcode/Views/dashboard_page.dart';
import 'package:oasis_barcode/Widgets/reusable/round_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController warehouseController = TextEditingController();

  bool loading = false;
  final _formKey = GlobalKey<FormState>();

  final _fileNameRegExp = RegExp(r'^[A-Za-z0-9.-]+$');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      "Login",
                      style: TextStyle(fontSize: 35),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      keyboardType: TextInputType.text,
                      controller: userNameController,
                      inputFormatters: <TextInputFormatter>[
                        // Allow only A-Z, a-z, 0-9, dot and hyphen. Blocks spaces, underscores and other specials.
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[A-Za-z0-9.-]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: "Username",
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter Username';
                        }
                        // optionally trim, but we block spaces via input formatter already
                        final v = value.trim();
                        if (!_fileNameRegExp.hasMatch(v)) {
                          return 'Only letters, digits, dot (.) and hyphen (-) allowed. No spaces or underscores.';
                        }
                        // Optionally: enforce length limits
                        if (v.length > 255) {
                          return 'Too long — maximum 255 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      keyboardType: TextInputType.text,
                      controller: passwordController,
                      decoration: const InputDecoration(
                          labelText: "Password",
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.password)),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Enter Password';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      keyboardType: TextInputType.text,
                      controller: warehouseController,
                      inputFormatters: [
                        // Prevent spaces, underscores, and special characters
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[A-Za-z0-9.-]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: "Warehouse",
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.warehouse),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter Warehouse';
                        }

                        if (!_fileNameRegExp.hasMatch(value)) {
                          return 'Only letters, digits, dot (.) and hyphen (-) allowed. No spaces or underscores.';
                        }

                        if (value.length > 255) {
                          return 'Too long — max 255 characters.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                  ],
                )),
            const SizedBox(
              height: 30,
            ),
            RoundButton(
              title: 'Login',
              loading: loading,
              onTap: () {
                if (_formKey.currentState!.validate()) {
                  logIn(context);

                  // print("logged");
                  // MaterialPageRoute(builder: (context) => const HomePage());
                }
              },
            ),
          ],
        ),
      ),
    );
  }


void logIn(BuildContext context) async {
    setState(() {
      loading = true;
    });

    
    final body = jsonEncode({
      "grant_type": "password",
      "client_id": 13,
      "client_secret": "JSU17vXGJduOCmbOErHhyYIgKpFTx5ybsNHXUuQx",
      "username": userNameController.text.toString(),
      "password": passwordController.text.toString()
    });

    try {
      
      Response response =
          await post(Uri.parse("https://retail.ziiziiisland.com/oauth/token"),
              headers: {
                'Content-Type': 'application/json',
                'Accept': '*/*',
              },
              body: body);


      if (response.statusCode == 200) {
        var data = jsonDecode(response.body.toString());

        final hashedPassword = hashPassword(passwordController.text);
        
        final prefs = await SharedPreferences.getInstance();
        prefs.setString("token", data['access_token']);
        prefs.setString("username", userNameController.text.toString());
        prefs.setString("password", hashedPassword);
        prefs.setString("warehouse", warehouseController.text.toString());
        prefs.setBool("isLoggedIn", true);
        prefs.setInt("loginTime", DateTime.now().millisecondsSinceEpoch);


        // Utils().toastMessage("success");

        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const DashboardPage()));
      
      }

      setState(() {
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      Utils().toastMessage(e.toString());
      if (kDebugMode) {
        print(e.toString());
      }
    }
  }


//   void logIn(BuildContext context) async {
//     setState(() {
//       loading = true;
//     });

//     final hashedPassword = hashPassword(passwordController.text);
//     final prefs = await SharedPreferences.getInstance();
//     prefs.setString("username", userNameController.text.toString());
//     prefs.setString("password", hashedPassword);
//     prefs.setString("warehouse", warehouseController.text.toString());
//     prefs.setBool("isLoggedIn", true);

//     // Utils().toastMessage("success");

//     Navigator.push(
//         context, MaterialPageRoute(builder: (context) => const DashboardPage()));

//     setState(() {
//       loading = false;
//     });
//   }
// }


String hashPassword(String password) {
  final bytes = utf8.encode(password);
  final hashed = sha256.convert(bytes);
  return hashed.toString();
}

}