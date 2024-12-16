import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:higherground/utils/Alerts.dart';
import 'package:higherground/utils/rounded_bordered_container.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/ScreenArguements.dart';
import 'dart:async';
import 'dart:math';
import '../screens/BookmarkedHymnsListScreen.dart';
import 'package:clipboard/clipboard.dart';
import 'package:provider/provider.dart';
import '../providers/HymnsBookmarksModel.dart';
import '../screens/HymnsViewerScreen.dart';
import '../models/Hymns.dart';
import 'NoitemScreen.dart';
import '../i18n/strings.g.dart';
import '../utils/TextStyles.dart';
import 'dart:convert';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:dio/dio.dart';
import '../utils/ApiUrl.dart';

class HymnsListScreen extends StatefulWidget {
  static const routeName = "/hymnslist";

  @override
  _HymnsListScreenState createState() => _HymnsListScreenState();
}

class _HymnsListScreenState extends State<HymnsListScreen> {
  late BuildContext context;
  bool showClear = false;
  String query = "";
  final TextEditingController inputController = new TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          maxLines: 1,
          controller: inputController,
          style: new TextStyle(fontSize: 18, color: Colors.white),
          keyboardType: TextInputType.text,
          onSubmitted: (_query) {
            setState(() {
              query = _query;
              showClear = (_query.length > 0);
            });
          },
          onChanged: (term) {
            /* setState(() {
              showClear = (term.length > 2);
            });*/
          },
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: "Song Lyrics",
            hintStyle: TextStyle(fontSize: 20.0, color: Colors.white),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: <Widget>[
          showClear
              ? IconButton(
                  icon: const Icon(
                    Icons.close,
                  ),
                  onPressed: () {
                    inputController.clear();
                    showClear = false;
                    setState(() {
                      query = "";
                    });
                  },
                )
              : IconButton(
                  icon: Icon(Icons.bookmark),
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(BookmarkedHymnsListScreen.routeName);
                  }),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.only(top: 12),
        child: HymnScreenBody(
          query: query,
          key: UniqueKey(),
        ),
      ),
    );
  }
}

class HymnScreenBody extends StatefulWidget {
  final String query;

  const HymnScreenBody({
    Key? key,
    required this.query,
  }) : super(key: key);
  @override
  HymnScreenBodyBodyRouteState createState() =>
      new HymnScreenBodyBodyRouteState();
}

class HymnScreenBodyBodyRouteState extends State<HymnScreenBody> {
  List<Hymns>? items = [];
  bool isLoading = false;
  bool isError = false;
  RefreshController refreshController =
      RefreshController(initialRefresh: false);
  int page = 0;

  void _onRefresh() async {
    loadItems();
  }

  void _onLoading() async {
    loadMoreItems();
  }

  loadItems() {
    refreshController.requestRefresh();
    page = 0;
    setState(() {});
    fetchItems();
  }

  loadMoreItems() {
    page = page + 1;
    fetchItems();
  }

  void setItems(List<Hymns>? item) {
    items!.clear();
    items = item;
    refreshController.refreshCompleted();
    isError = false;
    setState(() {});
  }

  void setMoreItems(List<Hymns> item) {
    refreshController.loadComplete();
    isError = false;
    items!.addAll(item);
    setState(() {});
  }

  Future<void> fetchItems() async {
    try {
      final dio = Dio();
      // Adding an interceptor to enable caching.

      final response = await dio.post(
        ApiUrl.HYMNS,
        data: jsonEncode({
          "data": {"query": widget.query, "page": page.toString()}
        }),
      );

      if (response.statusCode == 200) {
        // If the server did return a 200 OK response,
        // then parse the JSON.
        dynamic res = jsonDecode(response.data);
        print(res);
        List<Hymns>? mediaList = parseSliderMedia(res);
        if (page == 0) {
          setItems(mediaList);
        } else {
          setMoreItems(mediaList!);
        }
      } else {
        // If the server did not return a 200 OK response,
        // then throw an exception.
        setFetchError();
      }
    } catch (exception) {
      // I get no exception here
      print(exception);
      setFetchError();
    }
  }

  static List<Hymns>? parseSliderMedia(dynamic res) {
    final parsed = res["hymns"].cast<Map<String, dynamic>>();
    return parsed.map<Hymns>((json) => Hymns.fromJson(json)).toList();
  }

  setFetchError() {
    if (page == 0) {
      setState(() {
        isError = true;
        refreshController.refreshFailed();
      });
    } else {
      setState(() {
        refreshController.loadFailed();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 0), () {
      loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      enablePullDown: true,
      enablePullUp: true,
      header: WaterDropHeader(),
      footer: CustomFooter(
        builder: (BuildContext context, LoadStatus? mode) {
          Widget body;
          if (mode == LoadStatus.idle) {
            body = Text(t.pulluploadmore);
          } else if (mode == LoadStatus.loading) {
            body = CupertinoActivityIndicator();
          } else if (mode == LoadStatus.failed) {
            body = Text(t.loadfailedretry);
          } else if (mode == LoadStatus.canLoading) {
            body = Text(t.releaseloadmore);
          } else {
            body = Text(t.nomoredata);
          }
          return Container(
            height: 55.0,
            child: Center(child: body),
          );
        },
      ),
      controller: refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      child: (isError == true && items!.length == 0)
          ? NoitemScreen(
              title: t.oops, message: t.dataloaderror, onClick: _onRefresh)
          : ListView.builder(
              itemCount: items!.length,
              scrollDirection: Axis.vertical,
              padding: EdgeInsets.all(3),
              itemBuilder: (BuildContext context, int index) {
                return ItemTile(
                  object: items![index],
                );
              },
            ),
    );
  }
}

class ItemTile extends StatelessWidget {
  final Hymns object;

  const ItemTile({
    Key? key,
    required this.object,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(HymnsViewerScreen.routeName,
            arguments: ScreenArguements(
              position: 0,
              items: object,
              itemsList: [],
            ));
      },
      child: RoundedContainer(
        padding: const EdgeInsets.all(0),
        margin: EdgeInsets.all(5),
        height: 130,
        child: Row(
          children: <Widget>[
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: <Widget>[
                    Container(
                      height: 20,
                    ),
                    Flexible(
                      child: Text(
                        object.title!,
                        overflow: TextOverflow.fade,
                        maxLines: 2,
                        softWrap: true,
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 18),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        Bidi.stripHtmlIfNeeded(object.content!),
                        overflow: TextOverflow.fade,
                        maxLines: 3,
                        softWrap: true,
                        style: TextStyle(
                            fontWeight: FontWeight.w400, fontSize: 15),
                      ),
                    ),
                    Container(
                      height: 6,
                    ),
                    Row(
                      children: <Widget>[
                        Spacer(),
                        Row(
                          children: <Widget>[
                            Consumer<HymnsBookmarksModel>(
                              builder: (context, bookmarksModel, child) {
                                bool isBookmarked =
                                    bookmarksModel.isHymnBookmarked(object);
                                return InkWell(
                                  child: Icon(Icons.bookmark,
                                      color: isBookmarked
                                          ? Colors.redAccent
                                          : Colors.grey,
                                      size: 20.0),
                                  onTap: () {
                                    if (isBookmarked)
                                      bookmarksModel.unBookmarkHymn(object);
                                    else
                                      bookmarksModel.bookmarkHymn(object);
                                  },
                                );
                              },
                            ),
                            Container(width: 10),
                            InkWell(
                              child: Icon(Icons.share,
                                  color: Colors.lightBlue, size: 20.0),
                              onTap: () async {
                                await Share.share(
                                  object.content!,
                                  subject: object.title,
                                );
                              },
                            ),
                            Container(width: 10),
                            InkWell(
                              child: Icon(Icons.content_copy,
                                  color: Colors.orange, size: 20.0),
                              onTap: () {
                                FlutterClipboard.copy(object.content!).then(
                                    (value) => Alerts.showToast(
                                        context, t.copiedtoclipboard));
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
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
