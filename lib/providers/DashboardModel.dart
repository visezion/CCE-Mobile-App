import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:higherground/database/SQLiteDbProvider.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/Articles.dart';
import 'package:higherground/models/Books.dart';
import 'package:higherground/models/Events.dart';
import 'package:higherground/models/Items.dart';
import 'package:higherground/models/Media.dart';
import 'package:higherground/models/Photos.dart';
import 'package:higherground/screens/HomePage.dart';
import 'package:higherground/utils/ApiUrl.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardModel with ChangeNotifier {
  var data = {
    "features": "",
    "app_login": true,
    "allow_downloads": false,
    "join_groups": true,
    "post_prayer": true,
    "post_testimony": true,
    "facebook": "",
    "twitter": "",
    "instagram": "",
    "youtube": "",
    "website": "",
    "donations_link": "",
  };

  bool isError = false;
  bool isLoading = true;
  List<Items> listone = [];
  List<Items> listtwo = [];
  List<Items> listthree = [];
  List<Items> listfour = [];
  List<Media> recentmedia = [];
  List<Articles> recentarticles = [];
  List<Books> recentbooks = [];
  List<ImageProvider> photolinks = [];
  List<Events> upcomingevents = [];
  Photos? recentphotos;
  String notificationcount = "";
  BuildContext? context;

  DashboardModel();

  setContext(BuildContext context) {
    this.context = context;
  }

  loadItems() {
    isError = false;
    isLoading = true;
    notifyListeners();
    fetchItems();
  }

  unsetNotificationcount() {
    notificationcount = "";
    notifyListeners();
  }

  Future<void> fetchItems() async {
    int? lastid = 0;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getInt("last_inbox_message_id") != null) {
      lastid = prefs.getInt(
        "last_inbox_message_id",
      );
    }
    try {
      final response = await Utility.getDio().post(
        ApiUrl.INIT_APP,
        data: jsonEncode({
          "data": {"lastid": lastid.toString()}
        }),
      );
      print("responsedata = " + response.data.toString());
      if (response.statusCode == 200) {
        // If the server did return a 200 OK response,
        // then parse the JSON.
        isLoading = false;
        isError = false;
        //print(response.data);
        dynamic res = jsonDecode(response.data);
        //print(res);
        data['features'] = res['settings']['features'];
        data['app_login'] = int.parse(res['settings']['app_login']) == 0;
        data['allow_downloads'] =
            int.parse(res['settings']['allow_downloads']) == 0;
        data['join_groups'] = int.parse(res['settings']['join_groups']) == 0;
        data['post_prayer'] = int.parse(res['settings']['post_prayer']) == 0;
        data['post_testimony'] =
            int.parse(res['settings']['post_testimony']) == 0;
        data['facebook'] = res['settings']['facebook'];
        data['twitter'] = res['settings']['twitter'];
        data['instagram'] = res['settings']['instagram'];
        data['youtube'] = res['settings']['youtube'];
        data['website'] = res['settings']['website'];
        data['donations_link'] = res['settings']['donations_link'];
        recentmedia = parseMedia(res);
        if (res['latestphotos'] != null) {
          recentphotos = Photos.fromJson(res['latestphotos']);
          if (recentphotos != null) {
            for (var itms in recentphotos!.media!) {
              photolinks.add(
                Image.network(
                  itms!,
                  loadingBuilder: (BuildContext context, Widget child,
                      ImageChunkEvent? loadingProgress) {
                    final totalBytes = loadingProgress?.expectedTotalBytes;
                    final bytesLoaded = loadingProgress?.cumulativeBytesLoaded;
                    if (totalBytes != null && bytesLoaded != null) {
                      return CircularProgressIndicator(
                        backgroundColor: Colors.white70,
                        value: bytesLoaded / totalBytes,
                        color: Colors.blue[900],
                        strokeWidth: 5.0,
                      );
                    } else {
                      return child;
                    }
                  },
                  frameBuilder: (BuildContext context, Widget child, int? frame,
                      bool wasSynchronouslyLoaded) {
                    if (wasSynchronouslyLoaded) {
                      return child;
                    }
                    return AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: const Duration(seconds: 1),
                      curve: Curves.easeOut,
                      child: child,
                    );
                  },
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext context, Object exception,
                      StackTrace? stackTrace) {
                    return const Text('😢');
                  },
                ).image,
              );
            }
          }
        }

        recentarticles = parseArticles(res);
        recentbooks = parseBooks(res);
        upcomingevents = parseEvents(res);
        int _notificationcount = int.parse(res['notification_count']);
        if (_notificationcount == 0) {
          notificationcount = "";
        } else if (_notificationcount <= 9) {
          notificationcount = _notificationcount.toString();
        } else {
          notificationcount = "9+";
        }
        print("recentmedia" + recentmedia.toString());
        setListItems();
        print(data);
        notifyListeners();
        /*Userdata? userdata = await SQLiteDbProvider.db.getUserData();
        if (userdata == null && (data['app_login'] as bool)) {
          Navigator.of(context!).pushReplacementNamed(AuthPage.routeName);
        } else {
          Navigator.of(context!).pushReplacementNamed(HomePage.routeName);
        }*/
        Navigator.of(context!).pushReplacementNamed(HomePage.routeName);
      } else {
        setFetchError();
      }
    } catch (exception) {
      // I get no exception here
      print(exception);
      setFetchError();
    }
  }

  setFetchError() {
    isError = true;
    isLoading = false;
    notifyListeners();
  }

  setListItems() {
    //list one

    /* if (isFeatureAvailable("devotionals")) {
      listone.add(Items(1,
          title: t.devotionals,
          photo: "devotionals.jpg",
          description: t.devotionals,
          icon: LineAwesomeIcons.television));
    }*/

    if (isFeatureAvailable("hymns")) {
      listone.add(Items(2,
          title: t.hymns,
          description: t.hymns,
          photo: "hymns.jpg",
          icon: FontAwesomeIcons.bookBible));
    }
    if (isFeatureAvailable("notes")) {
      listone.add(Items(3,
          title: t.notes,
          description: t.notes,
          photo: "notes.jpg",
          icon: FontAwesomeIcons.list));
    }

    //list three
    if (isFeatureAvailable("videomessages")) {
      listthree.add(Items(1,
          title: t.videos,
          description: t.videoshint,
          photo: "",
          icon: LineAwesomeIcons.video_1));
    }
    if (isFeatureAvailable("audiomessages")) {
      listthree.add(Items(2,
          title: t.audios,
          description: t.audioshint,
          photo: "",
          icon: LineAwesomeIcons.audio_file));
    }
    if (isFeatureAvailable("photos")) {
      listthree.add(Items(3,
          title: t.photos,
          description: t.photoshint,
          photo: "",
          icon: LineAwesomeIcons.photo_video));
    }
    if (isFeatureAvailable("radio")) {
      listthree.add(Items(4,
          title: t.radiostreams,
          description: t.radiohint,
          icon: FontAwesomeIcons.radio));
    }
    if (isFeatureAvailable("livestreams")) {
      listthree.add(Items(5,
          title: t.livestreams,
          description: t.livestreamshint,
          icon: LineAwesomeIcons.television));
    }
    if (isFeatureAvailable("books")) {
      listthree.add(Items(6,
          title: t.books,
          description: "Collection of christian books for daily reading.",
          icon: LineAwesomeIcons.book));
    }
    if (isFeatureAvailable("articles")) {
      listthree.add(Items(7,
          title: t.articles,
          description: "Articles from the heart of the pastor.",
          icon: LineAwesomeIcons.blog));
    }

    //list four
    if (isFeatureAvailable("gosocial")) {
      listfour.add(
        Items(
          0,
          title: t.gosocial,
          description: t.gosocialehint,
          icon: FontAwesomeIcons.fortyTwoGroup,
        ),
      );
    }
    if (isFeatureAvailable("groups")) {
      listfour.add(
        Items(
          1,
          title: t.groups,
          description: t.groupshint,
          icon: FontAwesomeIcons.peopleGroup,
        ),
      );
    }
    if (isFeatureAvailable("prayer")) {
      listfour.add(
        Items(
          2,
          title: t.Prayerrequests,
          description: t.prayerhint,
          icon: LineAwesomeIcons.praying_hands,
        ),
      );
    }
    if (isFeatureAvailable("testimony")) {
      listfour.add(
        Items(
          3,
          title: "Testimonies",
          description: t.testimonyhint,
          icon: LineAwesomeIcons.quote_left,
        ),
      );
    }
    listfour.add(
      Items(
        4,
        title: t.churchlocation,
        description: t.churchlocationhint,
        icon: LineAwesomeIcons.location_arrow,
      ),
    );

    /*if (data['facebook'] != "") {
      listfour.add(
        Items(
          5,
          title: t.facebookpage,
          description: t.facebookpagehint,
          icon: LineAwesomeIcons.facebook,
        ),
      );
    }
    if (data['twitter'] != "") {
      listfour.add(
        Items(
          6,
          title: t.twitterpage,
          description: t.twitterpagehint,
          icon: LineAwesomeIcons.twitter,
        ),
      );
    }
    if (data['instagram'] != "") {
      listfour.add(
        Items(
          7,
          title: t.instagrampage,
          description: t.instagrampagehint,
          icon: LineAwesomeIcons.instagram,
        ),
      );
    }
    if (data['youtube'] != "") {
      listfour.add(
        Items(
          8,
          title: t.youtubepage,
          description: t.youtubepagehint,
          icon: LineAwesomeIcons.youtube,
        ),
      );
    }*/
  }

  bool isFeatureAvailable(String type) {
    /*if (type == "media") {
      return ((data['features'] as String).contains("audiomessages") ||
          (data['features'] as String).contains("videomessages"));
    }
    if (type != "") {
      return (data['features'] as String).contains(type);
    }*/
    return true;
  }

  bool isDownloadsAllowed() {
    return (data['allow_downloads'] as bool);
  }

  static List<Media> parseMedia(dynamic res) {
    final parsed = res["latest_media"].cast<Map<String, dynamic>>();
    return parsed.map<Media>((json) => Media.fromJson(json)).toList();
  }

  static List<Articles> parseArticles(dynamic res) {
    final parsed = res["latest_articles"].cast<Map<String, dynamic>>();
    return parsed.map<Articles>((json) => Articles.fromJson(json)).toList();
  }

  static List<Books> parseBooks(dynamic res) {
    final parsed = res["latest_books"].cast<Map<String, dynamic>>();
    return parsed.map<Books>((json) => Books.fromJson(json)).toList();
  }

  static List<Events> parseEvents(dynamic res) {
    final parsed = res["upcoming_events"].cast<Map<String, dynamic>>();
    return parsed.map<Events>((json) => Events.fromJson(json)).toList();
  }
}
