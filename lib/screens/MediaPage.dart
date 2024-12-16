import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gallery_image_viewer/gallery_image_viewer.dart';
import 'package:higherground/audio_player/player_page.dart';
import 'package:higherground/i18n/strings.g.dart';
import 'package:higherground/models/Items.dart';
import 'package:higherground/models/Media.dart';
import 'package:higherground/models/ScreenArguements.dart';
import 'package:higherground/providers/AudioPlayerModel.dart';
import 'package:higherground/screens/ArticlesScreen.dart';
import 'package:higherground/screens/AudioScreen.dart';
import 'package:higherground/screens/BookmarkScreen.dart';
import 'package:higherground/screens/BooksScreen.dart';
import 'package:higherground/screens/Downloader.dart';
import 'package:higherground/screens/LivestreamsScreen.dart';
import 'package:higherground/screens/PhotosScreen.dart';
import 'package:higherground/screens/PlaylistsScreen.dart';
import 'package:higherground/screens/RadioScreen.dart';
import 'package:higherground/screens/VideoScreen.dart';
import 'package:higherground/utils/Utility.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:higherground/utils/rounded_bordered_container.dart';
import 'package:higherground/video_player/VideoPlayer.dart';
import 'package:higherground/widgets/ReadMoreText.dart';
import 'package:provider/provider.dart';
import 'package:widget_carousel/widget_carousel.dart';
import '../providers/DashboardModel.dart';

class MediaPage extends StatefulWidget {
  MediaPage();

  @override
  MediaPageRouteState createState() => new MediaPageRouteState();
}

class MediaPageRouteState extends State<MediaPage> {
  late DashboardModel dashboardModel;

  @override
  void initState() {
    super.initState();
  }

  List<T> map<T>(List list, Function handler) {
    List<T> result = [];
    for (var i = 0; i < list.length; i++) {
      result.add(handler(i, list[i]));
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    dashboardModel = Provider.of<DashboardModel>(context);

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            SizedBox(
                height: 220.0,
                width: double.infinity,
                child: WidgetCarousel(
                  items: map<Widget>(dashboardModel.recentmedia, (index, i) {
                    Media media = dashboardModel.recentmedia[index];
                    return InkWell(
                      onTap: () {
                        if (media.mediaType!.toLowerCase() == "audio") {
                          Provider.of<AudioPlayerModel>(context, listen: false)
                              .preparePlaylist(
                                  Utility.extractMediaByType(
                                      dashboardModel.recentmedia,
                                      media.mediaType),
                                  media);
                          Navigator.of(context).pushNamed(PlayPage.routeName);
                        } else {
                          Navigator.pushNamed(context, VideoPlayer.routeName,
                              arguments: ScreenArguements(
                                position: 0,
                                items: media,
                                itemsList: Utility.extractMediaByType(
                                    dashboardModel.recentmedia,
                                    media.mediaType),
                              ));
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: media.coverPhoto!,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              placeholder: (context, url) =>
                                  Center(child: CupertinoActivityIndicator()),
                              errorWidget: (context, url, error) => Center(
                                  child: Icon(
                                Icons.error,
                                color: Colors.grey,
                              )),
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
                                        color: Colors.white, fontSize: 16),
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
                  height: 220,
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
            SizedBox(
              height: 20,
            ),
            _buildListItems(),
            SizedBox(
              height: 20,
            ),
            Card(
              elevation: 0,
              child: Container(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 15,
                  bottom: 15,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    iconCircle(Colors.pink, t.bookmarks, Icons.bookmark_border,
                        () {
                      Navigator.pushNamed(
                        context,
                        BookmarksScreen.routeName,
                      );
                    }),
                    iconCircle(Colors.purple, t.playlists, Icons.playlist_play,
                        () {
                      Navigator.pushNamed(
                        context,
                        PlaylistsScreen.routeName,
                      );
                    }),
                    iconCircle(
                        Colors.green[500]!, t.downloads, Icons.download_done,
                        () {
                      Navigator.pushNamed(context, Downloader.routeName,
                          arguments: ScreenArguements(
                            position: 0,
                            items: null,
                          ));
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6.0),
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
                color: Colors.white,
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
                color: Colors.white,
              ),
              const SizedBox(height: 16.0),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildListItems() {
    return Container(
      //color: Colors.black,
      child: ListView.separated(
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: dashboardModel.listthree.length,
        padding: EdgeInsets.all(0),
        separatorBuilder: (context, index) {
          return Divider();
        },
        itemBuilder: (context, index) {
          Items itms = dashboardModel.listthree[index];
          return InkWell(
            onTap: () {
              //print(itms.position!);
              onItemClick(itms.position!);
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              width: double.infinity,
              height: 70,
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

  onItemClick(int pos) {
    switch (pos) {
      case 1:
        Navigator.of(context).pushNamed(VideoScreen.routeName);
        break;
      case 2:
        Navigator.of(context).pushNamed(AudioScreen.routeName);
        break;
      case 3:
        Navigator.of(context).pushNamed(PhotosScreen.routeName);
        break;
      case 4:
        Navigator.of(context).pushNamed(RadioScreen.routeName);
        break;
      case 5:
        Navigator.of(context).pushNamed(LivestreamsScreen.routeName);
        break;
      case 6:
        Navigator.of(context).pushNamed(BooksScreen.routeName);
        break;
      case 7:
        Navigator.of(context).pushNamed(ArticlesScreen.routeName);
        break;
    }
  }
}
