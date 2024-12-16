import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/my_colors.dart';

enum AppTheme { White, Dark }

/// Returns enum value name without enum class name.
String enumName(AppTheme anyEnum) {
  return anyEnum.toString().split('.')[1];
}

final appThemeData = {
  AppTheme.White: ThemeData(
    dialogTheme: DialogTheme(
        titleTextStyle: TextStyle(
      color: Colors.grey[100],
    )),
    brightness: Brightness.light,
    primaryColor: MyColors.primary,
    //primarySwatch: MyColors.primary,
    scaffoldBackgroundColor: Colors.grey[100],
    appBarTheme: AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: MyColors.mainC0lor,
            statusBarIconBrightness: Brightness.light),
        color: MyColors.mainC0lor,
        elevation: 1,
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
        toolbarTextStyle: TextStyle(
            color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500),
        titleTextStyle: TextStyle(
            color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500)),
    cardTheme: CardTheme(
      color: Colors.white,
    ),
    iconTheme: IconThemeData(
      color: Colors.black87,
    ),

    textTheme: TextTheme(
      headline6: TextStyle(
        color: Colors.white,
        fontSize: 20.0,
        fontFamily: 'WorkSans',
      ),
      headline4: TextStyle(
        color: Colors.black54,
        fontFamily: 'WorkSans',
      ),
      subtitle2: TextStyle(
        color: Colors.white70,
        fontFamily: 'WorkSans',
        fontSize: 18.0,
      ),
    ),
  ),
  AppTheme.Dark: ThemeData(
    scaffoldBackgroundColor: Colors.black,
    fontFamily: "airbnb",
    primaryColor: MyColors.backgroundColor,
    canvasColor: MyColors.backgroundColor,
    brightness: Brightness.light,
    dialogTheme: DialogTheme(
        titleTextStyle: TextStyle(
      color: Colors.black,
    )),
    appBarTheme: AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.black,
        ),
        color: Colors.black,
        iconTheme: IconThemeData(
          color: Colors.black,
        ),
        titleTextStyle: TextStyle(color: Colors.white)),
    bottomSheetTheme: BottomSheetThemeData(
        //backgroundColor: MyColors.grey_90,
        ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: MyColors.backgroundColor,
    ),
    bottomAppBarTheme: BottomAppBarTheme(color: MyColors.backgroundColor),
    dividerColor: Colors.grey.shade800,
    //bottomAppBarTheme: BottomAppBarTheme(color: MyColors.grey_90),
    cardTheme: CardTheme(color: MyColors.backgroundColor, elevation: 20),
    iconTheme: IconThemeData(
      color: Colors.white,
    ),
    textTheme: TextTheme(
      headline6: TextStyle(
        color: Colors.black,
        fontSize: 20.0,
        fontFamily: 'airbnb',
      ),
      subtitle2: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
        fontSize: 18.0,
      ),
      headline4: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      headline3: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      headline2: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      headline1: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      subtitle1: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      bodyText2: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      bodyText1: TextStyle(
        color: Colors.black,
        fontFamily: 'airbnb',
      ),
      overline: TextStyle(
        color: Colors.black,
      ),
      caption: TextStyle(
        color: Colors.black,
      ),
    ),
  ),
};
