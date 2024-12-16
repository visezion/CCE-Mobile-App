import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:higherground/models/UserEvents.dart';
import 'package:higherground/providers/events.dart';
import 'package:higherground/utils/ApiUrl.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../database/SQLiteDbProvider.dart';
import '../models/Userdata.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/langs.dart';
import '../i18n/strings.g.dart';

class AppStateManager with ChangeNotifier {
  Userdata? userdata;
  bool? isUserSeenOnboardingPage = false;
  int DEFAULT_LANGUAGE = 0;
  int preferredLanguage = 0;
  bool inboxnotifications = true;
  bool eventnotifications = true;
  bool sermonnotifications = true;
  bool articlesnotifications = true;
  bool devotionalsnotifications = true;
  bool youversionbible = false;
  final _langPreference = "language_preference";
  final _inboxnotificationPreference = "inbox_notification_preference";
  final _eventnotificationPreference = "event_notification_preference";
  final _sermonnotificationPreference = "sermon_notification_preference";
  final _articlenotificationPreference = "article_notification_preference";
  final _devotionalnotificationPreference =
      "devotional_notification_preference";
  final _youversionbiblePreference = "you_version_preference";
  String version = "";

  AppStateManager() {
    _loadAppSettings();
    getUserData();
    getPackageInfo();
  }

  getPackageInfo() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    version = packageInfo.version;
    notifyListeners();
  }

  //app theme manager
  void _loadAppSettings() {
    SharedPreferences.getInstance().then((prefs) {
      //bible
      if (prefs.getBool(_youversionbiblePreference) != null) {
        youversionbible = prefs.getBool(_youversionbiblePreference)!;
      }
      //inbox
      if (prefs.getBool(_inboxnotificationPreference) != null) {
        inboxnotifications = prefs.getBool(_inboxnotificationPreference)!;
      }
      //events
      if (prefs.getBool(_eventnotificationPreference) != null) {
        eventnotifications = prefs.getBool(_eventnotificationPreference)!;
      }
      //sermons
      if (prefs.getBool(_sermonnotificationPreference) != null) {
        sermonnotifications = prefs.getBool(_sermonnotificationPreference)!;
      }
      //articles
      if (prefs.getBool(_articlenotificationPreference) != null) {
        articlesnotifications = prefs.getBool(_articlenotificationPreference)!;
      }
      //devotionals
      if (prefs.getBool(_devotionalnotificationPreference) != null) {
        devotionalsnotifications =
            prefs.getBool(_devotionalnotificationPreference)!;
      }
      try {
        //load app language
        preferredLanguage = prefs.getInt(_langPreference) ?? DEFAULT_LANGUAGE;
      } catch (e) {
        // quietly pass
      }
      switch (
          appLanguageData[AppLanguage.values[preferredLanguage]]!['value']) {
        case "en":
          LocaleSettings.setLocale(AppLocale.en);
          break;
        case "fr":
          LocaleSettings.setLocale(AppLocale.fr);
          break;
        case "es":
          LocaleSettings.setLocale(AppLocale.es);
          break;
        case "pt":
          LocaleSettings.setLocale(AppLocale.pt);
          break;

        case "de":
          LocaleSettings.setLocale(AppLocale.en);
          break;
        case "it":
          LocaleSettings.setLocale(AppLocale.en);
          break;
        case "ar":
          LocaleSettings.setLocale(AppLocale.en);
          break;
      }
      notifyListeners();
    });
  }

  //app language setting
  setAppLanguage(int index) async {
    //AppLanguage _preferredLanguage = AppLanguage.values[index];
    preferredLanguage = index;
    switch (appLanguageData[AppLanguage.values[preferredLanguage]]!['value']) {
      case "en":
        LocaleSettings.setLocale(AppLocale.en);
        break;
      case "fr":
        LocaleSettings.setLocale(AppLocale.fr);
        break;
      case "es":
        LocaleSettings.setLocale(AppLocale.es);
        break;
      case "pt":
        LocaleSettings.setLocale(AppLocale.pt);
        break;

      case "de":
        LocaleSettings.setLocale(AppLocale.en);
        break;
      case "it":
        LocaleSettings.setLocale(AppLocale.en);
        break;
      case "ar":
        LocaleSettings.setLocale(AppLocale.en);
        break;
    }
    // Here we notify listeners that theme changed
    // so UI have to be rebuild
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setInt(_langPreference, preferredLanguage);
  }

  //Youversion bible preference
  setYouVersionBiblePreference(bool checked) async {
    youversionbible = checked;
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setBool(_youversionbiblePreference, checked);
  }

  //inbox notification preference
  setInboxNotifications(bool checked) async {
    inboxnotifications = checked;
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setBool(_inboxnotificationPreference, checked);
  }

  //event notification preference
  setEventNotifications(bool checked) async {
    eventnotifications = checked;
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setBool(_eventnotificationPreference, checked);
  }

  //sermon notification preference
  setSermonNotifications(bool checked) async {
    sermonnotifications = checked;
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setBool(_sermonnotificationPreference, checked);
  }

  //sermon notification preference
  setArticleNotifications(bool checked) async {
    articlesnotifications = checked;
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setBool(_articlenotificationPreference, checked);
  }

  //devotionals notification preference
  setDevotionalNotifications(bool checked) async {
    devotionalsnotifications = checked;
    notifyListeners();
    // Save selected theme into SharedPreferences
    var prefs = await SharedPreferences.getInstance();
    prefs.setBool(_devotionalnotificationPreference, checked);
  }

  getUserSeenOnboarding() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool("user_seen_onboarding_page") != null) {
      isUserSeenOnboardingPage = prefs.getBool("user_seen_onboarding_page");
    }
  }

  setUserSeenOnboardingPage(bool seen) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("user_seen_onboarding_page", seen);
  }

  getUserData() async {
    userdata = await SQLiteDbProvider.db.getUserData();
    print("userdata " + userdata.toString());
    notifyListeners();
    if (userdata == null) return;
    eventBus.fire(UserLoggedInEvent(userdata));
    updateUserToken();
  }

  setUserData(Userdata _userdata) async {
    await SQLiteDbProvider.db.deleteUserData();
    await SQLiteDbProvider.db.insertUser(_userdata);
    this.userdata = _userdata;
    eventBus.fire(UserLoggedInEvent(userdata));
    updateUserToken();
    notifyListeners();
  }

  unsetUserData() async {
    await SQLiteDbProvider.db.deleteUserData();
    this.userdata = null;
    eventBus.fire(AppEvents.LOGOUT);
    notifyListeners();
  }

  Future<void> updateUserToken() async {
    if (userdata == null) return;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("firebase_token");
    try {
      final response = await Utility.getDio().post(
        ApiUrl.updateUserSocialFcmToken,
        data: jsonEncode({
          "data": {"email": userdata!.email, "token": token}
        }),
      );
      if (response.statusCode == 200) {
        // If the server did return a 200 OK response,
        // then parse the JSON.
        print(response.data);
      }
    } catch (exception) {
      // I get no exception here
      print(exception);
    }
  }
}
