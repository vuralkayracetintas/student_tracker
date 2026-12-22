enum Role { teacher, student, guardian }

typedef Choice = ({String membershipId, Role role});

class Membership {
  const Membership(this.id, this.name, this.roles);
  final String id;
  final String name;
  final List<Role> roles;
}

typedef LinkedStudent = ({String fullName, String subject});

class Account {
  const Account(
    this.email,
    this.memberships,
    this.selected, {
    this.links = const [],
  });
  final List<LinkedStudent> links;
  final String email;
  final List<Membership> memberships;
  final Choice? selected;

  Iterable<Choice> get choices sync* {
    for (final m in memberships) {
      for (final role in m.roles) {
        yield (membershipId: m.id, role: role);
      }
    }
  }

  Choice? get current => choices.contains(selected) ? selected : null;
  String name(Choice choice) =>
      memberships.firstWhere((m) => m.id == choice.membershipId).name;
  bool get ownsWorkspace => choices.any((c) => c.role == Role.teacher);
}
