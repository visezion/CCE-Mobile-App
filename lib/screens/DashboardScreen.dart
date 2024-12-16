import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:higherground/audio_player/player_page.dart';
import 'package:higherground/bible/BibleScreen.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/Events.dart';
import 'package:higherground/models/Items.dart';
import 'package:higherground/models/Media.dart';
import 'package:higherground/models/ScreenArguements.dart';
import 'package:higherground/models/Userdata.dart';
import 'package:higherground/notes/NotesListScreen.dart';
import 'package:higherground/providers/AppStateManager.dart';
import 'package:higherground/providers/AudioPlayerModel.dart';
import 'package:higherground/screens/ArticlesScreen.dart';
import 'package:higherground/screens/BooksScreen.dart';
import 'package:higherground/screens/DevotionalsScreen.dart';
import 'package:higherground/screens/EventsListScreen.dart';
import 'package:higherground/screens/EventsViewerScreen.dart';
import 'package:higherground/screens/HymnsListScreen.dart';
import 'package:higherground/screens/SearchScreen.dart';
import 'package:higherground/utils/ApiUrl.dart';
import 'package:higherground/video_player/VideoPlayer.dart';
import 'package:iconforest_flat_icons_medium/iconforest_flat_icons_medium.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/img.dart';
import 'package:higherground/utils/langs.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:widget_carousel/widget_carousel.dart';
import '../providers/DashboardModel.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen();

  @override
  DashboardScreenRouteState createState() => new DashboardScreenRouteState();
}

class DashboardScreenRouteState extends State<DashboardScreen> {
  late DashboardModel dashboardModel;
  late AppStateManager appStateManager;

  List<T> map<T>(List list, Function handler) {
    List<T> result = [];
    for (var i = 0; i < list.length; i++) {
      result.add(handler(i, list[i]));
    }

    return result;
  }

// My Text Styles
  TextStyle kHeadingextStyle = TextStyle(
    fontSize: 25,
    color: MyColors.white,
    fontWeight: FontWeight.bold,
  );
  TextStyle kSubheadingextStyle = TextStyle(
    fontSize: 16,
    color: Colors.white,
    height: 0,
  );

  TextStyle kTitleTextStyle = TextStyle(
    fontSize: 20,
    color: MyColors.white,
    fontWeight: FontWeight.bold,
  );

  TextStyle kSubtitleTextSyule = TextStyle(
    fontSize: 18,
    color: MyColors.white,
    // fontWeight: FontWeight.bold,
  );

  var titleTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 17.0,
    fontWeight: FontWeight.bold,
  );

  @override
  void initState() {
    //Provider.of<DashboardModel>(context, listen: false).fetchItems();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dashboardModel = Provider.of<DashboardModel>(context);
    appStateManager = Provider.of<AppStateManager>(context);

    return Container(
      color: MyColors.mainC0lor,
      child: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              children: <Widget>[
                Visibility(
                  visible: true,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pushNamed(SearchScreen.routeName);
                    },
                    child: Container(
                      margin: EdgeInsets.only(top: 20, right: 12, left: 12),
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      height: 45,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          //color: Color(0xFFF5F5F7),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: MyColors.white, width: 0.5)),
                      child: Row(
                        children: <Widget>[
                          SizedBox(width: 16),
                          Text(
                            t.searchmessagesbooks,
                            style: TextStyle(fontSize: 16, color: Colors.white
                                //color: Color(0xFFA0A5BD),
                                ),
                          ),
                          Spacer(),
                          Icon(
                            LineAwesomeIcons.search,
                            color: Colors.white,
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),

                /* Visibility(
                  visible: dashboardModel.upcomingevents.length > 0,
                  child: SizedBox(
                      height: 250.0,
                      width: double.infinity,
                      child: WidgetCarousel(
                        items: map<Widget>(dashboardModel.upcomingevents,
                            (index, i) {
                          Events media = dashboardModel.upcomingevents[index];
                          return InkWell(
                            onTap: () {
                              Navigator.of(context)
                                  .pushNamed(EventsViewerScreen.routeName,
                                      arguments: ScreenArguements(
                                        position: 0,
                                        items: media,
                                        itemsList: [],
                                      ));
                            },
                            child: Container(
                              padding: const EdgeInsets.only(
                                left: 5,
                                right: 5,
                                bottom: 10,
                                top: 10,
                              ),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: CachedNetworkImage(
                                      imageUrl: media.thumbnail!,
                                      imageBuilder: (context, imageProvider) =>
                                          Container(
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: imageProvider,
                                            fit: BoxFit.cover,
                                          ),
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
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      height: 70,
                                      //width: double.infinity,
                                      color: Colors.black45,
                                      padding: EdgeInsets.all(12),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          media.title!,
                                          maxLines: 2,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        }),
                        autoPlay: true,
                        height: 280,
                        indicatorColor: MyColors.mainC0lor,
                        indicatorBackColor: Colors.grey[100]!,
                        viewportFraction: 1,
                        aspectRatio: 1,
                        distortion: false,
                        align: IndicatorAlign.bottom,
                        indicatorWidth: 2,
                        updateCallback: (index) {
                         setState(() {
                            //_current = index;
                          });
                        },
                      )),
                ),  
                */

            // Start showing media as home slider
                Visibility(
                  visible: dashboardModel.recentmedia.length > 0,  // Ensure there are media items to display
                  child: SizedBox(
                    height: 250.0,  // Adjust the height as needed
                    width: double.infinity,
                    child: WidgetCarousel(
                      items: map<Widget>(dashboardModel.recentmedia, (index, i) {
                        Media media = dashboardModel.recentmedia[index];  // Fetch media items instead of events
                        return InkWell(
                          onTap: () {
                            // Check media type and navigate accordingly (Audio or Video)
                            if (media.mediaType!.toLowerCase() == "audio") {
                              Provider.of<AudioPlayerModel>(context, listen: false)
                                  .preparePlaylist(
                                    Utility.extractMediaByType(dashboardModel.recentmedia, media.mediaType),
                                    media
                                  );
                              Navigator.of(context).pushNamed(PlayPage.routeName);  // Navigate to audio player
                            } else {
                              Navigator.pushNamed(
                                context,
                                VideoPlayer.routeName,
                                arguments: ScreenArguements(
                                  position: 0,
                                  items: media,
                                  itemsList: Utility.extractMediaByType(dashboardModel.recentmedia, media.mediaType),
                                ),
                              );  // Navigate to video player
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),  // Rounded corners for the images
                                  child: CachedNetworkImage(
                                    imageUrl: media.coverPhoto!,  // Fetch the cover photo of the media
                                    imageBuilder: (context, imageProvider) => Container(
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover,  // Ensure the image covers the container
                                        ),
                                      ),
                                    ),
                                    placeholder: (context, url) => Center(
                                      child: CupertinoActivityIndicator(),
                                    ),  // Show loading spinner while the image loads
                                    errorWidget: (context, url, error) => Center(
                                      child: Icon(
                                        Icons.error,
                                        color: Colors.grey,
                                      ),
                                    ),  // Show error icon if the image fails to load
                                  ),
                                ),
                                // Add a text overlay at the bottom of the image
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 70,
                                    color: Colors.black45,  // Darken the area for the text
                                    padding: EdgeInsets.all(12),
                                    child: Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        media.title!,
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        );
                      }),
                      autoPlay: true,  // Auto-play the slider
                      height: 250,  // Same height as the container
                      indicatorColor: MyColors.mainC0lor,  // Customize the indicator color
                      indicatorBackColor: Colors.grey[100]!,  // Background color for the indicator
                      viewportFraction: 1,  // One item displayed at a time
                      aspectRatio: 1,  // Aspect ratio of the items
                      distortion: false,  // No distortion effect
                      align: IndicatorAlign.bottom,  // Align the indicator at the bottom
                      indicatorWidth: 2,  // Set the width of the indicator
                      updateCallback: (index) {
                        setState(() {
                          // You can update the current index here if needed
                        });
                      },
                    ),
                  ),
                ),
        // end showing media as home slider

                Container(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    if (appStateManager.youversionbible) {
                      showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              scrollable: true,
                              title: SizedBox(
                                  width: 180,
                                  child: Text(
                                    t.readbiblein,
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
                                    return ListTile(
                                      title: Text(
                                        appLanguageData[AppLanguage
                                            .values[index]]!['name']!,
                                      ),
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        switch (index) {
                                          case 0:
                                            Utility.openBrowserTab(
                                                ApiUrl.YOUVERSIONBIBLE_ENG);
                                            break;
                                          case 1:
                                            Utility.openBrowserTab(
                                                ApiUrl.YOUVERSIONBIBLE_FR);
                                            break;
                                          case 2:
                                            Utility.openBrowserTab(
                                                ApiUrl.YOUVERSIONBIBLE_SP);
                                            break;
                                          case 3:
                                            Utility.openBrowserTab(
                                                ApiUrl.YOUVERSIONBIBLE_PO);
                                            break;
                                        }
                                      },
                                    );
                                  },
                                ),
                              ),
                            );
                          });
                      return;
                    }
                    Navigator.of(context).pushNamed(BibleScreen.routeName);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                    ),
                    width: double.infinity,
                    height: 75,
                    margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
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
                          child: Icon(LineAwesomeIcons.bible),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                t.bible,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                height: 6,
                              ),
                              Text("Dig deep into God's word.",
                                  style: TextStyle(
                                      fontSize: 13, letterSpacing: .3)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 2,
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context)
                        .pushNamed(DevotionalsScreen.routeName);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                    ),
                    width: double.infinity,
                    height: 75,
                    margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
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
                          child: Icon(Icons.my_library_books_outlined),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                t.devotionals,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                height: 6,
                              ),
                              Text(t.devotionalshint,
                                  style: TextStyle(
                                      fontSize: 13, letterSpacing: .3)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 2,
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pushNamed(HymnsListScreen.routeName);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                    ),
                    width: double.infinity,
                    height: 75,
                    margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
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
                          child: Icon(Icons.lyrics),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                t.hymns,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                height: 6,
                              ),
                              Text(" Sing to God! Sing praise to His name.",
                                  style: TextStyle(
                                      fontSize: 13, letterSpacing: .3)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 12,
                ),
                Container(
                  margin: EdgeInsets.only(left: 12, right: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context)
                                .pushNamed(EventsListScreen.routeName);
                          },
                          child: _buildGridItem(Icons.event_available_outlined,
                              t.events, Utility.hexToColor("#e3c674")),
                        ),
                      ),
                      Container(
                        width: 10,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context)
                                .pushNamed(NotesListScreen.routeName);
                          },
                          child: _buildGridItem(
                              Icons.note_alt_sharp, t.notes, Colors.white),
                        ),
                      ),
                      Container(
                        width: 10,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if ((dashboardModel.data['donations_link']
                                    as String) ==
                                "") {
                              Utility.openBrowserTab(ApiUrl.DONATE);
                            } else {
                              Utility.openBrowserTab((dashboardModel
                                  .data['donations_link'] as String));
                            }
                          },
                          child: _buildGridItem(LineAwesomeIcons.donate,
                              t.donate, Utility.hexToColor("#e3c674")),
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  height: 4,
                ),

                // _buildMenuList(),
              ],
            ),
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
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          )
        ],
      ),
    );
  }

  Stack _buildGridItem(IconData icon, String label, Color color) {
    return Stack(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(20.0),
          alignment: Alignment.centerRight,
          child: Opacity(
              opacity: 0.3,
              child: Icon(
                icon,
                size: 40,
                color: Colors.black,
              )),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20.0),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                color: Colors.black,
              ),
              const SizedBox(height: 16.0),
              Text(
                label,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Color getCOlor(int index) {
    if (index == 0) {
      return Colors.purple[500]!.withOpacity(0.2);
    }
    if (index == 1) {
      return Colors.blue[500]!.withOpacity(0.2);
    }
    return Colors.blue[500]!.withOpacity(0.4);
  }

  onclick(int index) {
    if (index == 2) {
      Navigator.pushNamed(context, HymnsListScreen.routeName);
    }
    if (index == 3) {
      Navigator.of(context).pushNamed(NotesListScreen.routeName);
    }
  }
}
