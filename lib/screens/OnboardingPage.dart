import 'package:flutter/material.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/Onboarder.dart';
import 'package:higherground/providers/AppStateManager.dart';
import 'package:higherground/screens/InitPage.dart';
import 'package:higherground/utils/TextStyles.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:provider/provider.dart';
import '../utils/img.dart';

class OnboardingPage extends StatefulWidget {
  static const routeName = "/onboarding";
  OnboardingPage();

  @override
  OnboarderPageState createState() => OnboarderPageState();
}

/*class _OnboarderPageState extends State<OnboardingPage> {
  //Create a list of PageModel to be set on the onBoarding Screens.
  final pageList = [
    PageModel(
      color: Colors.purple,
      heroImagePath: 'assets/images/preacher.png',
      title: Text('Messages',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 34.0,
          )),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
            'Experience the word of God and true intimacy with the Holy spirit as you listen to messages from teachers of the word all over the globe.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.0,
            )),
      ),
      icon: Icon(
        Icons.stacked_bar_chart,
        color: Colors.purple,
      ),
    ),
    PageModel(
      color: MyColors.primary,
      heroImagePath: 'assets/images/bible.gif',
      title: Text('The Word',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 34.0,
          )),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
            'One of the best ways to stay strong in the faith is to saturate yourself in the Word of God continually. ' +
                'Read or listen to the word of God anytime, anywhere.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.0,
            )),
      ),
      icon: Icon(
        Icons.stacked_bar_chart,
        color: MyColors.primary,
      ),
    ),
    PageModel(
      color: Colors.teal,
      heroImagePath: 'assets/images/logo.png',
      title: Text('Books',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 34.0,
          )),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
            'Our 1500+ christian books have been carefully selected from the works of established Christian writers all over the world.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.0,
            )),
      ),
      icon: Icon(
        Icons.book,
        color: Colors.teal,
      ),
    ),
    // SVG Pages Example

    PageModel(
      color: Colors.deepOrange,
      heroImagePath: 'assets/svg/store.svg',
      title: Text('AND MORE!',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 34.0,
          )),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
            'And it gets more interesting, You can create playlists of your favorite messages, bible reading plans and reminders, playlists of your favorite bible passages and lots more. ',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.0,
            )),
      ),
      icon: Icon(
        Icons.playlist_add,
        color: Colors.deepOrange,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //Pass pageList and the mainPage route.
      body: FancyOnBoarding(
        doneButtonText: "Done",
        skipButtonText: "Skip",
        pageList: pageList,
        onDoneButtonPressed: () => Navigator.of(context).pop(),
        onSkipButtonPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}*/

class OnboarderPageState extends State<OnboardingPage> {
  List<Onboarder> onboarderItem = Onboarder.getOnboardingItems(
      t.onboardingpagetitles, t.onboardingpagehints);
  PageController pageController = PageController(
    initialPage: 0,
  );
  int page = 0;
  bool isLast = false;

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      backgroundColor: Utility.hexToColor("#e6e5f3"),
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(0),
          child: Container(color: Colors.grey[100])),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Column(children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                PageView(
                  onPageChanged: onPageViewChange,
                  controller: pageController,
                  children: buildPageViewItem(),
                ),
                Row(
                  children: <Widget>[
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close, color: MyColors.grey_40),
                      onPressed: () {
                        Provider.of<AppStateManager>(context, listen: false)
                            .setUserSeenOnboardingPage(true);
                        Navigator.of(context)
                            .pushReplacementNamed(InitPage.routeName);
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: 50,
            child: TextButton(
              child: Text("Continue",
                  style: TextStyles.subhead(context).copyWith(
                      color: MyColors.grey_90, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(
                backgroundColor: MyColors.grey_10,
              ),
              onPressed: () {
                Provider.of<AppStateManager>(context, listen: false)
                    .setUserSeenOnboardingPage(true);
                Navigator.of(context).pushReplacementNamed(InitPage.routeName);
              },
            ),
          )
        ]),
      ),
    );
  }

  void onPageViewChange(int _page) {
    page = _page;
    isLast = _page == onboarderItem.length - 1;
    setState(() {});
  }

  List<Widget> buildPageViewItem() {
    List<Widget> widgets = [];
    for (Onboarder onboarder in onboarderItem) {
      Widget wg = Container(
        padding: EdgeInsets.all(35),
        alignment: Alignment.center,
        width: double.infinity,
        height: double.infinity,
        child: Wrap(
          children: <Widget>[
            Container(
                width: double.infinity,
                child: Stack(
                  children: <Widget>[
                    Align(
                      alignment: Alignment.center,
                      child: Padding(
                        padding: EdgeInsets.only(left: 0, top: 80),
                        child: ClipOval(
                          child: Image.asset(
                            Img.get("logo.png"),
                            width: 150,
                            height: 150,
                          ),
                        ), //Image.asset(Img.get(onboarder.image),
                      ),
                    ),
                  ],
                ))
          ],
        ),
      );
      widgets.add(wg);
    }
    return widgets;
  }

  Widget buildDots(BuildContext context) {
    Widget widget;

    List<Widget> dots = [];
    for (int i = 0; i < 1; i++) {
      Widget w = Container(
        margin: EdgeInsets.symmetric(horizontal: 5),
        height: 8,
        width: 8,
        child: CircleAvatar(
          backgroundColor: page == i ? Colors.blue[900] : MyColors.grey_20,
        ),
      );
      dots.add(w);
    }
    widget = Row(
      mainAxisSize: MainAxisSize.min,
      children: dots,
    );
    return widget;
  }
}
