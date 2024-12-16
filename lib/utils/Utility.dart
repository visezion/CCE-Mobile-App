import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_browser/flutter_web_browser.dart';
import 'package:higherground/models/LiveStreams.dart';
import 'package:higherground/models/Media.dart';
import 'package:higherground/providers/DashboardModel.dart';
import 'package:higherground/providers/DownloadsModel.dart';
import 'package:higherground/utils/ApiUrl.dart';
import 'package:higherground/utils/StringsUtils.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:provider/provider.dart';
//import 'package:music_player/music_player.dart';

extension StringCasingExtension on String {
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String toTitleCase() => replaceAll(RegExp(' +'), ' ')
      .split(' ')
      .map((str) => str.toCapitalized())
      .join(' ');
}

class Utility {
  static Dio getDio() {
    final dio = Dio();
    String token = StringsUtils.API_TOKEN;
    dio.options.headers["Authorization"] = "Bearer $token";
    return dio;
  }

  static openBrowserTab(String url) async {
    await FlutterWebBrowser.openWebPage(
      url: url,
      customTabsOptions: CustomTabsOptions(
        colorScheme: CustomTabsColorScheme.dark,
        instantAppsEnabled: true,
        showTitle: true,
        urlBarHidingEnabled: true,
      ),
      safariVCOptions: SafariViewControllerOptions(
        barCollapsingEnabled: true,
        // preferredBarTintColor: MyColors.mainC0lor,
        // preferredControlTintColor: MyColors.mainC0lor,
        dismissButtonStyle: SafariViewControllerDismissButtonStyle.close,
        modalPresentationCapturesStatusBarAppearance: true,
      ),
    );
  }

  static Color hexToColor(String code) {
    return new Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
  }

  static String getBase64EncodedString(String text) {
    Codec<String, String> stringToBase64 = utf8.fuse(base64);
    return stringToBase64.encode(text.trim());
  }

  static String getBase64DecodedString(String text) {
    //print(text);
    Codec<String, String> stringToBase64 = utf8.fuse(base64);
    return stringToBase64.decode(text.trim());
  }

  static String getFileExtension(String link) {
    String ext = "mp4";
    if (link.contains(".")) {
      ext = link.substring(link.lastIndexOf("."));
    }
    return ext.replaceAll(".", "");
  }

  static List<Media?> extractMediaByType(List<Media?> mediaList, String? type) {
    List<Media?> newList = [];
    for (Media? item in mediaList) {
      if (item!.mediaType == type) {
        newList.add(item);
      }
    }
    return newList;
  }

  static List<Media?> removeCurrentMediaFromList(
      List<Media?> mediaList, Media? media) {
    List<Media?> playlist = [];
    for (Media? item in mediaList) {
      if (item!.id != media!.id) {
        playlist.add(item);
      }
    }
    return playlist;
  }

  static List<LiveStreams> removeCurrentLiveStreamsFromList(
      List<LiveStreams> mediaList, LiveStreams media) {
    List<LiveStreams> playlist = [];
    for (LiveStreams item in mediaList) {
      if (item.id != media.id) {
        playlist.add(item);
      }
    }
    return playlist;
  }

  static bool showDownloadButton(BuildContext context, Media media) {
    if (Provider.of<DashboardModel>(context, listen: false)
            .isDownloadsAllowed() ==
        false) {
      return false;
    }
    if (Provider.of<DownloadsModel>(context, listen: false)
            .isMediaInDownloads(media.id) !=
        null) {
      return false;
    }
    if (Provider.of<DownloadsModel>(context, listen: false)
            .isMediaInCurrentDownloads(media.id) !=
        null) {
      return false;
    }
    if (media.videoType == "youtube_video") return false;
    if (media.canDownload!) {
      return true;
    }
    return false;
  }

  static bool canDownloadMedia(BuildContext context, Media media) {
    if (Provider.of<DashboardModel>(context, listen: false)
            .isDownloadsAllowed() ==
        false) {
      return false;
    }
    if (media.canDownload!) {
      if (media.isFree!)
        return true;
      else
        return false; //TODO check if user is subscribed
    }
    return false;
  }

  //update media total views
  static Future<void> updatemediatotalviews(int id) async {
    try {
      final dio = Dio();

      final response = await dio.post(
        ApiUrl.update_media_total_views,
        data: jsonEncode({
          "data": {
            "media": id.toString(),
          }
        }),
      );
      print(response.data);
    } catch (exception) {}
  }
}
