import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ricoins/models/btn_cartoon_model.dart';
import 'package:url_launcher/url_launcher.dart';

class ShowCartoonPage extends StatefulWidget {
  final BtnCartoonModel cartoonModel;
  const ShowCartoonPage({super.key, required this.cartoonModel});

  @override
  State<ShowCartoonPage> createState() => _ShowCartoonPageState();
}

class _ShowCartoonPageState extends State<ShowCartoonPage> {

  Future<void> _launchUrl() async {
    final Uri url = Uri.parse(widget.cartoonModel.url);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Could not launch ${widget.cartoonModel.url}'),
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cartoon details"),
        backgroundColor: const Color(0xffcef2f8),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(widget.cartoonModel.image, height: 200,),
              const SizedBox(height: 30,),
              ElevatedButton.icon(
                onPressed: _launchUrl,
                icon: const Icon(Icons.open_in_browser),
                label: const Text('Open Cartoon Resource'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                )
              )
            ],
          ),
        ),
      ),
    );
  }
}
