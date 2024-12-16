import 'package:flutter/material.dart';
import 'package:higherground/screens/HomePage.dart';
import 'package:higherground/utils/ArcPainter.dart';
import 'package:higherground/utils/SimpleTextField.dart';
import '../utils/Alerts.dart';
import 'dart:convert';
import 'dart:async';
import '../utils/my_colors.dart';
import '../utils/ApiUrl.dart';
import 'package:http/http.dart' as http;
import '../i18n/strings.g.dart';
import 'LoginScreen.dart';
import '../utils/TextStyles.dart';
import 'package:email_validator/email_validator.dart';

class RegisterScreen extends StatefulWidget {
  static const routeName = "/register";
  RegisterScreen();

  @override
  RegisterScreenRouteState createState() => new RegisterScreenRouteState();
}

class RegisterScreenRouteState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final lastnameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final repeatPasswordController = TextEditingController();

  verifyFormAndSubmit() {
    String _firstname = nameController.text.trim();
    String _lastname = lastnameController.text.trim();
    String _email = emailController.text.trim();
    String _password = passwordController.text;
    String _repeatPassword = repeatPasswordController.text;

    if (_firstname == "" || _email == "" || _password == "") {
      Alerts.show(context, t.error, "Empty fields detected");
    } else if (EmailValidator.validate(_email) == false) {
      Alerts.show(context, t.error, "Invalid Email");
    } else if (_password != _repeatPassword) {
      Alerts.show(context, t.error, t.passwordsdontmatch);
    } else {
      registerUser(_email, _firstname, _lastname, _password);
    }
  }

  Future<void> registerUser(
      String email, String firstname, String lastname, String password) async {
    Alerts.showProgressDialog(context, t.processingpleasewait);
    try {
      final response = await http.post(Uri.parse(ApiUrl.CREATE_ACCOUNT),
          body: jsonEncode({
            "data": {
              "email": email,
              "firstname": firstname,
              "lastname": lastname,
              "password": password,
            }
          }));
      if (response.statusCode == 200) {
        // Navigator.pop(context);
        // If the server did return a 200 OK response,
        // then parse the JSON.
        Navigator.of(context).pop();
        print(response.body);
        Map<String, dynamic> res = json.decode(response.body);
        if (res["status"] == "error") {
          Alerts.show(context, t.error, res["message"]);
        } else {
          Alerts.show(context, t.success, res["message"]);
        }
        print(res);
      } else {
        Navigator.of(context).pop();
        print(response.body);
      }
    } catch (exception) {
      // Navigator.pop(context);
      // I get no exception here
      Navigator.pop(context);
      print(exception);
    }
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is removed from the
    // widget tree.
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    repeatPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      resizeToAvoidBottomInset: true,
      //backgroundColor: Colors.white,
      appBar:
          PreferredSize(child: Container(), preferredSize: Size.fromHeight(0)),
      body: SingleChildScrollView(
        child: Container(
          //padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          width: double.infinity,
          //height: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              Stack(
                children: [
                  ClipPath(
                    child: Stack(
                      children: <Widget>[
                        Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: MyColors.mainC0lor,
                          ),
                        ),
                        Positioned(
                            top: -80,
                            left: -80,
                            child: Container(
                              height: MediaQuery.of(context).size.height * 0.36,
                              width: MediaQuery.of(context).size.height * 0.36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    (MediaQuery.of(context).size.height *
                                            0.36) /
                                        2),
                                color: MyColors.mainC0lor,
                              ),
                            )),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            height: 120,
                            width: MediaQuery.of(context).size.width,
                            child: CustomPaint(
                              painter: ArcPainter(),
                            ),
                          ),
                        )
                      ],
                    ),
                    clipper: RoundedClipper(30),
                  ),
                  Column(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(15.0, 10, 0, 0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 10,
                      ),
                      Text(t.appname,
                          style: TextStyles.title(context).copyWith(
                              color: MyColors.white,
                              fontWeight: FontWeight.bold)),
                      Container(height: 5),
                      Text(t.createaccount,
                          style: TextStyles.subhead(context).copyWith(
                            color: Colors.white,
                          )),
                    ],
                  ),
                ],
              ),
              Container(
                height: 15,
              ),
              Container(
                margin: EdgeInsets.only(left: 30, right: 30, top: 40),
                child: Column(
                  children: [
                    SimpleTextField(
                      textEditingController: nameController,
                      textInputType: TextInputType.text,
                      hintText: t.firstname,
                      prefixIconData: Icons.person,
                      accentColor: MyColors.mainC0lor,
                      borderRadius: 20,
                    ),
                    Container(height: 25),
                    SimpleTextField(
                      textEditingController: lastnameController,
                      textInputType: TextInputType.text,
                      hintText: t.lastname,
                      prefixIconData: Icons.person,
                      accentColor: MyColors.mainC0lor,
                      borderRadius: 20,
                    ),
                    Container(height: 25),
                    SimpleTextField(
                      textEditingController: emailController,
                      textInputType: TextInputType.text,
                      hintText: t.emailaddress,
                      prefixIconData: Icons.email,
                      accentColor: MyColors.mainC0lor,
                      borderRadius: 20,
                    ),
                    Container(height: 25),
                    SimpleTextField(
                      textEditingController: passwordController,
                      textInputType: TextInputType.text,
                      hintText: t.password,
                      prefixIconData: Icons.password_sharp,
                      accentColor: MyColors.mainC0lor,
                      obscureText: true,
                      borderRadius: 20,
                    ),
                    Container(height: 25),
                    SimpleTextField(
                      textEditingController: repeatPasswordController,
                      textInputType: TextInputType.text,
                      hintText: "Repeat Password",
                      prefixIconData: Icons.password_sharp,
                      accentColor: MyColors.mainC0lor,
                      obscureText: true,
                      borderRadius: 20,
                    ),
                    Container(height: 25),
                    Container(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        child: Text(
                          t.createaccount,
                          style: TextStyle(color: Colors.white),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: MyColors.mainC0lor,
                          shape: RoundedRectangleBorder(
                              borderRadius: new BorderRadius.circular(20)),
                        ),
                        onPressed: () {
                          verifyFormAndSubmit();
                        },
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      child: TextButton(
                        child: Text(
                          t.alreadyhaveanaccount,
                          style: TextStyle(color: MyColors.mainC0lor),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                        ),
                        onPressed: () {
                          Navigator.of(context)
                              .pushReplacementNamed(LoginScreen.routeName);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
