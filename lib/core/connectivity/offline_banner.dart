import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_colors.dart';
import 'connectivity_cubit.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (BuildContext context, ConnectivityState state) {
        final bool offline = state is ConnectivityOffline;

        return Column(
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: offline ? 44 : 0,
              color: AppColors.danger,
              child: offline
                  ? Row(
                      children: <Widget>[
                        const SizedBox(width: AppSpacing.md),
                        const Icon(
                          Icons.wifi_off,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Expanded(
                          child: Text(
                            'مفيش اتصال بالإنترنت',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.read<ConnectivityCubit>().retry(),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('جرب تاني'),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    )
                  : null,
            ),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}
