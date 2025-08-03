enum PushupState {
  initial,
  ready,
  detecting,
  descending,
  bottom,
  ascending,
  complete,
}

extension PushupStateExtension on PushupState {
  String get name {
    switch (this) {
      case PushupState.initial:
        return 'Initial';
      case PushupState.ready:
        return 'Ready';
      case PushupState.detecting:
        return 'Detecting';
      case PushupState.descending:
        return 'Descending';
      case PushupState.bottom:
        return 'Bottom';
      case PushupState.ascending:
        return 'Ascending';
      case PushupState.complete:
        return 'Complete';
    }
  }

  String get description {
    switch (this) {
      case PushupState.initial:
        return 'App startup state';
      case PushupState.ready:
        return 'Waiting for user to begin';
      case PushupState.detecting:
        return 'Monitoring for pushup start';
      case PushupState.descending:
        return 'User moving down';
      case PushupState.bottom:
        return 'Lowest point of pushup';
      case PushupState.ascending:
        return 'User pushing up';
      case PushupState.complete:
        return 'Pushup completed';
    }
  }

  bool get isActive {
    return this != PushupState.initial && this != PushupState.ready;
  }
}