import 'package:flutter_test/flutter_test.dart';

import 'package:biblia_app/features/forces/controllers/forces_controller.dart';
import 'package:biblia_app/features/forces/models/force_action.dart';

void main() {
  test('Forces action parser hides tags and keeps sentiment', () {
    final good = ForcesController.parseAction('Orei (bom)');
    final bad = ForcesController.parseAction('Mentira (ruim)');

    expect(good?.text, 'Orei');
    expect(good?.type, ForceActionType.good);

    expect(bad?.text, 'Mentira');
    expect(bad?.type, ForceActionType.bad);
  });

  test('Forces action parser ignores actions without internal tags', () {
    expect(ForcesController.parseAction('Orei'), isNull);
  });
}
