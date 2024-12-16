import 'package:flutter/material.dart';
import 'package:higherground/auth/LoginScreen.dart';
import 'package:higherground/database/SQLiteDbProvider.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/Items.dart';
import 'package:higherground/models/Userdata.dart';
import 'package:higherground/screens/AuthPage.dart';
import 'package:higherground/screens/BranchesScreen.dart';
import 'package:higherground/screens/GroupsScreen.dart';
import 'package:higherground/screens/PrayersScreen.dart';
import 'package:higherground/screens/TestimoniessScreen.dart';
import 'package:higherground/socials/SocialActivity.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/img.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/DashboardModel.dart';

class ConnectPage extends StatefulWidget {
  ConnectPage();

  @override
  ConnectPageRouteState createState() => new ConnectPageRouteState();
}

class ConnectPageRouteState extends State<ConnectPage> {
  late DashboardModel dashboardModel;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dashboardModel = Provider.of<DashboardModel>(context);

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Container(
              height: 25,
            ),
            Card(
              elevation: 0,
              child: Container(
                padding: EdgeInsets.only(
                  left: 10,
                  right: 0,
                  top: 0,
                  bottom: 0,
                ),
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    iconCircle(
                        Colors.blue, t.facebookpage, LineAwesomeIcons.facebook,
                        () {
                      Utility.openBrowserTab(
                          dashboardModel.data["facebook"] as String);
                    }),
                    Container(
                      width: 10,
                    ),
                    iconCircle(
                        Colors.red, t.youtubepage, LineAwesomeIcons.youtube,
                        () {
                      Utility.openBrowserTab(
                          dashboardModel.data["youtube"] as String);
                    }),
                    Container(
                      width: 10,
                    ),
                    iconCircle(Colors.purple[500]!, t.instagrampage,
                        LineAwesomeIcons.instagram, () {
                      Utility.openBrowserTab(
                          dashboardModel.data["instagram"] as String);
                    }),
                    Container(
                      width: 10,
                    ),
                    iconCircle(Colors.blue[700]!, t.twitterpage,
                        LineAwesomeIcons.twitter, () {
                      Utility.openBrowserTab(
                          dashboardModel.data["twitter"] as String);
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6.0),
            _buildFourthList(),
          ],
        ),
      ),
    );
  }

  Widget iconCircle(
      Color color, String text, IconData icon, Function callback) {
    return InkWell(
      onTap: () {
        callback();
      },
      child: Column(
        children: <Widget>[
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              gradient: LinearGradient(
                colors: [Colors.white, color],
                stops: [0, 0.5],
                begin: FractionalOffset.topLeft,
                end: FractionalOffset.bottomRight,
              ),
            ),
            child: Icon(
              icon,
              size: 40,
              color: Colors.white,
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            text,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          )
        ],
      ),
    );
  }

  Widget _buildFourthList() {
    return Container(
      //color: Colors.black,
      child: ListView.separated(
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: dashboardModel.listfour.length,
        padding: EdgeInsets.all(0),
        separatorBuilder: (context, index) {
          return Divider();
        },
        itemBuilder: (context, index) {
          Items itms = dashboardModel.listfour[index];
          return InkWell(
            onTap: () {
              onItemClick(itms.position!);
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              width: double.infinity,
              height: 90,
              //margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 50,
                    height: 50,
                    margin: EdgeInsets.only(right: 6),
                    // decoration: BoxDecoration(
                    //   borderRadius: BorderRadius.circular(50),
                    //   border: Border.all(width: 1, color: MyColors.mainC0lor),
                    // ),
                    child: Icon(itms.icon),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          itms.title!,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(
                          height: 6,
                        ),
                        Text(itms.description!,
                            style: TextStyle(fontSize: 13, letterSpacing: .3)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  onItemClick(int pos) async {
    switch (pos) {
      case 0:
        Userdata? userdata = await SQLiteDbProvider.db.getUserData();
        if (userdata == null) {
          Navigator.of(context)
              .pushNamed(LoginScreen.routeName, arguments: true);
        } else {
          Navigator.of(context).pushNamed(SocialActivity.routeName);
        }
        break;
      case 1:
        Navigator.of(context).pushNamed(GroupsScreen.routeName);
        break;
      case 2:
        Navigator.of(context).pushNamed(PrayersScreen.routeName);
        break;
      case 3:
        Navigator.of(context).pushNamed(TestimoniessScreen.routeName);
        break;
      case 4:
        Navigator.of(context).pushNamed(BranchesScreen.routeName);
        break;
      case 5:
        Utility.openBrowserTab(dashboardModel.data["facebook"] as String);
        break;
      case 6:
        Utility.openBrowserTab(dashboardModel.data["twitter"] as String);
        break;
      case 7:
        Utility.openBrowserTab(dashboardModel.data["instagram"] as String);
        break;
      case 8:
        Utility.openBrowserTab(dashboardModel.data["youtube"] as String);
        break;
    }
  }
}
