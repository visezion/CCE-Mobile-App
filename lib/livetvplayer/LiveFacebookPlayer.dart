import 'package:flutter/material.dart';
import '../models/LiveStreams.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

class LiveYoutubePlayer extends StatefulWidget {
  final LiveStreams media;
  LiveYoutubePlayer({Key? key, required this.media}) : super(key: key);

  @override
  _PlayerState createState() => _PlayerState();
}

class _PlayerState extends State<LiveYoutubePlayer>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlWidget(
      widget.media.streamUrl!,
    );
  }
}
