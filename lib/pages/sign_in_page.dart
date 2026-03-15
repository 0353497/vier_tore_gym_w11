import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:vier_tore_gym/pages/main_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isValidSignIn = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var outlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Color(0xff3ea01d), width: 5),
    );
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 12,
                children: [
                  Image.asset("assets/images/Icon.png", width: Get.width * .3),
                  Text(
                    "VierToreGym",
                    style: TextStyle(
                      color: Color(0xff3ea01d),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Form(
                key: formKey,
                child: SizedBox(
                  height: Get.height * .4,
                  child: Card(
                    elevation: 8,
                    color: Color(0xffe1f0e1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "Sign In",
                            style: TextStyle(
                              color: Color(0xff3ea01d),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextFormField(
                            onChanged: (value) {
                              isValidSingInCheck(value);
                            },
                            validator: (value) {
                              if (value == null) return "can not be empty";
                              if (value.isEmpty) return "can not be empty";
                              if (value == "barbara") return null;
                              if (value == "michael") return null;
                              return "not a valid username";
                            },
                            controller: usernameController,
                            decoration: InputDecoration(
                              fillColor: Colors.white,
                              enabledBorder: outlineInputBorder,
                              focusedErrorBorder: outlineInputBorder,
                              border: outlineInputBorder,
                              filled: true,
                              hintStyle: TextStyle(color: Colors.grey),
                              hintText: "Username",
                              prefixIcon: Icon(
                                Icons.person,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          TextFormField(
                            controller: passwordController,
                            onChanged: (value) => isValidSingInCheck(value),
                            validator: (value) {
                              if (value == null) {
                                return "value can not be empty";
                              }
                              if (value.isEmpty) {
                                return "value can not be empty";
                              }
                              if (value == "ga83s6") return null;
                              if (value == "9x7zih") return null;
                              return "not a valid passord";
                            },
                            decoration: InputDecoration(
                              enabledBorder: outlineInputBorder,
                              focusedErrorBorder: outlineInputBorder,
                              border: outlineInputBorder,
                              hintText: "Password",
                              hintStyle: TextStyle(color: Colors.grey),
                              fillColor: Colors.white,
                              filled: true,
                              prefixIcon: Icon(Icons.lock, color: Colors.black),
                            ),
                          ),
                          SizedBox(
                            width: double.maxFinite,
                            height: 60,
                            child: TextButton(
                              style: ButtonStyle(
                                backgroundColor: WidgetStatePropertyAll(
                                  isValidSignIn
                                      ? Color(0xff3ea01d)
                                      : Colors.grey,
                                ),
                                foregroundColor: WidgetStatePropertyAll(
                                  Color(0xffffffff),
                                ),
                              ),
                              onPressed: () {
                                if (formKey.currentState?.validate() ?? false) {
                                  Get.to(
                                    () => MainPage(
                                      username: usernameController.value.text,
                                    ),
                                  );
                                } else {
                                  setState(() {});
                                }
                              },
                              child: Text("Sign In"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 12,
                children: [
                  Text("Not registered yet?"),
                  TextButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.white),
                      foregroundColor: WidgetStatePropertyAll(
                        Color(0xff3ea01d),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(16),
                          side: BorderSide(
                            color: Color(0xff3ea01d),
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                      ),
                    ),
                    onPressed: () {},
                    child: Text("Sign Up"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void isValidSingInCheck(String value) {
    if (value.isNotEmpty) {
      setState(() {
        isValidSignIn = true;
      });
    } else {
      setState(() {
        isValidSignIn = false;
      });
    }
  }
}
