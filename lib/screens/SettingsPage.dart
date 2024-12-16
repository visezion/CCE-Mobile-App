import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:higherground/auth/LoginScreen.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/providers/AppStateManager.dart';
import 'package:higherground/providers/DashboardModel.dart';
import 'package:higherground/screens/AuthPage.dart';
import 'package:higherground/screens/UserProfile.dart';
import 'package:higherground/utils/Alerts.dart';
import 'package:higherground/utils/ApiUrl.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/langs.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../models/Userdata.dart';
import 'package:launch_review/launch_review.dart';

class SettingsPage extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late AppStateManager appManager;
  Userdata? userdata;
  final TextStyle headerStyle = TextStyle(
    color: Colors.grey.shade800,
    fontWeight: FontWeight.bold,
    fontSize: 16.0,
  );

  Future<void> showLogoutAlert() async {
    return showDialog(
        context: context,
        builder: (BuildContext context) => CupertinoAlertDialog(
              title: new Text(t.logoutfromapp),
              content: new Text(t.logoutfromapphint),
              actions: <Widget>[
                CupertinoDialogAction(
                  isDefaultAction: false,
                  child: Text(t.ok),
                  onPressed: () {
                    Navigator.of(context).pop();
                    appManager.unsetUserData();
                  },
                ),
                CupertinoDialogAction(
                  isDefaultAction: false,
                  child: Text(t.cancel),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ));
  }

  Future<void> showDeleteAccountAlert() async {
    return showDialog(
        context: context,
        builder: (BuildContext context) => CupertinoAlertDialog(
              title: new Text(t.deleteaccount),
              content: new Text(t.deleteaccounthint),
              actions: <Widget>[
                CupertinoDialogAction(
                  isDefaultAction: false,
                  child: Text(t.ok),
                  onPressed: () {
                    Navigator.of(context).pop();
                    deleteAccountServer(userdata!.email!);
                  },
                ),
                CupertinoDialogAction(
                  isDefaultAction: false,
                  child: Text(t.cancel),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ));
  }

  Future<void> deleteAccountServer(String email) async {
    Alerts.showProgressDialog(context, t.processingpleasewait);
    try {
      var data = {
        "email": email,
      };
      final response = await Utility.getDio()
          .post(ApiUrl.DELETE_ACCOUNT, data: jsonEncode({"data": data}));
      Navigator.of(context).pop();
      if (response.statusCode == 200) {
        print(response.data);
        Alerts.show(context, "", t.deleteaccountsuccess);
        appManager.unsetUserData();
      } else {
        Alerts.show(context, "", t.cannotprocess);
      }
    } catch (exception) {
      Navigator.of(context).pop();
      Alerts.show(context, "", exception.toString());
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    appManager = Provider.of<AppStateManager>(context);
    userdata = appManager.userdata;
    String language = appLanguageData[
        AppLanguage.values[appManager.preferredLanguage]]!['name']!;
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t.account,
              style: headerStyle,
            ),
            const SizedBox(height: 10.0),
            userdata == null
                ? Card(
                    elevation: 0.5,
                    margin: const EdgeInsets.symmetric(
                      vertical: 4.0,
                      horizontal: 0,
                    ),
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          leading: CircleAvatar(
                            child: Icon(LineAwesomeIcons.user),
                          ),
                          title: Text(t.guestuser),
                          subtitle: Text(t.createanaccounthint),
                          trailing: Icon(Icons.navigate_next),
                          onTap: () {
                            Navigator.of(context).pushNamed(
                                LoginScreen.routeName,
                                arguments: true);
                          },
                        ),
                      ],
                    ),
                  )
                : Card(
                    elevation: 0.5,
                    margin: const EdgeInsets.symmetric(
                      vertical: 4.0,
                      horizontal: 0,
                    ),
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          leading: userdata!.photo! == ""
                              ? CircleAvatar(
                                  radius: 0, child: Icon(LineAwesomeIcons.user))
                              : Card(
                                  margin: EdgeInsets.all(0),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  child: Container(
                                    height: 40,
                                    width: 40,
                                    child: CachedNetworkImage(
                                      imageUrl: userdata!.photo!,
                                      imageBuilder: (context, imageProvider) =>
                                          Container(
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: imageProvider,
                                              fit: BoxFit.cover,
                                              colorFilter: ColorFilter.mode(
                                                  Colors.black12,
                                                  BlendMode.darken)),
                                        ),
                                      ),
                                      placeholder: (context, url) => Center(
                                          child: CupertinoActivityIndicator()),
                                      errorWidget: (context, url, error) =>
                                          Center(
                                              child: Icon(
                                        Icons.error,
                                        color: Colors.grey,
                                      )),
                                    ),
                                  )),
                          title: Text(userdata!.firstname!.toTitleCase() +
                              " " +
                              userdata!.lastname!.toTitleCase()),
                          subtitle: Text(t.viewmyprofile),
                          onTap: () {
                            Navigator.of(context).pushNamed(
                                UserProfile.routeName,
                                arguments: userdata);
                          },
                        ),
                        _buildDivider(),
                        ListTile(
                          leading: Icon(LineAwesomeIcons.alternate_sign_out),
                          title: Text(t.logoutfromapp),
                          trailing: Icon(Icons.navigate_next),
                          onTap: () {
                            showLogoutAlert();
                          },
                        ),
                        _buildDivider(),
                        ListTile(
                          leading: Icon(
                            LineAwesomeIcons.remove_user,
                            color: Colors.red,
                          ),
                          title: Text(t.deletemyaccount),
                          trailing: Icon(Icons.navigate_next),
                          onTap: () {
                            showDeleteAccountAlert();
                          },
                        ),
                      ],
                    ),
                  ),
            const SizedBox(height: 20.0),
            /* Text(
              t.appsettings,
              style: headerStyle,
            ),
            Card(
              margin: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 0,
              ),
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: Icon(
                      LineAwesomeIcons.language,
                    ),
                    title: Text(t.applanguage),
                    subtitle: Text(language),
                    trailing: Icon(Icons.navigate_next),
                    onTap: () async {
                      showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              scrollable: true,
                              title: SizedBox(
                                  width: 180,
                                  child: Text(
                                    t.chooseapplanguage,
                                    style: TextStyle(
                                      color: Colors.black,
                                    ),
                                  )),
                              content: Container(
                                height: 250.0,
                                width: 400.0,
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: appLanguageData.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    var selected = appLanguageData[AppLanguage
                                            .values[index]]!['name'] ==
                                        language;
                                    return ListTile(
                                      trailing: selected
                                          ? Icon(Icons.check)
                                          : Container(
                                              height: 0,
                                              width: 0,
                                            ),
                                      title: Text(
                                        appLanguageData[AppLanguage
                                            .values[index]]!['name']!,
                                      ),
                                      onTap: () {
                                        appManager.setAppLanguage(index);
                                        Navigator.of(context).pop();
                                      },
                                    );
                                  },
                                ),
                              ),
                            );
                          });
                    },
                  ),
                  _buildDivider(),
                  SwitchListTile(
                    activeColor: Colors.purple,
                    value: appManager.youversionbible,
                    title: Text(t.youversionbible),
                    onChanged: (val) {
                      appManager.setYouVersionBiblePreference(val);
                    },
                  ),
                  _buildDivider(),
                ],
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              "App Notifications",
              style: headerStyle,
            ),
            Card(
              margin: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 0,
              ),
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    activeColor: Colors.purple,
                    value: appManager.inboxnotifications,
                    title: Text(t.recieveinbox),
                    onChanged: (val) {
                      appManager.setInboxNotifications(val);
                    },
                  ),
                  _buildDivider(),
                  SwitchListTile(
                    activeColor: Colors.purple,
                    value: appManager.sermonnotifications,
                    title: Text(
                      t.sermonnotification,
                      // style: TextStyle(
                      //     fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    onChanged: (val) {
                      appManager.setSermonNotifications(val);
                    },
                  ),
                  _buildDivider(),
                  SwitchListTile(
                    activeColor: Colors.purple,
                    value: appManager.eventnotifications,
                    title: Text(
                      t.recieveevents,
                      // style: TextStyle(
                      //     fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    onChanged: (val) {
                      appManager.setEventNotifications(val);
                    },
                  ),
                  _buildDivider(),
                  SwitchListTile(
                    activeColor: Colors.purple,
                    value: appManager.articlesnotifications,
                    title: Text(
                      t.articlenotification,
                      //style:
                      //    TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    onChanged: (val) {
                      appManager.setArticleNotifications(val);
                    },
                  ),
                  _buildDivider(),
                  SwitchListTile(
                    activeColor: Colors.purple,
                    value: appManager.devotionalsnotifications,
                    title: Text(
                      t.devotionalnotification,
                      //style:
                      //    TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    onChanged: (val) {
                      appManager.setDevotionalNotifications(val);
                    },
                  ),
                  _buildDivider(),
                ],
              ),
            ),
            const SizedBox(height: 10.0),*/
            Card(
              elevation: 0.5,
              margin: const EdgeInsets.symmetric(
                vertical: 4.0,
                horizontal: 0,
              ),
              child: Column(
                children: <Widget>[
                  ListTile(
                    title: Text(
                      t.appname,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    trailing: Text("V" + appManager.version),
                  ),
                  Visibility(
                    visible: (Provider.of<DashboardModel>(context)
                            .data['website'] as String) !=
                        "",
                    child: _buildDivider(),
                  ),
                  Visibility(
                    visible: (Provider.of<DashboardModel>(context)
                            .data['website'] as String) !=
                        "",
                    child: ListTile(
                      leading: Icon(LineAwesomeIcons.chrome),
                      title: Text(t.website),
                      trailing: Icon(Icons.navigate_next),
                      onTap: () {
                        Utility.openBrowserTab(
                            Provider.of<DashboardModel>(context).data['website']
                                as String);
                      },
                    ),
                  ),
                  _buildDivider(),
                  ListTile(
                    leading: Icon(LineAwesomeIcons.tags),
                    title: Text(t.terms),
                    trailing: Icon(Icons.navigate_next),
                    onTap: () {
                      Utility.openBrowserTab(ApiUrl.TERMS);
                    },
                  ),
                  _buildDivider(),
                  ListTile(
                    leading: Icon(
                      LineAwesomeIcons.th_list,
                    ),
                    title: Text(t.privacy),
                    trailing: Icon(Icons.navigate_next),
                    onTap: () {
                      Utility.openBrowserTab(ApiUrl.PRIVACY);
                    },
                  ),
                  _buildDivider(),
                  ListTile(
                    leading: Icon(
                      LineAwesomeIcons.info,
                    ),
                    title: Text(t.about),
                    trailing: Icon(Icons.navigate_next),
                    onTap: () {
                      Utility.openBrowserTab(ApiUrl.ABOUT);
                    },
                  ),
                  _buildDivider(),
                  ListTile(
                    leading: Icon(
                      LineAwesomeIcons.app_store,
                    ),
                    title: Text(t.rateapp),
                    trailing: Icon(Icons.navigate_next),
                    onTap: () async {
                      LaunchReview.launch();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }

  Container _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 8.0,
      ),
      width: double.infinity,
      height: 1.0,
      color: Colors.grey.shade300,
    );
  }
}
