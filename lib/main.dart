import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'ui/home_page.dart';

void main() => runApp(MaterialApp(
      title: 'JSON Studio',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomePage(),
    ));
