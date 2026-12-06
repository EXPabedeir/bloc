import 'package:bloc_lint/src/rules/rules.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(AvoidContextReadInBuild, () {
    group('lints when', () {
      lintTest(
        'context.read is used in a variable assignment inside build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: r'''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CounterBloc>();
                 ^^^^^^^^^^^^
    return Text('${bloc.state.count}');
  }
}
''',
      );

      lintTest(
        'context.read is used with a Cubit inside State.build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  Widget build(BuildContext context) {
    context.read<CounterCubit>().increment();
    ^^^^^^^^^^^^
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.read is used with an inferred bloc type inside build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CounterBloc counterBloc = context.read();
                                    ^^^^^^^^^^^^
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.read is used in an expression-bodied build method',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: r'''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) =>
      Text('${context.read<CounterBloc>().state}');
              ^^^^^^^^^^^^
}
''',
      );

      lintTest(
        'context.read is used in build after a closure and local function',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    void onTap() {
      context.read<CounterBloc>().add(const CounterIncremented());
    }

    final callback = () => context.read<CounterCubit>().increment();
    final bloc = context.read<CounterBloc>();
                 ^^^^^^^^^^^^
    return const SizedBox();
  }
}
''',
      );
    });

    group('does not lint when', () {
      lintTest(
        'context.read is used inside an arrow callback in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () =>
          context.read<CounterBloc>().add(const CounterIncremented()),
      child: const Text('Increment'),
    );
  }
}
''',
      );

      lintTest(
        'context.read is used inside BlocListener and BlocProvider closures',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final other = context.read<OtherBloc>();
        return CounterBloc(other);
      },
      child: BlocListener<CounterBloc, int>(
        listener: (context, state) {
          context.read<AnalyticsCubit>().track(state);
        },
        child: const SizedBox(),
      ),
    );
  }
}
''',
      );

      lintTest(
        'context.read is used inside nested closures in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: () {
            context.read<CounterBloc>().add(const CounterIncremented());
          },
          child: const SizedBox(),
        );
      },
    );
  }
}
''',
      );

      lintTest(
        'context.read is used inside a local function in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    void handlePressed() {
      context.read<CounterBloc>().add(const CounterIncremented());
    }

    return TextButton(
      onPressed: handlePressed,
      child: const Text('Increment'),
    );
  }
}
''',
      );

      lintTest(
        'context.read is used in initState or a helper method',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  void initState() {
    super.initState();
    context.read<CounterBloc>().add(const CounterStarted());
  }

  void _onPressed() {
    context.read<CounterCubit>().increment();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.read is used in a static build method or build getter',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Helper {
  static void build(BuildContext context) {
    context.read<CounterBloc>();
  }

  Widget get build {
    context.read<CounterBloc>();
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.watch or context.select is used in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: r'''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<CounterBloc>();
    final count = context.select<CounterBloc, int>((b) => b.state.count);
    return Text('$count ${bloc.state}');
  }
}
''',
      );

      lintTest(
        'context.read is used with non-bloc types in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<UserRepository>();
    final MyProvider provider = context.read();
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.read is called with implicit dynamic type in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    context.read();
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'read is called on a non-context target or without a period',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyThing {
  MyThing read<T>() => this;
}

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  void read() {}

  @override
  Widget build(BuildContext context) {
    read();
    final other = MyThing();
    other.read<CounterBloc>();
    final cascaded = MyThing()..read<CounterCubit>();
    return const SizedBox();
  }
}
''',
      );
    });
  });
}
