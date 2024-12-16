import 'dart:math';

import 'package:higherground/screens/HomePage.dart';
import 'package:higherground/screens/UpdateProfile.dart';
import 'package:higherground/utils/ArcPainter.dart';
import 'package:higherground/utils/SimpleTextField.dart';

import '../auth/ForgotPasswordScreen.dart';
import '../auth/RegisterScreen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/AppStateManager.dart';
import '../i18n/strings.g.dart';
import '../utils/Alerts.dart';
import '../utils/TextStyles.dart';
import 'dart:convert';
import 'dart:async';
import '../utils/my_colors.dart';
import '../utils/ApiUrl.dart';
import 'package:http/http.dart' as http;
import 'package:email_validator/email_validator.dart';
import '../models/Userdata.dart';
import 'dart:io';

class LoginScreen extends StatefulWidget {
  static const routeName = "/login";
  LoginScreen();

  @override
  LoginScreenRouteState createState() => new LoginScreenRouteState();
}

class LoginScreenRouteState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  verifyFormAndSubmit() {
    String _email = emailController.text.trim();
    String _password = passwordController.text;

    if (_email == "" || _password == "") {
      Alerts.show(context, t.error, "Empty fields detected");
    } else if (EmailValidator.validate(_email) == false) {
      Alerts.show(context, t.error, "Invalid Email");
    } else {
      loginUser(_email, _password, "", "");
    }
  }

  Future<void> loginUser(
      String? email, String password, String? name, String type) async {
    Alerts.showProgressDialog(context, t.processingpleasewait);
    try {
      var data = {
        "email": email,
        "password": password,
        "name": name,
        "type": type,
      };
      final response = await http.post(Uri.parse(ApiUrl.LOGIN_APP),
          body: jsonEncode({"data": data}));
      print(response.body);
      if (response.statusCode == 200) {
        // Navigator.pop(context);
        // If the server did return a 200 OK response,
        // then parse the JSON.
        Navigator.of(context).pop();

        Map<String, dynamic> res = json.decode(response.body);
        if (res["status"] == "error") {
          Alerts.show(context, t.error, res["message"]);
        } else {
          print(res["user"]);
          //Alerts.show(context, Strings.success, res["message"]);
          Userdata? userdata = Userdata.fromJson(res["user"]);

          if (userdata != null && userdata!.coverphoto == "") {
            Navigator.of(context).pushReplacementNamed(UpdateProfile.routeName,
                arguments: userdata);
          } else {
            await Provider.of<AppStateManager>(context, listen: false)
                .setUserData(userdata);
            Navigator.of(context).pop();
          }
        }
        //print(res);
      } else {
        Navigator.of(context).pop();
      }
    } catch (exception) {
      Navigator.of(context).pop();
      Alerts.show(context, t.error, exception.toString());
      // Navigator.pop(context);
      // I get no exception here
      print(exception);
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is removed from the
    // widget tree.
    emailController.dispose();
    passwordController.dispose();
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
                      Text(t.signintocontinue,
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
              Container(height: 5),
              Container(height: 5),
              Container(height: 50),
              Container(
                margin: EdgeInsets.only(left: 30, right: 30),
                child: Column(
                  children: [
                    /* Align(
                      alignment: Alignment.centerLeft,
                      child: Text(t.emailaddress,
                          style: TextStyles.caption(context).copyWith()),
                    ),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: Colors.blueGrey[400]!, width: 1),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: Colors.blueGrey[400]!, width: 2),
                        ),
                      ),
                    ),*/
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
                      obscureText: true,
                      hintText: t.password,
                      prefixIconData: Icons.password,
                      accentColor: MyColors.mainC0lor,
                      borderRadius: 20,
                    ),
                    /* Align(
                      alignment: Alignment.centerLeft,
                      child: Text(t.password,
                          style: TextStyles.caption(context).copyWith()),
                    ),
                    TextField(
                      controller: passwordController,
                      keyboardType: TextInputType.text,
                      obscureText: true,
                      decoration: InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: Colors.blueGrey[400]!, width: 1),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: Colors.blueGrey[400]!, width: 2),
                        ),
                      ),
                    ),*/
                    Container(height: 8),
                    Container(
                      width: double.infinity,
                      child: TextButton(
                        child: Text(
                          t.forgotpassword,
                          style: TextStyle(
                              color: MyColors.mainC0lor, fontSize: 15),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                        ),
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                              ForgotPasswordScreen.routeName);
                        },
                      ),
                    ),
                    Container(height: 20),
                    Container(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        child: Text(
                          t.signin,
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
                          t.signinforanaccount,
                          style: TextStyle(color: MyColors.mainC0lor),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                        ),
                        onPressed: () {
                          Navigator.of(context)
                              .pushReplacementNamed(RegisterScreen.routeName);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 35),
            ],
          ),
        ),
      ),
    );
  }
}
