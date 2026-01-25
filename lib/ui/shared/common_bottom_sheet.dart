import 'package:flutter/material.dart';

import '/core/gen/assets.gen.dart';

class CommonBottomSheet extends StatelessWidget {
  const CommonBottomSheet({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
  });
  final String title;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          image: DecorationImage(
            fit: BoxFit.cover,
            image: AssetImage(Assets.images.background.path),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            title: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    spacing: 4,
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: bottom!,
                )
            ],
          ),
        ),
      ),
    );
  }
}
