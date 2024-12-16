import 'dart:math';

import 'package:badges/badges.dart' as badge;
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:higherground/audio_player/miniPlayer.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/ScreenArguements.dart';
import 'package:higherground/providers/AppStateManager.dart';
import 'package:higherground/providers/DashboardModel.dart';
import 'package:higherground/screens/Downloader.dart';
import 'package:higherground/screens/InboxListScreen.dart';
import 'package:higherground/screens/PublicationsPage.dart';
import 'package:higherground/screens/ConnectPage.dart';
import 'package:higherground/screens/DashboardScreen.dart';
import 'package:higherground/screens/DrawerView.dart';
import 'package:higherground/screens/MediaPage.dart';
import 'package:higherground/screens/SearchScreen.dart';
import 'package:higherground/screens/SettingsPage.dart';
import 'package:higherground/utils/MarqueeWidget.dart';
import 'package:higherground/utils/img.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:higherground/utils/my_colors.dart';

class HomePage extends StatefulWidget {
  HomePage({Key? key}) : super(key: key);
  static const routeName = "/homescreen";

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return HomePageItem();
  }
}

class HomePageItem extends StatefulWidget {
  HomePageItem({
    Key? key,
  }) : super(key: key);

  @override
  _HomePageItemState createState() => _HomePageItemState();
}

class _HomePageItemState extends State<HomePageItem>
    with SingleTickerProviderStateMixin {
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  int currentIndex = 0;

  final iconList = <IconData>[
    LineAwesomeIcons.home,
    LineAwesomeIcons.play_circle,
    LineAwesomeIcons.blog,
    LineAwesomeIcons.alternate_share,
    LineAwesomeIcons.list,
  ];

  String getTitle() {
    switch (currentIndex) {
      case 0:
        return t.appname;
      case 1:
        return t.media;
      case 2:
        return t.connect;
      case 3:
        return t.appsettings;
      default:
        return t.appname;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    DashboardModel dashboardModel = Provider.of<DashboardModel>(context);
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: currentIndex != 0
            ? null
            : AppBar(
                title: MarqueeWidget(
                  child: Text(
                    getTitle(),
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                centerTitle: false,
                backgroundColor: MyColors.mainC0lor,
                toolbarHeight: 50,
                elevation: 2,
                leading: Container(
                  padding: const EdgeInsets.all(13.0),
                  child: ClipOval(
                    child: Image(
                      image: AssetImage(Img.get("logo.png")),
                      height: 30,
                      width: 30,
                    ),
                  ),
                ),
                actions: [
                  Container(
                    padding: const EdgeInsets.only(right: 0),
                    margin: EdgeInsets.only(right: 4),
                    child: IconButton(
                        icon: badge.Badge(
                          badgeColor: Colors.white,
                          badgeContent: Text(
                            dashboardModel.notificationcount,
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                          child: Icon(LineAwesomeIcons.bell),
                        ),
                        onPressed: (() {
                          Navigator.of(context)
                              .pushNamed(InboxListScreenState.routeName);
                        })),
                  ),
                  Container(
                    width: 6,
                  )
                ],
              ),
        body: Column(
          children: [
            Visibility(
              visible: currentIndex != 0,
              child: Stack(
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
                              painter: _ArcPainter(),
                            ),
                          ),
                        )
                      ],
                    ),
                    clipper: RoundedClipper(30),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 40, left: 0, right: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(13.0),
                          child: ClipOval(
                            child: Image(
                              image: AssetImage(Img.get("logo.png")),
                              height: 30,
                              width: 30,
                            ),
                          ),
                        ),
                        Text(
                          getTitle(),
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.only(right: 0),
                          margin: EdgeInsets.only(right: 4),
                          child: IconButton(
                              icon: badge.Badge(
                                badgeColor: Colors.white,
                                badgeContent: Text(
                                  dashboardModel.notificationcount,
                                  style: TextStyle(
                                      color: Colors.red, fontSize: 12),
                                ),
                                child: Icon(
                                  LineAwesomeIcons.bell,
                                  color: Colors.white,
                                ),
                              ),
                              onPressed: (() {
                                Navigator.of(context)
                                    .pushNamed(InboxListScreenState.routeName);
                              })),
                        ),
                      ],
                    ),
                  ),
                  /* Container(
                  margin: EdgeInsets.only(top: 90, left: 25, right: 25),
                  height: 55,
                  width: double.infinity,
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, SearchScreen.routeName);
                    },
                    child: Card(
                      elevation: 3,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 10,
                          ),
                          Icon(
                            Icons.search,
                            color: Colors.grey,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            t.searchhint,
                            style: TextStyle(color: Colors.grey),
                          )
                        ],
                      ),
                    ),
                  ),
                )*/
                ],
              ),
            ),
            Expanded(
              child: getBody(currentIndex),
            ),
            MiniPlayer(),
          ],
        ),
        bottomNavigationBar: SalomonBottomBar(
          currentIndex: currentIndex,
          onTap: (i) => setState(() => currentIndex = i),
          items: [
            /// Home
            SalomonBottomBarItem(
              icon: Icon(iconList[0]),
              title: Text("Home"),
              selectedColor: MyColors.mainC0lor,
            ),

            /// Likes
            SalomonBottomBarItem(
              icon: Icon(iconList[1]),
              title: Text("Media"),
              selectedColor: MyColors.mainC0lor,
            ),

            /// Profile
            SalomonBottomBarItem(
              icon: Icon(iconList[3]),
              title: Text("Connect"),
              selectedColor: MyColors.mainC0lor,
            ),
            SalomonBottomBarItem(
              icon: Icon(iconList[4]),
              title: Text("Settings"),
              selectedColor: MyColors.mainC0lor,
            ),
          ],
        )
        /* bottomNavigationBar: SnakeNavigationBar.color(
        backgroundColor: Colors.grey[100],
        behaviour: SnakeBarBehaviour.floating,
        snakeShape: SnakeShape.indicator,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        padding: const EdgeInsets.all(0),

        ///configuration for SnakeNavigationBar.color
        snakeViewColor: MyColors.mainC0lor,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.blueGrey,

        ///configuration for SnakeNavigationBar.gradient
        //snakeViewGradient: selectedGradient,
        //selectedItemGradient: snakeShape == SnakeShape.indicator ? selectedGradient : null,
        //unselectedItemGradient: unselectedGradient,

        showUnselectedLabels: false,
        showSelectedLabels: false,

        currentIndex: currentIndex,
        onTap: (index) {
          setState(() => currentIndex = index);
        },
        items: [
          BottomNavigationBarItem(icon: Icon(iconList[0]), label: 'tickets'),
          BottomNavigationBarItem(icon: Icon(iconList[1]), label: 'calendar'),
          BottomNavigationBarItem(icon: Icon(iconList[2]), label: 'home'),
          BottomNavigationBarItem(icon: Icon(iconList[3]), label: 'microphone'),
          BottomNavigationBarItem(icon: Icon(iconList[4]), label: 'search')
        ],
      ),*/
        );
  }

  Widget getBody(int pos) {
    switch (pos) {
      case 0:
        return DashboardScreen();
      case 1:
        return MediaPage();
      case 2:
        return ConnectPage();
      case 3:
        return SettingsPage();
      default:
        return DashboardScreen();
    }
  }
}

class Constants {
  static final Color primaryColor = Color.fromRGBO(86, 215, 188, 1);
  static final Color scaffoldBackgroundColor = Color.fromRGBO(245, 247, 249, 1);
}

class RoundedClipper extends CustomClipper<Path> {
  var differenceInHeights = 0;

  RoundedClipper(int differenceInHeights) {
    this.differenceInHeights = differenceInHeights;
  }

  @override
  Path getClip(Size size) {
    var path = new Path();
    path.lineTo(0.0, size.height - differenceInHeights);

    var firstControlPoint = new Offset(size.width / 2, size.height + 10);
    var firstEndPoint =
        new Offset(size.width, size.height - differenceInHeights);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstEndPoint.dx, firstEndPoint.dy);
    path.lineTo(size.width, size.height - differenceInHeights);
    path.lineTo(size.width, 0.0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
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
