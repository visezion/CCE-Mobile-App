import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/Userdata.dart';
import 'package:higherground/providers/AppStateManager.dart';
import 'package:higherground/providers/DashboardModel.dart';
import 'package:higherground/screens/HomePage.dart';
import 'package:higherground/screens/UpdateProfile.dart';
import 'package:higherground/utils/Alerts.dart';
import 'package:higherground/utils/ApiUrl.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/img.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:provider/provider.dart';

class AuthPage extends StatefulWidget {
  AuthPage(this.showExitIcon, {Key? key}) : super(key: key);
  static const routeName = "/AuthPage";
  final bool showExitIcon;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AppStateManager appManager;
  Userdata? userdata;
  String email = "";

  final inputBorder = BorderRadius.vertical(
    bottom: Radius.circular(0.0),
    top: Radius.circular(0.0),
  );

  Future<void> resendVerificationLink() async {
    Alerts.showProgressDialog(context, t.processingpleasewait);
    try {
      var data = {
        "email": email,
      };
      final response = await Utility.getDio()
          .post(ApiUrl.RESEND_VERIFY_LINK, data: jsonEncode({"data": data}));
      Navigator.of(context).pop();
      if (response.statusCode == 200) {
        print(response.data);
        Alerts.show(context, "", t.successresendverifymessage);
      } else {
        Alerts.show(context, "", t.cannotprocess);
      }
    } catch (exception) {
      Navigator.of(context).pop();
      Alerts.show(context, "", exception.toString());
    }
  }

  Future<void> registerSuccessMessage(String message) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext _context) {
        return AlertDialog(
          title: Text(""),
          content: SingleChildScrollView(
            child: Text(message),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(t.ok),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                t.resendverifycode,
                style: TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                resendVerificationLink();
              },
            ),
          ],
        );
      },
    );
  }

  Future<String?> _authUser(LoginData _data) async {
    email = _data.name;
    try {
      var data = {
        "email": _data.name,
        "password": _data.password,
      };
      final response = await Utility.getDio()
          .post(ApiUrl.LOGIN_APP, data: jsonEncode({"data": data}));
      print(response);
      if (response.statusCode == 200) {
        print(response.data);
        Map<String, dynamic> res = json.decode(response.data);
        if (res["status"] == "error") {
          if (res["statuscode"] == 1) {
            registerSuccessMessage(t.resendverifylink);
          }
          return res["message"];
        } else {
          print(res["user"]);
          //Alerts.show(context, Strings.success, res["message"]);
          userdata = Userdata.fromJson(res["user"]);
          return null;
        }
      } else {
        return "A network error occured.";
      }
    } catch (exception) {
      return exception.toString();
    }
  }

  Future<String?> _signupUser(SignupData _data) async {
    email = _data.name!;
    try {
      var data = {
        "email": _data.name,
        "password": _data.password,
      };
      final response = await Utility.getDio()
          .post(ApiUrl.CREATE_ACCOUNT, data: jsonEncode({"data": data}));
      if (response.statusCode == 200) {
        print(response.data);
        Map<String, dynamic> res = json.decode(response.data);
        if (res["status"] == "error") {
          return res["message"];
        } else {
          /*print(res["user"]);
            //Alerts.show(context, Strings.success, res["message"]);
            Provider.of<AppStateManager>(context, listen: false)
                .setUserData(Userdata.fromJson(res["user"]));
            return null;*/
          registerSuccessMessage(t.successregistermessage);
          return null;
        }
      } else {
        return t.cannotprocess;
      }
    } catch (exception) {
      return exception.toString();
    }
  }

  Future<String?> _recoverPassword(String name) async {
    try {
      var data = {
        "email": name,
      };
      final response = await Utility.getDio()
          .post(ApiUrl.RESET_PASSWORD, data: jsonEncode({"data": data}));
      if (response.statusCode == 200) {
        print(response.data);
        Map<String, dynamic> res = json.decode(response.data);
        if (res["status"] == "error") {
          return res["message"];
        } else {
          return null;
        }
      } else {
        return t.cannotprocess;
      }
    } catch (exception) {
      return exception.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    appManager = Provider.of<AppStateManager>(context);

    return Scaffold(
      backgroundColor: MyColors.mainC0lor,
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            height: double.infinity,
            child: FlutterLogin(
              title: "",
              //logo: AssetImage(Img.get("login_logo.png")),
              onLogin: _authUser,
              onSignup: _signupUser,
              loginAfterSignUp: false,
              disableCustomPageTransformer: true,
              onSubmitAnimationCompleted: () async {
                if (userdata != null && userdata!.firstname == "") {
                  Navigator.of(context).pushReplacementNamed(
                      UpdateProfile.routeName,
                      arguments: userdata);
                } else {
                  await appManager.setUserData(userdata!);
                  if ((Provider.of<DashboardModel>(context, listen: false)
                      .data['app_login'] as bool)) {
                    Navigator.of(context)
                        .pushReplacementNamed(HomePage.routeName);
                  } else {
                    Navigator.of(context).pop();
                  }
                }
              },
              onRecoverPassword: _recoverPassword,
              /* additionalSignupFields: [
                UserFormField(
                  keyName: "firstname",
                  displayName: "FirstName",
                  icon: Icon(Icons.person),
                ),
                UserFormField(
                  keyName: "lastname",
                  displayName: "LastName",
                  icon: Icon(Icons.person),
                )
              ],*/
              messages: LoginMessages(
                userHint: t.emailaddress,
                recoveryCodeValidationError: "",
                passwordHint: t.password,
                confirmPasswordHint: t.confirmpassword,
                loginButton: t.login,
                signupButton: t.createaccount,
                forgotPasswordButton: t.forgotpassword,
                recoverPasswordButton: t.resetpassword,
                goBackButton: t.goback,
                confirmPasswordError: t.passwordsdontmatch,
                recoverPasswordDescription: t.resetpasswordhint,
                recoverPasswordSuccess: t.resetpasswordsuccess,
                signUpSuccess: t.successregistermessage,
              ),
              theme: LoginTheme(
                logoWidth: 20,
                pageColorLight: MyColors.mainC0lor,
                pageColorDark: MyColors.mainC0lor,
                //cardInitialHeight: 600,
                primaryColor: MyColors.mainC0lor,
                accentColor: Colors.grey[100],
                errorColor: Colors.deepOrange,
                titleStyle: TextStyle(
                  color: MyColors.mainC0lor,
                  fontSize: 17,
                  letterSpacing: 4,
                  fontWeight: FontWeight.bold,
                ),
                footerTextStyle: TextStyle(
                  color: Colors.black,
                  fontSize: 25,
                  letterSpacing: 4,
                  fontWeight: FontWeight.bold,
                ),
                bodyStyle: TextStyle(
                  fontStyle: FontStyle.italic,
                  decoration: TextDecoration.underline,
                ),
                textFieldStyle: TextStyle(
                  color: Colors.black,
                ),
                switchAuthTextColor: Colors.grey[700],
                buttonStyle: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                cardTheme: CardTheme(
                  color: Colors.white,
                  elevation: 0,
                  margin: EdgeInsets.only(top: 15),
                  shape: ContinuousRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0)),
                ),
                inputTheme: InputDecorationTheme(
                  //filled: true,
                  //fillColor: Colors.white,
                  focusColor: MyColors.mainC0lor,
                  contentPadding: EdgeInsets.zero,
                  errorStyle: TextStyle(
                    backgroundColor: Colors.white,
                    color: Colors.red,
                  ),
                  labelStyle: TextStyle(fontSize: 12, color: Colors.black),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: MyColors.mainC0lor, width: 2),
                    borderRadius: inputBorder,
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: MyColors.mainC0lor, width: 2),
                    borderRadius: inputBorder,
                  ),
                  errorBorder: UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: Colors.red.shade700, width: 2),
                    borderRadius: inputBorder,
                  ),
                  focusedErrorBorder: UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: Colors.red.shade400, width: 2),
                    borderRadius: inputBorder,
                  ),
                  disabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey, width: 1),
                    borderRadius: inputBorder,
                  ),
                ),
                buttonTheme: LoginButtonTheme(
                  splashColor: MyColors.mainC0lor,
                  backgroundColor: MyColors.mainC0lor,
                  highlightColor: MyColors.mainC0lor,
                  elevation: 0.3,
                  highlightElevation: 0.0,
                  shape: BeveledRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  // shape: CircleBorder(side: BorderSide(color: Colors.green)),
                  // shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(55.0)),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(left: 0, top: 120),
              child: Image.asset(
                Img.get("logo.png"),
                width: 80,
                height: 80,
              ), //Image.asset(Img.get(onboarder.image),
            ),
          ),
          Container(
            height: 100,
            child: Stack(
              children: [
                ClipPath(
                  child: Stack(
                    children: <Widget>[
                      Container(
                        height: 125,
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
                          height: 125,
                          width: MediaQuery.of(context).size.width,
                          child: CustomPaint(
                            painter: _ArcPainter(),
                          ),
                        ),
                      )
                    ],
                  ),
                  clipper: RoundedClipper(30),
                ),
                Visibility(
                  visible: widget.showExitIcon,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      margin: EdgeInsets.only(left: 20, top: 50, bottom: 20),
                      child: Icon(
                        Icons.cancel,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter();

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) {
    return true;
  }

  double AVATAR_RADIUS = 160 * 0.35;

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = new Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true
      ..color = MyColors.mainC0lor;

    Offset circleCenter = Offset(size.width / 2, size.height - AVATAR_RADIUS);

    Offset topLeft = Offset(0, 0);
    Offset bottomLeft = Offset(0, size.height * 0.25);
    Offset topRight = Offset(size.width, 0);
    Offset bottomRight = Offset(size.width, size.height * 0.25);

    Offset leftCurveControlPoint =
        Offset(circleCenter.dx * 0.35, size.height - AVATAR_RADIUS * 1.5);
    Offset rightCurveControlPoint =
        Offset(circleCenter.dx * 1.6, size.height - AVATAR_RADIUS);

    final arcStartAngle = 200 / 180 * pi;
    final avatarLeftPointX =
        circleCenter.dx + AVATAR_RADIUS * cos(arcStartAngle);
    final avatarLeftPointY =
        circleCenter.dy + AVATAR_RADIUS * sin(arcStartAngle);
    Offset avatarLeftPoint =
        Offset(avatarLeftPointX, avatarLeftPointY); // the left point of the arc

    final arcEndAngle = -5 / 180 * pi;
    final avatarRightPointX =
        circleCenter.dx + AVATAR_RADIUS * cos(arcEndAngle);
    final avatarRightPointY =
        circleCenter.dy + AVATAR_RADIUS * sin(arcEndAngle);
    Offset avatarRightPoint = Offset(
        avatarRightPointX, avatarRightPointY); // the right point of the arc

    Path path = Path()
      ..moveTo(topLeft.dx,
          topLeft.dy) // this move isn't required since the start point is (0,0)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..quadraticBezierTo(leftCurveControlPoint.dx, leftCurveControlPoint.dy,
          avatarLeftPoint.dx, avatarLeftPoint.dy)
      ..quadraticBezierTo(rightCurveControlPoint.dx, rightCurveControlPoint.dy,
          bottomRight.dx, bottomRight.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..close();

    canvas.drawPath(path, paint);
  }
}
