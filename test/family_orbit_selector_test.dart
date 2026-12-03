import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finimo/models/family_member.dart';
import 'package:finimo/widgets/family_orbit_selector.dart';

void main() {
  final sampleMembers = [
    const FamilyMember(
      id: 'm1',
      name: 'Arjun Mehta',
      initial: 'A',
      relationType: MemberRelation.self,
    ),
    const FamilyMember(
      id: 'm2',
      name: 'Priya Mehta',
      initial: 'P',
      relationType: MemberRelation.spouse,
    ),
  ];

  group('FamilyOrbitSelector Widget Tests', () {
    testWidgets('Renders Family, You, and Others tabs when other members exist',
        (tester) async {
      FamilyMember? selectedScope = sampleMembers.first;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FamilyOrbitSelector(
              members: sampleMembers,
              selectedMemberId: null,
              onScopeChanged: (m) => selectedScope = m,
            ),
          ),
        ),
      );

      expect(find.text('Family'), findsOneWidget);
      expect(find.text('You (Arjun)'), findsOneWidget);
      expect(find.text('Others'), findsOneWidget);

      await tester.tap(find.text('You (Arjun)'));
      expect(selectedScope?.id, 'm1');
    });

    testWidgets('Hides Others tab when user has no other family members',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FamilyOrbitSelector(
              members: [sampleMembers.first],
              selectedMemberId: null,
            ),
          ),
        ),
      );

      expect(find.text('Family'), findsOneWidget);
      expect(find.text('You (Arjun)'), findsOneWidget);
      expect(find.text('Others'), findsNothing);
    });

    testWidgets('Shows selected other member name on Others tab',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FamilyOrbitSelector(
              members: sampleMembers,
              selectedMemberId: 'm2',
            ),
          ),
        ),
      );

      expect(find.text('Priya'), findsOneWidget);
    });
  });
}
