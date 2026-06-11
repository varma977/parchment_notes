import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';

class WidgetService {
  static const String _appGroupId = 'group.com.localhostsoftwares.notes';
  static const String _androidWidgetName = 'TaskeeWidgetProvider';
  static const String _iOSWidgetName = 'TaskeeWidget';

  static Future<void> init() async {
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> updateWidget(List<Todo> todos) async {
    final pending = todos.where((t) => !t.isCompleted).toList();
    final done = todos.where((t) => t.isCompleted).length;

    await HomeWidget.saveWidgetData('pending_count', pending.length);
    await HomeWidget.saveWidgetData('done_count', done);
    await HomeWidget.saveWidgetData(
      'recent_tasks',
      jsonEncode(pending.take(3).map((t) => t.title).toList()),
    );

    await HomeWidget.updateWidget(
      iOSName: _iOSWidgetName,
      androidName: _androidWidgetName,
    );
  }
}