import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    ProviderContainer? container,
    Size? surfaceSize,
    double textScaleFactor = 1.0,
    ThemeData? theme,
    bool wrapInScaffold = true,
    bool extendBody = false,
    Widget? bottomNavigationBar,
  }) {
    if (surfaceSize != null) {
      view.physicalSize = surfaceSize;
      view.devicePixelRatio = 1;
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);
    }
    Widget home = wrapInScaffold
        ? Scaffold(
            extendBody: extendBody,
            body: widget,
            bottomNavigationBar: bottomNavigationBar,
          )
        : widget;
    if (textScaleFactor != 1.0 || surfaceSize != null) {
      home = MediaQuery(
        data: MediaQueryData(
          size: surfaceSize ?? view.physicalSize / view.devicePixelRatio,
          textScaler: TextScaler.linear(textScaleFactor),
        ),
        child: home,
      );
    }
    Widget app = MaterialApp(theme: theme, home: home);
    if (container != null) {
      app = UncontrolledProviderScope(container: container, child: app);
    }
    return pumpWidget(app);
  }
}
