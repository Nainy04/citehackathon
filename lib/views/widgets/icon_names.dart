import 'package:flutter/material.dart';

/// Maps the `iconName` strings exposed by the models to Material icons.
IconData iconFromName(String name) {
  return switch (name) {
    'place' => Icons.place_outlined,
    'local_library' => Icons.local_library_outlined,
    'local_cafe' => Icons.local_cafe_outlined,
    'school' => Icons.school_outlined,
    'bolt' => Icons.bolt_rounded,
    'local_fire_department' => Icons.local_fire_department_rounded,
    'whatshot' => Icons.whatshot_rounded,
    'timer' => Icons.timer_outlined,
    'emoji_events' => Icons.emoji_events_rounded,
    'flag' => Icons.flag_rounded,
    _ => Icons.star_rounded,
  };
}
