import 'package:flutter/material.dart';
import 'package:higherground/screens/HomePage.dart';
import 'package:higherground/utils/ArcPainter.dart';
import 'package:higherground/utils/SimpleTextField.dart';
import 'LoginScreen.dart';
import '../utils/Alerts.dart';
import '../utils/TextStyles.dart';
import 'dart:convert';
import 'dart:async';
import '../utils/my_colors.dart';
import '../utils/ApiUrl.dart';
import 'package:http/http.dart' as http;
import 'package:email_validator/email_validator.dart';
import '../i18n/strings.g.dart';

class ForgotPasswordScreen extends StatefulWidget {
  static const routeName = "/forgotpassword";
  ForgotPasswordScreen();

  @override
  ForgotPasswordScreenRouteState createState() =>
      new ForgotPasswordScreenRouteState();
}

class ForgotPasswordScreenRouteState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  verifyFormAndSubmit() {
    String _email = emailController.text.trim();

    if (_email == "") {
      Alerts.show(context, t.error, "Empty Field Detected");
    } else if (EmailValidator.validate(_email) == false) {
      Alerts.show(context, t.error, "Invalid Email");
    } else {
      registerUser(_email);
    }
  }

  Future<void> registerUser(String email) async {
    Alerts.showProgressDialog(context, t.processingpleasewait);
    try {
      final response = await http.post(Uri.parse(ApiUrl.RESET_PASSWORD),
          body: jsonEncode({
            "data": {"email": email}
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
      }
    } catch (exception) {
      // Navigator.pop(context);
      // I get no exception here
      print(exception);
    }
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is removed from the
    // widget tree.
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar:
          PreferredSize(child: Container(), preferredSize: Size.fromHeight(0)),
      body: Container(
        //padding: EdgeInsets.symmetric(vertical: 10, horizontal: 40),
        width: double.infinity,
        height: double.infinity,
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
                                  (MediaQuery.of(context).size.height * 0.36) /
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
                    Text(t.resetpassword,
                        style: TextStyles.subhead(context).copyWith(
                          color: Colors.white,
                        )),
                  ],
                ),
              ],
            ),
            Container(height: 85),
            Container(
              margin: EdgeInsets.only(
                left: 30,
                right: 30,
              ),
              child: Column(
                children: [
                  SimpleTextField(
                    textEditingController: emailController,
                    textInputType: TextInputType.text,
                    hintText: t.emailaddress,
                    prefixIconData: Icons.email,
                    accentColor: MyColors.mainC0lor,
                    borderRadius: 20,
                  ),
                  Container(height: 25),
                  Container(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      child: Text(
                        t.resetpassword,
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
                        t.backtologin,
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
    );
  }
}
