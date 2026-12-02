import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';
import 'widgets.dart';

/// Borrower picture when there is one, initials otherwise.
class BorrowerAvatar extends ConsumerWidget {
  const BorrowerAvatar({
    super.key,
    required this.borrowerId,
    required this.name,
    this.radius = 24,
  });
  final int borrowerId;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(borrowerPhotoProvider(borrowerId)).value;
    if (bytes == null) return Avatar(name: name, radius: radius);
    return CircleAvatar(
      radius: radius,
      backgroundImage: ResizeImage(
        MemoryImage(bytes),
        width: (radius * 2 * MediaQuery.devicePixelRatioOf(context)).round(),
      ),
    );
  }
}
