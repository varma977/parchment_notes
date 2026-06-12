import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import'package:quick_actions/quick_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskee/app/theme/app_theme.dart';
import 'package:taskee/features/note/data/datasource/hive_note_local_datasource.dart';
import 'package:taskee/features/note/presentation/bloc/note_bloc.dart';
import 'package:taskee/features/note/presentation/bloc/note_event.dart';
import 'package:taskee/features/shared/cubit/permission_cubit.dart';
import 'package:taskee/features/shared/cubit/tab_cubit.dart';
import 'package:taskee/features/shared/cubit/theme_cubit.dart';
import 'package:taskee/features/todo/data/datasource/notification_service.dart';
import 'package:taskee/features/todo/data/datasource/widget_service.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_state.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:taskee/app/routing/go_router.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_event.dart';
import 'package:taskee/di/dependency_injection.dart';
import 'package:taskee/features/focus/data/app_icon_service.dart';
import 'package:taskee/features/focus/data/focus_session_store.dart';
import 'package:taskee/features/todo/data/datasource/hive_todo_local_datasource.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final ValueNotifier<String?> pendingShortcutAction = ValueNotifier(null);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final hiveTodoLocalDataSource = HiveTodoLocalDataSource();
  await hiveTodoLocalDataSource.initialize();

  final hiveNoteLocalDatasource = HiveNoteLocalDatasource();
  await hiveNoteLocalDatasource.initialize();
  await NotificationService().init();
  await WidgetService.init();

  configureDependencies(
    hiveTodoLocalDataSource: hiveTodoLocalDataSource,
    hiveNoteLocalDatasource: hiveNoteLocalDatasource,
  );

  // Icon swaps are deferred to app-background (swapping while visible
  // would close the task). If a countdown icon is left over from a session
  // that already ended, queue the user's icon for restore.
  final iconService = getIt<AppIconService>()..init();
  final activeSession = await getIt<FocusSessionStore>().load();
  iconService.resetIfStale(
    hasActiveSession: activeSession?.isStillRunning ?? false,
  );

  // ← load saved tab and theme before app starts
  final prefs = await SharedPreferences.getInstance();
  final savedTab = prefs.getInt('selected_tab') ?? 0;
  final initialThemeMode = await ThemeCubit.loadThemeMode();

  runApp(MyApp(
    initialTab: savedTab,
    initialThemeMode: initialThemeMode,
  ));
}

class MyApp extends StatefulWidget {
  final int initialTab;
  final ThemeMode initialThemeMode;

  const MyApp({
    super.key,
    required this.initialTab,
    required this.initialThemeMode,
  });

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final TodoBloc todoBloc = getIt<TodoBloc>();
  final NoteBloc noteBloc = getIt<NoteBloc>();

  @override
  void initState() {
    super.initState();
    _initQuickActions();
  }

  void _initQuickActions() {
    const QuickActions quickActions = QuickActions();
    quickActions.initialize((shortcutType) {
      pendingShortcutAction.value = shortcutType;
    });
    quickActions.setShortcutItems(const [
      ShortcutItem(
        type: 'create_task',
        localizedTitle: 'New Task',
        icon: 'ic_shortcut_task',
      ),
      ShortcutItem(
        type: 'create_note',
        localizedTitle: 'New Note',
        icon: 'ic_shortcut_note',
      ),
    ]);
  }

  @override
  void dispose() {
    Hive.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeCubit(initialMode: widget.initialThemeMode),
        ),
        BlocProvider(create: (_) => TabCubit(initialTab: widget.initialTab)),
        BlocProvider(create: (_) => getIt<PermissionCubit>()),
        BlocProvider(create: (_) => todoBloc..add(TodoStartedEvent())),
        BlocProvider(create: (_) => noteBloc..add(NoteStartedEvent())),
      ],
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: BlocListener<TodoBloc, TodoState>(
          listener: (context, state) {
            if (state is TodoLoadedState) {
              WidgetService.updateWidget(state.todoModel.todoList);
            }
          },
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp.router(
                title: 'Taskee',
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                debugShowCheckedModeBanner: false,
                routerConfig: goRouter,
              );
            },
          ),
        ),
      ),
    );
  }
}
