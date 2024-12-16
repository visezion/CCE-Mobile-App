import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:higherground/audio_player/player_page.dart';
import 'package:higherground/models/Downloads.dart';
import 'package:higherground/providers/AudioPlayerModel.dart';
import 'package:higherground/providers/BookmarksModel.dart';
import 'package:higherground/providers/DownloadsModel.dart';
import 'package:higherground/screens/AddPlaylistScreen.dart';
import 'package:higherground/screens/Downloader.dart';
import 'package:higherground/utils/my_colors.dart';
import 'package:higherground/utils/rounded_bordered_container.dart';
import 'package:higherground/video_player/VideoPlayer.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../utils/TextStyles.dart';
import '../utils/TimUtil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/Media.dart';
import '../widgets/MediaPopupMenu.dart';
import '../models/ScreenArguements.dart';
import '../utils/Utility.dart';

class ItemTile extends StatefulWidget {
  final Media object;
  final List<Media> mediaList;
  final int index;

  const ItemTile({
    Key? key,
    required this.mediaList,
    required this.index,
    required this.object,
  }) : super(key: key);

  @override
  _ItemTileState createState() => _ItemTileState();
}

class _ItemTileState extends State<ItemTile> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (widget.object.mediaType!.toLowerCase() == "audio") {
          Provider.of<AudioPlayerModel>(context, listen: false).preparePlaylist(
              Utility.extractMediaByType(
                  widget.mediaList, widget.object.mediaType),
              widget.object);
          Navigator.of(context).pushNamed(PlayPage.routeName);
        } else {
          Navigator.pushNamed(context, VideoPlayer.routeName,
              arguments: ScreenArguements(
                position: 0,
                items: widget.object,
                itemsList: Utility.extractMediaByType(
                    widget.mediaList, widget.object.mediaType),
              ));
        }
      },
      child: RoundedContainer(
        padding: const EdgeInsets.all(0),
        margin: EdgeInsets.all(10),
        height: 150,
        child: Row(
          children: <Widget>[
            widget.object.coverPhoto! == ""
                ? Container()
                : Container(
                    width: 130,
                    decoration: BoxDecoration(
                        image: DecorationImage(
                      image: NetworkImage(widget.object.coverPhoto!),
                      fit: BoxFit.cover,
                    )),
                  ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          Container(
                            height: 20,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.object.title!,
                              overflow: TextOverflow.fade,
                              maxLines: 2,
                              softWrap: true,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                          Container(
                            height: 6,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.object.description!,
                              maxLines: 1,
                              style: TextStyles.caption(context)
                                  .copyWith(fontSize: 12),
                            ),
                          ),
                          Container(
                            height: 12,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                                TimUtil.timeFormatter(widget.object.duration!),
                                style: TextStyles.caption(context)
                                //.copyWith(color: MyColors.grey_60),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Visibility(
                            visible: Utility.showDownloadButton(
                                context, widget.object),
                            child: Consumer<DownloadsModel>(
                              builder: (context, downloadsModel, child) {
                                Downloads? _dd = downloadsModel
                                    .isMediaInDownloads(widget.object.id);
                                return _dd != null
                                    ? Container()
                                    : IconButton(
                                        onPressed: () {
                                          Downloads downloads =
                                              Downloads.mapCurrentDownloadMedia(
                                                  widget.object);
                                          Navigator.pushNamed(
                                              context, Downloader.routeName,
                                              arguments: ScreenArguements(
                                                position: 0,
                                                items: downloads,
                                              ));
                                        },
                                        icon: Icon(
                                          LineAwesomeIcons.download,
                                          size: 20,
                                          color: Colors.purple[700],
                                        ),
                                      );
                              },
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.all(0),
                            constraints: BoxConstraints(),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AddPlaylistScreen.routeName,
                                arguments: ScreenArguements(
                                    position: 0, items: widget.object),
                              );
                            },
                            icon: Icon(
                              Icons.playlist_add_sharp,
                              size: 20,
                              color: Colors.grey[700],
                            ),
                          ),
                          Container(
                            //color: Colors.red,
                            child: Consumer<BookmarksModel>(
                              builder: (context, bookmarkmodel, child) {
                                bool isBookmarked = bookmarkmodel
                                    .isMediaBookmarked(widget.object);
                                return IconButton(
                                  padding: EdgeInsets.all(0),
                                  constraints: BoxConstraints(),
                                  onPressed: () {
                                    if (isBookmarked) {
                                      bookmarkmodel
                                          .unBookmarkMedia(widget.object);
                                    } else {
                                      bookmarkmodel
                                          .bookmarkMedia(widget.object);
                                    }
                                  },
                                  icon: Icon(
                                    isBookmarked
                                        ? LineAwesomeIcons.heart_1
                                        : LineAwesomeIcons.heart,
                                    size: 20,
                                    color: isBookmarked
                                        ? Colors.pink
                                        : Colors.grey[700],
                                  ),
                                );
                              },
                            ),
                          ),
                          Container(
                            //color: Colors.red,
                            child: IconButton(
                              constraints: BoxConstraints(),
                              padding: EdgeInsets.all(0),
                              onPressed: () {
                                ShareFile.share(widget.object);
                              },
                              icon: Icon(
                                LineAwesomeIcons.share,
                                size: 20,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
